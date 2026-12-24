--[[
	Paper, ink and who draws. The floor of the city is one round page of panels (client/Pages.luau lays them); one panel and
	the big pages of act 1 have a hole in the form of a star, and a plug with a bang that fits in it.
		pane_*     a panel of the floor. Origin in its middle, +z away from the middle of the world; its picture looks down
		leaf       a page across the way, 130 x 100, with the hole; plug_* fill it. All face +z
		hand       the artist's hand with a rubber: origin where it rubs     hand_thumb  the same hand, content
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Ink = require(script.Parent.Parent.Ink)

type Any = any

local HOLE = { points = 11, outer = 37, inner = 27, seed = 3 }
local SKIN, SLEEVE = 0xFFDCC0, Ink.BLUE

-- A piece of a ring, corners cut: from, to = radius; half = half its angle in degrees. Its middle is 0.
local function sector(from: number, to: number, half: number, steps: number): { { number } }
	local out, a = {}, math.rad(half)
	local middle = (from + to) / 2
	for i = 0, steps do
		local t = (i / steps * 2 - 1) * a
		table.insert(out, { math.sin(t) * from, math.cos(t) * from - middle })
	end
	for i = steps, 0, -1 do
		local t = (i / steps * 2 - 1) * a
		table.insert(out, { math.sin(t) * to, math.cos(t) * to - middle })
	end
	return out
end

local function less(outline: { any }, by: number): { any }
	local far = 0
	for _, p in outline do
		far = math.max(far, math.abs(p[2]))
	end
	local out = {}
	for i, p in outline do
		out[i] = { p[1] * (1 - by / far), p[2] * (1 - by / far) }
	end
	return out
end

-- draw(Shape) -> a flat picture facing +z; it is hung under the panel.
local function pane(from: number, to: number, half: number, one: any, two: any, draw: (any) -> any): any
	return function(make: Any)
		local Shape = make.Shape
		local outline = sector(from, to, half, 5)
		local shape = Shape.slab(outline, 3, { colour = Ink.PAPER })
		local art = Ink.poly(Shape, less(outline, 5), Ink.INK, 1.7)
		art:Add(Ink.poly(Shape, less(outline, 7.5), one, 1.95))
		art:Add(Ink.poly(Shape, Shape.Outline.star(18, (to - from) * 0.42, (to - from) * 0.27, 0), two, 2.2))
		art:Add(draw(Shape), 0, 0, 2.6)
		-- On the other side, for those who come home from above: a star on rays.
		local high = to - from
		local top = Ink.poly(Shape, less(outline, 5), Ink.INK, 1.7)
		top:Add(Ink.poly(Shape, less(outline, 7.5), one, 1.95))
		top:Add(Ink.poly(Shape, Shape.Outline.star(12, high * 0.45, high * 0.24, 0), two, 2.2))
		top:Add(Ink.poly(Shape, Shape.Outline.star(5, high * 0.24, high * 0.11, 0), Ink.INK, 2.5))
		top:Add(Ink.poly(Shape, Shape.Outline.star(5, high * 0.19, high * 0.085, 0), Ink.PAPER, 2.8))
		art:Add(top:Turn(0, 180, 0))
		shape:Turn(90, 0, 0)
		return Ink.make(make, shape, { line = 0.9, more = art:Turn(90, 0, 0) })
	end
end

local function plug(word: string, one: any, two: any): any
	return function(make: Any)
		local Shape = make.Shape
		local hole = Ink.hole(HOLE.points, HOLE.outer, HOLE.inner, HOLE.seed)
		local shape = Shape.slab(hole, 2, { colour = two }):Calm(0.9)
		shape:Add(Ink.poly(Shape, Ink.burst(12, 25, 17, 8, 1.2), Ink.INK, 1.15))
		shape:Add(Ink.poly(Shape, Ink.burst(12, 23.4, 15.6, 8, 1.2), one, 1.4))
		shape:Add(Ink.word(Shape, word, 15, Ink.PAPER):Turn(0, 0, 98), 0, 0, 1.8) -- upright for who comes up the way
		-- From above it is a bang with a star, like the panels beside it.
		local top = Ink.poly(Shape, Ink.burst(12, 25, 17, 8, 1.2), Ink.INK, 1.15)
		top:Add(Ink.poly(Shape, Ink.burst(12, 23.4, 15.6, 8, 1.2), one, 1.4))
		top:Add(Ink.poly(Shape, Shape.Outline.star(5, 15.5, 7.2, 0), Ink.INK, 1.7))
		top:Add(Ink.poly(Shape, Shape.Outline.star(5, 12, 5.5, 0), Ink.PAPER, 2))
		shape:Add(top:Turn(0, 180, 0))
		return { make.Craft.piece(shape, "SmoothPlastic") }
	end
end

local function finger(Shape: Any, points: { any }, r: number): Any
	return Shape.tube(points, r, { sides = 8, smooth = 2, colour = SKIN })
end

-- A sleeve with its cuff, from 0 upwards.
local function sleeve(Shape: Any): Any
	local out = Shape.lathe(
		{ { 0, -2 }, { 11, -2 }, { 12.6, 0 }, { 12.6, 8 }, { 11, 10 }, { 0, 10 } },
		{ sides = 14, smooth = 0, colour = Ink.PAPER }
	)
	out:Add(
		Shape.lathe(
			{ { 0, 9 }, { 11.6, 9 }, { 14, 30 }, { 17, 74 }, { 0, 74 } },
			{ sides = 14, smooth = 1, colour = SLEEVE }
		)
	)
	out:Add(Shape.ball(4, 2):Paint(Ink.YELLOW), 0, 4, 12.4)
	return out
end

return Far.Recipes({
	["comic/pane_star"] = pane(197, 327, 14.3, Ink.CYAN, 0x7ADBFF, function(Shape)
		return Ink.comet(Shape, 46, Ink.YELLOW, Ink.PAPER)
	end),
	["comic/pane_bang"] = pane(197, 327, 14.3, Ink.RED, Ink.ORANGE, function(Shape)
		-- No word: one sees this panel from every side, and "WOW!" upside down is "MOM!".
		local out = Ink.poly(Shape, Ink.burst(13, 28, 19, 21, 1.36), Ink.INK, 0)
		out:Add(Ink.poly(Shape, Ink.burst(13, 26.4, 17.6, 21, 1.36), Ink.YELLOW, 0.25))
		out:Add(Ink.poly(Shape, Ink.burst(11, 20, 13.5, 61, 1.36), Ink.CYAN, 0.5))
		out:Add(Ink.poly(Shape, Shape.Outline.star(5, 14, 6.5, 0), Ink.INK, 0.75))
		out:Add(Ink.poly(Shape, Shape.Outline.star(5, 11, 5, 0), Ink.PAPER, 1))
		return out
	end),
	["comic/pane_in"] = pane(70, 191, 25, Ink.YELLOW, 0xFFEE96, function(Shape)
		-- Somebody looks through his mask at whoever comes from below.
		local out = Ink.disc(Shape, 52, 46, Ink.INK, 32)
		out:Add(Ink.disc(Shape, 49, 43, 0xFFFFFF, 32), 0, 0, 0.25)
		for side = -1, 1, 2 do
			out:Add(
				Ink.poly(Shape, { { -6, 0 }, { 6, 0 }, { 0, 15 } }, Ink.INK, 0.1):Turn(0, 0, -side * 24),
				side * 17,
				17,
				0
			)
			out:Add(
				Ink.poly(Shape, { { -4.4, 0 }, { 4.4, 0 }, { 0, 12 } }, 0xFFFFFF, 0.2):Turn(0, 0, -side * 24),
				side * 17,
				16.6,
				0
			)
		end
		out:Add(Ink.poly(Shape, Shape.Outline.rect(48, 17, 8, 4), Ink.PINK, 0.5), 0, 4, 0)
		for side = -1, 1, 2 do
			out:Add(Ink.disc(Shape, 15, 15, Ink.INK, 22), side * 10.5, 4, 0.75)
			out:Add(Ink.disc(Shape, 13, 13, 0xFFFFFF, 22), side * 10.5, 4, 1)
			out:Add(Ink.disc(Shape, 7, 8.4, Ink.INK, 16), side * 9, 4, 1.25)
			out:Add(Ink.disc(Shape, 2.6, 2.6, 0xFFFFFF, 8), side * 9 - 1, 6, 1.5)
		end
		out:Add(Ink.bowl(Shape, 15, 9, Ink.INK, 16), 0, -7.6, 0.5)
		out:Add(Ink.bowl(Shape, 12.4, 7, Ink.MOUTH, 16), 0, -8.2, 0.75)
		-- Upright for those who come from below, at the outer ring.
		return out:Turn(0, 0, 180)
	end),
	-- The middle of the lid: over the tower, a round panel with the mark of the heroes.
	["comic/pane_mid"] = function(make)
		local Shape = make.Shape
		local shape = Shape.slab(Shape.Outline.circle(66, 32), 3, { colour = Ink.PAPER })
		local art = Ink.disc(Shape, 122, 122, Ink.INK, 32)
		art:Add(Ink.disc(Shape, 117, 117, Ink.VIOLET, 32), 0, 0, 0.25)
		art:Add(Ink.poly(Shape, Shape.Outline.star(18, 55, 36, 0), 0x9C76FF, 0.5))
		art:Add(Ink.comet(Shape, 66, Ink.YELLOW, Ink.PAPER), 0, 0, 0.9)
		shape:Turn(90, 0, 0)
		return Ink.make(make, shape, { line = 0.9, more = art:Move(0, 0, 1.7):Turn(90, 0, 0) })
	end,
	-- The panel the way goes through: the same field with the hole, its rags bent up and down.
	["comic/pane_open"] = function(make)
		local Shape = make.Shape
		local outline = sector(197, 327, 14.3, 5)
		local hole = Ink.hole(HOLE.points, HOLE.outer, HOLE.inner, HOLE.seed)
		local out = Ink.torn(Shape, outline, hole, 1.4, Ink.PAPER)
		out:Add(Ink.torn(Shape, less(outline, 5), hole, 1.7, Ink.INK))
		out:Add(Ink.torn(Shape, less(outline, 7.5), hole, 2, function(i)
			return if i % 4 < 2 then Ink.PINK else 0xFF7DBC
		end))
		-- The same from above; what is turned round needs the hole the other way round.
		local other = {}
		for i, p in hole do
			other[#hole + 1 - i] = { -p[1], p[2] }
		end
		local top = Ink.torn(Shape, outline, other, 1.4, Ink.PAPER)
		top:Add(Ink.torn(Shape, less(outline, 5), other, 1.7, Ink.INK))
		top:Add(Ink.torn(Shape, less(outline, 7.5), other, 2, function(i)
			return if i % 4 < 2 then Ink.CYAN else 0x7ADBFF
		end))
		out:Add(top:Turn(0, 180, 0))
		out:Add(Ink.rags(Shape, hole, 9, 5, Ink.PAPER), 0, 0, 1.6)
		out:Plain("box")
		return { make.Craft.piece(out:Turn(90, 0, 0), "SmoothPlastic") }
	end,
	["comic/leaf"] = function(make)
		local Shape = make.Shape
		local outline = Shape.Outline.rect(132, 102, 3, 2)
		local hole = Ink.hole(HOLE.points, HOLE.outer, HOLE.inner, HOLE.seed)
		local out = Ink.torn(Shape, Shape.Outline.rect(135, 105, 3, 2), hole, 0, Ink.INK)
		out:Add(Ink.torn(Shape, outline, hole, 0.5, Ink.PAPER))
		out:Add(Ink.torn(Shape, Shape.Outline.rect(126, 96, 0), hole, 0.9, Ink.INK))
		out:Add(Ink.torn(Shape, Shape.Outline.rect(123, 93, 0), hole, 1.3, function(i)
			return if i % 4 < 2 then Ink.CYAN else 0x3CC0FF -- soft: three of them sweep past in half a second (tools/flashes.py)
		end))
		out:Add(Ink.torn(Shape, Shape.Outline.rect(135, 105, 3, 2), hole, 0.5, Ink.PAPER):Turn(0, 180, 0))
		-- A narrow rim and pale blue rags: white ones flashed four times a second over a quarter of the picture.
		out:Add(Ink.rags(Shape, hole, 10, 6, 0x7AD4FF), 0, 0, 1.4)
		out:Plain("box")
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
	["comic/plug_pow"] = plug("POW!", Ink.RED, Ink.YELLOW),
	["comic/plug_bam"] = plug("BAM!", Ink.VIOLET, Ink.PINK),
	["comic/plug_wow"] = plug("WOW!", Ink.CYAN, Ink.YELLOW),

	-- A speech bubble, 34 x 20; its tail points down to the left. The words come from the client.
	["comic/bubble"] = function(make)
		local Shape = make.Shape
		local line = Shape.Outline.rect(34, 19, 8.5, 5)
		for i, p in line do
			if p[2] < -9 and p[1] < -6 then
				line[i] = { -13.5, -18 }
				break
			end
		end
		return Ink.make(
			make,
			Shape.slab(line, 1.6, { puff = 0.9, rings = 2, centre = { 0, 0 }, colour = 0xFFFFFF }),
			{ line = 0.5, level = -0.2 }
		)
	end,

	-- Somebody has spilled ink on the way, and it is in a bad mood. Radius 20.
	["comic/blot"] = function(make)
		local Shape = make.Shape
		local line = {}
		for i = 0, 15 do
			local a = i / 16 * 2 * math.pi
			local r = if i % 2 == 0 then 21 + (i * 7 % 5) * 1.7 else 13.5
			line[i + 1] = { math.cos(a) * r, math.sin(a) * r }
		end
		local shape = Shape.slab(
			Shape.Outline.smooth(line, 1),
			3,
			{ puff = 4.5, rings = 2, centre = { 0, 0 }, colour = 0x241C5C }
		)
		for _, d in { { -27, 12, 3.4 }, { 25, 17, 2.8 }, { 28, -13, 4 }, { -22, -20, 2.6 } } do
			shape:Add(Shape.ball(Vector3.new(d[3] * 2, d[3] * 2, 5), 2):Paint(0x241C5C), d[1], d[2], 0)
		end
		local more = Shape.new()
		for side = -1, 1, 2 do
			more:Add(Ink.disc(Shape, 9, 10, 0xFFFFFF, 20), side * 5.6, 2.5, 6.4)
			more:Add(Ink.disc(Shape, 4, 5, Ink.INK, 14), side * 4.2, 1.8, 6.7)
			more:Add(Ink.stroke(Shape, { { side * 1.6, 5.4 }, { side * 10.5, 9.4 } }, 3.2, 0x241C5C), 0, 0, 7)
			more:Add(Ink.stroke(Shape, { { side * 1.6, 6.4 }, { side * 10, 10.2 } }, 1, 0x8F7BFF), 0, 0, 7.3)
		end
		more:Add(
			Ink.stroke(
				Shape,
				{ { -4.4, -7.4 }, { -2.2, -5.6 }, { 0, -7 }, { 2.2, -5.6 }, { 4.4, -7.4 } },
				1.5,
				0xFFFFFF
			),
			0,
			0,
			6.4
		)
		more:Add(Ink.disc(Shape, 6, 2.6, 0x8F7BFF, 12):Turn(0, 0, 30), -9.5, 11, 6)
		return Ink.make(make, shape, { line = 0.6, level = -0.35, more = more })
	end,

	["comic/hand"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local shape = Shape.new()
			-- The rubber, two colours, worn at its corner.
			local rubber = Shape.box(Vector3.new(15, 27, 9), { round = 1.6, steps = 1, colour = 0xFF8FB8 })
			rubber:Split(function(_, y)
				return y - 1
			end, Ink.CYAN)
			shape:Add(rubber:Turn(0, 0, -24), 5, 12, 0)
			-- Palm behind it, four fingers over it, the thumb from the other side.
			shape:Add(Shape.ball(Vector3.new(27, 26, 17), 4, 2.4):Paint(SKIN), 21, 33, -5)
			for i = 0, 3 do
				local y = 34 - i * 5.6
				shape:Add(finger(Shape, {
					{ 24, y + 2, 2 },
					{ 17, y + 1, 9 },
					{ 7 - i * 0.8, y - 2, 8.4 },
					{ 2.6 - i * 0.6, y - 3.4, 6 },
				}, 3.4 - i * 0.18))
			end
			shape:Add(finger(Shape, { { 17, 41, -4 }, { 7, 37, -3 }, { 0, 30, 2 } }, 3.9))
			shape:Add(sleeve(Shape):Turn(0, 0, -42), 27, 41, -5)
			return Ink.make(make, shape, { line = 0.8, level = -0.4 }) -- one looks at it from its dark side
		end,
	},
	["comic/hand_thumb"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local shape = Shape.ball(Vector3.new(25, 26, 19), 4, 2.5):Paint(SKIN)
			for i = 0, 3 do
				shape:Add(finger(Shape, {
					{ 7, 8.4 - i * 5.8, 6 },
					{ 0, 8.4 - i * 5.8, 11 },
					{ -9, 8.2 - i * 5.6, 9.5 },
					{ -9.5, 8 - i * 5.4, 4 },
				}, 3.5 - i * 0.15))
			end
			shape:Add(finger(Shape, { { 2, 6, 2 }, { -2, 15, 3 }, { -4, 23, 2 }, { -6, 29, 1 } }, 4.1))
			shape:Add(sleeve(Shape):Turn(0, 0, -98), 13, -2, -1)
			return Ink.make(make, shape, { line = 0.8, level = -0.4 }) -- one looks at it from its dark side
		end,
	},
}, {}, { ["comic/hand"] = 0.004, ["comic/hand_thumb"] = 0.004 })
