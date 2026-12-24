--[[
	Crafts: effects that are different in each of the nine worlds, because each is made of something else; and the big
	moments of the game that every system may play. All of them are rows of Effects (the elements are explained there).
	Play them through Stage.Moment, which adds sound, lens and buzz; Stage.Fx:Burst(name, ...) is the bare picture.

		floor.<craft>        you go through it: glass, jelly, clay, a seam, a wrapper, paper, film, cotton, moon rock
		evolve.<craft>       what she curls up in for 0.6 s, and how that bursts open
		hatch.<common | uncommon | rare | legendary>
		bang.<mouse | dog | horse | whale | mountain>      the plank snaps up under that much weight
		fullbeat, record, bullseye, together (24 at once), first (pet of a world), page (of the book is full)

	Moments.luau names them for the game: Stage.Moment("floor"), ("evolve"), ("bang", place, { kg = 4000 }) ...
]]

local Curves = require(script.Parent.Curves)

local pop, grow, shrink, swell = Curves.pop, Curves.grow, Curves.shrink, Curves.swell
local FADE, DRAWN, FLASH = Curves.FADE, Curves.DRAWN, Curves.FLASH

local Crafts: { [string]: any } = {}

-- stylua: ignore start

-- ─── What a craft is made of ────────────────────────────────────────────────────────
-- plates: big pieces of the thing itself; bits: small ones, many; air: what hangs about afterwards; joke: one more thing
local MADE = {
	toon = { -- a pane of glass in a comic, with the star that says POW
		plates = { chunk = true, n = 12, size = 1.5, flat = 0.12, shape = "Block", speed = { 14, 30 }, life = { 1, 1.7 }, colour = { "second", "white", "third" } },
		bits = { sprite = "shard", n = 16, life = { 0.6, 1.1 }, speed = { 16, 34 }, size = pop(1.5), colour = { "white", "second" }, from = "ball",
			room = 1.5, drag = 1.4, gravity = 40, turn = 420, glow = 0.3 },
		air = { sprite = "star", n = 9, life = { 0.6, 1.1 }, speed = { 12, 24 }, size = pop(1.6), colour = "gold", from = "ball", room = 1.4, drag = 2.4,
			gravity = 12, turn = 200, glow = 0.4 },
		joke = { sprite = "rays", behind = true, n = 1, life = { 0.45, 0.45 }, size = { { 0, 4 }, { 0.15, 17 }, { 1, 19 } }, see = FLASH, colour = "accent",
			turn = 30, glow = 0.5 },
	},
	jelly = { -- it wobbles three times and lets go with a slurp
		plates = { chunk = true, n = 12, size = 1.3, shape = "Ball", float = 0.55, speed = { 12, 26 }, life = { 1.2, 2 }, colour = { "base", "second", "accent" } },
		bits = { sprite = "drop", n = 18, life = { 0.5, 1 }, speed = { 16, 32 }, size = pop(1.5), colour = { "white", "base" }, from = "up", spread = 62,
			gravity = 58, aim = true },
		air = { sprite = "bubble", n = 9, life = { 1, 1.8 }, speed = { 4, 11 }, size = { { 0, 0.3 }, { 0.2, 2 }, { 0.92, 2.2 }, { 1, 3 } },
			see = { { 0, 0.9 }, { 0.9, 0.9 }, { 1, 0 } }, colour = "white", from = "ball", room = 2, drag = 2, gravity = -5, turn = 20, glow = 0.3 },
		joke = { sprite = "wave", n = 3, life = { 0.45, 0.95 }, size = { { 0, 2 }, { 0.4, 12 }, { 0.6, 10 }, { 1, 17 } }, see = FADE, colour = "accent",
			lie = true, glow = 0.3 },
	},
	clay = { -- a baked plate: cracks, crumbs, and a hole the shape of you
		plates = { chunk = true, n = 14, size = 1.5, flat = 0.4, shape = "Block", speed = { 10, 22 }, life = { 1, 1.7 }, colour = { "base", "third", "second" } },
		bits = { sprite = "crumb", n = 20, life = { 0.6, 1.1 }, speed = { 14, 30 }, size = pop(0.95), colour = { "base", "third" }, from = "up", spread = 65,
			gravity = 55, turn = 320 },
		air = { sprite = "smoke", n = 9, life = { 0.9, 1.7 }, speed = { 5, 12 }, size = grow(4), see = { { 0, 0.7 }, { 1, 0 } }, colour = "dust", from = "ring",
			room = 2.4, drag = 3, gravity = -2, turn = 30 },
		joke = { sprite = "crack", n = 1, life = { 1.3, 1.3 }, size = { { 0, 5 }, { 0.06, 13 }, { 1, 13 } }, see = { { 0, 1 }, { 0.6, 0.9 }, { 1, 0 } },
			colour = "ink", lie = true },
	},
	plush = { -- the seam rips: stuffing comes out, and every button
		plates = { chunk = true, n = 12, size = 1, flat = 0.28, shape = "Cylinder", speed = { 14, 28 }, life = { 1.1, 1.8 }, colour = { "accent", "gold", "second" } },
		bits = { sprite = "wool", n = 20, life = { 0.8, 1.6 }, speed = { 12, 26 }, size = grow(2.8), see = { { 0, 1 }, { 0.6, 0.95 }, { 1, 0 } }, colour = "white",
			from = "ball", room = 1.5, drag = 4, gravity = 4, turn = 60 },
		air = { sprite = "streak", n = 12, life = { 0.5, 0.9 }, speed = { 14, 26 }, size = shrink(1.8), colour = "accent", from = "ring",
			room = 2, drag = 3, gravity = 14, aim = true },
		joke = { sprite = "heart", n = 4, delay = 0.12, life = { 0.8, 1.2 }, speed = { 5, 10 }, size = pop(1.8), colour = "rose", from = "up", spread = 50,
			drag = 1.6, gravity = -3, turn = 24 },
	},
	foil = { -- a sweet is unwrapped: everything glitters
		plates = { chunk = true, n = 14, size = 1.3, flat = 0.06, shape = "Wedge", float = 0.45, speed = { 14, 28 }, life = { 1.2, 2 }, colour = { "base", "accent", "third" } },
		bits = { sprite = "shard", n = 16, life = { 0.7, 1.4 }, speed = { 14, 32 }, size = pop(1.2), colour = { "white", "accent" }, from = "ball", room = 1.4,
			drag = 2.2, gravity = 18, turn = 520, glow = 0.7 },
		air = { sprite = "spark", n = 14, delay = 0.08, life = { 0.4, 1.1 }, speed = { 5, 16 }, size = pop(1.9), colour = "white", from = "ball", room = 2.6,
			drag = 2, turn = 90, glow = 1 },
		joke = { sprite = "streak", n = 14, life = { 0.25, 0.45 }, speed = { 34, 52 }, size = shrink(3), colour = { "white", "second" }, from = "ring",
			room = 1.5, drag = 3, aim = true, glow = 1 },
	},
	painted = { -- through a canvas: paper, brush strokes and wet paint
		plates = { chunk = true, n = 9, size = 1.6, flat = 0.05, shape = "Block", float = 0.35, speed = { 10, 20 }, life = { 1.2, 2 }, colour = { "third", "white" } },
		bits = { sprite = "splat", n = 12, life = { 0.5, 0.95 }, speed = { 14, 30 }, size = pop(2.4), colour = { "white", "rose" }, from = "ball", room = 1.4,
			drag = 1.6, gravity = 34, turn = 160 },
		air = { sprite = "brush", n = 10, life = { 0.7, 1.3 }, speed = { 8, 18 }, size = grow(4.4), see = FADE, colour = "gold", from = "ring",
			room = 2, drag = 3.4, turn = 70 },
		joke = { sprite = "splat", n = 1, life = { 0.9, 0.9 }, size = { { 0, 2 }, { 0.1, 13 }, { 1, 14 } }, see = { { 0, 0.95 }, { 0.5, 0.8 }, { 1, 0 } },
			colour = "accent", lie = true },
	},
	film = { -- the strip tears: white flashes, frames that flutter, ink
		plates = { chunk = true, n = 12, size = 1.4, flat = 0.05, shape = "Block", float = 0.4, speed = { 14, 26 }, life = { 1.2, 2 }, colour = { "ink", "ink", "third" } },
		bits = { sprite = "paper", n = 16, life = { 0.9, 1.7 }, speed = { 14, 30 }, size = pop(1.6), colour = "gold", from = "ball", room = 1.4,
			drag = 2.4, gravity = 10, turn = 380, squash = true },
		air = { sprite = "dustwave", n = 2, delay = 0.04, life = { 0.5, 0.8 }, size = { { 0, 3 }, { 1, 20 } }, see = FADE, colour = "white", lie = true },
		joke = { sprite = "glow", n = 3, life = { 0.06, 0.34 }, size = { { 0, 15 }, { 1, 13 } }, see = { { 0, 0.85 }, { 0.8, 0.85 }, { 1, 0 } }, colour = "white",
			glow = 1 },
	},
	fluff = { -- cotton: no noise at all, only a very big sneeze of wool
		plates = { chunk = true, n = 8, size = 1.5, shape = "Ball", float = 0.18, speed = { 8, 16 }, life = { 1.4, 2.2 }, colour = { "white", "third", "second" } },
		bits = { sprite = "wool", n = 26, life = { 1, 2 }, speed = { 10, 28 }, size = grow(4), see = { { 0, 0.95 }, { 0.5, 0.85 }, { 1, 0 } },
			colour = { "white", "third" }, from = "ball", room = 1.6, drag = 4.4, gravity = -1, turn = 40 },
		air = { sprite = "feather", n = 12, delay = 0.05, life = { 1.4, 2.4 }, speed = { 8, 20 }, size = pop(1.9), colour = { "white", "accent" }, from = "ball",
			room = 1.4, drag = 3.6, gravity = 4, turn = 120 },
		joke = { sprite = "wool", n = 5, life = { 1.6, 2.4 }, speed = { 3, 7 }, size = grow(8), see = { { 0, 0.8 }, { 0.4, 0.6 }, { 1, 0 } }, colour = "white",
			from = "ring", room = 4, drag = 2, turn = 16 },
	},
	moon = { -- rocks that forget to fall down
		plates = { chunk = true, n = 14, size = 1.5, flat = 0.6, float = 0.05, speed = { 7, 15 }, life = { 1.8, 3 }, colour = { "base", "second" } },
		bits = { sprite = "crumb", n = 16, life = { 1.2, 2.2 }, speed = { 8, 20 }, size = pop(0.9), colour = { "base", "white" }, from = "ball", room = 1.6,
			drag = 1.6, gravity = 1, turn = 120 },
		air = { sprite = "smoke", n = 9, life = { 1.2, 2.2 }, speed = { 5, 12 }, size = grow(4), see = { { 0, 0.55 }, { 1, 0 } }, colour = "base", from = "ring",
			room = 2.4, drag = 2.4, turn = 20 },
		joke = { sprite = "spark", n = 14, delay = 0.1, life = { 0.8, 1.8 }, speed = { 6, 22 }, size = pop(2), colour = { "white", "accent" }, from = "ball",
			room = 2, drag = 1.4, turn = 40, glow = 1 },
	},
}

-- The same element, a little different.
local function like(element: any, change: any): any
	local out = table.clone(element)
	for key, value in change do
		out[key] = value
	end
	return out
end

for craft, made in MADE do
	Crafts["floor." .. craft] = {
		{ sprite = "wave", n = 1, life = { 0.4, 0.4 }, size = { { 0, 3 }, { 0.35, 20 }, { 1, 30 } }, see = FLASH, colour = "white", lie = true, glow = 0.6 },
		made.joke, made.plates, made.bits, made.air,
	}
	-- She curls up: pieces of her world fly to her and close around her; then it bursts, and light stands behind her.
	Crafts["evolve." .. craft] = {
		like(made.bits, { n = 22, life = { 0.48, 0.58 }, speed = { 15, 20 }, size = grow(1.5), see = DRAWN, from = "in", room = 9, drag = 0, gravity = 0, glow = 0.55 }),
		{ sprite = "streak", n = 14, life = { 0.5, 0.6 }, speed = { 17, 22 }, size = grow(2.6), see = DRAWN, colour = "light", from = "in", room = 11,
			aim = true, glow = 1 },
		{ sprite = "glow", n = 1, life = { 0.68, 0.68 }, size = { { 0, 0 }, { 0.9, 8 }, { 1, 9 } }, see = { { 0, 0 }, { 0.8, 0.9 }, { 1, 0.5 } }, colour = "light",
			glow = 1 },
		{ sprite = "rays", behind = true, n = 1, delay = 0.6, life = { 1.4, 1.4 }, size = { { 0, 6 }, { 0.12, 24 }, { 1, 29 } }, see = FLASH, colour = "main",
			turn = 50, glow = 1 },
		{ sprite = "wave", n = 1, delay = 0.6, life = { 0.6, 0.6 }, size = { { 0, 3 }, { 1, 36 } }, see = FLASH, colour = "main", lie = true, glow = 1 },
		like(made.joke, { delay = 0.6 }),
		like(made.plates, { delay = 0.6 }),
		like(made.bits, { delay = 0.6 }),
		like(made.air, { delay = 0.64 }),
		{ sprite = "star", n = 14, delay = 0.62, life = { 0.8, 1.6 }, speed = { 18, 36 }, size = pop(1.4), colour = { "white", "main" }, from = "ball",
			room = 1.4, drag = 2, gravity = 12, turn = 220, glow = 0.5 },
		{ lamp = true, delay = 0.55, range = 30, strength = 2, life = { 0.8, 0.8 }, colour = "main" },
	}
end

-- ─── Hatch ──────────────────────────────────────────────────────────────────────────
-- Each is a rung higher: shell and dust; a ring of light; rays; and at last the sky.
local SHELL = { chunk = true, n = 9, size = 0.7, flat = 0.18, speed = { 11, 21 }, life = { 1, 1.6 }, colour = { "white", "light", "main" } }
local PUFF = { sprite = "puff", n = 9, life = { 0.4, 0.85 }, speed = { 7, 14 }, size = grow(2), see = FADE, colour = "white", from = "ball", room = 0.8, drag = 4 }
local HOOP = { sprite = "hoop", n = 1, life = { 0.4, 0.4 }, size = { { 0, 2 }, { 1, 12 } }, see = FLASH, colour = "main", glow = 0.7 }

Crafts["hatch.common"] = {
	SHELL, PUFF,
	{ sprite = "star", n = 5, life = { 0.5, 0.8 }, speed = { 8, 14 }, size = pop(0.9), colour = "main", from = "up", spread = 60, gravity = 16, turn = 200 },
}
Crafts["hatch.uncommon"] = {
	like(SHELL, { n = 11 }), PUFF, HOOP,
	like(HOOP, { delay = 0.12, colour = "white", size = { { 0, 2 }, { 1, 9 } } }),
	{ sprite = "star", n = 12, life = { 0.7, 1.2 }, speed = { 12, 24 }, size = pop(1.3), colour = { "white", "main" }, from = "up", spread = 70, gravity = 16,
		turn = 200, glow = 0.4 },
}
Crafts["hatch.rare"] = {
	like(SHELL, { n = 14, speed = { 14, 28 } }), PUFF, HOOP,
	{ sprite = "rays", behind = true, n = 1, life = { 1.5, 1.5 }, size = { { 0, 5 }, { 0.12, 24 }, { 1, 28 } }, see = FLASH, colour = "main", turn = 40, glow = 1 },
	{ sprite = "wave", n = 1, life = { 0.6, 0.6 }, size = { { 0, 3 }, { 1, 30 } }, see = FLASH, colour = "light", lie = true, glow = 0.8 },
	{ sprite = "star", n = 18, life = { 0.8, 1.6 }, speed = { 18, 34 }, size = pop(1.5), colour = { "white", "main" }, from = "ball", room = 1, drag = 2,
		gravity = 10, turn = 200, glow = 0.6 },
	{ sprite = "spark", n = 14, delay = 0.2, life = { 0.8, 1.6 }, speed = { 3, 9 }, size = pop(1.5), colour = "white", from = "ball", room = 4, gravity = -3, glow = 1 },
	{ lamp = true, range = 34, strength = 4, life = { 1.4, 1.4 }, colour = "main" },
}
Crafts["hatch.legendary"] = {
	like(SHELL, { n = 18, speed = { 18, 36 }, colour = { "gold", "white", "main" } }), PUFF,
	{ pillar = true, tall = 160, wide = 10, life = { 2.6, 2.6 }, colour = "main" },
	{ sprite = "rays", behind = true, n = 2, life = { 2.4, 2.8 }, size = { { 0, 6 }, { 0.08, 32 }, { 1, 38 } }, see = { { 0, 1 }, { 0.6, 0.6 }, { 1, 0 } },
		colour = "gold", turn = 34, glow = 1 },
	{ sprite = "wave", n = 1, life = { 0.8, 0.8 }, size = { { 0, 3 }, { 1, 60 } }, see = FLASH, colour = "light", lie = true, glow = 1 },
	like(HOOP, { delay = 0.1, colour = "gold", life = { 0.8, 0.8 }, size = { { 0, 3 }, { 1, 32 } }, glow = 1 }),
	{ sprite = "star", n = 28, life = { 1.2, 2.4 }, speed = { 24, 52 }, size = pop(1.9), colour = { "white", "main" }, from = "ball", room = 1.5, drag = 2,
		gravity = 10, turn = 180, glow = 0.6 },
	{ sprite = "petal", n = 16, delay = 0.05, life = { 2, 3.2 }, speed = { 20, 40 }, size = pop(1.4), colour = "gold", from = "up", spread = 70,
		drag = 2.6, gravity = 8, turn = 150, glow = 0.4 },
	{ sprite = "spark", n = 20, delay = 0.3, life = { 1.4, 2.8 }, speed = { 2, 10 }, size = pop(1.7), colour = "white", from = "ball", room = 8, gravity = -3, glow = 1 },
	{ lamp = true, range = 60, strength = 5, life = { 2.4, 2.4 }, colour = "main" },
}

-- ─── The bang, by weight ────────────────────────────────────────────────────────────
local function ringOut(n: number, size: number, speed: number): any
	return { sprite = "puff", n = n, life = { 0.5, 1.2 }, speed = { speed * 0.55, speed }, size = grow(size), see = FADE, colour = "dust", from = "ring",
		room = 2, drag = 4, gravity = -4, turn = 60 }
end
local function flatWave(delay: number?, life: number, size: number, colour: string): any
	return { sprite = "wave", n = 1, delay = delay, life = { life, life }, size = { { 0, 3 }, { 0.35, size * 0.65 }, { 1, size } }, see = FLASH, colour = colour,
		lie = true, glow = 0.6 }
end

Crafts["bang.mouse"] = { -- as if somebody had dropped a sock
	ringOut(5, 1.2, 7),
	{ sprite = "star", n = 1, life = { 0.7, 0.7 }, speed = { 9, 9 }, size = pop(1.1), colour = "gold", from = "up", spread = 8, gravity = 22, turn = 260 },
}
Crafts["bang.dog"] = {
	flatWave(nil, 0.35, 13, "white"), ringOut(12, 2.2, 18),
	{ sprite = "streak", n = 8, life = { 0.25, 0.4 }, speed = { 22, 36 }, size = shrink(1.9), colour = "light", from = "up", spread = 55, drag = 3, aim = true },
	{ chunk = true, n = 5, size = 0.4, speed = { 12, 20 }, life = { 0.7, 1.1 }, colour = "base" },
}
Crafts["bang.horse"] = {
	flatWave(nil, 0.4, 22, "white"), ringOut(18, 3.2, 30),
	{ sprite = "crack", n = 1, life = { 1.4, 1.4 }, size = { { 0, 6 }, { 0.05, 9 }, { 1, 9 } }, see = { { 0, 0.5 }, { 0.4, 0.42 }, { 1, 0 } }, colour = "ink", lie = true },
	{ sprite = "streak", n = 14, life = { 0.3, 0.5 }, speed = { 30, 52 }, size = shrink(2.8), colour = { "white", "main" }, from = "up", spread = 48, drag = 3,
		aim = true, glow = 0.6 },
	{ chunk = true, n = 12, size = 0.7, speed = { 18, 32 }, life = { 1, 1.7 }, colour = { "base", "third" } },
}
Crafts["bang.whale"] = {
	flatWave(nil, 0.5, 34, "white"), flatWave(0.09, 0.7, 26, "gold"), ringOut(24, 4.6, 44),
	{ sprite = "crack", n = 1, life = { 2, 2 }, size = { { 0, 9 }, { 0.05, 16 }, { 1, 16 } }, see = { { 0, 0.55 }, { 0.4, 0.45 }, { 1, 0 } }, colour = "ink", lie = true },
	{ sprite = "rays", behind = true, n = 1, life = { 0.7, 0.7 }, size = { { 0, 6 }, { 0.15, 26 }, { 1, 32 } }, see = FLASH, colour = "gold", turn = 40, glow = 1 },
	{ sprite = "streak", n = 22, life = { 0.35, 0.65 }, speed = { 44, 78 }, size = shrink(3.8), colour = { "white", "gold" }, from = "up", spread = 42, drag = 2.6,
		aim = true, glow = 0.8 },
	{ chunk = true, n = 20, size = 1.1, speed = { 24, 46 }, life = { 1.3, 2.2 }, colour = { "base", "third", "second" } },
	{ sprite = "smoke", n = 7, delay = 0.14, life = { 1.6, 2.6 }, speed = { 2, 5 }, size = grow(7), see = { { 0, 0 }, { 0.2, 0.4 }, { 1, 0 } }, colour = "dust",
		from = "ring", room = 5, drag = 1, gravity = -1, turn = 14 },
}
Crafts["bang.mountain"] = { -- the ground forgets how to be flat
	flatWave(nil, 0.6, 52, "white"), flatWave(0.1, 0.8, 44, "gold"), flatWave(0.24, 1, 60, "main"), ringOut(30, 6.5, 62),
	{ pillar = true, tall = 180, wide = 13, life = { 1.6, 1.6 }, colour = "gold" },
	{ sprite = "crack", n = 1, life = { 2.6, 2.6 }, size = { { 0, 14 }, { 0.05, 27 }, { 1, 27 } }, see = { { 0, 0.6 }, { 0.5, 0.5 }, { 1, 0 } }, colour = "ink", lie = true },
	{ sprite = "rays", behind = true, n = 1, life = { 1.1, 1.1 }, size = { { 0, 10 }, { 0.12, 46 }, { 1, 58 } }, see = FLASH, colour = "gold", turn = 34, glow = 1 },
	{ sprite = "streak", n = 30, life = { 0.5, 0.9 }, speed = { 70, 130 }, size = shrink(5.5), colour = { "white", "gold" }, from = "up", spread = 34, drag = 2.2,
		aim = true, glow = 1 },
	{ chunk = true, n = 30, size = 1.7, speed = { 32, 66 }, life = { 1.7, 2.8 }, colour = { "base", "third", "second" } },
	{ sprite = "smoke", n = 10, delay = 0.16, life = { 2, 3.4 }, speed = { 3, 8 }, size = grow(9), see = { { 0, 0 }, { 0.2, 0.45 }, { 1, 0 } }, colour = "dust",
		from = "ring", room = 9, drag = 1, gravity = -1, turn = 12 },
	{ lamp = true, range = 60, strength = 5, life = { 1.2, 1.2 }, colour = "gold" },
}

-- ─── The others ─────────────────────────────────────────────────────────────────────
-- Four taps on the beat: a ring for each, one after the other, as they were clapped.
Crafts.fullbeat = {
	{ sprite = "rays", behind = true, n = 1, life = { 1.1, 1.1 }, size = { { 0, 6 }, { 0.12, 26 }, { 1, 34 } }, see = FLASH, colour = "gold", turn = 40, glow = 1 },
	{ sprite = "hoop", n = 1, life = { 0.5, 0.5 }, size = { { 0, 2 }, { 1, 14 } }, see = FLASH, colour = "white", glow = 1 },
	{ sprite = "hoop", n = 1, delay = 0.125, life = { 0.5, 0.5 }, size = { { 0, 2 }, { 1, 19 } }, see = FLASH, colour = "gold", glow = 1 },
	{ sprite = "hoop", n = 1, delay = 0.25, life = { 0.5, 0.5 }, size = { { 0, 2 }, { 1, 24 } }, see = FLASH, colour = "rose", glow = 1 },
	{ sprite = "hoop", n = 1, delay = 0.375, life = { 0.7, 0.7 }, size = { { 0, 2 }, { 1, 34 } }, see = FLASH, colour = "white", glow = 1 },
	{ sprite = "star", n = 22, delay = 0.375, life = { 0.8, 1.6 }, speed = { 22, 44 }, size = pop(1.8), colour = { "gold", "white" }, from = "ball", room = 1.5,
		drag = 2.2, gravity = 8, turn = 220, glow = 0.6 },
	{ sprite = "paper", n = 16, delay = 0.375, life = { 1.2, 2.2 }, speed = { 18, 36 }, size = pop(1), colour = "accent", from = "up", spread = 50,
		drag = 2.4, gravity = 16, turn = 420, squash = true },
}
-- Higher than ever: light shoots up from under you, and a fountain of gold comes down.
Crafts.record = {
	{ sprite = "rays", behind = true, n = 1, life = { 1.8, 1.8 }, size = { { 0, 5 }, { 0.1, 22 }, { 1, 27 } }, see = FLASH, colour = "gold", turn = 30, glow = 1 },
	{ sprite = "streak", n = 16, life = { 0.5, 0.8 }, speed = { 34, 60 }, size = shrink(3), colour = { "white", "gold" }, from = "up", spread = 14, drag = 2, aim = true, glow = 1 },
	{ sprite = "coin", n = 14, delay = 0.08, life = { 1.1, 1.8 }, speed = { 26, 40 }, size = pop(1.4), colour = "gold", from = "up", spread = 26, gravity = 46, turn = 340 },
	{ sprite = "paper", n = 18, life = { 1.4, 2.4 }, speed = { 22, 40 }, size = pop(1), colour = "accent", from = "up", spread = 40, drag = 2.4, gravity = 16,
		turn = 420, squash = true },
	{ sprite = "hoop", n = 1, life = { 0.5, 0.5 }, size = { { 0, 2 }, { 1, 18 } }, see = FLASH, colour = "gold", glow = 1 },
	{ sprite = "star", n = 14, delay = 0.12, life = { 0.9, 1.7 }, speed = { 16, 32 }, size = pop(1.6), colour = { "white", "gold" }, from = "ball", room = 1, drag = 2,
		gravity = 8, turn = 200, glow = 0.6 },
}
-- The rings of the target jump out of the ground, red and white, and flowers fall on you.
Crafts.bullseye = {
	{ sprite = "hoop", n = 1, life = { 0.8, 0.8 }, size = { { 0, 2 }, { 0.25, 9 }, { 1, 10 } }, see = FLASH, colour = "rose", lie = true, glow = 0.5 },
	{ sprite = "hoop", n = 1, delay = 0.07, life = { 0.8, 0.8 }, size = { { 0, 3 }, { 0.25, 15 }, { 1, 16 } }, see = FLASH, colour = "white", lie = true, glow = 0.7 },
	{ sprite = "hoop", n = 1, delay = 0.14, life = { 0.9, 0.9 }, size = { { 0, 4 }, { 0.25, 22 }, { 1, 24 } }, see = FLASH, colour = "rose", lie = true, glow = 0.5 },
	{ pillar = true, tall = 60, wide = 5, life = { 0.9, 0.9 }, colour = "light" },
	{ sprite = "petal", n = 26, life = { 1.4, 2.6 }, speed = { 16, 34 }, size = pop(1.3), colour = { "rose", "white" }, from = "up", spread = 58, drag = 3, gravity = 7, turn = 160 },
	{ sprite = "star", n = 10, delay = 0.05, life = { 0.7, 1.2 }, speed = { 16, 28 }, size = pop(1.5), colour = "gold", from = "up", spread = 65, gravity = 18, turn = 220, glow = 0.5 },
}
-- 24 at once: a ring of comets goes up around the square. One effect for all, or the pools would be empty after four.
Crafts.together = {
	flatWave(nil, 0.9, 74, "white"), flatWave(0.12, 1.1, 90, "gold"),
	{ sprite = "streak", n = 40, life = { 0.9, 1.5 }, speed = { 90, 150 }, size = shrink(7), colour = { "white", "gold" }, from = "up", spread = 7, room = 16, drag = 1, aim = true, glow = 1 },
	{ sprite = "puff", n = 34, life = { 0.8, 1.7 }, speed = { 16, 40 }, size = grow(6.5), see = FADE, colour = "dust", from = "ring", room = 15, drag = 3, gravity = -4, turn = 50 },
	{ pillar = true, tall = 240, wide = 18, life = { 1.8, 1.8 }, colour = "gold" },
	{ sprite = "rays", behind = true, n = 2, life = { 1.5, 1.9 }, size = { { 0, 12 }, { 0.12, 62 }, { 1, 80 } }, see = FLASH, colour = "gold", turn = 26, glow = 1 },
	{ sprite = "paper", n = 40, delay = 0.1, life = { 2, 3.6 }, speed = { 44, 86 }, size = pop(2.2), colour = "accent", from = "up", spread = 34, drag = 1.8, gravity = 14,
		turn = 420, squash = true },
	{ sprite = "star", n = 30, delay = 0.15, life = { 1.4, 2.6 }, speed = { 40, 90 }, size = pop(3.4), colour = { "white", "gold" }, from = "up", spread = 50, drag = 1.6, gravity = 10,
		turn = 200, glow = 0.7 },
	{ lamp = true, range = 60, strength = 5, life = { 1.6, 1.6 }, colour = "gold" },
}
-- The first pet of a world: its whole world opens behind her like a paper flower.
Crafts.first = {
	{ sprite = "rays", behind = true, n = 1, life = { 2.2, 2.2 }, size = { { 0, 5 }, { 0.12, 26 }, { 1, 30 } }, see = { { 0, 1 }, { 0.7, 0.7 }, { 1, 0 } }, colour = "second", turn = 24, glow = 0.8 },
	{ sprite = "hoop", n = 1, life = { 0.7, 0.7 }, size = { { 0, 2 }, { 1, 22 } }, see = FLASH, colour = "accent", glow = 0.7 },
	{ sprite = "petal", n = 22, life = { 1.6, 2.8 }, speed = { 18, 34 }, size = pop(1.9), colour = { "white", "base" }, from = "ball", room = 1, drag = 3, gravity = 5, turn = 150 },
	{ sprite = "petal", n = 18, delay = 0.1, life = { 1.6, 2.8 }, speed = { 14, 28 }, size = pop(1.7), colour = { "white", "accent" }, from = "ball", room = 1, drag = 3, gravity = 5, turn = 150 },
	{ sprite = "star", n = 14, delay = 0.2, life = { 1, 1.8 }, speed = { 14, 26 }, size = pop(1.4), colour = { "gold", "white" }, from = "up", spread = 60, gravity = 12, turn = 200, glow = 0.5 },
	{ sprite = "spark", n = 14, delay = 0.35, life = { 1, 2 }, speed = { 2, 6 }, size = pop(1.5), colour = "white", from = "ball", room = 5, gravity = -2, glow = 1 },
}
-- A page of the book is full: sheets fly up, a big star is stamped on it.
Crafts.page = {
	{ sprite = "star", n = 1, life = { 1, 1 }, size = { { 0, 14 }, { 0.12, 6 }, { 0.2, 7.5 }, { 0.8, 7 }, { 1, 0 } }, see = { { 0, 0.2 }, { 0.12, 1 }, { 1, 1 } }, colour = "gold", glow = 0.4 },
	{ sprite = "wave", n = 1, delay = 0.12, life = { 0.45, 0.45 }, size = { { 0, 4 }, { 1, 17 } }, see = FLASH, colour = "gold", glow = 0.8 },
	{ chunk = true, n = 10, delay = 0.12, size = 1.2, flat = 0.04, shape = "Block", float = 0.22, speed = { 12, 24 }, life = { 1.6, 2.6 }, colour = { "white", "third" } },
	{ sprite = "paper", n = 18, delay = 0.12, life = { 1.4, 2.4 }, speed = { 14, 30 }, size = pop(1.1), colour = "accent", from = "up", spread = 60, drag = 2.4, gravity = 12,
		turn = 380, squash = true },
	{ sprite = "spark", n = 14, delay = 0.2, life = { 0.8, 1.6 }, speed = { 4, 12 }, size = swell(2), colour = "white", from = "ball", room = 3, drag = 1.6, glow = 1 },
}
-- stylua: ignore end

return Crafts
