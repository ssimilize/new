--[[
	Glow: what the things of the Midnight Sea have in common. No sun: warm light from the bedside lamps at the upper front left, deep blue
	in the shade, sea green from below, and small dots of light on whoever lives here.

		Glow.lit(shape, { calm, deep })                    paints light and shade on whatever colours the shape has
		Glow.band(shape, field, low, high, colour)         a strip in another colour, cut sharp
		Glow.disc, bowl, flat, line, round, on, cull       flat drawings, and how they are laid on a body
		Glow.eye, face                                     a wet eye with an iris; eyes, cheeks and mouth on the front of a body
		Glow.fill(Shape, outline, colour)      any outline filled flat       Glow.offset(outline, by)    the same, wider
		Glow.fish(into, x, y, size, angle, colour, belly)  a small fish in the plane of the picture, its nose to `angle` degrees; for shoals
		Glow.inside(outline, x, y)                         is this point inside the outline?
		Glow.dots(Shape, body, list, into, colour)         lights on the front of a body. list = { { x, y, size } }
		Glow.pieces(make, body, light)                     the pieces of a recipe: dull what is lit, and what shines by itself
		Glow.with(make, body, more)                        the same without light of its own
]]

type Any = any

local Glow = {}

Glow.WATER, Glow.NIGHT, Glow.AQUA = 0x1C6C92, 0x123A62, 0x6CFFE2
Glow.CORAL, Glow.PLUM, Glow.PEACH = 0xF0657C, 0x6E2C62, 0xFFC0A2
Glow.LAMP, Glow.CREAM, Glow.PINK, Glow.LIME = 0xFFD66E, 0xFFF2DC, 0xFF8AD2, 0xD2FF7A
Glow.ROCK, Glow.SAND, Glow.KELP = 0x4A6E94, 0xE8D2AE, 0x2E9C7C
Glow.INK, Glow.CHEEK, Glow.MOUTH, Glow.TONGUE = 0x0B1E38, 0xFF8E96, 0x6A1640, 0xFF8A8C

local TAU = 2 * math.pi

function Glow.lit(shape: Any, options: Any?): Any
	local o = options or {}
	local Colour, deep = shape.Colour, o.deep or 0.6
	shape:Paint(function(_, _, _, nx, ny, nz, old)
		local light = nx * -0.42 + ny * 0.56 + nz * 0.64
		local r, g, b = Colour.split(old)
		local shade = if math.min(r, g, b) > 165
			then 0x5E94BC
			elseif r > 210 and g > 150 then 0xB45A4A
			elseif r > 180 and g < 130 then 0x5A1C62
			elseif g > r + 20 then 0x0C3E66
			elseif r - b > 40 then 0x46285A
			else 0x12204E
		local dark = math.clamp(0.42 - light * 0.75, 0, 1) * deep
		local out = Colour.mix(Colour.mix(old, shade, dark), 0xFFF0C8, math.clamp(light - 0.7, 0, 1) * 0.7)
		-- What glows below shines back.
		return Colour.mix(out, 0x58F0DC, math.clamp(-ny * 0.75 + nx * 0.4 - 0.35, 0, 1) * 0.55)
	end)
	return shape:Calm(o.calm or 0.7)
end

type Field = (number, number, number) -> number

-- A strip where low < field < high in another colour, cut sharp. field must be linear, or the triangles small.
function Glow.band(shape: Any, field: Field, low: number, high: number, colour: any): Any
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

function Glow.disc(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

function Glow.flat(Shape: Any, outline: { any }, colour: any): Any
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

function Glow.round(points: { { number } }, radius: number, steps: number?): { { number } }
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

function Glow.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if not z then
		return into
	end
	local away = lift or 0.05
	thing:Turn(-math.deg(math.asin(math.clamp(ny, -1, 1))), 0, 0):Turn(0, math.deg(math.atan2(nx, nz)), 0)
	return into:Add(thing, x + nx * away, y + ny * away, z + nz * away)
end

function Glow.bowl(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

function Glow.eye(Shape: Any, size: number, options: Any?): Any
	local o = options or {}
	local n = o.points or 18
	local look = o.look or { 0, 0 }
	local x, y = look[1] * size * 0.08, look[2] * size * 0.1
	local out = Glow.disc(Shape, size, size * 1.22, Glow.INK, n)
	-- The iris: dark above, its colour below, like glass with light falling through.
	local iris = Glow.disc(Shape, size * 0.86, size * 1.06, o.iris or 0x8A5BFF, n)
	iris:Paint(function(_, v)
		return Shape.Colour.mix(o.iris or 0x8A5BFF, Glow.INK, math.clamp(v / size * 1.7 + 0.42, 0, 1))
	end)
	out:Add(iris, x, y, size * 0.03)
	out:Add(
		Glow.disc(Shape, size * 0.4, size * 0.46, 0xFFFFFF, math.max(10, n // 2)),
		x - size * 0.13,
		y + size * 0.27,
		size * 0.06
	)
	out:Add(
		Glow.disc(Shape, size * 0.18, size * 0.2, 0xFFFFFF, 8),
		x + size * 0.17,
		y - size * 0.2,
		size * 0.06
	)
	return out
end

function Glow.line(Shape: Any, points: { { number } }, thick: number, colour: any?, fine: boolean?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], 0 }
	end
	return Shape.tube(list, thick / 2, {
		sides = if fine then 6 else 4,
		smooth = if fine then 4 else 2,
		colour = colour or Glow.INK,
		soft = 180,
		flat = 0.4,
	}):Calm(0.95)
end

function Glow.face(Shape: Any, body: Any, into: Any, options: Any): Any
	local o = options
	local size, y, apart, lift = o.size, o.y or 0, o.apart, o.lift or 0.06
	local fine = (o.points or 0) >= 24
	for side = -1, 1, 2 do
		local mood = o.eyes or "open"
		if mood == "wink" then
			mood = if side == 1 then "happy" else "open"
		end
		local eye = if mood == "open"
			then Glow.eye(Shape, size, { iris = o.iris, look = o.look, points = o.points })
			elseif mood == "happy" then Glow.line(Shape, {
				{ -size * 0.48, -size * 0.18 },
				{ -size * 0.28, size * 0.2 },
				{ size * 0.28, size * 0.2 },
				{ size * 0.48, -size * 0.18 },
			}, size * 0.17, nil, fine)
			else Glow.line(Shape, {
				{ -size * 0.5, size * 0.12 },
				{ -size * 0.25, -size * 0.18 },
				{ size * 0.25, -size * 0.18 },
				{ size * 0.5, size * 0.12 },
			}, size * 0.15, nil, fine)
		Glow.on(body, eye, side * apart, y, into, lift)
		if o.cheeks ~= false then
			Glow.on(
				body,
				Glow.disc(Shape, size * 0.72, size * 0.42, o.cheek or Glow.CHEEK, if fine then 24 else 12),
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
		local mouth = Glow.bowl(Shape, wide, wide * 0.8, Glow.MOUTH, if fine then 24 else 14)
		mouth:Add(
			Glow.disc(Shape, wide * 0.6, wide * 0.4, Glow.TONGUE, if fine then 20 else 10),
			0,
			-wide * 0.52,
			lift * 0.6
		)
		Glow.on(body, mouth, 0, at, into, lift)
	elseif o.mouth == "oh" then
		Glow.on(
			body,
			Glow.disc(Shape, wide * 0.7, wide * 0.92, Glow.MOUTH, if fine then 32 else 16),
			0,
			at,
			into,
			lift
		)
	elseif o.mouth == "cat" then
		Glow.on(
			body,
			Glow.line(Shape, {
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
		Glow.on(
			body,
			Glow.line(Shape, {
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

function Glow.cull(shape: Any, hidden: (number, number, number) -> boolean): Any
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
function Glow.fill(Shape: Any, outline: { any }, colour: any): Any
	return Glow.cull(Shape.slab(outline, 0.02, { colour = colour }), function(_, _, z)
		return z < 0.009
	end):Calm(0.95)
end

-- The same outline, `by` wider on every side.
function Glow.offset(outline: { any }, by: number): { any }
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

-- 20 triangles: a body with six sides, a tail one sees from both sides, an eye.
function Glow.fish(into: Any, x: number, y: number, size: number, angle: number, colour: any, belly: any?)
	local Colour = into.Colour
	local one, other = Colour.of(colour), Colour.of(belly or Colour.mix(colour, 0xFFFFFF, 0.55))
	local ca, sa = math.cos(math.rad(angle)), math.sin(math.rad(angle))
	-- A fish that swims to the left still has its belly below.
	local up = if ca < -0.01 then -1 else 1
	local function at(u: number, v: number, w: number): number
		u, v = u * size, v * size * up
		return into:Vertex(x + u * ca - v * sa, y + u * sa + v * ca, w * size)
	end
	local owner = into:Part("ball")
	local nose, root = at(0.5, 0, 0), at(-0.36, 0.02, 0)
	local ring = {}
	for i = 0, 5 do
		local a = i / 6 * TAU + 0.5
		ring[i + 1] = at(0.06, math.cos(a) * 0.24, math.sin(a) * 0.13)
	end
	local function face(a: number, b: number, c: number, tone: any, crease: number)
		if up < 0 then
			b, c = c, b
		end
		into:Triangle(a, b, c, tone, crease, owner)
	end
	for i = 0, 5 do
		local a, b = ring[i + 1], ring[(i + 1) % 6 + 1]
		local tone = if math.cos((i + 0.5) / 6 * TAU + 0.5) > -0.3 then one else other
		face(nose, a, b, tone, -1)
		face(root, b, a, tone, -1)
	end
	local top, low = at(-0.62, 0.26, 0), at(-0.62, -0.24, 0)
	face(root, top, low, one, 0.5)
	face(root, low, top, one, 0.5)
	local e = at(0.27, 0.05, 0.13)
	local ink = Colour.of(Glow.INK)
	local corner = { at(0.33, 0.05, 0.12), at(0.27, 0.12, 0.13), at(0.21, 0.05, 0.14), at(0.27, -0.02, 0.13) }
	for i = 1, 4 do
		face(e, corner[i], corner[i % 4 + 1], ink, -1)
	end
end

function Glow.inside(outline: { any }, x: number, y: number): boolean
	local inside = false
	for i, p in outline do
		local q = outline[i % #outline + 1]
		if (p[2] > y) ~= (q[2] > y) and x < (q[1] - p[1]) * (y - p[2]) / (q[2] - p[2]) + p[1] then
			inside = not inside
		end
	end
	return inside
end

function Glow.dots(Shape: Any, body: Any, list: { { number } }, into: Any, colour: any?): Any
	for _, p in list do
		Glow.on(body, Glow.disc(Shape, p[3], p[3], colour or Glow.AQUA, 10), p[1], p[2], into, 0.12)
	end
	return into
end

function Glow.pieces(make: Any, body: Any, light: Any): { any }
	return {
		make.Craft.piece(body, "Plaster", { tile = false }),
		make.Craft.piece(light, "Neon", { light = true }),
	}
end

function Glow.with(make: Any, body: Any, more: Any?): { any }
	if more then
		body:Add(more)
	end
	-- Dull and without a picture: on smooth plastic the low sun wipes out every flat eye.
	return { make.Craft.piece(body, "Plaster", { tile = false }) }
end

return Glow
