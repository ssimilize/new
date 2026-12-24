-- A goose on foot: whoever waits at a bridge, walks in a herd or jumps for her washing. (The one of the rainbow flies, its feet lie behind it.)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

local WHITE, SHADE, ORANGE, RED = 0xFFFFFF, 0xDDE6F5, 0xFF9F2E, 0xFF5A5F

return {
	-- 8.6 high, 6.5 long, its feet on 0; looks to +z.
	["toon/task_goose"] = function(make)
		local Shape = make.Shape
		local goose = Shape.puff({
			{ 0, 3.1, 0, 1.75 },
			{ 0, 3.3, -1.3, 1.45 },
			{ 0, 3.9, -2.5, 0.75 },
			{ 0, 4.35, -3.1, 0.35 }, -- a tail that turns up
			{ 0, 3.7, 1.2, 1.25 },
			{ 0, 4.9, 1.75, 0.75 },
			{ 0, 5.9, 1.8, 0.7 },
			{ 0, 7.2, 1.95, 1.2 },
		}, { detail = 3, blend = 0.32 }):Paint(function(_, y, z)
			return if y < 2.3 and z < 1.6 then SHADE else WHITE
		end)
		for _, side in { -1, 1 } do
			local wing = Shape.puff({
				{ 0, 0, 0.6, 0.95 },
				{ 0, 0.1, -0.7, 0.8 },
				{ 0, 0.5, -1.8, 0.38 },
			}, { detail = 2, blend = 0.3 })
				:Scale(0.45, 1, 1)
				:Paint(SHADE)
			goose:Add(wing:Turn(0, side * -8, side * 10), side * 1.7, 3.35, -0.3)
			-- legs, and feet like leaves
			goose:Add(
				Shape.tube(
					{ { side * 0.75, 0.2, 0.1 }, { side * 0.7, 1.8, 0 } },
					0.24,
					{ sides = 5, smooth = 1, colour = ORANGE }
				)
			)
			goose:Add(
				Shape.slab(Shape.Outline.leaf(2.1, 1.5, 1), 0.28, { colour = ORANGE }):Turn(90, side * 14, 0),
				side * 0.8,
				0.18,
				0.75
			)
		end
		-- the scarf, one end in the wind
		goose:Add(
			Shape.tube(
				{ { -0.95, 5.1, 1.75 }, { 0, 4.95, 2.75 }, { 0.95, 5.1, 1.75 }, { 0, 5.25, 0.85 } },
				0.4,
				{ sides = 5, smooth = 2, closed = true, colour = RED }
			)
		)
		goose:Add(
			Shape.slab(Shape.Outline.leaf(2.8, 1, 1), 0.25, { colour = RED }):Turn(0, 90, -62),
			0.5,
			4.7,
			-0.2
		)
		goose:Add(
			Shape.puff({ { 0, 0, 0, 0.62 }, { 0, -0.05, 0.75, 0.42 } }, { detail = 2, blend = 0.3 })
				:Scale(1, 0.62, 1)
				:Paint(ORANGE),
			0,
			6.95,
			3.15
		)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(
				Ink.eye(Shape, 0.95, { points = 12, look = { side * -0.1, 0.25 } }):Turn(-4, side * 27, 0),
				side * 0.6,
				7.6,
				3.0
			)
			face:Add(
				Ink.disc(Shape, 0.5, 0.32, 0xFF9FA6, 10):Turn(4, side * 44, 0):Minor(),
				side * 0.92,
				6.95,
				2.75
			)
		end
		local pieces =
			make.Craft.toon(goose, { unit = 5, line = 0.15, strokes = 0, shine = true, shade = 0.22 })
		pieces[1].shape:Add(face)
		return pieces
	end,
}
