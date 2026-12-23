--[[
	Bits: what many pieces of decor have in common, in every craft: faces, rings, posts, arches. A helper of the recipes
	in Kit/, no recipe itself. `Shape` comes from `make`. Everything that is only drawn on is Minor.
]]

type Any = any

local Bits = {}

Bits.INK = 0x1B1B2F
Bits.GOLD = 0xFFD23F
Bits.BARK = 0xB5703F
Bits.CREAM = 0xFFF3DC
Bits.WHITE = 0xFFFFFF
Bits.CHEEK = 0xFF8FA3

-- A flat disc that faces +z, drawn as it is: no light on it.
function Bits.disc(Shape: Any, width: number, height: number, colour: any, points: number?): Any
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
	return out:Calm(0.95):Minor()
end

-- A cartoon eye facing +z. look = { x, y } from -1 to 1; happy = a closed, laughing eye; ink, white: its colours.
function Bits.eye(Shape: Any, size: number, options: any?): Any
	local o = options or {}
	local ink = o.ink or Bits.INK
	if o.happy then
		return Bits.line(
			Shape,
			{ { -size * 0.42, -size * 0.12 }, { 0, size * 0.3 }, { size * 0.42, -size * 0.12 } },
			size * 0.13,
			ink
		)
	end
	local look = o.look or { 0, 0 }
	local out = Bits.disc(Shape, size, size * 1.25, ink, 14)
	out:Add(Bits.disc(Shape, size * 0.82, size * 1.06, o.white or 0xFFFFFF, 14), 0, 0, size * 0.04)
	local x, y = look[1] * size * 0.16, look[2] * size * 0.24
	out:Add(Bits.disc(Shape, size * 0.5, size * 0.66, ink, 11), x, y, size * 0.08)
	out:Add(
		Bits.disc(Shape, size * 0.18, size * 0.2, 0xFFFFFF, 7),
		x + size * 0.09,
		y + size * 0.15,
		size * 0.12
	)
	return out:Minor()
end

-- A line through points { x, y } or { x, y, z }, thick in the middle, thin at its ends.
function Bits.line(Shape: Any, points: { { number } }, thick: number, colour: any?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], p[3] or 0 }
	end
	return Shape.tube(list, function(share)
		return thick * (0.45 + 0.55 * math.sin(share * math.pi))
	end, { sides = 4, smooth = 2, colour = colour or Bits.INK, soft = 180 })
		:Calm(0.95)
		:Minor()
end

-- An open laughing mouth facing +z with a tongue; its upper lip at y = 0.
function Bits.mouth(Shape: Any, width: number, tall: number, options: any?): Any
	local o = options or {}
	local out = Shape.new()
	local function bowl(w: number, h: number, colour: any, z: number)
		local shape = Shape.new()
		local middle = shape:Vertex(0, -h * 0.4, z)
		local count = 12
		for i = 0, count do
			local a = math.pi + math.pi * i / count
			shape:Vertex(math.cos(a) * w / 2, math.sin(a) * h, z)
		end
		for i = 1, count do
			shape:Triangle(middle, middle + i, middle + i + 1, Shape.Colour.of(colour), -1, 0)
		end
		shape:Triangle(middle, middle + count + 1, middle + 1, Shape.Colour.of(colour), -1, 0)
		out:Add(shape)
	end
	bowl(width * 1.12, tall * 1.1, o.ink or Bits.INK, 0)
	bowl(width * 0.94, tall * 0.92, o.deep or 0x8E1F3C, width * 0.03)
	out:Add(
		Bits.disc(Shape, width * 0.5, tall * 0.5, o.tongue or 0xFF7F96, 10),
		0,
		-tall * 0.62,
		width * 0.06
	)
	return out:Calm(0.95):Minor()
end

--[[
	A whole face facing +z around the origin, `size` = width between the outer edges of the eyes.
	  mood    smile (default), laugh, sleep, wow, grump, tongue
	  look    { x, y }       cheeks  colour or false        ink, white
]]
function Bits.face(Shape: Any, size: number, options: any?): Any
	local o = options or {}
	local mood = o.mood or "smile"
	local out = Shape.new()
	local e = size * 0.36
	for _, side in { -1, 1 } do
		local eye
		if mood == "sleep" then
			eye = Bits.line(
				Shape,
				{ { -e * 0.45, e * 0.1 }, { 0, -e * 0.25 }, { e * 0.45, e * 0.1 } },
				e * 0.12,
				o.ink
			)
		else
			eye = Bits.eye(Shape, e, {
				look = o.look or { -side * 0.35, 0 },
				ink = o.ink,
				white = o.white,
				happy = mood == "laugh",
			})
		end
		out:Add(eye, side * size * 0.3, size * 0.14, 0)
		if mood == "grump" then
			out:Add(
				Bits.line(
					Shape,
					{ { -side * e * 0.6, -e * 0.2 }, { side * e * 0.6, e * 0.35 } },
					e * 0.15,
					o.ink
				),
				side * size * 0.3,
				size * 0.42,
				size * 0.05
			)
		end
		if o.cheeks ~= false then
			out:Add(
				Bits.disc(Shape, e * 0.7, e * 0.45, o.cheeks or Bits.CHEEK, 9),
				side * size * 0.52,
				-size * 0.13,
				0
			)
		end
	end
	local m = size * 0.2
	if mood == "laugh" then
		out:Add(Bits.mouth(Shape, size * 0.44, size * 0.34, o), 0, -size * 0.1, 0)
	elseif mood == "wow" or mood == "sleep" then
		local r = if mood == "wow" then 1 else 0.55
		out:Add(Bits.disc(Shape, m * r, m * 1.2 * r, o.ink or Bits.INK, 10), 0, -size * 0.26, 0)
	elseif mood == "grump" then
		out:Add(
			Bits.line(Shape, { { -m, -m * 0.5 }, { 0, m * 0.2 }, { m, -m * 0.5 } }, m * 0.24, o.ink),
			0,
			-size * 0.2,
			0
		)
	else
		out:Add(
			Bits.line(Shape, { { -m, m * 0.3 }, { 0, -m * 0.55 }, { m, m * 0.3 } }, m * 0.24, o.ink),
			0,
			-size * 0.17,
			0
		)
		if mood == "tongue" then
			out:Add(Bits.disc(Shape, m * 0.8, m * 1.1, 0xFF7F96, 10), m * 0.35, -size * 0.32, size * 0.03)
		end
	end
	return out:Minor()
end

-- Puts a flat thing on the front of a body, turned with the skin there.
function Bits.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if z then
		local turn = math.deg(math.atan2(nx, nz))
		local tilt = -math.deg(math.asin(math.clamp(ny, -1, 1)))
		local l = lift or 0.08
		into:Add(thing:Turn(tilt, turn, 0), x + nx * l, y + ny * l, z + nz * l)
	end
	return into
end

-- Points of a closed ring. flat = true: lying on the ground, else standing with its hole towards z.
function Bits.ring(count: number, radius: any, flat: boolean?, height: any?): { { number } }
	local points = {}
	for i = 1, count do
		local a = (i - 1) / count * 2 * math.pi
		local r = if type(radius) == "function" then radius(a) else radius
		local h = if type(height) == "function" then height(a) else height or 0
		points[i] = if flat
			then { math.cos(a) * r, h, math.sin(a) * r }
			else { math.cos(a) * r, math.sin(a) * r, h }
	end
	return points
end

-- fn(angle, index) for `count` places around the middle.
function Bits.around(count: number, fn: (number, number) -> (), from: number?)
	for i = 1, count do
		fn((i - 1) / count * 2 * math.pi + (from or 0), i)
	end
end

-- An arched door or sign lying in the plane z = 0, standing on y = 0.
function Bits.arch(Shape: Any, width: number, height: number, thick: number, colour: any): Any
	local outline = {}
	local r = width / 2
	table.insert(outline, { r, 0 })
	for i = 0, 8 do
		local a = i / 8 * math.pi
		table.insert(outline, { math.cos(a) * r, height - r + math.sin(a) * r })
	end
	table.insert(outline, { -r, 0 })
	for _, p in outline do
		p[2] -= height / 2
	end
	return Shape.slab(outline, thick, { round = 0.12, steps = 1, colour = colour }):Move(0, height / 2, 0)
end

-- A lathe body that stands on 0 from { radius, height } points.
function Bits.pot(Shape: Any, profile: Any, colour: any, sides: number?, more: any?): Any
	local options = more or {}
	options.sides, options.smooth, options.colour = sides or 14, options.smooth or 2, colour
	return Shape.lathe(profile, options)
end

-- A round post from a to b.
function Bits.post(Shape: Any, a: any, b: any, radius: any, colour: any, sides: number?): Any
	return Shape.tube({ a, b }, radius, { sides = sides or 7, cap = "round", colour = colour })
end

return Bits
