-- The stump one counts at, with a blindfold over it; the tail that sticks out of a disguise, and the eyes that open in it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

return {
	-- 9 wide, 6 high, front +z. The scarf lies over it with two holes that are no use at all.
	["toon/task_stump_count"] = function(make)
		local Shape = make.Shape
		local stump = Shape.lathe({
			{ 0, 5.6 },
			{ 3.4, 5.6 },
			{ 3.8, 5.1 },
			{ 3.6, 2.4 },
			{ 4.6, 0.4 },
			{ 5, -0.8 },
		}, {
			sides = 12,
			smooth = 1,
			colour = 0xA9693D,
			wave = function(a)
				return 1 + 0.07 * math.sin(a * 5)
			end,
		})
		stump:Split(function(x, y, z)
			return if y > 5.4 then 3 - math.sqrt(x * x + z * z) else -1
		end, 0xF3CF95)
		stump:Split(function(x, y, z)
			local r = math.sqrt(x * x + z * z)
			return if y > 5.4 then 0.16 - math.min(math.abs(r - 1), math.abs(r - 2)) else -1
		end, 0xC98A4E)
		-- the scarf: over the edge, tied behind, one end hanging down
		stump:Add(
			Shape.tube(
				{
					{ -3.9, 4.4, 0.4 },
					{ -2.8, 3.9, 2.9 },
					{ 0, 3.7, 4.05 },
					{ 2.8, 3.9, 2.9 },
					{ 3.9, 4.4, 0.4 },
				},
				0.95,
				{ sides = 6, smooth = 2, colour = 0xFF6B9A }
			)
		)
		stump:Add(
			Shape.tube(
				{ { 3.7, 4.5, 0.4 }, { 4.7, 3.7, 0.2 }, { 5.3, 1.9, 0.9 } },
				0.7,
				{ sides = 6, smooth = 2, colour = 0xFF6B9A }
			)
		)
		for _, side in { -1, 1 } do
			stump:Add(Ink.disc(Shape, 1.3, 1, 0xFFF6E0, 9):Turn(-6, side * 17, 0), side * 1.25, 3.8, 4.95)
			stump:Add(Ink.disc(Shape, 0.55, 0.55, Ink.INK, 8):Turn(-6, side * 17, 0), side * 1.28, 3.8, 5.02)
		end
		return make.Craft.toon(stump, { unit = 5, line = 0.17, strokes = 0, shade = 0.22 })
	end,
	-- 3 long, from the origin to +z and up.
	["toon/task_tail"] = function(make)
		local Shape = make.Shape
		local tail = Shape.tube(
			{ { 0, 0, -0.4 }, { 0, 0.2, 0.9 }, { 0.2, 1.1, 1.9 }, { 0, 2.3, 2.1 } },
			0.55,
			{ sides = 7, smooth = 2, cap = "round", colour = 0xFFB454 }
		)
		tail:Add(Shape.ball(Vector3.new(1.5, 1.7, 1.5), 1, 2):Paint(0xFFF6E0), 0, 2.6, 2.1)
		return make.Craft.toon(tail, { unit = 3, line = 0.12, strokes = 0, shine = false, shade = 0.2 })
	end,
	-- 4 wide, looking to +z.
	["toon/task_peek"] = function(make)
		local Shape = make.Shape
		local peek = Shape.new()
		for _, side in { -1, 1 } do
			peek:Add(Shape.ball(Vector3.new(1.9, 2.3, 1), 1, 2):Paint(0xFFFFFF), side * 1.05, 0, -0.42)
			peek:Add(Ink.eye(Shape, 1.7, { points = 12 }), side * 1.05, 0, 0)
		end
		return make.Craft.toon(peek, { unit = 4, line = 0.12, strokes = 0, shine = false, shade = 0 })
	end,
}
