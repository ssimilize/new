--!native
--[[
	Poses: how she stands and moves. Pure numbers; the same for the screen, the specs and the workshop.

		local mover = Poses.new()
		mover:Set(name, share?)        blends by itself, with a little too much of it at the end, as a body does
		mover:Step(dt)
		mover.angles                   { [joint] = Vector3 in degrees }: for Figure.solve
		mover:Root(feet, laid?) -> CFrame     where the root stands: the lower foot (or knee) is on the ground, or she floats
		mover.wings                    { up, sweep, bend, beat, pace, flat }: see Sway
		mover.hands                    { [-1] = left, [1] = right }: Vector3 of front fingers, last finger, thumb: 0 open,
		                               1 closed, 2 at rest (a mitten): see Sway
		mover.face                     the look that goes with the pose, or nil
		Poses.ROWS[name]               add one: a row is all it needs
		Poses.ACTS[name]               a small scene of rows, one after the other (Acts, Dances): Set(name) plays it as well
		Poses.seconds(name) -> number?      how long an act takes; nil for a pose, math.huge for one that goes round
		Poses.Styles, Poses.Acts            ways to stand, go and fly; what there is of scenes and dances
		Poses.Stances.LIST                  poses held for a picture
		Poses.Rides                         on a monster in four sizes, and thrown up and down by a pop (Hero/Ride)
		Poses.Feet                          off her monster and on again, and down from a hill on wings (Hero/Feet)
		Poses.Jobs                          the twelve jobs, shown by hand
		Poses.Holds                         a kitten in her arms, eight games, a sneeze
		Poses.Calls                         behind her monster in a fight: four sizes, twelve powers, won and not
		Poses.Deeds                         what her hands do meanwhile: pull light, pour it (Hero/Deed)
		Poses.Fond                          on the ground beside her own monster: she strokes it, in four sizes
		Poses.with(row, more) -> row        a row like another one; .mirror(row) -> row   left for right

	What a body has that numbers have not. All of it comes by itself; a mover without a holder who tells it these moves as before:
		mover.Speed = studs a second   how fast she goes over the ground: her steps are as long as the way (rows with `pace`)
		mover.Lean = Vector2           degrees her body leans, over her feet: forward, and to her right
		mover:Press(much)              her weight comes down (0.3 a step, 1 a fall): knees give way, she rises again, a little too far
		mover.Hold = true              she has something in her right hand: while she stands, walks and runs she holds it up before
		                               her; in everything else her arm does what it does
		mover.Low = 0..1               how far she crouches for as long as it is said
		mover.Back = studs             somebody pushes her so far back from the place she stands on
		mover.Clock = seconds          a time all players share: who dances the same dance then dances it in the same beat
		mover.Said = fn(word, key)     what an act wants heard or seen: "step" "stomp" "clap" "land" ...
		mover.plain = true             without what comes late (hands after arms, head after back): for heroes far away

	A row: hand = 2 (default): it rests, a small closed mitten; or 0..1, how far closed, for poses that need fingers or a
	fist; or { left, right }, each a number or Vector3 (two fingers up = 0, 1, 1); arm = { forward, out } elbow, leg = { forward, out } knee, foot, waist, neck: degrees for both sides; more = { [joint] =
	Vector3 } for one of them. Forward and out are plus; waist and neck: plus is back and up. tilt = the whole body, minus is
	on her belly, head first; roll = onto her left side. ground = false: in the air, `high` studs up. ahead = her hips so many studs
	before the place she stands on (minus: behind it, for all fours). quick = how fast she gets there.
	damp = how soon she is still there (0.62; 1 = no swing). before = seconds of winding up the other way first. pace = the
	speed on the ground its steps are drawn for.
	move(t, add, share) adds what never stands still: add(joint, x, y, z), add("tilt", x), add("high", studs).
]]

local Figure = require(script.Parent.Figure)

type Any = any

local Poses = {}
Poses.__index = Poses

local sin, cos, abs, max, min, exp = math.sin, math.cos, math.abs, math.max, math.min, math.exp

local function v(x: number, y: number?, z: number?): Vector3
	return Vector3.new(x, y or 0, z or 0)
end

local BENDS = {
	"waist",
	"neck",
	"leftshoulder",
	"rightshoulder",
	"leftelbow",
	"rightelbow",
	"leftwrist",
	"rightwrist",
	"lefthip",
	"righthip",
	"leftknee",
	"rightknee",
	"leftankle",
	"rightankle",
}

local FOLDED = { up = -20, sweep = 6, bend = -10, beat = 2.5, pace = 1.6, flat = 0 }
local HALF = { up = -2, sweep = 12, bend = -3, beat = 6, pace = 2.4, flat = 0 }
local OPEN = { up = 12, sweep = 6, bend = 4, beat = 5, pace = 2.2, flat = 0 }

local function breath(t: number, add: Any)
	local b = sin(t * 2.1)
	add("waist", 0.9 * b, 1.6 * sin(t * 0.9))
	add("neck", -1.2 * b, -2.2 * sin(t * 0.9 + 0.6), 1.2 * sin(t * 0.7))
	add("leftshoulder", 1.5 * sin(t * 2.1 - 0.5), 0, -1.6 * b)
	add("rightshoulder", 1.5 * sin(t * 2.1 - 0.5), 0, 1.6 * b)
end

local function hover(t: number, add: Any)
	add("high", 0.16 * sin(t * 2))
	add("tilt", 2 * sin(t * 2 + 1.2))
	add("leftshoulder", 4 * sin(t * 2 - 0.6), 0, -4 * sin(t * 2 - 0.3))
	add("rightshoulder", 4 * sin(t * 2 - 0.9), 0, 4 * sin(t * 2 - 0.5))
	add("lefthip", 4 * sin(t * 2 - 1.2))
	add("righthip", 4 * sin(t * 2 - 1.9))
	add("leftknee", -5 * (1 + sin(t * 2 - 1.8)))
	add("rightknee", -5 * (1 + sin(t * 2 - 2.5)))
end

local ROWS: { [string]: Any } = {
	-- Weight on one leg, the chest open, one fist loose: somebody who is about to do something.
	stand = {
		hand = 2,
		arm = { 2, 16 },
		elbow = 16,
		leg = { 0, 5 },
		neck = 2,
		quick = 15,
		wings = FOLDED,
		move = breath,
		more = {
			righthip = v(15, -20, 9),
			rightknee = v(-17),
			rightankle = v(2),
			lefthip = v(-2, 6, -3),
			waist = v(1, 9, -4),
			neck = v(2, -13, 7),
			leftshoulder = v(-10, 0, -21),
			rightshoulder = v(12, 0, 19),
			rightelbow = v(34),
		},
	},
	run = {
		hand = 2,
		arm = { 0, 12 },
		elbow = 82,
		leg = { 0, 2 },
		waist = -13,
		neck = 12,
		quick = 34,
		pace = 19,
		wings = HALF,
		face = "determined",
		move = function(t, add)
			local p = t * 13.5
			local s, c = sin(p), cos(p)
			add("righthip", 12 + 50 * s)
			add("lefthip", 12 - 50 * s)
			add("rightknee", -34 - 44 * c)
			add("leftknee", -34 + 44 * c)
			add("rightankle", 14 * s)
			add("leftankle", -14 * s)
			add("rightshoulder", -52 * s, 0, 4)
			add("leftshoulder", 52 * s, 0, -4)
			add("rightelbow", -16 * s)
			add("leftelbow", 16 * s)
			add("waist", 3 * abs(c), -9 * s, 3 * s)
			add("neck", -2 * abs(c), 8 * s, -2 * s)
			add("high", 0.3 * abs(c) ^ 1.4)
		end,
	},
	-- Off the ground, one fist up, one knee up.
	hop = {
		hand = { 0.4, 1 },
		arm = { 10, 40 },
		elbow = 40,
		leg = { 0, 6 },
		ground = false,
		high = 0.5,
		waist = 8,
		neck = 14,
		foot = -28,
		quick = 24,
		wings = OPEN,
		face = "joy",
		more = {
			rightshoulder = v(-20, 0, 114),
			rightelbow = v(4, 0, 40),
			leftshoulder = v(-24, 0, -44),
			leftelbow = v(58),
			lefthip = v(74, 0, -6),
			leftknee = v(-104),
			righthip = v(-14, 0, 6),
			rightknee = v(-24),
		},
		move = function(t, add)
			add("rightshoulder", 0, 0, 5 * sin(t * 9))
		end,
	},
	-- On the plank, before the big one lands.
	ready = {
		hand = 1,
		arm = { -22, 34 },
		elbow = 48,
		leg = { 52, 14 },
		knee = 84,
		foot = 32,
		waist = -30,
		neck = 40,
		quick = 20,
		wings = HALF,
		face = "determined",
		move = function(t, add)
			local b = sin(t * 7)
			add("waist", 2 * b)
			add("lefthip", 2.5 * b)
			add("righthip", 2.5 * b)
			add("leftknee", -5 * b)
			add("rightknee", -5 * b)
			add("leftankle", 2.5 * b)
			add("rightankle", 2.5 * b)
		end,
	},
	brace = {
		hand = 0.1,
		arm = { 44, 62 },
		elbow = 78,
		leg = { 46, 26 },
		knee = 82,
		foot = 36,
		waist = -20,
		neck = 22,
		quick = 26,
		more = {
			rightshoulder = v(-34, 0, 58),
			rightelbow = v(46),
			lefthip = v(66, 0, -22),
			leftknee = v(-74),
			leftankle = v(8),
			righthip = v(-6, -16, 24),
			rightknee = v(-52),
			rightankle = v(48),
		},
		wings = FOLDED,
		face = "dizzy",
		move = function(t, add)
			add("waist", 0.8 * sin(t * 41))
			add("neck", 1.2 * sin(t * 37))
			add("leftshoulder", 1.5 * sin(t * 43))
			add("rightshoulder", 1.5 * sin(t * 39))
		end,
	},
	-- One fist ahead, the other arm back, one knee drawn up: through the sky like a comet.
	fly = {
		hand = { 0.1, 1 },
		arm = { 0, 20 },
		elbow = 10,
		leg = { -12, 4 },
		knee = 8,
		ground = false,
		high = 0.9,
		tilt = -58, -- the chest up: the camera follows behind her, and her back is what she shows
		waist = 14,
		neck = 34,
		foot = -76,
		quick = 14,
		face = "determined",
		wings = { up = -10, sweep = 20, bend = -3, beat = 24, pace = 5.6, flat = 1 },
		more = {
			rightshoulder = v(138, 0, 26),
			rightelbow = v(12),
			leftshoulder = v(-44, 0, -26),
			leftelbow = v(14),
			lefthip = v(6, 0, -5),
			leftknee = v(-38),
		},
		move = function(t, add)
			local b = sin(t * 5.6)
			add("high", 0.14 * b)
			add("tilt", 1.6 * b, 0, 3 * sin(t * 1.7))
			add("righthip", 4 * sin(t * 5.6 - 1))
			add("rightknee", -5 - 5 * sin(t * 5.6 - 1.6))
			add("lefthip", 3 * sin(t * 5.6 - 0.8))
			add("leftshoulder", 5 * sin(t * 5.6 - 0.9))
			add("neck", -2 * b, 4 * sin(t * 1.7))
		end,
	},
	-- Head first, everything laid back.
	dive = {
		hand = 0.15,
		arm = { -30, 30 },
		elbow = 6,
		leg = { -6, 2 },
		ground = false,
		high = 1.4,
		tilt = -108,
		waist = 18,
		neck = 66,
		foot = -56,
		quick = 16,
		face = "determined",
		wings = { up = -34, sweep = 44, bend = -10, beat = 2, pace = 13, flat = 1 },
		move = function(t, add)
			add("lefthip", 4 * sin(t * 13))
			add("righthip", -4 * sin(t * 13))
			add("leftshoulder", 1.5 * sin(t * 17))
			add("rightshoulder", 1.5 * sin(t * 19))
		end,
	},
	tuck = {
		hand = 0.8,
		arm = { 62, 4 },
		elbow = 84,
		leg = { 122, 8 },
		knee = 130,
		ground = false,
		high = 0.9,
		waist = -40,
		neck = -22,
		foot = -10,
		quick = 26,
		wings = FOLDED,
		face = "joy",
	},
	-- Down on the belly, arms and legs rowing.
	fall = {
		hand = 0,
		arm = { 26, 112 },
		elbow = 36,
		leg = { -14, 24 },
		knee = 48,
		ground = false,
		high = 1,
		tilt = -58,
		waist = 16,
		neck = 38,
		foot = -26,
		quick = 14,
		face = "surprised",
		wings = { up = -4, sweep = 40, bend = 0, beat = 13, pace = 12, flat = 1 },
		move = function(t, add)
			add("leftshoulder", 20 * sin(t * 11), 0, 9 * cos(t * 11))
			add("rightshoulder", 20 * sin(t * 11 + 2), 0, 9 * cos(t * 11 + 2))
			add("lefthip", 14 * sin(t * 9))
			add("righthip", -14 * sin(t * 9))
			add("leftknee", 12 * sin(t * 9 + 1))
			add("rightknee", -12 * sin(t * 9 + 1))
		end,
	},
	-- Something bigger than she is, over the head.
	carry = {
		hand = 2,
		arm = { 0, 122 },
		elbow = 4,
		leg = { 20, 18 },
		knee = 42,
		foot = 22,
		waist = 4,
		neck = 10,
		quick = 18,
		wings = HALF,
		face = "determined",
		more = {
			leftelbow = v(6, 0, -16),
			rightelbow = v(6, 0, 16),
			leftwrist = v(0, 0, 38),
			rightwrist = v(0, 0, -38),
		},
		move = function(t, add)
			add("waist", 0, 0, 2.4 * sin(t * 3))
			add("leftshoulder", 2 * sin(t * 6))
			add("rightshoulder", 2 * sin(t * 6 + 1))
			add("neck", 0, 0, -2 * sin(t * 3))
		end,
	},
	-- Both hands around something that opens, leaning in.
	open = {
		hand = 0,
		arm = { 66, 8 },
		elbow = 38,
		leg = { 8, 12 },
		knee = 18,
		foot = 10,
		waist = -14,
		neck = 10,
		quick = 16,
		wings = HALF,
		face = "happy",
		move = function(t, add)
			add("leftelbow", 5 * sin(t * 5))
			add("rightelbow", 5 * sin(t * 5 + 1.4))
			breath(t, add)
		end,
	},
	-- One knee and one fist on the ground, the other arm thrown back, the eyes up.
	land = {
		hand = { 1, 0.1 },
		arm = { 40, 10 },
		elbow = 10,
		leg = { 90, 14 },
		knee = 104,
		foot = 14,
		waist = -46,
		neck = 58,
		quick = 30,
		face = "determined",
		wings = { up = 4, sweep = 26, bend = 6, beat = 3, pace = 2, flat = 0 },
		more = {
			rightshoulder = v(52, 0, 6),
			rightelbow = v(6),
			leftshoulder = v(-62, 0, -44),
			leftelbow = v(12),
			lefthip = v(104, 0, -26),
			leftknee = v(-112),
			leftankle = v(18),
			righthip = v(8, 0, 12),
			rightknee = v(-98),
			rightankle = v(-48),
		},
	},
	cheer = {
		hand = 1,
		arm = { -14, 128 },
		elbow = 0,
		leg = { 0, 10 },
		waist = 8,
		neck = 14,
		quick = 24,
		wings = OPEN,
		face = "joy",
		more = { leftelbow = v(6, 0, -24), rightelbow = v(6, 0, 24) },
		move = function(t, add)
			local p = t * 8.4
			local up = max(0, sin(p))
			local down = max(0, -sin(p))
			add("high", 0.75 * up)
			add("leftshoulder", 0, 0, 22 * down - 6 * up)
			add("rightshoulder", 0, 0, -22 * down + 6 * up)
			add("lefthip", 30 * down)
			add("righthip", 30 * down)
			add("leftknee", -58 * down - 34 * up)
			add("rightknee", -58 * down - 14 * up)
			add("leftankle", 27 * down - 20 * up)
			add("rightankle", 27 * down - 20 * up)
			add("waist", -12 * down)
			add("neck", 6 * down, 0, 5 * sin(p / 2))
		end,
	},
	-- In the air without hurry: one knee up, arms open.
	float = {
		hand = 0.12,
		arm = { 14, 48 },
		elbow = 26,
		leg = { 8, 6 },
		knee = 22,
		ground = false,
		high = 0.7,
		tilt = -6,
		waist = 4,
		neck = 8,
		foot = -40,
		quick = 9,
		move = hover,
		face = "happy",
		wings = { up = 10, sweep = 16, bend = 4, beat = 13, pace = 3.2, flat = 0.4 },
		more = { lefthip = v(44, 0, -8), leftknee = v(-84), rightknee = v(-12) },
	},
	-- Awake: fists low, chest out, the ground lets go of her.
	power = {
		hand = 1,
		arm = { -26, 52 },
		elbow = 46,
		leg = { 14, 20 },
		knee = 44,
		ground = false,
		high = 0.8,
		waist = 18,
		neck = 2,
		foot = -34,
		quick = 20,
		face = "power",
		wings = { up = 3, sweep = -10, bend = 1, beat = 6, pace = 3, flat = 0 },
		move = function(t, add)
			hover(t, add)
			add("leftshoulder", 0.8 * sin(t * 47))
			add("rightshoulder", 0.8 * sin(t * 43))
		end,
	},
	-- Everything pulled together, just before it breaks out.
	gather = {
		hand = 0.1,
		arm = { 34, -14 },
		elbow = 74,
		leg = { 34, 10 },
		knee = 58,
		ground = false,
		high = 0.45,
		waist = -20,
		neck = -16,
		foot = -16,
		quick = 12,
		face = "blink",
		wings = { up = -26, sweep = -40, bend = -15, beat = 1, pace = 9, flat = 0 },
		move = function(t, add)
			add("waist", 0.9 * sin(t * 33))
			add("neck", 0.9 * sin(t * 29))
		end,
	},
	wave = {
		hand = { 0.9, 0 },
		arm = { 2, 16 },
		elbow = 16,
		leg = { 0, 5 },
		neck = 4,
		quick = 18,
		wings = FOLDED,
		face = "joy",
		more = {
			rightshoulder = v(-10, 0, 104),
			rightelbow = v(4, 0, 8),
			waist = v(1, 4, -8),
			neck = v(4, 0, -7),
			lefthip = v(8, 0, -6),
			leftknee = v(-10),
		},
		move = function(t, add)
			breath(t, add)
			add("rightshoulder", 0, 0, 7 * sin(t * 11))
			add("rightelbow", 0, 0, 18 * sin(t * 11 - 0.6))
			add("rightwrist", 0, 0, 14 * sin(t * 11 - 1.3))
		end,
	},
	-- The picture everybody wants of themselves: hand on the hip, two fingers up, a wink.
	star = {
		hand = { 1, v(0, 1, 1) },
		arm = { 0, 16 },
		elbow = 16,
		leg = { 0, 9 },
		neck = 4,
		quick = 20,
		wings = OPEN,
		face = "wink",
		move = breath,
		more = {
			rightshoulder = v(-20, 0, 90),
			rightelbow = v(4, 0, 46),
			rightwrist = v(0, 0, -10),
			leftshoulder = v(-16, 0, -50),
			leftelbow = v(20, 0, 84),
			waist = v(4, -8, 6),
			neck = v(4, 6, -12),
			righthip = v(16, -12, 8),
			rightknee = v(-34),
			rightankle = v(-22),
		},
	},
	-- On something: the root is on the seat, the legs hang over its edge and dangle.
	sit = {
		hand = 2,
		arm = { 22, 24 },
		elbow = 26,
		leg = { 80, 15 },
		knee = 6,
		ground = false,
		high = -1.3, -- on the floor or on a bench: her legs lie in front of her
		waist = -4,
		neck = 6,
		foot = 4,
		wings = HALF,
		face = "happy",
		move = function(t, add)
			breath(t, add)
			add("leftankle", 14 * sin(t * 3.4))
			add("rightankle", 14 * sin(t * 3.4 + 2.2))
			add("neck", 0, 7 * sin(t * 0.8))
		end,
	},

	-- ── For the flight: who places her there lays her down himself (Root, laid) ──

	-- On top of an egg, arms and legs around it, the eyes ahead.
	clasp = {
		hand = 2,
		arm = { 74, 30 },
		elbow = 38,
		leg = { 48, 34 },
		knee = 76,
		ground = false,
		high = 0.3,
		waist = -12,
		neck = 46,
		quick = 16,
		wings = { up = -6, sweep = 24, bend = -4, beat = 18, pace = 7, flat = 1 },
		face = "joy",
		move = function(t, add)
			add("neck", 2 * sin(t * 4), 5 * sin(t * 1.7))
			add("leftknee", 5 * sin(t * 6))
			add("rightknee", -5 * sin(t * 6))
		end,
	},
	-- Everything wide open against the air, just before the ground.
	flare = {
		hand = 0,
		arm = { -6, 116 },
		elbow = 10,
		leg = { 24, 12 },
		knee = 36,
		ground = false,
		high = 0.3,
		neck = 14,
		foot = -18,
		quick = 18,
		wings = { up = 16, sweep = -8, bend = 6, beat = 16, pace = 11, flat = 0.3 },
		face = "surprised",
		move = function(t, add)
			add("leftshoulder", 0, 0, 5 * sin(t * 13))
			add("rightshoulder", 0, 0, 5 * sin(t * 13 + 1))
		end,
	},
	-- An egg floats down: both arms up to it.
	reach = {
		hand = 0,
		arm = { 130, 24 },
		elbow = 18,
		leg = { 14, 8 },
		knee = 30,
		ground = false,
		high = 0.3,
		neck = 32,
		foot = -28,
		quick = 13,
		wings = HALF,
		face = "joy",
	},
	hug = {
		hand = 0.25,
		arm = { 74, -2 },
		elbow = 62,
		leg = { 34, 8 },
		knee = 60,
		ground = false,
		high = 0.3,
		waist = -8,
		neck = -10,
		foot = -18,
		quick = 15,
		wings = { up = -6, sweep = -12, bend = -8, beat = 3, pace = 3, flat = 0 },
		face = "joy",
	},
	-- Six ways through a floor.
	fist = {
		hand = { 0.9, 1 },
		arm = { -14, 16 },
		elbow = 34,
		leg = { -8, 4 },
		knee = 10,
		ground = false,
		high = 0.3,
		neck = 24,
		foot = -50,
		quick = 26,
		wings = { up = -8, sweep = 24, bend = -4, beat = 5, pace = 12, flat = 1 },
		face = "power",
		more = {
			rightshoulder = v(-20, 0, 128),
			rightelbow = v(6, 0, 18),
			lefthip = v(24, 0, -4),
			leftknee = v(-74),
		},
	},
	arrow = {
		hand = 0.1,
		arm = { -20, 130 }, -- past the big head, not through it
		elbow = 4,
		leg = { -4, 1 },
		knee = 2,
		ground = false,
		high = 0.3,
		neck = 10,
		foot = -56,
		quick = 26,
		wings = { up = -34, sweep = 50, bend = -10, beat = 1, pace = 14, flat = 1 },
		face = "determined",
		more = { leftelbow = v(6, 0, -22), rightelbow = v(6, 0, 22) },
	},
	stuck = {
		hand = 0,
		arm = { 58, 92 },
		elbow = 56,
		leg = { 10, 28 },
		knee = 42,
		ground = false,
		high = 0.3,
		waist = 14,
		neck = 28,
		quick = 22,
		wings = { up = 8, sweep = 0, bend = 6, beat = 22, pace = 22, flat = 0.4 },
		face = "surprised",
		move = function(t, add)
			for side, sign in { left = -1, right = 1 } do
				add(side .. "shoulder", 14 * sin(t * 19 + sign), 0, 8 * sin(t * 17))
				add(side .. "hip", 16 * sign * sin(t * 18))
				add(side .. "knee", 18 * sin(t * 18 + sign))
			end
		end,
	},
	knock = {
		hand = { 0.5, 1 },
		arm = { 4, 12 },
		elbow = 22,
		leg = { 4, 3 },
		knee = 8,
		ground = false,
		high = 0.3,
		neck = 10,
		quick = 22,
		wings = HALF,
		face = "happy",
		more = { rightshoulder = v(100, 0, 40), rightelbow = v(70) },
		move = function(t, add)
			add("rightelbow", 26 * max(0, sin(t * 16)))
		end,
	},
	hide = {
		hand = 0.4,
		arm = { 128, -6 },
		elbow = 104,
		leg = { 86, 6 },
		knee = 112,
		ground = false,
		high = 0.3,
		waist = -30,
		neck = -16,
		foot = 18,
		quick = 24,
		wings = { up = -10, sweep = -46, bend = -14, beat = 1, pace = 8, flat = 0 },
		face = "surprised",
	},
}

Poses.ROWS = ROWS
Poses.BENDS = BENDS
Poses.ACTS = {} :: { [string]: Any }

local function merge(row: Any, more: Any): Any
	local out = table.clone(row)
	for key, value in more do
		out[key] = value
	end
	if more.more and row.more then
		out.more = table.clone(row.more)
		for joint, turn in more.more do
			out.more[joint] = turn
		end
	end
	return out
end

-- A row like another one: what is said wins, `more` joint by joint.
function Poses.with(row: Any, more: Any): Any
	return merge(if type(row) == "string" then ROWS[row] else row, more)
end

-- Left for right.
function Poses.mirror(source: Any): Any
	local row = if type(source) == "string" then ROWS[source] else source
	local out = table.clone(row)
	local function other(joint: string): (string, boolean)
		if string.sub(joint, 1, 4) == "left" then
			return "right" .. string.sub(joint, 5), true
		elseif string.sub(joint, 1, 5) == "right" then
			return "left" .. string.sub(joint, 6), true
		end
		return joint, false
	end
	local hand = row.hand
	if type(hand) == "table" then
		out.hand = { hand[2], hand[1] }
	end
	if row.more then
		out.more = {}
		for joint, turn in row.more do
			out.more[(other(joint))] = v(turn.X, -turn.Y, -turn.Z)
		end
	end
	local move = row.move
	if move then
		function out.move(t: number, add: Any, share: number)
			move(t, function(joint: string, x: number, y: number?, z: number?)
				add((other(joint)), x, -(y or 0), -(z or 0))
			end, share)
		end
	end
	return out
end

function Poses.seconds(name: string): number?
	local act = Poses.ACTS[name]
	return if not act then nil elseif act.loop then math.huge else act.seconds
end

local ready: { [Any]: Any } = {}
local function row(name: any): Any
	local source = if type(name) == "table" then name else ROWS[name] or ROWS.stand
	local out = ready[source]
	if out then
		return out
	end
	local hand = source.hand or 2
	local function grip(one: any): Vector3
		return if type(one) == "number" then v(one, one, one) else one
	end
	out = {
		source = source,
		tilt = source.tilt or 0,
		roll = source.roll or 0,
		high = source.high or 0,
		ahead = source.ahead or 0,
		ground = source.ground ~= false,
		quick = source.quick or 16,
		damp = source.damp or 0.62,
		before = source.before,
		wings = source.wings or FOLDED,
		hands = {
			[-1] = grip(if type(hand) == "table" then hand[1] else hand),
			[1] = grip(if type(hand) == "table" then hand[2] else hand),
		},
	}
	local function both(joint: string, x: number, z: number?)
		out["left" .. joint], out["right" .. joint] = v(x, 0, -(z or 0)), v(x, 0, z or 0)
	end
	out.waist, out.neck = v(source.waist or 0), v(source.neck or 0)
	both("shoulder", source.arm[1], source.arm[2])
	both("elbow", source.elbow or 8)
	both("wrist", source.wrist or 0)
	both("hip", source.leg[1], source.leg[2] or 3)
	both("knee", -(source.knee or 0))
	both("ankle", source.foot or 0)
	for joint, turn in source.more or {} do
		out[joint] = turn
	end
	ready[source] = out
	return out
end

local WINGS = { "up", "sweep", "bend", "beat", "pace", "flat" }

--[[
	What comes late: the lower arm after the upper one, the hand after both, the head after the back. A joint stays behind the
	swing of the one above it (share = seconds of it), is caught by a soft spring and goes a little too far when that one stops.
]]
local LATE: { { joint: string, above: { string }, share: number, most: number, quick: number, damp: number } } =
	{}
for _, side in { "left", "right" } do
	table.insert(LATE, {
		joint = side .. "elbow",
		above = { side .. "shoulder" },
		share = 0.022,
		most = 26,
		quick = 19,
		damp = 0.4,
	})
	table.insert(LATE, {
		joint = side .. "wrist",
		above = { side .. "shoulder", side .. "elbow" },
		share = 0.032,
		most = 38,
		quick = 17,
		damp = 0.32,
	})
	table.insert(LATE, {
		joint = side .. "ankle",
		above = { side .. "hip", side .. "knee" },
		share = 0.012,
		most = 16,
		quick = 24,
		damp = 0.5,
	})
end
table.insert(LATE, { joint = "neck", above = { "waist" }, share = 0.07, most = 14, quick = 13, damp = 0.42 })

-- Her weight on her knees: 1 = as deep as she goes. The three of a leg cancel out, so her soles stay flat.
local DOWN = {
	lefthip = v(44, 0, -7),
	righthip = v(44, 0, 7),
	leftknee = v(-86),
	rightknee = v(-86),
	leftankle = v(42),
	rightankle = v(42),
	waist = v(-17),
	neck = v(13),
	leftshoulder = v(-14, 0, -30),
	rightshoulder = v(-14, 0, 30),
	leftelbow = v(20),
	rightelbow = v(20),
}
-- And what comes after it: up on her toes, long and light.
local UP = {
	leftankle = v(-34),
	rightankle = v(-34),
	waist = v(7),
	neck = v(8),
	leftshoulder = v(-6, 0, -14),
	rightshoulder = v(-6, 0, 14),
}
-- The arm that holds a thing: the lower arm level before her, the fist upright.
local HOLD = { rightshoulder = v(10, -40, 34), rightelbow = v(71), rightwrist = v(0, -80, 0) }
local HOLDS: { [string]: boolean } = {
	stand = true,
	walk = true,
	run = true,
	ready = true,
	standspring = true,
	standcool = true,
	standproud = true,
	standshy = true,
	standguard = true,
	standwobble = true,
	walkskip = true,
	runskip = true,
	walkmarch = true,
	runmarch = true,
	walkpenguin = true,
	runpenguin = true,
	walkglide = true,
	runglide = true,
	walkbunny = true,
	runbunny = true,
	walkdream = true,
	rundream = true,
}
local held: { [Any]: boolean } = {}
local function holding(now: Any): boolean
	local source = now.source
	local known = held[source]
	if known == nil then
		known = false
		for name in HOLDS do
			known = known or ROWS[name] == source
		end
		held[source] = known
	end
	return known
end
local HEAVY, SOFT = 13.5, 0.33 -- how fast she comes up again, and how soon she is still
local WINDING = 0.16 -- of the way to the new pose she goes back first
local LEANS, WOBBLE = 11, 0.5

function Poses.new(name: string?): Any
	local first = row(name or "stand")
	local self = setmetatable({
		name = name or "stand",
		face = first.source.face,
		angles = {},
		wings = table.clone(first.wings),
		hands = table.clone(first.hands),
		tilt = 0,
		roll = 0,
		high = 0,
		ahead = 0,
		yaw = 0,
		time = 0,
		Lean = Vector2.zero,
		Low = 0,
		Back = 0,
		lean = Vector2.zero,
		_leaning = Vector2.zero,
		_low = 0,
		_back = 0,
		_press = 0,
		_pressing = 0,
		_row = first,
		_share = 1,
		_speed = {},
		_still = {},
		_add = {},
		_last = {},
		_swing = {},
		_late = {},
		_catch = {},
		_ground = if first.ground then 1 else 0,
	}, Poses)
	for _, joint in BENDS do
		self._still[joint], self._speed[joint] = first[joint], Vector3.zero
		self.angles[joint], self._swing[joint] = first[joint], Vector3.zero
	end
	for i in LATE do
		self._late[i], self._catch[i] = Vector3.zero, Vector3.zero
	end
	self._still.tilt, self._still.high = v(first.tilt), v(first.high, first.ahead)
	self._speed.tilt, self._speed.high = Vector3.zero, Vector3.zero
	self.tilt, self.high, self.ahead = first.tilt, first.high, first.ahead
	self:Step(0)
	return self
end

-- share: how much of it (0 = standing).
function Poses:Set(name: string, share: number?)
	if self.name == name and self._share == (share or 1) then
		return
	end
	local act = Poses.ACTS[name]
	if self.name ~= name or not act then
		self._act = nil
	end
	if self.name ~= name and act then
		self._act = { row = act, time = 0, next = 1 }
		self.name, self._share = name, share or 1
		if act.beat and self.Clock then
			-- Somebody dances it already: into the same bar.
			local time = self.Clock % act.seconds
			self._act.time = time
			while act.keys[self._act.next + 1] and act.keys[self._act.next + 1][1] <= time do
				self._act.next += 1
			end
		end
		self:_play(0)
		local key = act.keys[self._act.next - 1]
		self.time = if key then self._act.time - key[1] else 0
		return
	end
	self:_to(name, share or 1)
	self.name = name
end

-- From here on this row, whatever the act is called.
function Poses:_to(name: Any, share: number)
	local now = row(name)
	if self._row ~= now then
		self._was, self._wasTime, self._fade = self._row, self.time, 1
		self.time = 0
		self._winding = if share == 1 then now.before else nil
		if self._winding then
			self._from = table.clone(self._still)
		end
	end
	self._share, self._row = share, now
	self.face = now.source.face
end

function Poses:Press(much: number)
	self._pressing += much * HEAVY * 1.35
end

-- An act: its keys, one after the other.
function Poses:_play(dt: number)
	local act = self._act
	local source = act.row
	act.time += dt
	if source.beat and self.Clock then
		-- With everybody else, and never backwards.
		local ahead = (self.Clock - act.time) % source.seconds
		if ahead < source.seconds / 2 then
			act.time += ahead
		end
	end
	for _ = 1, #source.keys + 1 do
		local key = source.keys[act.next]
		if not key then
			if act.time < source.seconds then
				break
			elseif not source.loop then
				self._act = nil
				self.Ended = self.name
				self:_to(source.after or "stand", 1)
				self.name = source.after or "stand"
				return
			end
			act.time -= source.seconds
			act.next = 1
			continue
		end
		if key[1] > act.time then
			break
		end
		act.next += 1
		if key[2] then
			self:_to(key[2], 1)
		end
		if key.face then
			self.face = key.face
		end
		if key.press then
			self:Press(key.press)
		end
		if key.hop then
			self._hop =
				{ high = key.hop[1], seconds = key.hop[2], time = 0, press = key.hop[3], say = key.land }
		end
		if key.spin then
			self._spin = { much = key.spin[1], seconds = key.spin[2], time = 0, from = self.yaw }
		end
		if key.say and self.Said then
			self.Said(key.say, key)
		end
	end
end

local function late(self: Any, i: number, one: any, dt: number, steps: number)
	local swing = Vector3.zero
	for _, above in one.above do
		swing += self._swing[above]
	end
	local goal = swing * -one.share
	goal = v(goal.X, 0, goal.Z)
	local long = goal.Magnitude
	if long > one.most then
		goal *= one.most / long
	end
	local x, s = self._late[i], self._catch[i]
	local h, quick = dt / steps, one.quick
	for _ = 1, steps do
		s = (s + (goal - x) * (quick * quick * h)) / (1 + 2 * one.damp * quick * h + quick * quick * h * h)
		x += s * h
	end
	self._late[i], self._catch[i] = x, s
	local angle = self.angles[one.joint]
	local bend = angle.X + x.X
	-- Elbows and knees bend one way only.
	if string.sub(one.joint, -5) == "elbow" then
		bend = max(bend, min(angle.X, -2))
	end
	self.angles[one.joint] = v(bend, angle.Y, angle.Z + x.Z)
end

function Poses:Step(dt: number)
	if self._act then
		self:_play(dt)
	end
	local now, share = self._row, self._share
	local stand = row("stand")
	local pace = now.source.pace
	self.time += if pace and self.Speed then dt * math.clamp(self.Speed / pace, 0.35, 1.7) else dt
	local still, speed, add = self._still, self._speed, self._add
	table.clear(add)
	local function more(joint: string, turn: Vector3)
		add[joint] = (add[joint] or Vector3.zero) + turn
	end
	-- What never stands still: of this pose, and fading, of the one before.
	local function run(source: Any, t: number, much: number)
		if source.move and much > 0.01 then
			source.move(t, function(joint: string, x: number, y: number?, z: number?)
				more(joint, v(x, y, z) * much)
			end, much)
		end
	end
	local fade = self._fade or 0
	if fade > 0 then
		fade = max(0, fade - dt / 0.22)
		self._fade = fade
		self._wasTime += dt
		run(self._was.source, self._wasTime, fade)
	end
	run(now.source, self.time, (1 - fade) * share)
	local quick, damp = now.quick, now.damp
	local steps = max(1, math.ceil(dt * 60))
	local h = dt / steps

	-- Her weight.
	local press, pressing = self._press, self._pressing
	for _ = 1, steps do
		pressing = (pressing - press * HEAVY * HEAVY * h) / (1 + 2 * SOFT * HEAVY * h + HEAVY * HEAVY * h * h)
		press += pressing * h
	end
	self._press, self._pressing = press, pressing
	self._low += (self.Low - self._low) * (1 - exp(-dt * 12))
	local weight = math.clamp(press + self._low, -0.7, 1.15)
	if abs(weight) > 0.002 then
		for joint, turn in if weight > 0 then DOWN else UP do
			more(joint, turn * abs(weight))
		end
	end

	-- Before something large she goes the other way for a moment.
	local winding = self._winding
	if winding then
		self._winding = if winding > dt then winding - dt else nil
	end
	local from = self._from
	local function spring(joint: string, goal: Vector3)
		if winding then
			local back = (from[joint] - goal) * WINDING
			local long = back.Magnitude
			goal = from[joint] + (if long > 18 then back * (18 / long) else back)
		end
		local x, s = still[joint], speed[joint]
		for _ = 1, steps do
			s = (s + (goal - x) * (quick * quick * h)) / (1 + 2 * damp * quick * h + quick * quick * h * h)
			x += s * h
		end
		still[joint], speed[joint] = x, s
	end
	local angles, last, swing = self.angles, self._last, self._swing
	local plain = self.plain
	local hold = self.Hold and holding(now)
	for _, joint in BENDS do
		local up = if hold then HOLD[joint] else nil
		spring(joint, up or if share == 1 then now[joint] else stand[joint]:Lerp(now[joint], share))
		local angle = still[joint] + (add[joint] or Vector3.zero) * (if up then 0.3 else 1)
		angles[joint] = angle
		if not plain and dt > 0 then
			local way = (angle - (last[joint] or angle)) / dt
			local long = way.Magnitude
			swing[joint] = if long > 1100 then way * (1100 / long) else way
			last[joint] = angle
		end
	end
	if not plain and dt > 0 then
		for i, one in LATE do
			late(self, i, one, dt, steps)
		end
	end
	spring("tilt", v(now.tilt * share, 0, now.roll * share))
	spring("high", v(now.high * share, now.ahead * share)) -- and how far before her place her hips are
	local tilt = add.tilt or Vector3.zero
	self.tilt, self.roll = still.tilt.X + tilt.X, still.tilt.Z + tilt.Z
	self.high = still.high.X + (if add.high then add.high.X else 0)
	self._back += (self.Back - self._back) * (1 - exp(-dt * (if self.Back > self._back then 20 else 6)))
	self.ahead = still.high.Y - self._back

	-- A jump of an act, and once around herself.
	local hop = self._hop
	if hop then
		hop.time += dt
		local u = hop.time / hop.seconds
		if u >= 1 then
			self._hop = nil
			self:Press(hop.press or 0.45)
			if self.Said then
				self.Said(hop.say or "land", hop)
			end
		else
			self.high += 4 * hop.high * u * (1 - u)
		end
	end
	local spin = self._spin
	if spin then
		spin.time += dt
		local u = min(1, spin.time / spin.seconds)
		self.yaw = spin.from + spin.much * (1 - (1 - u) ^ 2.2)
		if u >= 1 then
			self._spin = nil
		end
	elseif self.yaw ~= 0 and not self._act then
		local rest = (self.yaw + 180) % 360 - 180
		self.yaw = if abs(rest) < 0.1 then 0 else rest * exp(-dt * 9)
	end

	-- Leaning: into the way, and against it when she stops.
	local lean, leaning = self.lean, self._leaning
	for _ = 1, steps do
		leaning = (leaning + (self.Lean - lean) * (LEANS * LEANS * h))
			/ (1 + 2 * WOBBLE * LEANS * h + LEANS * LEANS * h * h)
		lean += leaning * h
	end
	self.lean, self._leaning = lean, leaning

	local blend = 1 - exp(-dt * 7)
	self._ground += ((if now.ground then 1 else 1 - share) - self._ground) * (1 - exp(-dt * 12))
	local grip = 1 - exp(-dt * 16)
	for side = -1, 1, 2 do
		self.hands[side] += (now.hands[side] - self.hands[side]) * grip
	end
	for _, key in WINGS do
		self.wings[key] += (now.wings[key] - self.wings[key]) * blend
	end
end

local SOLES = { v(0, -0.35, -0.55), v(0, -0.35, 0.27) }
local out = {}
local rad = math.rad

-- Feet or knees touch the ground of `feet`; with `high` she is so much above it. laid: who places her in the air lays her
-- down himself, so there she neither tilts nor rises by herself.
function Poses:Root(feet: CFrame, laid: boolean?): CFrame
	local own = if laid then self._ground else 1
	local lean, yaw = self.lean, self.yaw
	local turn = CFrame.Angles(rad(self.tilt * own), 0, rad(self.roll * own))
	if yaw ~= 0 then
		turn = CFrame.Angles(0, rad(yaw), 0) * turn
	end
	local aside = Vector3.zero
	if lean.Magnitude > 0.05 then
		-- Over her feet, not over her hips: these go along.
		local over = CFrame.Angles(rad(-lean.X), 0, rad(-lean.Y))
		turn = over * turn
		aside = (over * v(0, Figure.FOOT, 0)) * v(1, 0, 1)
	end
	Figure.solve(turn, self.angles, out)
	local low = 0
	for _, side in { "left", "right" } do
		local ankle = out[Figure.INDEX[side .. "ankle"]]
		for _, sole in SOLES do
			low = min(low, (ankle * sole).Y)
		end
		low = min(low, out[Figure.INDEX[side .. "knee"]].Position.Y - 0.3)
	end
	local ground = self._ground
	local lift = -low * ground + Figure.FOOT * (1 - ground) + self.high * own
	return feet * CFrame.new(aside.X, lift, aside.Z - self.ahead * own) * turn
end

Poses.Styles = require(script.Parent.Styles)(Poses)
Poses.Acts = require(script.Parent.Acts)(Poses)
Poses.Stances = require(script.Parent.Stances)(Poses, Poses.Acts.P)
Poses.Rides = require(script.Parent.Rides)(Poses)
Poses.Feet = require(script.Parent.Feet)(Poses)
Poses.Calls = require(script.Parent.Calls)(Poses)
Poses.Jobs = require(script.Parent.Jobs)(Poses)
Poses.Life = require(script.Parent.Life)(Poses)
Poses.Deeds = require(script.Parent.Deeds)(Poses)
Poses.Holds = require(script.Parent.Holds)(Poses)

return Poses
