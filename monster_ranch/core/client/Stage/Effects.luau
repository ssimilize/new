--[[
	Effects: every effect of the game as a recipe. A recipe is a list of elements; an element is one of

	  a puff of particles   { sprite, n = 8, ... }                     the default
	  debris                { chunk = true, n = 6, size = 0.4, ... }    real little parts that fly, bounce and shrink;
	                        flat 0.2 (plates), float 0.2 (falls slowly), shape, colour = a list to choose from
	  a pillar of light     { pillar = true, tall = 30, wide = 4 }      stands up from the place
	  a lamp                { lamp = true, range = 24, strength = 3 }   goes out over `life`

	  delay    seconds after the start
	  life     { from, to } seconds                         speed  { from, to } studs a second
	  size     studs across: a number or { { 0, 0.2 }, { 0.3, 1 }, { 1, 0 } } over the life
	  see      opacity over the life, in the same way       (default: full, gone in the last third)
	  colour   main light dark deep dust white ink gold rose base second third accent, or { from, to } over the life
	  from     point | ball | ring (flat, outwards) | up (a cone) | in (from outside to the middle) | box
	  room     studs of the shape                           spread degrees of the cone
	  drag, gravity (up is minus), turn (degrees a second), glow 0..1, squash
	  lie      true: flat on the ground, or on the plane of the place given
	  behind   true: shines from behind the thing
	  aim      true: points where it flies                  n     how many; at quality 1 less than half
	  rate     for Fx:Loop: how many a second, instead of n

	Sizes are for something as big as the player; options.size makes all of it bigger, and slower with it: a giant's
	dust takes its time. The place is the middle of the thing, and its feet for land, impact, dust and step. "puff" is the dust of the world the player is in (Fx.CRAFT).
]]

local Crafts = require(script.Parent.Crafts)
local Fevers = require(script.Parent.Fevers)
local Tails = require(script.Parent.Tails)
local Curves = require(script.Parent.Curves)

local pop, grow, shrink, swell = Curves.pop, Curves.grow, Curves.shrink, Curves.swell
local FADE, DRAWN, FLASH = Curves.FADE, Curves.DRAWN, Curves.FLASH

-- stylua: ignore start
local Effects: { [string]: any } = {
	-- ─── On the ground ───────────────────────────────────────────────────────────────
	dust = {
		{ sprite = "puff", n = 7, life = { 0.4, 0.8 }, speed = { 3, 7 }, size = grow(1.9), see = FADE,
			colour = "dust", from = "ring", room = 1, drag = 3, gravity = -2, turn = 60 },
	},
	step = {
		{ sprite = "puff", n = 5, life = { 0.25, 0.45 }, speed = { 2, 5 }, size = grow(1.1), see = FADE,
			colour = "dust", from = "ring", room = 0.6, drag = 4, gravity = -2 },
	},
	land = {
		{ sprite = "dustwave", n = 1, life = { 0.34, 0.34 }, size = { { 0, 1.5 }, { 0.4, 7 }, { 1, 9 } },
			see = FLASH, colour = "light", lie = true },
		{ sprite = "puff", n = 12, life = { 0.4, 0.85 }, speed = { 9, 17 }, size = grow(2.2), see = FADE,
			colour = "dust", from = "ring", room = 1.6, drag = 5, gravity = -3, turn = 90 },
		{ chunk = true, n = 6, size = 0.4, speed = { 9, 16 }, life = { 0.7, 1.1 }, colour = "base" },
	},
	-- Fx:Wave, and under everything heavy: the ground itself gives way.
	wave = {
		{ sprite = "wave", n = 1, life = { 0.4, 0.4 }, size = { { 0, 2 }, { 0.35, 13 }, { 1, 19 } }, see = FLASH,
			colour = "light", lie = true, glow = 0.3 },
		{ sprite = "dustwave", n = 1, delay = 0.05, life = { 0.6, 0.6 },
			size = { { 0, 2 }, { 0.4, 12 }, { 1, 17 } }, see = FADE, colour = "dust", lie = true },
		{ sprite = "puff", n = 16, life = { 0.5, 1.1 }, speed = { 18, 28 }, size = grow(2.4), see = FADE,
			colour = "dust", from = "ring", room = 2.5, drag = 4.5, gravity = -4, turn = 70 },
	},
	-- A big body comes down: crack, wave, a crown of dust, debris that bounces, and dust that hangs in the air.
	impact = {
		{ sprite = "crack", n = 1, life = { 1.2, 1.2 }, size = { { 0, 4 }, { 0.05, 6 }, { 1, 6 } },
			see = { { 0, 0.5 }, { 0.4, 0.42 }, { 1, 0 } }, colour = "ink", lie = true },
		{ sprite = "wave", n = 1, life = { 0.36, 0.36 }, size = { { 0, 3 }, { 0.35, 15 }, { 1, 20 } }, see = FLASH,
			colour = "white", lie = true, glow = 0.5 },
		{ sprite = "dustwave", n = 1, delay = 0.05, life = { 0.7, 0.7 },
			size = { { 0, 3 }, { 0.4, 14 }, { 1, 19 } }, see = FADE, colour = "dust", lie = true },
		{ sprite = "puff", n = 18, life = { 0.6, 1.3 }, speed = { 16, 30 }, size = grow(3), see = FADE,
			colour = "dust", from = "ring", room = 2.5, drag = 4, gravity = -5, turn = 60 },
		{ sprite = "streak", n = 10, life = { 0.25, 0.45 }, speed = { 24, 40 }, size = shrink(2.2),
			colour = "light", from = "up", spread = 62, drag = 3, aim = true },
		{ chunk = true, n = 12, size = 0.6, speed = { 16, 30 }, life = { 1, 1.8 }, colour = "base" },
		{ sprite = "smoke", n = 6, delay = 0.12, life = { 1.4, 2.4 }, speed = { 1, 3 }, size = grow(5),
			see = { { 0, 0 }, { 0.2, 0.4 }, { 1, 0 } }, colour = "dust", from = "ring", room = 3, drag = 1,
			gravity = -1, turn = 14 },
	},

	-- ─── Stars, rings, chain ─────────────────────────────────────────────────────────
	-- Small and quick: it must not hide the way ahead.
	stars = {
		{ sprite = "hoop", n = 1, life = { 0.2, 0.2 }, size = { { 0, 0.5 }, { 1, 2.6 } }, see = FLASH,
			colour = "light", glow = 0.8 },
		{ sprite = "star", n = 4, life = { 0.3, 0.5 }, speed = { 8, 14 }, size = pop(0.7), colour = "gold",
			from = "ball", room = 0.3, drag = 3, turn = 260, glow = 0.4 },
		{ sprite = "spark", n = 3, life = { 0.2, 0.35 }, speed = { 4, 9 }, size = pop(0.9), colour = "white",
			from = "ball", room = 0.3, drag = 2, glow = 1 },
	},
	ring = {
		{ sprite = "hoop", n = 1, life = { 0.28, 0.28 }, size = { { 0, 6 }, { 0.3, 9 }, { 1, 11 } }, see = FLASH,
			colour = "main", lie = true, glow = 0.7 },
		{ sprite = "streak", n = 12, life = { 0.22, 0.4 }, speed = { 14, 26 }, size = shrink(1.6),
			colour = "light", from = "ring", room = 3.4, drag = 3, aim = true, glow = 0.8 },
		{ sprite = "spark", n = 5, delay = 0.04, life = { 0.3, 0.6 }, speed = { 3, 8 }, size = pop(1),
			colour = "white", from = "ring", room = 3.4, drag = 2, glow = 1 },
	},
	chain = {
		{ sprite = "hoop", n = 1, life = { 0.3, 0.3 }, size = { { 0, 2 }, { 1, 9 } }, see = FLASH, colour = "gold",
			glow = 1 },
		{ sprite = "hoop", n = 1, delay = 0.08, life = { 0.3, 0.3 }, size = { { 0, 2 }, { 1, 6 } }, see = FLASH,
			colour = "white", glow = 1 },
		{ sprite = "star", n = 7, life = { 0.4, 0.7 }, speed = { 12, 20 }, size = pop(0.9),
			colour = { "gold", "main" }, from = "ball", room = 0.5, drag = 3, turn = 240, glow = 0.5 },
	},
	fever = {
		{ sprite = "rays", behind = true, n = 1, life = { 0.7, 0.7 }, size = { { 0, 3 }, { 0.2, 20 }, { 1, 28 } },
			see = FLASH, colour = "gold", turn = 50, glow = 1 },
		{ sprite = "wave", n = 1, delay = 0.05, life = { 0.5, 0.5 }, size = { { 0, 2 }, { 1, 34 } }, see = FLASH,
			colour = "gold", glow = 1 },
		{ sprite = "star", n = 18, life = { 0.6, 1.2 }, speed = { 18, 36 }, size = pop(1.4),
			colour = { "gold", "main" }, from = "ball", room = 1, drag = 2.4, turn = 220, glow = 0.5 },
		{ sprite = "spark", n = 14, delay = 0.08, life = { 0.5, 1 }, speed = { 8, 24 }, size = pop(1.6),
			colour = "white", from = "ball", room = 2, drag = 2, glow = 1 },
		{ sprite = "spark", rate = 16, life = { 0.4, 0.8 }, speed = { 2, 6 }, size = pop(0.9), colour = "gold",
			from = "ball", room = 2.6, glow = 1 },
		{ sprite = "star", rate = 7, life = { 0.5, 0.9 }, speed = { 3, 7 }, size = pop(0.7),
			colour = { "gold", "main" }, from = "ball", room = 2, turn = 200, glow = 0.4 },
	},
	coin = {
		{ sprite = "coin", n = 6, life = { 0.5, 0.8 }, speed = { 14, 22 }, size = pop(0.9), colour = "gold",
			from = "up", spread = 34, gravity = 60, turn = 340 },
		{ sprite = "spark", n = 5, life = { 0.25, 0.5 }, speed = { 5, 12 }, size = pop(0.8), colour = "white",
			from = "ball", room = 0.5, drag = 2, glow = 1 },
	},

	-- ─── In the air, upright: for shows and jokes ────────────────────────────────────
	sparkle = {
		{ sprite = "glow", n = 1, life = { 0.18, 0.18 }, size = { { 0, 1 }, { 1, 4 } }, see = FLASH, colour = "light", glow = 1 },
		{ sprite = "spark", n = 9, life = { 0.3, 0.7 }, speed = { 5, 13 }, size = pop(1.1), colour = { "white", "main" },
			from = "ball", room = 0.8, drag = 3, turn = 90, glow = 1 },
		{ sprite = "spark", rate = 14, life = { 0.4, 0.8 }, speed = { 2, 6 }, size = pop(0.9), colour = { "white", "main" },
			from = "ball", room = 1.2, drag = 2, gravity = 6, glow = 1 },
	},
	poof = {
		{ sprite = "puff", n = 8, life = { 0.35, 0.7 }, speed = { 5, 11 }, size = grow(2.4), see = FADE, colour = { "white", "light" },
			from = "ball", room = 0.8, drag = 4, turn = 60 },
	},
	splat = {
		{ sprite = "splat", n = 1, life = { 0.6, 0.6 }, size = { { 0, 1 }, { 0.1, 5.5 }, { 1, 5 } }, see = { { 0, 1 }, { 0.6, 0.9 }, { 1, 0 } },
			colour = "main" },
		{ sprite = "drop", n = 8, life = { 0.4, 0.7 }, speed = { 9, 18 }, size = pop(0.7), colour = "main", from = "ball", gravity = 50, aim = true },
	},
	-- The star of a blow, as in a comic, and what flies off.
	smack = {
		{ sprite = "wave", n = 1, life = { 0.3, 0.3 }, size = { { 0, 1 }, { 0.4, 4.6 }, { 1, 6 } }, see = FLASH, colour = "white", glow = 0.4 },
		{ sprite = "rays", n = 1, life = { 0.26, 0.26 }, size = { { 0, 2 }, { 0.3, 6 }, { 1, 6.5 } }, see = FLASH, colour = "light", turn = 40, glow = 0.6 },
		{ sprite = "puff", n = 8, life = { 0.4, 0.8 }, speed = { 8, 15 }, size = grow(1.7), see = FADE, colour = "light", from = "ball", room = 1,
			drag = 4, turn = 60 },
		{ sprite = "streak", n = 8, life = { 0.2, 0.4 }, speed = { 22, 38 }, size = shrink(2), colour = { "white", "main" }, from = "ball",
			drag = 3, aim = true, glow = 0.6 },
	},
	dizzy = {
		{ sprite = "star", n = 5, life = { 0.7, 0.9 }, speed = { 2, 4 }, size = pop(1), colour = "gold", from = "ring", room = 1.6, turn = 300, glow = 0.4 },
	},

	-- Far behind everything (200 studs and more): the sky itself answers. It covers nothing.
	skyburst = {
		{ sprite = "rays", behind = true, n = 1, life = { 1, 1 }, size = { { 0, 20 }, { 0.14, 190 }, { 1, 250 } },
			see = { { 0, 0.6 }, { 0.5, 0.4 }, { 1, 0 } }, colour = "main", turn = 24, glow = 1 },
		{ sprite = "wave", n = 1, delay = 0.05, life = { 0.8, 0.8 }, size = { { 0, 20 }, { 1, 330 } },
			see = { { 0, 0.5 }, { 1, 0 } }, colour = "main", glow = 1 },
		{ sprite = "star", n = 14, delay = 0.05, life = { 0.8, 1.3 }, speed = { 90, 170 }, size = pop(11),
			colour = { "white", "main" }, from = "ball", room = 8, drag = 1.4, turn = 120, glow = 0.7 },
	},

	-- ─── Flying ──────────────────────────────────────────────────────────────────────
	comet = {
		{ sprite = "wave", n = 1, life = { 0.35, 0.35 }, size = { { 0, 1 }, { 1, 12 } }, see = FLASH,
			colour = "main", lie = true, glow = 0.8 },
		{ sprite = "flame", n = 12, life = { 0.3, 0.6 }, speed = { 10, 26 }, size = shrink(1.8),
			colour = { "gold", "main" }, from = "ball", room = 0.8, drag = 2, turn = 80, glow = 0.8 },
		{ sprite = "flame", rate = 26, life = { 0.3, 0.55 }, speed = { 1, 4 }, size = shrink(1.9),
			colour = { "gold", "main" }, from = "ball", room = 0.7, turn = 90, glow = 0.8 },
		{ sprite = "spark", rate = 12, life = { 0.4, 0.8 }, speed = { 2, 8 }, size = pop(0.7), colour = "light",
			from = "ball", room = 1, gravity = 8, glow = 1 },
	},
	rocket = {
		{ sprite = "glow", n = 1, life = { 0.18, 0.18 }, size = { { 0, 5 }, { 1, 9 } }, see = FLASH,
			colour = "light", glow = 1 },
		{ sprite = "hoop", n = 1, life = { 0.4, 0.4 }, size = { { 0, 3 }, { 1, 15 } }, see = FLASH,
			colour = "main", lie = true, glow = 0.8 },
		{ sprite = "flame", n = 9, life = { 0.25, 0.5 }, speed = { 26, 44 }, size = shrink(2.2),
			colour = { "gold", "main" }, from = "down", spread = 14, drag = 2, glow = 0.8 },
		{ sprite = "puff", n = 8, delay = 0.05, life = { 0.5, 1 }, speed = { 14, 26 }, size = grow(2.6),
			see = FADE, colour = "white", from = "down", spread = 30, drag = 3, turn = 60 },
	},
	sparks = {
		{ sprite = "streak", n = 14, life = { 0.25, 0.6 }, speed = { 14, 32 }, size = shrink(1.1),
			colour = { "white", "gold" }, from = "up", spread = 70, gravity = 40, aim = true, glow = 1 },
		{ sprite = "spark", n = 1, life = { 0.12, 0.12 }, size = { { 0, 3 }, { 1, 1 } }, colour = "white",
			glow = 1 },
		{ sprite = "streak", rate = 18, life = { 0.2, 0.5 }, speed = { 10, 22 }, size = shrink(0.9),
			colour = { "white", "gold" }, from = "up", spread = 50, gravity = 40, aim = true, glow = 1 },
	},

	-- ─── Materials ───────────────────────────────────────────────────────────────────
	bubbles = {
		{ sprite = "bubble", n = 9, life = { 0.8, 1.6 }, speed = { 3, 9 },
			size = { { 0, 0.2 }, { 0.2, 1.3 }, { 0.92, 1.5 }, { 1, 1.9 } },
			see = { { 0, 0.9 }, { 0.9, 0.9 }, { 1, 0 } }, colour = "light", from = "ball", room = 0.8, drag = 2,
			gravity = -7, turn = 20, glow = 0.3 },
		{ sprite = "bubble", rate = 6, life = { 1, 2 }, speed = { 1, 3 },
			size = { { 0, 0.1 }, { 0.2, 0.8 }, { 0.92, 0.9 }, { 1, 1.2 } },
			see = { { 0, 0.9 }, { 0.9, 0.9 }, { 1, 0 } }, colour = "light", from = "ball", room = 1, gravity = -5,
			glow = 0.3 },
	},
	crumbs = {
		{ sprite = "crumb", n = 9, life = { 0.4, 0.8 }, speed = { 8, 15 }, size = pop(0.45), colour = "main",
			from = "up", spread = 55, gravity = 55, turn = 300 },
		{ sprite = "puff", n = 2, life = { 0.25, 0.4 }, speed = { 1, 3 }, size = grow(0.8), see = FADE,
			colour = "light", from = "ball", room = 0.3 },
	},
	feathers = {
		{ sprite = "feather", n = 9, life = { 1.2, 2.2 }, speed = { 8, 17 }, size = pop(1.1),
			colour = { "light", "main" }, from = "ball", room = 0.8, drag = 4, gravity = 5, turn = 110 },
		{ sprite = "wool", n = 4, life = { 0.4, 0.7 }, speed = { 4, 9 }, size = grow(1.5), see = FADE,
			colour = "white", from = "ball", room = 0.6, drag = 4 },
	},
	smoke = {
		{ sprite = "smoke", n = 7, life = { 0.8, 1.6 }, speed = { 2, 6 }, size = grow(3),
			see = { { 0, 0.75 }, { 1, 0 } }, colour = { "dust", "dark" }, from = "ball", room = 0.8, drag = 2,
			gravity = -5, turn = 40 },
		{ sprite = "smoke", rate = 8, life = { 1, 2 }, speed = { 1, 3 }, size = grow(2.6),
			see = { { 0, 0 }, { 0.15, 0.6 }, { 1, 0 } }, colour = { "dust", "dark" }, from = "up", spread = 16,
			gravity = -4, turn = 30 },
	},
	splash = {
		{ sprite = "drop", n = 14, life = { 0.45, 0.8 }, speed = { 14, 26 }, size = pop(0.7), colour = "main",
			from = "up", spread = 38, gravity = 70, aim = true },
		{ sprite = "wave", n = 1, life = { 0.5, 0.5 }, size = { { 0, 1 }, { 1, 9 } }, see = FLASH,
			colour = "light", lie = true },
		{ sprite = "wave", n = 1, delay = 0.14, life = { 0.6, 0.6 }, size = { { 0, 1 }, { 1, 6 } }, see = FADE,
			colour = "main", lie = true },
		{ sprite = "bubble", n = 4, delay = 0.05, life = { 0.4, 0.9 }, speed = { 3, 8 }, size = pop(0.8),
			colour = "white", from = "up", spread = 50, gravity = 12 },
	},
	paint = {
		{ sprite = "splat", n = 1, life = { 1.8, 1.8 }, size = { { 0, 1 }, { 0.05, 5.6 }, { 1, 5.8 } },
			see = { { 0, 1 }, { 0.75, 1 }, { 1, 0 } }, colour = "main", lie = true },
		{ sprite = "splat", n = 6, life = { 0.4, 0.7 }, speed = { 12, 22 }, size = pop(1.1),
			colour = { "main", "second" }, from = "up", spread = 55, gravity = 60, turn = 180 },
		{ sprite = "drop", n = 8, life = { 0.35, 0.65 }, speed = { 14, 28 }, size = shrink(0.6), colour = "main",
			from = "up", spread = 60, gravity = 65, aim = true },
	},
	snow = {
		{ sprite = "flake", n = 10, life = { 0.8, 1.5 }, speed = { 6, 14 }, size = pop(0.9), colour = "white",
			from = "ball", room = 0.8, drag = 4, gravity = 5, turn = 120, glow = 0.3 },
		{ sprite = "wool", n = 5, life = { 0.4, 0.8 }, speed = { 6, 12 }, size = grow(1.9), see = FADE,
			colour = "white", from = "ring", room = 0.8, drag = 4 },
		{ sprite = "flake", rate = 9, life = { 1.6, 2.8 }, speed = { 1, 3 }, size = swell(0.7), colour = "white",
			from = "box", room = 6, gravity = 3, turn = 60, glow = 0.3 },
	},
	embers = {
		{ sprite = "glow", n = 12, life = { 0.7, 1.5 }, speed = { 5, 14 }, size = shrink(0.6),
			colour = { "gold", "main" }, from = "ball", room = 0.8, drag = 2, gravity = -9, glow = 1 },
		{ sprite = "glow", rate = 9, life = { 1, 2 }, speed = { 1, 4 }, size = shrink(0.5),
			colour = { "gold", "main" }, from = "ball", room = 1.4, gravity = -7, glow = 1 },
	},
	petals = {
		{ sprite = "petal", n = 11, life = { 1.1, 2 }, speed = { 9, 18 }, size = pop(0.9),
			colour = { "main", "light" }, from = "ball", room = 0.8, drag = 3.6, gravity = 7, turn = 160 },
		{ sprite = "petal", rate = 5, life = { 1.6, 3 }, speed = { 1, 4 }, size = swell(0.7),
			colour = { "main", "light" }, from = "box", room = 5, gravity = 4, turn = 110 },
	},
	hearts = {
		{ sprite = "heart", n = 5, life = { 0.8, 1.3 }, speed = { 4, 8 },
			size = { { 0, 0.2 }, { 0.15, 1.25 }, { 0.3, 1 }, { 0.8, 1 }, { 1, 0 } }, colour = "rose", from = "up",
			spread = 35, drag = 1.5, gravity = -4, turn = 24 },
		{ sprite = "heart", rate = 2.5, life = { 0.9, 1.4 }, speed = { 3, 5 },
			size = { { 0, 0.2 }, { 0.2, 0.9 }, { 0.8, 0.8 }, { 1, 0 } }, colour = "rose", from = "up", spread = 25,
			gravity = -2, turn = 20 },
	},
	zzz = {
		{ sprite = "z", n = 2, life = { 1.4, 1.8 }, speed = { 1.5, 2.5 }, size = { { 0, 0.3 }, { 1, 1.3 } },
			see = { { 0, 0 }, { 0.15, 1 }, { 0.6, 0.9 }, { 1, 0 } }, colour = "white", from = "up", spread = 14,
			turn = 14 },
		{ sprite = "z", rate = 1.1, life = { 1.6, 2 }, speed = { 1.5, 2.5 }, size = { { 0, 0.3 }, { 1, 1.4 } },
			see = { { 0, 0 }, { 0.15, 1 }, { 0.6, 0.9 }, { 1, 0 } }, colour = "white", from = "up", spread = 14,
			turn = 14 },
	},
	shatter = {
		{ sprite = "shard", n = 12, life = { 0.5, 0.9 }, speed = { 14, 30 }, size = pop(1),
			colour = { "light", "main" }, from = "ball", room = 0.8, drag = 1.5, gravity = 45, turn = 420,
			glow = 0.3 },
		{ sprite = "spark", n = 6, life = { 0.2, 0.45 }, speed = { 6, 16 }, size = pop(1.2), colour = "white",
			from = "ball", room = 0.8, glow = 1 },
		{ chunk = true, n = 5, size = 0.34, speed = { 10, 20 }, life = { 0.7, 1.2 }, colour = "main" },
	},

	-- ─── Eggs and pets ───────────────────────────────────────────────────────────────
	crack = {
		{ sprite = "shard", n = 5, life = { 0.4, 0.7 }, speed = { 7, 14 }, size = pop(0.6), colour = "light",
			from = "up", spread = 60, gravity = 50, turn = 360 },
		{ sprite = "rays", behind = true, n = 1, life = { 0.3, 0.3 }, size = { { 0, 2 }, { 1, 6 } }, see = FLASH,
			colour = "main", turn = 60, glow = 1 },
		{ sprite = "puff", n = 3, life = { 0.25, 0.45 }, speed = { 2, 5 }, size = grow(1), see = FADE,
			colour = "dust", from = "ball", room = 0.8 },
	},
	hatch = {
		{ sprite = "glow", n = 1, life = { 0.25, 0.25 }, size = { { 0, 4 }, { 1, 10 } }, see = FLASH,
			colour = "light", glow = 1 },
		{ sprite = "hoop", n = 1, life = { 0.35, 0.35 }, size = { { 0, 2 }, { 1, 11 } }, see = FLASH,
			colour = "main", glow = 0.8 },
		{ sprite = "shard", n = 12, life = { 0.6, 1.1 }, speed = { 16, 28 }, size = pop(1),
			colour = { "white", "light" }, from = "ball", room = 1, gravity = 50, turn = 380 },
		{ sprite = "puff", n = 8, life = { 0.4, 0.8 }, speed = { 7, 14 }, size = grow(1.9), see = FADE,
			colour = "white", from = "ball", room = 0.8, drag = 4 },
		{ sprite = "star", n = 7, delay = 0.08, life = { 0.6, 1 }, speed = { 8, 16 }, size = pop(0.9),
			colour = "main", from = "up", spread = 60, gravity = 16, turn = 200, glow = 0.4 },
		{ chunk = true, n = 6, size = 0.4, speed = { 12, 20 }, life = { 0.9, 1.4 }, colour = "light" },
	},
	-- First the light is drawn in, then it breaks out.
	rare = {
		{ sprite = "streak", n = 25, life = { 0.4, 0.5 }, speed = { 14, 18 }, size = grow(2.52), see = DRAWN,
			colour = "main", from = "in", room = 8, aim = true, glow = 1 },
		{ sprite = "rays", behind = true, n = 1, delay = 0.5, life = { 1.4, 1.4 },
			size = { { 0, 4 }, { 0.12, 22 }, { 1, 26 } }, see = { { 0, 1 }, { 0.6, 0.6 }, { 1, 0 } },
			colour = "main", turn = 40, glow = 0.9 },
		{ sprite = "wave", n = 1, delay = 0.5, life = { 0.5, 0.5 }, size = { { 0, 2 }, { 1, 24 } }, see = FLASH,
			colour = "light", lie = true, glow = 0.6 },
		{ sprite = "star", n = 14, delay = 0.52, life = { 0.8, 1.5 }, speed = { 14, 28 }, size = pop(1.2),
			colour = { "light", "main" }, from = "ball", room = 1, drag = 2, gravity = 10, turn = 200, glow = 0.5 },
		{ sprite = "spark", n = 12, delay = 0.6, life = { 0.6, 1.3 }, speed = { 4, 14 }, size = pop(1.3),
			colour = "white", from = "ball", room = 3, drag = 1.5, gravity = -3, glow = 1 },
		{ lamp = true, delay = 0.5, range = 26, strength = 3, life = { 1.2, 1.2 }, colour = "main" },
	},
	legendary = {
		{ sprite = "streak", n = 47, life = { 0.8, 1 }, speed = { 15, 20 }, size = grow(3.36), see = DRAWN,
			colour = { "main", "white" }, from = "in", room = 16, aim = true, glow = 1 },
		{ sprite = "spark", n = 1, delay = 0.7, life = { 0.3, 0.3 }, size = { { 0, 0 }, { 0.7, 5 }, { 1, 0 } },
			colour = "white", glow = 1 },
		{ sprite = "glow", n = 1, delay = 1, life = { 0.4, 0.4 }, size = { { 0, 12 }, { 1, 40 } }, see = FLASH,
			colour = "white", glow = 1 },
		{ pillar = true, delay = 1, tall = 120, wide = 9, life = { 2.4, 2.4 }, colour = "main" },
		{ sprite = "rays", behind = true, n = 2, delay = 1, life = { 2.4, 2.8 },
			size = { { 0, 5 }, { 0.08, 28 }, { 1, 32 } }, see = { { 0, 1 }, { 0.6, 0.6 }, { 1, 0 } },
			colour = "main", turn = 34, glow = 1 },
		{ sprite = "wave", n = 1, delay = 1, life = { 0.8, 0.8 }, size = { { 0, 3 }, { 1, 60 } }, see = FLASH,
			colour = "light", lie = true, glow = 1 },
		{ sprite = "hoop", n = 1, delay = 1.12, life = { 0.8, 0.8 }, size = { { 0, 3 }, { 1, 34 } }, see = FLASH,
			colour = "gold", glow = 1 },
		{ sprite = "star", n = 30, delay = 1.02, life = { 1.2, 2.4 }, speed = { 24, 52 }, size = pop(1.8),
			colour = { "white", "main" }, from = "ball", room = 1.5, drag = 2, gravity = 10, turn = 180,
			glow = 0.6 },
		{ sprite = "petal", n = 16, delay = 1.05, life = { 2, 3.2 }, speed = { 20, 40 }, size = pop(1.3),
			colour = { "gold", "main" }, from = "up", spread = 70, drag = 2.6, gravity = 8, turn = 150,
			glow = 0.4 },
		{ sprite = "spark", n = 24, delay = 1.3, life = { 1.4, 2.8 }, speed = { 2, 10 }, size = pop(1.6),
			colour = "white", from = "ball", room = 8, gravity = -3, glow = 1 },
		{ lamp = true, delay = 1, range = 60, strength = 5, life = { 2.4, 2.4 }, colour = "main" },
	},
	-- Curls into light, then bursts open.
	evolve = {
		{ sprite = "streak", n = 29, life = { 0.5, 0.6 }, speed = { 17, 22 }, size = grow(2.8), see = DRAWN,
			colour = "light", from = "in", room = 11, aim = true, glow = 1 },
		{ sprite = "glow", n = 1, life = { 0.62, 0.62 }, size = { { 0, 0 }, { 0.9, 9 }, { 1, 11 } },
			see = { { 0, 0 }, { 0.8, 1 }, { 1, 1 } }, colour = "light", glow = 1 },
		{ sprite = "wave", n = 1, delay = 0.6, life = { 0.55, 0.55 }, size = { { 0, 3 }, { 1, 34 } }, see = FLASH,
			colour = "white", lie = true, glow = 1 },
		{ sprite = "rays", behind = true, n = 1, delay = 0.6, life = { 1.2, 1.2 },
			size = { { 0, 6 }, { 0.12, 20 }, { 1, 24 } }, see = FLASH, colour = "main", turn = 60, glow = 1 },
		{ sprite = "puff", n = 14, delay = 0.6, life = { 0.6, 1.2 }, speed = { 18, 32 }, size = grow(3),
			see = FADE, colour = "white", from = "ring", room = 2, drag = 4, turn = 60 },
		{ sprite = "star", n = 18, delay = 0.62, life = { 0.8, 1.6 }, speed = { 18, 36 }, size = pop(1.4),
			colour = { "white", "main" }, from = "ball", room = 1.4, drag = 2, gravity = 12, turn = 220,
			glow = 0.5 },
		{ chunk = true, n = 10, delay = 0.6, size = 0.5, speed = { 16, 30 }, life = { 1, 1.7 }, colour = "base" },
		{ lamp = true, delay = 0.55, range = 34, strength = 4, life = { 1, 1 }, colour = "light" },
	},
	-- A pet goes to the stars. She is the light: a halo opens behind her, sparks climb around her, then a pillar into the sky, and
	-- up there it breaks into stars that come down like snow.
	birth = {
		{ lamp = true, range = 60, strength = 5, life = { 3.4, 3.4 }, colour = "gold" },
		{ sprite = "glow", behind = true, n = 3, life = { 2.6, 2.8 }, size = { { 0, 4 }, { 0.35, 10 }, { 0.5, 12 }, { 1, 14 } },
			see = { { 0, 0 }, { 0.2, 0.55 }, { 0.6, 1 }, { 1, 0 } }, colour = { "light", "gold" }, glow = 0.7 },
		{ sprite = "spark", n = 30, life = { 1, 1.7 }, speed = { 1, 5 }, size = pop(0.55),
			colour = { "white", "gold" }, from = "ball", room = 2.4, gravity = -13, drag = 0.6, turn = 200, glow = 1 },
		{ sprite = "rays", behind = true, n = 1, delay = 0.7, life = { 2.2, 2.2 }, size = { { 0, 3 }, { 0.2, 17 }, { 1, 23 } },
			see = { { 0, 0.9 }, { 0.6, 0.6 }, { 1, 0 } }, colour = "gold", turn = 26, glow = 0.8 },
		{ pillar = true, delay = 0.7, tall = 260, wide = 11, life = { 3, 3 }, colour = "light" },
		{ sprite = "wave", n = 1, delay = 0.9, life = { 0.9, 0.9 }, size = { { 0, 4 }, { 1, 40 } }, see = FLASH,
			colour = "white", lie = true, glow = 1 },
		{ sprite = "star", n = 26, delay = 0.9, life = { 1.4, 2.6 }, speed = { 16, 44 }, size = pop(0.85),
			colour = { "white", "gold" }, from = "up", spread = 16, drag = 1.1, turn = 160, glow = 0.6 },
		{ sprite = "hoop", n = 1, delay = 1.1, life = { 1, 1 }, size = { { 0, 2 }, { 1, 20 } }, see = FLASH,
			colour = "gold", lie = true, glow = 1 },
		{ sprite = "star", n = 24, delay = 1.5, life = { 2.4, 3.8 }, speed = { 0.5, 3 }, size = pop(0.5), colour = { "gold", "white" },
			from = "ball", room = 9, drag = 1, gravity = 1.6, turn = 90, glow = 0.8 },
		{ sprite = "petal", n = 14, delay = 1.2, life = { 2, 3.4 }, speed = { 5, 12 }, size = pop(0.55),
			colour = { "light", "main" }, from = "up", spread = 60, drag = 2, gravity = 3, turn = 130 },
	},
	confetti = {
		{ sprite = "paper", n = 14, life = { 1.2, 2.2 }, speed = { 18, 34 }, size = pop(0.8),
			colour = { "main", "second" }, from = "up", spread = 32, drag = 2.4, gravity = 18, turn = 420,
			squash = true },
		{ sprite = "paper", n = 12, life = { 1.2, 2.2 }, speed = { 16, 32 }, size = pop(0.7),
			colour = { "gold", "accent" }, from = "up", spread = 38, drag = 2.4, gravity = 18, turn = 420,
			squash = true },
		{ sprite = "star", n = 6, life = { 0.9, 1.6 }, speed = { 14, 26 }, size = pop(0.8), colour = "white",
			from = "up", spread = 34, drag = 2, gravity = 16, turn = 240 },
	},
	-- ─── Weather: only for Fx:Loop, in a wide flat part ─────────────────────────────
	rain = {
		{ sprite = "streak", rate = 40, life = { 0.3, 0.45 }, speed = { 46, 58 }, size = 1.7, see = { { 0, 0.7 }, { 1, 0.5 } },
			colour = "light", from = "down", spread = 3, aim = true, glow = 0.3 },
	},
	fireflies = {
		{ sprite = "glow", rate = 5, life = { 2.2, 4 }, speed = { 0.5, 2.2 }, size = swell(0.8),
			colour = { "gold", "main" }, from = "box", room = 6, gravity = -0.4, glow = 1 },
	},
}
-- stylua: ignore end

-- What is different in each of the nine worlds, and the big moments.
for name, recipe in Crafts do
	Effects[name] = recipe
end
for name, recipe in Fevers.Recipes do
	Effects[name] = recipe
end
for name, recipe in Tails do
	Effects[name] = recipe
end

return Effects
