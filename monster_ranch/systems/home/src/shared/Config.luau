--!strict
--[[
	Home: the numbers (design/wild/NUMBERS.md 6). x and z are studs in the frame of the ranch: its middle is 0, 0 and the gate is
	at +z, toward the middle of the land; so a ranch looks the same wherever the giant under it lies down.
]]
return {
	CELL = 2, -- studs of the grid
	SNUG = 0.75, -- pieces may stand this much closer than their circles: it forgives
	REACH = 18, -- cells the finger may be off: the piece looks for the nearest free spot
	WIDE = 14, -- a large thing keeps only so much ground for itself: one walks under a mushroom as high as a hill
	ROUND = { 3, 11, 24, 40 }, -- half the width a thing may have at most, by its size
	FAMILIES = 36, -- so many of them are a light of the home at most
	FENCE = 62, -- so far from the middle a ranch reaches
	UNDER = 12, -- studs: so far below its deck one is not on a ranch that walks, but under it
	PAIRS = 2, -- pictures of a first hill on her walls; the rest of the windows is for the nights
	LIGHT = { hour = 6, least = 240, most = 3 }, -- a guest's light burns till this hour, at least so many seconds; so many at a gate
	SLEEP = { 20.5, 6.2 }, -- the hours at which those at home sleep
	NEAR = 14, -- studs from a thing to pocket it
	STONE = 3, -- units of stuff one stone of the press stands for in a step
	GATE = { x = 0, z = 46, r = 8 },
	NEST = { x = -36, z = -36, r = 13 }, -- the corner of the cradle (system nests, Config.PLACE)
	-- The village under the doorstep: a plank on four legs. Things as small as a kitten within `street` are its houses.
	TOWN = { x = 17, z = 21, r = 5, street = 15 },
	POCKET = { 12, 18, 24, 30, 36, 42, 48, 54, 60, 60 }, -- things in the bag, by step
	INVITED = 50,
	CASES = 20, -- suitcases
	KIND = 45, -- stars for each new kind of thing that finds its place, once for ever
	BRICK = 5, -- stars for one more brick
	COPY = { stars = 40, stuff = 2 }, -- one more of what was found in a land
	HILLS = 3, -- things as large as a hill on one ranch

	-- The letterbox, seen from the gate; from this step on, and so much fits into it.
	BOX = { x = -5.4, z = -5, step = 7, most = 12 },
	-- The one underneath gets up at the next Hill after the home has so many lights: the lamps on his collar.
	-- He dreams of one after so many seconds of play without.
	GIANT = { lights = 8, dreams = 3600, away = 6 * 3600, wait = 150 }, -- back after so long away he lets her look round first
	-- What a step brings, as pictures on his sign (UI.Icon): room and a workplace; bell and light; rooms; one more
	-- workplace, and a shop as soon as shops are open (content/Opening); the hem; light and letterbox;
	-- the flag of the parade; light; a little one on his back.
	BRINGS = {
		[2] = { "hammer", "comet" },
		[3] = { "note", "comet" },
		[4] = { "home" },
		[5] = { "hammer", { "bag", "shops" } },
		[6] = { "rainbow" },
		[7] = { "comet", "gift" },
		[8] = { "flag" },
		[9] = { "comet" },
		[10] = { "egg" },
	} :: { [number]: { any } }, -- an icon, or { icon, what has to be open for it }
	-- One colour for each land: roofs of its rooms, its stuff on the sign.
	HUE = {
		toon = 0xF0553F,
		jelly = 0x7FE0B0,
		clay = 0xD98A5A,
		plush = 0xFF9CC2,
		foil = 0xA98CF0,
		painted = 0x7FB4E8,
		film = 0x8C8478,
		fluff = 0xFFC9E6,
		moon = 0x7D86D8,
	} :: { [string]: number },

	AWAY = 600, -- seconds she has been away: then she wakes at home, else where she was
	TELLS = 4, -- so many things get a light when she wakes; the eye and a sound go to the first alone
	-- Who comes first, by the name it said to Home:Morning. Somebody not named here comes after the village, before the pranks.
	TOLD = { "bowl", "sack", "nests", "visitor", "bloom", "village" },
	-- Seconds she was away: from the first on somebody has missed her (they have built her and dance round it), from the second on
	-- somebody has kept something for her. Never more for more days, and nobody says how long it was.
	MISSED = { 3 * 86400, 14 * 86400 },
	BRICKS = { { 0, 0 }, { 2, 1 }, { 8, 0 }, { 28, 0 } }, -- the present: studs along the row and size; the last two would like to be larger

	-- By step. `kinds` stuffs, `n` of each, and stars, bring the home to this step.
	STEPS = {
		{ pieces = 40, edge = 34, places = 2, hours = 2, kinds = 0, n = 0, stars = 0 },
		{ pieces = 60, edge = 37, places = 3, hours = 3, kinds = 1, n = 20, stars = 300 },
		{ pieces = 80, edge = 40, places = 4, hours = 4, kinds = 2, n = 30, stars = 900 },
		{ pieces = 110, edge = 42, places = 5, hours = 5, kinds = 3, n = 40, stars = 2000 },
		{ pieces = 140, edge = 44, places = 6, hours = 6, kinds = 4, n = 50, stars = 4000 },
		{ pieces = 170, edge = 45, places = 7, hours = 7, kinds = 5, n = 65, stars = 7000 },
		{ pieces = 200, edge = 46, places = 8, hours = 8, kinds = 6, n = 80, stars = 11000 },
		{ pieces = 230, edge = 47, places = 9, hours = 9, kinds = 7, n = 100, stars = 16000 },
		{ pieces = 260, edge = 48, places = 10, hours = 10, kinds = 8, n = 125, stars = 24000 },
		{ pieces = 300, edge = 48, places = 12, hours = 12, kinds = 9, n = 170, stars = 36000 },
	},

	-- A finished piece of content/Decor is made at home: so much for each heart it cost in the old game.
	TOY = { stars = 60, stuff = 3 },
	FIRST_TOY = "toon_bouncer", -- the very first one is a present, whatever she has

	-- Visitors come every so many hours, one for each so many pieces, three at most; a call tower at work calls one more.
	GUESTS = { hours = 6, each = 6, most = 3, stay = 3 }, -- stay = so often it has to have liked it here
	-- A gift: { kind, how many, how often }. Things, never stars (NUMBERS 21.28); stuff is what the visitor itself is made of.
	GIFTS = { { "stuff", 12, 5 }, { "treat", 2, 4 }, { "stuff", 10, 3 }, { "thing", 1, 2 }, { "seed", 1, 2 } },

	-- A slow seed (ACTIVITIES 56) grows as long as a light of the home shines in it, here or away. Hours of light, and how strong
	-- the light of each size is: 48, 16 or 6 hours. It becomes a bell flower in the stuff of its nearest neighbour.
	SEED = { id = "home_seed", hours = 48, light = { 0, 1, 3, 8 } },

	-- Which free place a newcomer gets first: nearest to the bridge where the first friend comes along, for that is where she comes from (27 Dec
	-- 2026; before that it was Washing Street, half a land away). Then by number.
	FIRST = { "s15", "s16", "s14", "s17", "s13", "s18", "s20", "s1" },
	-- What stands on a new ranch: the first workplace, a mill without wind.
	START = { { "work_mill", -14, 4, 1 } },
}
