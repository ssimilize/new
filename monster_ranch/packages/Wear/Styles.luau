--!native
--[[
	Styles: other ways to stand, to go and to fly. Rows of Poses like all others; a look names them (look.motion), and wherever
	the game says "stand", "walk", "run" or "fly", she does it her way (core/client/Hero).

		Styles.OF.stand / .go / .fly = { { id, walk?, run? } }      what there is, in the order of the studio
		                                     go: a way to walk and one to run belong together

	Feet do not slide: `pace` is the speed at which the steps of a row are as long as the way.
]]

return function(Poses: any): any
	local sin, cos, abs, max, floor = math.sin, math.cos, math.abs, math.max, math.floor
	local function v(x: number, y: number?, z: number?): Vector3
		return Vector3.new(x, y or 0, z or 0)
	end
	local ROWS, with = Poses.ROWS, Poses.with
	local FOLDED, HALF, OPEN = ROWS.stand.wings, ROWS.run.wings, ROWS.cheer.wings

	local function breath(t: number, add: any, much: number?)
		local m = much or 1
		local b = sin(t * 2.1) * m
		add("waist", 0.9 * b, 1.6 * m * sin(t * 0.9))
		add("neck", -1.2 * b, -2.2 * m * sin(t * 0.9 + 0.6), 1.2 * m * sin(t * 0.7))
		add("leftshoulder", 1.5 * m * sin(t * 2.1 - 0.5), 0, -1.6 * b)
		add("rightshoulder", 1.5 * m * sin(t * 2.1 - 0.5), 0, 1.6 * b)
	end
	-- Both soles stay flat however deep the knees go.
	local function dip(add: any, much: number, left: number?, right: number?)
		local l, r = much * (left or 1), much * (right or 1)
		add("lefthip", l)
		add("leftknee", -2 * l)
		add("leftankle", l)
		add("righthip", r)
		add("rightknee", -2 * r)
		add("rightankle", r)
	end

	-- ─── Going: the way she walks when nobody hurries ────────────────────────────────

	ROWS.walk = {
		hand = 2,
		arm = { 2, 13 },
		elbow = 22,
		leg = { 0, 3 },
		waist = -2,
		neck = 5,
		quick = 20,
		pace = 5,
		wings = FOLDED,
		face = "happy",
		move = function(t, add)
			local p = t * 9.4
			local s, c = sin(p), cos(p)
			add("righthip", 4 + 28 * s)
			add("lefthip", 4 - 28 * s)
			add("rightknee", -8 - 42 * max(0, c) ^ 1.3)
			add("leftknee", -8 - 42 * max(0, -c) ^ 1.3)
			add("rightankle", 2 + 18 * s)
			add("leftankle", 2 - 18 * s)
			add("rightshoulder", -30 * s, 0, 3)
			add("leftshoulder", 30 * s, 0, -3)
			add("waist", 1.5 * abs(c), -7 * s, 4 * c)
			add("neck", 2 * abs(s), 6 * s, -5 * c)
		end,
	}

	-- Chest low, both arms thrown back: the wind has to hurry to keep up.
	ROWS.runninja = {
		hand = 0.5,
		arm = { -64, 24 },
		elbow = 6,
		leg = { 0, 2 },
		waist = -34,
		neck = 36,
		quick = 30,
		pace = 19,
		wings = { up = -16, sweep = 34, bend = -6, beat = 3, pace = 6, flat = 0.6 },
		face = "determined",
		move = function(t, add)
			local p = t * 15
			local s, c = sin(p), cos(p)
			add("righthip", 34 + 48 * s)
			add("lefthip", 34 - 48 * s)
			add("rightknee", -46 - 40 * c)
			add("leftknee", -46 + 40 * c)
			add("rightankle", 16 * s)
			add("leftankle", -16 * s)
			add("leftshoulder", 3 * sin(t * 31), 0, -2 * s)
			add("rightshoulder", 3 * sin(t * 29), 0, 2 * s)
			add("waist", 0, -5 * s)
			add("neck", 0, 5 * s)
			add("high", 0.16 * abs(c) ^ 1.4)
		end,
	}
	ROWS.walkninja = with("walk", {
		hand = 0.4,
		arm = { -18, 16 },
		elbow = 20,
		waist = -12,
		neck = 14,
		face = "determined",
	})

	-- Skipping: one knee high, the other foot leaves the ground, then the same again on the other side.
	ROWS.runskip = {
		hand = 0.4,
		arm = { 0, 22 },
		elbow = 34,
		leg = { 0, 4 },
		waist = 2,
		neck = 9,
		quick = 26,
		pace = 17,
		wings = OPEN,
		face = "joy",
		move = function(t, add)
			local p = t * 9
			local s = sin(p)
			local a, b = max(0, s), max(0, -s)
			add("righthip", 78 * a - 24 * b)
			add("rightknee", -92 * a - 12 * b)
			add("lefthip", 78 * b - 24 * a)
			add("leftknee", -92 * b - 12 * a)
			add("rightankle", -24 * b)
			add("leftankle", -24 * a)
			add("leftshoulder", 74 * a - 34 * b, 0, -14)
			add("rightshoulder", 74 * b - 34 * a, 0, 14)
			add("waist", 0, -8 * s, 6 * s)
			add("neck", 3 * abs(s), 5 * s, -9 * s)
			add("high", 0.7 * abs(s) ^ 1.5)
		end,
	}
	ROWS.walkskip = with("runskip", { pace = 9, face = "happy" })

	-- Arms out like wings, leaning into bends that are not there.
	ROWS.runplane = with("run", {
		hand = 0,
		arm = { -6, 86 },
		elbow = 4,
		waist = -20,
		neck = 22,
		face = "joy",
		wings = OPEN,
		move = function(t, add)
			ROWS.run.move(t, function(joint, x, y, z)
				if
					joint ~= "leftshoulder"
					and joint ~= "rightshoulder"
					and joint ~= "leftelbow"
					and joint ~= "rightelbow"
				then
					add(joint, x, y, z)
				end
			end)
			local w = sin(t * 2.6)
			add("waist", 0, 0, 13 * w)
			add("neck", 0, 0, -9 * w)
			add("leftshoulder", 0, 0, -10 * w + 3 * sin(t * 21))
			add("rightshoulder", 0, 0, -10 * w + 3 * sin(t * 23))
			add("tilt", 0, 0, 4 * w)
		end,
	})
	ROWS.walkplane = with("walk", {
		hand = 0,
		arm = { -4, 80 },
		elbow = 4,
		move = function(t, add)
			local p = t * 9.4
			ROWS.walk.move(t, function(joint, x, y, z)
				if joint ~= "leftshoulder" and joint ~= "rightshoulder" then
					add(joint, x, y, z)
				end
			end)
			add("waist", 0, 0, 10 * sin(p / 3))
			add("leftshoulder", 0, 0, -9 * sin(p / 3))
			add("rightshoulder", 0, 0, -9 * sin(p / 3))
		end,
	})

	-- Left, right, left, right: knees and chin up, arms like sticks.
	ROWS.runmarch = {
		hand = 1,
		arm = { 0, 7 },
		elbow = 4,
		leg = { 0, 2 },
		waist = 6,
		neck = 7,
		quick = 34,
		pace = 13,
		wings = FOLDED,
		face = "determined",
		move = function(t, add)
			local p = t * 13
			local s = sin(p)
			local a, b = max(0, s) ^ 0.7, max(0, -s) ^ 0.7
			add("righthip", 84 * a - 12 * b)
			add("rightknee", -88 * a)
			add("lefthip", 84 * b - 12 * a)
			add("leftknee", -88 * b)
			add("rightankle", 4 * a)
			add("leftankle", 4 * b)
			add("leftshoulder", 82 * a - 34 * b)
			add("rightshoulder", 82 * b - 34 * a)
			add("neck", 2 * abs(s), 0, 3 * s)
			add("high", 0.18 * abs(s))
		end,
	}
	ROWS.walkmarch = with("runmarch", { pace = 8 })

	-- A penguin: hands stick out, feet hardly leave the ground, the whole body tips from side to side.
	ROWS.runpenguin = {
		hand = 0,
		arm = { -14, 34 },
		elbow = 0,
		leg = { 0, 6 },
		waist = 4,
		neck = 5,
		quick = 26,
		pace = 15,
		wings = { up = -14, sweep = 10, bend = -8, beat = 12, pace = 15, flat = 0 },
		face = "happy",
		more = { leftwrist = v(0, 0, -52), rightwrist = v(0, 0, 52) },
		move = function(t, add)
			local p = t * 15
			local s, c = sin(p), cos(p)
			add("tilt", 0, 0, 13 * c)
			add("righthip", 16 * s, 0, 3)
			add("lefthip", -16 * s, 0, -3)
			add("rightknee", -20 * max(0, c))
			add("leftknee", -20 * max(0, -c))
			add("rightankle", 8 * s)
			add("leftankle", -8 * s)
			add("neck", 0, 0, -7 * c)
			add("leftshoulder", 0, 0, -8 * abs(s))
			add("rightshoulder", 0, 0, 8 * abs(s))
		end,
	}
	ROWS.walkpenguin = with("runpenguin", { pace = 9 })

	-- Something very large in a very small body: every step shakes the ground.
	ROWS.runkaiju = {
		hand = 0.45,
		arm = { 52, 34 },
		elbow = 56,
		leg = { 4, 14 },
		waist = -14,
		neck = 20,
		quick = 26,
		pace = 13,
		wings = OPEN,
		face = "power",
		move = function(t, add)
			local p = t * 8.6
			local s, c = sin(p), cos(p)
			local a, b = max(0, s), max(0, -s)
			add("righthip", 56 * a - 8 * b, 0, 8 * a)
			add("rightknee", -58 * a)
			add("lefthip", 56 * b - 8 * a, 0, -8 * b)
			add("leftknee", -58 * b)
			add("tilt", 0, 0, -11 * s)
			add("waist", 0, -12 * s, 5 * s)
			add("neck", 5 * abs(c), 9 * s, 4 * s)
			add("leftshoulder", 13 * s, 0, -6 * abs(s))
			add("rightshoulder", -13 * s, 0, 6 * abs(s))
			add("high", 0.2 * abs(s))
		end,
	}
	ROWS.walkkaiju = with("runkaiju", { pace = 7.5 })

	-- Legs so fast that nobody can count them; above them nothing moves at all.
	ROWS.runwheel = {
		hand = 0.4,
		arm = { -34, 40 },
		elbow = 20,
		leg = { 10, 2 },
		waist = 12,
		neck = -2,
		quick = 30,
		pace = 20,
		wings = { up = 4, sweep = 30, bend = 0, beat = 4, pace = 16, flat = 0.4 },
		face = "surprised",
		move = function(t, add)
			local p = t * 27
			local s, c = sin(p), cos(p)
			add("righthip", 26 + 56 * s)
			add("lefthip", 26 - 56 * s)
			add("rightknee", -58 - 46 * c)
			add("leftknee", -58 + 46 * c)
			add("rightankle", 18 * s)
			add("leftankle", -18 * s)
			add("leftshoulder", 5 * sin(t * 37), 0, 4 * sin(t * 33))
			add("rightshoulder", 5 * sin(t * 35), 0, 4 * sin(t * 31))
			add("high", 0.2)
		end,
	}

	-- No step at all: she stands on the air and lets it carry her.
	ROWS.runglide = {
		hand = 0.1,
		arm = { -34, 34 },
		elbow = 8,
		leg = { -10, 3 },
		knee = 14,
		foot = -52,
		waist = -8,
		neck = 18,
		quick = 12,
		wings = { up = 8, sweep = 22, bend = 3, beat = 10, pace = 3.4, flat = 0.4 },
		face = "happy",
		more = { lefthip = v(24, 0, -5), leftknee = v(-52) },
		move = function(t, add)
			add("high", 0.42 + 0.12 * sin(t * 2.3))
			add("lefthip", 4 * sin(t * 2.3 - 1))
			add("righthip", 3 * sin(t * 2.3 - 1.6))
			add("leftshoulder", 0, 0, -5 * sin(t * 2.3 - 0.6))
			add("rightshoulder", 0, 0, 5 * sin(t * 2.3 - 0.8))
			add("tilt", -7)
		end,
	}
	ROWS.walkglide = with("runglide", { waist = -2, neck = 8 })

	-- Both feet at once, paws before the chest.
	ROWS.runbunny = {
		hand = 0.6,
		arm = { 58, 2 },
		elbow = 82,
		leg = { 0, 5 },
		waist = -6,
		neck = 12,
		quick = 30,
		pace = 16,
		wings = HALF,
		face = "joy",
		more = { leftwrist = v(-46), rightwrist = v(-46) },
		move = function(t, add)
			local p = (t * 2.5) % 1 -- so many hops a second
			local air = max(0, sin(math.pi * math.clamp((p - 0.24) / 0.76, 0, 1)))
			local down = max(0, 1 - abs(p - 0.1) / 0.16)
			add("high", 1.05 * air)
			dip(add, 38 * down)
			add("lefthip", 22 * air)
			add("righthip", 22 * air)
			add("leftknee", -54 * air)
			add("rightknee", -54 * air)
			add("leftankle", -26 * air)
			add("rightankle", -26 * air)
			add("waist", -10 * down + 7 * air)
			add("neck", 6 * down - 4 * air)
		end,
	}
	ROWS.walkbunny = with("runbunny", { pace = 8.5 })

	-- Eyes closed, arms ahead. Nobody wake her.
	ROWS.walkdream = with("walk", {
		hand = 0.1,
		arm = { 84, 4 },
		elbow = 4,
		waist = 6,
		neck = -4,
		face = "sleepy",
		pace = 5,
		more = { leftwrist = v(-34), rightwrist = v(-34) },
		move = function(t, add)
			ROWS.walk.move(t, function(joint, x, y, z)
				if joint ~= "leftshoulder" and joint ~= "rightshoulder" then
					add(joint, x, y, z)
				end
			end)
			add("neck", 5 * sin(t * 2.3), 0, 10 * sin(t * 1.7))
			add("leftshoulder", 5 * sin(t * 3.1))
			add("rightshoulder", 5 * sin(t * 3.1 + 1.6))
		end,
	})
	ROWS.rundream = with("walkdream", { pace = 12 })

	-- She stops, the ground does not agree.
	ROWS.skid = {
		hand = 0,
		arm = { 58, 46 },
		elbow = 14,
		leg = { 26, 9 },
		knee = 16,
		foot = -8,
		waist = 13,
		neck = -7,
		tilt = 15,
		quick = 30,
		damp = 0.5,
		wings = ROWS.cheer.wings,
		face = "effort",
		more = { lefthip = v(44, 0, -8), leftknee = v(-10), leftankle = v(-18) },
		move = function(t, add)
			add("leftshoulder", 26 * sin(t * 17))
			add("rightshoulder", -26 * sin(t * 17))
		end,
	}

	-- ─── Standing ────────────────────────────────────────────────────────────────────

	-- On her toes, up and down: she cannot wait.
	ROWS.standspring = with("stand", {
		arm = { 6, 20 },
		elbow = 40,
		face = "happy",
		wings = HALF,
		more = {
			righthip = v(0, 0, 6),
			rightknee = v(0),
			rightankle = v(0),
			lefthip = v(0, 0, -6),
			waist = v(1),
			neck = v(4),
			leftshoulder = v(4, 0, -18),
			rightshoulder = v(4, 0, 18),
			rightelbow = v(40),
		},
		move = function(t, add)
			local p = t * 6.28318
			local down, up = 0.5 - 0.5 * cos(p), max(0, cos(p))
			dip(add, 13 * down)
			add("leftankle", -20 * up)
			add("rightankle", -20 * up)
			add("leftshoulder", 7 * cos(p - 0.7), 0, -5 * down)
			add("rightshoulder", 7 * cos(p - 0.7), 0, 5 * down)
			add("neck", 3 * cos(p - 0.5), 0, 6 * sin(p / 2))
			add("waist", -2 * down, 5 * sin(p / 2))
		end,
	})
	-- Hands in the pockets, all the time in the world.
	ROWS.standcool = with("stand", {
		face = "neutral",
		more = {
			leftshoulder = v(-10, 0, -24),
			rightshoulder = v(-10, 0, 24),
			leftelbow = v(34, 0, 24),
			rightelbow = v(34, 0, -24),
			righthip = v(18, -24, 10),
			rightknee = v(-22),
			rightankle = v(4),
			waist = v(8, 6, -5),
			neck = v(1, -10, 9),
		},
		move = function(t, add)
			breath(t, add, 0.7)
			-- One foot keeps the beat.
			add("rightankle", 9 * max(0, sin(t * 6.28318)))
			add("neck", 2.4 * max(0, sin(t * 6.28318 - 0.3)))
		end,
	})
	-- Fists on the hips, chest out: whose ranch is this?
	ROWS.standproud = with("stand", {
		hand = 1,
		face = "determined",
		wings = OPEN,
		more = {
			leftshoulder = v(-14, 0, -62),
			rightshoulder = v(-14, 0, 62),
			leftelbow = v(24, 0, 86),
			rightelbow = v(24, 0, -86),
			lefthip = v(0, 0, -13),
			righthip = v(0, 0, 13),
			rightknee = v(0),
			rightankle = v(0),
			waist = v(9),
			neck = v(6),
		},
		move = function(t, add)
			breath(t, add, 1.4)
		end,
	})
	-- Hands behind her, one toe draws circles.
	ROWS.standshy = with("stand", {
		hand = 0.6,
		face = "happy",
		more = {
			leftshoulder = v(-40, 0, -12),
			rightshoulder = v(-40, 0, 12),
			leftelbow = v(24, 0, 42),
			rightelbow = v(24, 0, -42),
			lefthip = v(0, 4, -2),
			righthip = v(16, -10, 8),
			rightknee = v(-26),
			rightankle = v(-30),
			waist = v(2, 8, 4),
			neck = v(-9, 8, -11),
		},
		move = function(t, add)
			breath(t, add, 1.1)
			add("righthip", 5 * sin(t * 2.4), 9 * cos(t * 2.4))
			add("waist", 0, 5 * sin(t * 1.2))
			add("neck", 0, -9 * sin(t * 0.6))
		end,
	})
	-- Fists up, never still: come on then.
	ROWS.standguard = with("stand", {
		hand = 1,
		face = "determined",
		wings = HALF,
		more = {
			leftshoulder = v(58, 0, -12),
			rightshoulder = v(34, 0, 14),
			leftelbow = v(84),
			rightelbow = v(108),
			lefthip = v(26, 0, -8),
			leftknee = v(-34),
			leftankle = v(8),
			righthip = v(-10, -26, 13),
			rightknee = v(-22),
			rightankle = v(22),
			waist = v(-9, -20),
			neck = v(8, 18),
		},
		move = function(t, add)
			local p = t * 6.28318
			local down = 0.5 - 0.5 * cos(p)
			dip(add, 9 * down)
			add("leftshoulder", 5 * sin(p - 0.6))
			add("rightshoulder", 5 * sin(p + 0.4))
			add("waist", 0, 5 * sin(p / 2))
		end,
	})
	-- Paws up, hips to and fro.
	ROWS.standcat = with("stand", {
		hand = 0.65,
		face = "happy",
		more = {
			leftshoulder = v(34, 0, -26),
			rightshoulder = v(44, 0, 20),
			leftelbow = v(82),
			rightelbow = v(116),
			leftwrist = v(-52),
			rightwrist = v(-52),
			lefthip = v(4, 0, -3),
			righthip = v(18, -16, 4),
			rightknee = v(-32),
			rightankle = v(-16),
			waist = v(4, 8, -7),
			neck = v(4, -8, 12),
		},
		move = function(t, add)
			breath(t, add, 0.8)
			local s = sin(t * 3.14159)
			add("waist", 0, 0, 5 * s)
			add("neck", 0, 0, -6 * s)
			add("rightwrist", 14 * sin(t * 6.28318))
			add("leftwrist", 14 * sin(t * 6.28318 + 2))
		end,
	})
	-- A machine: it moves in steps, and one of them is always a little too far.
	ROWS.standrobot = with("stand", {
		hand = 0,
		face = "neutral",
		quick = 40,
		damp = 0.9,
		more = {
			leftshoulder = v(0, 0, -20),
			rightshoulder = v(0, 0, 20),
			leftelbow = v(88),
			rightelbow = v(20),
			lefthip = v(0, 0, -6),
			righthip = v(0, 0, 6),
			rightknee = v(0),
			rightankle = v(0),
			waist = v(0),
			neck = v(0),
		},
		move = function(t, add)
			local n = floor(t * 2)
			local u = math.clamp((t * 2 - n) * 6, 0, 1)
			local function step(k: number): number
				local a, b = sin((n - 1) * k), sin(n * k)
				return a
					+ (b - a) * u
					+ (if u < 1 then 0 else 0.12 * math.exp(-((t * 2 - n) * 6 - 1) * 2) * cos(t * 60))
			end
			add("neck", 6 * step(2.1), 34 * step(1.7))
			add("waist", 0, 18 * step(2.9))
			add("leftelbow", 40 * step(1.3))
			add("rightelbow", 34 + 40 * step(2.3))
			add("leftshoulder", 12 * step(1.9))
			add("rightshoulder", 16 * step(1.1))
		end,
	})
	-- On one leg, as on the plank: any moment now.
	ROWS.standwobble = with("stand", {
		hand = 0,
		arm = { 0, 78 },
		elbow = 6,
		face = "surprised",
		more = {
			leftshoulder = v(0, 0, -78),
			rightshoulder = v(0, 0, 78),
			rightelbow = v(6),
			lefthip = v(0, 0, -1),
			righthip = v(52, 0, 6),
			rightknee = v(-84),
			rightankle = v(-22),
			waist = v(2, 0, 0),
			neck = v(4),
		},
		move = function(t, add)
			local a = sin(t * 2.3) + 0.6 * sin(t * 5.1 + 1)
			add("tilt", 0, 0, 5 * a)
			add("waist", 1.5 * sin(t * 3.7), 0, -8 * sin(t * 2.3 - 0.5))
			add("leftshoulder", 0, 0, -17 * a)
			add("rightshoulder", 0, 0, -17 * a)
			add("righthip", 6 * sin(t * 2.9))
			add("neck", 0, 0, -5 * a)
			add("leftankle", 0, 0, -4 * a)
		end,
	})
	-- Sitting on nothing, legs crossed, the whole world a cushion.
	ROWS.standlotus = {
		hand = v(0.9, 0.1, 0.9),
		arm = { 30, 34 },
		elbow = 44,
		leg = { 66, 46 },
		knee = 116,
		ground = false,
		high = -0.35,
		waist = 2,
		neck = 2,
		foot = -10,
		quick = 9,
		wings = { up = 6, sweep = 8, bend = 2, beat = 7, pace = 1.7, flat = 0 },
		face = "blink",
		more = {
			lefthip = v(64, 34, -44),
			righthip = v(64, -34, 44),
			leftwrist = v(20),
			rightwrist = v(20),
		},
		move = function(t, add)
			add("high", 0.14 * sin(t * 1.5))
			add("waist", 1.4 * sin(t * 1.5 - 0.6))
			add("neck", -1.5 * sin(t * 1.5 - 1))
			add("leftshoulder", 2 * sin(t * 1.5 - 0.8), 0, -2 * sin(t * 1.5))
			add("rightshoulder", 2 * sin(t * 1.5 - 0.8), 0, 2 * sin(t * 1.5))
		end,
	}

	-- ─── Flying (who carries her lays her down: Flyer) ───────────────────────────────

	-- Both fists ahead.
	ROWS.flyfists = with("fly", {
		hand = { 1, 1 },
		more = {
			leftshoulder = v(138, 0, -26),
			leftelbow = v(12),
			rightshoulder = v(138, 0, 26),
			rightelbow = v(12),
			lefthip = v(-8, 0, -4),
			leftknee = v(-10),
		},
	})
	-- Arms along her sides: nothing is faster.
	ROWS.flydart = with("fly", {
		hand = 0.1,
		wings = { up = -26, sweep = 40, bend = -8, beat = 8, pace = 9, flat = 1 },
		more = {
			leftshoulder = v(-22, 0, -20),
			rightshoulder = v(-22, 0, 20),
			leftelbow = v(4),
			rightelbow = v(4),
			lefthip = v(-10, 0, -2),
			leftknee = v(-6),
		},
	})
	-- An aeroplane, with the noise made by herself.
	ROWS.flyplane = with("fly", {
		hand = 0,
		face = "joy",
		more = {
			leftshoulder = v(8, 0, -88),
			rightshoulder = v(8, 0, 88),
			leftelbow = v(4),
			rightelbow = v(4),
			lefthip = v(-10, 0, -8),
			righthip = v(-10, 0, 8),
			leftknee = v(-8),
		},
	})
	-- Swimming. It works, nobody knows why.
	ROWS.flyswim = with("fly", {
		hand = 0,
		face = "joy",
		more = {
			leftshoulder = v(70, 0, -50),
			rightshoulder = v(70, 0, 50),
			leftelbow = v(20),
			rightelbow = v(20),
			lefthip = v(20, 0, -18),
			righthip = v(20, 0, 18),
			leftknee = v(-50),
			rightknee = v(-50),
		},
		move = function(t, add)
			-- One stroke: arms ahead, wide, to the body; the legs like a frog's, a little after them.
			local p = t * 4.6
			local s, c = sin(p), cos(p)
			add("leftshoulder", 58 * c, 0, -34 * s - 4)
			add("rightshoulder", 58 * c, 0, 34 * s + 4)
			add("leftelbow", 34 - 34 * c)
			add("rightelbow", 34 - 34 * c)
			local k = sin(p + 2.4)
			add("lefthip", 28 * k, 0, -14 * k)
			add("righthip", 28 * k, 0, 14 * k)
			add("leftknee", -44 * k)
			add("rightknee", -44 * k)
			add("high", 0.3 * sin(p + 0.8))
			add("neck", 7 * sin(p + 0.4))
			add("waist", 5 * sin(p))
		end,
	})
	-- A bicycle that is not there.
	ROWS.flybike = with("fly", {
		hand = 0.8,
		face = "determined",
		waist = -10,
		neck = 40,
		more = {
			leftshoulder = v(74, 0, -14),
			rightshoulder = v(74, 0, 14),
			leftelbow = v(24),
			rightelbow = v(24),
			lefthip = v(52, 0, -6),
			righthip = v(52, 0, 6),
			leftknee = v(-74),
			rightknee = v(-74),
			leftankle = v(-20),
			rightankle = v(-20),
		},
		move = function(t, add)
			local p = t * 12
			local s, c = sin(p), cos(p)
			add("righthip", 32 * s)
			add("rightknee", 30 * c)
			add("lefthip", -32 * s)
			add("leftknee", -30 * c)
			add("waist", 0, 5 * s, 4 * s)
			add("neck", 0, -4 * s, -3 * s)
		end,
	})
	-- Hands behind the head, one leg over the other: wake me when we are there.
	ROWS.flylounge = with("fly", {
		hand = 0.4,
		face = "happy",
		waist = 6,
		neck = 14,
		more = {
			leftshoulder = v(-34, 0, -112),
			rightshoulder = v(-34, 0, 112),
			leftelbow = v(8, 0, -74),
			rightelbow = v(8, 0, 74),
			lefthip = v(56, 0, -4),
			leftknee = v(-92),
			righthip = v(34, 0, -10),
			rightknee = v(-20),
		},
		move = function(t, add)
			add("rightankle", 16 * sin(t * 4))
			add("rightknee", 7 * sin(t * 4 - 0.6))
			add("neck", 0, 9 * sin(t * 0.9), 5 * sin(t * 1.3))
			add("high", 0.16 * sin(t * 1.8))
		end,
	})

	return {
		OF = {
			stand = {
				{ id = "stand" },
				{ id = "standspring" },
				{ id = "standcool" },
				{ id = "standproud" },
				{ id = "standshy" },
				{ id = "standguard" },
				{ id = "standcat" },
				{ id = "standrobot" },
				{ id = "standwobble" },
				{ id = "standlotus" },
			},
			go = {
				{ id = "run", walk = "walk", run = "run" },
				{ id = "ninja", walk = "walkninja", run = "runninja" },
				{ id = "skip", walk = "walkskip", run = "runskip" },
				{ id = "plane", walk = "walkplane", run = "runplane" },
				{ id = "march", walk = "walkmarch", run = "runmarch" },
				{ id = "penguin", walk = "walkpenguin", run = "runpenguin" },
				{ id = "kaiju", walk = "walkkaiju", run = "runkaiju" },
				{ id = "wheel", walk = "walk", run = "runwheel" },
				{ id = "glide", walk = "walkglide", run = "runglide" },
				{ id = "bunny", walk = "walkbunny", run = "runbunny" },
				{ id = "dream", walk = "walkdream", run = "rundream" },
			},
			fly = {
				{ id = "fly" },
				{ id = "flyfists" },
				{ id = "flydart" },
				{ id = "flyplane" },
				{ id = "flyswim" },
				{ id = "flybike" },
				{ id = "flylounge" },
			},
		},
	}
end
