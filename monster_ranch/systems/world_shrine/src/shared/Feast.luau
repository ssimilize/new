--[[
	Feast: what the things of Blossom Shrine are made of: lacquered wood, curved roofs, straw rope with paper lightning,
	lanterns, blossoms, the face of a fox. A helper of the recipes in Kit/, no recipe itself. `Shape`, `Craft` from `make`.
	Everything faces +z.
]]

type Any = any

local Feast = {}

Feast.INK = 0x2A1638
Feast.LACQUER, Feast.WINE = 0xEE3B2B, 0xB01E33
Feast.INDIGO, Feast.NIGHT = 0x3F3A92, 0x2C2766
Feast.GOLD, Feast.PAPER, Feast.FLAME = 0xFFC23D, 0xFFF3DF, 0xFF8A34
Feast.BLOSSOM, Feast.PALE, Feast.DEEP = 0xFF9EC8, 0xFFD2E6, 0xF2659F
Feast.WOOD, Feast.BARK = 0xC98254, 0x7B4257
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

-- The print of a paw, `size` across: the crest of this place, and what a blossom turns into.
function Feast.paw(Shape: Any, size: number, colour: any): Any
	local out = Feast.disc(Shape, size * 0.56, size * 0.46, colour, 12):Move(0, -size * 0.16, 0)
	for i = 0, 3 do
		local a = math.rad(150 - i * 40)
		out:Add(
			Feast.disc(Shape, size * 0.23, size * 0.3, colour, 8):Turn(0, 0, math.deg(a) - 90),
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
	end, { sides = 4, smooth = 3, colour = colour or Feast.INK, soft = 180 })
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
	end, { sides = 6, smooth = 1, colour = Feast.STRAW })
	rope:Split(function(x, py, z)
		return sin(x / thick * 1.9 + math.atan2(z, py - y + sag * (1 - (x / half) ^ 2)) * 1.0) - 0.45
	end, 0xD9A552)
	local count = papers or 3
	for i = 1, count do
		local u = (i - (count + 1) / 2) / count * 1.5
		rope:Add(Feast.bolt(Shape, thick * 4.6), u * half, y - sag * (1 - u * u) - thick * 0.6, thick * 0.55)
	end
	for i = 1, count - 1 do
		local u = (i - count / 2) / count * 1.5
		rope:Add(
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
	return rope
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
	body:Split(function(_, y)
		return (h * 0.45 - math.abs(y + h * 0.12)) / h
	end, o.light or Feast.GOLD)
	local dark = Shape.new()
	for side = -1, 1, 2 do
		dark:Add(
			Shape.lathe({
				{ 0, -size * 0.09 },
				{ r * 0.66, -size * 0.09 },
				{ r * 0.7, size * 0.07 },
				{ 0, size * 0.09 },
			}, { sides = 9, colour = Feast.NIGHT }),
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
	-- Underneath: rafters.
	roof:Split(function(x, y, z, _, ny)
		if ny > -0.25 then
			return -1
		end
		local along = if math.abs(x) > math.abs(z) then z else x
		return sin(along / wide * pi * 22) + 0.35
	end, Feast.LACQUER, Feast.WINE)
	-- Tiles: ribs that run down.
	roof:Split(function(x, y, z, _, ny)
		if ny < 0.1 then
			return -1
		end
		local along = if math.abs(x) > math.abs(z)
			then z / math.max(math.abs(x), 1)
			else x / math.max(math.abs(z), 1)
		return sin(along * pi * (o.tiles or 7)) - 0.72
	end, o.rib or 0x5D58BE)
	return roof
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
		end, { sides = o.sides or 10, smooth = 2, cap = "flat", colour = Feast.LACQUER })
		gate:Add(post)
		gate:Add(
			Shape.lathe({
				{ thick * 0.7, 0 },
				{ thick * 0.74, thick * 0.25 },
				{ thick * 0.67, high * 0.085 },
				{ 0, high * 0.085 },
			}, { sides = 10, colour = Feast.NIGHT }),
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
			}, { sides = 10, colour = Feast.GOLD }),
			side * half * 1.045,
			high * 0.085,
			0
		)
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
		}, 2),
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

return Feast
