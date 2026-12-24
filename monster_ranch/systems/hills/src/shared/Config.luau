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
	          cover = the recipe that stands on each hiding place, say = the sound it makes when somebody under it cannot hold still
	  shakes  true: it shakes itself like a wet dog; whoever is not of plush flies off (Event.shakes)
]]

local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)

local Config = {
	EVERY = 1200, -- a gong
	WARN = 60, -- so long before it the Gong Stone trembles
	NEAR = 420, -- who counts as being there
	HOLLOW = 600,
	TIRED = 900, -- who was awake so shortly ago is not woken for a story
	TURNS = 25, -- seconds until it turns over for one player

	WAKE = 14, -- gong, ear, birds, it stands, it lies down again and itches
	UP = { 4.6, 11.4 }, -- between these two it is on its feet, and nothing to stand on
	ITCH = 200, -- then it rolls about and scratches itself
	SCRATCH = { stay = 25, run = 22, light = 24 }, -- seconds of work of the hands a spot wants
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

	HELPED = 3, -- so much help and one is a helper
	PAR = 60, -- so much help is a full share
	STARS = { 150, 500 },
	PHOTO = 90, -- so long from the feast on every helper has eight lights in his hand
	CHORD = 10, -- hearts of the land, unless the story knows better (Story:Needed)
	CALLED = { people = 6, times = 0.8, stars = 1.2 },
	CALL_FROM = 200,
	CALL_LAST = 420, -- nobody is called when the gong is so near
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
		door = { 287, -42 },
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
		door = { 262, -262 },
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
		door = { -262, 424 },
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
		door = { 456, 224 },
	},
	{
		key = "g_plush_2",
		n = 2,
		land = "plush",
		name = "The Dowager",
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
		door = { -404, -226 },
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
			{ id = "beard", x = -74, z = 44, r = 26, size = 0, share = 0.25, kind = "stay" },
			{ id = "belt", x = 0, z = -12, r = 104, size = 1, share = 0.35, kind = "run" },
			{ id = "egg", x = 0, z = 96, r = 36, size = 2, share = 0.15, kind = "stay" },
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
		door = { 470, -420 },
	},
}

for _, row in Rows do
	local land = Lands.ById[row.land]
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
