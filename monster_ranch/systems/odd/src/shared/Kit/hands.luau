--[[
	Odd, what gives the lamp away. The front is +z, both stand on the origin; they are made for a thing that is 1 wide on each side.

	  odd/hands     two arms that come out from under it and hold on to the grass with all fingers
	  odd/peep      two large eyes that look out from under it
]]

local FUR, DARK, PAD, NIGHT = 0xFFB454, 0xE98A3A, 0xFFE3C2, 0x2A1A47

return {
	["odd/hands"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local both = nil
		for _, side in { -1, 1 } do
			local arm = Shape.tube(
				{ { side * 0.5, 0.42, 0.35 }, { side * 0.86, 0.5, 0.62 }, { side * 1.02, 0.18, 0.95 } },
				0.15,
				{ sides = 7, smooth = 3, cap = "round", colour = FUR }
			)
			arm:Add(Shape.ball(Vector3.new(0.25, 0.17, 0.25), 2):Paint(FUR), side * 1.04, 0.14, 1.02)
			arm:Add(Shape.ball(Vector3.new(0.13, 0.05, 0.12), 1):Paint(PAD), side * 1.04, 0.3, 1.0)
			for finger = -1, 1 do
				arm:Add(
					Shape.ball(Vector3.new(0.085, 0.1, 0.15), 2):Paint(DARK),
					side * 1.04 + finger * 0.15,
					0.07,
					1.23 - 0.04 * math.abs(finger)
				)
			end
			both = if both then both:Add(arm) else arm
		end
		return Craft.toon(both, { unit = 1.2, line = 0.03, strokes = 0, shine = false, shade = 0.18 })
	end,

	["odd/peep"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local eyes = nil
		for _, side in { -1, 1 } do
			local white =
				Shape.ball(Vector3.new(0.2, 0.25, 0.14), 3):Paint(0xFFFFFF):Move(side * 0.24, 0.34, 1.0)
			white:Add(Shape.ball(Vector3.new(0.12, 0.17, 0.07), 3):Paint(NIGHT), side * 0.22, 0.33, 1.1)
			white:Add(
				Shape.ball(Vector3.new(0.045, 0.06, 0.03), 2):Paint(0xFFFFFF),
				side * 0.22 + 0.04,
				0.4,
				1.165
			)
			eyes = if eyes then eyes:Add(white) else white
		end
		return Craft.toon(eyes, { unit = 0.8, line = 0.03, strokes = 0, shade = 0.1 })
	end,
}
