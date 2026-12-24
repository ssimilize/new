--[[
	Bolster's Hollow, to the end (shared/Den has its numbers). Everything that belongs to the room is made in the frame of the cave: +z is the way
	out, the floor at 0. Walls and ribs stand round 0, so that client/Bolster can stretch them: that is how he breathes.
	What others have lost: 5 to 9 high, on y = 0, front +z, one Neon piece each (the light in it).
]]
local Den = require(script.Parent.Parent.Den)
local Hollow = require(script.Parent.Parent.Hollow)
local Skin = require(script.Parent.Parent.Skin)

type Any = any

local toon, felt = Skin.toon, Skin.felt
local INK = 0x2A1838
local WALL, TOP = Hollow.WIDE + 5, Hollow.HIGH + 5
local WELL = Den.WELL
local TAU = 2 * math.pi
local GLOW = 0xFFD27A

local function fract(n: number): number
	return n - math.floor(n)
end

-- Where the ribs are, from the back to the front; between two of them the wall is a cushion.
local RIBS, FIRST, STEP = 7, -45, 14.5

local function big(make: (Any) -> Any): Any
	return { landmark = true, make = make }
end

local function line(Shape: Any, points: { { number } }, thick: number, colour: number, sides: number?): Any
	return Shape.tube(points, thick, { sides = sides or 5, smooth = 2, colour = colour })
end

-- A flat round thing in the x-y plane, front +z.
local function disc(Shape: Any, wide: number, tall: number, colour: number, points: number?): Any
	local out, count = Shape.new(), points or 16
	local middle = out:Vertex(0, 0, 0)
	for i = 1, count do
		local a = i / count * TAU
		out:Vertex(math.cos(a) * wide / 2, math.sin(a) * tall / 2, 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, colour, -1, 0)
	end
	return out:Calm(0.95)
end

-- Without the slivers a pattern leaves where its line runs through a corner.
local function tidy(shape: Any): Any
	local x, y, z, f = shape.x, shape.y, shape.z, shape.f
	local keep = { f = {}, c = {}, k = {}, g = {}, o = {} }
	for i = 1, #f, 3 do
		local a, b, c = f[i], f[i + 1], f[i + 2]
		local ux, uy, uz = x[b] - x[a], y[b] - y[a], z[b] - z[a]
		local vx, vy, vz = x[c] - x[a], y[c] - y[a], z[c] - z[a]
		local long = math.max(ux * ux + uy * uy + uz * uz, vx * vx + vy * vy + vz * vz)
		local area = (uy * vz - uz * vy) ^ 2 + (uz * vx - ux * vz) ^ 2 + (ux * vy - uy * vx) ^ 2
		if area > 4e-4 and area > (long * 8e-3) ^ 2 then
			for e = 0, 2 do
				table.insert(keep.f, f[i + e])
				table.insert(keep.c, shape.c[i + e])
			end
			local t = (i + 2) // 3
			table.insert(keep.k, shape.k[t])
			table.insert(keep.g, shape.g[t])
			table.insert(keep.o, shape.o[t])
		end
	end
	for key, list in keep do
		shape[key] = list
	end
	return shape:Touch()
end

-- ─── The room ────────────────────────────────────────

local function shell(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	local LONG, ROUND = 58, 20
	local rows = {}
	for i = 0, LONG do
		local z = -WALL * math.cos(i / LONG * math.pi)
		local wide = math.sqrt(math.max(0, 1 - (z / WALL) ^ 2))
		local puff = math.abs(math.sin((z - FIRST) / STEP * math.pi)) ^ 0.7
		rows[i] = {}
		for k = 0, ROUND do
			local a = math.rad(-7) + k / ROUND * math.rad(194)
			local more = 1 + 0.05 * puff
			rows[i][k] = out:Vertex(math.cos(a) * WALL * wide * more, math.sin(a) * TOP * wide * more, z)
		end
	end
	for i = 0, LONG - 1 do
		for k = 0, ROUND - 1 do
			out:Quad(rows[i][k], rows[i][k + 1], rows[i + 1][k + 1], rows[i + 1][k], 0xFFFFFF, -1, 0)
		end
	end
	-- Rose below, honey above, darker in the folds beside a rib.
	out:Paint(function(_, y, z)
		local u = math.clamp(y / TOP, 0, 1)
		local mix = Shape.Colour.mix
		local tone = if u < 0.45
			then mix(0xB8435E, 0xE8735C, u / 0.45)
			else mix(0xE8735C, 0xFFB765, (u - 0.45) / 0.55)
		local puff = math.abs(math.sin((z - FIRST) / STEP * math.pi))
		return mix(mix(tone, 0x7A2A55, 0.45), tone, math.clamp(puff * 1.5, 0, 1))
	end)
	if out:Volume() > 0 then
		out:Flip()
	end
	-- A button at the far end: all that is there of him until he is here.
	out:Add(Shape.ball(2.4, 2):Paint(0xFFB765), 0, 6, -WALL * 0.985)
	return { make.Craft.piece(tidy(out):Calm(0.35), "SmoothPlastic", { tile = "plush" }) }
end

local function arch(z: number, far: number, from: number, till: number, steps: number): { { number } }
	local wide = math.sqrt(1 - (z / WALL) ^ 2) * far
	local points = {}
	for i = 0, steps do
		local a = math.rad(from + (till - from) * i / steps)
		points[i + 1] = { math.cos(a) * WALL * wide, math.sin(a) * TOP * wide, z }
	end
	return points
end

-- Round and soft, thick over one's head, thin where they go into the cushions.
local function ribs(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for n = 0, RIBS - 1 do
		out:Add(Shape.tube(arch(FIRST + n * STEP, 0.965, -4, 184, 12), function(t)
			return 1.25 + 1.5 * math.sin(math.clamp(t, 0, 1) * math.pi) ^ 0.7
		end, { sides = 7, smooth = 2, colour = 0xFFE7C2, soft = 180 }))
	end
	out:Paint(function(_, y)
		return Shape.Colour.mix(0xF2A97E, 0xFFEFD0, math.clamp(y / 30, 0, 1))
	end)
	return toon(make, out, 34, 0.3)
end

-- One bead on every rib and a smaller one between; the string of a necklace, and he wears it inside.
local function spine(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for n = 0, RIBS * 2 - 2 do
		local z = FIRST + n * STEP / 2
		local large = n % 2 == 0
		local y = math.sqrt(1 - (z / WALL) ^ 2) * TOP * 0.955
		out:Add(
			Shape.ball(Vector3.new(8.4, 5, 6.6) * (if large then 1 else 0.68), if large then 3 else 2)
				:Paint(if large then 0xFFF4DC else 0xFFC98F)
				:Soft(180),
			0,
			y - (if large then 1.6 else 0.6),
			z
		)
	end
	return toon(make, out, 34, 0.28)
end

-- Little lights from rib to rib. The bulbs are the Neon piece.
local function lights(make: Any): Any
	local Shape = make.Shape
	local cord, bulbs = Shape.new(), Shape.new()
	for n = 0, RIBS - 2 do
		for _, side in { -1, 1 } do
			local a = math.rad(90 - side * (34 + n % 2 * 7))
			local points = {}
			for i = 0, 8 do
				local t = i / 8
				local z = FIRST + (n + t) * STEP
				local wide = math.sqrt(1 - (z / WALL) ^ 2) * 0.925
				points[i + 1] = {
					math.cos(a) * WALL * wide,
					math.sin(a) * TOP * wide - 4.4 * 4 * t * (1 - t),
					z,
				}
			end
			cord:Add(Shape.tube(points, 0.14, { sides = 3, smooth = 1, colour = 0x6B3A5A }))
			for i = 2, 8 do
				local p = points[i]
				bulbs:Add(
					Shape.ball(Vector3.new(1, 1.35, 1), 1)
						:Paint(({ 0xFFD777, 0xFF9E8A, 0xFFE9B8, 0xFFB2CF })[(i + n) % 4 + 1])
						:Soft(180),
					p[1],
					p[2] - 0.8,
					p[3]
				)
			end
		end
	end
	return { make.Craft.piece(cord, "SmoothPlastic"), make.Craft.piece(bulbs, "Neon") }
end

-- ─── The floor ────────────────────────────────────────

local INSETS = { 0.96, 0.84, 0.64, 0.38, 0.13 }

local function cushion(Shape: Any, n: number): Any
	local site, cell = Den.Sites[n], Den.cell(n)
	local out = Shape.new()
	local edge = {}
	for i, p in cell do
		local q = cell[i % #cell + 1]
		local long = math.sqrt((p[1] - q[1]) ^ 2 + (p[2] - q[2]) ^ 2)
		local parts = math.max(1, math.floor(long / 6.5 + 0.5))
		for k = 0, parts - 1 do
			table.insert(edge, { p[1] + (q[1] - p[1]) * k / parts, p[2] + (q[2] - p[2]) * k / parts })
		end
	end
	local colour = site.colour
	local before
	local function ring(share: number, y: number?): { number }
		local now = {}
		for i, p in edge do
			local x, z = site.x + (p[1] - site.x) * share, site.z + (p[2] - site.z) * share
			now[i] = out:Vertex(x, y or Den.height(x, z), z)
		end
		return now
	end
	before = ring(1, -0.3)
	for _, share in INSETS do
		local now = ring(share)
		for i = 1, #edge do
			local k = i % #edge + 1
			out:Quad(before[i], now[i], now[k], before[k], colour, -1, 0)
		end
		before = now
	end
	local middle = out:Vertex(site.x, Den.height(site.x, site.z), site.z)
	for i = 1, #edge do
		out:Triangle(before[i], middle, before[i % #edge + 1], colour, -1, 0)
	end
	if out:Bounds() and select(2, out:Top(site.x, site.z)) == nil then
		out:Flip()
	end
	local pale = Shape.Colour.mix(colour, 0xFFF6E2, 0.72)
	local c, s = math.cos(site.turn), math.sin(site.turn)
	-- One straight cut after another: a field with corners of its own tears between two points of the skin.
	local function stripes(across: boolean, wide: number, gap: number, one: number, other: number?)
		local function at(x: number, z: number): number
			return if across then (z - site.z) * c - (x - site.x) * s else (x - site.x) * c + (z - site.z) * s
		end
		for i = -2, 2 do
			local low = i * (wide + gap) - wide / 2
			if math.abs(low) < 15 then
				out:Split(function(x, _, z)
					return at(x, z) - low
				end, one)
				out:Split(function(x, _, z)
					return at(x, z) - low - wide
				end, other or colour)
			end
		end
	end
	if site.kind == 1 then
		stripes(false, 2.2, 3.6, pale)
	elseif site.kind == 2 then
		stripes(false, 5, 5, Shape.Colour.mix(colour, pale, 0.5))
	elseif site.kind == 3 then
		for i = 1, 8 do
			local a, far = i * 2.4, 1.6 + 2.1 * math.sqrt(i)
			local x, z = site.x + math.cos(a) * far, site.z + math.sin(a) * far
			out:Add(
				Shape.ball(Vector3.new(2, 0.7, 2), 1):Paint(pale):Soft(180),
				x,
				Den.height(x, z) - 0.02,
				z
			)
		end
	end
	-- Deep in the seams, light on top: that is what makes it thick.
	out:Paint(function(_, y, _, _, _, _, was)
		local up = math.clamp(y / site.high, 0, 1)
		return Shape.Colour.mix(
			Shape.Colour.mix(was, 0x5A2350, 0.5),
			Shape.Colour.mix(was, 0xFFF3D6, 0.1),
			up
		)
	end)
	-- The button.
	out:Add(
		Shape.ball(Vector3.new(1.9, 0.9, 1.9), 2):Paint(Shape.Colour.mix(colour, INK, 0.35)):Soft(180),
		site.x,
		Den.height(site.x, site.z) + 0.15,
		site.z
	)
	return out
end

local function floor(part: number): Any
	return big(function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for n in Den.Sites do
			if n // 2 % 2 == part then
				out:Add(tidy(cushion(Shape, n)))
			end
		end
		return felt(make, tidy(out))
	end)
end

-- A cord in every seam, and under it all one dark cloth, open where the shaft is.
local function seams(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	local known = {}
	for n in Den.Sites do
		local cell = Den.cell(n)
		for i, p in cell do
			local q = cell[i % #cell + 1]
			local long = math.sqrt((p[1] - q[1]) ^ 2 + (p[2] - q[2]) ^ 2)
			local x, z = (p[1] + q[1]) / 2, (p[2] + q[2]) / 2
			local key = string.format("%.1f %.1f", x, z)
			if long > 1 and not known[key] and x * x + z * z < 56 * 56 then
				known[key] = true
				out:Add(
					Shape.tube(
						{ { p[1], 0.02, p[2] }, { q[1], 0.02, q[2] } },
						0.42,
						{ sides = 4, colour = 0xFFE9C6, soft = 180 }
					)
				)
			end
		end
	end
	return { make.Craft.piece(out:Calm(0.3), "SmoothPlastic") }
end

-- Three strands, plaited, all the way round the shaft.
local function rim(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for strand = 0, 2 do
		local points = {}
		for i = 0, 43 do
			local a = i / 44 * TAU
			local w = a * 12 + strand * TAU / 3
			local far = WELL.r + 1.2 + math.cos(w) * 0.85
			points[i + 1] = {
				WELL.x + math.cos(a) * far,
				1 + math.sin(w) * 0.6,
				WELL.z + math.sin(a) * far,
			}
		end
		out:Add(Shape.tube(points, 1.05, {
			closed = true,
			sides = 6,
			smooth = 1,
			colour = ({ 0xFFF1D6, 0xF2B33D, 0xE8607F })[strand + 1],
			soft = 180,
		}))
	end
	return { make.Craft.piece(out:Calm(0.3), "SmoothPlastic", { tile = "plush" }) }
end

-- ─── The shaft ────────────────────────────────────────

-- A hundred years, one on top of the other: blankets, folded, and each has its hem.
local LAYERS =
	{ 0xE8607F, 0xF2B33D, 0x3FA7A0, 0xF7E3BD, 0x8C62C4, 0xF08A4B, 0x5AA9E6, 0xD6496B, 0x7DBB57, 0xFFC4A3 }

local function shaft(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	local ROUND = 28
	local before, colours = nil, {}
	local function ring(y: number, more: number, wave: number)
		local now = {}
		for i = 0, ROUND - 1 do
			local a = i / ROUND * TAU
			local far = Den.wide(y) + more + 0.35 * math.sin(a * 5 + wave)
			now[i + 1] = out:Vertex(
				WELL.x + math.cos(a) * far,
				y + 0.7 * math.sin(a * 3 + wave * 1.7),
				WELL.z + math.sin(a) * far
			)
		end
		if before then
			for i = 1, ROUND do
				local k = i % ROUND + 1
				out:Quad(before[i], before[k], now[k], now[i], colours[1], 0.4, 0)
			end
		end
		before = now
	end
	local y, n = 0.4, 0
	while y > -WELL.deep + 3 do
		local tall = 8 + 4 * fract(n * 0.618)
		local dark = math.clamp(-y / WELL.deep, 0, 1) * 0.35
		local colour = Shape.Colour.mix(LAYERS[n % #LAYERS + 1], 0x8E1F4B, dark)
		colours[1] = colour
		ring(y, 1.5, n)
		ring(y - tall * 0.25, 0.4, n)
		colours[1] = Shape.Colour.mix(colour, 0xFFF3DC, 0.6) -- the hem
		ring(y - tall * 0.8, 0.45, n)
		colours[1] = Shape.Colour.mix(colour, INK, 0.45)
		ring(y - tall, 1.7, n)
		y -= tall
		n += 1
	end
	-- And down there it is soft and red.
	local floor_ = out:Vertex(WELL.x, -WELL.deep + 0.5, WELL.z)
	for i = 1, ROUND do
		out:Triangle(before[i], before[i % ROUND + 1], floor_, 0xC22F5C, 0.4, 0)
	end
	if out:Volume() > 0 then
		out:Flip()
	end
	out:Add(Shape.ball(4, 1):Paint(0xC22F5C), WELL.x, -WELL.deep, WELL.z)
	return { make.Craft.piece(tidy(out):Calm(0.35), "SmoothPlastic", { tile = "plush" }) }
end

-- His heart, 21 across, on its back; warm, and it glows. Round 0, for whoever makes it beat.
local function heart(make: Any): Any
	local Shape = make.Shape
	local out = Shape.slab(Shape.Outline.heart(21, 34), 5, { puff = 3.4, rings = 5, colour = 0xFF5E7E })
		:Soft(180)
	out:Paint(function(x, y, z)
		local far = math.sqrt(x * x + y * y)
		return Shape.Colour.mix(0xFFC08A, 0xFF4A78, math.clamp(far / 9 - math.max(0, z) * 0.06, 0, 1))
	end)
	out:Turn(-90, 0, 0)
	return { make.Craft.piece(out, "Neon") }
end

-- A scarf somebody knitted for him and never finished: from the door to the shaft, over its rim and down.
local function scarf(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	local ACROSS = 5
	local COLOUR = { 0xFFF1D6, 0xE24F6A, 0xFFF1D6, 0x3FA7A0, 0xFFF1D6, 0xF2B33D }
	local spots = {}
	for i = 0, 50 do
		table.insert(spots, { 2.6 * math.sin(i * 0.19), 53 - i * 1.16, nil })
	end
	for i = 0, 11 do -- over the edge
		table.insert(
			spots,
			{ 2.6 * math.sin(50 * 0.19 + i * 0.1), WELL.z + Den.wide(0) - 0.55, 1.2 - i * 1.7 }
		)
	end
	local before
	for i, p in spots do
		local now = {}
		for k = 0, ACROSS do
			local x = p[1] + (k / ACROSS - 0.5) * 6.4
			local y, z = p[3], p[2]
			if y then
				z = WELL.z + math.sqrt(math.max(0, (Den.wide(y) - 0.4) ^ 2 - x * x))
			else
				y = math.max(Den.height(x, z), 0.4) + 0.5
			end
			now[k + 1] = out:Vertex(x, y, z)
		end
		if before then
			local colour = COLOUR[(i // 4) % #COLOUR + 1]
			for k = 1, ACROSS do
				out:Quad(before[k], before[k + 1], now[k + 1], now[k], colour, -1, 0)
				out:Quad(now[k], now[k + 1], before[k + 1], before[k], colour, -1, 0) -- and from below
			end
		end
		before = now
	end
	for k = 0, 6 do -- the fringe, and the two needles it still hangs on
		local x = 2.6 * math.sin(50 * 0.19 + 1.1) + (k / 6 - 0.5) * 6
		local z = WELL.z + Den.wide(-18) - 0.7
		out:Add(line(Shape, { { x, -17.2, z }, { x + 0.3, -19, z - 0.2 }, { x, -21, z } }, 0.3, 0xE24F6A, 4))
	end
	return { make.Craft.piece(out:Calm(0.3), "SmoothPlastic", { tile = "plush" }) }
end

-- ─── What others have lost ──────────────────────────────────

local function lamp(make: Any, body: Any, glow: Any, unit: number, more: Any?): Any
	local pieces = toon(make, body, unit, 0.16, more)
	table.insert(pieces, make.Craft.piece(glow, "Neon"))
	return pieces
end

local function jar(make: Any): Any
	local Shape = make.Shape
	-- Of the glass only what one sees of glass: foot, ring, rim, two shines.
	local body = Shape.lathe(
		{ { 0, 0.5 }, { 2.4, 0.5 }, { 2.7, 0.1 }, { 2.2, -0.1 }, { 0, -0.1 } },
		{ sides = 14, smooth = 1, colour = 0xBFEBF2, soft = 60 }
	)
	body:Add(
		Shape.lathe(
			{ { 0, 7.8 }, { 1.9, 7.8 }, { 2.05, 7.3 }, { 1.9, 5.9 }, { 0, 5.9 } },
			{ sides = 14, smooth = 1, colour = 0xD99A5B, soft = 60 }
		)
	)
	local ring = {}
	for i = 0, 15 do
		local a = i / 16 * TAU
		ring[i + 1] = { math.cos(a) * 2.15, 5.9, math.sin(a) * 2.15 }
	end
	body:Add(Shape.tube(ring, 0.32, { closed = true, sides = 5, colour = 0xD9F5F8 }))
	local more = Shape.new()
	for _, p in { { -2.2, 1.2 }, { 2.45, 0.6 } } do
		more:Add(line(Shape, {
			{ p[1], 1.4, p[2] },
			{ p[1] * 1.12, 3, p[2] * 1.1 },
			{ p[1] * 0.96, 4.9, p[2] },
		}, 0.17, 0xFFFFFF))
	end
	local bow = 0xE8607F
	for _, side in { -1, 1 } do
		more:Add(
			Shape.ball(Vector3.new(1.8, 1.2, 0.7), 2):Paint(bow):Turn(0, 0, side * 22):Soft(180),
			side * 1.05,
			5.9,
			2.4
		)
	end
	more:Add(Shape.ball(0.8, 2):Paint(0xFFB4C6), 0, 5.9, 2.6)
	local glow =
		Shape.slab(Shape.Outline.star(5, 1.95, 1.08, 0.5), 1.2, { puff = 0.5, rings = 1, colour = 0xFFE08A })
			:Turn(0, 0, 10)
			:Move(0, 3, 0)
	local pieces = lamp(make, body, glow, 8, more)
	local glass = Shape.lathe(
		{ { 2.5, 0.3 }, { 2.85, 1.4 }, { 2.85, 4 }, { 2.4, 5.2 }, { 2, 5.9 } },
		{ sides = 18, smooth = 1, open = true, colour = 0xD6F6FF, soft = 180 }
	):Outward()
	table.insert(pieces, make.Craft.piece(glass, "SmoothPlastic", { transparency = 0.72, tile = false }))
	return pieces
end

local function teapot(make: Any): Any
	local Shape = make.Shape
	local COAT = 0x4FA9C9
	local body = Shape.lathe({
		{ 0, 0 },
		{ 1.9, 0 },
		{ 2, 0.4 },
		{ 3.5, 1.6 },
		{ 3.7, 3 },
		{ 2.9, 4.5 },
		{ 1.8, 5.1 },
		{ 0, 5.1 },
	}, { sides = 18, smooth = 1, colour = COAT, soft = 70 })
	body:Split(function(_, y)
		return 0.35 - math.abs(y - 3.9)
	end, 0xFFF1D6)
	-- The lid is up: that is where the light looks out.
	body:Add(
		Shape.lathe(
			{ { 0, 1.5 }, { 0.6, 1.3 }, { 0.35, 0.8 }, { 1.2, 0.7 }, { 2, 0 }, { 0, -0.1 } },
			{ sides = 16, smooth = 1, colour = COAT, soft = 70 }
		):Turn(0, 0, -12),
		0,
		6.1,
		0
	)
	body:Add(Shape.tube({ { 3, 2, 0 }, { 4.8, 2.6, 0 }, { 5.4, 4.2, 0 }, { 6.3, 4.8, 0 } }, function(t)
		return 0.95 - 0.4 * t
	end, { sides = 8, smooth = 3, colour = COAT }))
	body:Add(
		Shape.tube(
			{ { -3, 4, 0 }, { -5, 4.4, 0 }, { -5.6, 2.9, 0 }, { -4.6, 1.6, 0 }, { -3.3, 1.5, 0 } },
			0.45,
			{ sides = 7, smooth = 3, colour = 0xFFF1D6 }
		)
	)
	local more = Shape.new()
	for i = 0, 4 do -- a flower on its belly
		local a = i / 5 * TAU
		more:Add(
			Shape.ball(Vector3.new(0.95, 0.95, 0.35), 2):Paint(0xFF9CB8),
			math.cos(a) * 0.72,
			2.3 + math.sin(a) * 0.72,
			3.55
		)
	end
	local glow = Shape.lathe(
		{ { 0, 5.95 }, { 1.75, 5.9 }, { 1.6, 5 }, { 0, 5 } },
		{ sides = 16, colour = GLOW }
	)
	glow:Add(Shape.ball(Vector3.new(0.75, 0.75, 0.4), 2):Paint(0xFFE08A), 0, 2.3, 3.6)
	glow:Add(Shape.ball(1.05, 2):Paint(GLOW), 6.35, 4.95, 0)
	return lamp(make, body, glow, 8, more)
end

local function boot(make: Any): Any
	local Shape = make.Shape
	local COAT = 0xF2B33D
	local body = Shape.tube(
		{ { 0, 7.4, -1 }, { 0, 4.4, -1 }, { 0, 2.1, -0.6 }, { 0, 1.6, 2.6 }, { 0, 1.5, 3.4 } },
		function(t)
			return 1.95 - 0.35 * math.sin(math.clamp(t, 0, 1) * math.pi)
		end,
		{ sides = 11, smooth = 2, cap = "flat", colour = COAT, soft = 180 }
	)
	body:Add(Shape.ball(Vector3.new(4, 3.5, 4), 2):Paint(COAT):Soft(180), 0, 1.6, 3)
	body:Add(
		Shape.slab(
			Shape.Outline.smooth(
				{ { 1.9, -4.8 }, { 2.2, -1 }, { 1.5, 3 }, { -1.5, 3 }, { -2.2, -1 }, { -1.9, -4.8 } },
				3
			),
			0.8,
			{
				round = 0.2,
				steps = 1,
				colour = 0xA85A2A,
			}
		):Turn(-90, 0, 0),
		0,
		0.1,
		0
	)
	local hem = {}
	for i = 0, 9 do
		local a = i / 10 * TAU
		hem[i + 1] = { math.cos(a) * 2, 7.4, -1 + math.sin(a) * 2 }
	end
	body:Add(Shape.tube(hem, 0.45, { closed = true, sides = 6, colour = 0xFFF1D6 }))
	-- Somebody has cut a window into it, with a cross.
	local glow = disc(Shape, 3.2, 2.4, GLOW, 18):Turn(-90, 0, 0):Move(0, 7.5, -1)
	glow:Add(disc(Shape, 1.9, 2.1, GLOW, 16), 0, 4.8, 0.98)
	local more = Shape.new()
	more:Add(Shape.box(Vector3.new(1.9, 0.2, 0.2), { colour = 0xA85A2A }), 0, 4.8, 1.05)
	more:Add(Shape.box(Vector3.new(0.2, 2.1, 0.2), { colour = 0xA85A2A }), 0, 4.8, 1.05)
	return lamp(make, body, glow, 8, more)
end

local function mitten(make: Any): Any
	local Shape = make.Shape
	local COAT = 0xD6496B
	local body = Shape.puff(
		{ { 0, 3.4, 0, 2.5 }, { 0, 5.4, 0, 2.3 }, { 2.4, 4, 0, 1.15 }, { 3.2, 5.1, 0, 1.05 } },
		{ detail = 6, blend = 0.7, colour = COAT }
	)
		:Scale(1, 1, 0.62)
		:Soft(180)
	body:Add(Shape.lathe({ { 0, 1.7 }, { 2.3, 1.6 }, { 2.6, 0.9 }, { 2.3, 0 }, { 0, 0 } }, {
		sides = 18,
		smooth = 1,
		colour = 0xFFF1D6,
		soft = 180,
		wave = function(a: number)
			return 1 + 0.05 * math.sin(a * 9)
		end,
	}):Scale(1, 1, 0.7))
	local more = Shape.new()
	for i = -1, 1 do -- snow, knitted in
		local z = body:Front(i * 1.15, 6.1) or 1
		more:Add(
			Shape.ball(Vector3.new(0.55, 0.55, 0.3), 1):Paint(0xFFF1D6),
			i * 1.15,
			6.1 - 0.35 * math.abs(i),
			z
		)
	end
	local glow = Shape.slab(Shape.Outline.heart(2.5, 20), 0.5, { puff = 0.3, rings = 1, colour = 0xFFC46B })
	return lamp(make, body, glow:Move(-0.1, 4, (body:Front(-0.1, 4) or 1.6) + 0.05), 8, more)
end

local function clock(make: Any): Any
	local Shape = make.Shape
	local COAT = 0x8C62C4
	local body = Shape.lathe(
		{ { 0, 1.1 }, { 2.9, 1.1 }, { 3.3, 0.7 }, { 3.3, -0.7 }, { 2.8, -1.2 }, { 0, -1.3 } },
		{ sides = 24, smooth = 1, colour = COAT, soft = 60 }
	)
		:Turn(90, 0, 0)
		:Move(0, 4.1, 0)
	for _, side in { -1, 1 } do
		body:Add(
			Shape.lathe(
				{ { 0, 1.1 }, { 0.9, 0.8 }, { 1.4, 0 }, { 0, -0.1 } },
				{ sides = 14, smooth = 1, colour = 0xF2B33D, soft = 60 }
			):Turn(0, 0, side * -34),
			side * 2,
			7,
			0
		)
		body:Add(line(Shape, { { side * 1.6, 1.6, 0 }, { side * 2.5, 0, 0 } }, 0.42, 0xF2B33D, 7))
	end
	body:Add(
		line(
			Shape,
			{ { -0.9, 7.2, 0 }, { -0.8, 8.4, 0 }, { 0.8, 8.4, 0 }, { 0.9, 7.2, 0 } },
			0.25,
			0xF2B33D,
			6
		)
	)
	local glow = disc(Shape, 5.2, 5.2, 0xFFE6A6, 24):Move(0, 4.1, 1.16)
	local more = Shape.new()
	for i = 0, 3 do
		local a = i / 4 * TAU
		more:Add(Shape.ball(0.42, 1):Paint(COAT), math.cos(a) * 2, 4.1 + math.sin(a) * 2, 1.2)
	end
	-- Half past something: it has stopped, nobody has to get up. And it is asleep itself.
	more:Add(line(Shape, { { 0, 4.1, 1.3 }, { 0, 5.7, 1.3 } }, 0.16, INK))
	more:Add(line(Shape, { { 0, 4.1, 1.3 }, { 1.05, 4.6, 1.3 } }, 0.2, INK))
	for _, side in { -1, 1 } do
		more:Add(line(Shape, {
			{ side * 1.6, 3.8, 1.28 },
			{ side * 1.15, 3.5, 1.28 },
			{ side * 0.7, 3.8, 1.28 },
		}, 0.13, INK))
		more:Add(disc(Shape, 0.8, 0.5, 0xFF9C9C, 10), side * 1.75, 3.1, 1.25)
	end
	return lamp(make, body, glow, 8, more)
end

-- Upside down, on its thread, and somebody has put a lamp in it.
local function umbrella(make: Any): Any
	local Shape = make.Shape
	local body = Shape.new()
	local ROUND = 24
	local rows = {}
	for i = 0, 5 do
		local t = i / 5
		rows[i] = {}
		for k = 0, ROUND - 1 do
			local a = k / ROUND * TAU
			local fold = 1 - 0.1 * t * math.abs(math.cos(a * 4))
			local far = 6 * math.sin(t * math.pi / 2) * fold
			rows[i][k] =
				body:Vertex(math.cos(a) * far, 3.2 * (1 - math.cos(t * math.pi / 2)), math.sin(a) * far)
		end
	end
	for i = 0, 4 do
		for k = 0, ROUND - 1 do
			local n = (k + 1) % ROUND
			local colour = if k // 3 % 2 == 0 then 0xE8607F else 0xFFF1D6
			body:Quad(rows[i][k], rows[i + 1][k], rows[i + 1][n], rows[i][n], colour, 0.4, 0)
			body:Quad(rows[i][n], rows[i + 1][n], rows[i + 1][k], rows[i][k], colour, 0.4, 0)
		end
	end
	body:Add(line(Shape, { { 0, -1.2, 0 }, { 0, 7, 0 } }, 0.24, 0xA85A2A, 6))
	body:Add(
		line(
			Shape,
			{ { 0, 6.8, 0 }, { 0, 8, 0 }, { 0.7, 8.7, 0 }, { 1.5, 8.2, 0 }, { 1.5, 7.4, 0 } },
			0.34,
			0xF2B33D,
			7
		)
	)
	local glow = Shape.ball(Vector3.new(3.6, 3.2, 3.6), 3):Paint(GLOW):Soft(180):Move(0, 3, 0)
	return { make.Craft.piece(tidy(body):Calm(0.2), "SmoothPlastic"), make.Craft.piece(glow, "Neon") }
end

-- ─── Crumbs ─────────────────────────────────────────

local function biscuit(make: Any): Any
	local Shape = make.Shape
	local out = Shape.slab(
		(function()
			local outline = {}
			for i = 0, 43 do
				local a = i / 44 * TAU
				local far = 5 * (1 + 0.025 * math.sin(a * 11))
				-- Two bites, and one sees every tooth.
				for _, bite in { { 0.75, 4.6, 2.4 }, { 1.75, 4.9, 2 } } do
					local bx, by = math.cos(bite[1]) * bite[2], math.sin(bite[1]) * bite[2]
					local x, y = math.cos(a) * far, math.sin(a) * far
					if (x - bx) ^ 2 + (y - by) ^ 2 < bite[3] ^ 2 then
						local mid = math.sqrt(bx * bx + by * by)
						local da = (a - bite[1] + math.pi) % TAU - math.pi
						local root = bite[3] ^ 2 - (mid * math.sin(da)) ^ 2
						if root > 0 then
							far =
								math.min(far, mid * math.cos(da) - math.sqrt(root) + 0.18 * math.sin(i * 2.6))
						end
					end
				end
				outline[i + 1] = { math.cos(a) * far, math.sin(a) * far }
			end
			return outline
		end)(),
		1.9,
		{ puff = 0.5, rings = 2, colour = 0xE9AE62 }
	):Soft(60)
	out:Paint(function(x, y, z)
		return if math.abs(z) < 0.55
			then 0xFFDDA0
			else Shape.Colour.mix(0xF4C07A, 0xD98F45, math.clamp((x * x + y * y) / 26, 0, 1))
	end)
	local more = Shape.new()
	for i, p in
		{
			{ -2.4, 1.6 },
			{ -0.4, -2.7 },
			{ 1.5, 0.2 },
			{ -3, -1.3 },
			{ 2.6, -2.1 },
			{ -0.8, 0.4 },
			{ -1, 3.6 },
		}
	do
		more:Add(
			Shape.ball(Vector3.new(1.5, 1.25, 1), 2):Paint(0x6A3520):Turn(0, 0, i * 50),
			p[1],
			p[2],
			1.05
		)
	end
	out:Turn(-90, 0, 0):Move(0, 1, 0)
	more:Turn(-90, 0, 0):Move(0, 1, 0)
	return toon(make, out, 9, 0.16, more)
end

-- A fish of a cracker, and somebody has already said sorry to it.
local function cracker(make: Any): Any
	local Shape = make.Shape
	local fish = Shape.Outline.smooth({
		{ 4.4, 0 },
		{ 2.4, 2 },
		{ -0.8, 2.1 },
		{ -2.9, 0.7 },
		{ -4.9, 2.3 },
		{ -4.4, 0 },
		{ -4.9, -2.3 },
		{ -2.9, -0.7 },
		{ -0.8, -2.1 },
		{ 2.4, -2 },
	}, 3)
	local out = Shape.slab(fish, 1.1, { puff = 0.55, rings = 2, colour = 0xF59A3C }):Soft(70)
	local more = Shape.new()
	local function on(thing: Any, x: number, y: number)
		more:Add(thing, x, y, (out:Front(x, y) or 0.8) + 0.05)
	end
	on(disc(Shape, 0.7, 0.8, INK, 10), 2.7, 0.7)
	more:Add(line(Shape, { { 3.7, -0.5, 0.95 }, { 3, -0.9, 1.1 }, { 2.3, -0.6, 1.15 } }, 0.12, INK))
	for _, p in { { 0.8, 0.9 }, { -0.4, -0.6 }, { 0.9, -1.1 }, { -1.5, 0.5 } } do
		on(Shape.box(Vector3.new(0.38, 0.38, 0.3), { colour = 0xFFFFFF }):Turn(0, 0, p[1] * 60), p[1], p[2])
	end
	out:Turn(-78, 0, 0):Move(0, 1.4, 0)
	more:Turn(-78, 0, 0):Move(0, 1.4, 0)
	return toon(make, out, 8, 0.15, more)
end

local function popcorn(make: Any): Any
	local Shape = make.Shape
	local out = Shape.puff({
		{ 0, 1.6, 0, 1.5 },
		{ 1.5, 2, 0.4, 1.2 },
		{ -1.4, 2.2, 0.2, 1.25 },
		{ 0.2, 3.2, -0.3, 1.3 },
		{ 0.3, 1.9, 1.4, 1.1 },
		{ -0.4, 1.8, -1.4, 1.1 },
	}, { detail = 5, blend = 0.14, colour = 0xFFF8E6 }):Soft(180)
	out:Paint(function(_, y, _, _, ny)
		return Shape.Colour.mix(0xFFD98C, 0xFFFBF0, math.clamp(0.25 + ny * 0.5 + y * 0.16, 0, 1))
	end)
	-- The skin it burst out of.
	out:Add(Shape.ball(Vector3.new(1.5, 0.9, 1.3), 2):Paint(0xC97A2C):Turn(0, 0, 24), 1.1, 0.75, 0.9)
	out:Add(Shape.ball(Vector3.new(1.1, 0.7, 0.9), 2):Paint(0xE09A3C):Turn(0, 0, -30), -0.9, 2.9, 0.95)
	return toon(make, out, 6, 0.13)
end

local function crumb(make: Any): Any
	local Shape = make.Shape
	local out = Shape.box(Vector3.new(3.4, 2.5, 3), { round = 0.7, steps = 2, colour = 0xEDB56C })
		:Turn(9, 24, 12)
	out:Lumps(0.35, 1.3)
	out:Add(Shape.ball(Vector3.new(1.3, 1, 1.3), 2):Paint(0x6A3520), 0.5, 1.3, 0.6)
	out:Add(
		Shape.box(Vector3.new(1.1, 0.9, 1), { round = 0.25, steps = 1, colour = 0xEDB56C }):Turn(20, 50, 0),
		2.7,
		-0.9,
		1
	)
	return toon(make, out:Move(0, 1.4, 0), 6, 0.13)
end

-- ─── Who lives here ───────────────────────────────────────

-- The slipper: 11 long, its front +z; a round door in the toe, a window, a thimble for a chimney.
local function slipper(make: Any): Any
	local Shape = make.Shape
	local COAT, WOOL = 0x4E8FD0, 0xFFF4E2
	-- The toe is a hood; behind it one looks in, over a low wall.
	local body = Shape.ball(Vector3.new(6.8, 5.8, 9), 4):Paint(COAT):Soft(180):Move(0, 1.7, 1.5)
	body:Split(function(_, _, z)
		return -0.7 - z
	end, 0x2B5C94)
	body:Warp(function(x, y, z)
		-- What is behind the opening goes down flat: that is the lining.
		if z < -0.7 then
			return x, math.min(y, 0.7), z
		end
		return x, math.max(y, 0.1), z
	end)
	body:Add(Shape.tube({
		{ -2.95, 1.7, 0.2 },
		{ -2.9, 1.5, -2.6 },
		{ -2, 1.5, -4.9 },
		{ 0, 1.6, -5.7 },
		{ 2, 1.5, -4.9 },
		{ 2.9, 1.5, -2.6 },
		{ 2.95, 1.7, 0.2 },
	}, 1.15, { sides = 9, smooth = 2, colour = COAT, soft = 180 }))
	body:Add(
		Shape.slab(
			Shape.Outline.smooth({
				{ 2.9, -6 },
				{ 3.9, -2 },
				{ 3.3, 5.9 },
				{ 0, 7 },
				{ -3.3, 5.9 },
				{ -3.9, -2 },
				{ -2.9, -6 },
			}, 3),
			0.8,
			{ round = 0.25, steps = 1, colour = 0xD98B4E }
		):Turn(-90, 0, 0),
		0,
		0,
		0
	)
	-- Wool all round the opening: up over the hood, down and back along the wall.
	local hem = {}
	for i = 0, 19 do
		local a = i / 20 * TAU
		local back = math.clamp(0.5 - math.sin(a) * 0.5, 0, 1)
		hem[i + 1] = {
			math.cos(a) * 2.95,
			3 + 1.5 * math.sin(a) + 0.12 * math.sin(i * 2.6),
			-0.7 - back ^ 1.5 * 5,
		}
	end
	body:Add(Shape.tube(hem, function(t)
		return 0.85 + 0.16 * math.sin(t * TAU * 9)
	end, { closed = true, sides = 7, smooth = 2, colour = WOOL, soft = 180 }))
	body:Add(
		Shape.lathe(
			{ { 0, 1.7 }, { 0.55, 1.6 }, { 0.75, 0 }, { 0, 0 } },
			{ sides = 12, smooth = 1, colour = 0xC9CFDD, soft = 60 }
		):Turn(0, 0, -10),
		1.4,
		4,
		1.6
	)
	local front = body:Front(0, 1.7) or 5.4
	local more = Shape.new()
	more:Add(disc(Shape, 2.9, 3.1, 0x8A4B2B, 20), 0, 1.75, front + 0.1)
	more:Add(Shape.ball(0.3, 1):Paint(0xF2B33D), 0.55, 1.6, front + 0.3)
	local arch_ = {}
	for i = 0, 10 do
		local a = math.rad(-20 + i / 10 * 220)
		arch_[i + 1] = { math.cos(a) * 1.55, 1.75 + math.sin(a) * 1.65, front + 0.12 }
	end
	more:Add(Shape.tube(arch_, 0.24, { sides = 6, smooth = 1, colour = WOOL }))
	local side = CFrame.new(3.02, 2.6, 0.9)
		* CFrame.Angles(0, math.rad(82), 0)
		* CFrame.Angles(math.rad(-14), 0, 0)
	local glow = Shape.new()
	glow:Add(disc(Shape, 1.6, 1.6, GLOW, 16), side)
	glow:Add(disc(Shape, 1, 0.9, GLOW, 14), 0, 2.3, front + 0.16)
	more:Add(Shape.box(Vector3.new(1.6, 0.16, 0.16), { colour = WOOL }), side * CFrame.new(0, 0, 0.05))
	more:Add(Shape.box(Vector3.new(0.16, 1.6, 0.16), { colour = WOOL }), side * CFrame.new(0, 0, 0.05))
	-- A mat, a very small one.
	more:Add(disc(Shape, 3, 1.6, 0xE8607F, 16):Turn(-90, 0, 0), 0, 0.15, front + 1.2)
	return lamp(make, tidy(body), glow, 10, more)
end

-- Fluff: dust that has slept long enough beside something warm. 3 high without its ears.
local function fluff(glad: boolean)
	return function(make: Any)
		local Shape = make.Shape
		local COAT, PALE = 0xB59AE0, 0xF3E8FF
		local balls = { { 0, 1.7, 0, 1.45 }, { 0, 2.6, 0.1, 1.05 } }
		for i = 0, 6 do -- tufts, all over
			local a, up = i * 2.4, 0.7 + (i * 0.618 % 1) * 2.4
			local far = 1.25 * math.sqrt(math.max(0.12, 1 - ((up - 1.8) / 1.75) ^ 2))
			if math.sin(a) < 0.55 or up < 1.2 then
				table.insert(balls, { math.cos(a) * far, up, math.sin(a) * far, 0.5 })
			end
		end
		local body = Shape.puff(balls, { detail = 4, blend = 0.3, colour = COAT }):Soft(180)
		local more = Shape.new() -- without ink
		body:Split(function(x, y, z)
			return if z < 0.3 then -1 else 0.95 - math.sqrt((x * 0.9) ^ 2 + (y - 1.1) ^ 2)
		end, PALE)
		for _, side in { -1, 1 } do
			body:Add(Shape.tube({
				{ side * 0.5, 3.2, 0 },
				{ side * 0.75, 4.5, -0.1 },
				{ side * 1.5, 5.2, -0.1 },
				{ side * 2, 4.6, 0.1 },
			}, function(t)
				return 0.36 + 0.22 * math.sin(t * math.pi) - 0.12 * t
			end, { sides = 7, smooth = 3, colour = COAT, soft = 180 }))
			more:Add(Shape.ball(Vector3.new(1, 0.6, 1.5), 2):Paint(0x7F63B8):Soft(180), side * 0.65, 0.3, 0.5)
			more:Add(
				Shape.ball(Vector3.new(0.6, 0.85, 0.6), 2):Paint(COAT):Turn(0, 0, side * 40),
				side * 1.5,
				1.7,
				0.6
			)
		end
		more:Add(Shape.ball(1.15, 2):Paint(PALE):Soft(180), 0, 1, -1.6)
		-- Its light: a pea on a straw, held high.
		body:Add(line(Shape, { { 1.7, 1.4, 0.8 }, { 1.95, 3, 0.9 }, { 2.1, 4.1, 0.9 } }, 0.13, 0x7DBB57))
		for _, side in { -1, 1 } do
			local x, y = side * 0.62, 2.35
			local z = (body:Front(x, y) or 1.2) + 0.04
			if glad then
				more:Add(line(Shape, {
					{ x - 0.36, y - 0.12, z },
					{ x - 0.18, y + 0.2, z + 0.05 },
					{ x + 0.18, y + 0.2, z + 0.05 },
					{ x + 0.36, y - 0.12, z },
				}, 0.1, INK))
			else
				more:Add(Shape.ball(Vector3.new(0.78, 0.98, 0.3), 2):Paint(INK):Soft(180), x, y, z - 0.04)
				more:Add(
					Shape.ball(Vector3.new(0.3, 0.34, 0.12), 1):Paint(0xFFFFFF),
					x - 0.13,
					y + 0.2,
					z + 0.1
				)
				more:Add(
					Shape.ball(Vector3.new(0.15, 0.16, 0.1), 1):Paint(0xFFFFFF),
					x + 0.15,
					y - 0.2,
					z + 0.1
				)
			end
			more:Add(
				disc(Shape, 0.55, 0.32, 0xFF8FB0, 12),
				side * 1.05,
				1.95,
				(body:Front(side * 1.05, 1.95) or 1) + 0.06
			)
		end
		local z = (body:Front(0, 1.95) or 1.4) + 0.05
		more:Add(Shape.ball(Vector3.new(0.3, 0.22, 0.2), 1):Paint(0xFF7FA6), 0, 2.12, z)
		if glad then
			local mouth = Shape.new()
			local top = mouth:Vertex(0, 0, 0)
			for i = 0, 8 do
				local a = math.pi + i / 8 * math.pi
				mouth:Vertex(math.cos(a) * 0.34, math.sin(a) * 0.4, 0)
			end
			for i = 1, 8 do
				mouth:Triangle(top, top + i, top + i + 1, 0x8E2348, -1, 0)
			end
			more:Add(mouth:Calm(0.9), 0, 1.95, z + 0.05)
		else
			for _, side in { -1, 1 } do
				more:Add(line(Shape, {
					{ 0, 1.96, z },
					{ side * 0.12, 1.84, z },
					{ side * 0.27, 1.93, z },
				}, 0.055, INK, 4))
			end
		end
		local glow = Shape.ball(0.95, 2):Paint(0xD9FF8A):Soft(180):Move(2.12, 4.55, 0.9)
		return lamp(make, body, glow, 5, more)
	end
end

-- One of a hundred lost socks, 18 long, flat enough to jump on: hem, heel, toe, stripes, and one darned place.
local function sock(coat: number, bright: number, pale: number)
	return function(make: Any)
		local Shape = make.Shape
		-- Seen from above: the hem at +z, the foot to the right. As a drawing first (x, y), then laid down.
		local outline = Shape.Outline.smooth({
			{ -3.6, 9 },
			{ 3.6, 9 },
			{ 3.4, 4 },
			{ 3.5, 0.4 },
			{ 5.4, -1.4 },
			{ 9.4, -2 },
			{ 11.4, -4.6 },
			{ 9.6, -7.8 },
			{ 4, -8.6 },
			{ -1.4, -8.4 },
			{ -4.3, -5.8 },
			{ -3.7, -1 },
			{ -3.4, 4 },
		}, 2)
		local out = Shape.slab(outline, 0.8, { puff = 3.4, rings = 3, colour = coat }):Soft(180)
		out:Split(function(_, y)
			return y - 6.4
		end, pale)
		for i = 0, 1 do
			local low = 1 + i * 2.8
			out:Split(function(_, y)
				return y - low
			end, function(_, y, _, _, _, _, was)
				return if y < 6.41 then pale else was
			end)
			out:Split(function(_, y)
				return y - low - 1.3
			end, function(_, y, _, _, _, _, was)
				return if y < 6.41 then coat else was
			end)
		end
		out:Split(function(x, y)
			return (x - 7.8) - (y + 5) * 0.3
		end, bright)
		out:Split(function(x, y)
			return -(x + 0.4) * 0.75 - (y + 5.6) * 0.66
		end, function(_, y, _, _, _, _, was)
			return if y < -2 then bright else was
		end)
		local more = Shape.new()
		for i = -2, 2 do -- the ribs of the hem
			local points = {}
			for k = 0, 3 do
				local x, y = i * 1.35, 6.6 + k * 0.75
				points[k + 1] = { x, y, (out:Front(x, y) or 1) + 0.02 }
			end
			more:Add(line(Shape, points, 0.12, Shape.Colour.mix(pale, coat, 0.45), 4))
		end
		-- One place is darned, and not very well.
		local z = (out:Front(3, -5) or 2.5) + 0.02
		more:Add(
			Shape.box(Vector3.new(3, 2.6, 0.16), { round = 0.07, steps = 1, colour = 0xF2B33D })
				:Turn(0, 0, 14),
			3,
			-5,
			z
		)
		for i = 0, 3 do
			local x = 1.9 + i * 0.75
			more:Add(
				line(Shape, { { x, -3.4 + i * 0.18, z }, { x + 0.1, -4.2 + i * 0.18, z + 0.1 } }, 0.1, INK, 4)
			)
			more:Add(
				line(Shape, { { x, -5.9 + i * 0.18, z + 0.1 }, { x + 0.1, -6.7 + i * 0.18, z } }, 0.1, INK, 4)
			)
		end
		out:Turn(-90, 0, 0):Scale(1, 1, -1)
		more:Turn(-90, 0, 0):Scale(1, 1, -1)
		return toon(make, out:Outward():Move(0, 2.3, 0), 14, 0.24, more:Outward():Move(0, 2.3, 0))
	end
end

return {
	["bolster/shell"] = big(shell),
	["bolster/ribs"] = big(ribs),
	["bolster/spine"] = big(spine),
	["bolster/lights"] = big(lights),
	["bolster/floor1"] = floor(0),
	["bolster/floor2"] = floor(1),
	["bolster/seams"] = big(seams),
	["bolster/rim"] = big(rim),
	["bolster/shaft"] = big(shaft),
	["bolster/heart"] = big(heart),
	["bolster/scarf"] = big(scarf),
	["bolster/jar"] = jar,
	["bolster/teapot"] = teapot,
	["bolster/boot"] = boot,
	["bolster/mitten"] = mitten,
	["bolster/clock"] = clock,
	["bolster/umbrella"] = umbrella,
	["bolster/biscuit"] = biscuit,
	["bolster/cracker"] = cracker,
	["bolster/popcorn"] = popcorn,
	["bolster/crumb"] = crumb,
	["bolster/slipper"] = big(slipper),
	["bolster/fluff"] = fluff(false),
	["bolster/fluff_glad"] = fluff(true),
	["bolster/sock1"] = sock(0xE8607F, 0xF7C04A, 0xFFF1D6),
	["bolster/sock2"] = sock(0x3FA7A0, 0xE8607F, 0xFFF1D6),
}
