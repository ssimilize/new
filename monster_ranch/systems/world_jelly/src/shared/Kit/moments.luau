-- What the six moments of Jelly Lagoon need: cow, octopus, whale calf, the pudding and its spoon. The large whale: whale.luau.
local Critter = require(script.Parent.Parent.Critter)
local Goo = require(script.Parent.Parent.Goo)

local function animal(kind: string)
	return {
		landmark = true,
		make = function(make)
			return Critter.make(make, kind)
		end,
	}
end

-- 92 across its foot, 64 tall, foot at -32: caramel, a cherry, and very soft nerves.
local function pudding(glad: boolean)
	return function(make)
		local Shape = make.Shape
		local skin = 0xFFD042
		local squash = if glad then 1.06 else 0.9
		local body = Shape.lathe({
			{ 0, -32 },
			{ 43, -32 },
			{ 46, -27 },
			{ 43.6, -16 },
			{ 41, -4 },
			{ 37.6, 8 },
			{ 34, 20 },
			{ 29, 27 },
			{ 0, 28 },
		}, {
			sides = 27,
			colour = skin,
			soft = 180,
			wave = function(a, t)
				return 1 + 0.03 * math.sin(a * 9) * math.sin(math.min(1, t * 1.3) * math.pi)
			end,
		})
		body:Scale(2 - squash, squash, 2 - squash)
		local pieces = Goo.deep(make, body, nil, {
			unit = 60,
			dusk = 0.74,
			seed = 2,
			glow = 0xFFA82E,
			face = {
				cute = true,
				cell = 1.2,
				sides = 12,
				y = 0,
				size = 19,
				apart = 0.86,
				mouth = if glad then "laugh" else "o",
				wide = if glad then 1.2 else 0.5,
				drop = 0.86,
				iris = 0x8A4A20,
				pupil = if glad then 0.74 else 0.5,
				cheeks = 0xFF7A5C,
				lid = 0.03,
				angle = if glad then 0 else -1,
				skin = skin,
			},
		})
		local hat = Shape.lathe(
			{ { 0, 33 }, { 24, 32 }, { 32, 27 }, { 34, 20 }, { 31, 17 }, { 0, 20 } },
			{ sides = 18, colour = Goo.CARAMEL, soft = 180 }
		)
		Goo.around(9, function(a, i)
			hat:Add(
				Shape.ball(Vector3.new(11, 13 + 6 * (i % 3), 6), 1)
					:Paint(Goo.CARAMEL)
					:Soft(180)
					:Turn(-14, 90 - math.deg(a), 0),
				math.cos(a) * 34.4,
				17 - 2 * (i % 3),
				math.sin(a) * 34.4
			)
		end, 0.3)
		hat:Soft(180)
		hat:Add(Shape.ball(15, 2):Paint(Goo.RED):Soft(180), 0, 39, 0)
		hat:Add(
			Shape.tube(
				{ { 0, 45, 0 }, { 2, 53, 0 }, { 9, 58, 0 } },
				0.9,
				{ sides = 5, smooth = 1, colour = 0x3FBF62 }
			)
		)
		local top = Critter.wet(make, hat, { unit = 50, glow = 0xFFB35E, gloss = 2 })
		pieces[1].shape:Add(top[1].shape:Scale(2 - squash, squash, 2 - squash))
		return pieces
	end
end

return {
	["jelly/cow"] = animal("cow"),
	["jelly/octo"] = animal("octopus"),
	["jelly/calf"] = animal("calf"),
	["jelly/pudding"] = { landmark = true, make = pudding(false) },
	["jelly/pudding_glad"] = { landmark = true, make = pudding(true) },
	-- Its spoon, 150 long: the bowl at 0, the handle goes along +y.
	["jelly/spoon"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local SILVER = 0xDDE6FF
			local spoon = Shape.lathe(
				{ { 0, -9 }, { 15, -7 }, { 23, 0 }, { 25, 5 }, { 23, 5 }, { 14, -3 }, { 0, -5 } },
				{ sides = 18, smooth = 1, colour = SILVER, soft = 120 }
			)
				:Scale(1, 1, 1.3)
				:Turn(90, 0, 0)
			spoon:Add(Shape.tube({ { 0, 27, 0 }, { 0, 48, 5 }, { 0, 96, 7 }, { 0, 132, 2 } }, function(t)
				return 3.4 + 2.6 * t * t
			end, { sides = 8, smooth = 2, cap = "round", colour = SILVER, flat = 0.6 }))
			local solid = Shape.new()
			spoon:Add(Shape.slab(Shape.Outline.heart(15, 8), 6, { colour = Goo.PINK }), 0, 138, 2)
			return Goo.glaze(make, spoon, solid, { unit = 40, gloss = 4, glow = 0xFFC4DE })
		end,
	},
}
