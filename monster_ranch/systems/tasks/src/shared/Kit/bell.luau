-- The bell that hangs too high: two reels with a beam across, the bell itself, and the pillow that blows.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

return {
	-- Its beam lies 40 high along x, the reels stand 19 to both sides.
	["toon/task_gate"] = function(make)
		local Shape = make.Shape
		local gate = Shape.new()
		for _, side in { -1, 1 } do
			gate:Add(
				Shape.lathe({
					{ 0, 44 },
					{ 5, 43.6 },
					{ 5.4, 42 },
					{ 5, 40.6 },
					{ 2.6, 39 },
					{ 2.6, 6 },
					{ 5, 4.4 },
					{ 6, 2.6 },
					{ 6, -4 },
				}, { sides = 12, smooth = 1, colour = 0xF2C27B }),
				side * 19,
				0,
				0
			)
			gate:Add(
				Shape.lathe(
					{ { 2.6, 37 }, { 4.2, 35 }, { 4.4, 22 }, { 4.2, 10 }, { 2.6, 8 } },
					{ sides = 12, smooth = 1, colour = if side < 0 then 0xFF7A8A else 0x6FC3F2 }
				),
				side * 19,
				0,
				0
			)
		end
		gate:Add(
			Shape.tube(
				{ { -20, 40, 0 }, { 20, 40, 0 } },
				1.5,
				{ sides = 8, cap = "round", colour = 0xF2C27B }
			)
		)
		return make.Craft.toon(gate, { unit = 11, line = 0.28, strokes = 0, shade = 0.2 })
	end,
	-- Its middle is the beam it swings on; it hangs 23 down, its rope 28. Its face looks to +z, and it sleeps.
	["toon/task_bell"] = function(make)
		local Shape = make.Shape
		local bell = Shape.lathe({
			{ 0, -8.6 },
			{ 2.4, -8.9 },
			{ 4.2, -10.6 },
			{ 5, -14 },
			{ 5.6, -18 },
			{ 7.4, -21 },
			{ 7.4, -22 },
			{ 6.2, -22 },
			{ 4.6, -18 },
			{ 0, -17 },
		}, { sides = 18, smooth = 1, colour = 0xFFC93C })
		bell:Split(function(_, y)
			return if y > -20.6 and y < -19.2 then 1 else -1
		end, 0xFF8F5A)
		bell:Add(
			Shape.lathe(
				{ { 0, 1.8 }, { 0.8, 1.2 }, { 0.6, -8.8 }, { 0, -9 } },
				{ sides = 7, smooth = 0, colour = 0xF7EBD2 }
			)
		)
		bell:Add(
			Shape.lathe(
				{ { 0, -18.2 }, { 0.9, -19 }, { 0.6, -23 }, { 0.7, -27.4 }, { 0, -28.4 } },
				{ sides = 8, smooth = 0, colour = 0xF7EBD2 }
			)
		)
		bell:Add(Shape.ball(Vector3.new(3, 3, 3), 1):Paint(0xE8604C), 0, -23, 0)
		bell:Add(Shape.ball(Vector3.new(2, 2.4, 2), 1):Paint(0xFF7A8A), 0, -28.4, 0)
		for _, side in { -1, 1 } do
			bell:Add(
				Shape.tube(
					{ { side * 1.1, -13.6, 4.7 }, { side * 2, -14.2, 4.6 }, { side * 2.9, -13.6, 4.2 } },
					0.22,
					{ sides = 4, smooth = 2, colour = Ink.INK }
				)
			)
			bell:Add(Ink.disc(Shape, 1.3, 0.8, 0xFF9FA8, 8), side * 3.1, -15.4, 4.55)
		end
		return make.Craft.toon(bell, { unit = 7, line = 0.24, strokes = 0, shade = 0.22 })
	end,
	-- What she stands on: a flat mat, 18 across, and a seam that leads to the pillow.
	["toon/task_mat"] = function(make)
		local Shape = make.Shape
		local mat = Shape.lathe(
			{ { 0, 0.5 }, { 7.6, 0.5 }, { 8.8, 0.9 }, { 9.4, 0.3 }, { 9, -3 } },
			{ sides = 20, smooth = 1, colour = 0x8E7BEA }
		)
		mat:Split(function(x, y, z)
			return if y > 0.2 then 4.4 - math.sqrt(x * x + z * z) else -1
		end, 0xFFE07A)
		return make.Craft.toon(mat, { unit = 8, line = 0.2, strokes = 0, shade = 0.12, shine = false })
	end,
	-- The pillow: 9 high, 12 across, its snout looks up to +z.
	["toon/task_blower"] = function(make)
		local Shape = make.Shape
		local blower = Shape.ball(Vector3.new(13, 8.4, 11), 2, 2.6):Paint(0xB6A6FF)
		blower:Split(function(x)
			return 1 - math.abs(x)
		end, 0xFFE07A)
		blower:Flat(-3.8)
		local snout = Shape.lathe(
			{ { 1.4, 0 }, { 1.7, 2.6 }, { 2.9, 4.6 }, { 2.5, 4.7 }, { 1.2, 2.4 } },
			{ sides = 10, smooth = 1, colour = 0xFF7A8A }
		)
		blower:Add(snout:Turn(48, 0, 0), 0, 2, 4)
		blower = blower:Move(0, 3.8, 0)
		return make.Craft.toon(blower, { unit = 6, line = 0.22, strokes = 0, shade = 0.18 })
	end,
}
