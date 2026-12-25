--[[
	Hills: the numbers of the event, and one row for each Hill. Seconds and studs.

	A row: key, n (1 to 3), land, name, line, friend (its land's +1 Big), x, z, turn (degrees; the front of its frame, +z, turned about y).
	Places are written as in content/lands/, from the middle of the land; here they become places of the world.
	  form    id in Forms.luau         y   the ground under its middle: both sides ask the land when they start
	  spots   four itches in its own frame: { x, z, r, size, share, kind }
	            size   the body that can scratch there      share  of twenty hands, how many it wants
	            kind   "stay" = be there, "run" = gallop about there, "light" = 8 Big together, in any bodies
	  storm   where it hides as a house: { x, z } in the world, one after the other
	  round   the road it gallops as a horse, a closed line
	  hides   where it sits as a kitten; at least three
	  door    of the Hollow
	  pair    (in a spot) the number of another one: with two people or more both have to be scratched at once
	  ways    how it goes, for the picture (client/Ways.luau): house = "hop" | "ink", horse = "drawn", kitten = "cover" | "well";
	          scale = of the cover; lit = the cover on the place where it really is
	          cover = the recipe that stands on each hiding place, say = the sound it makes when somebody under it cannot hold still
	  song    another place where its chord can be played, and the cue that says somebody has (a friend; systems/toon: the wet stones of the lake)
	  shakes  true: it shakes itself like a wet dog; whoever is not of plush flies off (Event.shakes)
]]

local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)
local Skies = require(game:GetService("ReplicatedStorage").Content.Skies)
local Wonders = require(game:GetService("ReplicatedStorage").Content.Wonders)

local Config = {
	EVERY = Wonders.HOUR / 3, -- a gong: a little less than twenty minutes, so that whoever always plays at the same time meets everything (D169)
	WARN = 60, -- so long before it the Gong Stone trembles
	NEAR = 420, -- who is asked what he does
	ACTIVE = 20, -- who held an itch or pulled so shortly ago counts, nobody else
	HOLLOW = 600,
	TIRED = 900, -- who was awake so shortly ago is not woken for a story
	TURNS = 25, -- seconds until it turns over for one player

	WAKE = 14, -- gong, ear, birds, it stands, it lies down again and itches
	UP = { 4.6, 11.4 }, -- between these two it is on its feet, and nothing to stand on
	ITCH = 200, -- then it rolls about and scratches itself
	SCRATCH = { stay = 25, run = 22, light = 24 }, -- seconds of work of the hands a spot wants
	DOUBLE = 11, -- lights of one player: a hill and a house at the same time
	APART = 0.3, -- so much counts when only one of a pair is scratched
	TAP = 0.4, -- a tap is worth so many seconds, twice a second at most
	RUN = 14, -- studs a second that count as galloping

	PULL_FROM = 190, -- studs from its middle, as long as it is a Hill; 110 later
	PULL = 5, -- seconds of one hand
	PULL_SHARE = 0.55, -- and of twenty people so many must hold
	LAUGH = 20, -- it cannot laugh longer than that: pop
	LAUGH_LEAST = 4, -- so that everybody has a ribbon in his hand once

	STORM = { speed = 31, sees = 150, bump = 30, sit = 2.2, time = 75, needs = { 2, 3, 4 } },
	GALLOP = { speed = 49, slow = 30, every = 5, reach = 30, ride = 13, time = 80 },
	HIDE = { speed = 42, reach = 13, seek = 70, time = 75, finds = { 2, 3, 4 } },

	FEAST = 60, -- twenty giants around a kitten
	FEAST_LEAST = 24,
	GIVE = 1.6, -- seconds of holding until all the Big is given back
	HOME = 11, -- it grows, trots to its bed and lies down
	MOST = 420, -- it is up no longer than that: when nearly all runs to its end, the later parts are shorter
	LEAST = { itch = 60, laugh = 10, run = 30, hide = 30, feast = 40 }, -- but not shorter than that

	HELPED = 3, -- so much help and one is a helper
	PAR = 60, -- so much help is a full share
	PHOTO = 90, -- so long from the feast on every helper has eight lights in his hand
	CHORD = 10, -- hearts of the land, unless the story knows better (Story:Needed)
	CALLED = { people = 6, times = 0.8 },
	CALL_FROM = 200,
	RAIN = { after = 90, long = 240, ahead = 20 }, -- so long after it got up it wrings out a cloud of its own weather (design/wild/CLOUDS.md)
	STONES = { { -34, 152 }, { -8, 166 }, { 40, 168 } }, -- its chord, in its own frame: for a kitten, a horse, a house
	CALL_LAST = 720, -- a gong nearer than this belongs to whoever is called: his feast and his Hollow would not be over before it
	SNORE = 20, -- so long before the Hollow shuts it snores louder and louder
}

local LIGHTS = 8

local Rows: { any } = {
	{
		key = "g_toon_1",
		n = 1,
		land = "toon",
		name = "Bolster",
		line = "staticat",
		friend = true,
		song = { cue = "Toon.Chord", x = 0, z = 95, r = 145 },
		x = 365,
		z = -75,
		turn = -76,
		form = "bolster",
		spots = {
			{ id = "ear", x = -25, z = 64, r = 22, size = 0, share = 0.25, kind = "stay" },
			{ id = "back", x = 0, z = -26, r = 46, size = 1, share = 0.4, kind = "run" },
			{ id = "flank", x = -92, z = -34, r = 36, size = 2, share = 0.15, kind = "stay" },
			{ id = "nose", x = 0, z = 140, r = 46, size = 3, share = 0.05, kind = "light" },
		},
		storm = { { 275, 20 }, { 180, -180 }, { 60, -230 }, { 200, -290 }, { 262, -120 }, { 210, 60 } },
		round = {
			{ 302, 110 },
			{ 265, 235 },
			{ 225, 325 },
			{ 170, 345 },
			{ 90, 345 },
			{ 8, 352 },
			{ -40, 365 },
			{ -125, 390 },
			{ -40, 365 },
			{ 8, 352 },
			{ 90, 345 },
			{ 170, 345 },
			{ 225, 325 },
			{ 265, 235 },
			{ 302, 110 },
			{ 300, 30 },
			{ 275, -40 },
			{ 285, -165 },
			{ 170, -255 },
			{ 285, -165 },
			{ 275, -40 },
			{ 300, 30 },
		},
		hides = {
			{ 338, 118 },
			{ 362, 122 },
			{ 398, 120 },
			{ 346, 150 },
			{ 378, 146 },
			{ 408, 152 },
			{ 336, 178 },
			{ 366, 180 },
			{ 396, 176 },
		},
		door = { 300, 2 },
	},
	{
		key = "g_toon_2",
		n = 2,
		land = "toon",
		name = "Posy",
		line = "budling",
		x = 330,
		z = -330,
		turn = -45,
		form = "posy",
		ways = { house = "hop", kitten = "cover", cover = "toon/posy_tulip" },
		spots = {
			{ id = "left", x = -44, z = 98, r = 24, size = 0, share = 0.2, kind = "stay", pair = 2 },
			{ id = "right", x = 40, z = 102, r = 24, size = 0, share = 0.2, kind = "stay", pair = 1 },
			{ id = "tail", x = 84, z = -36, r = 36, size = 1, share = 0.3, kind = "run" },
			{ id = "back", x = 0, z = -112, r = 38, size = 2, share = 0.12, kind = "stay" },
		},
		storm = {
			{ 224, -224 },
			{ 412, -187 },
			{ 197, -307 },
			{ 300, -163 },
			{ 471, -279 },
			{ 171, -256 },
			{ 354, -192 },
		},
		round = { -- from flower to flower, zigzag
			{ 498, -330 },
			{ 445, -288 },
			{ 459, -222 },
			{ 391, -224 },
			{ 359, -165 },
			{ 309, -210 },
			{ 246, -185 },
			{ 237, -252 },
			{ 172, -273 },
			{ 208, -330 },
			{ 172, -387 },
			{ 237, -408 },
			{ 246, -475 },
			{ 309, -450 },
			{ 359, -495 },
			{ 391, -436 },
			{ 459, -438 },
			{ 445, -372 },
		},
		hides = { -- a tulip on each
			{ 319, -200 },
			{ 285, -192 },
			{ 266, -219 },
			{ 218, -202 },
			{ 224, -247 },
			{ 203, -266 },
			{ 205, -294 },
			{ 168, -319 },
			{ 271, -197 },
			{ 204, -248 },
			{ 186, -305 },
			{ 302, -185 },
		},
		door = { 277, -285 },
	},
	{
		key = "g_toon_3",
		n = 3,
		land = "toon",
		name = "Blot",
		line = "inklet",
		x = -345,
		z = 330,
		turn = 62,
		form = "blot",
		ways = { house = "ink", horse = "drawn", kitten = "well", well = { -225, 395, 26 } },
		spots = { -- each arm draws on itself what it wants
			{ id = "left", x = -76, z = 47, r = 26, size = 0, share = 0.2, kind = "stay" },
			{ id = "back", x = -44, z = -76, r = 46, size = 1, share = 0.3, kind = "run" },
			{ id = "right", x = 88, z = -34, r = 36, size = 2, share = 0.15, kind = "stay" },
			{ id = "front", x = 74, z = 46, r = 26, size = 0, share = 0.2, kind = "stay" },
		},
		storm = {
			{ -240, 262 },
			{ -160, 280 },
			{ -150, 425 },
			{ -290, 455 },
			{ -440, 430 },
			{ -445, 240 },
			{ -310, 200 },
		},
		round = { -- the road behind him, there and back
			{ -180, 440 },
			{ -265, 445 },
			{ -440, 440 },
			{ -445, 330 },
			{ -445, 130 },
			{ -440, 36 },
			{ -445, 130 },
			{ -445, 330 },
			{ -440, 440 },
			{ -265, 445 },
			{ -180, 440 },
			{ -125, 390 },
			{ -40, 365 },
			{ 8, 352 },
			{ -40, 365 },
			{ -125, 390 },
		},
		hides = { -- his own Inkwell
			{ -205, 395 },
			{ -219, 414 },
			{ -241, 407 },
			{ -241, 383 },
			{ -219, 376 },
		},
		door = { -330, 413 },
	},
	{
		key = "g_plush_1",
		n = 1,
		land = "plush",
		name = "Mizzle",
		line = "drizzlet",
		friend = true,
		shakes = true,
		x = 536,
		z = 210,
		turn = -100,
		form = "mizzle",
		ways = { house = "rain", horse = "string", kitten = "cover", cover = "plush/mizzle_puddle" },
		spots = {
			{ id = "curl", x = 0, z = 74, r = 26, size = 0, share = 0.25, kind = "stay" },
			{ id = "handle", x = 0, z = -26, r = 46, size = 1, share = 0.35, kind = "run" },
			{ id = "back", x = 78, z = -28, r = 36, size = 2, share = 0.15, kind = "stay" },
			{ id = "chin", x = 0, z = 134, r = 46, size = 3, share = 0.05, kind = "light" },
		},
		storm = { { 470, 100 }, { 380, 180 }, { 300, 240 }, { 420, 262 }, { 480, 60 }, { 350, 130 } },
		round = { -- the hem of the quilt, there and back
			{ 488, 115 },
			{ 410, 215 },
			{ 330, 268 },
			{ 200, 266 },
			{ 60, 262 },
			{ -70, 268 },
			{ 60, 262 },
			{ 200, 266 },
			{ 330, 268 },
			{ 410, 215 },
			{ 488, 115 },
			{ 540, 40 },
			{ 540, -60 },
			{ 540, 40 },
		},
		hides = {
			{ 400, 130 },
			{ 424, 150 },
			{ 448, 126 },
			{ 420, 108 },
			{ 392, 160 },
			{ 442, 176 },
			{ 412, 188 },
			{ 464, 152 },
			{ 380, 116 },
		},
		door = { 437, 227 },
	},
	{
		key = "g_plush_2",
		n = 2,
		land = "plush",
		name = "Granny Bun",
		line = "mochibun",
		shakes = true,
		x = -470,
		z = -285,
		turn = 48,
		form = "dowager",
		ways = { house = "roll", kitten = "cover", cover = "plush/dowager_sock" },
		spots = {
			{ id = "ear", x = -76, z = 74, r = 24, size = 0, share = 0.25, kind = "stay" },
			{ id = "leaves", x = 0, z = -52, r = 48, size = 1, share = 0.35, kind = "run" },
			{ id = "moon", x = 94, z = -40, r = 36, size = 2, share = 0.15, kind = "stay" },
			{ id = "shoulder", x = 0, z = 140, r = 46, size = 3, share = 0.05, kind = "light" },
		},
		storm = {
			{ -330, -230 },
			{ -250, -300 },
			{ -210, -225 },
			{ -300, -380 },
			{ -400, -170 },
			{ -340, -290 },
		},
		round = { -- from sleeping herd to sleeping herd along the hem
			{ -330, -262 },
			{ -200, -268 },
			{ -70, -264 },
			{ 60, -262 },
			{ 200, -262 },
			{ 330, -262 },
			{ 200, -262 },
			{ 60, -262 },
			{ -70, -264 },
			{ -200, -268 },
			{ -330, -262 },
			{ -400, -215 },
			{ -400, -120 },
			{ -400, -215 },
		},
		hides = {
			{ -330, -300 },
			{ -306, -318 },
			{ -282, -296 },
			{ -310, -276 },
			{ -262, -322 },
			{ -286, -344 },
			{ -334, -334 },
			{ -258, -272 },
			{ -312, -364 },
		},
		door = { -410, -306 },
	},
	{
		key = "g_plush_3",
		n = 3,
		land = "plush",
		name = "Uncle Floe",
		line = "pengling",
		shakes = true,
		x = 536,
		z = -480,
		turn = -48,
		form = "floe",
		ways = { house = "slide", horse = "waddle", kitten = "cover", cover = "plush/floe_egg" },
		spots = {
			{ id = "toes", x = -34, z = 82, r = 24, size = 0, share = 0.25, kind = "stay" },
			{ id = "belt", x = 0, z = -12, r = 104, size = 1, share = 0.35, kind = "run" },
			{ id = "egg", x = 14, z = 114, r = 36, size = 2, share = 0.15, kind = "stay" },
			{ id = "shoulder", x = 0, z = -112, r = 46, size = 3, share = 0.05, kind = "light" },
		},
		storm = { { 440, -390 }, { 470, -260 }, { 400, -200 }, { 300, -262 }, { 220, -290 }, { 420, -300 } },
		round = {
			{ 470, -215 },
			{ 330, -262 },
			{ 200, -262 },
			{ 60, -262 },
			{ -70, -264 },
			{ 60, -262 },
			{ 200, -262 },
			{ 330, -262 },
			{ 470, -215 },
			{ 540, -120 },
			{ 540, 0 },
			{ 540, -120 },
		},
		hides = {
			{ 430, -330 },
			{ 452, -310 },
			{ 410, -306 },
			{ 434, -286 },
			{ 470, -336 },
			{ 474, -290 },
			{ 412, -262 },
			{ 452, -262 },
			{ 494, -312 },
		},
		door = { 483, -436 },
	},
	{
		key = "g_jelly_1",
		n = 1,
		land = "jelly",
		name = "Burble",
		line = "bubblin",
		friend = true,
		x = -205,
		z = -530,
		turn = 32,
		form = "burble",
		ways = { house = "hop", horse = "skip", kitten = "cover", cover = "jelly/gummy_glad", scale = 0.2 },
		spots = {
			{ id = "gills", x = -78, z = 62, r = 26, size = 0, share = 0.25, kind = "stay" },
			{ id = "sea", x = 0, z = -38, r = 46, size = 1, share = 0.35, kind = "run" },
			{ id = "chest", x = 92, z = -22, r = 36, size = 2, share = 0.15, kind = "stay" },
			{ id = "belly", x = 0, z = 138, r = 46, size = 3, share = 0.05, kind = "light" },
		},
		storm = { { -90, -390 }, { -60, -250 }, { -120, -130 }, { -20, -30 }, { 90, -120 }, { 40, -240 } },
		round = { -- the ring road, always clockwise
			{ 0, -330 },
			{ 165, -286 },
			{ 286, -165 },
			{ 330, 0 },
			{ 286, 165 },
			{ 165, 286 },
			{ 0, 330 },
			{ -165, 286 },
			{ -286, 165 },
			{ -330, 0 },
			{ -286, -165 },
			{ -165, -286 },
		},
		hides = {
			{ 150, -500 },
			{ 172, -484 },
			{ 200, -478 },
			{ 128, -520 },
			{ 134, -560 },
			{ 236, -508 },
			{ 160, -590 },
			{ 244, -560 },
			{ 118, -484 },
		},
		door = { -118, -480 },
	},
	{
		key = "g_jelly_2",
		n = 2,
		land = "jelly",
		name = "Aunt Pancake",
		line = "tempestray",
		x = 215,
		z = 62,
		turn = -106,
		form = "pancake",
		ways = { house = "fly", horse = "skim", kitten = "cover", cover = "jelly/pancake_crumb" },
		spots = {
			{ id = "lolly", x = -74, z = 2, r = 24, size = 0, share = 0.25, kind = "stay" },
			{ id = "dome", x = 0, z = -14, r = 46, size = 1, share = 0.35, kind = "run" },
			{ id = "tail", x = 48, z = -86, r = 36, size = 2, share = 0.15, kind = "stay" },
			{ id = "wing", x = 0, z = 118, r = 46, size = 3, share = 0.05, kind = "light" },
		},
		storm = { { 60, 150 }, { -90, 170 }, { -190, 60 }, { -170, -90 }, { -40, -190 }, { 110, -140 } },
		round = { -- from head to head on the skin of the lagoon
			{ 60, 200 },
			{ -100, 190 },
			{ -205, 70 },
			{ -205, -80 },
			{ -100, -190 },
			{ 70, -200 },
			{ 180, -110 },
			{ 40, 0 },
		},
		hides = {
			{ 262, 236 },
			{ 236, 258 },
			{ 288, 210 },
			{ 270, 268 },
			{ 214, 284 },
			{ 300, 240 },
			{ 244, 292 },
			{ 308, 184 },
			{ 188, 300 },
		},
		door = { 299, 110 },
	},
	{
		key = "g_jelly_3",
		n = 3,
		land = "jelly",
		name = "Lamplight",
		line = "jellow",
		x = 440,
		z = 520,
		turn = -140,
		form = "lamplight",
		ways = {
			house = "drift",
			horse = "lamps",
			kitten = "cover",
			cover = "jelly/lamplight_lamp",
			lit = "jelly/lamplight_lamp_on",
		},
		spots = {
			{ id = "fireflies", x = -66, z = 30, r = 24, size = 0, share = 0.25, kind = "stay" },
			{ id = "handle", x = -45, z = -100, r = 44, size = 1, share = 0.35, kind = "run" },
			{ id = "rib", x = 66, z = -6, r = 36, size = 2, share = 0.15, kind = "stay" },
			{ id = "tip", x = 0, z = -72, r = 46, size = 3, share = 0.05, kind = "light" },
		},
		storm = { { 380, 420 }, { 290, 440 }, { 300, 340 }, { 400, 310 }, { 470, 380 }, { 350, 380 } },
		round = { -- from lamp to lamp in the candy forest
			{ 450, 320 },
			{ 470, 230 },
			{ 540, 240 },
			{ 580, 170 },
			{ 530, 110 },
			{ 460, 130 },
			{ 500, 180 },
			{ 450, 210 },
			{ 420, 120 },
			{ 390, 200 },
		},
		hides = {
			{ 330, 400 },
			{ 350, 424 },
			{ 312, 420 },
			{ 346, 380 },
			{ 372, 400 },
			{ 330, 446 },
			{ 300, 396 },
			{ 364, 446 },
			{ 318, 372 },
		},
		door = { 393, 464 },
	},
}

for _, row in Rows do
	local land = Lands.ById[row.land]
	row.coat = Skies.HILLS[row.land][row.n] -- the weather it wrings out
	local function world(p: any)
		p[1] += land.x
		p[2] += land.z
	end
	row.x += land.x
	row.z += land.z
	world(row.door)
	for _, list in { row.storm, row.round, row.hides } do
		for _, p in list do
			world(p)
		end
	end
	if row.ways and row.ways.well then
		world(row.ways.well)
	end
end

local ByKey: { [string]: any } = {}
for _, row in Rows do
	ByKey[row.key] = row
end

Config.LIGHTS = LIGHTS
Config.Rows = Rows
Config.ByKey = ByKey

return Config
