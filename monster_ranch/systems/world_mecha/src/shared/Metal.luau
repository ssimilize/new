--[[
	Metal: what the things of the Robot Hangar have in common. The sun comes up over the planet: cool white light from the upper front
	left, blue in the shade, and from below the orange of the morning. Armour is planes with cut corners, few strong colours, thin dark
	seams; joints are dark, what is alive glows.

		Metal.lit(shape, { calm, deep })                      paints light and shade on whatever colours the shape has
		Metal.section(wide, deep, cut, keel, back)            a cross section { x, z }: a box with cut corners, a keel in front (and behind)
		Metal.loft(Shape, rows, colour, { soft, plain })      armour between cross sections. rows = { { y, section, x, z } ... }, upwards
		Metal.band(shape, field, low, high, colour)           colours where low < field < high, cut sharp. field(x, y, z) must be linear
		Metal.seam(shape, field, at, wide)                    the same as a thin dark line
		Metal.warn(Shape, wide, high, step)                   black stripes, askew, flat, to be laid on something yellow
		Metal.disc, bowl, flat, line, round, on, cull         flat drawings, and how they are laid on a body
		Metal.eye, face                                       a wet eye with an iris; eyes, cheeks and mouth on the front of a body
		Metal.fill(Shape, outline, colour)     any outline filled flat       Metal.offset(outline, by)     the same, wider
		Metal.with(make, body, more)                          the pieces of a recipe
]]

type Any = any

local Metal = {}

Metal.WHITE, Metal.GREY, Metal.DARK = 0xFCFAF4, 0xB9C4D6, 0x2C3560
Metal.TEAL, Metal.CORAL, Metal.GOLD, Metal.GLOW = 0x12879A, 0xFF6238, 0xFFC02E, 0x86FFE6
Metal.STRAW, Metal.PLUM = 0xFFDD55, 0x5A3A8E
Metal.INK, Metal.CHEEK, Metal.MOUTH, Metal.TONGUE = 0x1C2145, 0xFF9A78, 0x8A2440, 0xFF8A8C

local TAU = 2 * math.pi

function Metal.lit(shape: Any, options: Any?): Any
	local o = options or {}
	local Colour, deep = shape.Colour, o.deep or 0.62
	shape:Paint(function(_, _, _, nx, ny, nz, old)
		local light = nx * -0.42 + ny * 0.62 + nz * 0.6
		local r, g, b = Colour.split(old)
		local shade = if math.min(r, g, b) > 150
			then 0x8496DC
			elseif r > 200 and g > 150 then 0xD0642A
			elseif r > 200 then 0xA02050
			else 0x18235E
		-- Two tones with a short way between them: how armour is painted.
		local t = math.clamp((light + 0.02) / 0.42, 0, 1)
		local dark = (1 - t * t * (3 - 2 * t)) * deep
		local out =
			Colour.mix(Colour.mix(old, shade, dark), 0xFFFFFF, math.clamp((light - 0.84) / 0.16, 0, 1) * 0.55)
		-- The morning, from below.
		return Colour.mix(out, 0xFFA05E, math.clamp(-ny * 0.8 + nx * 0.42 - 0.3, 0, 1) * 0.55)
	end)
	return shape:Calm(o.calm or 0.7)
end

function Metal.section(wide: number, deep: number, cut: number, keel: number?, back: number?): { { number } }
	local w, d, c = wide / 2, deep / 2, math.min(cut, wide * 0.45, deep * 0.45)
	return {
		{ 0, d + (keel or 0) },
		{ w - c, d },
		{ w, d - c },
		{ w, -d + c },
		{ w - c, -d },
		{ 0, -d - (back or 0) },
		{ c - w, -d },
		{ -w, c - d },
		{ -w, d - c },
		{ c - w, d },
	}
end

function Metal.loft(Shape: Any, rows: { { any } }, colour: any, options: Any?): Any
	local o = options or {}
	local out = Shape.new()
	local tint, crease = Shape.Colour.of(colour), math.cos(math.rad(o.soft or 16))
	local owner = if o.plain == false then 0 else out:Part("box")
	local made: { { number } } = {}
	for r, row in rows do
		made[r] = {}
		for i, p in row[2] do
			made[r][i] = out:Vertex(p[1] + (row[3] or 0), row[1], p[2] + (row[4] or 0))
		end
	end
	local count = #made[1]
	for r = 2, #made do
		for i = 1, count do
			local n = i % count + 1
			out:Quad(made[r - 1][i], made[r - 1][n], made[r][n], made[r][i], tint, crease, owner)
		end
	end
	for _, r in { 1, #made } do
		local x, y, z = 0, 0, 0
		for _, id in made[r] do
			x += out.x[id] / count
			y += out.y[id] / count
			z += out.z[id] / count
		end
		local middle = out:Vertex(x, y, z)
		for i = 1, count do
			local a, b = made[r][i], made[r][i % count + 1]
			if r == 1 then
				a, b = b, a
			end
			out:Triangle(middle, a, b, tint, crease, owner)
		end
	end
	return out:Outward()
end

type Field = (number, number, number) -> number

function Metal.band(shape: Any, field: Field, low: number, high: number, colour: any): Any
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

function Metal.seam(shape: Any, field: Field, at: number, wide: number): Any
	return Metal.band(shape, field, at - wide / 2, at + wide / 2, function(old)
		return shape.Colour.mix(old, Metal.DARK, 0.72)
	end)
end

function Metal.warn(Shape: Any, wide: number, high: number, step: number): Any
	local out = Shape.new()
	local count = math.max(1, math.floor((wide - high) / step / 2 + 0.5))
	local from = -(count * 2 - 1) * step / 2 - high / 2
	for k = 0, count - 1 do
		local x = from + k * step * 2
		out:Add(Metal.flat(Shape, {
			{ x, -high / 2 },
			{ x + step, -high / 2 },
			{ x + step + high, high / 2 },
			{ x + high, high / 2 },
		}, Metal.INK))
	end
	return out
end

function Metal.disc(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

function Metal.flat(Shape: Any, outline: { any }, colour: any): Any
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

function Metal.round(points: { { number } }, radius: number, steps: number?): { { number } }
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

function Metal.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if not z then
		return into
	end
	local away = lift or 0.05
	thing:Turn(-math.deg(math.asin(math.clamp(ny, -1, 1))), 0, 0):Turn(0, math.deg(math.atan2(nx, nz)), 0)
	return into:Add(thing, x + nx * away, y + ny * away, z + nz * away)
end

function Metal.bowl(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

function Metal.eye(Shape: Any, size: number, options: Any?): Any
	local o = options or {}
	local n = o.points or 18
	local look = o.look or { 0, 0 }
	local x, y = look[1] * size * 0.08, look[2] * size * 0.1
	local out = Metal.disc(Shape, size, size * 1.22, Metal.INK, n)
	-- The iris: dark above, its colour below, like glass with light falling through.
	local iris = Metal.disc(Shape, size * 0.86, size * 1.06, o.iris or 0x8A5BFF, n)
	iris:Paint(function(_, v)
		return Shape.Colour.mix(o.iris or 0x8A5BFF, Metal.INK, math.clamp(v / size * 1.7 + 0.42, 0, 1))
	end)
	out:Add(iris, x, y, size * 0.03)
	out:Add(
		Metal.disc(Shape, size * 0.4, size * 0.46, 0xFFFFFF, math.max(10, n // 2)),
		x - size * 0.13,
		y + size * 0.27,
		size * 0.06
	)
	out:Add(
		Metal.disc(Shape, size * 0.18, size * 0.2, 0xFFFFFF, 8),
		x + size * 0.17,
		y - size * 0.2,
		size * 0.06
	)
	return out
end

function Metal.line(Shape: Any, points: { { number } }, thick: number, colour: any?, fine: boolean?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], 0 }
	end
	return Shape.tube(list, thick / 2, {
		sides = if fine then 6 else 4,
		smooth = if fine then 4 else 2,
		colour = colour or Metal.INK,
		soft = 180,
		flat = 0.4,
	}):Calm(0.95)
end

function Metal.face(Shape: Any, body: Any, into: Any, options: Any): Any
	local o = options
	local size, y, apart, lift = o.size, o.y or 0, o.apart, o.lift or 0.06
	local fine = (o.points or 0) >= 24
	for side = -1, 1, 2 do
		local mood = o.eyes or "open"
		if mood == "wink" then
			mood = if side == 1 then "happy" else "open"
		end
		local eye = if mood == "open"
			then Metal.eye(Shape, size, { iris = o.iris, look = o.look, points = o.points })
			elseif mood == "happy" then Metal.line(Shape, {
				{ -size * 0.48, -size * 0.18 },
				{ -size * 0.28, size * 0.2 },
				{ size * 0.28, size * 0.2 },
				{ size * 0.48, -size * 0.18 },
			}, size * 0.17, nil, fine)
			else Metal.line(Shape, {
				{ -size * 0.5, size * 0.12 },
				{ -size * 0.25, -size * 0.18 },
				{ size * 0.25, -size * 0.18 },
				{ size * 0.5, size * 0.12 },
			}, size * 0.15, nil, fine)
		Metal.on(body, eye, side * apart, y, into, lift)
		if o.cheeks ~= false then
			Metal.on(
				body,
				Metal.disc(Shape, size * 0.72, size * 0.42, o.cheek or Metal.CHEEK, if fine then 24 else 12),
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
		local mouth = Metal.bowl(Shape, wide, wide * 0.8, Metal.MOUTH, if fine then 24 else 14)
		mouth:Add(
			Metal.disc(Shape, wide * 0.6, wide * 0.4, Metal.TONGUE, if fine then 20 else 10),
			0,
			-wide * 0.52,
			lift * 0.6
		)
		Metal.on(body, mouth, 0, at, into, lift)
	elseif o.mouth == "oh" then
		Metal.on(
			body,
			Metal.disc(Shape, wide * 0.7, wide * 0.92, Metal.MOUTH, if fine then 32 else 16),
			0,
			at,
			into,
			lift
		)
	elseif o.mouth == "cat" then
		Metal.on(
			body,
			Metal.line(Shape, {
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
		Metal.on(
			body,
			Metal.line(Shape, {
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

function Metal.cull(shape: Any, hidden: (number, number, number) -> boolean): Any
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
function Metal.fill(Shape: Any, outline: { any }, colour: any): Any
	return Metal.cull(Shape.slab(outline, 0.02, { colour = colour }), function(_, _, z)
		return z < 0.009
	end):Calm(0.95)
end

-- The same outline, `by` wider on every side.
function Metal.offset(outline: { any }, by: number): { any }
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

function Metal.with(make: Any, body: Any, more: Any?): { any }
	if more then
		body:Add(more)
	end
	-- Dull and without a picture: on smooth plastic the low sun wipes out every flat eye.
	return { make.Craft.piece(body, "Plaster", { tile = false }) }
end

return Metal
