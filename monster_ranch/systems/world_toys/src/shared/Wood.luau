--[[
	Wood: what the things of the Toy Room have in common. It is evening and one lamp is on: warm light from the upper front left, and
	blue green instead of grey in the shade. Everything is a toy: rounded edges, few strong colours, wood where paint is worn.

		Wood.lit(shape, { calm, deep })           paints light and shade on whatever colours the shape has
		Wood.block(Shape, x, y, z, colour, { round, picture })    a building block with soft edges, a picture on its front and back
		Wood.box, disc, bowl, flat, line, round, on, cull         flat drawings, and how they are laid on a body
		Wood.eye, face                            a wet eye with an iris; eyes, cheeks and mouth on the front of a body
		Wood.fill(Shape, outline, colour)         any outline filled flat       Wood.offset(outline, by)  the same, wider
		Wood.key(Shape, size)                     the key of a wind-up toy, its shaft along +z
		Wood.with(make, body, more)               the pieces of a recipe
		Wood.band(shape, field, low, high, colour)         a strip in another colour, cut sharp
]]

type Any = any

local Wood = {}

Wood.WOOD, Wood.PALE, Wood.DARK = 0xF0B66A, 0xFFDCA0, 0xB8733A
Wood.RED, Wood.YELLOW, Wood.TEAL, Wood.BLUE, Wood.GREEN = 0xEE4A3E, 0xFFCE3A, 0x25ADA0, 0x3A8EE0, 0x6CC04A
Wood.CREAM, Wood.PINK, Wood.ORANGE, Wood.TIN = 0xFFF3DC, 0xFF92A6, 0xFF8E3A, 0xB9D3DE
Wood.INK, Wood.CHEEK, Wood.MOUTH, Wood.TONGUE = 0x1B2A4C, 0xFF9A90, 0x7E1F3E, 0xFF7F8C

local TAU = 2 * math.pi

function Wood.lit(shape: Any, options: Any?): Any
	local o = options or {}
	local Colour, deep = shape.Colour, o.deep or 0.72
	shape:Paint(function(_, _, _, nx, ny, nz, old)
		local light = nx * -0.42 + ny * 0.62 + nz * 0.58
		local r, g, b = Colour.split(old)
		local shade = if math.min(r, g, b) > 150
			then 0x4C86A6
			elseif r > 200 and g > 170 then 0xC8641E
			elseif r > 200 and g < 130 then 0x8C1444
			elseif r - b > 40 then 0x8A3C2A
			else 0x123A70
		local dark = math.clamp(0.42 - light * 0.75, 0, 1) * deep
		local out = Colour.mix(Colour.mix(old, shade, dark), 0xFFF6DA, math.clamp(light - 0.7, 0, 1) * 0.7)
		-- The string of small lamps along the walls, from the right.
		return Colour.mix(out, 0xFFC26A, math.clamp(nx * 0.8 - ny * 0.2 - 0.35, 0, 1) * 0.4)
	end)
	return shape:Calm(o.calm or 0.6)
end

-- A building block, its middle at 0. picture = a flat drawing (made by `picture()`) on the front, and once more on the back.
function Wood.block(Shape: Any, x: number, y: number, z: number, colour: any, options: Any?): Any
	local o = options or {}
	local out = Shape.box(
		Vector3.new(x, y, z),
		{ round = o.round or math.min(x, y, z) * 0.1, steps = 1, colour = colour }
	)
	Wood.lit(out, { deep = 0.6, calm = 0.55 })
	if o.picture then
		for turn = 0, 180, 180 do
			out:Add(o.picture():Move(0, 0, z / 2 + 0.06):Turn(0, turn, 0))
		end
	end
	return out
end

function Wood.key(Shape: Any, size: number, colour: any?): Any
	local tint = colour or Wood.YELLOW
	local out = Shape.lathe(
		{ { 0, 0 }, { size * 0.16, 0 }, { size * 0.16, size }, { 0, size } },
		{ sides = 8, colour = tint }
	):Turn(90, 0, 0)
	for side = -1, 1, 2 do
		local points = {}
		for i = 0, 11 do
			local a = i / 12 * TAU
			points[i + 1] =
				{ math.cos(a) * size * 0.42 + side * size * 0.52, math.sin(a) * size * 0.36, size * 1.05 }
		end
		out:Add(Shape.tube(points, size * 0.15, { sides = 6, closed = true, smooth = 1, colour = tint }))
	end
	return Wood.lit(out, { deep = 0.45 })
end

function Wood.box(Shape: Any, x: number, y: number, z: number, colour: any?): Any
	return Shape.box(Vector3.new(x, y, z), { colour = colour or Wood.WOOD })
end

-- A strip where low < field < high in another colour, cut sharp. field must be linear, or the triangles small.
function Wood.band(
	shape: Any,
	field: (number, number, number) -> number,
	low: number,
	high: number,
	colour: any
): Any
	shape:Split(function(x, y, z)
		return field(x, y, z) - low
	end)
	shape:Split(function(x, y, z)
		return high - field(x, y, z)
	end)
	local x, y, z, f, c = shape.x, shape.y, shape.z, shape.f, shape.c
	local mix = type(colour) == "function"
	for i = 1, #f, 3 do
		local a, b, d = f[i], f[i + 1], f[i + 2]
		local at = field((x[a] + x[b] + x[d]) / 3, (y[a] + y[b] + y[d]) / 3, (z[a] + z[b] + z[d]) / 3)
		if at > low and at < high then
			for e = 0, 2 do
				c[i + e] = if mix then colour(c[i + e]) else shape.Colour.of(colour)
			end
		end
	end
	return shape
end

function Wood.disc(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

function Wood.flat(Shape: Any, outline: { any }, colour: any): Any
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

function Wood.round(points: { { number } }, radius: number, steps: number?): { { number } }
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

function Wood.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if not z then
		return into
	end
	local away = lift or 0.05
	thing:Turn(-math.deg(math.asin(math.clamp(ny, -1, 1))), 0, 0):Turn(0, math.deg(math.atan2(nx, nz)), 0)
	return into:Add(thing, x + nx * away, y + ny * away, z + nz * away)
end

function Wood.bowl(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

function Wood.eye(Shape: Any, size: number, options: Any?): Any
	local o = options or {}
	local n = o.points or 18
	local look = o.look or { 0, 0 }
	local x, y = look[1] * size * 0.08, look[2] * size * 0.1
	local out = Wood.disc(Shape, size, size * 1.22, Wood.INK, n)
	-- The iris: dark above, its colour below, like glass with light falling through.
	local iris = Wood.disc(Shape, size * 0.86, size * 1.06, o.iris or 0x8A5BFF, n)
	iris:Paint(function(_, v)
		return Shape.Colour.mix(o.iris or 0x8A5BFF, Wood.INK, math.clamp(v / size * 1.7 + 0.42, 0, 1))
	end)
	out:Add(iris, x, y, size * 0.03)
	out:Add(
		Wood.disc(Shape, size * 0.4, size * 0.46, 0xFFFFFF, math.max(10, n // 2)),
		x - size * 0.13,
		y + size * 0.27,
		size * 0.06
	)
	out:Add(
		Wood.disc(Shape, size * 0.18, size * 0.2, 0xFFFFFF, 8),
		x + size * 0.17,
		y - size * 0.2,
		size * 0.06
	)
	return out
end

function Wood.line(Shape: Any, points: { { number } }, thick: number, colour: any?, fine: boolean?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], 0 }
	end
	return Shape.tube(list, thick / 2, {
		sides = if fine then 6 else 4,
		smooth = if fine then 4 else 2,
		colour = colour or Wood.INK,
		soft = 180,
		flat = 0.4,
	}):Calm(0.95)
end

function Wood.face(Shape: Any, body: Any, into: Any, options: Any): Any
	local o = options
	local size, y, apart, lift = o.size, o.y or 0, o.apart, o.lift or 0.06
	local fine = (o.points or 0) >= 24
	for side = -1, 1, 2 do
		local mood = o.eyes or "open"
		if mood == "wink" then
			mood = if side == 1 then "happy" else "open"
		end
		local eye = if mood == "open"
			then Wood.eye(Shape, size, { iris = o.iris, look = o.look, points = o.points })
			elseif mood == "happy" then Wood.line(Shape, {
				{ -size * 0.48, -size * 0.18 },
				{ -size * 0.28, size * 0.2 },
				{ size * 0.28, size * 0.2 },
				{ size * 0.48, -size * 0.18 },
			}, size * 0.17, nil, fine)
			else Wood.line(Shape, {
				{ -size * 0.5, size * 0.12 },
				{ -size * 0.25, -size * 0.18 },
				{ size * 0.25, -size * 0.18 },
				{ size * 0.5, size * 0.12 },
			}, size * 0.15, nil, fine)
		Wood.on(body, eye, side * apart, y, into, lift)
		if o.cheeks ~= false then
			Wood.on(
				body,
				Wood.disc(Shape, size * 0.72, size * 0.42, o.cheek or Wood.CHEEK, if fine then 24 else 12),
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
		local mouth = Wood.bowl(Shape, wide, wide * 0.8, Wood.MOUTH, if fine then 24 else 14)
		mouth:Add(
			Wood.disc(Shape, wide * 0.6, wide * 0.4, Wood.TONGUE, if fine then 20 else 10),
			0,
			-wide * 0.52,
			lift * 0.6
		)
		Wood.on(body, mouth, 0, at, into, lift)
	elseif o.mouth == "oh" then
		Wood.on(
			body,
			Wood.disc(Shape, wide * 0.7, wide * 0.92, Wood.MOUTH, if fine then 32 else 16),
			0,
			at,
			into,
			lift
		)
	elseif o.mouth == "cat" then
		Wood.on(
			body,
			Wood.line(Shape, {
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
		Wood.on(
			body,
			Wood.line(Shape, {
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

function Wood.cull(shape: Any, hidden: (number, number, number) -> boolean): Any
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
function Wood.fill(Shape: Any, outline: { any }, colour: any): Any
	return Wood.cull(Shape.slab(outline, 0.02, { colour = colour }), function(_, _, z)
		return z < 0.009
	end):Calm(0.95)
end

-- The same outline, `by` wider on every side.
function Wood.offset(outline: { any }, by: number): { any }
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

function Wood.with(make: Any, body: Any, more: Any?): { any }
	if more then
		body:Add(more)
	end
	-- Dull and without a picture: on smooth plastic the low sun wipes out every flat eye.
	return { make.Craft.piece(body, "Plaster", { tile = false }) }
end

return Wood
