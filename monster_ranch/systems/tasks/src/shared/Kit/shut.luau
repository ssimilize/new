-- What was shut for long: the lamps in the shade, the flower that closes, the picnic and its ants.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

return {
	-- 3.4 high: a night light under a leaf, open to +z. Its flame hangs 1.5 high.
	["toon/task_lamp_low"] = function(make)
		local Shape = make.Shape
		local lamp = Shape.lathe(
			{ { 0, 0.7 }, { 1.5, 0.6 }, { 1.8, 0.1 }, { 1.6, -1 } },
			{ sides = 10, smooth = 1, colour = 0xB07A4A }
		)
		lamp:Add(
			Shape.tube(
				{ { 0, -0.5, -1.5 }, { 0, 2.6, -2.2 }, { 0, 4, -0.6 } },
				0.4,
				{ sides = 6, smooth = 2, colour = 0x3F8F46 }
			)
		)
		lamp:Add(Shape.ball(Vector3.new(5.6, 0.9, 5), 2):Paint(0x57B857):Turn(14, 0, 0), 0, 3.7, 0.2)
		return make.Craft.toon(lamp, { unit = 4, line = 0.18, strokes = 0, shade = 0.22 })
	end,
	-- 9.4 high: a lantern on a bent stalk. Its flame hangs 6.6 high, 1.6 to +z.
	["toon/task_lamp_high"] = function(make)
		local Shape = make.Shape
		local lamp = Shape.tube({ { 0, -1, 0 }, { 0.2, 5, -0.8 }, { 0, 9, 0 }, { 0, 8.6, 1.6 } }, function(u)
			return 0.6 - 0.25 * u
		end, { sides = 7, smooth = 3, colour = 0x3F8F46 })
		lamp:Add(
			Shape.lathe(
				{ { 0, 8.9 }, { 0.5, 8.7 }, { 2, 7.6 }, { 1.8, 7.4 }, { 0, 7.7 } },
				{ sides = 10, smooth = 1, colour = 0xE4572E }
			),
			0,
			0,
			1.6
		)
		lamp:Add(Shape.ball(Vector3.new(3.4, 0.7, 1.8), 1):Paint(0x57B857):Turn(0, 0, 24), 1.5, 3, -0.4)
		return make.Craft.toon(lamp, { unit = 5, line = 0.18, strokes = 0, shade = 0.22 })
	end,
	-- One of seven: its foot at the origin, 11 long to +y, its inner side looks to -z. Tipped back it lies to +z.
	["toon/task_petal"] = function(make)
		local Shape = make.Shape
		local petal = Shape.ball(Vector3.new(7.4, 12, 1.3), 2, 2.3):Paint(0xFF6FA5)
		petal:Split(function(x, y)
			return -y - 1.5 - 0.5 * math.abs(x)
		end, 0xFFC4DA)
		petal = petal:Move(0, 5.8, 0)
		return make.Craft.toon(petal, { unit = 7, line = 0.2, strokes = 0, shade = 0.2 })
	end,
	-- The middle of the flower: 9 across, 1 high, and six green leaves under it.
	["toon/task_calyx"] = function(make)
		local Shape = make.Shape
		local heart = Shape.lathe(
			{ { 0, 1 }, { 3.6, 0.9 }, { 4.6, 0.4 }, { 4.4, -2 } },
			{ sides = 16, smooth = 1, colour = 0xFFD447 }
		)
		for n = 0, 5 do
			local a = n * math.pi / 3
			heart:Add(
				Shape.ball(Vector3.new(4.4, 0.7, 9), 1):Paint(0x57B857):Turn(0, math.deg(a), 0),
				math.sin(a) * 8,
				0.1,
				math.cos(a) * 8
			)
		end
		return make.Craft.toon(heart, { unit = 7, line = 0.2, strokes = 0, shade = 0.16 })
	end,
	-- The cloth: 11 from its middle to its edge, on soft folds, 0.5 high.
	["toon/task_cloth"] = function(make)
		local Shape = make.Shape
		local cloth = Shape.lathe({ { 0, 0.5 }, { 5, 0.5 }, { 9.6, 0.5 }, { 11, 0.25 }, { 11.2, -3 } }, {
			sides = 32,
			colour = 0xFFF6E8,
			wave = function(a)
				return 1 + 0.03 * math.sin(a * 9)
			end,
		})
		for _, line in { -7.5, -2.5, 2.5, 7.5 } do
			cloth:Split(function(x, y)
				return if y > 0 then 1.2 - math.abs(x - line) else -1
			end, 0xF0596B)
		end
		cloth:Split(function(x, y, z)
			return if y > 0 then x * x + z * z - 97 else -1
		end, 0xF0596B)
		return make.Craft.toon(cloth, { unit = 8, line = 0.2, strokes = 0, shade = 0.12, shine = false })
	end,
	-- An ant with a bandit's mask and empty jaws, 3 long, looks to +z; what it carries lies 2.2 high on its back.
	["toon/task_bandit"] = function(make)
		local Shape = make.Shape
		local ant = Shape.ball(Vector3.new(1.3, 1.1, 1.6), 1):Paint(0x7A3B4E):Move(0, 0.95, -0.95)
		ant:Add(Shape.ball(Vector3.new(0.9, 0.8, 0.9), 1):Paint(0x7A3B4E), 0, 0.9, 0.15)
		local head = Shape.ball(Vector3.new(1.5, 1.35, 1.3), 1):Paint(0x9A4B5E)
		head:Split(function(_, y)
			return 0.3 - math.abs(y - 0.14)
		end, Ink.INK)
		ant:Add(head, 0, 1.25, 1.15)
		for _, side in { -1, 1 } do
			ant:Add(
				Shape.tube(
					{ { side * 0.3, 1.8, 1.2 }, { side * 0.7, 2.6, 1.7 } },
					0.1,
					{ sides = 3, smooth = 1, cap = "flat", colour = Ink.INK }
				)
			)
			for n = -1, 1 do
				ant:Add(
					Shape.tube(
						{ { side * 0.3, 0.9, n * 0.4 }, { side * 1.3, 0, n * 0.8 } },
						0.12,
						{ sides = 3, smooth = 1, cap = "flat", colour = Ink.INK }
					)
				)
			end
		end
		local pieces =
			make.Craft.toon(ant, { unit = 1.6, line = 0.09, strokes = 0, shine = false, shade = 0.2 })
		for _, side in { -1, 1 } do
			pieces[1].shape:Add(Ink.disc(Shape, 0.5, 0.42, 0xFFFFFF, 7), side * 0.34, 1.4, 1.84)
			pieces[1].shape:Add(Ink.disc(Shape, 0.2, 0.26, Ink.INK, 6), side * 0.3, 1.38, 1.9)
		end
		return pieces
	end,
	-- A hand cart heaped with cushions, 8 long, 6 wide, its two eyes for a rope at -4.4 and +4.4, 1.6 high.
	["toon/task_cart"] = function(make)
		local Shape = make.Shape
		local cart = Shape.box(Vector3.new(5, 2, 7.6), { round = 0.5, steps = 1, colour = 0xC98A4B })
			:Move(0, 2.4, 0)
		cart:Add(
			Shape.box(Vector3.new(5.6, 0.6, 8.2), { round = 0.25, steps = 1, colour = 0x8A5530 }),
			0,
			3.4,
			0
		)
		for _, side in { -1, 1 } do
			for _, z in { -2.1, 2.1 } do
				cart:Add(
					Shape.lathe({
						{ 0, 0.45 },
						{ 0.5, 0.5 },
						{ 0.6, 0.25 },
						{ 1.5, 0.3 },
						{ 1.55, -0.2 },
						{ 0, -0.2 },
					}, { sides = 12, colour = 0xE4572E }):Turn(0, 0, -90 * side),
					side * 2.7,
					1.55,
					z
				)
			end
			cart:Add(
				Shape.lathe({ { 0.35, 0 }, { 0.6, 0.15 }, { 0.35, 0.3 } }, { sides = 8, colour = 0xFFD447 })
					:Turn(90, 0, 0),
				0,
				1.9,
				side * 4
			)
		end
		local soft = {
			{ 0xFF9FD0, -0.9, 4.4, 1.9, 8 },
			{ 0x3FB4FF, 0.9, 4.5, -0.6, -12 },
			{ 0xFFF1D6, -0.5, 4.4, -2.4, 20 },
			{ 0xFFD447, 0.2, 5.9, 0.6, 34 },
		}
		for _, one in soft do
			cart:Add(
				Shape.ball(Vector3.new(3.8, 1.9, 3), 1, 3):Paint(one[1]):Turn(6, one[5], 5),
				one[2],
				one[3],
				one[4]
			)
		end
		return make.Craft.toon(cart, { unit = 6, line = 0.2, strokes = 0, shade = 0.2 })
	end,
	-- Half a walnut, 4 long, 3 wide, floats with the water at 0; whoever is in it stands 0.3 deep.
	["toon/task_boat"] = function(make)
		local Shape = make.Shape
		local boat = Shape.lathe({
			{ 0, -0.9 },
			{ 0.9, -0.7 },
			{ 1.5, 0.2 },
			{ 1.6, 0.75 },
			{ 1.35, 0.8 },
			{ 1.2, 0.2 },
			{ 0, -0.3 },
		}, {
			sides = 14,
			smooth = 1,
			colour = 0xB9733B,
			wave = function(a)
				return 1 + 0.035 * math.sin(a * 7)
			end,
		})
		boat:Split(function(x, y, z)
			return if y > -0.4 then 1.28 - math.sqrt(x * x + z * z) else -1
		end, 0xF2D3A2)
		return make.Craft.toon(
			boat:Scale(0.94, 1, 1.25),
			{ unit = 3, line = 0.13, strokes = 0, shade = 0.22 }
		)
	end,
}
