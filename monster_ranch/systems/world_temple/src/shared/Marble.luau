--[[
	Marble: what the things of the Temple of the Winds have in common. White marble on white clouds is lost, so its shade is
	lavender and strong, its light warm; gold turns to orange in the shade, laurel to a blue green. Nothing is grey.

		Marble.stone(shape, { calm, deep })       paints light and shade on whatever colours the shape has
		Marble.column(Shape, height, radius, { sides, colour, fine })     fluted, foot and capital, stands on 0
		Marble.roof(Shape, wide, deep, high, { ... })     a gable roof on 0, its front +z, with a golden rim and a field
		Marble.leaf(Shape, long, wide, colour)    a leaf that lies along +y, bent          Marble.wreath(Shape, radius, ...)
		Marble.bolt(Shape, high, wide, thick)     a zigzag of gold
		Marble.disc, bowl, flat, line, on, cull   flat drawings, and how they are laid on a body (from Lux of Neon Stage)
		Marble.eye, face                          a wet eye with an iris; eyes, cheeks and mouth on the front of a body
		Marble.with(make, body, more)             the pieces of a recipe
]]

type Any = any

local Marble = {}

Marble.WHITE, Marble.SHADE, Marble.DEEP = 0xFBF1E6, 0x97A0F0, 0x5560C4
Marble.GOLD, Marble.LEAF, Marble.RED, Marble.BLUE = 0xFFC22E, 0x5FB04A, 0xE8433F, 0x3F8CF0
Marble.INK, Marble.CHEEK, Marble.MOUTH, Marble.TONGUE = 0x2E2A5E, 0xFF9C8A, 0x8E2440, 0xFF8C94

local TAU = 2 * math.pi

-- The light comes from the upper front left, and the sky throws some back from below: who climbs looks at undersides.
function Marble.stone(shape: Any, options: Any?): Any
	local o = options or {}
	local Colour, deep = shape.Colour, o.deep or 0.78
	shape:Paint(function(_, _, _, nx, ny, nz, old)
		local light = nx * -0.42 + ny * 0.62 + nz * 0.58
		local r, _, b = Colour.split(old)
		local pale = math.min(r, b) > 150
		local shade = if pale then Marble.SHADE elseif r - b > 60 then 0xC9501A else 0x23307A
		local under = math.clamp(-ny - 0.55, 0, 1) * 0.35 -- light of the clouds below
		local dark = math.clamp(0.42 - light * 0.75, 0, 1) * (deep - under) * (if pale then 1 else 0.8)
		return Colour.mix(Colour.mix(old, shade, dark), 0xFFFFFF, math.clamp(light - 0.72, 0, 1) * 0.6)
	end)
	return shape:Calm(o.calm or 0.6)
end

function Marble.column(Shape: Any, height: number, radius: number, options: Any?): Any
	local o = options or {}
	local r, h = radius, height
	local sides = o.sides or 10
	local fluted = o.fine
	local out = Shape.lathe({
		{ 0, 0 },
		{ r * 1.45, 0, true },
		{ r * 1.45, r * 0.5, true },
		{ r * 1.05, r * 0.8 },
		{ r, h * 0.3 },
		{ r * 0.82, h - r * 1.7 },
		{ r * 1.1, h - r * 1.3 },
		{ r * 1.5, h - r * 0.75, true },
		{ r * 1.5, h, true },
		{ 0, h },
	}, {
		sides = sides,
		colour = o.colour or Marble.WHITE,
		wave = if fluted
			then function(angle, share)
				return if share > 0.12 and share < 0.86 then 1 + 0.055 * math.cos(angle * sides / 2) else 1
			end
			else nil,
	})
	-- Two golden scrolls on the front, two behind.
	for side = -1, 1, 2 do
		for face = -1, if o.back then 1 else -1, 2 do
			local scroll = Shape.lathe(
				{ { 0, r * 0.42 }, { r * 0.62, r * 0.3 }, { r * 0.62, 0 } },
				{ sides = 9, colour = Marble.GOLD }
			)
			out:Add(scroll:Turn(-90 * face, 0, 0):Move(side * r * 1.15, h - r * 0.95, -face * r * 1.2))
		end
	end
	return out
end

function Marble.box(Shape: Any, x: number, y: number, z: number, colour: any?): Any
	return Shape.box(Vector3.new(x, y, z), { colour = colour or Marble.WHITE })
end

-- wide along x, deep along z, high from the eaves to the ridge.
function Marble.roof(Shape: Any, wide: number, deep: number, high: number, options: Any?): Any
	local o = options or {}
	local thick = o.thick or high * 0.2
	local out = Shape.new()
	local long = math.sqrt((wide / 2) ^ 2 + high ^ 2)
	local tilt = math.deg(math.atan2(high, wide / 2))
	for side = -1, 1, 2 do
		local plate = Marble.box(Shape, long + thick, thick, deep, o.tiles or Marble.GOLD)
		-- Rows of tiles: darker stripes from end to end, a hair above the plate.
		for i = 1, o.rows or 0 do
			local at = ((i - 0.5) / o.rows - 0.5) * long
			local stripe = Marble.flat(Shape, {
				{ at - 1.5, -deep / 2 + 1 },
				{ at + 1.5, -deep / 2 + 1 },
				{ at + 1.5, deep / 2 - 1 },
				{ at - 1.5, deep / 2 - 1 },
			}, o.stripe or 0xD9622A)
			plate:Add(stripe:Turn(-90, 0, 0), 0, thick / 2 + 0.25, 0)
		end
		out:Add(plate:Turn(0, 0, -side * tilt), side * wide / 4, high / 2 + thick * 0.4, 0)
	end
	for face = -1, 1, 2 do
		-- The field of the gable, a little behind the rim.
		local field =
			Marble.flat(Shape, { { -wide / 2, 0 }, { wide / 2, 0 }, { 0, high } }, o.field or Marble.BLUE)
		if face < 0 then
			field:Turn(0, 180, 0)
		end
		out:Add(field, 0, 0, face * (deep / 2 - thick * 0.7))
	end
	return out
end

-- From 0 along +y, its front +z, bent a little to the front.
function Marble.leaf(Shape: Any, long: number, wide: number, colour: any, bend: number?): Any
	local out, rows = Shape.new(), 5
	local before
	for i = 0, rows do
		local t = i / rows
		local w = wide / 2 * math.sin(math.pi * (t * 0.93 + 0.05) ^ 0.8)
		local z = (bend or 0.16) * long * math.sin(t * math.pi)
		local row = {
			out:Vertex(-w, t * long, z - w * 0.35),
			out:Vertex(0, t * long, z + w * 0.12),
			out:Vertex(w, t * long, z - w * 0.35),
		}
		if before then
			for k = 1, 2 do
				local tint = if k == 1 then colour else Shape.Colour.mix(colour, 0xFFFFFF, 0.24)
				tint = Shape.Colour.of(tint)
				for face = 0, 1 do
					local a, b, c, d = before[k], before[k + 1], row[k + 1], row[k]
					if face == 1 then
						a, b, c, d = b, a, d, c
					end
					out:Triangle(a, b, c, tint, 0.2, 0)
					out:Triangle(a, c, d, tint, 0.2, 0)
				end
			end
		end
		before = row
	end
	return out
end

-- Around the z axis, open at the top like that of a winner. pairs = how many leaves on each side.
function Marble.wreath(Shape: Any, radius: number, pairs: number, long: number, options: Any?): Any
	local o = options or {}
	local out = Shape.new()
	local line = {}
	for side = -1, 1, 2 do
		for i = 0, pairs - 1 do
			local a = -math.pi / 2 + side * (0.12 + i / pairs * (o.open or 2.6))
			local x, y = math.cos(a) * radius, math.sin(a) * radius
			for k = -1, 1, 2 do
				local colour = if o.colours
					then o.colours[(i + (k + 1) // 2) % #o.colours + 1]
					else Marble.LEAF
				-- Along the ring, spread to both sides.
				local along = math.deg(a) + (if side > 0 then 0 else 180) + k * 34
				local leaf = Marble.leaf(Shape, long * (1 - 0.25 * i / pairs), long * 0.42, colour)
				out:Add(leaf:Turn(0, 0, along), x, y, k * long * 0.04)
			end
		end
	end
	for i = 0, 20 do
		local a = -math.pi / 2 + (i / 20 * 2 - 1) * (o.open or 2.6)
		line[i + 1] = { math.cos(a) * radius, math.sin(a) * radius, 0 }
	end
	out:Add(Shape.tube(line, long * 0.07, { sides = 4, colour = o.stem or 0xC98A12 }))
	return out
end

-- Stands on its point at 0, `high` studs tall.
function Marble.bolt(Shape: Any, high: number, wide: number, thick: number): Any
	local w = wide / 2
	local line = {
		{ 0, 0 },
		{ w * 0.95, 0.46 * high },
		{ w * 0.22, 0.44 * high },
		{ w * 1.1, 0.78 * high },
		{ w * 0.42, 0.76 * high },
		{ w * 0.95, high },
		{ -w * 0.5, high },
		{ -w * 1.05, 0.58 * high },
		{ -w * 0.3, 0.6 * high },
		{ -w * 0.85, 0.3 * high },
		{ -w * 0.12, 0.32 * high },
	}
	local out = Shape.slab(line, thick, { colour = Marble.GOLD, round = thick * 0.28, steps = 1 })
	return out:Paint(function(_, y, _, _, _, nz)
		return Shape.Colour.mix(
			0xFF9A1E,
			0xFFF08A,
			math.clamp(0.25 + 0.5 * y / high + 0.3 * math.abs(nz), 0, 1)
		)
	end)
end

function Marble.disc(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

function Marble.flat(Shape: Any, outline: { any }, colour: any): Any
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

function Marble.round(points: { { number } }, radius: number, steps: number?): { { number } }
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

function Marble.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if not z then
		return into
	end
	local away = lift or 0.05
	thing:Turn(-math.deg(math.asin(math.clamp(ny, -1, 1))), 0, 0):Turn(0, math.deg(math.atan2(nx, nz)), 0)
	return into:Add(thing, x + nx * away, y + ny * away, z + nz * away)
end

function Marble.bowl(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

function Marble.eye(Shape: Any, size: number, options: Any?): Any
	local o = options or {}
	local n = o.points or 18
	local look = o.look or { 0, 0 }
	local x, y = look[1] * size * 0.08, look[2] * size * 0.1
	local out = Marble.disc(Shape, size, size * 1.22, Marble.INK, n)
	-- The iris: dark above, its colour below, like glass with light falling through.
	local iris = Marble.disc(Shape, size * 0.86, size * 1.06, o.iris or 0x8A5BFF, n)
	iris:Paint(function(_, v)
		return Shape.Colour.mix(o.iris or 0x8A5BFF, Marble.INK, math.clamp(v / size * 1.7 + 0.42, 0, 1))
	end)
	out:Add(iris, x, y, size * 0.03)
	out:Add(
		Marble.disc(Shape, size * 0.4, size * 0.46, 0xFFFFFF, math.max(10, n // 2)),
		x - size * 0.13,
		y + size * 0.27,
		size * 0.06
	)
	out:Add(
		Marble.disc(Shape, size * 0.18, size * 0.2, 0xFFFFFF, 8),
		x + size * 0.17,
		y - size * 0.2,
		size * 0.06
	)
	return out
end

function Marble.line(Shape: Any, points: { { number } }, thick: number, colour: any?, fine: boolean?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], 0 }
	end
	return Shape.tube(list, thick / 2, {
		sides = if fine then 6 else 4,
		smooth = if fine then 4 else 2,
		colour = colour or Marble.INK,
		soft = 180,
		flat = 0.4,
	}):Calm(0.95)
end

function Marble.face(Shape: Any, body: Any, into: Any, options: Any): Any
	local o = options
	local size, y, apart, lift = o.size, o.y or 0, o.apart, o.lift or 0.06
	local fine = (o.points or 0) >= 24
	for side = -1, 1, 2 do
		local mood = o.eyes or "open"
		if mood == "wink" then
			mood = if side == 1 then "happy" else "open"
		end
		local eye = if mood == "open"
			then Marble.eye(Shape, size, { iris = o.iris, look = o.look, points = o.points })
			elseif mood == "happy" then Marble.line(Shape, {
				{ -size * 0.48, -size * 0.18 },
				{ -size * 0.28, size * 0.2 },
				{ size * 0.28, size * 0.2 },
				{ size * 0.48, -size * 0.18 },
			}, size * 0.17, nil, fine)
			else Marble.line(Shape, {
				{ -size * 0.5, size * 0.12 },
				{ -size * 0.25, -size * 0.18 },
				{ size * 0.25, -size * 0.18 },
				{ size * 0.5, size * 0.12 },
			}, size * 0.15, nil, fine)
		Marble.on(body, eye, side * apart, y, into, lift)
		if o.cheeks ~= false then
			Marble.on(
				body,
				Marble.disc(Shape, size * 0.72, size * 0.42, o.cheek or Marble.CHEEK, if fine then 24 else 12),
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
		local mouth = Marble.bowl(Shape, wide, wide * 0.8, Marble.MOUTH, if fine then 24 else 14)
		mouth:Add(
			Marble.disc(Shape, wide * 0.6, wide * 0.4, Marble.TONGUE, if fine then 20 else 10),
			0,
			-wide * 0.52,
			lift * 0.6
		)
		Marble.on(body, mouth, 0, at, into, lift)
	elseif o.mouth == "oh" then
		Marble.on(
			body,
			Marble.disc(Shape, wide * 0.7, wide * 0.92, Marble.MOUTH, if fine then 32 else 16),
			0,
			at,
			into,
			lift
		)
	elseif o.mouth == "cat" then
		Marble.on(
			body,
			Marble.line(Shape, {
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
		Marble.on(
			body,
			Marble.line(Shape, {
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

function Marble.cull(shape: Any, hidden: (number, number, number) -> boolean): Any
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

function Marble.with(make: Any, body: Any, more: Any?): { any }
	if more then
		body:Add(more)
	end
	-- Dull and without a picture: on smooth plastic the low sun wipes out every flat eye.
	return { make.Craft.piece(body, "Plaster", { tile = false }) }
end

return Marble
