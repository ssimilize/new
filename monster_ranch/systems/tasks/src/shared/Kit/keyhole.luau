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
		-- Somebody lives here: a rug, two windows, pictures of the family, cups on a shelf, flags across the room. Where things are to stand
		-- (Kinds/Keyhole, SPOTS) the walls are free below 11.
		for n, ring in { { 21, 0xFF7F96 }, { 17, CREAM }, { 13, 0x7FD8C8 }, { 7, CREAM } } do
			face:Add(
				Ink.disc(Shape, ring[1], ring[1] * 0.72, ring[2], 16):Turn(-90, 0, 0),
				0,
				0.17 + n * 0.03,
				4
			)
		end
		local back = -z + 0.24
		for _, side in { -1, 1 } do
			face:Add(Ink.disc(Shape, 8.4, 8.4, 0x9C5F36, 14), side * 13.5, 14.6, back)
			face:Add(Ink.disc(Shape, 7, 7, 0xBFF0FF, 14), side * 13.5, 14.6, back + 0.05)
			for _, bar in { Vector3.new(0.5, 7.4, 0.2), Vector3.new(7.4, 0.5, 0.2) } do
				face:Add(Shape.box(bar, { colour = 0x9C5F36 }), side * 13.5, 14.6, back + 0.1)
			end
			-- grandfather and grandmother: ears, a face
			local wall = side * (x - 0.3)
			for n, tint in { 0xFF9FB2, 0xA79BFF } do
				local picture = Shape.box(Vector3.new(5, 6, 0.3), { colour = 0xE8A93C })
				picture:Add(Shape.box(Vector3.new(4, 5, 0.3), { colour = CREAM }), 0, 0, 0.1)
				for _, ear in { -1, 1 } do
					picture:Add(Ink.disc(Shape, 1.7, 1.7, tint, 9), ear, 0.9, 0.27)
					picture:Add(Ink.disc(Shape, 0.4, 0.55, Ink.INK, 7), ear * 0.5, -0.4, 0.34)
				end
				picture:Add(Ink.disc(Shape, 2.6, 2.3, tint, 11), 0, -0.6, 0.3)
				face:Add(
					picture:Turn(0, -side * 90, if n == 1 then 3 else -4),
					wall,
					14.5 + n * 0.6,
					-14 + n * 9
				)
			end
			-- skirting
			face:Add(Shape.box(Vector3.new(0.4, 1.4, DEEP), { colour = 0x9C5F36 }), wall, 0.85, 0)
		end
		face:Add(Shape.box(Vector3.new(WIDE, 1.4, 0.4), { colour = 0x9C5F36 }), 0, 0.85, back)
		face:Add(Shape.box(Vector3.new(11, 0.6, 2), { colour = 0x9C5F36 }), 0, 12.6, back + 1)
		for n, tint in { 0xFF7F96, 0x7FD8C8, 0xFFC93C } do
			face:Add(Shape.ball(Vector3.new(1.9, 2, 1.6), 1):Paint(tint), -6.4 + n * 3.2, 13.8, back + 1)
		end
		-- flags on a string from wall to wall, hanging lowest in the middle
		for n = -4, 4 do
			local flag = Shape.new()
			local tint = Shape.Colour.of(({ 0xFF7F96, 0xFFC93C, 0x7FD8C8 })[(n + 4) % 3 + 1])
			local a, b, c = flag:Vertex(-1.6, 0, 0), flag:Vertex(1.6, 0, 0), flag:Vertex(0, -2.8, 0)
			flag:Triangle(a, c, b, tint, -1, 0)
			flag:Triangle(a, b, c, tint, -1, 0)
			face:Add(flag:Calm(0.9), n * 4.6, 18.6 + 0.09 * n * n, -9)
		end
		pieces[1].shape:Add(face)
		return pieces
	end,
}
