--[[
	Cel: what the drawings of Film City have in common: pie-cut faces, arms of rubber hose, white gloves, sprocket holes.
	A helper of the recipes in Kit/, no recipe itself. `make` is what a recipe gets.

		Cel.disc(Shape, wide, high, colour, points?)      flat, facing +z, drawn as it is
		Cel.flat(Shape, wide, high, colour, lean?)        a rectangle facing +z
		Cel.face(make, size, options) -> shape            two eyes and a mouth facing +z, their middle at the origin
		    look   degrees where the missing slice points (-35)       apart  distance of the eyes in sizes (1)
		    mouth  "smile" "open" "teeth" "o" "sad" "none"            wide   of the mouth in sizes (1.6)
		    paper  true: the mouth is drawn light, for black bodies   brow   degrees, plus = angry
		    nap    true: the eyes are shut                            nose   size of a black nose, or nil
		Cel.on(body, thing, x, y, into, lift)             lays a flat thing on the front of a body
		Cel.hose(Shape, points, thick, colour?)           a rubber arm or leg
		Cel.hand(make, size, turn, mirror?)               a glove, its wrist at the origin, fingers up, turned about z
		Cel.shoe(Shape, size)                             a big shoe, heel at the origin, tip towards +z
		Cel.ring(count, fn)                               points of a closed ring in the plane z = 0
		Cel.film(Shape, points, wide, picture?)            a strip of film along { y, z }, `wide` in x
		Cel.lit(make, pieces, face)                        a face on an underside: it shines by itself
		Cel.done(make, shape, options, extra)             Craft.film, and `extra` on it as it is
]]

type Any = any

local Cel = {}

Cel.INK, Cel.BLACK, Cel.DARK = 0x0B0B0C, 0x1C1C1F, 0x3A3A3E
Cel.MID, Cel.PALE, Cel.PAPER = 0x8C8982, 0xEFEBE0, 0xF4EFE2
Cel.GOLD = 0xE0B84C

-- Laid over the look of the film world while its props stand: they are grey by themselves, so the filter that takes all
-- colour out can go, and what brings its own keeps it: the player, the pets, the stars.
Cel.AIR = {
	colour = 0,
	mirror = 0,
	shade = Color3.fromRGB(168, 163, 154),
	shift = Color3.new(1, 1, 1),
}

function Cel.disc(Shape: Any, wide: number, high: number, colour: any, points: number?): Any
	local out = Shape.new()
	local middle = out:Vertex(0, 0, 0)
	local count = points or 14
	for i = 1, count do
		local a = i / count * 2 * math.pi
		out:Vertex(math.cos(a) * wide / 2, math.sin(a) * high / 2, 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, Shape.Colour.of(colour), -1, 0)
	end
	return out:Calm(0.95)
end

-- A rectangle facing +z: two triangles.
function Cel.flat(Shape: Any, wide: number, high: number, colour: any, lean: number?): Any
	local out = Shape.new()
	local x, y, s = wide / 2, high / 2, lean or 0
	local a, b = out:Vertex(-x - s, -y, 0), out:Vertex(x - s, -y, 0)
	local c, d = out:Vertex(x + s, y, 0), out:Vertex(-x + s, y, 0)
	out:Triangle(a, b, c, Shape.Colour.of(colour), -1, 0)
	out:Triangle(a, c, d, Shape.Colour.of(colour), -1, 0)
	return out:Calm(0.95):Minor()
end

-- Half a disc hanging down from y = 0.
local function bowl(Shape: Any, wide: number, high: number, colour: any): Any
	local out = Shape.new()
	local middle = out:Vertex(0, -high * 0.4, 0)
	for i = 0, 10 do
		local a = math.pi + math.pi * i / 10
		out:Vertex(math.cos(a) * wide / 2, math.sin(a) * high, 0)
	end
	for i = 1, 11 do
		out:Triangle(middle, middle + i, middle + i % 11 + 1, Shape.Colour.of(colour), -1, 0)
	end
	return out:Calm(0.95)
end

function Cel.line(Shape: Any, points: { { number } }, thick: number, colour: any?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], p[3] or 0 }
	end
	return Shape.tube(list, function(share)
		return thick * (0.5 + 0.5 * math.sin(share * math.pi))
	end, { sides = 3, smooth = 1, colour = colour or Cel.INK, soft = 180 })
		:Calm(0.95)
		:Minor()
end

function Cel.face(make: Any, size: number, options: Any?): Any
	local Shape, Details = make.Shape, make.Craft.Details
	local o = options or {}
	local line = if o.paper then Cel.PAPER else Cel.INK
	local out = Shape.new()
	local apart = (o.apart or 1) * size / 2
	for side = -1, 1, 2 do
		if o.nap then
			out:Add(
				Cel.line(
					Shape,
					{ { -size * 0.42, size * 0.1 }, { 0, -size * 0.22 }, { size * 0.42, size * 0.1 } },
					size * 0.09,
					line
				),
				side * apart * 1.15,
				0,
				0
			)
		else
			out:Add(
				Details.eye(size, { look = o.look or -35, ink = Cel.INK, white = Cel.PAPER }),
				side * apart,
				0,
				0
			)
			if o.paper then
				-- A light rim, or the eyes would fall into the black.
				out:Add(Cel.disc(Shape, size, size * 1.35, Cel.PAPER, 16), side * apart, 0, -size * 0.02)
			end
		end
		if o.brow then
			out:Add(
				Shape.box(Vector3.new(size * 0.95, size * 0.24, size * 0.1), { colour = line })
					:Turn(0, 0, side * o.brow)
					:Calm(0.95),
				side * apart,
				size * (if o.brow > 0 then 0.6 else 0.85),
				size * 0.14
			)
		end
	end
	local wide, y = (o.wide or 1.6) * size, -size * (o.down or 0.85)
	local mouth = o.mouth or "smile"
	if mouth == "smile" then
		out:Add(Details.smile(wide, { ink = line }), 0, y, 0)
	elseif mouth == "sad" then
		out:Add(Details.smile(wide * 0.8, { ink = line }):Turn(0, 0, 180), 0, y - size * 0.4, 0)
	elseif mouth == "o" then
		out:Add(Cel.disc(Shape, wide * 0.5, wide * 0.62, Cel.PAPER, 12), 0, y - size * 0.25, 0)
		out:Add(Cel.disc(Shape, wide * 0.38, wide * 0.5, Cel.INK, 12), 0, y - size * 0.25, size * 0.03)
	elseif mouth == "open" or mouth == "teeth" then
		out:Add(bowl(Shape, wide * 1.14, wide * 0.7, Cel.PAPER), 0, y + size * 0.07, 0)
		out:Add(bowl(Shape, wide, wide * 0.6, Cel.INK), 0, y, size * 0.03)
		if mouth == "open" then
			out:Add(Cel.disc(Shape, wide * 0.5, wide * 0.3, Cel.MID, 10), 0, y - wide * 0.4, size * 0.06)
		else
			for k = -1, 1 do
				out:Add(
					Cel.flat(Shape, wide * 0.23, wide * 0.24, Cel.PAPER),
					k * wide * 0.25,
					y - wide * 0.12,
					size * 0.06
				)
			end
		end
	end
	if o.nose then
		out:Add(
			Shape.ball(Vector3.new(o.nose * 1.25, o.nose, o.nose), 2):Paint(Cel.INK),
			0,
			y * 0.55,
			o.nose * 0.3
		)
		out:Add(
			Cel.disc(Shape, o.nose * 0.34, o.nose * 0.26, Cel.PAPER, 7),
			-o.nose * 0.22,
			y * 0.55 + o.nose * 0.2,
			o.nose * 0.82
		)
	end
	return out:Minor()
end

function Cel.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if z then
		local out = lift or 0.05
		into:Add(
			thing:Turn(-math.deg(math.asin(math.clamp(ny, -1, 1))), math.deg(math.atan2(nx, nz)), 0),
			x + nx * out,
			y + ny * out,
			z + nz * out
		)
	end
	return into
end

function Cel.hose(Shape: Any, points: { { number } }, thick: number, colour: any?, smooth: number?): Any
	return Shape.tube(
		points,
		thick,
		{ sides = 4, smooth = smooth or 2, soft = 180, cap = "flat", colour = colour or Cel.BLACK }
	)
end

local GLOVE = {
	{ 0.15, 0 },
	{ 0.3, 0.2 },
	{ 0.52, 0.32 },
	{ 0.63, 0.48 },
	{ 0.54, 0.6 },
	{ 0.35, 0.5 },
	{ 0.37, 0.7 },
	{ 0.48, 0.92 },
	{ 0.37, 1.04 },
	{ 0.24, 0.95 },
	{ 0.15, 0.72 },
	{ 0.13, 1.02 },
	{ 0.02, 1.13 },
	{ -0.09, 1.02 },
	{ -0.07, 0.72 },
	{ -0.17, 0.95 },
	{ -0.31, 0.98 },
	{ -0.36, 0.84 },
	{ -0.28, 0.64 },
	{ -0.34, 0.4 },
	{ -0.28, 0.17 },
	{ -0.15, 0 },
}

function Cel.hand(make: Any, size: number, turn: number, mirror: boolean?): Any
	local Shape = make.Shape
	local outline = {}
	for i, p in GLOVE do
		outline[i] = { p[1] * size, p[2] * size }
	end
	local glove = Shape.slab(outline, size * 0.2, { puff = size * 0.05, rings = 1, colour = Cel.PAPER })
	glove:Add(
		Shape.box(Vector3.new(size * 0.46, size * 0.13, size * 0.3), { colour = Cel.PAPER }),
		0,
		size * 0.02,
		0
	)
	glove:Hull(size * 0.045, Cel.INK, { uneven = 0, below = 0 })
	for i = -1, 1 do
		glove:Add(
			Shape.box(Vector3.new(size * 0.035, size * 0.17, size * 0.03), { colour = Cel.INK }),
			i * size * 0.13,
			size * 0.4,
			size * 0.17
		)
	end
	if mirror then
		glove:Mirror("x")
	end
	return glove:Calm(0.85):Minor():Turn(0, 0, turn)
end

function Cel.shoe(Shape: Any, size: number, colour: any?): Any
	return Shape.lathe(
		{ { 0, -0.3 }, { 0.24, -0.22 }, { 0.27, 0.1 }, { 0.36, 0.5 }, { 0.26, 0.82 }, { 0, 0.92 } },
		{
			sides = 7,
			smooth = 1,
			colour = colour or Cel.PALE,
		}
	)
		:Scale(size, size, size * 0.8)
		:Turn(90, 0, 0)
		:Move(0, size * 0.2, 0)
end

function Cel.ring(count: number, bend: (number) -> (number, number?)): { { number } }
	local points = {}
	for i = 1, count do
		local a = (i - 1) / count * 2 * math.pi
		local r, z = bend(a)
		points[i] = { math.cos(a) * r, math.sin(a) * r, z or 0 }
	end
	return points
end

-- A strip of film `wide` across (x) along points { y, z }: black, a light edge, a picture and holes in every step.
function Cel.film(Shape: Any, points: { { number } }, wide: number, picture: any?): Any
	local out = Shape.new()
	local function row(x0: number, x1: number, lift: number, colour: any, from: number, to: number)
		for i = 1, #points - 1 do
			local a, b = points[i], points[i + 1]
			local dy, dz = b[1] - a[1], b[2] - a[2]
			local long = math.max(math.sqrt(dy * dy + dz * dz), 1e-6)
			local ny, nz = dz / long, -dy / long
			for side = -1, 1, 2 do
				local ly, lz = ny * lift * side, nz * lift * side
				local v = {}
				for k, at in { { x0, from }, { x1, from }, { x1, to }, { x0, to } } do
					v[k] = out:Vertex(at[1], a[1] + dy * at[2] + ly, a[2] + dz * at[2] + lz)
				end
				local tone = Shape.Colour.of(colour)
				if side == 1 then
					out:Triangle(v[1], v[3], v[2], tone, -1, 0)
					out:Triangle(v[1], v[4], v[3], tone, -1, 0)
				else
					out:Triangle(v[1], v[2], v[3], tone, -1, 0)
					out:Triangle(v[1], v[3], v[4], tone, -1, 0)
				end
			end
		end
	end
	local half = wide / 2
	row(-half * 1.08, half * 1.08, 0.03 * wide, Cel.MID, 0, 1)
	row(-half, half, 0.045 * wide, Cel.INK, 0, 1)
	row(-half * 0.6, half * 0.6, 0.06 * wide, picture or Cel.PALE, 0.12, 0.88)
	row(-half * 0.92, -half * 0.72, 0.06 * wide, Cel.PAPER, 0.3, 0.7)
	row(half * 0.72, half * 0.92, 0.06 * wide, Cel.PAPER, 0.3, 0.7)
	return out:Calm(0.95):Minor()
end

function Cel.done(make: Any, shape: Any, options: Any, extra: Any?): Any
	local pieces = make.Craft.film(shape, options)
	if extra then
		pieces[1].shape:Add(extra)
	end
	return pieces
end

-- What must be read from far below, in the shadow: it shines a little by itself.
function Cel.lit(make: any, pieces: any, face: any): any
	local Colour = make.Shape.Colour
	face:Paint(function(_, _, _, _, _, _, colour)
		return Colour.dark(colour, 0.2)
	end)
	return make.Craft.pieces(pieces, { make.Craft.piece(face, "Neon") })
end

return Cel
