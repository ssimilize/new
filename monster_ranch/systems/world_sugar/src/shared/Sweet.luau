--[[
	Sweet: what the things of the Sugar Kingdom have in common. Baked, whipped and creamy, never clear like jelly: it is morning in a
	pastry shop, light from the upper front left, rose in the shade of cream, burnt caramel in the shade of custard.

		Sweet.lit(shape, { calm, deep })          paints light and shade on whatever colours the shape has
		Sweet.icing(Shape, body, { low, long, drips, thick, colour, rows, seed, wave, fine })    icing that runs down a body
		Sweet.turned(Shape, sides, rows, colour, skin)    a body turned around y whose front (+z) may have a face of its own
		Sweet.cream(Shape, radius, high, { sides, folds, colour })     a swirl of whipped cream that stands on y = 0
		Sweet.waffle(Shape, skin, around, rows, colour, dark)         waffle around y, every lozenge pressed in
		Sweet.swirl(Shape, radius, thick, one, other, arms, turns)     a lollipop
		Sweet.sprinkle(Shape, long, thick, colour)                     one sprinkle along x
		Sweet.box, disc, bowl, flat, line, round, on, cull             flat drawings, and how they are laid on a body
		Sweet.eye, face                           a wet eye with an iris; eyes, cheeks and mouth on the front of a body
		Sweet.fill(Shape, outline, colour)        any outline filled flat      Sweet.offset(outline, by)  the same, wider
		Sweet.with(make, body, more)              the pieces of a recipe
]]

type Any = any

local Sweet = {}

Sweet.CUSTARD, Sweet.CARAMEL, Sweet.CHOC, Sweet.MILK = 0xFFD261, 0xA04E1C, 0x6B3722, 0xA05E38
Sweet.BISCUIT, Sweet.WAFFLE, Sweet.SPONGE, Sweet.CREAM = 0xD98A44, 0xF0B25C, 0xFFE0A0, 0xFFF6E8
Sweet.ROSE, Sweet.CHERRY, Sweet.MINT, Sweet.BLUE, Sweet.GOLD =
	0xFF8FB0, 0xE8303F, 0x86DDBE, 0x6DB6F2, 0xFFC23A
Sweet.INK, Sweet.CHEEK, Sweet.MOUTH, Sweet.TONGUE = 0x4A2230, 0xFF8C86, 0x7A1E38, 0xFF7F8C

local TAU = 2 * math.pi

function Sweet.lit(shape: Any, options: Any?): Any
	local o = options or {}
	local Colour, deep = shape.Colour, o.deep or 0.6
	shape:Paint(function(_, _, _, nx, ny, nz, old)
		local light = nx * -0.42 + ny * 0.62 + nz * 0.58
		local r, g, b = Colour.split(old)
		local shade = if math.min(r, g, b) > 170
			then 0xD98AA8
			elseif r > 200 and g > 160 then 0xD06A22
			elseif r > 200 and g < 170 and b > 110 then 0xC23A78
			elseif r > 200 and g < 110 then 0x7E1040
			elseif g > r then 0x1F8C86
			elseif r - b > 30 then 0x4A1F22
			else 0x3A4CA6
		local dark = math.clamp(0.42 - light * 0.75, 0, 1) * deep
		local out = Colour.mix(Colour.mix(old, shade, dark), 0xFFF8E4, math.clamp(light - 0.7, 0, 1) * 0.7)
		-- The mint of the sky, from the right.
		return Colour.mix(out, 0xBFF3DD, math.clamp(nx * 0.8 - ny * 0.2 - 0.45, 0, 1) * 0.35)
	end)
	return shape:Calm(o.calm or 0.65)
end

-- A body turned around y, with a front: skin(a, t) -> radius, y. a = 0 is +z, t runs from 0 (top) to 1. Closed at both ends.
function Sweet.turned(
	Shape: Any,
	sides: number,
	rows: number,
	colour: any,
	skin: (number, number) -> (number, number)
): Any
	local out = Shape.new()
	local tint = Shape.Colour.of(colour)
	local _, high = skin(0, 0)
	local top = out:Vertex(0, high, 0)
	local before
	for row = 1, rows do
		local now = {}
		for i = 0, sides - 1 do
			local a = i / sides * TAU
			local r, y = skin(a, row / rows)
			now[i + 1] = out:Vertex(math.sin(a) * r, y, math.cos(a) * r)
		end
		for i = 1, sides do
			local n = i % sides + 1
			if before then
				out:Quad(before[i], now[i], now[n], before[n], tint, 0.7, 0)
			else
				out:Triangle(top, now[i], now[n], tint, 0.7, 0)
			end
		end
		before = now
	end
	local _, low = skin(0, 1)
	local foot = out:Vertex(0, low, 0)
	for i = 1, sides do
		out:Triangle(foot, before[i % sides + 1], before[i], tint, 0.7, 0)
	end
	return out
end

-- A point on a line of { x, y } pairs, t from 0 to 1 of its length.
function Sweet.along(line: { { number } }, t: number): (number, number)
	local whole = 0
	for i = 2, #line do
		whole += math.sqrt((line[i][1] - line[i - 1][1]) ^ 2 + (line[i][2] - line[i - 1][2]) ^ 2)
	end
	local far = whole * math.clamp(t, 0, 1)
	for i = 2, #line do
		local step = math.sqrt((line[i][1] - line[i - 1][1]) ^ 2 + (line[i][2] - line[i - 1][2]) ^ 2)
		if far <= step or i == #line then
			local u = math.min(1, far / math.max(1e-6, step))
			return line[i - 1][1] + (line[i][1] - line[i - 1][1]) * u,
				line[i - 1][2] + (line[i][2] - line[i - 1][2]) * u
		end
		far -= step
	end
	return line[1][1], line[1][2]
end

--[[
	Icing that has run down over a body of revolution. body = { { radius, y } ... } from the middle of the top outwards and down;
	it covers `low` of that way everywhere and runs `long` farther in `drips` places, `thick` over the skin, round at its edge.
	Two things with the same seed drip alike. fine: rounder drips, 10 columns each instead of 8.
]]
-- Across one drip: where a column stands, and how much of the drip's length it has.
local DRIP = {
	{ { 0, 0.17, 0.25, 0.35, 0.5, 0.65, 0.75, 0.83 }, { 0, 0.1, 0.62, 0.93, 1, 0.93, 0.62, 0.1 } },
	{
		{ 0, 0.14, 0.21, 0.27, 0.36, 0.5, 0.64, 0.73, 0.79, 0.86 },
		{ 0, 0.06, 0.3, 0.74, 0.95, 1, 0.95, 0.74, 0.3, 0.06 },
	},
}
function Sweet.icing(Shape: Any, body: { { number } }, o: Any): Any
	local out = Shape.new()
	local rows, thick = o.rows or 5, o.thick
	local way = { 0 }
	for i = 2, #body do
		way[i] = way[i - 1] + math.sqrt((body[i][1] - body[i - 1][1]) ^ 2 + (body[i][2] - body[i - 1][2]) ^ 2)
	end
	-- Radius, height and normal of the skin at a distance from the middle.
	local function skin(far: number): (number, number, number, number)
		local i = 2
		while i < #body and way[i] < far do
			i += 1
		end
		local p, q = body[i - 1], body[i]
		local t = (far - way[i - 1]) / math.max(1e-6, way[i] - way[i - 1])
		local dx, dy = q[1] - p[1], q[2] - p[2]
		local size = math.sqrt(dx * dx + dy * dy)
		return p[1] + dx * t, p[2] + dy * t, -dy / size, dx / size
	end
	local seed = o.seed or 0
	-- Every drip has its own columns: a round bay between two of them, a straight side, a round end.
	local at, share = table.unpack(DRIP[if o.fine then 2 else 1])
	local angles, far = {}, {}
	for index = 0, o.drips - 1 do
		local rnd = math.sin((index + 1) * 12.9898 + seed * 78.233) * 43758.5453
		local size = 0.35 + 0.65 * (rnd - math.floor(rnd))
		for k, u in at do
			-- A short one is slimmer than a long one.
			local wide = 0.78 + 0.3 * size
			local side = math.clamp(0.5 + (u - 0.5) * (if u == 0 then 1 else wide), 0, 1)
			table.insert(angles, (index + side) / o.drips * TAU)
			table.insert(far, o.low + o.long * size * share[k])
		end
	end
	local sides = #angles
	local colour = Shape.Colour.of(o.colour)
	local top = out:Vertex(0, body[1][2] + thick, 0)
	local before
	for row = 1, rows + 1 do
		local now = {}
		-- Close to each other at the rim, where it is round.
		local t = if row > rows then 1 else 1 - (1 - row / rows) ^ 1.5 * 0.985
		local over = if row > rows
			then -0.25 * thick
			else thick * math.sqrt(math.max(0, 1 - t ^ 9)) * (1 + 0.35 * t ^ 4)
		for i = 0, sides - 1 do
			local a = angles[i + 1]
			local r, y, nr, ny = skin(math.min(way[#way] - 1e-3, far[i + 1] * t))
			local wave = if o.wave then o.wave(a) else 1
			r = r * wave + nr * over
			now[i + 1] = out:Vertex(math.sin(a) * r, y + ny * over, math.cos(a) * r)
		end
		for i = 1, sides do
			local n = i % sides + 1
			if before then
				out:Quad(before[i], now[i], now[n], before[n], colour, 0.7, 0)
			else
				out:Triangle(top, now[i], now[n], colour, 0.7, 0)
			end
		end
		before = now
	end
	return out
end

-- Waffle around y: a lattice of lozenges, each pressed in, `around` of them in a row. skin(t) -> radius, y; t = 0 is the upper edge.
function Sweet.waffle(
	Shape: Any,
	skin: (number) -> (number, number),
	around: number,
	rows: number,
	colour: any?,
	dark: any?
): Any
	local out = Shape.new()
	local light, line = Shape.Colour.of(colour or Sweet.WAFFLE), Shape.Colour.of(dark or 0xB9722E)
	local function vertex(a: number, t: number, deep: number): number
		local r, y = skin(t)
		return out:Vertex(math.sin(a) * r * deep, y, math.cos(a) * r * deep)
	end
	local da, dt = TAU / around, 1 / rows
	for row = 0, rows do
		for i = 0, around - 1 do
			local a, t = (i + (row % 2) / 2) * da, row * dt
			local corners = {}
			for _, q in { { -da / 2, 0 }, { 0, dt }, { da / 2, 0 }, { 0, -dt } } do
				if t + q[2] > -1e-6 and t + q[2] < 1 + 1e-6 then
					table.insert(corners, { a + q[1], t + q[2] })
				end
			end
			local ma, mt = 0, 0
			for _, c in corners do
				ma += c[1] / #corners
				mt += c[2] / #corners
			end
			local rim, inner = {}, {}
			for n, c in corners do
				rim[n] = vertex(c[1], c[2], 1)
				inner[n] = vertex(ma + (c[1] - ma) * 0.74, mt + (c[2] - mt) * 0.74, 0.955)
			end
			for n = 1, #rim do
				local m = n % #rim + 1
				out:Quad(rim[n], rim[m], inner[m], inner[n], line, 0.9, 0)
			end
			out:Triangle(inner[1], inner[2], inner[3], light, 0.9, 0)
			if #inner == 4 then
				out:Triangle(inner[1], inner[3], inner[4], light, 0.9, 0)
			end
		end
	end
	return out
end

-- A lollipop: a disc in the x-y plane with `arms` stripes that turn inwards, bulging on both sides.
function Sweet.swirl(
	Shape: Any,
	radius: number,
	thick: number,
	one: any,
	other: any,
	arms: number,
	turns: number
): Any
	local out = Shape.new()
	local colours = { Shape.Colour.of(one), Shape.Colour.of(other) }
	local sub, rings = 3, 5
	local count = arms * 2 * sub
	local edges = {}
	for side = -1, 1, 2 do
		local middle = out:Vertex(0, 0, side * thick * 0.72)
		local before
		for ring = 1, rings do
			local share = ring / rings
			local now = {}
			for i = 0, count - 1 do
				local a = i / count * TAU + share * turns * TAU
				local r = radius * share
				now[i + 1] = out:Vertex(
					math.cos(a) * r,
					math.sin(a) * r,
					side * thick * (0.34 + 0.38 * math.sqrt(1 - share ^ 2.4))
				)
			end
			for i = 1, count do
				local n = i % count + 1
				local tint = colours[(i - 1) // sub % 2 + 1]
				local a, b, c, d =
					if before then before[i] else middle, now[i], now[n], if before then before[n] else middle
				if side < 0 then
					b, c = c, b
					a, d = d, a
				end
				if before then
					out:Quad(a, b, c, d, tint, 0.6, 0)
				else
					out:Triangle(middle, b, c, tint, 0.6, 0)
				end
			end
			before = now
		end
		edges[side] = before
	end
	for i = 1, count do
		local n = i % count + 1
		out:Quad(
			edges[-1][i],
			edges[-1][n],
			edges[1][n],
			edges[1][i],
			colours[(i - 1) // sub % 2 + 1],
			0.6,
			0
		)
	end
	return out
end

-- Whipped cream out of a star nozzle: 2 * radius wide, `high` high, on y = 0, with a tip that leans.
function Sweet.cream(Shape: Any, radius: number, high: number, o: Any?): Any
	local p = o or {}
	local profile = {
		{ 0, 0 },
		{ 0.86, 0 },
		{ 1, 0.12 },
		{ 0.93, 0.27 },
		{ 0.72, 0.36 },
		{ 0.76, 0.46 },
		{ 0.62, 0.6 },
		{ 0.4, 0.7 },
		{ 0.42, 0.78 },
		{ 0.22, 0.9 },
		{ 0, 1 },
	}
	for i, q in profile do
		profile[i] = { q[1] * radius, q[2] * high }
	end
	return Shape.lathe(profile, {
		sides = p.sides or 24,
		smooth = p.smooth or 1,
		colour = p.colour or Sweet.CREAM,
		wave = function(angle, share)
			return 1 + 0.085 * math.cos((angle + share * 2.6) * (p.folds or 6))
		end,
	})
end

-- Sprinkles on a body, seen from the front (+z) or from above: { { x, y or z, colour } ... }
function Sweet.sprinkle(Shape: Any, long: number, thick: number, colour: any): Any
	return Shape.tube({ { -long / 2, 0, 0 }, { long / 2, 0, 0 } }, thick / 2, { sides = 5, colour = colour })
end

function Sweet.box(Shape: Any, x: number, y: number, z: number, colour: any?): Any
	return Shape.box(Vector3.new(x, y, z), { colour = colour or Sweet.BISCUIT })
end

function Sweet.disc(Shape: Any, width: number, height: number, colour: any, points: number?): Any
	local out = Shape.new()
	local middle = out:Vertex(0, 0, 0)
	local count = points or 18
	for i = 1, count do
		local a = i / count * TAU
		out:Vertex(math.cos(a) * width / 2, math.sin(a) * height / 2, 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, Shape.Colour.of(colour), -1, 0)
	end
	return out:Calm(0.95)
end

function Sweet.flat(Shape: Any, outline: { any }, colour: any): Any
	local out = Shape.new()
	local x, y = 0, 0
	for _, p in outline do
		x += p[1] / #outline
		y += p[2] / #outline
	end
	local area = 0
	for i, p in outline do
		local q = outline[i % #outline + 1]
		area += p[1] * q[2] - q[1] * p[2]
	end
	local middle = out:Vertex(x, y, 0)
	for _, p in outline do
		out:Vertex(p[1], p[2], 0)
	end
	for i = 1, #outline do
		local a, b = middle + i, middle + i % #outline + 1
		if area < 0 then
			a, b = b, a
		end
		out:Triangle(middle, a, b, Shape.Colour.of(colour), -1, 0)
	end
	return out:Calm(0.95)
end

function Sweet.round(points: { { number } }, radius: number, steps: number?): { { number } }
	local out, count = {}, steps or 4
	for i, p in points do
		local a, b = points[(i - 2) % #points + 1], points[i % #points + 1]
		local function towards(q: { number }): (number, number)
			local x, y = q[1] - p[1], q[2] - p[2]
			local size = math.sqrt(x * x + y * y)
			local far = math.min(radius, size * 0.45)
			return p[1] + x / size * far, p[2] + y / size * far
		end
		local ax, ay = towards(a)
		local bx, by = towards(b)
		for k = 0, count do
			local t = k / count
			local u = 1 - t
			out[#out + 1] = {
				u * u * ax + 2 * u * t * p[1] + t * t * bx,
				u * u * ay + 2 * u * t * p[2] + t * t * by,
			}
		end
	end
	return out
end

function Sweet.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if not z then
		return into
	end
	local away = lift or 0.05
	thing:Turn(-math.deg(math.asin(math.clamp(ny, -1, 1))), 0, 0):Turn(0, math.deg(math.atan2(nx, nz)), 0)
	return into:Add(thing, x + nx * away, y + ny * away, z + nz * away)
end

function Sweet.bowl(Shape: Any, width: number, height: number, colour: any, points: number?): Any
	local out = Shape.new()
	local count = points or 14
	local middle = out:Vertex(0, 0, 0)
	for i = 0, count do
		local a = math.pi + math.pi * i / count
		out:Vertex(math.cos(a) * width / 2, math.sin(a) * height, 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i + 1, Shape.Colour.of(colour), -1, 0)
	end
	return out:Calm(0.95)
end

function Sweet.eye(Shape: Any, size: number, options: Any?): Any
	local o = options or {}
	local n = o.points or 18
	local look = o.look or { 0, 0 }
	local x, y = look[1] * size * 0.08, look[2] * size * 0.1
	local out = Sweet.disc(Shape, size, size * 1.22, Sweet.INK, n)
	-- The iris: dark above, its colour below, like glass with light falling through.
	local iris = Sweet.disc(Shape, size * 0.86, size * 1.06, o.iris or 0x8A5BFF, n)
	iris:Paint(function(_, v)
		return Shape.Colour.mix(o.iris or 0x8A5BFF, Sweet.INK, math.clamp(v / size * 1.7 + 0.42, 0, 1))
	end)
	out:Add(iris, x, y, size * 0.03)
	out:Add(
		Sweet.disc(Shape, size * 0.4, size * 0.46, 0xFFFFFF, math.max(10, n // 2)),
		x - size * 0.13,
		y + size * 0.27,
		size * 0.06
	)
	out:Add(
		Sweet.disc(Shape, size * 0.18, size * 0.2, 0xFFFFFF, 8),
		x + size * 0.17,
		y - size * 0.2,
		size * 0.06
	)
	return out
end

function Sweet.line(Shape: Any, points: { { number } }, thick: number, colour: any?, fine: boolean?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], 0 }
	end
	return Shape.tube(list, thick / 2, {
		sides = if fine then 6 else 4,
		smooth = if fine then 4 else 2,
		colour = colour or Sweet.INK,
		soft = 180,
		flat = 0.4,
	}):Calm(0.95)
end

function Sweet.face(Shape: Any, body: Any, into: Any, options: Any): Any
	local o = options
	local size, y, apart, lift = o.size, o.y or 0, o.apart, o.lift or 0.06
	local fine = (o.points or 0) >= 24
	for side = -1, 1, 2 do
		local mood = o.eyes or "open"
		if mood == "wink" then
			mood = if side == 1 then "happy" else "open"
		end
		local eye = if mood == "open"
			then Sweet.eye(Shape, size, { iris = o.iris, look = o.look, points = o.points })
			elseif mood == "happy" then Sweet.line(Shape, {
				{ -size * 0.48, -size * 0.18 },
				{ -size * 0.28, size * 0.2 },
				{ size * 0.28, size * 0.2 },
				{ size * 0.48, -size * 0.18 },
			}, size * 0.17, nil, fine)
			else Sweet.line(Shape, {
				{ -size * 0.5, size * 0.12 },
				{ -size * 0.25, -size * 0.18 },
				{ size * 0.25, -size * 0.18 },
				{ size * 0.5, size * 0.12 },
			}, size * 0.15, nil, fine)
		Sweet.on(body, eye, side * apart, y, into, lift)
		if o.cheeks ~= false then
			Sweet.on(
				body,
				Sweet.disc(Shape, size * 0.72, size * 0.42, o.cheek or Sweet.CHEEK, if fine then 24 else 12),
				side * (apart + size * 0.72),
				y - size * 0.72,
				into,
				lift
			)
		end
	end
	local wide = o.wide or size
	local at = y - (o.low or size * 0.95)
	if o.mouth == "sing" then
		local mouth = Sweet.bowl(Shape, wide, wide * 0.8, Sweet.MOUTH, if fine then 24 else 14)
		mouth:Add(
			Sweet.disc(Shape, wide * 0.6, wide * 0.4, Sweet.TONGUE, if fine then 20 else 10),
			0,
			-wide * 0.52,
			lift * 0.6
		)
		Sweet.on(body, mouth, 0, at, into, lift)
	elseif o.mouth == "oh" then
		Sweet.on(
			body,
			Sweet.disc(Shape, wide * 0.7, wide * 0.92, Sweet.MOUTH, if fine then 32 else 16),
			0,
			at,
			into,
			lift
		)
	elseif o.mouth == "cat" then
		Sweet.on(
			body,
			Sweet.line(Shape, {
				{ -wide / 2, wide * 0.1 },
				{ -wide * 0.26, -wide * 0.14 },
				{ 0, wide * 0.1 },
				{ wide * 0.26, -wide * 0.14 },
				{ wide / 2, wide * 0.1 },
			}, size * 0.12, nil, fine),
			0,
			at,
			into,
			lift
		)
	elseif o.mouth ~= false then
		Sweet.on(
			body,
			Sweet.line(Shape, {
				{ -wide / 2, wide * 0.12 },
				{ -wide * 0.2, -wide * 0.14 },
				{ wide * 0.2, -wide * 0.14 },
				{ wide / 2, wide * 0.12 },
			}, size * 0.13, nil, fine),
			0,
			at,
			into,
			lift
		)
	end
	return into
end

function Sweet.cull(shape: Any, hidden: (number, number, number) -> boolean): Any
	local x, y, z, f = shape.x, shape.y, shape.z, shape.f
	local keep = { f = {}, c = {}, k = {}, g = {}, o = {} }
	for i = 1, #f, 3 do
		local a, b, c = f[i], f[i + 1], f[i + 2]
		if not hidden((x[a] + x[b] + x[c]) / 3, (y[a] + y[b] + y[c]) / 3, (z[a] + z[b] + z[c]) / 3) then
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

-- An outline of any form, also one with bays, filled flat: front +z.
function Sweet.fill(Shape: Any, outline: { any }, colour: any): Any
	return Sweet.cull(Shape.slab(outline, 0.02, { colour = colour }), function(_, _, z)
		return z < 0.009
	end):Calm(0.95)
end

-- The same outline, `by` wider on every side.
function Sweet.offset(outline: { any }, by: number): { any }
	local area, count, out = 0, #outline, {}
	for i, p in outline do
		local q = outline[i % count + 1]
		area += p[1] * q[2] - q[1] * p[2]
	end
	local way = if area > 0 then 1 else -1
	for i, p in outline do
		local a, b = outline[(i - 2) % count + 1], outline[i % count + 1]
		local ux, uy, vx, vy = p[1] - a[1], p[2] - a[2], b[1] - p[1], b[2] - p[2]
		local u, v = math.sqrt(ux * ux + uy * uy) + 1e-9, math.sqrt(vx * vx + vy * vy) + 1e-9
		-- The normals of both edges, and the corner between them, never a splinter.
		local nx, ny = uy / u + vy / v, -ux / u - vx / v
		local n = math.sqrt(nx * nx + ny * ny) + 1e-9
		local far = by * way / math.max(0.55, n / 2)
		out[i] = { p[1] + nx / n * far, p[2] + ny / n * far }
	end
	return out
end

function Sweet.with(make: Any, body: Any, more: Any?): { any }
	if more then
		body:Add(more)
	end
	-- Dull and without a picture: on smooth plastic the low sun wipes out every flat eye.
	return { make.Craft.piece(body, "Plaster", { tile = false }) }
end

return Sweet
