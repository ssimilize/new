--[[
	Deck: what the things of the Pirate Sky have in common. The sun goes down behind the clouds: warm gold from the upper front left,
	violet in the shade, a rose shine from the clouds below. Wood is planks one can count, canvas is full of wind, and what lives here is
	soft and round.

		Deck.lit(shape, { calm, deep })                    paints light and shade on whatever colours the shape has
		Deck.planks(shape, field, wide, seed)              planks: a dark joint every `wide` of field(x, y, z), every plank its own tone
		Deck.hull(Shape, stations, { rail, colour })       the body of a ship along z. stations = { { z, half, rail, keel } ... }
		Deck.sail(Shape, wide, high, o)                    canvas full of wind, front +z, hung from y = 0 downwards. o = { deep, stripes, one,
		                                                   other, taper }
		Deck.rope(Shape, points, radius)                   a rope through these points
		Deck.disc, bowl, flat, line, round, on, cull       flat drawings, and how they are laid on a body
		Deck.eye, face                                     a wet eye with an iris; eyes, cheeks and mouth on the front of a body
		Deck.fill(Shape, outline, colour)     any outline filled flat       Deck.offset(outline, by)     the same, wider
		Deck.with(make, body, more)                        the pieces of a recipe
]]

type Any = any

local Deck = {}

Deck.WOOD, Deck.DARK, Deck.LIGHT = 0xC0763A, 0x74402A, 0xE8AE68
Deck.SAIL, Deck.RED, Deck.NAVY, Deck.GOLD, Deck.ROPE = 0xFFF2DA, 0xE0384C, 0x2C3A78, 0xFFC234, 0xE9C388
Deck.TEAL, Deck.FOAM, Deck.SUCKER = 0x25B9B4, 0xC9FFF2, 0xFFC2A6
Deck.FUR, Deck.BELLY = 0xB97F4C, 0xE2B27E
Deck.SAND, Deck.LEAF, Deck.ORANGE = 0xFFE3A6, 0x37B07A, 0xFF9A2E
Deck.INK, Deck.CHEEK, Deck.MOUTH, Deck.TONGUE = 0x35203F, 0xFF8E7C, 0x8A2440, 0xFF8A8C

local TAU = 2 * math.pi

function Deck.lit(shape: Any, options: Any?): Any
	local o = options or {}
	local Colour, deep = shape.Colour, o.deep or 0.6
	shape:Paint(function(_, _, _, nx, ny, nz, old)
		local light = nx * -0.42 + ny * 0.6 + nz * 0.6
		local r, g, b = Colour.split(old)
		local shade = if math.min(r, g, b) > 165
			then 0xB878B8
			elseif r > 210 and g > 150 then 0xC8562A
			elseif r > 200 and g < 120 then 0x7A1650
			elseif g > r + 30 then 0x23509A
			elseif r - b > 40 then 0x5A2440
			else 0x2A1C58
		local dark = math.clamp(0.42 - light * 0.75, 0, 1) * deep
		local out = Colour.mix(Colour.mix(old, shade, dark), 0xFFF0C4, math.clamp(light - 0.7, 0, 1) * 0.75)
		-- The clouds shine back, from below and from the right.
		return Colour.mix(out, 0xFF9EA6, math.clamp(-ny * 0.7 + nx * 0.45 - 0.35, 0, 1) * 0.5)
	end)
	return shape:Calm(o.calm or 0.7)
end

type Field = (number, number, number) -> number

-- A strip where low < field < high in another colour, cut sharp. field must be linear, or the triangles small.
function Deck.band(shape: Any, field: Field, low: number, high: number, colour: any): Any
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

--[[
	The body of a ship: ribs along z, each a curve from the keel up to the rail. A station is { z, half its width at the rail, height of
	the rail, depth of the keel }. Rows of planks run from bow to stern: what lies between two rows is one plank. The deck lies `rail`
	under the rail.
]]
function Deck.hull(Shape: Any, stations: { { number } }, options: Any): Any
	local out = Shape.new()
	local rows = options.rows or 6
	local rail = options.rail or 3
	local Colour = Shape.Colour
	local owner = out:Part("box")
	local crease = math.cos(math.rad(30))
	local function rib(p: { number }, t: number): (number, number)
		-- t from 0 (keel) to 1 (rail): a belly, and a little drawn in above it.
		local a = t * math.pi * 0.5
		local x = p[2] * (math.sin(a) ^ 0.62) * (1 + 0.13 * math.sin(t * math.pi) - 0.05 * t)
		return x, p[4] + (p[3] - p[4]) * (1 - math.cos(a) ^ 1.15 * 1) ^ 0.92
	end
	local made = {}
	for s, p in stations do
		made[s] = {}
		for side = -1, 1, 2 do
			made[s][side] = {}
			for r = 0, rows do
				local x, y = rib(p, r / rows)
				made[s][side][r] = out:Vertex(side * x, y, p[1])
			end
		end
	end
	for s = 2, #stations do
		for side = -1, 1, 2 do
			for r = 1, rows do
				local tone = (math.sin(r * 12.9 + (s // 2) * 4.1) * 43758.5) % 1
				local colour = if r == rows
					then Colour.of(options.trim or Deck.GOLD)
					else Colour.mix(options.colour or Deck.WOOD, Deck.DARK, 0.12 + 0.3 * tone)
				local a, b = made[s - 1][side], made[s][side]
				if side > 0 then
					out:Quad(a[r - 1], a[r], b[r], b[r - 1], colour, crease, owner)
				else
					out:Quad(b[r - 1], b[r], a[r], a[r - 1], colour, crease, owner)
				end
			end
		end
	end
	-- Bow and stern are closed, the deck lies inside.
	local deck = {}
	for s, p in stations do
		local x = rib(p, 1)
		deck[s] = {}
		for side = -1, 1, 2 do
			local inner = side * math.max(0.05, x - 0.9)
			deck[s][side] = {
				out:Vertex(side * x, p[3], p[1]),
				out:Vertex(inner, p[3], p[1]),
				out:Vertex(inner, p[3] - rail, p[1]),
				out:Vertex(0, p[3] - rail, p[1]),
			}
		end
	end
	local light, dark = Colour.of(Deck.LIGHT), Colour.of(Deck.DARK)
	for s = 2, #stations do
		for side = -1, 1, 2 do
			local a, b = deck[s - 1][side], deck[s][side]
			for k = 1, 3 do
				local colour = if k == 1
					then Colour.of(options.trim or Deck.GOLD)
					elseif k == 2 then dark
					else light
				if side > 0 then
					out:Quad(a[k], a[k + 1], b[k + 1], b[k], colour, crease, owner)
				else
					out:Quad(b[k], b[k + 1], a[k + 1], a[k], colour, crease, owner)
				end
			end
		end
	end
	for _, s in { 1, #stations } do
		local left, right = made[s][-1], made[s][1]
		for r = 1, rows do
			local colour = Colour.mix(options.colour or Deck.WOOD, Deck.DARK, 0.2 + 0.12 * (r % 2))
			if r == 1 then
				-- Both sides meet in the keel.
				if s == 1 then
					out:Triangle(left[0], left[1], right[1], colour, crease, owner)
				else
					out:Triangle(right[0], right[1], left[1], colour, crease, owner)
				end
			elseif s == 1 then
				out:Quad(left[r - 1], left[r], right[r], right[r - 1], colour, crease, owner)
			else
				out:Quad(right[r - 1], right[r], left[r], left[r - 1], colour, crease, owner)
			end
		end
	end
	return out
end

-- Canvas full of wind: stripes run from top to bottom, seams across. Both sides can be seen.
function Deck.sail(Shape: Any, wide: number, high: number, options: Any?): Any
	local o = options or {}
	local out = Shape.new()
	local deep, taper = o.deep or wide * 0.2, o.taper or 0.86
	local across, down = o.stripes or 8, o.rows or 6
	local one, other = Shape.Colour.of(o.one or Deck.SAIL), Shape.Colour.of(o.other or Deck.RED)
	local owner = out:Part("box")
	for side = 1, -1, -2 do
		local rows = {}
		for r = 0, down do
			local v = r / down
			rows[r] = {}
			for i = 0, across do
				local u = i / across * 2 - 1
				local belly = math.sin(math.pi * (0.12 + 0.8 * v)) * (1 - 0.72 * u * u)
				-- The lower edge is drawn up in the middle.
				local y = -high * (v - 0.1 * v ^ 4 * (1 - u * u))
				rows[r][i] = out:Vertex(
					u * wide / 2 * (taper + (1 - taper) * v) * (1 - 0.05 * math.sin(math.pi * v)),
					y,
					deep * belly + side * 0.14
				)
			end
		end
		for r = 1, down do
			for i = 1, across do
				local colour = if i % 2 == 0 then other else one
				local a, b, c, d = rows[r][i - 1], rows[r][i], rows[r - 1][i], rows[r - 1][i - 1]
				if side > 0 then
					out:Quad(a, b, c, d, colour, 0.5, owner)
				else
					out:Quad(d, c, b, a, colour, 0.5, owner)
				end
			end
		end
	end
	return out
end

function Deck.rope(Shape: Any, points: { any }, radius: number, smooth: number?): Any
	return Shape.tube(points, radius, { sides = 5, smooth = smooth or 1, colour = Deck.ROPE })
end

function Deck.disc(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

function Deck.flat(Shape: Any, outline: { any }, colour: any): Any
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

function Deck.round(points: { { number } }, radius: number, steps: number?): { { number } }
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

function Deck.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if not z then
		return into
	end
	local away = lift or 0.05
	thing:Turn(-math.deg(math.asin(math.clamp(ny, -1, 1))), 0, 0):Turn(0, math.deg(math.atan2(nx, nz)), 0)
	return into:Add(thing, x + nx * away, y + ny * away, z + nz * away)
end

function Deck.bowl(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

function Deck.eye(Shape: Any, size: number, options: Any?): Any
	local o = options or {}
	local n = o.points or 18
	local look = o.look or { 0, 0 }
	local x, y = look[1] * size * 0.08, look[2] * size * 0.1
	local out = Deck.disc(Shape, size, size * 1.22, Deck.INK, n)
	-- The iris: dark above, its colour below, like glass with light falling through.
	local iris = Deck.disc(Shape, size * 0.86, size * 1.06, o.iris or 0x8A5BFF, n)
	iris:Paint(function(_, v)
		return Shape.Colour.mix(o.iris or 0x8A5BFF, Deck.INK, math.clamp(v / size * 1.7 + 0.42, 0, 1))
	end)
	out:Add(iris, x, y, size * 0.03)
	out:Add(
		Deck.disc(Shape, size * 0.4, size * 0.46, 0xFFFFFF, math.max(10, n // 2)),
		x - size * 0.13,
		y + size * 0.27,
		size * 0.06
	)
	out:Add(
		Deck.disc(Shape, size * 0.18, size * 0.2, 0xFFFFFF, 8),
		x + size * 0.17,
		y - size * 0.2,
		size * 0.06
	)
	return out
end

function Deck.line(Shape: Any, points: { { number } }, thick: number, colour: any?, fine: boolean?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], 0 }
	end
	return Shape.tube(list, thick / 2, {
		sides = if fine then 6 else 4,
		smooth = if fine then 4 else 2,
		colour = colour or Deck.INK,
		soft = 180,
		flat = 0.4,
	}):Calm(0.95)
end

function Deck.face(Shape: Any, body: Any, into: Any, options: Any): Any
	local o = options
	local size, y, apart, lift = o.size, o.y or 0, o.apart, o.lift or 0.06
	local fine = (o.points or 0) >= 24
	for side = -1, 1, 2 do
		local mood = o.eyes or "open"
		if mood == "wink" then
			mood = if side == 1 then "happy" else "open"
		end
		local eye = if mood == "open"
			then Deck.eye(Shape, size, { iris = o.iris, look = o.look, points = o.points })
			elseif mood == "happy" then Deck.line(Shape, {
				{ -size * 0.48, -size * 0.18 },
				{ -size * 0.28, size * 0.2 },
				{ size * 0.28, size * 0.2 },
				{ size * 0.48, -size * 0.18 },
			}, size * 0.17, nil, fine)
			else Deck.line(Shape, {
				{ -size * 0.5, size * 0.12 },
				{ -size * 0.25, -size * 0.18 },
				{ size * 0.25, -size * 0.18 },
				{ size * 0.5, size * 0.12 },
			}, size * 0.15, nil, fine)
		Deck.on(body, eye, side * apart, y, into, lift)
		if o.cheeks ~= false then
			Deck.on(
				body,
				Deck.disc(Shape, size * 0.72, size * 0.42, o.cheek or Deck.CHEEK, if fine then 24 else 12),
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
		local mouth = Deck.bowl(Shape, wide, wide * 0.8, Deck.MOUTH, if fine then 24 else 14)
		mouth:Add(
			Deck.disc(Shape, wide * 0.6, wide * 0.4, Deck.TONGUE, if fine then 20 else 10),
			0,
			-wide * 0.52,
			lift * 0.6
		)
		Deck.on(body, mouth, 0, at, into, lift)
	elseif o.mouth == "oh" then
		Deck.on(
			body,
			Deck.disc(Shape, wide * 0.7, wide * 0.92, Deck.MOUTH, if fine then 32 else 16),
			0,
			at,
			into,
			lift
		)
	elseif o.mouth == "cat" then
		Deck.on(
			body,
			Deck.line(Shape, {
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
		Deck.on(
			body,
			Deck.line(Shape, {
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

function Deck.cull(shape: Any, hidden: (number, number, number) -> boolean): Any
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
function Deck.fill(Shape: Any, outline: { any }, colour: any): Any
	return Deck.cull(Shape.slab(outline, 0.02, { colour = colour }), function(_, _, z)
		return z < 0.009
	end):Calm(0.95)
end

-- The same outline, `by` wider on every side.
function Deck.offset(outline: { any }, by: number): { any }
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

function Deck.with(make: Any, body: Any, more: Any?): { any }
	if more then
		body:Add(more)
	end
	-- Dull and without a picture: on smooth plastic the low sun wipes out every flat eye.
	return { make.Craft.piece(body, "Plaster", { tile = false }) }
end

return Deck
