-- Through the keyhole: a cottage one can really go into, as long as one is a kitten. Its front (+z) is a face: the door is the mouth.
-- Inside 44 wide, 38 deep, 21 high (Kinds/Keyhole); the walls stand outside of that.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

local CREAM, PAPER, STRIPE, FLOOR, ROOF, CAP = 0xFFF0D2, 0xFFD9A8, 0xFFC58A, 0xC98A55, 0x7A6BE0, 0xA79BFF
local WIDE, DEEP, TALL, THICK, DOOR = 44, 38, 21, 2.4, 5

return {
	["toon/task_den"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		local function box(
			x0: number,
			x1: number,
			y0: number,
			y1: number,
			z0: number,
			z1: number,
			colour: any
		)
			out:Add(
				Shape.box(Vector3.new(x1 - x0, y1 - y0, z1 - z0), { colour = colour }),
				(x0 + x1) / 2,
				(y0 + y1) / 2,
				(z0 + z1) / 2
			)
		end
		local x, z = WIDE / 2, DEEP / 2
		box(-x - THICK, x + THICK, -3, 0.15, -z - THICK, z + THICK, FLOOR)
		box(-x - THICK, -x, 0, TALL, -z - THICK, z + THICK, CREAM)
		box(x, x + THICK, 0, TALL, -z - THICK, z + THICK, CREAM)
		box(-x, x, 0, TALL, -z - THICK, -z, CREAM)
		box(-x, -DOOR / 2, 0, TALL, z, z + THICK, CREAM)
		box(DOOR / 2, x, 0, TALL, z, z + THICK, CREAM)
		box(-DOOR / 2, DOOR / 2, DOOR, TALL, z, z + THICK, CREAM)
		-- a roof like a nightcap that has slipped to one side
		local roof = Shape.tube({
			{ 0, TALL - 1, 0 },
			{ 0, TALL + 7, 0 },
			{ 4, TALL + 17, -1 },
			{ 13, TALL + 23, 1 },
			{ 21, TALL + 19, 3 },
		}, function(t)
			return 33 * (1 - t) ^ 0.8 + 1
		end, { sides = 8, smooth = 1, cap = "flat", colour = ROOF })
		roof:Split(function(_, y)
			return math.sin(y * 0.62) - 0.5
		end, CAP)
		out:Add(roof:Scale(1, 1, 0.9))
		out:Add(Shape.ball(3.4, 1):Paint(CREAM), 22, TALL + 17, 3)
		local pieces = make.Craft.toon(out, { unit = 14, line = 0.42, strokes = 0, shade = 0.22 })
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(
				Ink.eye(Shape, 8, { look = { -side * 0.35, -0.55 }, points = 10 }),
				side * 10.5,
				13,
				z + THICK + 0.25
			)
			face:Add(Ink.disc(Shape, 5, 3, Ink.CHEEK, 9), side * 15, 6.4, z + THICK + 0.2)
			-- lips around the door
			face:Add(
				Shape.tube(
					{ { side * 2.8, 0, 0 }, { side * 3.1, 3.4, 0 }, { side * 1.6, 5.7, 0 }, { 0, 6.1, 0 } },
					0.45,
					{ sides = 5, smooth = 2, colour = 0xFF5A5F }
				),
				0,
				0,
				z + THICK + 0.1
			)
		end
		-- the tongue is the doormat
		face:Add(
			Shape.box(Vector3.new(4.6, 0.3, 8), { round = 0.1, steps = 1, colour = 0xFF7F96 }),
			0,
			0.2,
			z + 6
		)
		-- wallpaper: broad stripes on the three walls one looks at when one comes in
		for i = -4, 4 do
			local colour = if i % 2 == 0 then PAPER else STRIPE
			face:Add(
				Shape.box(Vector3.new(WIDE / 9, TALL, 0.2), { colour = colour }),
				i * WIDE / 9,
				TALL / 2,
				-z + 0.1
			)
			for _, side in { -1, 1 } do
				face:Add(
					Shape.box(Vector3.new(0.2, TALL, DEEP / 9), { colour = colour }),
					side * (x - 0.1),
					TALL / 2,
					i * DEEP / 9
				)
			end
		end
		pieces[1].shape:Add(face)
		return pieces
	end,
}
