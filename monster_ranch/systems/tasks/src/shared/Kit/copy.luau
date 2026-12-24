-- The rocks that sing: one recipe for all three of them, and the mouth it opens.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

return {
	-- 10 high, 9 wide, front +z: a boulder with brows of moss and a tuft on top.
	["toon/task_singer"] = function(make)
		local Shape = make.Shape
		local rock = Shape.ball(Vector3.new(9, 12, 7.6), 2, 2.7):Paint(0x9FB2D6):Move(0, 3.8, 0)
		rock:Split(function(x, y, z)
			return y - 7.6 + math.sin(x * 1.3 + z) * 0.6
		end, 0x7BD36B)
		rock:Split(function(x, y, z)
			return math.sin(y * 0.9 + math.sin(x * 0.7 + z * 0.5)) - 0.9
		end, 0x7F93BC)
		rock:Flat(0)
		for i = -1, 1 do
			rock:Add(
				Shape.tube(
					{ { i * 0.4, 9.2, 0 }, { i * 0.9, 10.6, 0.2 }, { i * 1.8, 11.4, 0.5 } },
					0.35,
					{ sides = 5, smooth = 1, colour = 0x4FA84A }
				)
			)
		end
		local pieces = make.Craft.toon(rock, { unit = 6, line = 0.26, strokes = 1, shade = 0.24 })
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(
				Ink.eye(Shape, 2, { look = { 0, 0.1 }, points = 13 }):Turn(-6, side * 14, 0),
				side * 1.5,
				6.1,
				3.55
			)
			face:Add(Ink.disc(Shape, 1.3, 0.9, Ink.CHEEK, 9):Turn(0, side * 30, 0), side * 3, 4.1, 3.3)
		end
		-- a small closed mouth; the open one comes out in front of it
		face:Add(
			Shape.tube(
				{ { -0.8, 3.3, 3.85 }, { 0, 3, 3.95 }, { 0.8, 3.3, 3.85 } },
				0.16,
				{ sides = 4, smooth = 2, colour = Ink.INK }
			)
		)
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- The open mouth, 3.4 wide, lies on the face of the rock; origin = its middle.
	["toon/task_singer_mouth"] = function(make)
		local Shape = make.Shape
		local mouth = Shape.ball(Vector3.new(3.6, 3.4, 0.9), 1, 2):Paint(Ink.INK)
		mouth:Add(Shape.ball(Vector3.new(2.3, 1.3, 0.7), 1, 2):Paint(0xFF6B81), 0, -0.8, 0.25)
		mouth:Add(
			Shape.box(Vector3.new(1.5, 0.55, 0.4), { round = 0.15, steps = 1, colour = 0xFFF6E0 }),
			0,
			1.15,
			0.3
		)
		return make.Craft.toon(mouth, { unit = 5, line = 0.1, strokes = 0, shine = false, shade = 0.1 })
	end,

	-- The flat stone one stands on, 16 wide, with three rings painted on it: the three sizes.
	["toon/task_stage"] = function(make)
		local Shape = make.Shape
		local stage = Shape.lathe(
			{ { 0, 0.7 }, { 7.4, 0.7 }, { 8.2, 0.3 }, { 8.6, -1 } },
			{ sides = 18, colour = 0xD9DEEC }
		)
		stage:Split(function(x, y, z)
			local r = math.sqrt(x * x + z * z)
			local near = math.min(math.abs(r - 1.6), math.abs(r - 4), math.abs(r - 6.6))
			return if y > 0.5 then 0.35 - near else -1
		end, 0xFF9A5C)
		return make.Craft.toon(stage, { unit = 7, line = 0.2, strokes = 0, shade = 0.16 })
	end,
}
