--[[
	Yellow: what the things of the Lost Halls have in common. Yellow gets dirty at once, so its shade is orange, cream turns to
	apricot, raspberry to plum, turquoise to a deep sea: nothing is ever grey, green or brown.

		Yellow.lit(shape, { calm, deep })         paints light from the lamps above on whatever colours the shape has
		Yellow.box(Shape, x, y, z, colour)        a box around 0
		Yellow.wall(Shape, wide, high, thick, { stripe, colour, rail })      wallpaper on both sides, a skirting board, a rail; stands on 0
		Yellow.lamp(Shape, wide, deep)            a flat lamp that hangs down from 0
		Yellow.disc, bowl, flat, line, on, cull   flat drawings, and how they are laid on a body (from Lux of Neon Stage)
		Yellow.eye, face                          a wet eye with an iris; eyes, cheeks and mouth on the front of a body
		Yellow.with(make, body, more)             the pieces of a recipe
]]

type Any = any

local Yellow = {}

Yellow.PAPER, Yellow.STRIPE, Yellow.CREAM, Yellow.CARPET = 0xFFDC5E, 0xFFC93F, 0xFFF6DA, 0xF4A93A
Yellow.WATER, Yellow.DEEP, Yellow.TILE = 0x2FC4BE, 0x1A8F98, 0xFFF8E6
Yellow.RED, Yellow.WOOD, Yellow.LAMP = 0xF0437A, 0xF08A3C, 0xFFFDF0
Yellow.INK, Yellow.CHEEK, Yellow.MOUTH, Yellow.TONGUE = 0x4A2618, 0xFF7E93, 0x8E2440, 0xFF8C94

local TAU = 2 * math.pi

local function shadeOf(r: number, g: number, b: number): number
	if b > 190 and r > 200 then
		return 0xF3AE62 -- cream
	elseif b > r then
		return 0x146F92 -- water
	elseif r - g > 90 and b > g then
		return 0x9C1C62 -- raspberry
	end
	return 0xE07B22 -- yellow and wood
end

-- The light comes from the lamps, from above and a little from the front; the floor throws a warm one back.
function Yellow.lit(shape: Any, options: Any?): Any
	local o = options or {}
	local Colour, deep = shape.Colour, o.deep or 0.72
	shape:Paint(function(_, _, _, nx, ny, nz, old)
		local light = nx * -0.25 + ny * 0.72 + nz * 0.5
		local under = math.clamp(-ny - 0.55, 0, 1) * 0.3
		local dark = math.clamp(0.4 - light * 0.75, 0, 1) * (deep - under)
		return Colour.mix(
			Colour.mix(old, shadeOf(Colour.split(old)), dark),
			0xFFFFFF,
			math.clamp(light - 0.74, 0, 1) * 0.55
		)
	end)
	return shape:Calm(o.calm or 0.65)
end

function Yellow.box(Shape: Any, x: number, y: number, z: number, colour: any?): Any
	return Shape.box(Vector3.new(x, y, z), { colour = colour or Yellow.CREAM })
end

-- wide along x, deep along z, high from the eaves to the ridge.
-- Rows of a second yellow on the paper, a cream board at the foot and a thinner one under the top.
function Yellow.wall(Shape: Any, wide: number, high: number, thick: number, options: Any?): Any
	local o = options or {}
	local out = Shape.new()
	out:Add(Yellow.box(Shape, wide, high, thick, o.colour or Yellow.PAPER), 0, high / 2, 0)
	local foot, rail = high * 0.09, high * 0.035
	out:Add(Yellow.box(Shape, wide + thick * 0.4, foot, thick * 1.35, Yellow.CREAM), 0, foot / 2, 0)
	out:Add(Yellow.box(Shape, wide + thick * 0.4, rail, thick * 1.35, Yellow.CREAM), 0, high - rail / 2, 0)
	local count = o.stripes or math.max(2, math.floor(wide / high * 7))
	for face = -1, if o.back == false then -1 else 1, 2 do
		for i = 1, count do
			local x, w = ((i - 0.5) / count - 0.5) * wide, wide / count * 0.24
			local stripe = Shape.new()
			local a = stripe:Vertex(x - w, foot, 0)
			local b = stripe:Vertex(x + w, foot, 0)
			local c = stripe:Vertex(x + w, high - rail, 0)
			local d = stripe:Vertex(x - w, high - rail, 0)
			stripe:Triangle(a, b, c, o.stripe or Yellow.STRIPE, -1, 0)
			stripe:Triangle(a, c, d, o.stripe or Yellow.STRIPE, -1, 0)
			if face == 1 then
				stripe:Turn(0, 180, 0)
			end
			out:Add(stripe, 0, 0, -face * (thick / 2 + 0.12))
		end
	end
	return out
end

function Yellow.lamp(Shape: Any, wide: number, deep: number): (Any, Any)
	local thick = math.min(wide, deep) * 0.12
	local frame = Yellow.box(Shape, wide, thick, deep, Yellow.CREAM):Move(0, -thick / 2, 0)
	local light = Shape.box(Vector3.new(wide * 0.84, thick * 0.6, deep * 0.84), { colour = Yellow.LAMP })
	return frame, light:Move(0, -thick * 1.05, 0)
end

function Yellow.disc(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

function Yellow.flat(Shape: Any, outline: { any }, colour: any): Any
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

function Yellow.round(points: { { number } }, radius: number, steps: number?): { { number } }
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

function Yellow.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if not z then
		return into
	end
	local away = lift or 0.05
	thing:Turn(-math.deg(math.asin(math.clamp(ny, -1, 1))), 0, 0):Turn(0, math.deg(math.atan2(nx, nz)), 0)
	return into:Add(thing, x + nx * away, y + ny * away, z + nz * away)
end

function Yellow.bowl(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

function Yellow.eye(Shape: Any, size: number, options: Any?): Any
	local o = options or {}
	local n = o.points or 18
	local look = o.look or { 0, 0 }
	local x, y = look[1] * size * 0.08, look[2] * size * 0.1
	local out = Yellow.disc(Shape, size, size * 1.22, Yellow.INK, n)
	-- The iris: dark above, its colour below, like glass with light falling through.
	local iris = Yellow.disc(Shape, size * 0.86, size * 1.06, o.iris or 0x8A5BFF, n)
	iris:Paint(function(_, v)
		return Shape.Colour.mix(o.iris or 0x8A5BFF, Yellow.INK, math.clamp(v / size * 1.7 + 0.42, 0, 1))
	end)
	out:Add(iris, x, y, size * 0.03)
	out:Add(
		Yellow.disc(Shape, size * 0.4, size * 0.46, 0xFFFFFF, math.max(10, n // 2)),
		x - size * 0.13,
		y + size * 0.27,
		size * 0.06
	)
	out:Add(
		Yellow.disc(Shape, size * 0.18, size * 0.2, 0xFFFFFF, 8),
		x + size * 0.17,
		y - size * 0.2,
		size * 0.06
	)
	return out
end

function Yellow.line(Shape: Any, points: { { number } }, thick: number, colour: any?, fine: boolean?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], 0 }
	end
	return Shape.tube(list, thick / 2, {
		sides = if fine then 6 else 4,
		smooth = if fine then 4 else 2,
		colour = colour or Yellow.INK,
		soft = 180,
		flat = 0.4,
	}):Calm(0.95)
end

function Yellow.face(Shape: Any, body: Any, into: Any, options: Any): Any
	local o = options
	local size, y, apart, lift = o.size, o.y or 0, o.apart, o.lift or 0.06
	local fine = (o.points or 0) >= 24
	for side = -1, 1, 2 do
		local mood = o.eyes or "open"
		if mood == "wink" then
			mood = if side == 1 then "happy" else "open"
		end
		local eye = if mood == "open"
			then Yellow.eye(Shape, size, { iris = o.iris, look = o.look, points = o.points })
			elseif mood == "happy" then Yellow.line(Shape, {
				{ -size * 0.48, -size * 0.18 },
				{ -size * 0.28, size * 0.2 },
				{ size * 0.28, size * 0.2 },
				{ size * 0.48, -size * 0.18 },
			}, size * 0.17, nil, fine)
			else Yellow.line(Shape, {
				{ -size * 0.5, size * 0.12 },
				{ -size * 0.25, -size * 0.18 },
				{ size * 0.25, -size * 0.18 },
				{ size * 0.5, size * 0.12 },
			}, size * 0.15, nil, fine)
		Yellow.on(body, eye, side * apart, y, into, lift)
		if o.cheeks ~= false then
			Yellow.on(
				body,
				Yellow.disc(Shape, size * 0.72, size * 0.42, o.cheek or Yellow.CHEEK, if fine then 24 else 12),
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
		local mouth = Yellow.bowl(Shape, wide, wide * 0.8, Yellow.MOUTH, if fine then 24 else 14)
		mouth:Add(
			Yellow.disc(Shape, wide * 0.6, wide * 0.4, Yellow.TONGUE, if fine then 20 else 10),
			0,
			-wide * 0.52,
			lift * 0.6
		)
		Yellow.on(body, mouth, 0, at, into, lift)
	elseif o.mouth == "oh" then
		Yellow.on(
			body,
			Yellow.disc(Shape, wide * 0.7, wide * 0.92, Yellow.MOUTH, if fine then 32 else 16),
			0,
			at,
			into,
			lift
		)
	elseif o.mouth == "cat" then
		Yellow.on(
			body,
			Yellow.line(Shape, {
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
		Yellow.on(
			body,
			Yellow.line(Shape, {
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

function Yellow.cull(shape: Any, hidden: (number, number, number) -> boolean): Any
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

function Yellow.with(make: Any, body: Any, more: Any?): { any }
	if more then
		body:Add(more)
	end
	-- Dull and without a picture: on smooth plastic the low sun wipes out every flat eye.
	return { make.Craft.piece(body, "Plaster", { tile = false }) }
end

return Yellow
