-- The race: a hoop with ears that wants one body, and the flag of the start.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

return {
	-- Its hole has a radius of 5 and begins at the ground; front +z. A head one runs through: ears, eyes, cheeks.
	["toon/task_hoop"] = function(make)
		local Shape = make.Shape
		local ring = {}
		for i = 0, 15 do
			local a = i / 16 * math.pi * 2
			ring[i + 1] = { math.sin(a) * 5.9, 5.1 + math.cos(a) * 5.9, 0 }
		end
		local hoop = Shape.tube(ring, 0.95, { sides = 7, smooth = 1, closed = true, colour = Ink.GOLD })
		hoop:Split(function(x, y)
			return math.sin(math.atan2(x, y - 5.1) * 8) - 0.35
		end, 0xFFF6DF)
		for _, side in { -1, 1 } do
			hoop:Add(
				Shape.slab(Shape.Outline.leaf(4.4, 3.4, 2), 1.1, { colour = Ink.GOLD }):Turn(0, 0, side * -32),
				side * 4.4,
				11.6,
				0
			)
			hoop:Add(Shape.ball(Vector3.new(2.6, 1.6, 2.4), 1):Paint(Ink.INK), side * 4.6, 0.4, 0) -- feet
		end
		local pieces = make.Craft.toon(hoop, { unit = 6, line = 0.2, strokes = 0, shade = 0.22 })
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Ink.eye(Shape, 1.5, { look = { 0, -0.5 }, points = 8 }), side * 1.7, 11, 0.95)
			face:Add(Ink.disc(Shape, 1.6, 1, 0xFF8FA0, 8), side * 3.3, 10.1, 1)
		end
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- A flag of black and white squares on a pole, 11 high.
	["toon/task_flag"] = function(make)
		local Shape = make.Shape
		local out = Shape.tube(
			{ { 0, 0, 0 }, { 0.15, 5, 0 }, { 0, 11, 0 } },
			0.3,
			{ sides = 6, smooth = 1, colour = 0xE8365A }
		)
		out:Add(Shape.ball(1.1, 1):Paint(Ink.GOLD), 0, 11.2, 0)
		for column = 0, 4 do
			for row = 0, 2 do
				local x = 0.9 + column * 1.3
				out:Add(
					Shape.box(Vector3.new(1.3, 1.3, 0.3), {
						colour = if (column + row) % 2 == 0 then Ink.INK else 0xFFFFFF,
					}),
					x,
					9.7 - row * 1.3 + math.sin(x * 0.9) * 0.45,
					math.sin(x * 1.1) * 0.5
				)
			end
		end
		return make.Craft.toon(out, { unit = 6, line = 0.14, strokes = 0, shade = 0.16 })
	end,
}
