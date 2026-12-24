-- Honest scales: the stone with a face, the plank, and what weighs one light.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

return {
	-- 6 high; the plank turns on its top. It looks to +z.
	["toon/task_stone"] = function(make)
		local Shape = make.Shape
		local stone = Shape.ball(Vector3.new(13, 12, 9), 2, 2.8):Paint(0xB9B4C8)
		stone:Split(function(_, y)
			return y - 4
		end, 0x8CD46A)
		stone:Flat(0)
		local pieces = make.Craft.toon(stone, { unit = 6, line = 0.24, strokes = 1, shade = 0.24 })
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Ink.disc(Shape, 2.2, 1.4, 0xFF8FA0, 8), side * 4, 1.6, 3.95)
		end
		face:Add(Ink.disc(Shape, 2.4, 0.9, Ink.INK, 10), 0, 1.4, 4.75)
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- 80 long, along x; its top is at 1. The left end is painted with a snail's shell, the right one is bare.
	["toon/task_plank"] = function(make)
		local Shape = make.Shape
		local plank = Shape.box(Vector3.new(80, 1.4, 12), { colour = 0xD39A5C }):Move(0, 0.3, 0)
		plank:Split(function(x, _, z)
			return math.sin(z * 1.05 + math.sin(x * 0.12) * 0.5) - 0.86
		end, 0xA9713C)
		for _, side in { -1, 1 } do
			plank:Add(
				Shape.box(Vector3.new(2.4, 2.2, 13), { colour = if side < 0 then 0xFF7F6B else 0x54B9FF }),
				side * 38,
				0.3,
				0
			)
		end
		return make.Craft.toon(plank, { unit = 8, line = 0.24, strokes = 0, shade = 0.2 })
	end,
}
