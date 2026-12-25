--[[
	Mount, numbers: how each size runs, jumps, falls and is seen. [1] = kitten .. [4] = hill. Studs and seconds.
	Speeds and heights are content/Big; everything that only the feeling needs is here.
]]

return {
	-- ── the way a body moves (shared/Motion) ──
	FEEL = {
		-- wide: radius as a share of the height; step: what it walks over; rush / stop: studs/s² to run up and to stand still;
		-- turn: radians a second at full speed (three times that when slow); jump: start speed upwards; fall: how fast at most
		{ wide = 0.3, step = 0.7, rush = 190, stop = 230, turn = 11, jump = 40, fall = 46, air = 0.8 },
		{ wide = 0.27, step = 2.4, rush = 170, stop = 150, turn = 4.4, jump = 62, fall = 120, air = 0.55 },
		{ wide = 0.27, step = 8, rush = 90, stop = 110, turn = 3, jump = 80, fall = 170, air = 0.45 },
		{ wide = 0.24, step = 30, rush = 75, stop = 90, turn = 1.9, jump = 140, fall = 240, air = 0.45 },
	},
	GRAVITY = 140,
	CUT = 2.1, -- so much heavier while the jump is not held on the way up: a tap is a hop
	DROP = 1.25, -- and on the way down
	DIVE = 45, -- studs/s² that whoever glides gets faster by
	SAIL = 0.35, -- the same for whoever glides: she lies on the air first and sinks then, so it helps over a brook too
	SLAM = 0.75, -- growing in the air: this share of the greatest fall at once
	FLING = 58, -- shrinking what one stands on, or oneself on a thing: studs/s upwards for every size
	OVER = 0.9, -- seconds in which too much speed fades on the ground (a horse that becomes a kitten is a rocket)
	OVER_AIR = 6,
	AURORA = 0.5, -- what everything weighs in an aurora: twice as high, twice as far
	-- Straight back (radians off her way): she skids, so many times harder than she stops by herself, and starts the other way.
	BACK = { off = 2.9, skid = { 2, 2.4, 2, 1.7 } },
	ICE = { turn = 0.4, rush = 0.55, stands = 5, over = 3.5 }, -- frozen water: shares of what the ground gives; seconds until she stands
	-- Against something that reaches less than `wide` of her height from its middle she goes round it after so many seconds without getting on; if
	-- that does not help, the other way round after `turns`. `free`: so long without touching it, and it is over.
	ROUND = { wide = 1.35, after = 0.2, turns = 1.5, free = 0.25 },
	GROW = 0.16, -- seconds until a body fills its new size for walls and floors (the eye sees a spring, Critter:Pop)
	SEAT = 0.9, -- where the rider sits, share of the height: in the air he stays there when the body changes
	COYOTE = 0.13, -- still jumps so long after an edge
	BUFFER = 0.16, -- and a press so long before the ground counts
	SOLID = 0.46, -- a thing taller than this share of the body is a wall and a floor, a smaller one is stepped over
	FLOAT = 0.55, -- how deep one swims, share of the height
	WADE = 0.45, -- how much of the speed deep water takes
	RAMP = 1.5, -- off the end of a ramp she flies so many times as fast upwards as it lifted her
	TOP = 170, -- nobody flies up faster than this
	-- what throws a body back up when it lands on it; the share of the fall, and at least so much of the own jump
	BOUNCE = {
		["toon/decor_bouncer"] = { 0.85, 1.35 },
		["toon/decor_bouncer_cap"] = { 0.85, 1.35 },
		["toon/hat_mushroom"] = { 0.85, 1.35 },
		["toon/bale"] = { 0.5, 0.75 },
		["dream/cushion"] = { 0.85, 2, true }, -- every time, also without the jump held
	},
	-- how far a landing of each size is felt, studs
	STAMP = { 5, 18, 60, 170 },
	-- the lands end here; whatever is further out is a dream or a room
	EDGE = 2400,
	-- what bends under a heavy body and throws it when it gets lighter: words in the name of a thing
	SPRINGY = {
		"bouncer",
		"hat_mushroom",
		"leaf",
		"lily",
		"sunflower",
		"plank",
		"tree",
		"balloon",
		"cloud",
		"bolster",
		"jelly",
	},
	-- decks: one lands on them and jumps up through them from below, and their rim is no wall: the leaves of the beanstalk, clouds
	DECK = { "toon/leaf", "puffy", "cloud" },
	-- nobody bumps into these: grass and the like bends (client Toys)
	SOFT = {
		"flowers",
		"daisies",
		"tuft",
		"grass",
		"leaves",
		"confetti",
		"steps",
		"plaza",
		"mown",
		"field",
		"lily",
		"rainbow",
		"pond",
	},

	-- ── what the server lets through ──
	HASTE = 1.5, -- times the fastest speed of the last seconds
	SLACK = 30, -- studs a slow line may bring at once
	-- What of a height the server believes: so many studs at once (the highest throw and a jump) and so many more a second; not
	-- further under the ground than `under`, unless a system has put her there; and never more than `most` over it.
	RISE = { once = 130, second = 60, under = 12, most = 700 },
	LATE = 0.12, -- so late the network brings where the others are
	SEND = 0.2, -- seconds between two places she tells the server
	REACH = 60, -- studs from which a light reaches a thing, beside half the body
	CLIMB = 14, -- studs between two bodies for climbing up
	SEATS = { 0, 0, 2, 8 }, -- friends behind on each size
	BATH = 1.5, -- as low as this one is in the water of a bath
	START = { 0, 60 }, -- where one stands before any system has a better idea
	-- The hero on her own feet, without a monster or down from it. glide: what is on her back carries her from high up, at once and
	-- without a key. off: the hop out of the saddle of each size: up, sideways, forwards (from a hill she runs over its brow).
	FOOT = {
		studs = 5.2,
		speed = 18,
		feel = { wide = 0.26, step = 1.6, rush = 120, stop = 130, turn = 12, jump = 44, fall = 75, air = 0.8 },
		glide = { act = "glide", studs = { 34 }, fall = { 15 } },
		sails = 12, -- so high over the ground she opens it
		off = { { 20, 7, 0 }, { 30, 13, 0 }, { 34, 9, 14 }, { 52, 0, 40 } },
		leap = 0.42, -- seconds of the leap up into the saddle
	},
	-- The monster at the side of a hero on foot (shared/Beside).
	PAL = {
		gap = 3.2, -- studs between her and its fur
		asks = 20, -- seconds of standing still until it nudges her
		sits = 4, -- and until it sits down
		touch = 1.1, -- studs to its fur when she strokes it
		lost = 260, -- studs, and half its height more: from there it does not run any more, it is there
		stuck = 4, -- seconds without getting nearer: then it is simply there
		waits = 1.2, -- the same when it is called: she stands there and looks for it
		called = 1.35, -- so many times as fast it comes when it is called
		-- By itself: whoever runs straight ahead for so long, so long after she has hopped off, is picked up at a gallop. Not among houses,
		-- not at a ranch, and not again when she hops off right after it: then she wants to walk.
		runs = 2,
		fresh = 4,
		houses = 45, -- studs from a thing as large as a house
		ranch = 65, -- studs from the middle of one
		no = 5, -- seconds: hopping off so soon after it is a no
	},

	-- ── the eye ──
	EYE = {
		-- far: behind her; up: how high over her feet it looks at, share of the height; pitch: degrees from above; fov;
		-- lag: seconds it takes to follow; rush: degrees wider at full speed
		{ far = 7.5, up = 0.95, pitch = 13, fov = 68, lag = 0.07, rush = 9 },
		{ far = 23, up = 1.05, pitch = 15, fov = 64, lag = 0.09, rush = 12 },
		{ far = 62, up = 0.95, pitch = 17, fov = 60, lag = 0.14, rush = 6 },
		{ far = 165, up = 0.9, pitch = 16, fov = 58, lag = 0.2, rush = 5 },
	},
	-- A house and a hill are seen from right behind the hero on her head, a sixth of the picture high, and of herself there are
	-- only the ears: studs behind him, over his feet, degrees down, field of view. Every monster has her own, measured (Seats); these are
	-- for whoever has none. A change of size, turning round or a finger take the eye out to EYE again.
	NEAR = { [2] = { 18, 12, 10, 56 }, [3] = { 19, 16, 14, 62 } },
	NOD = { 0.3, 0.3, 0.05, 0.08 }, -- seconds behind the nodding of her head: a hill lifts him by twice his own height with every step
	SWAY = 0.35, -- the same sideways: she looks around, the picture follows her slowly
	NEAR_LAG = 0.05, -- seconds the eye is behind there: he is close, more would throw him about in the picture
	LEFT = 1.7, -- studs the hero on a house is left of the middle, the width of a head: one sees where one goes
	WHOLE = 2.6, -- seconds one sees all of her when she has become a house or a hill
	REST = 3, -- seconds after a finger has looked around until the eye of one who stands goes back behind him
	LIFTS = { 0, 14, 26 }, -- degrees the eye may rise to look over what is in its way; at 42 one saw only the ground, glass is better
	SEE = 0.15, -- seconds until a thing in the way is seen through
	GLASS = 0.82, -- and how much
	BEHIND = 1.1, -- how fast the picture comes round behind her, radians a second at the most
	CHASE = 1.1, -- radians it goes round after a thumb that is held to the side, and then no further
	NOSE = { 0.7, 0.7, 0.4, 0.16 }, -- share of the slope that she tilts: whoever is as long as the bank lies across it
	NODS = { 9, 9, 6, 3 }, -- how quickly, a second
	LEAN = { 0.05, 0.085, 0.07, 0.05 }, -- into the curve, for each radian a second at full speed
	CHANGE = 0.35, -- seconds of a pop, for body and eye
	REEL = { 0.17, 0.14, 0.085, 0.045 }, -- radians: who holds a size she has not lived for sways more and more (Big:Dizzy)
	-- Two monsters of two players that look at each other: from middle to middle so many shares of their two halves and so many studs
	-- more, and their noses touch; so many times that, and they have parted. most = lights of this kind in one hand (NUMBERS.md 21.13)
	NOSES = { reach = 1.15, studs = 2, part = 1.5, sees = 0.6, calm = 0.35, most = 2, seconds = 1 },
	HIC = { warn = 1.5, hic = 0.5 }, -- seconds before she sinks: she wobbles, she hiccups
}
