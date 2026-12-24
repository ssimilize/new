--!native
--!optimize 2
--[[
	Tiles: a small picture for every craft that repeats at its edges: thumb prints for clay, pile for plush, creases for
	foil, locks for fluff, brush marks for paint, bubbles for jelly, pores for the moon. Pure numbers, painted in code.

		Tiles.List                       the names; a craft's tile has the name of its world. Craft pieces carry it as `tile`
		Tiles.Of[name]                   { grain = tiles per thing, see Tiles.studs, rough, metal, ... }
		Tiles.studs(unit)                how many studs a picture of grain 1 covers on a thing of that size
		Tiles.span(piece)                the same for a piece of Craft: its tile, unit and grain
		Tiles.paint(name, rest) -> { size, over, base, normal, rough, metal }       buffers of RGBA, 256 x 256
		    over     see-through: dark and light to lie over the paint (SurfaceAppearance, AlphaMode Overlay)
		    base     opaque, never brighter than white: to be multiplied with the paint (MeshPart.TextureContent)
		    normal   relief, green = up in the picture
		    rough    how matt, SHINE x SHINE pixels;  metal 8 x 8, or nil
		    rest()   is called every few thousand pixels: the caller may stop there for a frame

	Which way up: the maps lie on a wall with v = height, so the FIRST ROW IS THE LOWEST. "Up" below means more y.
	Around STILL (in pixels, from both edges) nothing is painted: what is Shape:Bare lies there.
	The light and dark of the relief are painted into `over` and `base`, because weak devices show no relief at all.
]]

type Any = any
type Rest = () -> ()

local Tiles = {}
local Of: { [string]: Any } = {}
Tiles.Of = Of

local N = 256
local MASK = N - 1
Tiles.SIZE = N
Tiles.SHINE, Tiles.METAL = 64, 8
local STILL, CALM, EDGE = 8, 4, 8 -- the still spot: its middle, calm up to so many pixels, all there again after so many
Tiles.STILL = STILL

local MIDDLE = (150 / 255) ^ 2.2 -- the light of a middling paint

local band = bit32.band
local floor, sqrt, abs, min, max, cos, sin, exp =
	math.floor, math.sqrt, math.abs, math.min, math.max, math.cos, math.sin, math.exp
local TAU = 2 * math.pi

-- Giant hands make big things: the prints grow with the thing, but slower than it does.
function Tiles.studs(unit: number): number
	return math.clamp(1.7 * sqrt(max(unit, 0.1)), 0.8, 24)
end

function Tiles.span(piece: any): number
	local unit = piece.unit
	if not unit or unit <= 0 then
		local ax, ay, az, bx, by, bz = piece.shape:Bounds()
		unit = (bx - ax + by - ay + bz - az) / 3
	end
	return Tiles.studs(unit) * Of[piece.tile].grain * (piece.grain or 1)
end

local function stream(seed: number): () -> number
	local s = seed * 7919 + 12345
	return function()
		s = (s * 16807) % 2147483647
		return s / 2147483647
	end
end

local function field(value: number?): { number }
	return table.create(N * N, value or 0)
end

-- Adds soft noise that repeats: `across` and `up` = how many waves lie in the picture, amount = -amount .. amount.
local function cloud(out: { number }, across: number, up: number, amount: number, seed: number, rest: Rest)
	local random = stream(seed)
	local grid = table.create(across * up)
	for i = 1, across * up do
		grid[i] = (random() * 2 - 1) * amount
	end
	local left, right, share = table.create(N), table.create(N), table.create(N)
	for x = 0, MASK do
		local at = x / N * across
		local cell = floor(at)
		local f = at - cell
		left[x + 1], right[x + 1], share[x + 1] = cell, (cell + 1) % across, f * f * (3 - 2 * f)
	end
	local i = 0
	for y = 0, MASK do
		local at = y / N * up
		local cell = floor(at)
		local f = at - cell
		f = f * f * (3 - 2 * f)
		local low, high = cell * across + 1, (cell + 1) % up * across + 1
		for x = 1, N do
			i += 1
			local a, b, s = left[x], right[x], share[x]
			local down = grid[low + a] + (grid[low + b] - grid[low + a]) * s
			local over = grid[high + a] + (grid[high + b] - grid[high + a]) * s
			out[i] += down + (over - down) * f
		end
		if y % 32 == 31 then
			rest()
		end
	end
end

-- Pads: cells around scattered points. For every pixel the nearest point and how far it is to the border with the next.
-- bendX, bendY shift the borders; `round` in pixels rounds the corners. Gives { near = index, edge = distance to the border in pixels, x, y = the points }.
local function pads(
	count: number,
	jitter: number,
	seed: number,
	bendX: { number }?,
	bendY: { number }?,
	round: number,
	rest: Rest
): Any
	local random = stream(seed)
	local step = N / count
	local px, py, weight = {}, {}, {}
	for row = 0, count - 1 do
		for col = 0, count - 1 do
			local i = row * count + col + 1
			px[i] = (col + 0.5 + (random() - 0.5) * jitter + (row % 2) * 0.5) * step
			py[i] = (row + 0.5 + (random() - 0.5) * jitter) * step
			weight[i] = (random() - 0.5) * step * step * 0.35
		end
	end
	local near, edge = table.create(N * N, 0), table.create(N * N, 0)
	local all = table.create(25, 0)
	local i = 0
	for y = 0, MASK do
		for x = 0, MASK do
			i += 1
			local ax = x + (if bendX then bendX[i] else 0)
			local ay = y + (if bendY then bendY[i] else 0)
			local row, col = floor(ay / step), floor(ax / step)
			local one, two, first, seen = math.huge, math.huge, 0, 0
			for r = row - 2, row + 2 do
				local base = r % count * count + 1
				local shiftY = floor(r / count) * N
				for c = col - 2, col + 2 do
					local k = base + c % count
					local dx = ax - px[k] - floor(c / count) * N
					local dy = ay - py[k] - shiftY
					local far = dx * dx + dy * dy - weight[k]
					seen += 1
					all[seen] = far
					if far < one then
						two = one
						one, first = far, k
					elseif far < two then
						two = far
					end
				end
			end
			near[i] = first
			-- The border of two weighted points is a line; this is how far it is, for points a step apart.
			local border = (two - one) / (2 * step)
			if round > 0 then
				local sum = -1 -- the pad itself is in the list
				for n = 1, seen do
					local other = (all[n] - one) / (2 * step)
					if other < round * 5 then
						sum += exp(-other / round)
					end
				end
				border = if sum > 0 then min(border, -math.log(sum) * round) else border
			end
			edge[i] = border
		end
		if y % 8 == 7 then
			rest()
		end
	end
	return { near = near, edge = edge, x = px, y = py, count = count * count }
end

-- Visits the pixels of a slanted box: draw(i, across -1..1, along 0..1). It starts at x, y and runs `long` pixels
-- towards `angle` (0 = to the right, a quarter turn = up); bend = how far it curves aside, in widths.
local function stroke(
	x: number,
	y: number,
	angle: number,
	long: number,
	wide: number,
	bend: number,
	draw: (number, number, number) -> ()
)
	local dx, dy = cos(angle), sin(angle)
	local half = wide * (1 + abs(bend))
	local ax, ay = abs(dx) * long + abs(dy) * half * 2, abs(dy) * long + abs(dx) * half * 2
	local mx, my = x + dx * long / 2, y + dy * long / 2
	for py = floor(my - ay / 2), math.ceil(my + ay / 2) do
		local row = band(py, MASK) * N + 1
		for px = floor(mx - ax / 2), math.ceil(mx + ax / 2) do
			local rx, ry = px - x, py - y
			local along = (rx * dx + ry * dy) / long
			if along >= 0 and along <= 1 then
				local across = (ry * dx - rx * dy) / wide - bend * along * along
				if across >= -1 and across <= 1 then
					draw(row + band(px, MASK), across, along)
				end
			end
		end
	end
end

-- Round spots: draw(i, distance 0..1, across, up).
local function spot(x: number, y: number, size: number, draw: (number, number, number, number) -> ())
	for py = floor(y - size), math.ceil(y + size) do
		local row = band(py, MASK) * N + 1
		for px = floor(x - size), math.ceil(x + size) do
			local a, b = (px - x) / size, (py - y) / size
			local far = a * a + b * b
			if far <= 1 then
				draw(row + band(px, MASK), sqrt(far), a, b)
			end
		end
	end
end

local function blurred(from: { number }, reach: number, rest: Rest): { number }
	-- A box in both directions, twice: near enough to a soft lens.
	local source = from
	local wide = 2 * reach + 1
	for _ = 1, 2 do
		local across = table.create(N * N, 0)
		for y = 0, MASK do
			local row = y * N + 1
			local sum = 0
			for x = -reach, reach do
				sum += source[row + band(x, MASK)]
			end
			for x = 0, MASK do
				across[row + x] = sum / wide
				sum += source[row + band(x + reach + 1, MASK)] - source[row + band(x - reach, MASK)]
			end
		end
		rest()
		local up = table.create(N * N, 0)
		for x = 1, N do
			local sum = 0
			for y = -reach, reach do
				sum += across[band(y, MASK) * N + x]
			end
			for y = 0, MASK do
				up[y * N + x] = sum / wide
				sum += across[band(y + reach + 1, MASK) * N + x] - across[band(y - reach, MASK) * N + x]
			end
		end
		rest()
		source = up
	end
	return source
end

--[[
	Every painter gives { height = pixels, tone = -1 .. 1, warm = -1 .. 1 or nil, rough = 0 .. 1 or nil }.
	Of[name] says what becomes of it:
	  relief   how steep the normal map is            light    how much of the light on it is painted in
	  hollow   how dark what lies deeper than its surroundings (within `reach` pixels) gets
	  even     takes the spots out that many dark pixels together make from afar (0 to 1; for quiet light things)
	  tone     how much of the painter's own tone      dark, pale   the two colours of the overlay
	  rough, metal   shine                             grain    size of the picture against Tiles.studs
	  sink     how much darker than the paint the picture is as a whole, so that light on the relief never bleaches it (0)
	  glow     how much of what is lighter than the paint stays (1)
	  bright   how much of the paint's light the craft's material lets through (Plaster, Snow and Limestone 0.85; default 1):
	           a surface puts the material out of use, so `over` darkens by as much and near and far are the same
]]
local Painters: { [string]: (Rest) -> Any } = {}

-- ─── Clay: kneaded, with dents of thumbs, a few of their prints, creases that begin and end ───

Of.clay = {
	relief = 0.95,
	light = 0.4,
	hollow = 0.04,
	reach = 9,
	tone = 1,
	glow = 0.7,
	dark = 0x2A100A,
	pale = 0xFFF0D8,
	rough = 0.72,
	grain = 1.35,
	bright = 0.85,
}
local PRINTS = 2 -- of so many thumbs one sees the lines
function Painters.clay(rest)
	local bendX, bendY = field(), field()
	cloud(bendX, 3, 3, 15, 3, rest)
	cloud(bendX, 8, 8, 4, 5, rest)
	cloud(bendY, 3, 3, 15, 4, rest)
	cloud(bendY, 8, 8, 4, 6, rest)
	local cells = pads(3, 0.8, 12, bendX, bendY, 0, rest)
	local random = stream(77)
	local height, tone, open = field(), field(), field()
	cloud(height, 4, 4, 2.6, 51, rest) -- how the hand left it
	cloud(height, 9, 9, 1.5, 52, rest)
	cloud(open, 4, 4, 1, 36, rest)
	cloud(open, 11, 11, 0.35, 32, rest)
	local lean = {}
	for k = 1, cells.count do
		lean[k] = random()
	end
	local near, edge = cells.near, cells.edge
	for i = 1, N * N do
		-- A crease is where two lumps met and were not smoothed out: a third of the borders, fading at both ends. One
		-- side lies a little over the other.
		local there = math.clamp(open[i] * 1.8 - 0.35, 0, 1)
		if there > 0 then
			local far = edge[i]
			height[i] += there * (exp(-far * 0.08) * 2.4 * lean[near[i]] - exp(-far * far * 0.045) * 2.6)
		end
		if i % 8192 == 0 then
			rest()
		end
	end
	-- Thumbs: a shallow dent and, where it did not slip, fine lines in loops around a point below its middle.
	local slip = field()
	cloud(slip, 12, 12, 1, 23, rest)
	local warp = field()
	cloud(warp, 7, 7, 5.5, 24, rest)
	cloud(warp, 15, 15, 1.4, 25, rest)
	for n = 0, 10 do
		local size = if n < PRINTS then 22 + 16 * n else 22 + 34 * random()
		local x = (n * 0.382 % 1 + 0.08 * random()) * N
		local y = ((n * 0.7549 + 0.2 + 0.06 * random()) % 1) * N
		local turn, wave = random() * TAU, TAU / (4 + 0.6 * random())
		local c, s = cos(turn), sin(turn)
		local deep = if n < PRINTS then 0.17 else 0
		local press = 1.2 + 1.6 * random()
		local slim = if n < PRINTS then 1.35 else 1.2 + 1.1 * random() -- the longer ones are smears
		spot(x, y, size, function(at, _, across, up)
			local a, b = (across * c + up * s) * slim, up * c - across * s
			local far = a * a + b * b
			if far < 1 then
				-- A bowl with a soft edge: what lies in the shade shows only the light that is painted in.
				local rise = min(1, (1 - sqrt(far)) * 1.9)
				height[at] -= press * rise * rise * (3 - 2 * rise)
				if deep > 0 then
					-- Loops that open to one side. The finger rolled off there, so the print ends in the middle of its lines.
					local loop = sqrt(a * a * 1.5 + (b + 0.55) ^ 2 * 0.5) * size + warp[at]
					local clear = min(1, (1 - far) * 2.2) * math.clamp(0.35 + slip[at] * 1.6 + 0.9 * b, 0, 1)
					height[at] += cos(loop * wave) * deep * clear
				end
			end
		end)
	end
	rest()
	cloud(height, 64, 64, 0.16, 41, rest)
	cloud(height, 27, 27, 0.3, 42, rest)
	cloud(tone, 5, 5, 0.045, 43, rest)
	-- Grog: pale and dark crumbs that were in the clay before it was kneaded.
	for n = 1, 46 do
		local size = 1.1 + 1.9 * random() ^ 3
		local pale = n % 3 ~= 0
		stroke(
			random() * N,
			random() * N,
			random() * TAU,
			size * 2.2,
			size * 0.8,
			0,
			function(at, across, along)
				local body = max(0, 1 - (across * across + (along * 2 - 1) ^ 2) ^ 2)
				tone[at] += (if pale then 0.3 else -0.2) * body
				height[at] += 0.2 * body
			end
		)
	end
	return { height = height, tone = tone }
end

-- ─── Plush: short pile, brushed down, matted into soft clumps ───────────────────────

Of.plush = {
	relief = 0.9,
	light = 0.26,
	hollow = 0.085,
	reach = 5,
	tone = 1.2,
	sink = 0.05,
	glow = 0.4,
	dark = 0x331C38,
	pale = 0xFFF8F0,
	rough = 0.95,
	grain = 0.8,
	bright = 0.85,
}
function Painters.plush(rest)
	local random = stream(5)
	local height, tone, swirl, clump = field(0.9), field(-0.05), field(), field()
	cloud(swirl, 5, 5, 0.8, 8, rest)
	cloud(clump, 8, 8, 0.9, 9, rest)
	cloud(clump, 19, 19, 0.6, 10, rest)
	for n = 1, 8000 do
		local x, y = random() * N, random() * N
		local at = floor(y) * N + floor(x) + 1
		local angle = -math.pi / 2 + swirl[at] + (random() - 0.5) * 1.5
		local lift = clump[at] * 0.8 + random() * 0.7
		local shade = (random() - 0.5) * 0.12 + clump[at] * 0.055
		stroke(x, y, angle, 8 + 6 * random(), 1.7, (random() - 0.5) * 1.6, function(i, across, along)
			local round = 1 - (across / (1 - along * 0.5)) ^ 2
			if round > 0 then
				local h = lift + along * 1.5 + round * 0.8
				if h > height[i] then
					height[i] = h
					tone[i] = shade + (along - 0.5) * 0.16
				end
			end
		end)
		if n % 200 == 0 then
			rest()
		end
	end
	return { height = height, tone = tone }
end

-- ─── Fluff: short wavy locks that lie over each other like shingles, in whirls ─────────

Of.fluff = {
	relief = 0.6,
	light = 0.17,
	hollow = 0.045,
	reach = 7,
	tone = 1,
	even = 0.9,
	sink = 0.03,
	glow = 0.6,
	dark = 0x3A2A62,
	pale = 0xFFFDF6,
	rough = 0.9,
	grain = 1.35,
	bright = 0.85,
}
function Painters.fluff(rest)
	local random = stream(19)
	local height, tone, swirl = field(1.2), field(-0.05), field()
	cloud(swirl, 4, 4, 1.5, 14, rest)
	local across, up = 12, 15
	for n = 0, across * up * 5 - 1 do
		local col, row = n % across, n // across % up
		local x = (col + 0.5 * (row % 2) + random()) * N / across
		local y = (row + random()) * N / up
		local at = floor(y) % N * N + floor(x) % N + 1
		local angle = -math.pi / 2 + swirl[at] + (random() - 0.5) * 0.6
		local long, wide = 34 + 22 * random(), 11 + 7 * random()
		local lift, shade = random() * 1.6, (random() - 0.5) * 0.06
		local hairs, phase, other = wide * 0.95, random() * TAU, random() * TAU
		stroke(x, y, angle, long, wide, (random() - 0.5) * 3.6, function(i, a, along)
			-- A lock is broad and thins out: its hairs end one after the other, the middle ones last.
			local comb = cos(a * hairs + phase + sin(along * 4 + phase) * 0.8)
			local stop = 1 - a * a * 0.55 - 0.2 * (0.5 + 0.5 * cos(a * hairs * 0.5 + other))
			local left = min(1, along * 5) * (1 - a * a) * math.clamp((stop - along) * 7, 0, 1)
			if left > 0.03 then
				local h = lift + along * 5 + sqrt(left) * 3.2 + comb * 0.5
				if h > height[i] then
					height[i] = h
					tone[i] = shade + (along - 0.45) * 0.26 + comb * 0.025
				end
			end
		end)
		if n % 8 == 0 then
			rest()
		end
	end
	-- Between two locks there is more fur and never a hole: a dark spot in light fur is a speck of dirt from afar.
	local mean = blurred(height, 7, rest)
	for i = 1, N * N do
		local floorOf = mean[i] - 1.5
		if height[i] < floorOf then
			height[i] = floorOf + (height[i] - floorOf) * 0.15
			tone[i] = max(tone[i], -0.03)
		end
	end
	return { height = height, tone = tone }
end

-- ─── Foil: a skin that was crumpled once and pulled tight again ─────────────────────

Of.foil = {
	relief = 1.15,
	light = 0.36,
	hollow = 0.02,
	reach = 10,
	tone = 1,
	dark = 0x2A0A5A,
	pale = 0xFFFFFF,
	rough = 0.24,
	metal = 0.42,
	grain = 1.6,
	bright = 0.97,
}
function Painters.foil(rest)
	local height = field()
	local bendX, bendY = field(), field()
	cloud(bendX, 4, 4, 16, 51, rest)
	cloud(bendY, 4, 4, 16, 52, rest)
	-- Two layers of cushions, one up and one down: flat faces with sharp folds both ways.
	for layer, one in { { 3, 1.35, 61, 1 }, { 5, 1.35, 62, -0.75 }, { 9, 1.2, 63, 0.24 } } do
		local cells = pads(one[1], one[2], one[3], bendX, bendY, 0, rest)
		local edge = cells.edge
		for i = 1, N * N do
			height[i] += one[4] * min(edge[i], 26) * (0.34 - 0.04 * layer)
		end
		rest()
	end
	height = blurred(height, 1, rest)
	local tone = field()
	cloud(tone, 3, 4, 0.05, 71, rest)
	return { height = height, tone = tone }
end

-- ─── Painted: thick strokes beside and over each other, the marks of the bristles ───

Of.painted = {
	relief = 0.95,
	light = 0.36,
	hollow = 0.07,
	reach = 5,
	tone = 1,
	dark = 0x14103C,
	pale = 0xFFF6DC,
	rough = 0.34,
	grain = 1.5,
}
function Painters.painted(rest)
	local random = stream(33)
	local height, tone, warm, swirl = field(0), field(-0.06), field(), field()
	cloud(swirl, 3, 3, 1.3, 34, rest)
	cloud(height, 40, 12, 0.5, 35, rest)
	local across, up = 5, 9
	for n = 0, across * up * 3 - 1 do
		local col, row = n % across, n // across % up
		local x = (col + random()) * N / across
		local y = (row + random()) * N / up
		local at = floor(y) % N * N + floor(x) % N + 1
		local angle = 0.3 + swirl[at] + (random() - 0.5) * 0.5
		local long, wide = 70 + 60 * random(), 10 + 9 * random()
		local lift = random() * 2.6
		local shade, hue = (random() - 0.5) * 0.24, random() * 2 - 1
		local dry = 0.4 + 0.5 * random()
		-- Every bristle leaves its own line: some thick with paint, some empty.
		local lines = {}
		for k = 0, 24 do
			lines[k] = random() * 2 - 1
		end
		stroke(x, y, angle, long, wide, (random() - 0.5) * 3.2, function(i, a, along)
			local place = (a + 1) * 11
			local cell = floor(place)
			local f = place - cell
			f = f * f * (3 - 2 * f)
			local bristle = lines[cell] + (lines[cell + 1] - lines[cell]) * f
			-- The start is round, the end runs dry line by line.
			local body = (1 - a * a * a * a) * min(1, along * 8) * min(1, (1.02 - along) * 9)
			local paint = body - max(0, along - dry) * (1.1 + 0.9 * bristle)
			if paint > 0.2 then
				local rim = exp(-((abs(a) - 0.8) / 0.14) ^ 2) * 0.8
				local h = lift + min(1, paint * 1.6) * 1.9 + rim + bristle * 0.55
				if h > height[i] then
					height[i] = h
					tone[i] = shade + bristle * 0.05
					warm[i] = hue
				end
			end
		end)
		if n % 6 == 0 then
			rest()
		end
	end
	return { height = height, tone = tone, warm = warm }
end

-- ─── Jelly: wet, a little wavy, small bubbles under the skin ────────────────────────

Of.jelly = {
	relief = 0.5,
	light = 0.3,
	hollow = 0,
	reach = 6,
	tone = 1,
	dark = 0x3A0A50,
	pale = 0xFFFFFF,
	rough = 0.07,
	grain = 1.5,
}
function Painters.jelly(rest)
	local random = stream(3)
	local height, tone = field(), field()
	cloud(height, 4, 4, 3.6, 81, rest)
	cloud(height, 9, 9, 0.9, 82, rest)
	for n = 1, 46 do
		local size = 2.2 + 8.5 * random() ^ 3
		local x, y = random() * N, random() * N
		spot(x, y, size, function(i, far, a, b)
			-- A clear ball: bright rim below, where it gathers light, a dark one above, a glint at the upper left.
			local rim = exp(-((far - 0.82) / 0.16) ^ 2)
			tone[i] += rim * (0.1 - 0.26 * b) + 0.04 * (1 - far)
			local gx, gy = a + 0.36, b - 0.38
			tone[i] += 0.75 * exp(-(gx * gx + gy * gy) * 22)
		end)
		if n % 8 == 0 then
			rest()
		end
	end
	return { height = height, tone = tone }
end

-- ─── Moon: fine dust, pores and tiny craters of every size ──────────────────────────

Of.moon = {
	relief = 1.05,
	light = 0.34,
	hollow = 0.05,
	reach = 6,
	tone = 1,
	dark = 0x0E1030,
	pale = 0xF4F6FF,
	rough = 0.9,
	grain = 1.5,
	bright = 0.85,
}
function Painters.moon(rest)
	local random = stream(91)
	local height, tone = field(), field()
	cloud(height, 5, 5, 2.4, 92, rest)
	cloud(height, 13, 13, 1.1, 93, rest)
	cloud(height, 40, 40, 0.45, 94, rest)
	cloud(tone, 6, 6, 0.06, 95, rest)
	for n = 1, 64 do
		local size = 2 + 26 * random() ^ 4
		local deep = min(size * 0.42, 5)
		spot(random() * N, random() * N, size, function(i, far)
			local bowl = if far < 0.68 then -(1 - (far / 0.68) ^ 2) else 0
			local rim = exp(-((far - 0.76) / 0.12) ^ 2)
			local fade = 1 - far ^ 6
			height[i] += deep * (bowl * 0.8 + rim * 0.36) * fade
			tone[i] += (rim * 0.09 + bowl * 0.07) * fade
		end)
		if n % 12 == 0 then
			rest()
		end
	end
	return { height = height, tone = tone }
end

-- ─── Paper: the faint tooth of a drawn picture, for the flat worlds ─────────────────

Of.paper = {
	relief = 0.12,
	light = 0.1,
	hollow = 0,
	reach = 4,
	tone = 1,
	dark = 0x101020,
	pale = 0xFFFFFF,
	rough = 0.6,
	grain = 1,
}
function Painters.paper(rest)
	local height, tone = field(), field()
	cloud(height, 90, 90, 1, 101, rest)
	cloud(height, 40, 128, 1, 102, rest)
	cloud(tone, 5, 5, 0.035, 103, rest)
	return { height = height, tone = tone }
end

-- The shade of a printed comic: eight dots across, every second row shifted. For Comic City.
Of.dots = {
	relief = 0,
	light = 0,
	hollow = 0,
	reach = 1,
	tone = 1,
	dark = 0x15122E,
	pale = 0xFFFFFF,
	rough = 0.7,
	grain = 1,
}
function Painters.dots(rest)
	local tone = field()
	local STEP = N / 8
	for y = 0, MASK do
		local shift = (floor(y / STEP) % 2) * STEP / 2
		local dy = y % STEP - STEP / 2
		for x = 0, MASK do
			local dx = (x + shift) % STEP - STEP / 2
			tone[y * N + x + 1] = -0.5 * math.clamp((STEP * 0.33 - sqrt(dx * dx + dy * dy)) / 2 + 0.5, 0, 1)
		end
		if y % 16 == 15 then
			rest()
		end
	end
	return { height = field(), tone = tone }
end

Tiles.List = { "clay", "plush", "foil", "painted", "fluff", "jelly", "moon", "paper", "dots" }

local LX, LY, LZ = -0.38, 0.62, 0.68 -- the light painted in: from the upper left

function Tiles.paint(name: string, pause: Rest?): Any
	local rest: Rest = pause or function() end
	local look = Of[name]
	local made = Painters[name](rest)
	local height, tone, warm = made.height, made.tone, made.warm
	local deep = if look.hollow > 0 then blurred(height, look.reach, rest) else nil
	local over, base, normal = buffer.create(N * N * 4), buffer.create(N * N * 4), buffer.create(N * N * 4)
	local dr, dg, db = look.dark // 65536, look.dark // 256 % 256, look.dark % 256
	local pr, pg, pb = look.pale // 65536, look.pale // 256 % 256, look.pale % 256
	local steep = look.relief * 0.5
	-- 0 in the still spot, 1 outside of it.
	local function lively(x: number, y: number): number
		if x > STILL + EDGE or y > STILL + EDGE then
			return 1
		end
		local far = sqrt((x - STILL) ^ 2 + (y - STILL) ^ 2)
		return math.clamp((far - CALM) / (EDGE - CALM), 0, 1)
	end
	-- What the relief and the tone add up to, first as numbers: its mean must be nothing, or near and far would differ.
	local shade = table.create(N * N, 0)
	local sum = 0
	for y = 0, MASK do
		local row, above, below = y * N + 1, band(y + 1, MASK) * N + 1, band(y - 1, MASK) * N + 1
		for x = 0, MASK do
			local i = row + x
			local gx = (height[row + band(x + 1, MASK)] - height[row + band(x - 1, MASK)]) * steep
			local gy = (height[above + x] - height[below + x]) * steep
			local alive = lively(x, y)
			gx, gy = gx * alive, gy * alive
			local size = 1 / sqrt(1 + gx * gx + gy * gy)
			local nx, ny, nz = -gx * size, -gy * size, size
			local light = nx * LX + ny * LY + nz * LZ - LZ
			local value = light * look.light + tone[i] * look.tone
			if deep then
				value += min(0.12, (height[i] - deep[i]) * look.hollow)
			end
			shade[i] = value
			sum += value
			local at = (i - 1) * 4
			-- Green is up in the picture, and up in the picture is towards the first row.
			buffer.writeu32(
				normal,
				at,
				floor(nx * 127.5 + 128)
					+ floor(-ny * 127.5 + 128) * 256
					+ floor(nz * 127.5 + 127.5) * 65536
					+ 0xFF000000
			)
		end
		if y % 16 == 15 then
			rest()
		end
	end
	if look.even then
		-- What is dark together over many pixels becomes a spot from afar: only the fine marks may stay.
		local wide = blurred(shade, 6, rest)
		sum = 0
		for i = 1, N * N do
			shade[i] -= wide[i] * look.even
			sum += shade[i]
		end
	end
	local mean = sum / (N * N) + (look.sink or 0)
	local glow = look.glow or 1
	for y = 0, STILL + EDGE do
		for x = 0, STILL + EDGE do
			local i, alive = y * N + x + 1, lively(x, y)
			shade[i] = mean + (shade[i] - mean) * alive
			if warm then
				warm[i] *= alive
			end
		end
	end
	-- How bright a middling paint comes out under either picture, in light and not in numbers of a picture.
	local near, far = 0, 0
	for i = 1, N * N do
		local value = shade[i] - mean
		local at = (i - 1) * 4
		local r, g, b, a
		if value < 0 then
			r, g, b, a = dr, dg, db, min(0.85, -value)
		else
			r, g, b, a = pr, pg, pb, min(0.8, value * glow)
		end
		if warm then
			-- Every stroke its own hue: a veil of warm or cold over the paint.
			local hue = warm[i]
			local veil = abs(hue) * 0.12
			local whole = a + veil * (1 - a)
			local own = if whole > 0 then a / whole else 0
			local tr, tg, tb = 40, 90, 255
			if hue > 0 then
				tr, tg, tb = 255, 190, 30
			end
			r, g, b, a = tr + (r - tr) * own, tg + (g - tg) * own, tb + (b - tb) * own, whole
		end
		tone[i] = a
		buffer.writeu32(over, at, floor(r) + floor(g) * 256 + floor(b) * 65536)
		-- The same laid over a light grey: what the multiplied picture has to be.
		local ground = 250 * (1 - a)
		buffer.writeu32(
			base,
			at,
			floor(min(255, ground + r * a))
				+ floor(min(255, ground + g * a)) * 256
				+ floor(min(255, ground + b * a)) * 65536
				+ 0xFF000000
		)
		if i % 5 == 0 then
			near += MIDDLE * (1 - a) + (g / 255) ^ 2.2 * a
			far += MIDDLE * (min(255, ground + g * a) / 255) ^ 2.2
		end
		if i % 16384 == 0 then
			rest()
		end
	end
	local clear = min(1, (look.bright or 1) * far / near)
	for i = 1, N * N do
		local at, a = (i - 1) * 4, tone[i]
		local whole = 1 - clear * (1 - a)
		local own = if whole > 0 then (clear * a / whole) ^ 0.4545 else 0
		buffer.writeu32(
			over,
			at,
			floor(buffer.readu8(over, at) * own)
				+ floor(buffer.readu8(over, at + 1) * own) * 256
				+ floor(buffer.readu8(over, at + 2) * own) * 65536
				+ floor(whole * 255 + 0.5) * 16777216
		)
		if i % 16384 == 0 then
			rest()
		end
	end
	-- What lies deep is a little duller than what the hand rubs.
	local shine, metal = Tiles.SHINE, nil
	local step = N // shine
	local rough = buffer.create(shine * shine * 4)
	for y = 0, shine - 1 do
		for x = 0, shine - 1 do
			local value = 0
			for a = 0, step - 1 do
				value += shade[(y * step + a) * N + x * step + a + 1]
			end
			local gray = floor(math.clamp(look.rough - (value / step - mean) * 0.5, 0, 1) * 255)
			buffer.writeu32(rough, (y * shine + x) * 4, gray * 65793 + 0xFF000000)
		end
	end
	if look.metal then
		metal = buffer.create(Tiles.METAL ^ 2 * 4)
		for i = 0, Tiles.METAL ^ 2 - 1 do
			buffer.writeu32(metal, i * 4, floor(look.metal * 255) * 65793 + 0xFF000000)
		end
	end
	return { size = N, over = over, base = base, normal = normal, rough = rough, metal = metal }
end

return Tiles
