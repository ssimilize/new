-- The pen of the herd crossing: a ring of fence with an open side at +z, 44 wide, and a heart on a pole.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

return {
	["toon/task_pen"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		local POSTS = 11
		local rails: { [number]: any } = { {}, {} }
		for i = 0, POSTS - 1 do
			local a = math.rad(35 + 290 * i / (POSTS - 1))
			local x, z = math.sin(a) * 22, math.cos(a) * 22
			out:Add(Shape.ball(Vector3.new(1.8, 6.4, 1.8), 1, 3):Paint(0xFFFFFF), x, 2.6, z)
			rails[1][i + 1], rails[2][i + 1] = { x, 1.8, z }, { x, 3.9, z }
		end
		for _, rail in rails do
			out:Add(Shape.tube(rail, 0.42, { sides = 5, smooth = 1, colour = 0xFF8FA0 }))
		end
		out:Add(
			Shape.tube({ { 0, 0, -22 }, { 0, 14, -22 } }, 0.5, { sides = 6, smooth = 0, colour = Ink.BARK })
		)
		out:Add(
			Shape.slab(Shape.Outline.heart(5.4), 1.2, { round = 0.3, steps = 1, colour = 0xE8365A }),
			0,
			16,
			-22
		)
		return make.Craft.toon(out, { unit = 6, line = 0.16, strokes = 0, shade = 0.18 })
	end,
}
