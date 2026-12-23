--[[
	Bay: what the things of Kaiju Bay are made of: cardboard with cut edges and tape, houses with faces, wet paint for water.
	A helper of the recipes in Kit/, no recipe itself. `Shape` from `make`. Everything faces +z.
]]

type Any = any

local Bay = {}

Bay.INK = 0x0C2238
Bay.CREAM, Bay.WALL, Bay.MINT = 0xFFF1D0, 0xFFD9A0, 0x8FE0C4
Bay.CORAL, Bay.RED, Bay.PLUM = 0xFF7A52, 0xF0432C, 0x8A3A5C
Bay.GOLD, Bay.LAMP = 0xFFC93A, 0xFFD65A
Bay.SEA, Bay.DEEP, Bay.ABYSS, Bay.FOAM = 0x22B8BC, 0x0F7FA0, 0x0A5680, 0xD6FBF0
Bay.ROAD, Bay.STONE, Bay.PIPE = 0x46617F, 0x5F7FA0, 0x33506E
-- Cardboard: its face, its cut edge, the shade in its folds, the tape on it.
Bay.BOARD, Bay.EDGE, Bay.FOLD, Bay.TAPE = 0xE2A564, 0xF7CF98, 0xB9773F, 0xFFF3C8

local cos, sin, pi = math.cos, math.sin, math.pi
local V = Vector3.new

-- A flat disc that faces +z, drawn as it is.
function Bay.disc(Shape: Any, wide: number, high: number, colour: any, points: number?): Any
	local out = Shape.new()
	local middle = out:Vertex(0, 0, 0)
	local count = points or 12
	for i = 1, count do
		local a = i / count * 2 * pi
		out:Vertex(cos(a) * wide / 2, sin(a) * high / 2, 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, Shape.Colour.of(colour), -1, 0)
	end
	return out:Calm(0.95)
end

-- Any outline (counter-clockwise, seen from +z) as a painted thing with one side only.
function Bay.leaf(Shape: Any, outline: { { number } }, colour: any): Any
	local out = Shape.new()
	local count, x, y = #outline, 0, 0
	for _, p in outline do
		x, y = x + p[1] / count, y + p[2] / count
	end
	local of = Shape.Colour.of(colour)
	for _, p in outline do
		out:Vertex(p[1], p[2], 0)
	end
	local middle = out:Vertex(x, y, 0)
	for i = 1, count do
		out:Triangle(middle, i, i % count + 1, of, -1, 0)
	end
	return out:Calm(0.92):Minor()
end

-- A flat rectangle that faces +z.
function Bay.pane(Shape: Any, wide: number, high: number, colour: any): Any
	local w, h = wide / 2, high / 2
	local out = Shape.new()
	local a, b, c, d = out:Vertex(-w, -h, 0), out:Vertex(w, -h, 0), out:Vertex(w, h, 0), out:Vertex(-w, h, 0)
	out:Quad(a, b, c, d, Shape.Colour.of(colour), -1, 0)
	return out:Calm(0.95)
end

-- A line of ink, thick in the middle.
function Bay.line(Shape: Any, points: { { number } }, thick: number, colour: any?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], p[3] or 0 }
	end
	return Shape.tube(list, function(share)
		return thick * (0.45 + 0.55 * sin(share * pi))
	end, { sides = 4, smooth = 2, colour = colour or Bay.INK, soft = 180 })
		:Calm(0.95)
		:Minor()
end

-- A round eye. look = { x, y } from -1 to 1.
function Bay.eye(Shape: Any, size: number, look: { number }?, iris: any?): Any
	local out = Bay.disc(Shape, size * 1.2, size * 1.28, Bay.INK, 24)
	local x, y = (look and look[1] or 0) * size * 0.17, (look and look[2] or 0) * size * 0.17
	out:Add(Bay.disc(Shape, size, size * 1.08, 0xFFFFFF, 24), 0, 0, size * 0.04)
	if iris then
		out:Add(Bay.disc(Shape, size * 0.74, size * 0.8, iris, 20), x, y, size * 0.08)
	end
	out:Add(Bay.disc(Shape, size * 0.5, size * 0.58, Bay.INK, 18), x, y, size * 0.12)
	out:Add(
		Bay.disc(Shape, size * 0.22, size * 0.24, 0xFFFFFF, 10),
		x - size * 0.13,
		y + size * 0.16,
		size * 0.16
	)
	return out:Minor()
end

-- A shut eye that smiles.
function Bay.smile(Shape: Any, size: number, thick: number, colour: any?): Any
	return Bay.line(Shape, {
		{ -size / 2, -size * 0.16 },
		{ -size * 0.2, size * 0.18 },
		{ size * 0.2, size * 0.18 },
		{ size / 2, -size * 0.16 },
	}, thick, colour)
end

-- The mouth of somebody who sees something large: an O, a tongue in it.
function Bay.gasp(Shape: Any, wide: number, high: number): Any
	local out = Bay.disc(Shape, wide, high, 0x6E1F33, 22)
	out:Add(Bay.disc(Shape, wide * 0.62, high * 0.36, 0xFF7F7A, 14), 0, -high * 0.24, wide * 0.04)
	return out:Minor()
end

-- An open laugh with a tongue.
function Bay.laugh(Shape: Any, wide: number): Any
	local out = Bay.leaf(
		Shape,
		Shape.Outline.smooth({
			{ -wide * 0.5, wide * 0.12 },
			{ -wide * 0.36, -wide * 0.34 },
			{ 0, -wide * 0.52 },
			{ wide * 0.36, -wide * 0.34 },
			{ wide * 0.5, wide * 0.12 },
			{ 0, wide * 0.03 },
		}, 2),
		0x6E1F33
	)
	out:Add(Bay.disc(Shape, wide * 0.5, wide * 0.26, 0xFF7F7A, 10), 0, -wide * 0.33, wide * 0.04)
	return out:Minor()
end

-- Puts a flat thing on the front of a body, turned with its skin; soft < 1: it follows the skin only a part of the way.
function Bay.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?, soft: number?)
	local z, nx, ny, nz = body:Front(x, y)
	if z then
		local share, off = soft or 1, lift or 0.05
		thing:Turn(
			-math.deg(math.asin(math.clamp(ny, -1, 1))) * share,
			math.deg(math.atan2(nx, nz)) * share,
			0
		)
		into:Add(thing, x + nx * off, y + ny * off, z + nz * off)
	end
end

-- A board cut out of a box: `outline` seen from +z, its cut edge pale.
function Bay.board(Shape: Any, outline: { { number } }, thick: number, colour: any?): Any
	local face = Shape.Colour.of(colour or Bay.BOARD)
	local board = Shape.slab(outline, thick, { colour = face })
	board:Paint(function(_, _, _, _, _, nz)
		return if math.abs(nz) < 0.5 then Bay.EDGE else face
	end)
	return board
end

-- A row of teeth cut with scissors, hanging from y = 0, `wide` across.
function Bay.teeth(Shape: Any, wide: number, count: number, long: number, thick: number, colour: any?): Any
	local line = { { wide / 2, 0 }, { -wide / 2, 0 } }
	for i = 0, count - 1 do
		local u = (i + 0.5) / count - 0.5
		table.insert(line, { u * wide, -long * (0.86 + 0.28 * math.abs(sin(i * 2.3))) })
		if i < count - 1 then
			table.insert(line, { ((i + 1) / count - 0.5) * wide, -long * 0.08 })
		end
	end
	return Shape.slab(line, thick, { colour = colour or Bay.CREAM })
end

-- A strip of tape, a little crooked.
function Bay.tape(Shape: Any, long: number, wide: number, turn: number?): Any
	return Bay.leaf(Shape, {
		{ -long / 2, -wide / 2 },
		{ long / 2, -wide * 0.46 },
		{ long * 0.47, 0 },
		{ long / 2, wide / 2 },
		{ -long / 2, wide * 0.46 },
		{ -long * 0.47, 0 },
	}, Bay.TAPE):Turn(0, 0, turn or 0)
end

-- What is printed on every box: this side up.
function Bay.arrows(Shape: Any, size: number, colour: any?): Any
	local out = Shape.new()
	local tint = colour or 0x8E5128
	for side = -1, 1, 2 do
		local x = side * size * 0.28
		out:Add(Bay.pane(Shape, size * 0.13, size * 0.55, tint), x, -size * 0.1, 0)
		out:Add(
			Bay.leaf(Shape, { { -size * 0.2, 0 }, { size * 0.2, 0 }, { 0, size * 0.3 } }, tint),
			x,
			size * 0.16,
			0
		)
	end
	out:Add(Bay.pane(Shape, size * 0.95, size * 0.1, tint), 0, -size * 0.5, 0)
	return out:Minor()
end

--[[
	A house: a soft box `w` wide, `h` high, `d` deep, its foot at 0. -> the box for the craft, and a function that puts what is
	drawn on it into the craft's shape afterwards. o = { wall, band, trim }
]]
function Bay.box(Shape: Any, w: number, h: number, d: number, o: Any): Any
	local house = Shape.box(V(w, h, d), {
		round = o.round or math.min(w, d) * 0.12,
		steps = 1,
		bulge = o.bulge,
		colour = o.wall or Bay.CREAM,
	}):Move(0, h / 2, 0)
	if o.band then
		house:Split(function(_, y)
			return (o.high or h * 0.12) - y
		end, o.band)
	end
	return house
end

-- The windows of a wall that faces +z: `across` by `up`, those that are lit into `light`, the others into `dark`.
-- skip(column, row) -> true: none here.
function Bay.windows(Shape: Any, light: Any, dark: Any, o: Any, skip: ((number, number) -> boolean)?)
	for row = 1, o.up do
		for column = 1, o.across do
			if not (skip and skip(column, row)) then
				local x = (column - (o.across + 1) / 2) * o.step
				local y = o.y + (row - 1) * (o.rise or o.step)
				local lit = (column * 7 + row * 5 + (o.seed or 0)) % 5 ~= 0
				dark:Add(Bay.pane(Shape, o.w * 1.28, o.h * 1.2, Bay.INK), x, y, o.z)
				local pane = Bay.pane(Shape, o.w, o.h, if lit then Bay.LAMP else 0x2B6A86)
				if lit then
					light:Add(pane, x, y, o.z + o.w * 0.05)
				else
					dark:Add(pane, x, y, o.z + o.w * 0.05)
				end
			end
		end
	end
end

-- A closed row of points around the z axis.
function Bay.ring(count: number, bend: (number) -> (number, number?)): { { number } }
	local points = {}
	for i = 1, count do
		local a = (i - 1) / count * 2 * pi
		local r, z = bend(a)
		points[i] = { cos(a) * r, sin(a) * r, z or 0 }
	end
	return points
end

-- The look of the ink on a thing of this size.
function Bay.look(unit: number, line: number, more: Any?): Any
	local look = { unit = unit, line = line, strokes = 0, shine = false, shade = 0.26, ink = Bay.INK }
	for key, value in more or {} do
		look[key] = value
	end
	return look
end

return Bay
