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

-- A cartoon eye facing +z: ink rim, white, a pupil with a light in it. look = { x, y } from -1 to 1. lid = 0 to 1 from above.
function Ink.eye(Shape: Any, size: number, options: any?): Any
	local o = options or {}
	local look = o.look or { 0, 0 }
	local fine = o.points -- for what comes near the lens
	local out = Ink.disc(Shape, size, size * 1.25, Ink.INK, fine or 16)
	out:Add(Ink.disc(Shape, size * 0.84, size * 1.08, o.white or 0xFFFFFF, fine or 16), 0, 0, size * 0.03)
	if o.pupil ~= false then
		local x, y = look[1] * size * 0.16, look[2] * size * 0.24
		out:Add(Ink.disc(Shape, size * 0.46, size * 0.62, Ink.INK, fine or 12), x, y, size * 0.06)
		out:Add(
			Ink.disc(Shape, size * 0.17, size * 0.2, 0xFFFFFF, if fine then 20 else 7),
			x + size * 0.08,
			y + size * 0.14,
			size * 0.09
		)
	end
	if o.lid then
		-- Half a disc from above, its lower edge a thick line.
		local lid = Shape.new()
		local count, low = 12, 1 - 2 * o.lid
		local first = math.asin(low)
		local middle = lid:Vertex(0, 0.625 * size * low, 0)
		for i = 0, count do
			local a = first + (math.pi - 2 * first) * i / count
			lid:Vertex(math.cos(a) * size * 0.5, math.sin(a) * size * 0.625, 0)
		end
		for i = 1, count do
			lid:Triangle(middle, middle + i, middle + i + 1, Shape.Colour.of(o.skin or 0x74DB4C), -1, 0)
		end
		out:Add(lid:Calm(0.8), 0, 0, size * 0.12)
		local half = math.cos(first) * size * 0.5
		out:Add(
			Shape.tube({ { -half, 0.625 * size * low, 0 }, { half, 0.625 * size * low, 0 } }, size * 0.05, {
				sides = 4,
				cap = "flat",
				colour = Ink.INK,
			}):Calm(0.95),
			0,
			0,
			size * 0.12
		)
	end
	return out:Minor()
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

-- An open laughing mouth facing +z, with a tongue; width across, tall down from y = 0.
function Ink.mouth(Shape: Any, width: number, tall: number, options: any?): Any
	local o = options or {}
	local function bowl(w: number, h: number, colour: any, z: number, into: Any)
		local shape = Shape.new()
		local middle = shape:Vertex(0, -h * 0.4, z)
		local count = o.points or 12
		for i = 0, count do
			local a = math.pi + math.pi * i / count
			shape:Vertex(math.cos(a) * w / 2, math.sin(a) * h, z)
		end
		for i = 1, count do
			shape:Triangle(middle, middle + i, middle + i + 1, Shape.Colour.of(colour), -1, 0)
		end
		shape:Triangle(middle, middle + count + 1, middle + 1, Shape.Colour.of(colour), -1, 0)
		into:Add(shape)
	end
	local out = Shape.new()
	bowl(width * 1.12, tall * 1.1, Ink.INK, 0, out)
	bowl(width * 0.94, tall * 0.92, o.deep or 0x8E1F3C, width * 0.02, out)
	local tongue = Ink.disc(Shape, width * 0.5, tall * 0.5, o.tongue or 0xFF7F96, o.points or 10)
	out:Add(tongue, 0, -tall * 0.64, width * 0.04)
	if o.teeth then
		out:Add(
			Shape.box(Vector3.new(width * 0.5, tall * 0.2, width * 0.03), { colour = 0xFFFFFF }):Calm(0.9),
			0,
			-tall * 0.1,
			width * 0.05
		)
	end
	return out:Calm(0.95):Minor()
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
