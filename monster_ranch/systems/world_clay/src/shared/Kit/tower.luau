-- The tower: a totem of pots as big as town halls, each 100 high, each somebody: a grump, one who laughs, one who sleeps. Their
-- faces are carved into the clay (Craft.Faces.carve), because one flies past them and looks up at them. Origin in the middle of
-- the foot. They are told apart by their outline: arms on the hips, arms in the air, a nightcap.
local Clay = require(script.Parent.Parent.Clay)

local RED, OCHRE, CREAM, TEAL = Clay.RED, Clay.OCHRE, Clay.CREAM, Clay.TEAL
local BLUSH = 0xF58F86

-- A closed rope of clay around the pot at height y.
local function rope(Shape: any, r: number, y: number, thick: number, colour: number, seed: number): any
	local points = {}
	for i = 1, 24 do
		local a = i / 24 * 2 * math.pi
		points[i] = { math.cos(a) * r, y + 0.7 * math.sin(a * 3 + seed), math.sin(a) * r }
	end
	return Shape.tube(points, function(t)
		return thick * (1 + 0.07 * math.sin(t * 14 + seed))
	end, { closed = true, sides = 5, smooth = 0, colour = colour, soft = 180 })
end

-- An arm rolled with the flat of the hand, a round mitten at its end. palm, thumb = where they lie from the end of the arm, and
-- how far the hand leans. Minor: it throws no shade on the pot like a wall.
local function arm(Shape: any, side: number, points: any, r: number, colour: number, hand: any): any
	local list = {}
	for i, p in points do
		list[i] = { p[1] * side, p[2], p[3] or 0 }
	end
	local out = Shape.tube(list, function(t)
		return r * (1.2 - 0.32 * t)
	end, { sides = 8, smooth = 2, colour = colour, soft = 180 })
	local last = list[#list]
	local function put(size: Vector3, at: any, lean: number, fine: number)
		out:Add(
			Shape.ball(size * r, fine):Paint(colour):Turn(0, 0, side * lean),
			last[1] + side * at[1] * r,
			last[2] + at[2] * r,
			last[3] + (at[3] or 0) * r
		)
	end
	put(Vector3.new(3.1, 3.8, 2.3), hand.palm, hand.lean, 3)
	put(Vector3.new(1.5, 2.7, 1.6), hand.thumb, hand.lean + hand.spread, 2)
	return out:Minor()
end

local function pot(o: any)
	return {
		landmark = true,
		make = function(make: any)
			local Shape = make.Shape
			local body = Shape.lathe(o.profile, {
				sides = 26,
				smooth = 1,
				colour = o.colours[1],
				wave = function(a, t)
					return 1 + 0.016 * math.sin(a * 2 + o.seed + t * 3)
				end,
			})
			-- One band of glaze, its edge drawn by hand.
			body:Split(function(x, y, z)
				local a = math.atan2(z, x)
				return 6 - math.abs(y - o.band - 1.6 * math.sin(a * 3 + o.seed))
			end, o.colours[2])
			body:Add(rope(Shape, o.rim[1], o.rim[2], o.rim[3], o.colours[3], o.seed))
			body:Add(rope(Shape, o.foot, 4, 5, o.colours[2], o.seed + 2))
			o.more(Shape, body)
			return make.Craft.clay(body, {
				unit = 70,
				dents = 0,
				print = 0.13,
				where = function(x, y)
					return y > 26 and y < 84 and math.abs(x) < 34 -- not on the ropes and the arms
				end,
				fine = 0.6,
				lumps = 0.008,
				streaks = 0,
				seed = o.seed,
				face = o.face,
			})
		end,
	}
end

local SLEEPER = {
	{ 0, 3 },
	{ 27, 3 },
	{ 36, 8 },
	{ 43, 18 },
	{ 46, 32 },
	{ 44, 47 },
	{ 38, 62 },
	{ 32, 75 },
	{ 29, 86 },
	{ 30, 95 },
	{ 0, 97 },
}

return {
	-- He was first here, and he does not like what was put on his head.
	["clay/pot_grump"] = pot({
		seed = 1,
		colours = { RED, OCHRE, CREAM },
		profile = {
			{ 0, 3 },
			{ 31, 3 },
			{ 38, 9 },
			{ 40.5, 17 },
			{ 42, 27 },
			{ 42, 40 },
			{ 42, 58 },
			{ 40, 74 },
			{ 36, 86 },
			{ 33, 94 },
			{ 0, 97 },
		},
		band = 17,
		rim = { 34, 94, 6.5 },
		foot = 32,
		face = {
			cute = true,
			cell = 0.56,
			y = 62,
			size = 25,
			lid = 0.26,
			angle = -0.7,
			mouth = "grump",
			wide = 0.9,
			drop = 0.98,
			brow = 20,
			brows = 0.7,
			thick = 0.24,
			hair = 0x7A2B22,
			iris = OCHRE,
			cheeks = 0xF0806A,
			skin = RED,
			nose = { colour = 0xC4553A, wide = 0.42, tall = 0.34, deep = 0.42, y = 0.5 },
			look = { 0, 0.12 },
		},
		more = function(Shape, body)
			for _, side in { -1, 1 } do
				-- Hands on his hips.
				body:Add(
					arm(
						Shape,
						side,
						{ { 38, 52, 2 }, { 52, 48, 4 }, { 57, 36, 8 }, { 45, 25, 14 } },
						6.2,
						RED,
						{ palm = { -0.6, -0.3, 0.3 }, thumb = { -0.2, 1.5, 0.9 }, lean = 62, spread = -70 }
					)
				)
			end
		end,
	}),
	-- She finds everything funny, above all him.
	["clay/pot_grin"] = pot({
		seed = 2,
		colours = { 0x3AA39C, CREAM, RED },
		profile = {
			{ 0, 3 },
			{ 25, 3 },
			{ 31, 9 },
			{ 33.5, 16 },
			{ 36, 26 },
			{ 38, 38 },
			{ 39, 54 },
			{ 38, 68 },
			{ 34, 81 },
			{ 30, 90 },
			{ 0, 96 },
		},
		band = 16,
		rim = { 31, 94, 5.5 },
		foot = 27,
		face = {
			cute = true,
			cell = 0.56,
			y = 64,
			size = 25,
			apart = 0.74,
			mouth = "laugh",
			wide = 1.1,
			drop = 0.86,
			teeth = 2,
			iris = RED,
			cheeks = BLUSH,
			skin = 0x3AA39C,
			look = { 0, -0.12 },
		},
		more = function(Shape, body)
			for _, side in { -1, 1 } do
				-- Hands in the air, and earrings.
				body:Add(
					arm(
						Shape,
						side,
						{ { 35, 44 }, { 49, 45, 2 }, { 58, 57, 4 }, { 58, 74, 8 } },
						6,
						0x3AA39C,
						{ palm = { 0, 0.9, 0 }, thumb = { -1.5, 0.5, 0.3 }, lean = -8, spread = 48 }
					)
				)
				body:Add(Shape.ball(Vector3.new(8, 10, 8), 2):Paint(OCHRE), side * 35.5, 77, 9)
			end
		end,
	}),
	-- He has been asleep since the kiln. His nightcap hangs down at his side. The two things below belong to him.
	["clay/pot_nap"] = pot({
		seed = 3,
		colours = { OCHRE, CREAM, TEAL },
		profile = SLEEPER,
		band = 17,
		rim = { 31, 92, 7.5 },
		foot = 29,
		face = {
			cute = true,
			cell = 0.56,
			y = 54,
			size = 25,
			lid = 1,
			mouth = "o",
			wide = 0.42,
			drop = 0.78,
			tongue = false,
			cheeks = BLUSH,
			skin = OCHRE,
		},
		more = function(Shape, body)
			local cap = Shape.tube(
				{ { 20, 92, 8 }, { 40, 92, 12 }, { 53, 78, 14 }, { 55, 58, 14 } },
				function(t)
					return 9.5 - 5.5 * t
				end,
				{ sides = 10, smooth = 3, colour = TEAL, soft = 180 }
			)
			body:Add(cap:Minor())
			body:Add(Shape.ball(14, 2, 2):Paint(CREAM), 55, 52, 14)
		end,
	}),
	-- What goes with him, in the same place: his snoring, as long as he sleeps ...
	["clay/nap_snore"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i, at in { { -47, 70, 17, 9 }, { -60, 86, 14, 13 }, { -74, 108, 10, 18 } } do
			local s = at[4] / 2
			out:Add(
				Clay.roll(
					Shape,
					{ { -s, s, 0 }, { s, s, 0 }, { -s, -s, 0 }, { s, -s, 0 } },
					at[4] * 0.13,
					if i == 2 then RED else CREAM,
					6
				):Turn(0, 0, 14 - i * 6),
				at[1],
				at[2],
				at[3]
			)
		end
		return Clay.craft(make, out, { unit = 40, dents = 0, print = 0.1, fine = 1, lumps = 0.01 })
	end,
	-- ... and when somebody flies by, his eyes pop out in front of the closed ones.
	["clay/nap_eyes"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.lathe(SLEEPER, { sides = 26, smooth = 1, colour = OCHRE })
			local size = 34
			local eyes = make.Craft.Faces
				.carve(body, {
					cute = true,
					y = 55,
					size = size,
					apart = 0.54,
					sink = 0.16,
					lid = 0,
					ring = 0.34,
					pupil = 0.6,
					mouth = false,
					iris = TEAL,
				})
				.finish(Shape.new())
			for _, side in { -1, 1 } do
				eyes:Add(
					Clay.roll(
						Shape,
						{ { side * 7, 79, 47 }, { side * 18, 84, 45 }, { side * 30, 79, 40 } },
						function(t)
							return 1.4 + 1.6 * math.sin(t * math.pi)
						end,
						0xA8641E,
						7
					)
				)
			end
			return { make.Craft.piece(eyes, "Plaster") }
		end,
	},
}
