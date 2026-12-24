--[[
	Feast: what the things of Blossom Shrine are made of: lacquered wood, curved roofs, straw rope with paper lightning,
	lanterns, blossoms, the face of a fox. A helper of the recipes in Kit/, no recipe itself. `Shape`, `Craft` from `make`.
	Everything faces +z.
]]

local Skin = require(script.Parent.Skin)

type Any = any

local Feast = {}

Feast.INK = 0x2A1638
Feast.LACQUER, Feast.WINE = 0xEE3B2B, 0xB01E33
Feast.INDIGO, Feast.NIGHT = 0x3F3A92, 0x2C2766
Feast.GOLD, Feast.PAPER, Feast.FLAME = 0xFFC23D, 0xFFF3DF, 0xFF7430
Feast.BLOSSOM, Feast.PALE, Feast.DEEP = 0xFF84BE, 0xFFC4E0, 0xF04C92
Feast.WOOD, Feast.BARK = 0xC98254, 0x6A4364
Feast.STONE, Feast.MOSS = 0xA7A0D6, 0x59B58A
Feast.STRAW = 0xF6D98C
Feast.FOXFIRE = 0x6FE9FF
Feast.SNOW, Feast.COLD = 0xFFFAF2, 0xD9CDF4

local cos, sin, pi = math.cos, math.sin, math.pi
local V = Vector3.new

-- A flat disc that faces +z, drawn as it is.
function Feast.disc(Shape: Any, wide: number, high: number, colour: any, points: number?): Any
	local out = Shape.new()
	local middle = out:Vertex(0, 0, 0)
	local count = points or 12
	for i = 1, count do
		local a = i / count * 2 * pi
		out:Vertex(cos(a) * wide / 2, sin(a) * high / 2, 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, Shape.Colour.of(colour), -1, 0)
	end
	return out:Calm(0.95)
end

-- Any outline (counter-clockwise, seen from +z) as a painted thing with one side only; `high` > 0 bulges it a little.
function Feast.leaf(Shape: Any, outline: { { number } }, colour: any, high: number?): Any
	local out = Shape.new()
	local count, x, y = #outline, 0, 0
	for _, p in outline do
		x, y = x + p[1] / count, y + p[2] / count
	end
	local of = Shape.Colour.of(colour)
	for _, p in outline do
		out:Vertex(p[1], p[2], 0)
	end
	local bulge = high or 0
	if bulge > 0 then
		for _, p in outline do
			out:Vertex(x + (p[1] - x) * 0.72, y + (p[2] - y) * 0.72, bulge)
		end
	end
	local middle = out:Vertex(x, y, bulge * 1.25)
	for i = 1, count do
		local n = i % count + 1
		if bulge > 0 then
			out:Quad(i, n, count + n, count + i, of, -1, 0)
			out:Triangle(middle, count + i, count + n, of, -1, 0)
		else
			out:Triangle(middle, i, n, of, -1, 0)
		end
	end
	return out:Calm(0.92):Minor()
end

-- The print of a paw, `size` across: the crest of this place, and what a blossom turns into.
function Feast.paw(Shape: Any, size: number, colour: any, fine: number?): Any
	local out = Feast.disc(Shape, size * 0.56, size * 0.46, colour, fine or 12):Move(0, -size * 0.16, 0)
	for i = 0, 3 do
		local a = math.rad(150 - i * 40)
		out:Add(
			Feast.disc(Shape, size * 0.23, size * 0.3, colour, if fine then 16 else 8)
				:Turn(0, 0, math.deg(a) - 90),
			cos(a) * size * 0.38,
			sin(a) * size * 0.36 + size * 0.02,
			0
		)
	end
	return out:Minor()
end

-- A line of ink, thick in the middle.
function Feast.line(Shape: Any, points: { { number } }, thick: number, colour: any?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], p[3] or 0 }
	end
	return Shape.tube(list, function(share)
		return thick * (0.45 + 0.55 * sin(share * pi))
	end, { sides = 4, smooth = 2, colour = colour or Feast.INK, soft = 180 })
		:Calm(0.95)
		:Minor()
end

-- Straw rope from one point to another that hangs through, thicker in the middle; with paper lightning and tassels.
function Feast.rope(Shape: Any, half: number, y: number, sag: number, thick: number, papers: number?): Any
	local points = {}
	for i = 0, 8 do
		local u = i / 4 - 1
		points[i + 1] = { u * half, y - sag * (1 - u * u), 0 }
	end
	local rope = Shape.tube(points, function(share)
		return thick * (0.55 + 0.6 * sin(share * pi))
	end, { sides = 5, smooth = 1, colour = Feast.STRAW })
	rope:Split(function(x, py, z)
		return sin(x / thick * 1.9 + math.atan2(z, py - y + sag * (1 - (x / half) ^ 2)) * 1.0) - 0.45
	end, 0xD9A552)
	local hung = Shape.new() -- without ink: thin things
	local count = papers or 3
	for i = 1, count do
		local u = (i - (count + 1) / 2) / count * 1.5
		hung:Add(Feast.bolt(Shape, thick * 4.6), u * half, y - sag * (1 - u * u) - thick * 0.6, thick * 0.55)
	end
	for i = 1, count - 1 do
		local u = (i - count / 2) / count * 1.5
		hung:Add(
			Shape.lathe({
				{ 0, 0 },
				{ thick * 0.4, -thick * 0.2 },
				{ thick * 0.35, -thick * 0.6 },
				{ thick * 0.85, -thick * 3 },
				{ 0, -thick * 2.8 },
			}, { sides = 6, colour = Feast.STRAW }),
			u * half,
			y - sag * (1 - u * u) - thick * 0.6,
			0
		)
	end
	return rope, hung:Calm(0.8):Minor()
end

-- A folded strip of white paper in the shape of lightning, hanging down from the origin.
function Feast.bolt(Shape: Any, long: number): Any
	local a = long / 4
	local line = {
		{ 0.5 * a, 0 },
		{ -0.5 * a, 0 },
		{ -0.5 * a, -1.1 * a },
		{ -0.05 * a, -1.1 * a },
		{ -0.05 * a, -2.1 * a },
		{ 0.4 * a, -2.1 * a },
		{ 0.4 * a, -3.5 * a },
		{ 1.4 * a, -3.1 * a },
		{ 1.4 * a, -1.55 * a },
		{ 0.95 * a, -1.55 * a },
		{ 0.95 * a, -0.75 * a },
		{ 0.5 * a, -0.75 * a },
	}
	return Shape.slab(line, a * 0.16, { colour = 0xFFFFFF })
end

-- Paper with a flame behind it, its middle at height 0, `h` to its tips: Neon has no shade of its own, so its roundness is
-- painted: deep at the caps, light around the flame, every second fold a little darker.
function Feast.glow(Shape: Any, shape: Any, h: number, colour: any, light: any, folds: number?): Any
	local rim = 0xA8281C
	return shape:Paint(function(x, y, z)
		local u = math.clamp(math.abs(y / h + 0.12), 0, 1)
		local fold = math.floor((math.atan2(z, x) / (2 * pi) + 1) * (folds or 8) + 0.5) % 2
		local warm = Shape.Colour.mix(light, colour, math.clamp(u * 1.5 - 0.1 + fold * 0.22, 0, 1))
		return Shape.Colour.mix(warm, rim, math.clamp(u * 1.7 - 0.8, 0, 0.85))
	end)
end

--[[
	A lantern of paper, its middle at the origin: caps of dark wood, ribs, a tassel. -> what is lit, what is not.
	round = true: a ball; else a long one. mark: a paw on its front.
]]
function Feast.lantern(Shape: Any, size: number, options: any?): (Any, Any)
	local o = options or {}
	local r, h = size * (if o.round then 0.58 else 0.42), size * (if o.round then 0.5 else 0.62)
	local ribs = o.ribs or 5
	local line = {}
	for i = 0, ribs * 2 do
		local u = i / (ribs * 2) * 2 - 1
		local out = r * math.sqrt(math.max(1 - (math.abs(u) * 0.8) ^ (if o.round then 2 else 3.2), 0))
		line[i + 1] = { out * (if i % 2 == 0 then 0.94 else 1.02), u * h }
	end
	local body = Shape.lathe(line, { sides = o.sides or 12, colour = o.colour or Feast.FLAME, open = true })
		:Outward()
	Feast.glow(Shape, body, h, o.colour or Feast.FLAME, o.light or 0xFFA63E, o.sides or 12)
	local dark = Shape.new()
	for side = -1, 1, 2 do
		dark:Add(
			Shape.lathe({
				{ 0, -size * 0.09 },
				{ r * 0.66, -size * 0.09 },
				{ r * 0.7, size * 0.07 },
				{ 0, size * 0.09 },
			}, { sides = o.caps or 8, colour = Feast.NIGHT }),
			0,
			side * (h + size * 0.02),
			0
		)
	end
	if o.tassel ~= false then
		dark:Add(
			Shape.lathe({
				{ 0, 0 },
				{ size * 0.07, -size * 0.05 },
				{ size * 0.05, -size * 0.14 },
				{ size * 0.13, -size * 0.5 },
				{ 0, -size * 0.46 },
			}, { sides = 6, colour = Feast.LACQUER }),
			0,
			-h - size * 0.08,
			0
		)
	end
	if o.mark then
		local z = body:Front(0, 0)
		dark:Add(Feast.paw(Shape, size * 0.5, o.mark), 0, 0, (z or r) + size * 0.05)
	end
	return body, dark
end

--[[
	A roof over a square of `wide`, its eaves at height 0, `high` to the ridge: corners that sweep up, tiles as ribs, gold at
	the tips, red rafters underneath, because from below that is all one sees.
]]
function Feast.roof(Shape: Any, wide: number, high: number, options: any?): Any
	local o = options or {}
	local half = wide / 2
	local steps = o.steps or 5
	local line = {
		{ 0, -high * 0.12 },
		{ half * 0.55, -high * 0.12 },
		{ half * 0.98, -high * 0.05, true },
		{ half, high * 0.05, true },
	}
	for i = 1, steps do
		local u = i / steps
		table.insert(line, { half * (1 - u * (1 - (o.top or 0.36))), high * (0.05 + 0.95 * u ^ 1.7) })
	end
	table.insert(line, { 0, high })
	local roof = Shape.lathe(line, { sides = o.sides or 24, colour = o.colour or Feast.INDIGO })
	local lift = o.lift or high * 0.55
	roof:Warp(function(x, y, z)
		local r = math.sqrt(x * x + z * z)
		if r < 1e-4 then
			return x, y, z
		end
		-- A circle becomes a square with its sides drawn in, and the corners rise.
		local c, s = math.abs(x / r), math.abs(z / r)
		local corner = 2 * c * s -- 1 on the diagonal
		local out = 1 / math.max(c, s)
		out = 1 + (out - 1) * 1.12 * corner ^ 0.25 - 0.05 * (1 - corner)
		local share = r / half
		return x * out, y + lift * corner ^ 5 * share ^ 3, z * out
	end)
	-- Underneath pale boards with rafters of lacquer, the edge gold: from below that is the whole roof.
	roof:Split(function(_, _, _, _, ny)
		return -ny - 0.3
	end, o.under or 0xFFDDB8)
	roof:Split(function(x, _, z, _, ny)
		return if ny < 0.2 then math.max(math.abs(x), math.abs(z)) - half * 0.93 else -1
	end, Feast.GOLD)
	-- Tiles: ribs that run down.
	if o.tiles ~= 0 then
		roof:Split(function(x, _, z, _, ny)
			if ny < 0.1 then
				return -1
			end
			local along = if math.abs(x) > math.abs(z)
				then z / math.max(math.abs(x), 1)
				else x / math.max(math.abs(z), 1)
			return sin(along * pi * (o.tiles or 7)) - 0.72
		end, o.rib or 0x5D58BE)
	end
	local rafters = Shape.new()
	local count = o.rafters or 6
	local thick = wide * 0.022
	for side = 0, 3 do
		for k = 1, count do
			local along = (k - (count + 1) / 2) / count * wide * 0.72
			rafters:Add(
				Shape.box(V(thick, thick * 1.3, half * 0.62), { colour = Feast.LACQUER })
					:Move(along, -high * 0.12 - thick * 0.2, half * 0.62)
					:Turn(0, side * 90, 0)
			)
		end
	end
	return roof, rafters:Calm(0.8):Minor()
end

--[[
	A red gate: `wide` between the feet, `high`, posts of `thick`. The upper beam ends in the ears of a fox, on the plaque
	stands a paw. -> the wood (for Craft), { x, y } where lanterns can hang.
]]
function Feast.gate(
	Shape: Any,
	wide: number,
	high: number,
	thick: number,
	options: any?
): (Any, { { number } })
	local o = options or {}
	local half = wide / 2
	local gate = Shape.new()
	for side = -1, 1, 2 do
		local post = Shape.tube({
			{ side * half * 1.05, 0, 0 },
			{ side * half, high * 0.5, 0 },
			{ side * half * 0.95, high * 0.93, 0 },
		}, function(share)
			return thick * (0.56 - 0.1 * share)
		end, { sides = o.sides or 8, smooth = 1, cap = "flat", colour = Feast.LACQUER })
		gate:Add(post)
		gate:Add(
			Shape.lathe({
				{ thick * 0.7, 0 },
				{ thick * 0.74, thick * 0.25 },
				{ thick * 0.67, high * 0.085 },
				{ 0, high * 0.085 },
			}, { sides = 8, colour = Feast.NIGHT }),
			side * half * 1.05,
			0,
			0
		)
		gate:Add(
			Shape.lathe({
				{ 0, 0 },
				{ thick * 0.72, 0 },
				{ thick * 0.72, thick * 0.24 },
				{ 0, thick * 0.24 },
			}, { sides = 8, colour = Feast.GOLD }),
			side * half * 1.045,
			high * 0.085,
			0
		)
	end
	for side = -1, 1, 2 do
		-- A band of dark lacquer between two rims of gold: from near, a post is not just a red wall.
		local r = thick * 0.67
		local band = Shape.lathe({
			{ r * 0.8, 0 },
			{ r * 1.1, thick * 0.08 },
			{ r * 1.1, thick * 0.3 },
			{ r, thick * 0.34 },
			{ r, thick * 1.5 },
			{ r * 1.1, thick * 1.54 },
			{ r * 1.1, thick * 1.76 },
			{ r * 0.8, thick * 1.84 },
		}, { sides = 8, open = true, colour = Feast.GOLD }):Outward()
		band:Paint(Feast.NIGHT, function(_, y)
			return y > thick * 0.36 and y < thick * 1.48
		end)
		gate:Add(band, side * half * 1.012, high * 0.36, 0)
	end
	-- The beam that goes through the posts, with wedges.
	gate:Add(
		Shape.box(V(wide * 1.3, thick * 0.82, thick * 0.62), { round = thick * 0.1, colour = Feast.LACQUER }),
		0,
		high * 0.75,
		0
	)
	for side = -1, 1, 2 do
		gate:Add(
			Shape.box(
				V(thick * 0.24, thick * 0.96, thick * 0.76),
				{ round = thick * 0.05, colour = Feast.GOLD }
			),
			side * wide * 0.655,
			high * 0.75,
			0
		)
	end
	-- Two beams on top that swing up.
	local function swing(reach: number, tall: number, deep: number, colour: any, ears: boolean?): Any
		local top, low = {}, {}
		local n = 12
		for i = 0, n do
			local u = i / n * 2 - 1
			local a = math.abs(u)
			local bow = thick * (0.95 * a ^ 2.4)
			local x = u * reach * (1 + (if ears then 0.05 else 0) * a)
			table.insert(low, { x * (if ears then 0.955 else 1), bow - tall / 2 })
			local ear = if ears and a > 0.8 then thick * 1.5 * ((a - 0.8) / 0.2) ^ 1.6 else 0
			table.insert(top, 1, { x, bow + tall / 2 + ear })
		end
		local outline = low
		for _, p in top do
			table.insert(outline, p)
		end
		return Shape.slab(outline, deep, { colour = colour })
	end
	gate:Add(swing(wide * 0.7, thick * 0.78, thick * 0.8, Feast.LACQUER), 0, high * 0.92, 0)
	local crown = swing(wide * 0.8, thick * 0.7, thick * 1.35, Feast.INDIGO, true)
	crown:Split(function(x)
		return math.abs(x) - wide * 0.735
	end, Feast.GOLD)
	gate:Add(crown, 0, high * 0.92 + thick * 0.72, 0)
	-- The plaque.
	local plaque = high * 0.15
	gate:Add(
		Shape.box(V(plaque * 1.02, plaque * 1.12, thick * 0.5), { round = thick * 0.08, colour = Feast.GOLD }),
		0,
		high * 0.835,
		thick * 0.32
	)
	gate:Add(
		Shape.box(V(plaque * 0.78, plaque * 0.88, thick * 0.5), { colour = Feast.NIGHT }):Minor(),
		0,
		high * 0.835,
		thick * 0.4
	)
	return gate, { { half * 0.62, high * 0.75 - thick * 0.45 }, { wide * 0.6, high * 0.75 - thick * 0.45 } }
end

-- The paw on the plaque: added after the craft, without ink.
function Feast.crest(Shape: Any, high: number, thick: number, colour: any?): Any
	local out = Feast.paw(Shape, high * 0.105, colour or Feast.PAPER)
	return out:Move(0, high * 0.837, thick * 0.68)
end

-- A blossom of five petals that faces +z, `size` across.
function Feast.blossom(Shape: Any, size: number, options: any?): Any
	local o = options or {}
	local out = Shape.new()
	local r = size / 2
	local petal = Shape.slab(
		Shape.Outline.smooth({
			{ 0, r * 0.06 },
			{ r * 0.3, r * 0.4 },
			{ r * 0.36, r * 0.78 },
			{ r * 0.16, r },
			{ 0, r * 0.86 },
			{ -r * 0.16, r },
			{ -r * 0.36, r * 0.78 },
			{ -r * 0.3, r * 0.4 },
		}, 1),
		size * 0.04,
		{ puff = size * (o.puff or 0.05), rings = 1, colour = o.colour or Feast.BLOSSOM }
	)
	petal:Split(function(x, y)
		return r * 0.42 - math.sqrt(x * x + y * y)
	end, o.deep or Feast.DEEP)
	for i = 0, 4 do
		out:Add(petal:Clone():Turn(-10, 0, i * 72), 0, 0, 0)
	end
	out:Add(Feast.disc(Shape, size * 0.2, size * 0.2, Feast.GOLD, 8):Minor(), 0, 0, size * 0.09)
	return out
end

-- A blossom drawn as a crest, `size` across, flat, facing +z: five petals with a notch, a pale line between them, a pale heart.
function Feast.bloom(Shape: Any, size: number, colour: any, pale: any): Any
	local out = Shape.new()
	local r = size / 2
	for i = 0, 4 do
		out:Add(Feast.leaf(Shape, {
			{ 0, r * 0.2 },
			{ r * 0.34, r * 0.46 },
			{ r * 0.42, r * 0.74 },
			{ r * 0.2, r * 1.0 },
			{ 0, r * 0.84 },
			{ -r * 0.2, r * 1.0 },
			{ -r * 0.42, r * 0.74 },
			{ -r * 0.34, r * 0.46 },
		}, colour):Turn(0, 0, i * 72))
		out:Add(
			Feast.leaf(Shape, {
				{ -r * 0.05, r * 0.24 },
				{ r * 0.05, r * 0.24 },
				{ r * 0.03, r * 0.6 },
				{ -r * 0.03, r * 0.6 },
			}, pale):Turn(0, 0, i * 72),
			0,
			0,
			r * 0.03
		)
	end
	return out
end

-- A flat blossom that faces +z, cheap enough to strew: 20 triangles.
function Feast.flower(Shape: Any, size: number, colour: any?, deep: any?): Any
	local out = Shape.new()
	local of = Shape.Colour.of
	local pink, red = of(colour or Feast.PALE), of(deep or Feast.DEEP)
	local r = size / 2
	local middle = out:Vertex(0, 0, r * 0.12)
	for i = 0, 4 do
		local a = math.rad(90 + i * 72)
		local function at(turn: number, far: number, z: number): number
			return out:Vertex(cos(a + turn) * far * r, sin(a + turn) * far * r, z * r)
		end
		local root, left, right = at(0, 0.3, 0.12), at(0.5, 0.78, 0.2), at(-0.5, 0.78, 0.2)
		local tipLeft, tipRight, notch = at(0.24, 1.04, 0.3), at(-0.24, 1.04, 0.3), at(0, 0.88, 0.26)
		out:Triangle(root, right, tipRight, pink, -1, 0)
		out:Triangle(root, tipRight, notch, pink, -1, 0)
		out:Triangle(root, notch, tipLeft, pink, -1, 0)
		out:Triangle(root, tipLeft, left, pink, -1, 0)
		out:Triangle(middle, right, root, red, -1, 0)
		out:Triangle(middle, root, left, red, -1, 0)
	end
	return out:Calm(0.9):Minor()
end

-- A cloud of blossoms: round bunches, each with its own light side and its own deep one, flowers strewn on it. balls = the
-- large ones, small ones are put around them. -> body, flowers and the field of the skin (both for after the craft).
function Feast.crown(Shape: Any, balls: { { number } }, options: any?): (Any, Any, any)
	local o = options or {}
	local seed = o.seed or 1
	local lumps = {}
	for i, b in balls do
		table.insert(lumps, { b[1], b[2], b[3], b[4] * 0.88 })
		local count = o.lumps or 3
		for k = 1, count do
			local h = 0.62 - 1.05 * (k - 0.5) / count
			local a = k * 2.4 + i * 1.3 + seed
			local flat = math.sqrt(1 - h * h)
			local far = b[4] * 0.74
			table.insert(lumps, {
				b[1] + cos(a) * flat * far,
				b[2] + h * far,
				b[3] + sin(a) * flat * far,
				b[4] * (0.46 + 0.07 * sin(k * 4 + seed)),
			})
		end
	end
	local size = balls[1][4]
	local field = Skin.field(lumps, size * 0.012)
	for _, lump in lumps do
		lump[5] = o.body or 0xFFA4CD -- one mostly flies below them: a deep underside reads grey
	end
	local body = Shape.bunch(lumps, { detail = o.detail or 3 })
	for _, lump in lumps do
		lump[5] = nil
	end
	body:Plain("ball"):Soft(70)
	Skin.smooth(body, field, size * 0.05)
	body:Split(function(x, _, z, nx, ny, nz)
		return ny * 0.8 - nx * 0.35 + nz * 0.3 - 0.5 + 0.16 * math.noise(x * 4 / size, z * 4 / size, seed)
	end, Feast.PALE)
	local strewn = Shape.new()
	local flowerSize = o.flower or 2.6
	for i, at in
		body:Spots(o.flowers or 14, seed, {
			where = function(_, _, _, _, ny)
				return ny > -0.8
			end,
		})
	do
		local flower = Feast.flower(
			Shape,
			flowerSize * (0.7 + 0.6 * ((i * 0.618) % 1)),
			if i % 3 == 0 then 0xFFFFFF else Feast.PALE,
			if i % 2 == 0 then Feast.DEEP else Feast.LACQUER
		)
		flower
			:Turn(0, 0, i * 47)
			:Turn(-math.deg(math.asin(math.clamp(at[5], -1, 1))), math.deg(math.atan2(at[4], at[6])), 0)
		strewn:Add(flower, at[1] + at[4] * 0.25, at[2] + at[5] * 0.25, at[3] + at[6] * 0.25)
	end
	return body, strewn, field
end

-- A small gate for rows of many: 12 wide, 14 high if `s` = 1. Faces +z.
function Feast.arch(Shape: Any, s: number): Any
	local gate = Shape.new()
	for side = -1, 1, 2 do
		gate:Add(Shape.tube({ { side * 5 * s, 0, 0 }, { side * 4.6 * s, 12.4 * s, 0 } }, 0.72 * s, {
			sides = 6,
			cap = "flat",
			colour = Feast.LACQUER,
		}))
		gate:Add(Shape.box(V(2, 1.9, 2) * s, { colour = Feast.NIGHT }), side * 5 * s, 0.9 * s, 0)
	end
	gate:Add(Shape.box(V(12.6, 1, 0.9) * s, { colour = Feast.LACQUER }), 0, 9.7 * s, 0)
	local top, low = {}, {}
	for i = 0, 6 do
		local u = i / 3 - 1
		local a = math.abs(u)
		table.insert(low, { u * 7.3 * s, (1.1 * a ^ 2.2 - 0.6) * s })
		table.insert(top, 1, { u * 7.9 * s, (1.1 * a ^ 2.2 + 0.9 + (if a > 0.9 then 1.3 else 0)) * s })
	end
	for _, p in top do
		table.insert(low, p)
	end
	gate:Add(Shape.slab(low, 1.9 * s, { colour = Feast.INDIGO }), 0, 12.9 * s, 0)
	return gate
end

-- A round eye that faces +z: white, a large dark pupil, two lights. look = { x, y } from -1 to 1.
function Feast.eye(Shape: Any, size: number, look: { number }?, iris: any?): Any
	local out = Feast.disc(Shape, size * 1.22, size * 1.3, Feast.INK, 14)
	local x, y = (look and look[1] or 0) * size * 0.16, (look and look[2] or 0) * size * 0.16
	out:Add(Feast.disc(Shape, size, size * 1.08, 0xFFFFFF, 14), 0, 0, size * 0.04)
	if iris then
		out:Add(Feast.disc(Shape, size * 0.74, size * 0.8, iris, 12), x, y, size * 0.08)
	end
	out:Add(Feast.disc(Shape, size * 0.52, size * 0.6, Feast.INK, 12), x, y, size * 0.12)
	out:Add(
		Feast.disc(Shape, size * 0.22, size * 0.24, 0xFFFFFF, 8),
		x - size * 0.13,
		y + size * 0.16,
		size * 0.16
	)
	return out:Minor()
end

-- A shut eye that smiles.
function Feast.smile(Shape: Any, size: number, thick: number): Any
	return Feast.line(Shape, {
		{ -size / 2, -size * 0.16 },
		{ -size * 0.2, size * 0.18 },
		{ size * 0.2, size * 0.18 },
		{ size / 2, -size * 0.16 },
	}, thick)
end

-- An open mouth with a tongue that hangs out: at the origin, facing +z.
function Feast.tongue(Shape: Any, wide: number, long: number): Any
	local out = Feast.leaf(
		Shape,
		Shape.Outline.smooth({
			{ -wide * 0.5, wide * 0.14 },
			{ -wide * 0.34, -wide * 0.3 },
			{ 0, -wide * 0.42 },
			{ wide * 0.34, -wide * 0.3 },
			{ wide * 0.5, wide * 0.14 },
			{ 0, wide * 0.04 },
		}, 2),
		0x7A1838
	)
	local tongue = Feast.leaf(
		Shape,
		Shape.Outline.smooth({
			{ -wide * 0.23, -wide * 0.06 },
			{ -wide * 0.25, -long * 0.7 },
			{ 0, -long },
			{ wide * 0.25, -long * 0.7 },
			{ wide * 0.23, -wide * 0.06 },
		}, 2),
		0xFF6F9A,
		wide * 0.08
	)
	out:Add(tongue, 0, 0, wide * 0.07)
	out:Add(
		Feast.line(Shape, { { 0, -wide * 0.14 }, { 0, -long * 0.72 } }, wide * 0.035, 0xD43B70),
		0,
		0,
		wide * 0.2
	)
	return out:Calm(0.9):Minor()
end

return Feast
