--!strict
--[[
	Toon, numbers: where the toys stand (studs of the world; the land's middle is 0, 0) and what they do with each size.
	[1] = kitten .. [4] = hill, as in content/Big. The things themselves are rows of land (Rows/toon).
]]

local Config = {}

Config.NEAR = 760 -- from the middle of the land: here one is in it

-- Four prints in a row, Mama's four pops made them. Each wants its own body; one hums on for a while after one has left it.
Config.DENTS = {
	{ x = 133, z = 359, r = 1.1, scale = 0.34, note = 12 },
	{ x = 143, z = 367, r = 2.8, scale = 1.1, note = 7 },
	{ x = 158, z = 380, r = 7, scale = 2.8, note = 4 },
	{ x = 180, z = 398, r = 17, scale = 6.6, note = 0 },
}
Config.HUMS = 20 -- seconds
Config.RESTS = 8 -- after a chord nothing hums for so long
Config.CHORD = 40 -- stars, once a day
Config.THROWN = { 46, 52, 58, 40 } -- how fast the chord throws up each size

Config.CANNON = {
	x = -552,
	z = 552,
	turn = math.rad(135), -- where it looks: 0 = south, 90 = east
	up = 23, -- the muzzle over the ground
	out = 15,
	sway = math.rad(24), -- it looks about while it waits, to both sides
	round = 16, -- beats
	reach = 34,
	fuse = 4, -- beats, if nobody presses
	-- how far, how high over the higher end, how long. A hill does not fit: she sits on it like a plug, and it is the cannon that flies
	shots = {
		{ far = 304, high = 96, seconds = 4 },
		{ far = 190, high = 62, seconds = 2.9 },
		{ far = 86, high = 40, seconds = 2 },
		{ far = 74, high = 26, seconds = 1.7 },
	},
	plug = 17, -- so high over the ground sits the hill on it
	pumps = 3, -- studs it lifts her with every beat of the fuse
	loop = { seconds = 3.4, high = 150, back = 120, turns = 3 }, -- where it goes without her
	wide = 40, -- studs more of reach for a hill
	lend = 125, -- studs a second her client may be as fast
}

Config.POST = {
	x = -552,
	z = -552,
	reach = 24, -- from a basket
	baskets = { { -26, -8 }, { 8, -27 }, { 27, 9 }, { -9, 26 } },
	scale = 1.3,
	floor = 25.4, -- of the basket, under the middle of the balloon, at scale 1
	regrows = 10, -- seconds until the next one hangs there
	seconds = 95,
	wind = 26, -- studs a second
	thumb = 15, -- what one can steer against it
	needs = { 1, 1, 2, 4 }, -- balloons that lift each size. Who has too few holds them by the rope until there are enough
	wide = { 0, 0, 14, 44 }, -- studs more of reach for the large ones
	keeps = 30, -- seconds one holds them without rising
	more = 0.15, -- so much higher with every balloon she does not need
	lend = 46,
	-- over the ground, by size: small is light. Under the large ones a balloon has had enough after `holds` seconds, one after the other;
	-- a single one with a hill on it, at once
	high = { 150, 92, 22, 30 },
	holds = { 0, 0, 5, 3.5 },
	-- round the land, over what one likes to see from above
	way = {
		{ -430, -420 },
		{ -330, -300 },
		{ -250, -120 },
		{ -110, 10 },
		{ 20, 40 },
		{ 160, 130 },
		{ 300, 70 },
		{ 390, -150 },
		{ 320, -330 },
		{ 115, -350 },
		{ -150, -430 },
		{ -430, -520 },
	},
}

Config.GONG = {
	x = 552,
	z = -552,
	reach = 34,
	rests = 2, -- seconds
	-- whoever is smaller than the one who hit it hops, so far away and so high
	wide = { 26, 70, 170, 360 },
	throws = 34,
	warns = 60, -- seconds before a Hill wakes it trembles and leans to where it lies
}

-- Whoever is large enough leans on the dog (shared/Dog of land: he rolls away from her).
Config.LEAN = {
	least = 2, -- a house
	push = 0.7, -- seconds against him until he gives in
	reach = 34, -- from his skin to the middle of her
	rests = 22, -- seconds from one roll to the next: he has to be down again
	stars = 25, -- for whoever goes under him then, once a day
}

-- The five wet stones between the toes of the lake (rows wetstone_n): notes from west to east. Three of them are Bolster's chord.
Config.STONES = {
	{ x = -114, z = 72, note = 0 },
	{ x = -60, z = 114, note = 4 },
	{ x = 0, z = 128, note = 7 },
	{ x = 60, z = 122, note = 9 },
	{ x = 114, z = 72, note = 12 },
}
Config.STONE = 6 -- studs from the middle of a stone: on it
Config.SONG = { 1, 3, 5 }

-- The beanstalk (rows roots, stalk, knot, leaf). What it does: shared/Stalk.
Config.STALK = {
	x = -380,
	z = -85,
	top = 331, -- one walks there
	wide = 56, -- the cloud, from its middle
	front = math.rad(76), -- where the flower looks and one arrives: over the lake to the middle of the land
	beat = 0.15, -- so near to a beat it is golden: one leaf more
	notes = { 0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24, 26, 28 }, -- every leaf has its own
	bend = { 0, 0.03, 0.07, 0.12 }, -- radians a leaf bends under each size
	stars = 40, -- on top, once a day
	blooms = 150, -- seconds the flower stays open
	seen = 1500, -- studs
	-- the small cloud beside it: kittens rise, a horse stays, a house sinks, a hill falls softly
	lift = {
		x = -425,
		z = -9,
		wide = 25,
		low = 12.5,
		high = 330.5,
		weight = { -1, 0, 1, 2 },
		up = 22,
		down = 20,
		waits = 25, -- seconds alone, then it goes back up
		home = 14, -- studs a second
	},
}

return Config
