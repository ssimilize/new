--[[
	Stone: what the things of the Moon have in common: faces with big dark eyes, threads of light, rings. A helper of the
	recipes in Kit/, no recipe itself. Everything here lies flat and looks to +z.
]]

type Any = any

local Stone = {}

Stone.INK = 0x141633
Stone.PALE = 0xE4E7F5 -- hares, dust
Stone.GREY = 0xB9BCC9
Stone.DEEP = 0x59608F -- stone in the shade
Stone.NIGHT = 0x2B3063
Stone.BLUE = 0x4DA3FF -- light inside the stone
Stone.GOLD = 0xFFD75E
Stone.CREAM = 0xFFF3B0 -- moonlight
Stone.CRUST = 0xE9A24C -- baked
Stone.FIRE = 0xFF8A3D
Stone.BLUSH = 0xFFA5B8

-- A flat disc, drawn as it is.
function Stone.disc(Shape: Any, width: number, height: number, colour: any, points: number?): Any
	local out = Shape.new()
	local middle = out:Vertex(0, 0, 0)
	local count = points or 12
	for i = 1, count do
		local a = i / count * 2 * math.pi
		out:Vertex(math.cos(a) * width / 2, math.sin(a) * height / 2, 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, Shape.Colour.of(colour), -1, 0)
	end
	return out:Calm(0.95)
end

-- A line of ink through points { x, y, z? }, thick in the middle.
function Stone.line(Shape: Any, points: { { number } }, thick: number, colour: any?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], p[3] or 0 }
	end
	return Shape.tube(list, function(share)
		return thick * (0.5 + 0.5 * math.sin(share * math.pi))
	end, { sides = 4, smooth = 3, colour = colour or Stone.INK, soft = 180 })
		:Calm(0.95)
		:Minor()
end

-- A big dark eye with the night sky in it, a ball in its socket: two lights and a blue floor. rim = a pale ring around it, for
-- dark faces. For somebody small; giants have eyes of Craft.Faces.
function Stone.eye(Shape: Any, size: number, options: any?): Any
	local o = options or {}
	local a, b, deep = size / 2, size * 0.62, size * 0.27
	local function height(x: number, y: number): number
		return deep * math.sqrt(math.max(0, 1 - (x / a) ^ 2 - (y / b) ^ 2)) + size * 0.02
	end
	local function lie(
		width: number,
		tall: number,
		colour: any,
		points: number,
		x: number,
		y: number,
		up: number
	)
		return Stone.disc(Shape, width, tall, colour, points):Move(x, y, 0):Warp(function(px, py, pz)
			return px, py, pz + height(px, py) + up
		end)
	end
	local out = Shape.lathe(
		{ { 0, 1 }, { 0.62, 0.8 }, { 1, 0 } },
		{ sides = 12, colour = Stone.INK, soft = 180, open = true }
	)
		:Turn(90, 0, 0)
		:Scale(a, b, deep)
	if o.rim then
		out:Add(Stone.disc(Shape, size * 1.3, size * 1.55, o.rim, 14), 0, 0, -size * 0.02)
	end
	out:Add(lie(size * 0.62, size * 0.36, o.deep or 0x3E63C9, 9, 0, -size * 0.32, 0))
	local x, y = 0.16, 0.24
	if o.look then
		x, y = x + o.look[1] * 0.1, y + o.look[2] * 0.12
	end
	out:Add(lie(size * 0.36, size * 0.4, 0xFFFFFF, 9, x * size, y * size, size * 0.03))
	out:Add(lie(size * 0.17, size * 0.17, 0xFFFFFF, 6, -0.2 * size, -0.12 * size, size * 0.03))
	return out:Minor()
end

-- An eye that is shut: a bow with lashes. up = true: shut for joy.
function Stone.shut(Shape: Any, size: number, up: boolean?): Any
	local way = if up then -1 else 1
	local bow = {}
	for i = 0, 4 do
		local u = i / 2 - 1
		bow[i + 1] = { u * size / 2, (u * u - 1) * size * 0.3 * way }
	end
	local out = Stone.line(Shape, bow, size * 0.085)
	if not up then
		for i = -1, 1 do
			out:Add(
				Stone.line(
					Shape,
					{ { i * size * 0.3, -size * 0.27 }, { i * size * 0.42, -size * 0.46 } },
					size * 0.06
				)
			)
		end
	end
	return out:Minor()
end

-- An open mouth, its upper edge at y = 0.
function Stone.mouth(Shape: Any, width: number, tall: number, colour: any?): Any
	local out = Shape.new()
	local function bowl(w: number, h: number, tone: any, z: number)
		local middle = out:Vertex(0, -h * 0.4, z)
		local count = 10
		for i = 0, count do
			local a = math.pi + math.pi * i / count
			out:Vertex(math.cos(a) * w / 2, math.sin(a) * h, z)
		end
		for i = 1, count do
			out:Triangle(middle, middle + i, middle + i + 1, Shape.Colour.of(tone), -1, 0)
		end
		out:Triangle(middle, middle + count + 1, middle + 1, Shape.Colour.of(tone), -1, 0)
	end
	bowl(width, tall, colour or Stone.INK, 0)
	out:Add(Stone.disc(Shape, width * 0.52, tall * 0.44, 0xFF7F96, 8), 0, -tall * 0.68, width * 0.03)
	return out:Calm(0.95):Minor()
end

-- Puts a flat thing on the front of a body, turned with its skin there.
function Stone.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if z then
		local off = lift or 0.05
		into:Add(
			thing:Turn(-math.deg(math.asin(math.clamp(ny, -1, 1))), math.deg(math.atan2(nx, nz)), 0),
			x + nx * off,
			y + ny * off,
			z + nz * off
		)
	end
	return into
end

--[[ A whole face on a body, `size` = how wide the eyes stand apart.
	mood  "awake" "nap" "glad" "oh"      look = { x, y }     cheeks = colour or false     mouth = false for none     rim ]]
function Stone.face(
	Shape: Any,
	body: Any,
	x: number,
	y: number,
	size: number,
	mood: string,
	options: any?
): Any
	local o = options or {}
	local into = Shape.new()
	local lift = o.lift or size * 0.04
	for _, side in { -1, 1 } do
		local eye = if mood == "nap"
			then Stone.shut(Shape, size * 0.62)
			elseif mood == "glad" then Stone.shut(Shape, size * 0.56, true)
			else Stone.eye(
				Shape,
				size * (o.eye or (if mood == "oh" then 0.6 else 0.48)),
				{ look = o.look, rim = o.rim }
			)
		Stone.on(body, eye, x + side * size / 2, y, into, lift)
		if o.cheeks ~= false then
			Stone.on(
				body,
				Stone.disc(Shape, size * 0.42, size * 0.24, o.cheeks or Stone.BLUSH, 9):Minor(),
				x + side * size * 0.84,
				y - size * 0.48,
				into,
				lift
			)
		end
	end
	if o.mouth ~= false then
		local low = y - size * 0.42
		local mouth
		if mood == "oh" then
			mouth = Stone.disc(Shape, size * 0.26, size * 0.36, Stone.INK, 10):Minor()
			low -= size * 0.16
		elseif mood == "glad" then
			mouth = Stone.mouth(Shape, size * 0.52, size * 0.34)
		else
			local w = size * (if mood == "nap" then 0.14 else 0.2)
			mouth = Stone.line(
				Shape,
				{ { -w, 0 }, { -w / 2, -w * 0.6 }, { 0, -w * 0.05 }, { w / 2, -w * 0.6 }, { w, 0 } },
				size * 0.04
			)
		end
		Stone.on(body, mouth, x, low, into, lift * 1.4)
	end
	return into
end

-- Points of a closed ring in the plane z = 0.
function Stone.ring(count: number, radius: any): { { number } }
	local points = {}
	for i = 1, count do
		local a = (i - 1) / count * 2 * math.pi
		local r, z = radius, 0
		if type(radius) == "function" then
			r, z = radius(a)
		end
		points[i] = { math.cos(a) * r, math.sin(a) * r, z or 0 }
	end
	return points
end

-- The outline of a crescent, `r` big, open to the right; bite = how far the other circle is moved in (share of r).
function Stone.crescent(r: number, bite: number, inner: number, steps: number?): { { number } }
	-- Where the two circles meet.
	local d, r2 = bite * r, inner * r
	local x = (d * d + r * r - r2 * r2) / (2 * d)
	local y = math.sqrt(math.max(r * r - x * x, 0))
	local a1, a2 = math.atan2(y, x), math.atan2(y, x - d)
	local count, points = steps or 18, {}
	for i = 0, count do
		local a = a1 + (2 * math.pi - 2 * a1) * i / count
		table.insert(points, { math.cos(a) * r, math.sin(a) * r })
	end
	for i = 1, count - 1 do
		local a = 2 * math.pi - a2 - (2 * math.pi - 2 * a2) * i / count
		table.insert(points, { d + math.cos(a) * r2, math.sin(a) * r2 })
	end
	return points
end

-- The same crescent as a body, as thick as `deep`: a tube that is fat in the middle and thin at its tips.
function Stone.sickle(Shape: any, r: number, bite: number, inner: number, deep: number, options: any?): any
	local o = options or {}
	local d, r2 = bite * r, inner * r
	local x = (d * d + r * r - r2 * r2) / (2 * d)
	local from = math.atan2(math.sqrt(math.max(r * r - x * x, 0)), x) + (o.tips or 0.05)
	local count = o.steps or 12
	local points, half = {}, {}
	for i = 0, count do
		local a = from + (2 * math.pi - 2 * from) * i / count
		-- From the outside inwards, along the ray to the middle, until the other circle begins.
		local cx, cy = math.cos(a), math.sin(a)
		local b = -cx * d
		local near = -b + math.sqrt(math.max(b * b - d * d + r2 * r2, 0))
		half[i + 1] = math.max((r - near) / 2, r * 0.02)
		points[i + 1] = { cx * (r + near) / 2, cy * (r + near) / 2, 0 }
	end
	local most = 0
	for _, w in half do
		most = math.max(most, w)
	end
	return Shape.tube(points, function(t)
		local at = t * count
		local i = math.min(math.floor(at), count - 1)
		return half[i + 1] + (half[i + 2] - half[i + 1]) * (at - i)
	end, {
		sides = o.sides or 8,
		smooth = 1,
		cap = "point",
		flat = deep / (2 * most),
		up = Vector3.zAxis,
		colour = o.colour,
	})
end

-- Stone with a face, or anything of several parts: the first list is the body.
function Stone.join(make: Any, pieces: Any, face: Any?, light: Any?): Any
	if face then
		pieces[1].shape:Add(face)
	end
	if light then
		return make.Craft.pieces(pieces, { make.Craft.piece(light, "Neon", { light = true }) })
	end
	return pieces
end

return Stone
