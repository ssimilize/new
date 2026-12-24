--!native
--# selene: allow(mixed_table)
--[[
	Calls: she behind her monster in a fight. Four sizes, each a word of the whole body; twelve powers; six ways to have won and
	what she does when she has not. Acts like all others (Poses): short, the thing itself in the first tenth of a second,
	because it answers a finger. The one on the other side has the same ones.

		Calls.SIZE[size + 1], Calls.POWER[id of content/Powers], Calls.WON = { name }, Calls.LOST = { name }: names of acts
		Calls.TOUCH[act] = { left | right = { spot of Reach.SPOTS, from, to } }     hands that lie exactly on herself (Deed)
]]

return function(Poses: any): any
	local sin, cos, abs = math.sin, math.cos, math.abs
	local function v(x: number, y: number?, z: number?): Vector3
		return Vector3.new(x, y or 0, z or 0)
	end
	local ROWS, ACTS, P = Poses.ROWS, Poses.ACTS, Poses.Acts.P
	local HALF, OPEN = ROWS.run.wings, ROWS.cheer.wings
	local FIST, TWO, ONE = v(1, 1, 1), v(0, 1, 1), v(0.1, 1, 0.8)
	local TOUCH: { [string]: any } = {}

	local function act(name: string, seconds: number, keys: { any }, touch: any?)
		ACTS[name] = { seconds = seconds, keys = keys }
		TOUCH[name] = touch
	end
	-- Ready for the next one: her weight on the balls of her feet.
	local function ready(face: string, more: any?): any
		local p = {
			S = v(14, 0, 22),
			E = 62,
			H = v(20, 0, 13),
			K = -30,
			A = 10,
			w = -7,
			n = 6,
			hand = 0.8,
			face = face,
			quick = 15,
			wings = HALF,
			move = function(t: number, add: any)
				local b = sin(t * 9)
				add("high", 0.04 * abs(b))
				add("waist", 1.5 * b)
				add("leftshoulder", 4 * b)
				add("rightshoulder", -4 * b)
			end,
		}
		for key, value in more or {} do
			p[key] = value
		end
		return P(p)
	end

	-- How she stands beside a fight: one foot ahead, low in the knees, the open hand towards the other one, the fist at her hip. Her
	-- weight goes from the front foot to the back one and never rests.
	local function guard(quick: number?): any
		return P({
			ls = v(64, 0, -10),
			le = v(44),
			rs = v(-26, 0, 30),
			re = v(98),
			lh = v(46, 0, -9),
			lk = v(-56),
			la = v(10),
			rh = v(-10, 0, 15),
			rk = v(-44),
			ra = v(26),
			w = v(-13, -18, 0),
			n = v(12, 17, 0),
			hand = { 0.15, 1 },
			face = "determined",
			quick = quick or 15,
			wings = HALF,
			move = function(t: number, add: any)
				local b = sin(t * 6.28)
				add("high", 0.05 * abs(b))
				add("waist", 2.5 * b, 0, 1.5 * b)
				add("lefthip", 4 * b)
				add("leftknee", -5 * b)
				add("rightknee", 5 * b)
				add("leftshoulder", 5 * b, 0, 0)
				add("leftelbow", -4 * b)
				add("rightshoulder", -5 * b)
			end,
		})
	end
	ROWS.ringside = guard(12)

	-- Nose to nose: she shoves along with both hands and all she weighs.
	act("shove", 0.75, {
		{
			0,
			P({
				S = v(86, 0, -2),
				E = 4,
				W = v(-52),
				lh = v(46, 0, -8),
				lk = -52,
				rh = v(-26, 0, 8),
				rk = -10,
				ra = -20,
				w = -24,
				n = 14,
				hand = 0,
				face = "effort",
				quick = 46,
				damp = 0.5,
				wings = OPEN,
			}),
			press = 0.4,
			say = "step",
		},
		{ 0.46, guard() },
	})

	-- ─── Four sizes ──────────────────────────────────────────────────────────────────

	-- Kitten: down on her heels, two fingers along the ground. Be small.
	act("callkitten", 0.95, {
		{
			0,
			P({
				lh = v(112, 0, -26),
				rh = v(104, 0, 30),
				K = -136,
				A = 26,
				w = v(-30, 26, 0),
				n = v(28, -22, 0),
				rs = v(84, 0, -6),
				re = 2,
				ls = v(34, 0, -34),
				le = 66,
				hand = { 0.5, TWO },
				face = "tease",
				quick = 34,
				damp = 0.55,
				wings = HALF,
			}),
			press = 0.25,
			say = "tick",
		},
		{ 0.62, guard() },
	}, { left = { "knee", 0.04, 0.6 } })

	-- Horse: a slap on her thigh, and the arm flies out: that way!
	act("callhorse", 0.95, {
		{
			0,
			P({
				rs = v(10, 0, 26),
				re = 20,
				ls = v(-30, 0, -40),
				le = 74,
				rh = v(62, 0, 8),
				rk = -84,
				lh = v(8, 0, -12),
				lk = -16,
				w = v(-14, -16, 0),
				n = v(8, 12, 0),
				hand = { FIST, 0 },
				face = "shout",
				quick = 44,
				wings = HALF,
			}),
			say = "clap",
		},
		{
			0.13,
			P({
				rs = v(96, 0, -4),
				re = 0,
				ls = v(-48, 0, -34),
				le = 60,
				rh = v(54, 0, 6),
				rk = -52,
				ra = -2,
				lh = v(-34, 0, -10),
				lk = -8,
				la = -22,
				w = v(-16, 28, 0),
				n = v(12, -24, 0),
				hand = { FIST, ONE },
				face = "shout",
				quick = 32,
				damp = 0.5,
				wings = OPEN,
			}),
			press = 0.35,
			say = "step",
		},
		{ 0.62, guard() },
	}, { right = { "thigh", 0, 0.11 } })

	-- House: fists on her hips, one foot down so that it can be felt. Here we stand.
	act("callhouse", 1.05, {
		{
			0,
			P({
				S = v(-22, 0, 50),
				E = 96,
				rh = v(70, 0, 16),
				rk = -92,
				ra = 14,
				lh = v(0, 0, -14),
				lk = -4,
				w = v(8, 0, 5),
				n = v(4, 0, -4),
				hand = FIST,
				face = "effort",
				quick = 42,
				wings = OPEN,
			}),
		},
		{
			0.13,
			P({
				S = v(-22, 0, 52),
				E = 96,
				H = v(10, 0, 30),
				K = -16,
				A = 6,
				w = 10,
				n = v(-2),
				hand = FIST,
				face = "smug",
				quick = 40,
				damp = 0.45,
				wings = OPEN,
			}),
			press = 0.95,
			say = "stomp",
		},
		{ 0.74, guard() },
	}, { left = { "hip", 0, 0.72 }, right = { "hip", 0, 0.72 } })

	-- Hill: from the ground up, on her toes, both arms to the sky. As large as there is.
	act("callhill", 1.25, {
		{
			0,
			P({
				S = v(-10, 0, 26),
				E = 40,
				H = v(70, 0, 16),
				K = -96,
				A = 26,
				w = -26,
				n = 10,
				hand = FIST,
				face = "effort",
				quick = 44,
				wings = HALF,
			}),
			press = 0.3,
		},
		{
			0.13,
			P({
				S = v(166, 0, 30),
				E = 4,
				W = v(-10),
				H = v(-4, 0, 14),
				K = 0,
				A = -30,
				w = 16,
				n = 24,
				hand = 0,
				face = "shout",
				quick = 26,
				damp = 0.42,
				wings = OPEN,
			}),
			hop = { 0.5, 0.36, 0.5 },
			say = "roar",
		},
		{ 0.9, ready("laugh") },
	})

	-- ─── Twelve powers ───────────────────────────────────────────────────────────────

	-- One finger to the sky, and down with it.
	act("powerbolt", 1.0, {
		{
			0,
			P({
				rs = v(176, 0, 8),
				re = 2,
				ls = v(-14, 0, -40),
				le = 86,
				w = v(12, -14, 6),
				n = 22,
				lh = v(4, 0, -14),
				rh = v(-4, 0, 12),
				A = -16,
				hand = { FIST, ONE },
				face = "shout",
				quick = 38,
				wings = OPEN,
			}),
			say = "aha",
		},
		{
			0.24,
			P({
				rs = v(78, 0, -8),
				re = 0,
				ls = v(-52, 0, -44),
				le = 40,
				w = v(-26, 26, 0),
				n = v(20, -20, 0),
				rh = v(56, 0, 8),
				rk = -62,
				lh = v(-30, 0, -12),
				lk = -14,
				hand = { FIST, ONE },
				face = "power",
				quick = 44,
				damp = 0.45,
				wings = OPEN,
			}),
			press = 0.6,
			say = "stomp",
		},
		{ 0.7, ready("smug") },
	})
	-- What lies there, up with it: from the knees over the head.
	act("powerupdraft", 1.05, {
		{
			0,
			P({
				S = v(28, 0, 26),
				E = 16,
				W = v(30),
				H = v(76, 0, 18),
				K = -100,
				A = 26,
				w = -30,
				n = 18,
				hand = 0.2,
				face = "effort",
				quick = 40,
				wings = HALF,
			}),
			press = 0.3,
		},
		{
			0.2,
			P({
				S = v(160, 0, 38),
				E = 14,
				W = v(-40),
				H = v(-6, 0, 10),
				A = -28,
				w = 20,
				n = 28,
				hand = 0,
				face = "joy",
				quick = 24,
				damp = 0.45,
				wings = OPEN,
			}),
			hop = { 0.9, 0.45, 0.5 },
			say = "whirl",
		},
		{ 0.75, ready("smile") },
	})
	-- Left the same as right, right the same as left.
	act("powercopy", 1.0, {
		{
			0,
			P({
				rs = v(92, 0, 66),
				re = 92,
				ls = v(8, 0, -14),
				le = 24,
				w = v(4, -10, -12),
				n = v(4, 6, -12),
				hand = { 0.5, TWO },
				face = "wink",
				quick = 40,
				rh = v(4, 0, 16),
				lh = v(2, 0, -6),
				wings = HALF,
			}),
			say = "tick",
		},
		{
			0.24,
			P({
				S = v(92, 0, 66),
				E = 92,
				w = v(4, 0, 6),
				n = v(4, 0, 10),
				H = v(8, 0, 20),
				K = -12,
				hand = TWO,
				face = "laugh",
				quick = 44,
				damp = 0.45,
				wings = OPEN,
			}),
			press = -0.3,
			say = "tick",
		},
		{ 0.7, ready("tease") },
	})
	-- She fetches it from behind the sun and throws it, one leg in the air.
	act("powercomet", 1.1, {
		{
			0,
			P({
				rs = v(-120, 0, 40),
				re = 40,
				ls = v(100, 0, -10),
				le = 6,
				w = v(16, -44, 0),
				n = v(0, 40, 0),
				lh = v(84, 0, -4),
				lk = -92,
				rh = v(-6, 0, 8),
				rk = -14,
				hand = { 0, 0.6 },
				face = "determined",
				quick = 32,
				wings = HALF,
			}),
		},
		{
			0.26,
			P({
				rs = v(70, 0, -14),
				re = 6,
				ls = v(-46, 0, -30),
				le = 50,
				w = v(-34, 40, 0),
				n = v(30, -36, 0),
				lh = v(60, 0, -8),
				lk = -58,
				rh = v(-44, 0, 10),
				rk = -20,
				ra = -20,
				hand = { FIST, 0 },
				face = "power",
				quick = 44,
				damp = 0.5,
				wings = OPEN,
			}),
			press = 0.6,
			say = "whirl",
		},
		{ 0.8, ready("smug") },
	})
	-- She blows it through her fingers, very carefully.
	act("powerbubble", 1.15, {
		{
			0,
			P({
				rs = v(66, 0, 8),
				re = 118,
				ls = v(6, 0, -30),
				le = 96,
				w = 8,
				n = 2,
				hand = { FIST, 0.55 },
				face = "o",
				quick = 34,
				rh = v(6, 0, 10),
				wings = HALF,
			}),
		},
		{
			0.22,
			P({
				rs = v(70, 0, 10),
				re = 104,
				ls = v(6, 0, -30),
				le = 96,
				w = -14,
				n = 10,
				hand = { FIST, 0.5 },
				face = "kiss",
				quick = 16,
				A = -18,
				wings = HALF,
			}),
			say = "float",
		},
		{
			0.62,
			P({
				S = v(104, 0, 40),
				E = 20,
				W = v(-30),
				w = 8,
				n = 22,
				A = -20,
				hand = 0,
				face = "sparkle",
				quick = 20,
				wings = OPEN,
			}),
			say = "pop",
		},
		{ 0.92, ready("smile") },
	}, { right = { "mouth", 0.02, 0.58 }, left = { "hip", 0.02, 0.58 } })
	-- Palms up, and she herself has nearly no weight.
	act("powerfloat", 1.2, {
		{
			0,
			P({
				S = v(30, 0, 40),
				E = 24,
				W = v(-60),
				H = v(26, 0, 10),
				K = -40,
				A = 14,
				w = -8,
				n = 4,
				hand = 0,
				face = "calm",
				quick = 34,
				wings = HALF,
			}),
		},
		{
			0.16,
			P({
				S = v(66, 0, 74),
				E = 12,
				W = v(-34),
				lh = v(-10, 0, -6),
				rh = v(30, 0, 6),
				rk = -66,
				A = -34,
				w = 8,
				n = 14,
				hand = 0,
				face = "calm",
				quick = 10,
				wings = OPEN,
			}),
			hop = { 1.15, 0.78, 0.25 },
			say = "float",
		},
		{ 0.96, ready("smile") },
	})
	-- Everything there is, in here.
	act("powerblackhole", 1.1, {
		{
			0,
			P({
				S = v(84, 0, 84),
				E = 8,
				W = v(-30),
				H = v(6, 0, 26),
				K = -10,
				w = 20,
				n = 10,
				hand = 0,
				face = "power",
				quick = 36,
				wings = OPEN,
			}),
		},
		{
			0.24,
			P({
				S = v(62, 0, -20),
				E = 104,
				H = v(48, 0, 14),
				K = -74,
				A = 24,
				w = -34,
				n = 4,
				hand = FIST,
				face = "squeeze",
				quick = 30,
				damp = 0.5,
				wings = HALF,
			}),
			press = 0.45,
			say = "whirl",
		},
		{ 0.78, ready("smug") },
	})
	-- Both fists over her head, and down with all of her.
	act("powerslam", 1.05, {
		{
			0,
			P({
				S = v(196, 0, 4),
				E = 44,
				H = v(-10, 0, 14),
				K = -10,
				A = -26,
				w = 26,
				n = 14,
				hand = FIST,
				face = "effort",
				quick = 34,
				wings = OPEN,
			}),
			hop = { 0.7, 0.26, 0.3 },
		},
		{
			0.24,
			P({
				S = v(48, 0, -6),
				E = 6,
				H = v(80, 0, 28),
				K = -112,
				A = 26,
				w = -46,
				n = 40,
				hand = FIST,
				face = "shout",
				quick = 46,
				damp = 0.5,
				wings = OPEN,
			}),
			press = 0.12,
			say = "stomp",
		},
		{ 0.76, guard() },
	})
	-- Round and round over her head, and out.
	act("powerlasso", 1.2, {
		{
			0,
			P({
				rs = v(168, 0, 30),
				re = 26,
				ls = v(-10, 0, -44),
				le = 92,
				w = v(8, 0, -6),
				n = v(10, 0, 4),
				H = v(6, 0, 18),
				K = -10,
				hand = { FIST, FIST },
				face = "laugh",
				quick = 30,
				wings = HALF,
				move = function(t, add)
					local a = t * 15
					add("rightshoulder", 22 * sin(a), 0, 24 * cos(a))
					add("waist", 0, 6 * sin(a), 5 * cos(a))
				end,
			}),
			say = "whirl",
		},
		{
			0.5,
			P({
				rs = v(92, 0, -4),
				re = 0,
				ls = v(-44, 0, -34),
				le = 44,
				w = v(-22, 30, 0),
				n = v(16, -26, 0),
				rh = v(50, 0, 8),
				rk = -54,
				lh = v(-32, 0, -10),
				la = -18,
				hand = { FIST, 0 },
				face = "shout",
				quick = 40,
				damp = 0.45,
				wings = OPEN,
			}),
			press = 0.4,
			say = "step",
		},
		{ 0.9, ready("tease") },
	}, { left = { "hip", 0, 0.48 } })
	-- So slowly that one gets tired of looking.
	act("powercloud", 1.35, {
		{
			0,
			P({
				S = v(78, 0, 20),
				E = 30,
				W = v(-40),
				H = v(20, 0, 16),
				K = -30,
				A = 10,
				w = 4,
				n = 4,
				hand = 0,
				face = "sleepy",
				quick = 14,
				wings = HALF,
				move = function(t, add)
					local a = t * 4.6
					add("leftshoulder", 14 * sin(a), 0, -16 * cos(a))
					add("rightshoulder", 14 * sin(a), 0, -16 * cos(a))
					add("waist", 0, 14 * cos(a), 8 * cos(a))
					add("neck", 0, -8 * cos(a), 7 * cos(a))
				end,
			}),
			say = "float",
		},
		{ 1.05, ready("smile") },
	})
	-- A seed in her hands on the ground, and it opens, and she with it.
	act("powerbloom", 1.25, {
		{
			0,
			P({
				S = v(56, 0, -8),
				E = 40,
				H = v(108, 0, 20),
				K = -138,
				A = 28,
				w = -30,
				n = 14,
				hand = 0.5,
				face = "calm",
				quick = 34,
				wings = HALF,
			}),
		},
		{
			0.3,
			P({
				S = v(150, 0, 14),
				E = 34,
				H = v(0, 0, 8),
				A = -22,
				w = 8,
				n = 24,
				hand = 0.4,
				face = "o",
				quick = 18,
				wings = HALF,
			}),
			say = "aha",
		},
		{
			0.52,
			P({
				S = v(118, 0, 62),
				E = 6,
				W = v(-34),
				H = v(-2, 0, 12),
				A = -16,
				w = 16,
				n = 26,
				hand = 0,
				face = "joy",
				quick = 20,
				damp = 0.42,
				wings = OPEN,
			}),
			say = "heart",
		},
		{ 1.0, ready("smile") },
	})
	-- Hands around her mouth: once, and once more, further away.
	act("powerecho", 1.25, {
		{
			0,
			P({
				S = v(92, 0, 18),
				E = 112,
				w = 12,
				n = 8,
				hand = 0.2,
				face = "open",
				quick = 38,
				H = v(4, 0, 14),
				wings = HALF,
			}),
		},
		{
			0.14,
			P({
				S = v(92, 0, 18),
				E = 112,
				w = -20,
				n = 14,
				hand = 0.2,
				face = "shout",
				quick = 40,
				lh = v(-22, 0, -8),
				la = -14,
				rh = v(34, 0, 8),
				rk = -36,
				wings = OPEN,
			}),
			press = 0.25,
			say = "roar",
		},
		{
			0.52,
			P({
				S = v(92, 0, 18),
				E = 112,
				w = 4,
				n = 6,
				hand = 0.2,
				face = "open",
				quick = 26,
				H = v(2, 0, 14),
				wings = HALF,
			}),
		},
		{
			0.66,
			P({
				S = v(92, 0, 18),
				E = 112,
				w = -12,
				n = 12,
				hand = 0.2,
				face = "talk",
				quick = 26,
				H = v(2, 0, 14),
				wings = HALF,
			}),
			say = "hum",
		},
		{ 1.0, ready("smile") },
	})

	-- ─── Won, and not ────────────────────────────────────────────────────────────────

	act("wonstar", 2.2, {
		{
			0,
			P({
				S = v(-20, 0, 20),
				E = 50,
				H = v(80, 0, 14),
				K = -108,
				A = 26,
				w = -26,
				n = 14,
				hand = FIST,
				face = "surprised",
				quick = 34,
			}),
			press = 0.3,
		},
		{
			0.2,
			P({
				S = v(146, 0, 52),
				E = 0,
				H = v(0, 0, 44),
				K = 0,
				A = -10,
				w = 12,
				n = 20,
				hand = 0,
				face = "joy",
				quick = 34,
				damp = 0.45,
				wings = OPEN,
			}),
			hop = { 2.6, 0.62, 0.7 },
			say = "yes",
		},
		{
			0.84,
			P({
				S = v(60, 0, 30),
				E = 90,
				H = v(40, 0, 16),
				K = -58,
				A = 18,
				w = -10,
				n = 10,
				hand = FIST,
				face = "laugh",
				quick = 24,
			}),
		},
		{
			1.0,
			P({
				S = v(150, 0, 40),
				E = 0,
				H = v(0, 0, 34),
				A = -12,
				w = 12,
				n = 20,
				hand = 0,
				face = "laugh",
				quick = 30,
				wings = OPEN,
			}),
			hop = { 1.5, 0.5, 0.5 },
		},
		{
			1.6,
			P({
				S = v(-14, 0, 46),
				E = 92,
				w = 8,
				n = 6,
				H = v(4, 0, 18),
				hand = FIST,
				face = "laugh",
				quick = 16,
				wings = OPEN,
			}),
		},
	})
	act("wonfist", 2.0, {
		{
			0,
			P({
				rs = v(-46, 0, 22),
				re = 104,
				ls = v(40, 0, -16),
				le = 70,
				w = v(-22, -34, 0),
				n = v(8, 24, 0),
				rh = v(-18, 0, 10),
				rk = -24,
				lh = v(44, 0, -8),
				lk = -60,
				hand = FIST,
				face = "effort",
				quick = 32,
			}),
		},
		{
			0.22,
			P({
				rs = v(174, 0, 10),
				re = 4,
				ls = v(-22, 0, -30),
				le = 80,
				w = v(14, 24, 6),
				n = v(24, -10, 0),
				rh = v(66, 0, 8),
				rk = -96,
				lh = v(-8, 0, -6),
				la = -30,
				hand = FIST,
				face = "shout",
				quick = 36,
				damp = 0.45,
				wings = OPEN,
			}),
			hop = { 1.9, 0.55, 0.8 },
			say = "yes",
		},
		{
			0.9,
			P({
				rs = v(64, 0, 20),
				re = 116,
				ls = v(-14, 0, -44),
				le = 92,
				w = v(6, -8, 0),
				n = 6,
				H = v(10, 0, 18),
				K = -16,
				hand = FIST,
				face = "smug",
				quick = 18,
				wings = OPEN,
			}),
			press = 0.3,
		},
	}, { left = { "hip", 1.05, 2 } })
	act("wontwirl", 2.1, {
		{
			0,
			P({
				ls = v(90, 0, 30),
				le = 60,
				rs = v(20, 0, 80),
				re = 20,
				w = v(4, -30, 0),
				H = v(24, 0, 8),
				K = -34,
				A = 10,
				hand = 0.3,
				face = "happy",
				quick = 26,
			}),
		},
		{
			0.16,
			P({
				S = v(30, 0, 88),
				E = 10,
				w = 6,
				n = 10,
				rh = v(40, 0, 4),
				rk = -100,
				A = -30,
				hand = 0,
				face = "joy",
				quick = 26,
				wings = OPEN,
			}),
			spin = { 720, 0.95 },
			say = "whirl",
		},
		{
			1.12,
			P({
				rs = v(94, 0, -2),
				re = 0,
				ls = v(-14, 0, -46),
				le = 92,
				w = v(-6, 14, 4),
				n = v(6, -10, 8),
				rh = v(24, 0, 12),
				rk = -28,
				lh = v(-8, 0, -10),
				hand = { FIST, ONE },
				face = "wink",
				quick = 34,
				damp = 0.45,
				wings = OPEN,
			}),
			press = 0.45,
			say = "step",
		},
	}, { left = { "hip", 1.2, 2.1 } })
	act("wonbow", 2.4, {
		{
			0,
			P({
				rs = v(150, 0, 60),
				re = 10,
				ls = v(10, 0, -50),
				le = 70,
				w = 10,
				n = 14,
				H = v(0, 0, 10),
				hand = 0,
				face = "smile",
				quick = 20,
				wings = OPEN,
			}),
		},
		{
			0.4,
			P({
				rs = v(60, 0, -30),
				re = 78,
				ls = v(-34, 0, -60),
				le = 14,
				w = -58,
				n = 6,
				rh = v(28, 0, 4),
				rk = -8,
				lh = v(-26, 0, -10),
				lk = -20,
				hand = 0.1,
				face = "calm",
				quick = 13,
				wings = { up = 34, sweep = 10, bend = 10, beat = 0, pace = 1, flat = 0.4 },
			}),
		},
		{
			1.5,
			P({
				S = v(70, 0, 72),
				E = 8,
				W = v(-30),
				w = 12,
				n = 12,
				H = v(0, 0, 10),
				hand = 0,
				face = "joy",
				quick = 16,
				wings = OPEN,
			}),
			say = "yes",
		},
	}, { right = { "heart", 0.5, 1.45 } })
	act("wonslide", 2.3, {
		{
			0,
			P({
				S = v(-40, 0, 30),
				E = 70,
				H = v(40, 0, 10),
				K = -60,
				w = -20,
				n = 14,
				hand = FIST,
				face = "effort",
				quick = 30,
			}),
		},
		{
			0.18,
			P({
				S = v(20, 0, 60),
				E = 96,
				H = v(-6, 0, 26),
				K = -112,
				A = -30,
				w = 34,
				n = 30,
				hand = FIST,
				face = "shout",
				quick = 26,
				damp = 0.5,
				wings = OPEN,
			}),
			press = 0.2,
			say = "slide",
		},
		{
			1.0,
			P({
				S = v(158, 0, 36),
				E = 6,
				H = v(-6, 0, 26),
				K = -112,
				A = -30,
				w = 30,
				n = 30,
				hand = FIST,
				face = "laugh",
				quick = 22,
				damp = 0.45,
				wings = OPEN,
			}),
			say = "yes",
		},
	})
	act("wonlaugh", 2.2, {
		{
			0,
			P({
				S = v(150, 0, 34),
				E = 20,
				w = 14,
				n = 20,
				H = v(0, 0, 16),
				A = -14,
				hand = 0,
				face = "surprised",
				quick = 30,
				wings = OPEN,
			}),
			hop = { 0.5, 0.3, 0.4 },
		},
		{
			0.42,
			P({
				S = v(38, 0, 4),
				E = 96,
				w = -16,
				n = 10,
				H = v(30, 0, 14),
				K = -46,
				A = 16,
				hand = 0.3,
				face = "laugh",
				quick = 22,
				move = function(t, add)
					local b = abs(sin(t * 13))
					add("waist", 12 * b)
					add("neck", 14 * b)
					add("high", 0.05 * b)
				end,
			}),
			say = "yes",
		},
	}, { left = { "belly", 0.5, 2.2 }, right = { "belly", 0.5, 2.2 } })

	-- Nobody is angry with anybody here: she laughs at herself, and then the arms go open for whoever sits there and is small now.
	act("lostlaugh", 2.4, {
		{
			0,
			P({
				S = v(60, 0, 60),
				E = 60,
				w = 12,
				n = 10,
				hand = 0,
				face = "surprised",
				quick = 34,
				H = v(14, 0, 14),
				K = -20,
			}),
			press = 0.4,
		},
		{
			0.34,
			P({
				rs = v(118, 0, 40),
				re = 122,
				ls = v(8, 0, -30),
				le = 40,
				w = v(-6, 0, -6),
				n = v(-8, 0, 10),
				H = v(10, 0, 10),
				K = -14,
				hand = { 0, 0.3 },
				face = "laugh",
				quick = 18,
				move = function(t, add)
					add("rightwrist", 0, 0, 14 * sin(t * 22))
					add("waist", 3 * abs(sin(t * 9)))
				end,
			}),
			face = "laugh",
		},
		{
			1.3,
			P({
				S = v(62, 0, 46),
				E = 14,
				W = v(-20),
				H = v(64, 0, 16),
				K = -92,
				A = 26,
				w = -18,
				n = 16,
				hand = 0,
				face = "smile",
				quick = 15,
				wings = OPEN,
			}),
			say = "heart",
		},
	})
	act("lostsit", 2.4, {
		{
			0,
			P({
				S = v(70, 0, 50),
				E = 30,
				w = 16,
				n = 12,
				hand = 0,
				face = "surprised",
				quick = 34,
				H = v(30, 0, 14),
				K = -30,
			}),
		},
		{
			0.22,
			P({
				S = v(-46, 0, 30),
				E = 6,
				W = v(50),
				H = v(92, 0, 20),
				K = -14,
				A = 10,
				w = 20,
				n = 8,
				tilt = 14,
				hand = 0,
				face = "dizzy",
				quick = 24,
				damp = 0.5,
			}),
			press = 0.5,
			say = "land",
		},
		{
			1.0,
			P({
				S = v(-42, 0, 26),
				E = 8,
				W = v(46),
				H = v(92, 0, 20),
				K = -20,
				A = 14,
				w = 16,
				n = 20,
				tilt = 14,
				hand = 0,
				face = "laugh",
				quick = 18,
				move = function(t, add)
					add("waist", 5 * abs(sin(t * 12)))
					add("neck", 7 * abs(sin(t * 12)))
				end,
			}),
		},
		{
			1.75,
			P({
				S = v(64, 0, 40),
				E = 16,
				W = v(-20),
				H = v(92, 0, 24),
				K = -30,
				A = 14,
				w = -6,
				n = 12,
				tilt = 6,
				hand = 0,
				face = "smile",
				quick = 16,
			}),
			say = "heart",
		},
	})

	-- ─── Feelings of the wheel that nobody had yet ───────────────────────────────────

	-- Help!: one paw as high as it goes, on her toes, and the other one at her mouth: everybody can see it from the rope.
	local function up(more: any): any
		return P({
			rs = v(4, 0, 158),
			re = v(4),
			ls = v(80, 0, 14),
			le = v(98, 0, -8),
			lw = v(0, 0, 10),
			w = v(-4, 0, 15),
			n = v(14, 0, 9),
			A = -26,
			quick = 24,
			hand = 0,
			face = more.face,
			move = function(t, add)
				add("rightwrist", 0, 0, 24 * sin(t * 11))
				add("rightelbow", 0, 0, 9 * sin(t * 11 + 0.5))
				add("waist", 0, 0, 2.5 * sin(t * 5.5))
			end,
		})
	end
	act("help", 3, {
		{
			0,
			P({
				S = v(20, 0, 24),
				E = 70,
				w = -14,
				n = -6,
				K = -34,
				H = v(24, 0, 4),
				A = 12,
				hand = 0.6,
				face = "o",
				quick = 20,
			}),
		},
		{ 0.22, up({ face = "shout" }), say = "call" },
		{ 1.3, up({ face = "surprised" }) },
		{ 1.75, up({ face = "shout" }), say = "call" },
		{ 2.65, ready("smile") },
	})
	-- Hide: hands over her ears, eyes shut, and she shakes her head: nothing gets in.
	act("hide", 2.4, {
		{
			0,
			P({ S = v(60, 0, 70), E = v(110, 0, 0), w = -8, n = -4, hand = 0, face = "open", quick = 18 }),
		},
		{
			0.24,
			P({
				S = v(50, 0, 152),
				E = v(70, 0, 18),
				w = -12,
				n = -10,
				K = -12,
				H = v(8, 0, 2),
				A = 4,
				hand = 0.08,
				face = "squeeze",
				quick = 26,
				move = function(t, add)
					add("neck", 0, 13 * sin(t * 9), 0)
					add("waist", 0, -5 * sin(t * 9 - 0.6), 0)
				end,
			}),
			press = 0.1,
			say = "pat",
		},
		{ 1.95, ready("smile") },
	})

	-- Sorry: small, both hands together, and one eye looks up whether it is all right again.
	act("sorry", 2.3, {
		{
			0,
			P({
				S = v(70, 0, -14),
				E = 78,
				w = -30,
				n = -14,
				H = v(14, 0, 2),
				K = -22,
				A = 8,
				hand = 0.1,
				face = "sad",
				quick = 18,
				wings = { up = -16, sweep = 26, bend = 20, beat = 0, pace = 1, flat = 0.2 },
			}),
			press = 0.15,
		},
		{
			0.95,
			P({
				S = v(76, 0, -14),
				E = 82,
				w = v(-14, 0, 6),
				n = v(8, 0, 12),
				H = v(10, 0, 2),
				K = -16,
				A = 6,
				hand = 0.1,
				face = "shy",
				quick = 12,
			}),
		},
		{ 1.7, ready("smile") },
	})
	-- Sleep: down on the ground, her cheek on her hands, and her back goes up and down.
	act("doze", 8, {
		{
			0,
			P({
				S = v(120, 0, 36),
				E = 60,
				w = 14,
				n = 18,
				H = v(4, 0, 10),
				hand = 0.2,
				face = "yawn",
				quick = 12,
			}),
			say = "hum",
		},
		{ 1.1, ROWS.nap, press = 0.2 },
	})

	local POWER = {}
	for name in ACTS do
		local id = string.match(name, "^power(%l%l+)$")
		if id then
			POWER[id] = name
		end
	end
	return {
		SIZE = { "callkitten", "callhorse", "callhouse", "callhill" },
		POWER = POWER,
		WON = { "wonstar", "wonfist", "wontwirl", "wonbow", "wonslide", "wonlaugh" },
		LOST = { "lostlaugh", "lostsit" },
		TOUCH = TOUCH,
		Ready = ready,
	}
end
