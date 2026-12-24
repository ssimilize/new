-- Round the hat thief: the little man who has no hat any more, a stand for four hats, and the spoon it looks into.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

local SKIN, SHIRT, WOOD, TIN = 0xFFC79E, 0x5C8DF0, 0x9A6B3E, 0xD5E1F2

return {
	-- 6.6 high without a hat, front +z, both arms in the air. His head ends at y = 6.2; one hair stands on it.
	["toon/task_bald"] = function(make)
		local Shape = make.Shape
		local man = Shape.lathe({
			{ 0, 4 },
			{ 1.2, 3.8 },
			{ 1.9, 2.5 },
			{ 1.9, 1.4 },
			{ 1.2, 0.7 },
			{ 0, 0.6 },
		}, { sides = 10, smooth = 1, colour = SHIRT })
		man:Split(function(_, y)
			return 1.5 - y
		end, 0x7A4B9B)
		for _, side in { -1, 1 } do
			man:Add(Shape.ball(Vector3.new(1.3, 0.9, 1.9), 1):Paint(Ink.INK), side * 0.8, 0.45, 0.25)
			man:Add(
				Shape.tube(
					{ { side * 1.5, 3.2, 0 }, { side * 2.6, 4.2, 0.2 }, { side * 2.5, 5.8, 0.3 } },
					0.36,
					{ sides = 6, smooth = 2, cap = "round", colour = SHIRT }
				)
			)
			man:Add(Shape.ball(Vector3.new(1.1, 1.2, 1), 1):Paint(SKIN), side * 2.5, 6.2, 0.35)
		end
		local head = Shape.ball(Vector3.new(3.1, 2.7, 2.8), 2):Paint(SKIN):Move(0, 4.85, 0)
		for _, side in { -1, 1 } do
			head:Add(Ink.eye(Shape, 0.75, { points = 10 }), side * 0.62, 5.1, 1.4)
			head:Add(
				Shape.tube(
					{ { side * 0.35, 5.85, 1.24 }, { side * 1.05, 5.62, 1.22 } },
					0.1,
					{ sides = 4, colour = Ink.INK }
				)
			)
		end
		head:Add(Shape.ball(Vector3.new(0.8, 0.75, 0.7), 1):Paint(0xFF8E8E), 0, 4.6, 1.5)
		head:Add(Ink.disc(Shape, 0.8, 0.62, 0x7C2A3C, 10), 0, 3.98, 1.24)
		head:Add(
			Shape.tube(
				{ { 0, 6.1, 0 }, { 0.12, 6.7, 0 }, { 0.5, 6.95, 0 }, { 0.62, 6.6, 0 } },
				0.09,
				{ sides = 4, smooth = 2, colour = Ink.INK }
			)
		)
		man:Add(head)
		return make.Craft.toon(man, { unit = 5, line = 0.16, strokes = 0, shade = 0.2 })
	end,

	-- 11 high; arms end at (3.4, 6.2, 0), (-3.4, 7.6, 0), (0, 9, 2.6) and its top at y = 11: there hang hats.
	["toon/task_hatstand"] = function(make)
		local Shape = make.Shape
		local stand = Shape.tube({ { 0, 0, 0 }, { 0.3, 4, 0 }, { -0.2, 8, 0 }, { 0, 11, 0 } }, function(u)
			return 0.62 - 0.28 * u
		end, { sides = 7, smooth = 2, cap = "round", colour = WOOD })
		for _, to in { { 3.4, 6.2, 0 }, { -3.4, 7.6, 0 }, { 0, 9, 2.6 } } do
			stand:Add(Shape.tube({
				{ 0, to[2] - 1.6, 0 },
				{ to[1] * 0.7, to[2] - 1.3, to[3] * 0.7 },
				{ to[1], to[2], to[3] },
			}, 0.3, { sides = 6, smooth = 2, cap = "round", colour = WOOD }))
		end
		for i = 0, 2 do
			local a = i * math.pi * 2 / 3
			stand:Add(Shape.tube({
				{ 0, 1.4, 0 },
				{ math.cos(a) * 1.8, 0.9, math.sin(a) * 1.8 },
				{ math.cos(a) * 2.6, 0, math.sin(a) * 2.6 },
			}, 0.34, { sides = 5, smooth = 2, colour = WOOD }))
		end
		return make.Craft.toon(stand, { unit = 6, line = 0.17, strokes = 0, shade = 0.22 })
	end,

	-- A soup spoon stuck in the ground, 9 high; the bowl looks to +z: somebody's mirror.
	["toon/task_spoon"] = function(make)
		local Shape = make.Shape
		local spoon = Shape.tube(
			{ { 0, -0.4, 0 }, { 0.1, 2, -0.15 }, { 0, 4, 0 } },
			0.42,
			{ sides = 7, smooth = 2, colour = TIN }
		)
		spoon:Add(Shape.ball(Vector3.new(4.6, 6, 1), 2):Paint(TIN), 0, 6.4, -0.1)
		spoon:Add(Ink.disc(Shape, 3.7, 5, 0xF4FAFF, 16), 0, 6.4, 0.46)
		spoon:Add(Ink.disc(Shape, 0.6, 2.6, 0xFFFFFF, 10):Turn(0, 0, -24), -0.9, 7.1, 0.52)
		return make.Craft.toon(spoon, { unit = 5, line = 0.17, strokes = 0, shade = 0.16 })
	end,
}
