-- The pudding as wide as a pond: its bowl with the spoon, three sweets that roll, a hole in the skin and the crack that comes before it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

local CHINA, BAND, SKIN, INSIDE = 0xFFF6E8, 0x5CB8F0, 0xE8A65C, 0xFFE2A0
local WIDE, TOP = 34, 1.2

return {
	-- 38 from the middle to the rim; the skin lies 1.2 high. It goes 5 down into the ground, for no meadow is flat.
	["toon/task_pudding"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local bowl = Shape.lathe({
				{ WIDE - 0.4, 0.6 },
				{ WIDE + 0.6, 2.4 },
				{ WIDE + 2.2, 3 },
				{ WIDE + 4, 2.2 },
				{ WIDE + 3.4, -1 },
				{ WIDE + 1, -5 },
			}, { sides = 40, smooth = 1, colour = CHINA })
			bowl:Split(function(_, y)
				return if y < 0.9 and y > -1.6 then 1 else -1
			end, BAND)
			local skin = Shape.lathe({ { 0, TOP }, { WIDE - 3, TOP }, { WIDE, TOP - 0.3 }, { WIDE, 0 } }, {
				sides = 40,
				colour = SKIN,
				wave = function(a)
					return 1 + 0.006 * math.sin(a * 7)
				end,
			})
			skin:Split(function(x, y, z)
				local a, r = math.atan2(x, z), math.sqrt(x * x + z * z)
				return if y > 0.5 then r - 29.5 - 1.3 * math.sin(a * 6) - 0.8 * math.sin(a * 11 + 1) else -1
			end, 0xC97F3C)
			bowl:Add(skin)
			-- folds of the skin, long and thin
			for i = 0, 5 do
				local a = i * 1.05 + 0.3
				local r = 13 + (i % 3) * 5
				bowl:Add(Shape.tube({
					{ math.sin(a) * r, TOP, math.cos(a) * r },
					{ math.sin(a + 0.16) * (r + 1), TOP + 0.12, math.cos(a + 0.16) * (r + 1) },
					{ math.sin(a + 0.34) * r, TOP, math.cos(a + 0.34) * r },
				}, 0.3, { sides = 4, smooth = 2, colour = 0xF6C37E }))
			end
			return make.Craft.toon(bowl, { unit = 14, line = 0.3, strokes = 0, shade = 0.16, shine = false })
		end,
	},
	-- 40 high, its bowl in the pudding, leaning outwards to +z.
	["toon/task_ladle"] = function(make)
		local Shape = make.Shape
		local spoon = Shape.tube(
			{ { 0, -3, 0 }, { 0, 12, 1.5 }, { 0, 28, 5 }, { 0, 38, 9 } },
			1.25,
			{ sides = 7, smooth = 2, cap = "round", colour = 0xDDE3F4 }
		)
		spoon:Add(Shape.ball(Vector3.new(5.5, 7, 2.6), 1):Paint(0xFF6B6B):Turn(24, 0, 0), 0, 38, 9)
		return make.Craft.toon(spoon, { unit = 9, line = 0.24, strokes = 0, shade = 0.2 })
	end,
	-- 6.4 across, its middle at 0: it rolls.
	["toon/task_cherry"] = function(make)
		local Shape = make.Shape
		local cherry = Shape.ball(Vector3.new(6.4, 6.2, 6.4), 2):Paint(0xF23B57)
		cherry:Add(
			Shape.tube(
				{ { 0, 2.8, 0 }, { 0.3, 4.6, 0 }, { 1.4, 6.2, 0 } },
				0.28,
				{ sides = 5, smooth = 2, colour = 0x4F9A3F }
			)
		)
		cherry:Add(Ink.disc(Shape, 1.3, 0.8, 0xFFD5DC, 8), -1.2, 1.4, 2.75)
		return make.Craft.toon(cherry, { unit = 5, line = 0.18, strokes = 0, shade = 0.26 })
	end,
	["toon/task_marsh"] = function(make)
		local Shape = make.Shape
		local marsh = Shape.lathe(
			{ { 0, 2.9 }, { 2.4, 2.8 }, { 3.2, 1.9 }, { 3.2, -1.9 }, { 2.4, -2.8 }, { 0, -2.9 } },
			{ sides = 14, smooth = 1, colour = 0xFFF4F7 }
		)
		marsh:Split(function(_, y)
			return 0.7 - math.abs(y)
		end, 0xFFA9C6)
		return make.Craft.toon(marsh, { unit = 5, line = 0.18, strokes = 0, shade = 0.16 })
	end,
	["toon/task_nut"] = function(make)
		local Shape = make.Shape
		local nut = Shape.ball(Vector3.new(6.2, 6.4, 6.2), 2):Paint(0xA9683A)
		nut:Split(function(x, y, z)
			return y - 1.5 - 0.35 * math.sin(math.atan2(x, z) * 8)
		end, 0xE8C48C)
		nut:Add(Shape.lathe({ { 0, 1.1 }, { 0.6, 0 } }, { sides = 6, colour = 0xE8C48C }), 0, 3.05, 0)
		return make.Craft.toon(nut, { unit = 5, line = 0.18, strokes = 0, shade = 0.26 })
	end,
	-- 8.4 across, lies on the skin.
	["toon/task_dip"] = function(make)
		local Shape = make.Shape
		local hole = Shape.lathe({ { 0, 0.08 }, { 3.4, 0.08 }, { 3.7, 0.34 }, { 4.5, 0.3 }, { 4.9, 0 } }, {
			sides = 18,
			colour = SKIN,
			wave = function(a)
				return 1 + 0.07 * math.sin(a * 5) + 0.05 * math.sin(a * 8 + 1)
			end,
		})
		hole:Split(function(x, y, z)
			return if y < 0.2 then 3.6 - math.sqrt(x * x + z * z) else -1
		end, INSIDE)
		return make.Craft.toon(hole, { unit = 6, line = 0.16, strokes = 0, shade = 0.08, shine = false })
	end,
	-- 10 across: seven lightnings from one point.
	["toon/task_crack"] = function(make)
		local Shape = make.Shape
		local crack = Shape.new()
		for i = 0, 6 do
			local a = i * 0.9 + 0.2 * math.sin(i * 3)
			local far = 4 + (i % 3) * 0.6
			local function at(r: number, off: number): { number }
				return { math.sin(a + off) * r, 0.06, math.cos(a + off) * r }
			end
			crack:Add(
				Shape.tube(
					{ at(0.2, 0), at(far * 0.35, 0.28), at(far * 0.65, -0.12), at(far, 0.1) },
					function(u)
						return 0.34 - 0.26 * u
					end,
					{ sides = 3, smooth = 1, cap = "flat", colour = 0x7A4520 }
				)
			)
		end
		return make.Craft.toon(crack, { unit = 6, line = 0, strokes = 0, shade = 0, shine = false })
	end,
}
