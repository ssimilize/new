-- The wrong-size picture (tasks, kind picture): a camera on three legs whose eye is the lens, the board behind it that shows what she
-- wants, and the outline on her glass. All look to +z; the outline and the figures are 10 high and stand on y = 0.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Picture)

local V = Vector3.new
local COAT, BAND, BRASS, WOOD, PAPER = 0xE8524A, 0x2F3A6B, 0xFFC93C, 0xB5703F, 0xFFF6E3

-- Somebody who sits there: two round ears, a broad belly, two feet. Counter-clockwise from the left foot.
local BODY = {
	{ -4.2, 0 },
	{ -0.9, 0 },
	{ 0, 0.7 },
	{ 0.9, 0 },
	{ 4.2, 0 },
	{ 5, 1.2 },
	{ 4.7, 3.6 },
	{ 4.1, 5.4 },
	{ 4.4, 6.9 },
	{ 4.5, 8.8 },
	{ 3.6, 10 },
	{ 2.4, 9.2 },
	{ 1.6, 8.5 },
	{ 0, 8.7 },
	{ -1.6, 8.5 },
	{ -2.4, 9.2 },
	{ -3.6, 10 },
	{ -4.5, 8.8 },
	{ -4.4, 6.9 },
	{ -4.1, 5.4 },
	{ -4.7, 3.6 },
	{ -5, 1.2 },
}

local function outline(colour: any): any
	return function(make)
		local Shape = make.Shape
		local points = {}
		for n, point in Shape.Outline.smooth(BODY, 2) do
			points[n] = { point[1], point[2] + 0.2, 0 }
		end
		table.insert(points, points[1])
		local line = Shape.tube(points, 0.24, { sides = 4, smooth = 1, colour = colour })
		return { make.Craft.piece(line, "Neon", { light = true }) }
	end
end

local function figure(colour: any, cheek: any): any
	return function(make)
		local Shape = make.Shape
		local out = Shape.slab(Shape.Outline.smooth(BODY, 2), 0.3, { colour = colour }):Move(0, 0.2, 0)
		for _, side in { -1, 1 } do
			out:Add(Ink.disc(Shape, 0.9, 1.3, Ink.INK, 10), side * 1.7, 6.4, 0.2)
			out:Add(Ink.disc(Shape, 1.3, 0.8, cheek, 8), side * 2.9, 5.1, 0.2)
		end
		out:Add(Ink.disc(Shape, 1.1, 0.6, Ink.INK, 8), 0, 5.2, 0.2)
		return { make.Craft.piece(out, "SmoothPlastic") }
	end
end

return {
	["toon/task_photo"] = function(make)
		local Shape = make.Shape
		local eye = Plan.EYE
		local out = Shape.box(V(2.7, 2.3, 1.8), { round = 0.5, steps = 2, colour = COAT }):Move(0, eye, -1.6)
		out:Split(function(_, y)
			return 0.32 - math.abs(y - eye - 0.62)
		end, BAND)
		-- the bellows and the rim of the lens
		out:Add(
			Shape.lathe({
				{ 0.95, 0 },
				{ 1.12, 0.12 },
				{ 0.92, 0.26 },
				{ 1.08, 0.4 },
				{ 0.9, 0.54 },
				{ 0.98, 0.72 },
				{ 0.7, 0.74 },
			}, {
				sides = 14,
				colour = BRASS,
			}):Turn(90, 0, 0),
			0,
			eye,
			-0.72
		)
		-- the flash: a shell on its head, and the button
		out:Add(
			Shape.lathe(
				{ { 0.12, 0 }, { 0.2, 0.3 }, { 0.75, 0.62 }, { 0.8, 0.74 }, { 0, 0.5 } },
				{ sides = 10, colour = PAPER }
			):Turn(62, 0, 0),
			-0.7,
			eye + 1.1,
			-1.5
		)
		out:Add(Shape.ball(V(0.55, 0.4, 0.55), 1):Paint(BRASS), 0.75, eye + 1.22, -1.6)
		for n = 0, 2 do
			local a = n * math.pi * 2 / 3
			out:Add(
				Shape.tube(
					{ { 0, eye - 1, -1.6 }, { math.sin(a) * 1.5, 0, math.cos(a) * 1.5 - 1.6 } },
					{ 0.2, 0.13 },
					{
						sides = 5,
						smooth = 1,
						colour = WOOD,
					}
				)
			)
		end
		local pieces = make.Craft.toon(out, { unit = 2, line = 0.09, strokes = 0, shade = 0.22 })
		local face = Shape.new()
		face:Add(Ink.eye(Shape, 1.25, { iris = 0x3FB8E8, look = { 0, 0 } }), 0, eye, 0)
		table.insert(pieces, make.Craft.piece(face, "SmoothPlastic"))
		return pieces
	end,

	-- the lid over her eye: it blinks before she takes a picture
	["toon/task_photo_lid"] = function(make)
		local Shape = make.Shape
		return {
			make.Craft.piece(
				Shape.ball(V(1.7, 1.9, 0.7), 1):Paint(COAT):Move(0, Plan.EYE, 0.1),
				"SmoothPlastic"
			),
		}
	end,

	-- the board on its easel: 24 high, its paper 18 x 13 from 7 up, at z = 0
	["toon/task_photo_board"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		local function beam(a: any, b: any, thick: number)
			out:Add(Shape.tube({ a, b }, thick, { sides = 5, smooth = 1, colour = WOOD }))
		end
		beam({ -8.4, 0, 0.6 }, { -2, 24, -1.6 }, 0.55)
		beam({ 8.4, 0, 0.6 }, { 2, 24, -1.6 }, 0.55)
		beam({ 0, 0, -9 }, { 0, 23, -1.6 }, 0.5)
		out:Add(Shape.box(V(19, 1, 2.2), { round = 0.3, steps = 1, colour = WOOD }), 0, 5.7, 0)
		out:Add(Shape.box(V(20, 14.8, 0.8), { round = 0.4, steps = 1, colour = BRASS }), 0, 13.5, -0.55)
		out:Add(Shape.ball(V(2.2, 2.2, 1.4), 2):Paint(COAT), 0, 21.4, -0.3)
		local pieces = make.Craft.toon(out, { unit = 7, line = 0.2, strokes = 0, shade = 0.2 })
		local paper = Shape.slab(Shape.Outline.rect(18, 13, 0.5, 2), 0.2, { colour = PAPER }):Move(0, 13.5, 0)
		-- sky and meadow in broad strokes: where the feet stand says how far away
		paper:Split(function(_, y)
			return y - 13
		end, 0xBDE9FF)
		paper:Split(function(x, y)
			return 13 + math.sin(x * 0.5) * 0.25 - y
		end, 0xA9DE7A)
		table.insert(pieces, make.Craft.piece(paper, "SmoothPlastic"))
		return pieces
	end,

	["toon/task_photo_line"] = outline(0xFFFFFF),
	["toon/task_photo_gold"] = outline(0xFFC81E),
	["toon/task_photo_me"] = figure(0xFFB52E, 0xFF7A59), -- whoever rides
	["toon/task_photo_pal"] = figure(0x8E6BE8, 0xFF8FC2), -- whom the finger changes
}
