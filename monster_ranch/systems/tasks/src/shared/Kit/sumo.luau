-- The pan, the pancake in it, a berry on it, and the spatula that stands beside it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

local IRON, GOLD, CRUST = 0x4A4468, 0xFFD27A, 0xC97B35

return {
	-- 37 from the middle to the rim, handle to +z. The pancake lies in it.
	["toon/task_pan"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local pan = Shape.lathe({
				{ 0, 0.1 },
				{ 34.5, 0.1 },
				{ 36.2, 1.6 },
				{ 37.4, 1.5 },
				{ 36.2, -1.5 },
			}, { sides = 36, colour = IRON })
			pan:Add(
				Shape.slab(
					{ { -3, 0 }, { -3.4, 34 }, { -1.5, 37 }, { 1.5, 37 }, { 3.4, 34 }, { 3, 0 } },
					2.4,
					{ round = 0.7, steps = 1, colour = 0xFF6B6B }
				):Turn(90, 0, 0),
				0,
				0.9,
				36
			)
			pan:Add(Shape.ball(Vector3.new(3, 1, 3), 1, 2):Paint(Ink.CREAM), 0, 2, 68)
			return make.Craft.toon(pan, { unit = 14, line = 0.3, strokes = 0, shade = 0.2, shine = false })
		end,
	},
	-- 30 from the middle to its edge, a good stud high, butter melting in the middle.
	["toon/task_pancake"] = function(make)
		local Shape = make.Shape
		local cake = Shape.lathe({ { 0, 0.8 }, { 26.5, 0.8 }, { 29, 0.55 }, { 30, 0 }, { 29.4, -0.6 } }, {
			sides = 40,
			smooth = 1,
			colour = GOLD,
			wave = function(a)
				return 1 + 0.012 * math.sin(a * 5) + 0.01 * math.sin(a * 9 + 1)
			end,
		})
		cake:Split(function(x, y, z)
			local r = math.sqrt(x * x + z * z)
			return if y > 0.1 then r - 25.6 - math.sin(math.atan2(x, z) * 7) * 0.8 else 1
		end, CRUST)
		-- syrup that has run apart
		cake:Split(function(x, y, z)
			local a, r = math.atan2(x, z), math.sqrt(x * x + z * z)
			return if y > 0.5 then 8.5 + 3 * math.sin(a * 5) + 1.4 * math.sin(a * 3 + 1) - r else -1
		end, 0xE39A3B)
		cake:Add(
			Shape.box(Vector3.new(6, 0.8, 6), { round = 0.3, steps = 1, colour = 0xFFF3A6 }):Turn(0, 20, 0),
			0,
			0.9,
			0
		)
		return make.Craft.toon(cake, { unit = 12, line = 0.24, strokes = 0, shade = 0.12, shine = false })
	end,
	-- 8 across, standing on the pancake.
	["toon/task_berry"] = function(make)
		local Shape = make.Shape
		local berry = Shape.ball(Vector3.new(8, 7.4, 8), 2):Paint(0x6A7BFF):Move(0, 3.3, 0)
		for i = 0, 4 do
			local a = i / 5 * 2 * math.pi
			berry:Add(
				Shape.lathe({ { 0, 1.8 }, { 0.8, 0 } }, { sides = 5, colour = 0x3D46B8 }),
				math.sin(a) * 1.4,
				6.7,
				math.cos(a) * 1.4
			)
		end
		return make.Craft.toon(berry, { unit = 6, line = 0.18, strokes = 0, shade = 0.24 })
	end,
	-- 44 high, stuck into the ground with its handle down: one sees it from far away.
	["toon/task_spatula"] = function(make)
		local Shape = make.Shape
		local blade = Shape.slab(
			{ { -7, 0 }, { -8, 15 }, { -6.5, 17 }, { 6.5, 17 }, { 8, 15 }, { 7, 0 }, { 3, -3 }, { -3, -3 } },
			1.4,
			{ round = 0.4, steps = 1, colour = 0xDDE3F4 }
		):Move(0, 27, 0)
		for _, x in { -4, 0, 4 } do
			blade:Add(
				Shape.box(Vector3.new(1.5, 9, 1.7), { round = 0.5, steps = 1, colour = IRON }),
				x,
				36,
				0
			)
		end
		blade:Add(
			Shape.tube({ { 0, 25, 0 }, { 0.5, 17, 0 }, { 0, 10, 0 } }, 0.8, { sides = 7, colour = 0xDDE3F4 })
		)
		blade:Add(Shape.tube({ { 0, 11, 0 }, { 0, -2, 0 } }, 1.7, { sides = 8, colour = 0xFF6B6B }))
		-- the pancake it has just turned hangs over its edge
		blade:Add(
			Shape.lathe(
				{ { 0, 1 }, { 8.4, 0.8 }, { 9.2, 0 }, { 8.4, -0.8 }, { 0, -1 } },
				{ sides = 16, smooth = 1, colour = GOLD }
			):Turn(14, 0, -9),
			0.5,
			45,
			0
		)
		return make.Craft.toon(blade, { unit = 9, line = 0.24, strokes = 0, shade = 0.18 })
	end,
}
