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
		-- What the ranch itself puts there (systems/ranch, World/Marks.luau): keepsakes, lanterns, ...
		{ -18, -20, 4 },
		{ -20, -5, 4 },
		{ -30, -23, 4 },
		{ -25, 8, 4 },
		{ -42, -25, 4 },
		{ -36, 12, 4 },
		{ -53, -20, 4 },
		{ -47, 11, 4 },
		{ -54.5, 1, 4 },
		{ 28, 10, 2 },
		{ 24, -21, 2 },
		{ -9, -8, 2 },
		{ 5, 27, 2 },
		{ 9, -51, 2 },
		{ 11, -12, 2 }, -- carrot
		{ 14, 4, 2 }, -- sprinkler
		{ 31, -19, 2 }, -- sunflower
		{ 47, -36, 3 }, -- scarecrow
		{ 51.5, -49.5, 10 }, -- the medal shelf (milestones/Config.WALL)
		{ -3, 51, 5 }, -- treehouse
		{ -6, -17, 4 }, -- monument
	},
	-- ... and boxes { x from, x to, z from, z to }: the ramp, the plank and its place in the air
	BOXES = { { -58, 34, -43, -25 } },

	-- Who lives on every ranch (content/Decor.Corner): in studs and degrees.
	CORNER = {
		corner_wagon = { x = 47, z = 43, turn = -125 },
		corner_chest = { x = 36, z = 34, turn = -150 },
		corner_mirror = { x = 35, z = 47, turn = -118 },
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
