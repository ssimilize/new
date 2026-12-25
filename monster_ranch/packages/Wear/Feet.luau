--!native
--[[
	Feet: off her monster and on again, and down from a hill on what she wears on her back (design/wild/HERO.md 7). Rows of Poses like
	all others; when and where is core/client/Hero/Feet, the way up is a flight of Hero/Ride.

		Feet.OFF[size + 1] = { long, left, right }     seconds; { from, row } in shares of them, for the side she gets off at
		Feet.ON[size + 1] = { long, high, way | rows }     a leap: how high over the straight line in her studs; way = like those of
		                                               Rides.UP, rows = { [row of Rides.UP] = true }: one of these
		Feet.GLIDE[by] = { still, turn?, dive, hangs }       by = "wings" "cape" "umbrella" "leaf"; hangs = upright below it, she swings
]]

return function(Poses: any): any
	local sin, cos, abs = math.sin, math.cos, math.abs
	local function v(x: number, y: number?, z: number?): Vector3
		return Vector3.new(x, y or 0, z or 0)
	end
	local ROWS, P = Poses.ROWS, Poses.Acts.P
	local HALF, OPEN, FOLDED = ROWS.run.wings, ROWS.cheer.wings, ROWS.stand.wings
	local BACK = { up = -4, sweep = 30, bend = -4, beat = 8, pace = 5, flat = 0.6 }
	local GRIP, FIST = 0.72, v(1, 1, 1)

	local function row(name: string, p: any): any
		local out = P(p)
		out.ground = p.ground == true
		out.high = p.high or 0
		ROWS[name] = out
		return out
	end
	local function both(name: string, p: any)
		row(name .. "right", p)
		ROWS[name .. "left"] = Poses.mirror(name .. "right")
	end

	-- ─── Off ─────────────────────────────────────────────────────────────────────────────

	-- From a kitten: on all fours in the grass, small, and up she comes.
	row("offkitten", {
		S = v(78, 0, 16),
		E = 22,
		H = v(98, 0, 16),
		K = -128,
		A = 30,
		w = -34,
		n = 34,
		tilt = -20,
		hand = 0.1,
		quick = 26,
		ground = true,
		wings = FOLDED,
		face = "happy",
	})
	-- From a horse: both hands in the fur, the leg goes over its back in a high arc ..
	both("offswing", {
		ls = v(64, 0, 16),
		le = v(16),
		rs = v(50, 0, -6),
		re = v(12),
		lh = v(-30, 0, -78),
		lk = -10,
		la = -34,
		rh = v(4, 0, 10),
		rk = -6,
		ra = -20,
		w = v(-16, 0, 14),
		n = v(20, 0, -8),
		tilt = -16,
		hand = GRIP,
		quick = 24,
		wings = HALF,
		face = "happy",
	})
	-- .. and down, one hand still up there.
	both("offdrop", {
		ls = v(148, 0, -16),
		le = v(8),
		rs = v(16, 0, 74),
		re = v(12, 0, 10),
		H = v(16, 0, 9),
		K = -22,
		A = -26,
		w = v(4, 0, -6),
		n = v(-12, 0, 4),
		hand = 0.1,
		quick = 20,
		wings = OPEN,
		face = "joy",
	})
	-- From a house: on her seat, feet first, over ear and shoulder.
	row("offslide", {
		S = v(150, 0, 44),
		E = v(14, 0, 8),
		lh = v(84, 0, -14),
		rh = v(94, 0, 12),
		lk = -10,
		rk = -22,
		A = -8,
		w = 16,
		n = -6,
		high = -1.3,
		hand = 0,
		quick = 20,
		wings = OPEN,
		face = "joy",
		move = function(t, add)
			add("leftshoulder", 9 * sin(t * 15), 0, 7 * sin(t * 11))
			add("rightshoulder", 9 * sin(t * 13 + 1), 0, 7 * sin(t * 12))
			add("lefthip", 7 * sin(t * 9))
			add("righthip", -7 * sin(t * 9))
			add("neck", 3 * sin(t * 12))
		end,
	})

	-- ─── On ──────────────────────────────────────────────────────────────────────────────

	-- Head first into the fur of a kitten that grows larger and larger.
	row("ondive", {
		S = v(166, 0, 12),
		E = 8,
		H = v(-16, 0, 12),
		K = -26,
		A = -32,
		w = 10,
		n = 30,
		tilt = -64,
		hand = 0,
		quick = 24,
		wings = BACK,
		face = "joy",
	})
	-- Over the horse's back as over a gym horse: hands down, legs apart.
	row("onvault", {
		S = v(46, 0, 14),
		E = 6,
		lh = v(66, 0, -58),
		rh = v(66, 0, 58),
		K = -18,
		A = -30,
		w = -18,
		n = 24,
		tilt = -18,
		hand = 0.05,
		quick = 22,
		wings = OPEN,
		face = "joy",
	})

	-- ─── Down from a hill ────────────────────────────────────────────────────────────────

	-- The step into nothing: arms wide, one knee up, her chin first.
	row("browleap", {
		S = v(16, 0, 116),
		E = v(6, 0, 6),
		lh = v(62, 0, -6),
		rh = v(-34, 0, 8),
		lk = -76,
		rk = -14,
		A = -28,
		w = 12,
		n = 12,
		tilt = -14,
		hand = 0,
		quick = 18,
		wings = HALF,
		face = "joy",
	})
	-- On the wind with nothing open: everything flutters.
	row("skydive", {
		S = v(26, 0, 104),
		E = v(64),
		H = v(-10, 0, 30),
		K = -62,
		A = -20,
		w = 18,
		n = 40,
		tilt = -78,
		hand = 0,
		quick = 13,
		wings = { up = 26, sweep = 26, bend = 14, beat = 12, pace = 21, flat = 0.4 },
		face = "shout",
		move = function(t, add)
			for i, joint in
				{ "leftshoulder", "rightshoulder", "leftelbow", "rightelbow", "leftknee", "rightknee" }
			do
				add(joint, 5 * sin(t * (21 + i) + i * 1.7), 0, 3 * sin(t * (17 + i) + i))
			end
			add("roll", 4 * sin(t * 2.6))
		end,
	})
	-- Faster than the wind: arms at her sides, wings shut, chin out.
	local function dive(name: string, more: any?)
		local p = {
			S = v(-14, 0, 14),
			E = 6,
			H = v(-4, 0, 3),
			K = -4,
			A = -40,
			w = 4,
			n = 40,
			tilt = -104,
			hand = 0.2,
			quick = 14,
			wings = { up = -30, sweep = 52, bend = -10, beat = 1, pace = 16, flat = 1 },
			face = "effort",
			move = function(t, add)
				add("waist", 1.5 * sin(t * 27))
				add("neck", 1.5 * sin(t * 31))
			end,
		}
		for key, value in more or {} do
			p[key] = value
		end
		row(name, p)
	end
	dive("glidedive")
	-- Once around her own length: arms crossed on her chest, everything shut.
	dive("glidebarrel", {
		S = v(58, 0, -26),
		E = v(112),
		tilt = -84,
		n = 30,
		quick = 26,
		face = "joy",
	})

	-- Wings: she lies on the air and hardly moves; the wings do.
	row("glidewings", {
		S = v(-26, 0, 52),
		E = v(8, 0, 6),
		lh = v(-8, 0, -5),
		rh = v(-14, 0, 6),
		lk = -6,
		rk = -20,
		A = -40,
		w = 14,
		n = 44,
		tilt = -66,
		hand = 0.05,
		quick = 9,
		wings = { up = 15, sweep = -8, bend = 9, beat = 5, pace = 2.2, flat = 0 },
		face = "joy",
		move = function(t, add)
			add("high", 0.16 * sin(t * 2.2))
			add("waist", 2.4 * sin(t * 2.2 - 0.6))
			add("righthip", 5 * sin(t * 1.7))
			add("lefthip", -5 * sin(t * 1.7))
			add("leftshoulder", 0, 0, -5 * sin(t * 2.2 - 0.4))
			add("rightshoulder", 0, 0, 5 * sin(t * 2.2 - 0.4))
		end,
	})
	-- In a bend, or up on warm air: she beats them.
	row("glidebeat", {
		S = v(4, 0, 70),
		E = v(20, 0, 6),
		lh = v(14, 0, -7),
		rh = v(2, 0, 7),
		lk = -30,
		rk = -14,
		A = -34,
		w = 8,
		n = 36,
		tilt = -44,
		hand = 0.05,
		quick = 13,
		wings = { up = 10, sweep = -6, bend = 6, beat = 34, pace = 9, flat = 0 },
		face = "joy",
		move = function(t, add)
			add("high", -0.22 * sin(t * 9))
			add("leftshoulder", 0, 0, -9 * sin(t * 9))
			add("rightshoulder", 0, 0, 9 * sin(t * 9))
			add("lefthip", 7 * sin(t * 4.5))
			add("righthip", -7 * sin(t * 4.5))
		end,
	})
	-- A cape: a corner in each fist, arms and legs as wide as they go, like a flying squirrel.
	row("glidecape", {
		S = v(6, 0, 108),
		E = v(10, 0, 4),
		H = v(-10, 0, 36),
		K = -14,
		A = -30,
		w = 15,
		n = 40,
		tilt = -70,
		hand = 1,
		quick = 11,
		wings = HALF,
		face = "joy",
		move = function(t, add)
			local b = sin(t * 13)
			add("leftshoulder", 2.5 * b, 0, -2 * b)
			add("rightshoulder", -2.5 * b, 0, -2 * b)
			add("lefthip", 0, 0, 3 * sin(t * 3.1))
			add("righthip", 0, 0, -3 * sin(t * 3.1))
			add("high", 0.1 * sin(t * 2.6))
		end,
	})
	-- An umbrella: one arm straight up, the rest of her hangs from it, very ladylike and a little too fast.
	row("glideumbrella", {
		rs = v(174, 0, 4),
		re = 6,
		ls = v(24, 0, -52),
		le = v(30, 0, -14),
		lw = v(0, 0, 30),
		lh = v(30, 0, -5),
		rh = v(8, 0, 5),
		lk = -58,
		rk = -24,
		A = -34,
		w = v(-3, 0, -5),
		n = v(-6, 0, 7),
		hand = { 0.1, FIST },
		quick = 11,
		wings = HALF,
		face = "happy",
		move = function(t, add)
			add("lefthip", 8 * sin(t * 2.1))
			add("righthip", 8 * sin(t * 2.1 - 1))
			add("leftshoulder", 0, 0, -7 * sin(t * 1.7))
		end,
	})
	-- A leaf as wide as she is long, its stalk in both fists: she runs in the air because it helps.
	row("glideleaf", {
		S = v(172, 0, -10),
		E = 14,
		lh = v(46, 0, -6),
		rh = v(-10, 0, 6),
		lk = -66,
		rk = -40,
		A = -22,
		w = -2,
		n = -8,
		hand = FIST,
		quick = 12,
		wings = HALF,
		face = "joy",
		move = function(t, add)
			local a = sin(t * 5.2)
			add("lefthip", 26 * a)
			add("righthip", -26 * a)
			add("leftknee", -16 * cos(t * 5.2))
			add("rightknee", 16 * cos(t * 5.2))
			add("high", 0.08 * abs(a))
		end,
	})

	local Feet = {}
	Feet.OFF = {
		{ long = 0.42, right = { { 0, "offkitten" } } },
		{ long = 0.62, right = { { 0, "offswingright" }, { 0.46, "offdropright" } } },
		{ long = 1.05, right = { { 0, "offslide" }, { 0.86, "offdropright" } } },
	}
	for _, off in Feet.OFF do
		local left = {}
		for i, key in off.right do
			left[i] = { key[1], (string.gsub(key[2], "right$", "left")) }
		end
		off.left = left
	end
	-- By herself, from the ground: only what has a push in it. To sit in the air is for whoever is thrown.
	local LEAPS = { popstar = true, poptuck = true, poptwirl = true }
	Feet.ON = {
		{ long = 0.46, high = 1.9, way = { row = "ondive" } },
		{ long = 0.52, high = 2.2, way = { row = "onvault" } },
		{ long = 0.85, high = 3.4, rows = LEAPS },
		{ long = 1.25, high = 6, rows = LEAPS },
	}
	Feet.GLIDE = {
		wings = { still = "glidewings", turn = "glidebeat", dive = "glidedive" },
		cape = { still = "glidecape", dive = "glidedive" },
		umbrella = { still = "glideumbrella", dive = "skydive", hangs = true },
		leaf = { still = "glideleaf", dive = "skydive", hangs = true },
	}
	return Feet
end
