-- The tower of Foil Fair is a high striker: a striped mast with the heads of its weights, a puck with a face that races the
-- flyer, and at the very top a bell that has waited for this all day.
local Tin = require(script.Parent.Parent.Tin)

local GOLD = 0xFFC12E -- deeper than on small things: big gold in shadow turns brown

-- Heads of pets as foil balloons, 24 across, their middle at the origin: weights on the mast, cabins of the big wheel.
local OUTLINES = {
	cat = {
		{ 9, 9 },
		{ 10.5, 14 },
		{ 5, 11.4 },
		{ 0, 11.6 },
		{ -5, 11.4 },
		{ -10.5, 14 },
		{ -9, 9 },
		{ -12, 1 },
		{ -9, -7 },
		{ 0, -10 },
		{ 9, -7 },
		{ 12, 1 },
	},
	bear = {
		{ 8, 8.5 },
		{ 12.5, 10 },
		{ 11.5, 14 },
		{ 7, 14 },
		{ 5, 10.6 },
		{ 0, 11.6 },
		{ -5, 10.6 },
		{ -7, 14 },
		{ -11.5, 14 },
		{ -12.5, 10 },
		{ -8, 8.5 },
		{ -12, 0 },
		{ -8, -8 },
		{ 0, -10.4 },
		{ 8, -8 },
		{ 12, 0 },
	},
	bunny = {
		{ 4.4, 9.6 },
		{ 8.4, 16 },
		{ 7.6, 23 },
		{ 3.6, 22.5 },
		{ 1.2, 14 },
		{ 0, 10.6 },
		{ -1.2, 14 },
		{ -3.6, 22.5 },
		{ -7.6, 23 },
		{ -8.4, 16 },
		{ -4.4, 9.6 },
		{ -11, 2 },
		{ -9.4, -6.6 },
		{ 0, -10 },
		{ 9.4, -6.6 },
		{ 11, 2 },
	},
}
local function head(make, kind: string, colour, muzzle, face)
	local Shape = make.Shape
	local body =
		Shape.slab(Shape.Outline.smooth(OUTLINES[kind], 2), 0.6, { puff = 5.8, rings = 3, colour = colour })
	body:Split(function(x, y, z)
		return if z < 0 then -5 else 1 - (x / 5.6) ^ 2 - ((y + 4.4) / 4.2) ^ 2
	end, muzzle)
	body:Add(Shape.ball(Vector3.new(3, 2.2, 1.8), 1):Soft(180):Paint(Tin.INK), 0, -1.4, body:Front(0, -1.4))
	local pieces = Tin.sheen(make, body)
	make.Craft.Faces.put(pieces[1].shape, face)
	return pieces
end

return {
	["foil/head_cat"] = function(make)
		return head(make, "cat", Tin.ORANGE, 0xFFF1DC, {
			y = 3,
			apart = 0.74,
			size = 6.4,
			sides = 12,
			lid = 0.24,
			mouth = "smile",
			wide = 0.8,
			drop = 1.05,
			iris = 0x35B7C9,
		})
	end,
	["foil/head_bear"] = function(make)
		return head(make, "bear", Tin.SKY, 0xE9FBFF, {
			y = 3,
			apart = 0.74,
			size = 6,
			sides = 12,
			mouth = "laugh",
			wide = 1,
			drop = 1,
			iris = 0x7A4BE0,
		})
	end,
	["foil/head_bunny"] = function(make)
		return head(make, "bunny", Tin.PINK, 0xFFE4F3, {
			y = 3,
			apart = 0.72,
			size = 6.4,
			sides = 12,
			mouth = "o",
			wide = 0.5,
			drop = 1.05,
			iris = 0x3F6BE8,
		})
	end,

	-- 100 studs of the mast. Its two stripes wind up by a third of a turn, so the pieces go on in each other.
	["foil/mast"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local mast = Shape.lathe({ { 15, 0 }, { 15, 33 }, { 15, 67 }, { 15, 100 } }, {
				sides = 18,
				colour = GOLD,
				open = true,
			})
			mast:Split(function(x, y, z)
				return math.sin((math.atan2(z, x) / (2 * math.pi) - y / 300) * 3 * 2 * math.pi)
			end, Tin.CREAM)
			-- One fat ring of balloon where the pieces meet.
			mast:Add(
				Shape.tube(
					Tin.ring(20, function()
						return 16.5
					end),
					4.4,
					{ closed = true, sides = 7, colour = Tin.BLUE }
				):Turn(90, 0, 0),
				0,
				2,
				0
			)
			local lamps = {}
			for i = 0, 5 do
				local t = (i + 0.5) / 6
				local a = (t / 3 + 0.25) * 2 * math.pi
				table.insert(lamps, { math.cos(a) * 15.6, t * 100, math.sin(a) * 15.6 })
			end
			return Tin.with(make, Tin.sheen(make, mast), nil, Tin.lamps(Shape, lamps, 3.4, { Tin.WARM }))
		end,
	},

	-- The puck: a fat round one who is always a little faster than the flyer. 36 across, rides on the mast, front +z.
	["foil/puck"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local puck = Shape.lathe({
				{ 0, -14 },
				{ 9, -13 },
				{ 16, -8 },
				{ 18, 0 },
				{ 16, 8 },
				{ 9, 13.5 },
				{ 0, 14.5 },
			}, { sides = 20, smooth = 1, colour = Tin.PINK }):Scale(1, 1, 0.8)
			for side = -1, 1, 2 do
				-- Both arms up, and a cape of two tails.
				puck:Add(
					Shape.tube({ { side * 15, 0, 0 }, { side * 22, 6, 1 }, { side * 23, 16, 2 } }, function(t)
						return 3.2 + 0.7 * t
					end, { sides = 7, smooth = 1, colour = Tin.PINK, soft = 180 }):Minor()
				)
				puck:Add(
					Shape.slab(
						Shape.Outline.leaf(13, 34, 7),
						0.4,
						{ puff = 1.6, rings = 1, colour = Tin.CREAM }
					)
						:Turn(-18, 0, side * 14),
					side * 7,
					-13,
					-14
				)
			end
			puck:Add(
				Shape.slab(Shape.Outline.star(5, 8, 4.4, 0.6), 0.5, { puff = 2.2, rings = 1, colour = GOLD }),
				0,
				19,
				0
			)
			return make.Craft.foil(puck, {
				unit = 30,
				fine = 0.34,
				wrinkles = 14,
				gloss = 2,
				seed = 5,
				grain = 2.4,
				sky = 0xFFEAF6,
				deep = 0x7A2A9C,
				face = {
					cute = true,
					cell = 0.75,
					sides = 16,
					y = 2.4,
					size = 9,
					apart = 0.7,
					mouth = "laugh",
					wide = 1.1,
					drop = 0.8,
					iris = 0x3F6BE8,
					cheeks = 0xFFA6D0,
					skin = Tin.PINK,
					look = { 0, 0.5 },
				},
			})
		end,
	},

	-- The bell, 74 across, hangs from the origin. It sees the flyer coming.
	["foil/bell"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local bell = Shape.lathe({
				{ 0, -4 },
				{ 9, -5 },
				{ 19, -13 },
				{ 23, -32 },
				{ 28, -47 },
				{ 37, -57 },
				{ 37, -61 },
				{ 33, -61 },
				{ 24, -48 },
				{ 0, -40 },
			}, { sides = 24, smooth = 1, colour = GOLD })
			bell:Paint(0xFF9340, function(_, y, _, _, ny)
				return ny < -0.2 and y > -56
			end)
			bell:Split(function(_, y)
				return 2.2 - math.abs(y + 51)
			end, Tin.CREAM)
			bell:Add(
				Shape.tube(
					Tin.ring(12, function()
						return 6
					end),
					2.2,
					{ closed = true, sides = 6, colour = Tin.SILVER }
				),
				0,
				1,
				0
			)
			bell:Add(Shape.ball(15, 3):Paint(Tin.PINK), 0, -62, 0)
			bell:Add(Shape.tube({ { 0, -40, 0 }, { 0, -58, 0 } }, 2.4, { sides = 6, colour = Tin.SILVER }))
			local lamps = {}
			for i = 0, 11 do
				local a = i / 12 * 2 * math.pi
				lamps[i + 1] = { math.cos(a) * 37, -59, math.sin(a) * 37 }
			end
			local pieces = make.Craft.foil(bell, {
				unit = 60,
				fine = 0.45,
				wrinkles = 0,
				seam = false,
				gloss = 2,
				seed = 7,
				grain = 3,
				sky = 0xFFFBEA,
				deep = 0x8A4A1E,
				face = {
					cute = true,
					cell = 0.7,
					y = -25,
					size = 16,
					apart = 0.66,
					mouth = "laugh",
					wide = 1.1,
					drop = 0.8,
					iris = 0x3F6BE8,
					cheeks = 0xFF8FA0,
					skin = GOLD,
					look = { 0, -0.6 },
				},
			})
			return Tin.with(make, pieces, nil, Tin.lamps(Shape, lamps, 4, { Tin.WARM }))
		end,
	},

	-- What the hammer hits: a stage of drums with a red cushion, 110 across, its top at 24.
	["foil/foot"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local foot = Shape.new()
			for i, row in { { 54, 0, Tin.BLUE }, { 42, 9, Tin.PINK }, { 30, 17, Tin.SILVER } } do
				foot:Add(
					Shape.lathe(
						{ { 0, 0 }, { row[1] - 2, 0 }, { row[1], 4 }, { row[1] - 2, 8 }, { 0, 8 } },
						{ sides = 24, smooth = 1, colour = row[3] }
					),
					0,
					row[2],
					0
				)
				foot:Split(function(x, y, z)
					return if y > row[2] + 1
							and y < row[2] + 7
							and i < 3
						then math.sin(math.atan2(z, x) * 12)
						else -1
				end, if i == 1 then GOLD else Tin.SILVER)
			end
			-- The hammer, bigger than a bus, leans on it.
			local hammer = Shape.lathe({
				{ 0, 14 },
				{ 11, 13 },
				{ 12.5, 9 },
				{ 11, 6 },
				{ 11, -6 },
				{ 12.5, -9 },
				{ 11, -13 },
				{ 0, -14 },
			}, { sides = 14, smooth = 1, colour = Tin.RED }):Turn(0, 0, 90)
			hammer:Split(function(x)
				return 4 - math.abs(x)
			end, GOLD)
			hammer:Add(
				Shape.tube(
					{ { 0, 0, 0 }, { 0, -30, 0 }, { 0, -56, 0 } },
					2.6,
					{ sides = 7, colour = Tin.SILVER }
				)
			)
			foot:Add(hammer:Turn(26, 0, -14), 24, 62, 36)
			local lamps = {}
			for i = 0, 17 do
				local a = i / 18 * 2 * math.pi
				lamps[i + 1] = { math.cos(a) * 54, 4, math.sin(a) * 54 }
			end
			return Tin.with(
				make,
				Tin.skin(make, foot, { unit = 40, gloss = 0 }),
				nil,
				Tin.lamps(Shape, lamps, 3.4, { Tin.WARM })
			)
		end,
	},
}
