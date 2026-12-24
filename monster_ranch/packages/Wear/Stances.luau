--!native
--[[
	Stances: poses to be looked at. Held as long as one likes, for a picture, for the plaza, for the mirror: every one of them
	is a line one reads from far away, and none stands quite still. Rows of Poses like all others.

		Stances.LIST = { name }       all of them
		Stances.WITH = { hand = name, friend = name }      poses no player collects: they come with a thing or a companion
]]

return function(Poses: any, P: (any) -> any): any
	local sin, abs, max = math.sin, math.abs, math.max
	local function v(x: number, y: number?, z: number?): Vector3
		return Vector3.new(x, y or 0, z or 0)
	end
	local ROWS = Poses.ROWS
	local HALF, OPEN = ROWS.run.wings, ROWS.cheer.wings
	local FIST, FLAT = v(1, 1, 1), 0
	local ONE = v(0.1, 1, 0.8) -- two fingers up

	local function row(p: any, more: any): any
		local out = P(p)
		for key, value in more do
			out[key] = value
		end
		return out
	end
	local function alive(much: number, pace: number?): (number, any) -> ()
		local w = pace or 2.1
		return function(t, add)
			local b = sin(t * w) * much
			add("waist", 0.9 * b, 1.4 * much * sin(t * w * 0.45))
			add("neck", -1.1 * b, -1.8 * much * sin(t * w * 0.45 + 0.6), much * sin(t * w * 0.33))
			add("leftshoulder", 0, 0, -1.4 * b)
			add("rightshoulder", 0, 0, 1.4 * b)
		end
	end

	-- Her arms are a heart, and she leans into it.
	ROWS.heart = row({
		S = v(150, 0, 44),
		E = v(62, 0, -44),
		W = v(-24),
		lh = v(8, 0, -4),
		rh = v(-4, -14, 9),
		rk = -34,
		ra = -34,
		w = v(2, 0, 9),
		n = v(6, 0, 8),
		hand = 0.6,
		wings = OPEN,
		face = "love",
		quick = 20,
	}, {
		move = function(t, add)
			local b = sin(t * 2 * math.pi) -- a beat of the music
			add("waist", 0, 0, 2.4 * b)
			add("neck", 0, 0, -3.4 * b)
			add("leftshoulder", 3 * abs(b))
			add("rightshoulder", 3 * abs(b))
		end,
	})
	-- Down from the sky on one knee and one fist.
	ROWS.heroland = row({
		rs = v(44, 0, 10),
		re = v(4),
		ls = v(-52, 0, -46),
		le = v(6),
		lh = v(96, 0, -14),
		lk = v(-122),
		la = v(26),
		rh = v(2, 0, 34),
		rk = v(-118),
		ra = v(-24),
		w = -40,
		n = v(34, 0, 0),
		wings = OPEN,
		face = "power",
		quick = 26,
		before = 0.1,
	}, { hand = { v(0.2, 0.2, 0), FIST }, move = alive(1) })
	-- Into the wind, one arm to where it goes.
	ROWS.onward = row({
		rs = v(118, 0, 10),
		re = v(4),
		ls = v(-14, 0, -64),
		le = v(24, 0, 86),
		lh = v(58, 0, -6),
		lk = v(-62),
		la = v(4),
		rh = v(-26, 0, 6),
		rk = v(-6),
		ra = v(30),
		w = v(-6, 14, 0),
		n = v(12, -10, 0),
		wings = OPEN,
		face = "proud",
		quick = 20,
	}, { hand = { FIST, ONE }, move = alive(1.2) })
	-- Two arms full of nothing at all.
	ROWS.flex = row({
		S = v(8, 0, 88),
		E = v(0, 0, 104),
		H = v(4, 0, 13),
		w = 5,
		n = v(4, 24, 0),
		hand = 1,
		wings = OPEN,
		face = "smug",
		quick = 26,
		before = 0.12,
	}, {
		move = function(t, add)
			local up = max(0, sin(t * 2 * math.pi)) ^ 3
			add("leftelbow", 0, 0, -10 * up)
			add("rightelbow", 0, 0, 10 * up)
			add("waist", 2.4 * up)
			add("high", 0)
		end,
	})
	-- A bow of light that nobody else sees.
	ROWS.archer = row({
		ls = v(84, 0, -78),
		le = v(4),
		rs = v(74, 0, 64),
		re = v(108, 0, -34),
		lh = v(16, 0, -16),
		rh = v(-10, 0, 14),
		w = v(2, -16, 0),
		n = v(2, 52, 0),
		wings = OPEN,
		face = "angry",
		quick = 22,
	}, { hand = { FIST, v(0.6, 0.6, 0.6) }, move = alive(0.8) })
	-- A kick that is still thinking about it.
	ROWS.kick = row({
		rh = v(96, 0, 22),
		rk = v(-8),
		ra = v(24),
		lh = v(-8, 0, -4),
		lk = v(-12),
		la = v(14),
		S = v(30, 0, 40),
		E = v(80, 0, -20),
		w = v(18, 0, -8),
		n = v(-8, 0, 4),
		wings = OPEN,
		face = "angry",
		quick = 30,
		before = 0.16,
		hand = 1,
	}, {
		move = function(t, add)
			add("righthip", 3 * sin(t * 3))
			add("waist", 1.4 * sin(t * 3 + 1), 0, 2 * sin(t * 1.7))
		end,
	})
	-- On her belly in the grass, chin in her hands, feet in the air.
	ROWS.belly = row({
		S = v(122, 0, -2),
		E = v(112, 0, -14),
		w = 22,
		n = 48,
		H = v(-2, 0, 5),
		K = -72,
		A = 26,
		tilt = -78,
		ground = false,
		high = -1.42,
		face = "smile",
		quick = 14,
	}, {
		move = function(t, add)
			local s = sin(t * math.pi)
			add("rightknee", -24 * s)
			add("leftknee", 24 * s)
			add("neck", 0, 0, 5 * sin(t * math.pi * 0.5))
		end,
	})
	-- The world is better the other way round.
	ROWS.headstand = row({
		S = v(128, 0, 46),
		E = v(58, 0, -20),
		W = v(-46),
		lh = v(38, 0, -8),
		lk = v(-66),
		rh = v(-6, 0, 8),
		rk = v(-6),
		A = v(-24),
		w = 2,
		n = 0,
		tilt = 178,
		ground = false,
		high = 1.42,
		face = "joy",
		quick = 15,
	}, {
		hand = FLAT,
		move = function(t, add)
			local s = sin(t * 1.9)
			add("lefthip", 8 * s, 0, 3 * s)
			add("righthip", -7 * s, 0, 4 * sin(t * 1.3))
			add("tilt", 2.2 * sin(t * 2.3))
		end,
	})
	-- Too beautiful. The back of a hand on her forehead, one foot leaves the ground.
	ROWS.swoon = row({
		rs = v(146, 0, 40),
		re = v(76, 0, -52),
		ls = v(-30, 0, -44),
		le = v(12),
		rh = v(26, 0, 4),
		rk = v(-70),
		ra = v(-30),
		lh = v(6, 0, -2),
		w = v(26, 10, 0),
		n = v(16, 12, 10),
		face = "blink",
		quick = 14,
		hand = 0.3,
	}, { move = alive(1.6, 1.6) })
	ROWS.salute = row({
		rs = v(142, 0, 32),
		re = v(40, 0, -30),
		ls = v(-8, 0, -5),
		le = v(0),
		H = v(0, 0, 1),
		w = 7,
		n = v(4, 0, -5),
		face = "proud",
		quick = 34,
	}, { hand = { FIST, FLAT }, move = alive(0.6) })
	-- On tiptoe past somebody who sleeps.
	ROWS.sneak = row({
		S = v(62, 0, 12),
		E = v(96, 0, -8),
		W = v(-70),
		rh = v(66, 0, 4),
		rk = v(-84),
		ra = v(-34),
		lh = v(18, 0, -2),
		lk = v(-46),
		la = v(-8),
		w = -20,
		n = v(16, -22, 0),
		face = "oops",
		quick = 20,
	}, {
		hand = 0.3,
		move = function(t, add)
			add("rightankle", 10 * sin(t * 6))
			add("waist", 0, 2 * sin(t * 2.2), 2 * sin(t * 1.5))
			add("neck", 0, 14 * sin(t * 1.1))
		end,
	})
	-- Hush: a finger where a word was.
	ROWS.hush = row({
		rs = v(98, 0, -26),
		re = v(48, 0, 10),
		ls = v(-14, 0, -64),
		le = v(24, 0, 86),
		lh = v(-2, 0, -3),
		rh = v(14, -18, 8),
		rk = v(-18),
		w = v(-4, -6, 5),
		n = v(-3, 8, 9),
		face = "wink",
		quick = 20,
	}, { hand = { FIST, ONE }, move = alive(1) })
	-- A hand behind each ear of an ear she has not: what was that?
	ROWS.peek = row({
		S = v(154, 0, 54),
		E = v(44, 0, -43),
		w = v(-12, 0, -14),
		n = v(6, 0, -14),
		lh = v(4, 0, -12),
		rh = v(-2, 0, 22),
		rk = v(-6),
		ra = v(-14),
		face = "surprised",
		quick = 24,
		hand = 0,
	}, { move = alive(1.4) })
	-- She sits on air, one leg over the other, as if there were a throne.
	ROWS.throne = row({
		rs = v(30, 0, 34),
		re = v(84, 0, -36),
		ls = v(72, 0, -13),
		le = v(95, 0, 36),
		lh = v(84, 0, -6),
		lk = v(-86),
		rh = v(98, -16, -10),
		rk = v(-70),
		ra = v(-10),
		w = 9,
		n = v(-2, 14, 8),
		ground = false,
		high = 0.35,
		tilt = 4,
		wings = OPEN,
		face = "smug",
		quick = 14,
	}, {
		hand = { FIST, 0.5 },
		move = function(t, add)
			add("high", 0.12 * sin(t * 1.7))
			add("rightknee", 9 * sin(t * 3.4))
			add("neck", 0, 3 * sin(t * 0.8), 2 * sin(t * 1.1))
		end,
	})
	-- A leap in a picture book: everything goes up at once.
	ROWS.leap = row({
		S = v(150, 0, 40),
		E = v(14),
		lh = v(20, 0, -26),
		lk = v(-96),
		rh = v(10, 0, 26),
		rk = v(-104),
		A = -30,
		w = 14,
		n = 10,
		ground = false,
		high = 1.5,
		wings = OPEN,
		face = "joy",
		quick = 22,
		before = 0.14,
	}, {
		hand = 0.5,
		move = function(t, add)
			add("high", 0.22 * sin(t * 2.4))
			add("tilt", 4 * sin(t * 1.9))
			add("leftshoulder", 0, 0, -5 * sin(t * 2.4))
			add("rightshoulder", 0, 0, 5 * sin(t * 2.4))
		end,
	})
	-- Curled up like a cat in the sun.
	ROWS.nap = row({
		S = v(104, 0, -22),
		E = v(96, 0, -30),
		H = v(84, 0, 4),
		K = -104,
		w = -22,
		n = v(-14, 0, 6),
		ground = false,
		high = -1.25,
		wings = HALF,
		face = "calm",
		quick = 9,
	}, {
		roll = 82,
		hand = 0.6,
		move = function(t, add)
			local b = sin(t * 1.4)
			add("waist", 2.4 * b)
			add("neck", 2 * sin(t * 1.4 - 0.6))
		end,
	})

	-- With something in her hand: far out beside her, so that her face stays free, and a hand on her hip.
	ROWS.showoff = row({
		rs = v(60, 0, 100),
		re = v(40),
		rw = v(0, -40, 0),
		ls = v(-14, 0, -62),
		le = v(24, 0, 86),
		w = v(3, 8, 6),
		n = v(2, -14, -8),
		H = v(0, 0, 8),
		hand = 1,
		wings = HALF,
		face = "smirk",
		quick = 18,
	}, {
		move = function(t, add)
			local b = sin(t * 2.1)
			add("waist", b, 2 * sin(t * 1.05))
			add("neck", -b, 0, 2 * sin(t * 1.3))
			add("rightwrist", 0, 0, 7 * sin(t * 2.6))
		end,
	})
	-- With a companion: a hand for it to rest on, and only eyes for each other.
	ROWS.buddy = row({
		ls = v(110, 0, -56),
		le = v(20),
		rs = v(-14, 0, 60),
		re = v(24, 0, -86),
		w = v(-3, 6, -6),
		n = v(10, 20, 8),
		rk = -26,
		ra = -20,
		hand = 0.15,
		wings = HALF,
		face = "joy",
		quick = 18,
	}, {
		move = function(t, add)
			local b = sin(t * 2.1)
			add("waist", b, 0, 1.4 * sin(t * 1.05))
			add("neck", -b, 3 * sin(t * 0.8), 3 * sin(t * 1.6))
			add("leftwrist", 0, 0, 8 * sin(t * 3.2))
		end,
	})

	return {
		-- For a picture, when she has what they need: a thing in her hand, a companion.
		WITH = { hand = "showoff", friend = "buddy" },
		LIST = {
			"showoff",
			"buddy",
			"heart",
			"heroland",
			"onward",
			"flex",
			"archer",
			"kick",
			"belly",
			"headstand",
			"swoon",
			"salute",
			"sneak",
			"hush",
			"peek",
			"throne",
			"leap",
			"nap",
		},
	}
end
