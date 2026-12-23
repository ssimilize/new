--[[
	Lux: what the things of Neon Stage have in common. Light is the subject here, and it has to glow on a phone without
	bloom. So it is painted three times: a white core, its colour around it, and the same colour once more, weaker, on the
	dark body beside it (Lux.lit). Bodies are a dark violet that can still be read, pink from below, where the stage is.

		Lux.body(shape, { rim, calm, tint })      the light of the stage on a dark body (tint: from below)
		Lux.lit(shape, fn(x, y, z) -> studs, colour, reach, share?)      the glow of a lamp on the body next to it
		Lux.neon(Shape, points, radius, { colour, closed, sides, out })  a tube of light. out(x, y, z) -> direction in which
		                                                                  it is looked at (+z without it)
		Lux.disc(Shape, width, height, colour, points)     Lux.on(body, thing, x, y, into, lift)
		Lux.eye(Shape, size, { look, iris, points })       a big wet eye with stars in it      Lux.lid   a closed one
		Lux.face(Shape, body, into, { ... })               eyes, cheeks, mouth on the front of a body
]]

type Any = any

local Lux = {}

Lux.PINK, Lux.CYAN, Lux.PURPLE, Lux.GOLD = 0xFF2E9A, 0x25E7FF, 0x8A5BFF, 0xFFD84A
Lux.BODY, Lux.DEEP, Lux.INK = 0x2B1C78, 0x170D4A, 0x120A38
Lux.CHEEK, Lux.MOUTH, Lux.TONGUE = 0xFF7DBB, 0x8A1450, 0xFF8FB4

local TAU = 2 * math.pi

function Lux.body(shape: Any, options: Any?): Any
	local o = options or {}
	local Colour = shape.Colour
	local rim = o.rim or 1
	shape:Paint(function(_, _, _, _, ny, _, colour)
		local under = math.clamp(-ny, 0, 1) ^ 1.4
		local over = math.clamp(ny, 0, 1) ^ 2
		return Colour.mix(
			Colour.mix(colour, o.tint or 0xE0349C, under * 0.42 * rim),
			0x5FC8FF,
			over * 0.26 * rim
		)
	end)
	return shape:Calm(o.calm or 0.55)
end

function Lux.lit(
	shape: Any,
	far: (number, number, number) -> number,
	colour: Any,
	reach: number,
	share: number?
): Any
	local Colour = shape.Colour
	return shape:Paint(function(x, y, z, _, _, _, old)
		local near = math.clamp(1 - far(x, y, z) / reach, 0, 1)
		return Colour.mix(old, colour, near * near * (share or 0.85))
	end)
end

function Lux.neon(Shape: Any, points: Any, radius: any, options: Any): Any
	local o = options
	local out = Shape.tube(points, radius, {
		sides = o.sides or 6,
		closed = o.closed,
		smooth = o.smooth or (if o.closed then 1 else nil),
		cap = o.cap or "round",
		colour = o.colour,
		up = o.up,
	})
	local Colour, white = Shape.Colour, Shape.Colour.mix(o.colour, 0xFFFFFF, o.core or 0.62)
	return out:Paint(function(x, y, z, nx, ny, nz)
		local dx, dy, dz = 0, 0, 1
		if o.out then
			dx, dy, dz = o.out(x, y, z)
		end
		local facing = nx * dx + ny * dy + nz * dz
		return Colour.mix(o.colour, white, math.clamp((facing - 0.35) * 2.4, 0, 1))
	end)
end

function Lux.ring(radius: number, count: number, z: number?): { { number } }
	local list = {}
	for i = 0, count - 1 do
		local a = i / count * TAU
		list[i + 1] = { math.cos(a) * radius, math.sin(a) * radius, z or 0 }
	end
	return list
end

-- The same lying down: around the y axis.
function Lux.belt(radius: number, count: number, y: number): { { number } }
	local list = {}
	for i = 0, count - 1 do
		local a = i / count * TAU
		list[i + 1] = { math.cos(a) * radius, y, math.sin(a) * radius }
	end
	return list
end

function Lux.outward(x: number, _: number, z: number): (number, number, number)
	local size = math.sqrt(x * x + z * z) + 1e-6
	return x / size, 0, z / size
end

function Lux.disc(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

-- Any flat form around its own middle, facing +z.
function Lux.flat(Shape: Any, outline: { any }, colour: any): Any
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

-- An outline with round corners.
function Lux.round(points: { { number } }, radius: number, steps: number?): { { number } }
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

-- Lays a flat thing on the front of a body, tilted as the skin is there.
function Lux.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if not z then
		return into
	end
	local away = lift or 0.05
	thing:Turn(-math.deg(math.asin(math.clamp(ny, -1, 1))), 0, 0):Turn(0, math.deg(math.atan2(nx, nz)), 0)
	return into:Add(thing, x + nx * away, y + ny * away, z + nz * away)
end

-- Lays a drawing (made flat, at x and y) on a round body, every corner of it by itself: nothing of it dips under the skin.
function Lux.wrap(body: Any, drawing: Any, lift: number?, size: number?): Any
	local away = lift or 0.1
	return drawing:Fine(size or 4):Warp(function(x, y, z)
		local front = body:Front(x, y)
		return x, y, (front or 0) + away + z
	end)
end

-- Half a disc, flat above, round below.
function Lux.bowl(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

function Lux.eye(Shape: Any, size: number, options: Any?): Any
	local o = options or {}
	local n = o.points or 18
	local look = o.look or { 0, 0 }
	local x, y = look[1] * size * 0.08, look[2] * size * 0.1
	local out = Lux.disc(Shape, size, size * 1.22, Lux.INK, n)
	-- The iris: dark above, its colour below, like glass with light falling through.
	local iris = Lux.disc(Shape, size * 0.86, size * 1.06, o.iris or Lux.PURPLE, n)
	iris:Paint(function(_, v)
		return Shape.Colour.mix(o.iris or Lux.PURPLE, Lux.INK, math.clamp(v / size * 1.7 + 0.42, 0, 1))
	end)
	out:Add(iris, x, y, size * 0.03)
	out:Add(
		Lux.disc(Shape, size * 0.4, size * 0.46, 0xFFFFFF, math.max(10, n // 2)),
		x - size * 0.13,
		y + size * 0.27,
		size * 0.06
	)
	out:Add(
		Lux.disc(Shape, size * 0.18, size * 0.2, 0xFFFFFF, 8),
		x + size * 0.17,
		y - size * 0.2,
		size * 0.06
	)
	return out
end

-- A line on a face through points { x, y }.
function Lux.line(Shape: Any, points: { { number } }, thick: number, colour: any?, fine: boolean?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], 0 }
	end
	return Shape.tube(list, thick / 2, {
		sides = if fine then 6 else 4,
		smooth = if fine then 4 else 2,
		colour = colour or Lux.INK,
		soft = 180,
		flat = 0.4,
	}):Calm(0.95)
end

--[[
	size of an eye, y, apart, eyes = "open" | "happy" | "sleep" | "wink", mouth = "sing" | "smile" | "oh" | "cat" | false,
	wide, low (how far under the eyes), iris, cheeks = false, look, points, lift
]]
function Lux.face(Shape: Any, body: Any, into: Any, options: Any): Any
	local o = options
	local size, y, apart, lift = o.size, o.y or 0, o.apart, o.lift or 0.06
	local fine = (o.points or 0) >= 24
	for side = -1, 1, 2 do
		local mood = o.eyes or "open"
		if mood == "wink" then
			mood = if side == 1 then "happy" else "open"
		end
		local eye = if mood == "open"
			then Lux.eye(Shape, size, { iris = o.iris, look = o.look, points = o.points })
			elseif mood == "happy" then Lux.line(Shape, {
				{ -size * 0.48, -size * 0.18 },
				{ -size * 0.28, size * 0.2 },
				{ size * 0.28, size * 0.2 },
				{ size * 0.48, -size * 0.18 },
			}, size * 0.17, nil, fine)
			else Lux.line(Shape, {
				{ -size * 0.5, size * 0.12 },
				{ -size * 0.25, -size * 0.18 },
				{ size * 0.25, -size * 0.18 },
				{ size * 0.5, size * 0.12 },
			}, size * 0.15, nil, fine)
		Lux.on(body, eye, side * apart, y, into, lift)
		if o.cheeks ~= false then
			Lux.on(
				body,
				Lux.disc(Shape, size * 0.72, size * 0.42, o.cheek or Lux.CHEEK, if fine then 24 else 12),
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
		local mouth = Lux.bowl(Shape, wide, wide * 0.8, Lux.MOUTH, if fine then 24 else 14)
		mouth:Add(
			Lux.disc(Shape, wide * 0.6, wide * 0.4, Lux.TONGUE, if fine then 20 else 10),
			0,
			-wide * 0.52,
			lift * 0.6
		)
		Lux.on(body, mouth, 0, at, into, lift)
	elseif o.mouth == "oh" then
		Lux.on(
			body,
			Lux.disc(Shape, wide * 0.7, wide * 0.92, Lux.MOUTH, if fine then 32 else 16),
			0,
			at,
			into,
			lift
		)
	elseif o.mouth == "cat" then
		Lux.on(
			body,
			Lux.line(Shape, {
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
		Lux.on(
			body,
			Lux.line(Shape, {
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

-- Dark body, light, and what is drawn on it: at most three pieces.
function Lux.with(make: Any, body: Any, light: Any?, more: Any?, options: Any?): { any }
	local o = options or {}
	if more then
		body:Add(more)
	end
	local pieces =
		{ make.Craft.piece(body, o.material or "SmoothPlastic", { reflectance = o.reflectance or 0 }) }
	if light then
		table.insert(pieces, make.Craft.piece(light, "Neon", { light = true, blink = o.blink }))
	end
	return pieces
end

return Lux
