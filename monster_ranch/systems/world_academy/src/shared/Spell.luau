--[[
	Spell: what the things of the Star Academy have in common. Night, and a thousand candles: warm light from the upper front left, green
	blue in the shade, and a green shine from the northern lights behind. Velvet, gold, old books, wax.

		Spell.lit(shape, { calm, deep })                   paints light and shade on whatever colours the shape has
		Spell.band(shape, field, low, high, colour)        a strip in another colour, cut sharp
		Spell.disc, bowl, flat, line, round, on, cull      flat drawings, and how they are laid on a body
		Spell.eye, face                                    a wet eye with an iris; eyes, cheeks and mouth on the front of a body
		Spell.fill(Shape, outline, colour)     any outline filled flat       Spell.offset(outline, by)    the same, wider
		Spell.star(Shape, radius, thick, colour)           a round five-pointed star, front +z
		Spell.hat(Shape, wide, high, bend, colour, ribbon) a pointed hat with a brim, its tip bent over, a ribbon and stars on it; y = 0 is
		                                                   the brim
		Spell.book(Shape, x, y, z, colour)                 a closed book lying flat, its middle at 0: cover, pages, a gold edge
		Spell.with(make, body, more)                       the pieces of a recipe
]]

type Any = any

local Spell = {}

Spell.VELVET, Spell.DEEP, Spell.WINE = 0x7A4FC0, 0x4A2E86, 0xB83A68
Spell.GOLD, Spell.LIGHT, Spell.WAX, Spell.PAGE = 0xFFC94A, 0xFFF0A8, 0xFFF1D2, 0xFFF3D8
Spell.MOSS, Spell.TEAL, Spell.STONE, Spell.WOOD = 0x3FA87C, 0x1F8F92, 0x8FA6B8, 0xA86A3C
Spell.OWL, Spell.OWLDARK, Spell.DOWN = 0xB07A48, 0x7A4C34, 0xFFE8C4
Spell.INK, Spell.CHEEK, Spell.MOUTH, Spell.TONGUE = 0x16263C, 0xFF9A86, 0x7E1F3E, 0xFF8A8C

local TAU = 2 * math.pi

function Spell.lit(shape: Any, options: Any?): Any
	local o = options or {}
	local Colour, deep = shape.Colour, o.deep or 0.6
	shape:Paint(function(_, _, _, nx, ny, nz, old)
		local light = nx * -0.42 + ny * 0.56 + nz * 0.64
		local r, g, b = Colour.split(old)
		local shade = if math.min(r, g, b) > 165
			then 0x6FA6A8
			elseif r > 210 and g > 150 then 0xB85A3A
			elseif r > 180 and g < 120 then 0x5E1650
			elseif g > r + 20 then 0x0F4A5E
			elseif r - b > 40 then 0x4A2A48
			else 0x1C1E5C
		local dark = math.clamp(0.42 - light * 0.75, 0, 1) * deep
		local out = Colour.mix(Colour.mix(old, shade, dark), 0xFFEDB4, math.clamp(light - 0.68, 0, 1) * 0.75)
		-- The northern lights, from behind and from the right.
		return Colour.mix(out, 0x8CF0B4, math.clamp(-nz * 0.5 + nx * 0.7 - 0.4, 0, 1) * 0.55)
	end)
	return shape:Calm(o.calm or 0.7)
end

type Field = (number, number, number) -> number

-- A strip where low < field < high in another colour, cut sharp. field must be linear, or the triangles small.
function Spell.band(shape: Any, field: Field, low: number, high: number, colour: any): Any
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

function Spell.disc(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

function Spell.flat(Shape: Any, outline: { any }, colour: any): Any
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

function Spell.round(points: { { number } }, radius: number, steps: number?): { { number } }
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

function Spell.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if not z then
		return into
	end
	local away = lift or 0.05
	thing:Turn(-math.deg(math.asin(math.clamp(ny, -1, 1))), 0, 0):Turn(0, math.deg(math.atan2(nx, nz)), 0)
	return into:Add(thing, x + nx * away, y + ny * away, z + nz * away)
end

function Spell.bowl(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

function Spell.eye(Shape: Any, size: number, options: Any?): Any
	local o = options or {}
	local n = o.points or 18
	local look = o.look or { 0, 0 }
	local x, y = look[1] * size * 0.08, look[2] * size * 0.1
	local out = Spell.disc(Shape, size, size * 1.22, Spell.INK, n)
	-- The iris: dark above, its colour below, like glass with light falling through.
	local iris = Spell.disc(Shape, size * 0.86, size * 1.06, o.iris or 0x8A5BFF, n)
	iris:Paint(function(_, v)
		return Shape.Colour.mix(o.iris or 0x8A5BFF, Spell.INK, math.clamp(v / size * 1.7 + 0.42, 0, 1))
	end)
	out:Add(iris, x, y, size * 0.03)
	out:Add(
		Spell.disc(Shape, size * 0.4, size * 0.46, 0xFFFFFF, math.max(10, n // 2)),
		x - size * 0.13,
		y + size * 0.27,
		size * 0.06
	)
	out:Add(
		Spell.disc(Shape, size * 0.18, size * 0.2, 0xFFFFFF, 8),
		x + size * 0.17,
		y - size * 0.2,
		size * 0.06
	)
	return out
end

function Spell.line(Shape: Any, points: { { number } }, thick: number, colour: any?, fine: boolean?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], 0 }
	end
	return Shape.tube(list, thick / 2, {
		sides = if fine then 6 else 4,
		smooth = if fine then 4 else 2,
		colour = colour or Spell.INK,
		soft = 180,
		flat = 0.4,
	}):Calm(0.95)
end

function Spell.face(Shape: Any, body: Any, into: Any, options: Any): Any
	local o = options
	local size, y, apart, lift = o.size, o.y or 0, o.apart, o.lift or 0.06
	local fine = (o.points or 0) >= 24
	for side = -1, 1, 2 do
		local mood = o.eyes or "open"
		if mood == "wink" then
			mood = if side == 1 then "happy" else "open"
		end
		local eye = if mood == "open"
			then Spell.eye(Shape, size, { iris = o.iris, look = o.look, points = o.points })
			elseif mood == "happy" then Spell.line(Shape, {
				{ -size * 0.48, -size * 0.18 },
				{ -size * 0.28, size * 0.2 },
				{ size * 0.28, size * 0.2 },
				{ size * 0.48, -size * 0.18 },
			}, size * 0.17, nil, fine)
			else Spell.line(Shape, {
				{ -size * 0.5, size * 0.12 },
				{ -size * 0.25, -size * 0.18 },
				{ size * 0.25, -size * 0.18 },
				{ size * 0.5, size * 0.12 },
			}, size * 0.15, nil, fine)
		Spell.on(body, eye, side * apart, y, into, lift)
		if o.cheeks ~= false then
			Spell.on(
				body,
				Spell.disc(Shape, size * 0.72, size * 0.42, o.cheek or Spell.CHEEK, if fine then 24 else 12),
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
		local mouth = Spell.bowl(Shape, wide, wide * 0.8, Spell.MOUTH, if fine then 24 else 14)
		mouth:Add(
			Spell.disc(Shape, wide * 0.6, wide * 0.4, Spell.TONGUE, if fine then 20 else 10),
			0,
			-wide * 0.52,
			lift * 0.6
		)
		Spell.on(body, mouth, 0, at, into, lift)
	elseif o.mouth == "oh" then
		Spell.on(
			body,
			Spell.disc(Shape, wide * 0.7, wide * 0.92, Spell.MOUTH, if fine then 32 else 16),
			0,
			at,
			into,
			lift
		)
	elseif o.mouth == "cat" then
		Spell.on(
			body,
			Spell.line(Shape, {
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
		Spell.on(
			body,
			Spell.line(Shape, {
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

function Spell.cull(shape: Any, hidden: (number, number, number) -> boolean): Any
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
function Spell.fill(Shape: Any, outline: { any }, colour: any): Any
	return Spell.cull(Shape.slab(outline, 0.02, { colour = colour }), function(_, _, z)
		return z < 0.009
	end):Calm(0.95)
end

-- The same outline, `by` wider on every side.
function Spell.offset(outline: { any }, by: number): { any }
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

function Spell.star(Shape: Any, radius: number, thick: number, colour: any): Any
	return Shape.slab(
		Shape.Outline.star(5, radius, radius * 0.56, 0.5),
		thick,
		{ puff = thick * 0.6, rings = 1, colour = colour }
	)
end

-- A pointed hat. Its tip leans over to the right, `bend` studs, and hangs down a little.
function Spell.hat(Shape: Any, wide: number, high: number, bend: number, colour: any, ribbon: any): Any
	local r = wide * 0.31
	local out = Shape.lathe({
		{ 0, 0.2 },
		{ wide * 0.47, -0.02 * high },
		{ wide * 0.5, 0.02 * high },
		{ wide * 0.4, 0.05 * high },
		{ r, 0.07 * high, true },
		{ r * 0.98, 0.2 * high, true },
		{ r * 0.7, 0.45 * high },
		{ r * 0.42, 0.72 * high },
		{ r * 0.2, 0.92 * high },
		{ 0, high },
	}, {
		sides = 20,
		smooth = 2,
		colour = colour,
		shift = function(share: number)
			local t = math.clamp((share - 0.45) / 0.55, 0, 1)
			return bend * t * t, 0
		end,
	})
	out:Paint(function(_, y, _, _, _, _, old)
		return if y > 0.07 * high and y < 0.2 * high then Shape.Colour.of(ribbon) else old
	end)
	Spell.lit(out, { deep = 0.5, calm = 0.75 })
	-- A star on the ribbon, two on the cloth.
	for _, p in { { 0, 0.14, 1.03, 0.13 }, { -0.42, 0.36, 0.8, 0.07 }, { 0.3, 0.52, 0.56, 0.08 } } do
		local one = Spell.star(Shape, wide * p[4], wide * 0.03, Spell.GOLD)
		out:Add(Spell.lit(one:Turn(-14, p[1] * 70, 0), { deep = 0.3 }), p[1] * r * 1.2, p[2] * high, r * p[3])
	end
	return out
end

function Spell.book(Shape: Any, x: number, y: number, z: number, colour: any): Any
	local out = Shape.new()
	for side = -1, 1, 2 do
		out:Add(
			Shape.box(Vector3.new(x, y * 0.12, z), { round = y * 0.05, colour = colour }),
			0,
			side * y * 0.44,
			0
		)
	end
	-- The back of the book is at -x.
	out:Add(
		Shape.box(Vector3.new(y * 0.16, y, z), { round = y * 0.07, colour = colour }),
		-x * 0.5 + y * 0.04,
		0,
		0
	)
	local pages = Shape.box(Vector3.new(x * 0.93, y * 0.78, z * 0.92), { cells = 3, colour = Spell.PAGE })
	pages:Paint(function(_, py)
		return if math.floor(py / y * 9) % 2 == 0 then Spell.PAGE else 0xEBD6AE
	end)
	out:Add(pages, 0, 0, 0)
	for side = -1, 1, 2 do
		for end_ = -1, 1, 2 do
			out:Add(
				Shape.box(Vector3.new(x * 0.14, y * 0.16, z * 0.14), { colour = Spell.GOLD }),
				x * 0.44,
				side * y * 0.44,
				end_ * z * 0.44
			)
		end
	end
	return Spell.lit(out, { deep = 0.55 })
end

function Spell.with(make: Any, body: Any, more: Any?): { any }
	if more then
		body:Add(more)
	end
	-- Dull and without a picture: on smooth plastic the low sun wipes out every flat eye.
	return { make.Craft.piece(body, "Plaster", { tile = false }) }
end

return Spell
