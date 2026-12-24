-- What was lost under the dog of Toon Meadows in a week (rows with `lost`, shared/Things): one sees it when he gets up (shared/Dog).
-- And his legs and his belly, which one sees only then. Everything stands at 0 with its front to +z.
local Dog = require(script.Parent.Parent.Dog)

local WHEAT, HONEY = 0xFFDD94, 0xF2B75E

local function toon(make, shape: any, unit: number, line: number, shine: boolean?): any
	return make.Craft.toon(
		shape,
		{ unit = unit, line = line, strokes = 0, shine = shine or false, shade = 0.24 }
	)
end

return {
	["toon/hound_belly"] = {
		landmark = true,
		make = function(make)
			return { make.Craft.piece(Dog.belly(make.Shape, 72, 5), "SmoothPlastic") }
		end,
	},
	-- One leg, from the ankle (0) up into his belly: 84 long, thicker where he begins.
	["toon/hound_leg"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local leg = Shape.lathe({
				{ 0, -6 },
				{ 13, -5 },
				{ 15, 4 },
				{ 14, 18 },
				{ 17, 36 },
				{ 23, 56 },
				{ 25, 74 },
				{ 0, 84 },
			}, { sides = 14, smooth = 1, soft = 180, colour = WHEAT })
			leg:Paint(function(_, y)
				return Shape.Colour.mix(HONEY, WHEAT, math.clamp(y / 40, 0, 1))
			end)
			return toon(make, leg, 60, 1)
		end,
	},
	-- As long as a street: 96, two knuckles at each end, a bite out of the middle where he always holds it.
	["toon/lost_bone"] = function(make)
		local Shape = make.Shape
		local bone = Shape.tube(
			{ { -36, 9, 0 }, { -14, 8, 0 }, { 0, 7.4, 0 }, { 14, 8, 0 }, { 36, 9, 0 } },
			function(t)
				return 6.4 + 2.4 * (2 * t - 1) ^ 2
			end,
			{ sides = 12, smooth = 2, colour = 0xFFF4DC, soft = 180 }
		)
		for _, x in { -1, 1 } do
			for _, z in { -1, 1 } do
				bone:Add(Shape.ball(Vector3.new(21, 18, 19), 3):Soft(180), x * 37.5, 9, z * 8)
			end
		end
		bone:Paint(function(x, y)
			local worn = math.clamp(1 - math.abs(x) / 11, 0, 1)
			local c = Shape.Colour.mix(0xE9CF9F, 0xFFF6E2, math.clamp(y / 11, 0, 1))
			return Shape.Colour.mix(c, 0xE3B984, worn * 0.8)
		end)
		return toon(make, bone, 40, 0.8, true)
	end,
	-- A bowler of somebody with taste, 12 across. The dent is from the dog.
	["toon/lost_hat"] = function(make)
		local Shape = make.Shape
		local hat = Shape.lathe({
			{ 0, 0.5 },
			{ 3.6, 0.5 },
			{ 5.9, 1.1 },
			{ 6, 1.5 },
			{ 3.7, 1.1 },
			{ 3.6, 3.6 },
			{ 2.9, 5.7 },
			{ 1.4, 6.6 },
			{ 0, 6.7 },
		}, { sides = 20, smooth = 1, soft = 70, colour = 0x5A4B8C })
		hat:Warp(function(x, y, z)
			local dent = math.clamp(1 - ((x - 1.6) ^ 2 + (z - 1) ^ 2) / 5, 0, 1)
			return x, if y > 3 then y - 2.2 * dent else y, z
		end)
		hat:Paint(function(x, y, z)
			local out = math.sqrt(x * x + z * z)
			return if y > 1.25 and y < 2.6 and out < 4 then 0xFF6FA5 else 0x5A4B8C
		end)
		return toon(make, hat:Turn(-7, 0, 5):Move(0, 0.4, 0), 8, 0.18, true)
	end,
	-- A rubber boot, 13 high, just one of course.
	["toon/lost_boot"] = function(make)
		local Shape = make.Shape
		local boot = Shape.tube({
			{ 0, 13, -2 },
			{ 0, 8.5, -2.1 },
			{ 0, 4.4, -1.8 },
			{ 0, 2.6, 1 },
			{ 0, 2.3, 4.6 },
			{ 0, 2.1, 6.4 },
		}, function(t)
			return if t < 0.5 then 3 - 0.8 * t else 2.6 - 0.5 * math.max(0, t - 0.8) * 5
		end, { sides = 14, smooth = 2, soft = 180, colour = 0xFFC93C })
		boot:Add(
			Shape.lathe(
				{ { 2.4, -0.7 }, { 3.4, -0.6 }, { 3.4, 0.6 }, { 2.4, 0.7 } },
				{ sides = 14, colour = 0xFF7A45, soft = 70 }
			),
			0,
			13,
			-2
		)
		boot:Add(
			Shape.box(Vector3.new(5.4, 0.9, 11.4), { round = 0.4, steps = 1, colour = 0xFF7A45 }),
			0,
			0.45,
			1.6
		)
		return toon(make, boot, 10, 0.2, true)
	end,
	-- The key somebody winds the mill up with, 16 long, flat in the grass.
	["toon/lost_key"] = function(make)
		local Shape = make.Shape
		local GOLD = 0xFFC83A
		local key = Shape.tube(
			{ { -1, 1, 0 }, { 11, 1, 0 } },
			0.85,
			{ sides = 10, soft = 180, colour = GOLD }
		)
		local ring = {}
		for i = 0, 18 do
			local a = i / 18 * 2 * math.pi
			ring[i + 1] = { -4.2 + 3.1 * math.cos(a) * (1 + 0.12 * math.cos(3 * a)), 1, 3.1 * math.sin(a) }
		end
		key:Add(Shape.tube(ring, 0.95, { sides = 9, smooth = 1, soft = 180, colour = GOLD }))
		key:Add(Shape.box(Vector3.new(1.3, 1.3, 3.4), { round = 0.3, steps = 1, colour = GOLD }), 10.2, 1, 2)
		key:Add(Shape.box(Vector3.new(1.3, 1.3, 2.4), { round = 0.3, steps = 1, colour = GOLD }), 7.6, 1, 1.6)
		return toon(make, key, 8, 0.16, true)
	end,
}
