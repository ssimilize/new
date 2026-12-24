--[[
	Stone: what the things of the Dragon Castles have in common. It is night, and everything can be read: stone is lavender with
	violet shade, never grey; red turns to plum, gold to a warm brown, green and blue to indigo. The moon comes from the upper
	front left, and lit windows throw some warmth up from below.

		Stone.lit(shape, { calm, deep })          paints light and shade on whatever colours the shape has
		Stone.crown(Shape, radius, y, { ... })    battlements in a ring, on a tower          Stone.row(...) in a straight line
		Stone.cone(Shape, radius, high, colour)   a round roof with a rim and a ball of gold on its tip
		Stone.window(Shape, wide, high)           a warm window with a frame, flat, front +z
		Stone.flag(Shape, long, high, colour)     a swallow-tailed pennant that waves away along +x
		Stone.box, disc, bowl, flat, line, round, on, cull   flat drawings, and how they are laid on a body
		Stone.eye, face                           a wet eye with an iris; eyes, cheeks and mouth on the front of a body
		Stone.with(make, body, more)              the pieces of a recipe
]]

type Any = any

local Stone = {}

Stone.WALL, Stone.PALE, Stone.DEEP = 0xB7A5F0, 0xDCCDFF, 0x5B4BB8
Stone.RED, Stone.GOLD, Stone.CREAM, Stone.BLUE = 0xEE3D57, 0xFFC23A, 0xFFF1D6, 0x2FA8D8
Stone.WOOD, Stone.IRON, Stone.WINDOW, Stone.LEAF = 0xB4683C, 0x3A2F7A, 0xFFD35C, 0x2F9E78
Stone.INK, Stone.CHEEK, Stone.MOUTH, Stone.TONGUE = 0x1E1448, 0xFF8FA0, 0x7E1A46, 0xFF7F93

local TAU = 2 * math.pi

function Stone.lit(shape: Any, options: Any?): Any
	local o = options or {}
	local Colour, deep = shape.Colour, o.deep or 0.72
	shape:Paint(function(_, _, _, nx, ny, nz, old)
		local light = nx * -0.42 + ny * 0.62 + nz * 0.58
		local r, g, b = Colour.split(old)
		local shade = if math.min(r, b) > 150
			then 0x5643BC
			elseif r - b > 60 and g < 130 then 0x6E1468
			elseif r - b > 40 then 0xA23A4A
			else 0x1E1A6E
		local under = math.clamp(-ny - 0.5, 0, 1) * 0.35 -- lamps below
		local dark = math.clamp(0.42 - light * 0.75, 0, 1) * (deep - under)
		local out = Colour.mix(Colour.mix(old, shade, dark), 0xFFF3DC, math.clamp(light - 0.7, 0, 1) * 0.7)
		if math.min(r, b) > 150 then -- the last light of the evening from the right
			out = Colour.mix(out, 0xFF9CB4, math.clamp(nx * 0.75 - ny * 0.2 - 0.3, 0, 1) * 0.55)
		end
		return Colour.mix(out, 0xFFA06A, under * 0.4)
	end)
	return shape:Calm(o.calm or 0.6)
end

-- Battlements in a ring: teeth of stone that stand on y, their outside at `radius`.
function Stone.crown(Shape: Any, radius: number, y: number, options: Any?): Any
	local o = options or {}
	local out = Shape.new()
	local count, high = o.count or 8, o.high or radius * 0.3
	local wide = o.wide or TAU * radius / count * 0.52
	local thick = o.thick or radius * 0.2
	for i = 0, count - 1 do
		local a = (i + (o.turn or 0)) / count * TAU
		out:Add(
			Shape.box(Vector3.new(wide, high, thick), { colour = o.colour or Stone.PALE }),
			CFrame.new(math.cos(a) * (radius - thick / 2), y + high / 2, math.sin(a) * (radius - thick / 2))
				* CFrame.Angles(0, math.pi / 2 - a, 0)
		)
	end
	return out
end

-- The same in a line along x, from the middle.
function Stone.row(Shape: Any, long: number, count: number, high: number, thick: number, colour: any?): Any
	local out = Shape.new()
	local step = long / count
	for i = 0, count - 1 do
		out:Add(
			Shape.box(Vector3.new(step * 0.56, high, thick), { colour = colour or Stone.PALE }),
			(i - (count - 1) / 2) * step,
			high / 2,
			0
		)
	end
	return out
end

function Stone.cone(Shape: Any, radius: number, high: number, colour: any, options: Any?): Any
	local o = options or {}
	local r, h = radius, high
	local out = Shape.lathe({
		{ 0, h * 0.02 },
		{ r * 0.9, 0 },
		{ r * 1.08, h * 0.015, true },
		{ r * 1.04, h * 0.1, true },
		{ r * 0.72, h * 0.34 },
		{ r * 0.36, h * 0.68 },
		{ r * 0.07, h, true },
		{ 0, h },
	}, { sides = o.sides or 12, colour = colour })
	-- Two bands of darker tiles, so that it is not a party hat.
	for _, band in o.bands or { { 0.36, 0.44 }, { 0.66, 0.73 } } do
		out:Split(function(_, y)
			return math.min(y - h * band[1], h * band[2] - y)
		end, function(_, _, _, _, _, _, old)
			return Shape.Colour.mix(old or colour, Stone.INK, 0.3)
		end)
	end
	if o.ball ~= false then
		out:Add(Shape.ball(r * 0.3, 2):Paint(Stone.GOLD), 0, h + r * 0.1, 0)
	end
	return out
end

function Stone.window(Shape: Any, wide: number, high: number, options: Any?): Any
	local o = options or {}
	local w, h = wide / 2, high
	local function arch(grow: number, colour: any): Any
		local g = w + grow
		return Stone.flat(Shape, {
			{ -g, -grow },
			{ g, -grow },
			{ g, h - w * 0.9 },
			{ g * 0.62, h - w * 0.2 + grow * 0.6 },
			{ 0, h + grow },
			{ -g * 0.62, h - w * 0.2 + grow * 0.6 },
			{ -g, h - w * 0.9 },
		}, colour)
	end
	local out = arch(o.frame or wide * 0.18, o.rim or 0x4A3A9E)
	local lift = o.lift or 0.12
	out:Add(arch(0, o.colour or Stone.WINDOW), 0, 0, lift)
	if o.cross ~= false then
		local t = wide * 0.07
		out:Add(
			Stone.flat(Shape, { { -t, 0 }, { t, 0 }, { t, h * 0.96 }, { -t, h * 0.96 } }, 0xC46A2E),
			0,
			0,
			lift * 1.6
		)
		out:Add(
			Stone.flat(
				Shape,
				{ { -w, h * 0.5 - t }, { w, h * 0.5 - t }, { w, h * 0.5 + t }, { -w, h * 0.5 + t } },
				0xC46A2E
			),
			0,
			0,
			lift * 1.7
		)
	end
	return out
end

-- Two-sided, its mast side at x = 0, from y = 0 to `high`.
function Stone.flag(Shape: Any, long: number, high: number, colour: any, stripe: any?): Any
	local out, cells = Shape.new(), 6
	local before
	for i = 0, cells do
		local t = i / cells
		local z = math.sin(t * 5) * high * 0.16 * t
		local dip = math.sin(t * 4 + 1) * high * 0.06
		-- The tail is cut out like that of a swallow.
		local middle = high * 0.5 + dip
		local x = t * long
		local row = {
			out:Vertex(x, high * (0.04 + 0.16 * t) + dip, z),
			out:Vertex(if i == cells then x - long * 0.2 else x, middle, z),
			out:Vertex(x, high * (0.96 - 0.16 * t) + dip, z),
		}
		if before then
			for k = 1, 2 do
				local tint = Shape.Colour.of(if (i % 3 == 0) and stripe then stripe else colour)
				local a, b, c, d = before[k], row[k], row[k + 1], before[k + 1]
				out:Triangle(a, b, c, tint, 0.2, 0)
				out:Triangle(a, c, d, tint, 0.2, 0)
				out:Triangle(a, c, b, tint, 0.2, 0)
				out:Triangle(a, d, c, tint, 0.2, 0)
			end
		end
		before = row
	end
	return out
end

function Stone.box(Shape: Any, x: number, y: number, z: number, colour: any?): Any
	return Shape.box(Vector3.new(x, y, z), { colour = colour or Stone.WALL })
end

function Stone.disc(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

function Stone.flat(Shape: Any, outline: { any }, colour: any): Any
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

function Stone.round(points: { { number } }, radius: number, steps: number?): { { number } }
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

function Stone.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if not z then
		return into
	end
	local away = lift or 0.05
	thing:Turn(-math.deg(math.asin(math.clamp(ny, -1, 1))), 0, 0):Turn(0, math.deg(math.atan2(nx, nz)), 0)
	return into:Add(thing, x + nx * away, y + ny * away, z + nz * away)
end

function Stone.bowl(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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

function Stone.eye(Shape: Any, size: number, options: Any?): Any
	local o = options or {}
	local n = o.points or 18
	local look = o.look or { 0, 0 }
	local x, y = look[1] * size * 0.08, look[2] * size * 0.1
	local out = Stone.disc(Shape, size, size * 1.22, Stone.INK, n)
	-- The iris: dark above, its colour below, like glass with light falling through.
	local iris = Stone.disc(Shape, size * 0.86, size * 1.06, o.iris or 0x8A5BFF, n)
	iris:Paint(function(_, v)
		return Shape.Colour.mix(o.iris or 0x8A5BFF, Stone.INK, math.clamp(v / size * 1.7 + 0.42, 0, 1))
	end)
	out:Add(iris, x, y, size * 0.03)
	out:Add(
		Stone.disc(Shape, size * 0.4, size * 0.46, 0xFFFFFF, math.max(10, n // 2)),
		x - size * 0.13,
		y + size * 0.27,
		size * 0.06
	)
	out:Add(
		Stone.disc(Shape, size * 0.18, size * 0.2, 0xFFFFFF, 8),
		x + size * 0.17,
		y - size * 0.2,
		size * 0.06
	)
	return out
end

function Stone.line(Shape: Any, points: { { number } }, thick: number, colour: any?, fine: boolean?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], 0 }
	end
	return Shape.tube(list, thick / 2, {
		sides = if fine then 6 else 4,
		smooth = if fine then 4 else 2,
		colour = colour or Stone.INK,
		soft = 180,
		flat = 0.4,
	}):Calm(0.95)
end

function Stone.face(Shape: Any, body: Any, into: Any, options: Any): Any
	local o = options
	local size, y, apart, lift = o.size, o.y or 0, o.apart, o.lift or 0.06
	local fine = (o.points or 0) >= 24
	for side = -1, 1, 2 do
		local mood = o.eyes or "open"
		if mood == "wink" then
			mood = if side == 1 then "happy" else "open"
		end
		local eye = if mood == "open"
			then Stone.eye(Shape, size, { iris = o.iris, look = o.look, points = o.points })
			elseif mood == "happy" then Stone.line(Shape, {
				{ -size * 0.48, -size * 0.18 },
				{ -size * 0.28, size * 0.2 },
				{ size * 0.28, size * 0.2 },
				{ size * 0.48, -size * 0.18 },
			}, size * 0.17, nil, fine)
			else Stone.line(Shape, {
				{ -size * 0.5, size * 0.12 },
				{ -size * 0.25, -size * 0.18 },
				{ size * 0.25, -size * 0.18 },
				{ size * 0.5, size * 0.12 },
			}, size * 0.15, nil, fine)
		Stone.on(body, eye, side * apart, y, into, lift)
		if o.cheeks ~= false then
			Stone.on(
				body,
				Stone.disc(Shape, size * 0.72, size * 0.42, o.cheek or Stone.CHEEK, if fine then 24 else 12),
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
		local mouth = Stone.bowl(Shape, wide, wide * 0.8, Stone.MOUTH, if fine then 24 else 14)
		mouth:Add(
			Stone.disc(Shape, wide * 0.6, wide * 0.4, Stone.TONGUE, if fine then 20 else 10),
			0,
			-wide * 0.52,
			lift * 0.6
		)
		Stone.on(body, mouth, 0, at, into, lift)
	elseif o.mouth == "oh" then
		Stone.on(
			body,
			Stone.disc(Shape, wide * 0.7, wide * 0.92, Stone.MOUTH, if fine then 32 else 16),
			0,
			at,
			into,
			lift
		)
	elseif o.mouth == "cat" then
		Stone.on(
			body,
			Stone.line(Shape, {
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
		Stone.on(
			body,
			Stone.line(Shape, {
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

function Stone.cull(shape: Any, hidden: (number, number, number) -> boolean): Any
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

function Stone.with(make: Any, body: Any, more: Any?): { any }
	if more then
		body:Add(more)
	end
	-- Dull and without a picture: on smooth plastic the low sun wipes out every flat eye.
	return { make.Craft.piece(body, "Plaster", { tile = false }) }
end

return Stone
