--[[
	Ink: what many things of Toon Meadows have in common: faces, the white sticker rim that lifts a thing off any
	background, wavy lines. A helper of the recipes in Kit/, no recipe itself. `Shape` and `Craft` come from `make`.
]]

type Any = any

local Ink = {}

Ink.INK = 0x1B1B2F
Ink.GOLD = 0xFFD23F
Ink.BARK = 0xB5703F
Ink.CREAM = 0xFFF3DC
Ink.CHEEK = 0xFF8FA3

-- A white rim outside the ink line, as on a sticker: seen before a blue sky and before a dark one.
function Ink.sticker(pieces: Any, plain: Any, line: number, rim: number, colour: any?): Any
	pieces[1].shape:Hull(line + rim, colour or 0xFFFFFF, { of = plain, uneven = 0, below = 0 })
	return pieces
end

-- A flat disc that faces +z, drawn as it is: no light, no line.
function Ink.disc(Shape: Any, width: number, height: number, colour: any, points: number?): Any
	local out = Shape.new()
	local middle = out:Vertex(0, 0, 0)
	local count = points or 14
	for i = 1, count do
		local a = i / count * 2 * math.pi
		out:Vertex(math.cos(a) * width / 2, math.sin(a) * height / 2, 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, Shape.Colour.of(colour), -1, 0)
	end
	return out:Calm(0.95)
end

-- How far the ball of an eye of this size stands out at x, y.
local function dome(size: number, x: number, y: number): number
	return size * 0.22 * math.sqrt(math.max(0, 1 - (x / (size * 0.5)) ^ 2 - (y / (size * 0.625)) ^ 2))
end

-- A round spot that lies on the ball of an eye.
local function spot(
	Shape: Any,
	out: Any,
	size: number,
	x: number,
	y: number,
	rx: number,
	ry: number,
	colour: any,
	up: number,
	n: number
)
	local tint = Shape.Colour.of(colour)
	local middle = out:Vertex(x, y, dome(size, x, y) + size * up * 1.3)
	for i = 1, n do
		local a = i / n * 2 * math.pi
		local px, py = x + math.cos(a) * rx, y + math.sin(a) * ry
		out:Vertex(px, py, dome(size, px, py) + size * up)
	end
	for i = 1, n do
		out:Triangle(middle, middle + i, middle + i % n + 1, tint, -1, 0)
	end
end

-- A cartoon eye facing +z: an ink rim, a white ball that stands out, a pupil with a light on it. look = { x, y } from -1 to 1.
-- iris = colour of a ring around the pupil. lid = 0 to 1 from above.
function Ink.eye(Shape: Any, size: number, options: any?): Any
	local o = options or {}
	local look = o.look or { 0, 0 }
	local n = o.points or 11 -- more for what comes near the lens
	local out = Shape.new()
	local ink, white = Shape.Colour.of(Ink.INK), Shape.Colour.of(o.white or 0xFFFFFF)
	local middle = out:Vertex(0, 0, dome(size, 0, 0))
	for _, r in { 0.56, 0.86, 1 } do
		for i = 1, n do
			local a = i / n * 2 * math.pi
			local x, y = math.cos(a) * r * size / 2, math.sin(a) * r * size * 0.625
			out:Vertex(x, y, if r == 1 then -size * 0.03 else dome(size, x, y))
		end
	end
	for i = 1, n do
		local k = i % n + 1
		out:Triangle(middle, middle + i, middle + k, white, -1, 0)
		for ring = 0, 1 do
			local from = middle + ring * n
			local tint = if ring == 0 then white else ink
			out:Triangle(from + i, from + n + i, from + n + k, tint, -1, 0)
			out:Triangle(from + i, from + n + k, from + k, tint, -1, 0)
		end
	end
	if o.pupil ~= false then
		local x, y = look[1] * size * 0.15, look[2] * size * 0.2
		local wide = if o.iris then 0.27 else 0.22
		if o.iris then
			spot(Shape, out, size, x, y, size * wide, size * wide * 1.3, o.iris, 0.014, 12)
			wide = 0.18
		end
		spot(Shape, out, size, x, y, size * wide, size * wide * 1.32, Ink.INK, 0.03, o.points or 9)
		spot(Shape, out, size, x + size * 0.08, y + size * 0.13, size * 0.085, size * 0.1, 0xFFFFFF, 0.05, 6)
	end
	if o.lid then
		-- A lid that lies on the ball, its lower edge a thick line.
		local low = 1 - 2 * o.lid
		local rows, across = 3, 8
		local skin = Shape.Colour.of(o.skin or 0x74DB4C)
		local before
		local edge = {}
		for r = 0, rows do
			local y = (1 + (low - 1) * (r / rows) ^ 0.8) * 1.02
			local half = math.sqrt(math.max(0, 1.06 - y * y)) * 0.5 * size
			local now = {}
			for i = 0, across do
				local x = -half + 2 * half * i / across
				now[i] = out:Vertex(x, y * 0.625 * size, dome(size, x, y * 0.625 * size) + size * 0.055)
				if r == rows then
					edge[i + 1] = { x, y * 0.625 * size, dome(size, x, y * 0.625 * size) + size * 0.055 }
				end
			end
			if before then
				for i = 1, across do
					out:Triangle(before[i - 1], now[i - 1], now[i], skin, -1, 0)
					out:Triangle(before[i - 1], now[i], before[i], skin, -1, 0)
				end
			end
			before = now
		end
		out:Add(
			Shape.tube(
				edge,
				size * 0.04,
				{ sides = 4, smooth = 1, cap = "flat", colour = Ink.INK, soft = 180 }
			)
		)
	end
	return out:Calm(0.7):Minor()
end

-- A line of ink through points { x, y } or { x, y, z }, thick in the middle, thin at its ends.
function Ink.line(Shape: Any, points: { { number } }, thick: number, colour: any?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], p[3] or 0 }
	end
	return Shape.tube(list, function(share)
		return thick * (0.45 + 0.55 * math.sin(share * math.pi))
	end, { sides = 4, smooth = 3, colour = colour or Ink.INK, soft = 180 })
		:Calm(0.95)
		:Minor()
end

-- An open laughing mouth facing +z: a lip of ink around it, dark inside, a tongue that is round; width across, tall down from y = 0.
function Ink.mouth(Shape: Any, width: number, tall: number, options: any?): Any
	local o = options or {}
	local out = Shape.new()
	local count = o.points or 12
	local deep = Shape.Colour.of(o.deep or 0x8E1F3C)
	local dark = Shape.Colour.dark(deep, 0.5)
	local middle = out:Vertex(0, -tall * 0.22, 0)
	local lip = {}
	for i = 0, count do
		local a = math.pi + math.pi * i / count
		out:Vertex(math.cos(a) * width / 2, math.sin(a) * tall, 0)
		lip[i + 1] = { math.cos(a) * width / 2, math.sin(a) * tall, width * 0.02 }
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i + 1, deep, -1, 0)
	end
	out:Triangle(middle, middle + count + 1, middle + 1, dark, -1, 0)
	for i = 1, #out.f do
		out.c[i] = if out.f[i] == middle then dark else deep
	end
	for i = 1, 2 do
		lip[count + 1 + i] = { width / 2 - width * i / 3, -tall * 0.05, width * 0.02 }
	end
	out:Add(
		Shape.tube(lip, width * 0.05, { closed = true, sides = 3, smooth = 1, colour = Ink.INK, soft = 180 })
	)
	local tongue = Ink.disc(Shape, width * 0.52, tall * 0.5, o.tongue or 0xFF7F96, o.points or 10)
	tongue.z[1] = width * 0.09 -- it is round
	out:Add(tongue, 0, -tall * 0.66, width * 0.02)
	if o.teeth then
		out:Add(
			Shape.box(Vector3.new(width * 0.6, tall * 0.2, width * 0.06), { colour = 0xFFFFFF }):Calm(0.9),
			0,
			-tall * 0.13,
			width * 0.03
		)
	end
	return out:Calm(0.8):Minor()
end

-- Puts a flat thing on the front of a body, turned with its skin there.
function Ink.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?)
	local z, nx, ny, nz = body:Front(x, y)
	if z then
		local turn = math.deg(math.atan2(nx, nz))
		local tilt = -math.deg(math.asin(math.clamp(ny, -1, 1)))
		into:Add(
			thing:Turn(tilt, turn, 0),
			x + nx * (lift or 0.05),
			y + ny * (lift or 0.05),
			z + nz * (lift or 0.05)
		)
	end
	return into
end

-- Points of a closed ring in the plane z = 0; bend(angle) -> radius, z.
function Ink.ring(count: number, bend: (number) -> (number, number?)): { { number } }
	local points = {}
	for i = 1, count do
		local a = (i - 1) / count * 2 * math.pi
		local r, z = bend(a)
		points[i] = { math.cos(a) * r, math.sin(a) * r, z or 0 }
	end
	return points
end

return Ink
