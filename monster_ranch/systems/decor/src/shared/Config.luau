--!strict
-- Decor: places, limits and presents.

local Ranch = require(game:GetService("ReplicatedStorage").Content.Ranch)

return {
	CELL = 2, -- studs of the grid
	EDGE = 58, -- so far from the middle a piece may reach
	MOST = 40, -- pieces that stand on one ranch
	OWNED = 20, -- of one piece
	SNUG = 0.8, -- pieces may stand this much closer than their circles: it forgives
	REACH = 14, -- cells the finger may be off: the piece looks for the nearest free spot

	-- Where nothing may stand, or nobody could play any more: circles { x, z, radius } ...
	ROUND = {
		{ Ranch.PAD.X, Ranch.PAD.Z, 9 },
		{ Ranch.CRADLE.X, Ranch.CRADLE.Z, 5 },
		{ Ranch.JAR.X, Ranch.JAR.Z, 6 },
		{ Ranch.PILE.X, Ranch.PILE.Z, 8 },
		{ Ranch.RULER.X, Ranch.RULER.Z, 4 },
		{ Ranch.HILL.X, Ranch.HILL.Z, 18 },
		{ Ranch.GATE.X, Ranch.GATE.Z, 10 },
		{ -40, -6, 9 }, -- pond
		{ 47, 10, 4 }, -- where the player comes home
		{ 45, 41, 13 }, -- the wagon, the mirror and the chest (Corner)
	},
	-- ... and boxes { x from, x to, z from, z to }: the ramp, the plank and its place in the air
	BOXES = { { -58, 34, -43, -25 } },

	CORNER = {
		WAGON = Vector3.new(47, 0, 43),
		MIRROR = Vector3.new(36, 0, 48),
		CHEST = Vector3.new(37, 0, 35),
	},

	-- The first piece of a world comes when the world opens, three when its page is full.
	WELCOME = {
		toon = "toon_bouncer",
		jelly = "jelly_whale",
		clay = "clay_wheel",
		plush = "plush_bed",
		foil = "foil_popper",
		painted = "painted_puddles",
		film = "film_pianola",
		fluff = "fluff_yeti",
		moon = "moon_float",
	} :: { [string]: string },
	PAGE = {
		toon = { "toon_fountain", "toon_cannon", "toon_swing" },
		jelly = { "jelly_carousel", "jelly_choir", "jelly_aqua" },
		clay = { "clay_volcano", "clay_copy", "clay_mud" },
		plush = { "plush_fort", "plush_theatre", "plush_clock" },
		foil = { "foil_ferris", "foil_dance", "foil_robot" },
		painted = { "painted_easel", "painted_swirl", "painted_falls" },
		film = { "film_train", "film_door", "film_cloud" },
		fluff = { "fluff_globe", "fluff_mammoth", "fluff_aurora" },
		moon = { "moon_ufo", "moon_orbit", "moon_rocket" },
	} :: { [string]: { string } },
}
