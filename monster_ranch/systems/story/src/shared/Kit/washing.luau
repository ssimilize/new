--[[
	What holds the underpants over the Washing Street of Toon Meadows.

	  toon/wash_post    a pole for a line 114 over the ground, 120 high; origin on the ground
	  toon/wash_peg     a clothes peg 5 high that bites the end of a rope; origin on the ground
	  toon/wash_drain   the hole the mole sleeps in, 9 across, its grating pushed aside; origin on the ground
]]
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)

local RED, BLUE, STONE = 0xFF5A66, 0x5CC6FF, 0xB9B4D6

local function toon(make: any, shape: any, unit: number, line: number): any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = 0.24 })
end

return {
	["toon/wash_post"] = function(make)
		local Shape = make.Shape
		local post = Shape.tube(
			{ { 0, -4, 0 }, { 0.8, 38, 0 }, { -0.6, 78, 0 }, { 0, 116, 0 } },
			2.6,
			{ sides = 8, smooth = 2, colour = Ink.CREAM }
		)
		post:Split(function(_, y)
			return math.sin(y * 0.26)
		end, RED)
		post:Add(Shape.ball(Vector3.new(8, 7.4, 8), 2):Paint(Ink.GOLD), 0, 118, 0)
		post:Add(Shape.tube({ { -6, 113, 0 }, { 6, 113, 0 } }, 1.2, { sides = 6, colour = Ink.BARK }))
		post:Add(
			Shape.lathe({ { 0, 3 }, { 5, 2.4 }, { 7, -1 } }, { sides = 10, open = true, colour = 0x86EC58 })
		)
		return toon(make, post, 24, 0.4)
	end,
	["toon/wash_peg"] = function(make)
		local Shape = make.Shape
		local peg = Shape.new()
		for _, side in { -1, 1 } do
			peg:Add(
				Shape.slab(
					{ { -0.9, 0 }, { -0.6, 5 }, { 0.7, 5 }, { 0.9, 2.4 }, { 0.5, 0 } },
					1.7,
					{ round = 0.3, steps = 1, colour = if side < 0 then BLUE else Ink.GOLD }
				):Turn(0, 0, side * -9),
				side * 0.95,
				0,
				0
			)
		end
		peg:Add(
			Shape.tube({ { -1.5, 2.7, 0 }, { 1.5, 2.7, 0 } }, 0.42, { sides = 5, colour = STONE }),
			0,
			0,
			0.6
		)
		return toon(make, peg, 6, 0.14)
	end,
	["toon/wash_drain"] = function(make)
		local Shape = make.Shape
		local drain = Shape.lathe({ { 3.1, -0.6 }, { 3.2, 0.7 }, { 4.5, 0.6 }, { 4.8, -0.6 } }, {
			sides = 14,
			open = true,
			colour = STONE,
		})
		drain:Add(Shape.lathe({ { 0, 0.12 }, { 3.2, 0.12 } }, { sides = 12, colour = Ink.INK }))
		local lid = Shape.lathe({ { 0, 0.5 }, { 3.4, 0.45 }, { 3.6, 0 } }, { sides = 12, colour = 0x8D88B0 })
		for i = -1, 1 do
			lid:Add(Shape.box(Vector3.new(4 - math.abs(i), 0.2, 0.7), { colour = Ink.INK }), 0, 0.52, i * 1.5)
		end
		drain:Add(lid:Turn(0, 0, 13), 5.6, 0.9, 1.2)
		return toon(make, drain, 8, 0.14)
	end,
}
