--[[
	  chords/yawn     a yawn that drifts from one to the next: a bubble that is half asleep. 2 studs across, its middle is the origin,
	                  its face looks to +z
]]
local SKIN, SHINE, NIGHT, TONGUE, BLUSH, TEAR = 0xBFA8FF, 0xFFFFFF, 0x3A2466, 0xFF8FB4, 0xFFA3D1, 0x9FE3FF

return {
	["chords/yawn"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local shell = Shape.ball(Vector3.new(2, 1.94, 1.9), 5):Paint(SKIN)
		-- a little tail, where it was a breath just now
		shell:Add(Shape.ball(Vector3.new(0.46, 0.42, 0.5), 2):Paint(SKIN), -0.78, -0.62, -0.62)
		shell:Add(Shape.ball(Vector3.new(0.26, 0.24, 0.28), 2):Paint(SKIN), -1.06, -0.84, -0.86)
		local face = Shape.new()
		-- a mouth as wide as it goes, a tongue in it
		face:Add(Shape.ball(Vector3.new(0.7, 0.82, 0.16), 4):Paint(NIGHT):Turn(12, 0, 0), 0, -0.28, 0.9)
		face:Add(Shape.ball(Vector3.new(0.46, 0.3, 0.14), 3):Paint(TONGUE):Turn(20, 0, 0), 0, -0.48, 0.93)
		for side = -1, 1, 2 do
			-- eyes pressed shut, and what a yawn does to them
			face:Add(Shape.tube({
				{ side * 0.68, 0.22, 0.66 },
				{ side * 0.52, 0.38, 0.78 },
				{ side * 0.3, 0.27, 0.9 },
			}, 0.055, { sides = 6, smooth = 3, cap = "round", colour = NIGHT }))
			face:Add(
				Shape.ball(Vector3.new(0.26, 0.16, 0.1), 2):Paint(BLUSH):Turn(6, side * 38, 0),
				side * 0.64,
				-0.08,
				0.72
			)
		end
		face:Add(Shape.ball(Vector3.new(0.14, 0.22, 0.14), 2):Paint(TEAR), 0.82, 0.12, 0.6)
		face:Add(
			Shape.ball(Vector3.new(0.42, 0.24, 0.12), 2):Paint(SHINE):Turn(-34, -26, 24),
			-0.42,
			0.68,
			0.56
		)
		return Craft.pieces(
			{ Craft.piece(shell, "SmoothPlastic", { transparency = 0.28, tile = false }) },
			{ Craft.piece(face:Bare(), "SmoothPlastic", { tile = false }) }
		)
	end,
}
