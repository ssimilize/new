-- A bed for somebody as big as a house.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

return {
	-- 26 wide, 34 long, its head at -z; one lies on it at a height of 6.
	["toon/task_bed"] = function(make)
		local Shape = make.Shape
		local wood, cloth = 0xC98A4E, 0x8E7BFF
		local bed = Shape.box(Vector3.new(26, 3, 34), { colour = wood }):Move(0, 3, 0)
		local function board(z: number, high: number)
			bed:Add(
				Shape.slab({
					{ -13.6, 0 },
					{ -13.6, high * 0.7 },
					{ -7, high },
					{ 7, high },
					{ 13.6, high * 0.7 },
					{ 13.6, 0 },
				}, 2, { round = 0.6, steps = 1, colour = wood }),
				0,
				0,
				z
			)
			for _, side in { -1, 1 } do
				bed:Add(Shape.ball(3.4, 1):Paint(Ink.GOLD), side * 13.4, high * 0.7 + 1.4, z)
			end
		end
		board(-17, 17)
		board(17, 8)
		bed:Add(Shape.box(Vector3.new(24, 2.4, 31), { colour = Ink.CREAM }), 0, 5, 0)
		bed:Add(Shape.ball(Vector3.new(19, 5, 9), 1, 3):Paint(0xFFFFFF), 0, 7, -11)
		-- the blanket, turned back
		local blanket = Shape.box(Vector3.new(25.4, 1.4, 14), { colour = cloth })
		blanket:Split(function(x, _, z)
			return math.sin(x * 0.8) * math.sin(z * 0.8) - 0.55
		end, 0xFFE066)
		bed:Add(blanket, 0, 6.4, 9)
		bed:Add(
			Shape.tube(
				{ { -12.7, 7, 2 }, { 0, 7.2, 2 }, { 12.7, 7, 2 } },
				1.3,
				{ sides = 6, smooth = 1, colour = Ink.CREAM }
			)
		)
		return make.Craft.toon(bed, { unit = 7, line = 0.3, strokes = 1, shade = 0.22 })
	end,

	-- The blanket when somebody lies under it: a hill of cloth, 26 wide.
	["toon/task_blanket"] = function(make)
		local Shape = make.Shape
		local cloth = Shape.ball(Vector3.new(27, 17, 19), 2, 2.6):Paint(0x8E7BFF)
		cloth:Split(function(x, y, z)
			return math.sin(x * 0.7) * math.sin(z * 0.7 + y * 0.4) - 0.55
		end, 0xFFE066)
		cloth:Flat(0)
		return make.Craft.toon(cloth, { unit = 7, line = 0.3, strokes = 0, shade = 0.22 })
	end,
}
