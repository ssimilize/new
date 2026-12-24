--[[
	Story: the steps of the first evening in the order in which they are wished for. Nobody has to keep to it: whatever a
	player does first counts first, and `step` is always the first one of the list that has not happened yet.

	  film     only a film or a play of the story itself, the client says when it was seen (action Seen)
	  minute   when it is meant to happen (BUILD.md 1): for the bot and for help, never a gate
	  help     seconds without progress until the world pulls harder (client)
	  covers   earlier steps that make no sense any more once this one has happened
]]

local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)

export type Step = { id: string, minute: number, film: boolean?, help: number, covers: { string }? }

local STEPS: { Step } = {
	{ id = "mama", minute = 0, film = true, help = 0 }, -- ride her as a hill; she is sucked small; she sneezes
	{ id = "horse", minute = 1, help = 4 }, -- the one light: a tap, and she is a horse
	{ id = "bridge", minute = 1, help = 8 }, -- the big one on the bridge: the written fight
	{ id = "friend", minute = 3, help = 10, covers = { "horse", "bridge" } }, -- held, its Big given back, it comes along: 3 lights
	{ id = "touch", minute = 6, help = 20 }, -- a finger on a thing, up or down
	{ id = "gap", minute = 7, help = 40 }, -- the first thing in the wrong size put right
	{ id = "hole", minute = 8, help = 60 }, -- through a mouse hole
	{ id = "pocket", minute = 10, help = 60 }, -- a house in the pocket
	{ id = "place", minute = 11, help = 40 }, -- and it stands at home
	{ id = "work", minute = 13, help = 40 }, -- one of them has shown its work
	{ id = "team", minute = 18, help = 120 }, -- three friends
	{ id = "hill", minute = 25, help = 300 }, -- helped when a Hill woke
	{ id = "giant", minute = 32, help = 120 }, -- a hill oneself
	{ id = "eye", minute = 42, film = true, help = 60 }, -- the hill under the ranch opens an eye
}

local ById: { [string]: Step } = {}
for _, row in STEPS do
	ById[row.id] = row
end

-- Places of Fluff in the world: the page of the land counts from its middle.
local FLUFFY: { [string]: { x: number, z: number, r: number } } = {}
for id, at in
	{
		ruff = { 120, -60, 16 },
		back = { -110, -170, 16 },
		hip = { -150, -40, 16 },
		tail = { 30, 60, 16 },
		pen = { -372, 104, 26 },
		fence = { -310, 68, 26 },
		bag = { -60, -215, 34 },
	}
do
	local land = Lands.ById.fluff
	FLUFFY[id] = { x = land.x + at[1], z = land.z + at[2], r = at[3] }
end

-- The second footprint: a pond with five toes along its south, the smallest in the east. Three of them sound.
local POND = { x = Lands.ById.jelly.x - 500, z = Lands.ById.jelly.z + 175, r = 22 }
local TOES: { { x: number, z: number, wide: number, stand: number? } } = {}
for i, wide in { 10, 13, 17, 22, 28 } do
	local a = math.rad(({ 62, 36, 8, -26, -66 })[i])
	TOES[i] = {
		x = POND.x + math.sin(a) * (32 + wide / 2),
		z = POND.z + math.cos(a) * (32 + wide / 2),
		wide = wide,
		stand = ({ 1, nil, 2, nil, 3 } :: any)[i],
	}
end

return {
	STEPS = STEPS,
	ById = ById,

	-- The one on the bridge. Its bodies are written: brain "first" of the ring plays house, kitten, house, kitten.
	FIRST = { line = "budling", stuff = "ink", size = 2, brain = "first", way = "giveBack" },
	-- The way of the first two minutes (lands/toon.md 8): in from the north on her head, past the mill, over the dog, through
	-- the lake, out between his nose and his tail. There stands a small man on a large vacuum, between her and the bridge.
	START = { x = 0, z = -620 },
	WAY = { { x = 0, z = -290 }, { x = 0, z = -10 }, { x = 180, z = 398 } },
	BARON = { x = 60, z = 366 },
	-- Where she stands at each pop, as a hill, a house, a horse, a kitten: he sucks her towards him. The Four Dents of the land.
	DENTS = { { x = 180, z = 398 }, { x = 158, z = 380 }, { x = 147, z = 378 }, { x = 139, z = 377 } },
	SNEEZE = { x = 143, z = 378 }, -- here the player sits with her in his hands
	MILL = { x = 115, z = -350, turn = 20, scale = 0.8, small = 0.02 }, -- on Mill Hill; its size is this player's own
	-- The pants over the street: the line, half its length between the posts, the pants as a pair and as a roof (it ends at 30).
	WASHING = { x = -330, z = -300, up = 114, posts = 94, small = 0.12, scale = 1.35 },
	BRIDGE = { x = -10, z = 352 },
	BANK = { x = -125, z = 395 }, -- four mushrooms in four sizes: the first things a finger is tried on
	LAKE = { x = 0, z = -9 }, -- the heel of the first footprint
	-- When nothing happens the light on her shoulder flies ahead: so long after the last step, or once she has stood still, and again.
	LEAD = { stands = 10, again = 22 },
	DROPS = 11, -- gold on the way there
	NEAR = 34, -- studs from the bridge at which the big one gets up
	AGAIN = 4, -- seconds until it wants to play once more after a fight that was not won
	WAIT = 15, -- seconds after the fight until it comes along by itself, if nobody offered it to her hands
	TRIES = 3, -- the ring said no so many times: the big one laughs, and comes along without a fight

	-- The eye opens when all of these have happened, at home, and not before that many minutes.
	EYE = { needs = { "friend", "place", "hill" }, minutes = 20 },

	-- The biggest underpants of the world (server/Toon, client/Toon; lands/toon.md 5): four ropes, one for each size of a body.
	TOON = {
		HEARTS = 2, -- from so many hearts on the story calls by itself; nobody is kept from doing it earlier
		PLACES = {
			mole = { x = -300, z = -262, r = 16, size = 0 }, -- he sleeps on the end of it in his drain: tickle him
			snail = { x = -358, z = -325, r = 16, size = 0 }, -- her hat is the peg: hum, and she looks up
			rope = { x = -262, z = -340, r = 24, size = 1 }, -- its loose end lies in the grass: take it and run east
			wind = { x = -330, z = -300, r = 30, size = 2 }, -- this one is stuck: a wind as large as a house
		},
		PULL = { studs = 80, wide = 45, seconds = 9 },
		STREET = 62, -- studs around the middle of the street in which a wind reaches the washing
		WIND = { updraft = true, comet = true, bubble = true },
		TURNS = 8, -- seconds the mill turns with the three lights of a look, then they fly home
		POUR = 60, -- studs from the mill at which she can pour
		NEAR = 26,
		-- He had it in his sack, from the next land, and the sack hung in a leg.
		STOLEN = { line = "mochibun", stuff = "plush", size = 1, x = -318, z = -262, way = "freed" },
	},
	-- The sheep like snowflakes (server/Fluff, client/Lambs; lands/fluff.md 6), all places in the world. SPOTS: in the fur of the cat, three
	-- lambs each. BREATH: seconds in and out; while she breathes out the fur opens.
	FLUFF = {
		SPOTS = { ruff = 1, back = 2, hip = 3, tail = 4 },
		PLACES = FLUFFY,
		BREATH = 8,
		COUNT = 0.55, -- seconds from sheep to sheep over the fence
		SLEEP = 10, -- and so long everybody sleeps after the twelfth
	},
	-- Where the ten hearts of a land bloom (client/Bloom). Toon: on the back of the dog, from his neck to his rump, then his head.
	HOUND = { x = 0, z = 20 },
	BEDS = {
		toon = {
			{ x = -213, z = 29 },
			{ x = -228, z = -63 },
			{ x = -160, z = -126 },
			{ x = -91, z = -200 },
			{ x = 0, z = -193 },
			{ x = 99, z = -193 },
			{ x = 157, z = -124 },
			{ x = 229, z = -52 },
			{ x = 216, z = 39 },
			{ x = -165, z = 235, sink = 3.4 },
		},
	},
	-- With this step the story of what the Baron did to a land is told to the end, and its piece of the patch is sewn.
	TOLD = { toon = 5, fluff = 4 },
	PRINT = 8, -- from so many hearts on the footprint of the land can be found
	-- Those one does not only step into: stands { x, z, r, size }, one after the other, or at once: each stays down `holds` seconds.
	PRINTS = {
		jelly = {
			heel = POND,
			toes = TOES,
			stands = {
				{ x = TOES[1].x, z = TOES[1].z, r = 6, size = 0 },
				{ x = TOES[3].x, z = TOES[3].z, r = 9, size = 1 },
				{ x = TOES[5].x, z = TOES[5].z, r = 15, size = 2 },
			},
		},
		-- A pool with three cords, a thin one, a lace and a rope: all three at once.
		plush = {
			heel = { x = Lands.ById.plush.x - 500, z = Lands.ById.plush.z + 176, r = 18 },
			holds = 25,
			stands = {
				{ x = Lands.ById.plush.x - 466, z = Lands.ById.plush.z + 176, r = 6, size = 0 },
				{ x = Lands.ById.plush.x - 500, z = Lands.ById.plush.z + 212, r = 9, size = 1 },
				{ x = Lands.ById.plush.x - 500, z = Lands.ById.plush.z + 138, r = 13, size = 2 },
			},
		},
		-- A door frame on whose post somebody had itself measured: a house, a horse and a kitten, each under its line.
		foil = {
			heel = { x = Lands.ById.foil.x - 330, z = Lands.ById.foil.z + 404, r = 4.5 },
			holds = 25,
			stands = {
				{ x = Lands.ById.foil.x - 330, z = Lands.ById.foil.z + 398, r = 8, size = 2 },
				{ x = Lands.ById.foil.x - 314, z = Lands.ById.foil.z + 412, r = 6, size = 1 },
				{ x = Lands.ById.foil.x - 345, z = Lands.ById.foil.z + 412, r = 5, size = 0 },
			},
		},
		-- A puddle somebody has knelt at: kneel as a house, then play back the note of the hands and the note of the nose.
		clay = {
			heel = { x = Lands.ById.clay.x - 236, z = Lands.ById.clay.z, r = 10 },
			stands = {
				{ x = Lands.ById.clay.x - 238, z = Lands.ById.clay.z, r = 11, size = 2 },
				{ x = Lands.ById.clay.x - 224, z = Lands.ById.clay.z, r = 8, size = 1 },
				{ x = Lands.ById.clay.x - 217, z = Lands.ById.clay.z + 1, r = 4, size = 0 },
			},
		},
	} :: { [string]: any },
	PRINT_LEAST = 2, -- studs: the smallest place for the middle of a body, also in a pinhead
}
