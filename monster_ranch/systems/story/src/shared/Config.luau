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
	-- Up to `team` it is the beginning: one line says what comes now, and nothing else calls (shared/First).
	{ id = "hideout", minute = 5, help = 10 }, -- she stands on her own ground for the first time: it is hers
	{ id = "place", minute = 6, help = 10, covers = { "hideout" } }, -- and the first thing stands there, a present
	{ id = "team", minute = 8, help = 20 }, -- three friends
	{ id = "touch", minute = 10, help = 20 }, -- a finger on a thing, up or down
	{ id = "gap", minute = 11, help = 40 }, -- the first thing in the wrong size put right
	{ id = "hole", minute = 12, help = 60 }, -- through a mouse hole
	{ id = "pocket", minute = 13, help = 60 }, -- a house in the pocket
	{ id = "work", minute = 15, help = 40 }, -- one of them has shown its work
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
local PAINTED: any
do
	local land = Lands.ById.painted
	local x, z = land.x + 420, land.z + 80
	local lines = {}
	for n = 1, 6 do -- three to his right, from the side to the front, three to his left
		local a = math.rad(({ -84, -56, -28, 28, 56, 84 })[n])
		lines[n] = {
			{ x = x - 18 * math.cos(a), z = z + 18 * math.sin(a) },
			{ x = x - 76 * math.cos(a), z = z + 76 * math.sin(a) },
		}
	end
	PAINTED = {
		LION = { x = x, z = z, up = 86, turn = -90 },
		PAN = { x = land.x + 330, z = land.z + 150, r = 20 },
		RING = { x = x, z = z, from = 34, to = 84, r = 58, cells = 12, enough = 10 },
		LINES = lines,
		EYES = { eye1 = { x = x - 58, z = z - 15, r = 10 }, eye2 = { x = x - 58, z = z + 15, r = 10 } },
		CHIN = { x = x - 40, z = z, r = 46 },
		BRUSH = { x = land.x + 545, z = land.z + 26, r = 50 },
		WET = 90, -- seconds until the paint is dry
		REACH = 13, -- studs from the end of a whisker
		QUICK = 6, -- seconds from one end to the other
	}
end

local PLUSH: any
do
	local land = Lands.ById.plush
	local function at(x: number, z: number, r: number?): any
		return { x = land.x + x, z = land.z + z, r = r }
	end
	local posts = {}
	for n = 1, 6 do
		local a = n / 6 * 2 * math.pi
		posts[n] = at(-250 + 90 * math.cos(a), 400 + 90 * math.sin(a))
	end
	PLUSH = {
		CAT = { x = land.x - 200, z = land.z - 468, up = 48, turn = 10 },
		PAW = { x = land.x - 42, z = land.z - 458, up = 48, turn = -10 },
		LIES = at(-100, -455), -- the ball between her paws
		END = at(-140, -396, 26),
		WAY = {
			at(-140, -396),
			at(-206, -292),
			at(-300, -175),
			at(-332, -55),
			at(-326, 95),
			at(-292, 225),
			at(-250, 320),
		},
		TEARS = { at(-290, -190, 30), at(-332, 10, 30), at(-300, 200, 30) },
		HOLE = at(-250, 400, 104),
		BALL = at(-118, 345, 52),
		NEEDLE = at(-462, 336, 24),
		POSTS = posts,
		LOOP = at(-250, 512, 26),
		SLIDE = at(-284, 372, 16), -- for good: here a loop of the thread stands on the patch, and under it is the lining
		STUCK = { x = 58, z = 0, lean = 25.5 }, -- and here the needle, from the middle of the hole; its eye is over the star
		KEEP = { x = -34, z = 34 }, -- the thing of hers that is sewn in
		STITCH = 17,
		CLAP = { first = 2.4, more = 0.6, most = 5, reach = 60 },
	}
end

-- Whale Bay without its sea (server/Jelly, client/Bay; lands/jelly.md 6): the land's own studs, moved to the world.
local JELLY
do
	local land = Lands.ById.jelly
	local function at(x: number, z: number, r: number?): any
		return { x = land.x + x, z = land.z + z, r = r }
	end
	JELLY = {
		BAY = { x = land.x, z = land.z + 505, r = 140, up = 2 }, -- the dry floor lies over the water of the land
		HOLE = at(0, 456, 34),
		WHALE = at(0, 578), -- where she lies; and where she swims round when the bay is full: BAY
		DUCK = at(0, 384, 60),
		HAT = { x = land.x, z = land.z + 366, r = 40, up = 75, least = 45 }, -- she has to be up there, not below it
		CUSHIONS = { at(34, 256, 14), at(6, 280, 14), at(-13, 304, 14) }, -- each throws her to the next, the last one onto the hat
		TUB = at(-150, 420, 26),
		SPILL = 42, -- studs a second: faster than that the sea slops over; a house may run, a horse has to trot
		SLOPS = 3, -- so many waves, and it is empty
		DRAINS = 2.6, -- seconds until an open hole has swallowed a sea
	}
end

-- Where the hearts of a land are, ten in each: on the back of the dog in Toon; along her legs under the quilt in Plush, four on each side, one
-- where they begin and one below her chin; in a ring on the lagoon in Jelly.
local BEDS
do
	local function beds(land: string, list: { any }): { any }
		local middle, out = Lands.ById[land], {}
		for n, row in list do
			out[n] = { x = middle.x + row[1], z = middle.z + row[2], yaw = row[3], swims = land == "jelly" }
		end
		return out
	end
	local ring = {}
	for n = 1, 10 do
		local a = math.rad(36 * n - 18)
		ring[n] = { math.sin(a) * 212, -math.cos(a) * 212, math.pi - a } -- each looks outward, at who comes along the shore
	end
	local north, south, east = math.pi, 0, math.pi / 2
	BEDS = {
		plush = beds("plush", {
			{ 256, 48, south },
			{ 256, -48, north },
			{ 200, 40, south },
			{ 200, -40, north },
			{ 104, 25, south },
			{ 104, -25, north },
			{ 50, 17, south },
			{ 50, -17, north },
			{ -22, 0, east },
			{ -335, 0, east },
		}),
		jelly = beds("jelly", ring),
	}
end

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
	FILM = 150, -- seconds after which the server lets her go, whatever became of the film: it takes 60 to 95
	START = { x = 0, z = -620 },
	WAY = { { x = 0, z = -290 }, { x = 0, z = -10 }, { x = 180, z = 398 } },
	BARON = { x = 60, z = 366 },
	-- Where she stands at each pop, as a hill, a house, a horse, a kitten: he sucks her towards him. The Four Dents of the land, which hum
	-- under a body of their own size for ever after (systems/toon, Config.DENTS: the same four places).
	DENTS = { { x = 180, z = 398 }, { x = 158, z = 380 }, { x = 143, z = 367 }, { x = 133, z = 359 } },
	SNEEZE = { x = 137.3, z = 358.6 }, -- here the player sits with her in his hands: no thing within 13 studs, or the eye is in it
	MILL = { x = 115, z = -350, turn = 20, scale = 0.8, small = 0.02 }, -- on Mill Hill; its size is this player's own
	-- The pants over the street: the line, half its length between the posts, the pants as a pair and as a roof (it ends at 30).
	WASHING = { x = -330, z = -300, up = 114, posts = 94, small = 0.12, scale = 1.35 },
	-- A rope to swing on, for ever after (client/Swing, server/Swings). x, z, r = where one bites into it; up = where it is tied, over the
	-- ground there; long = the rope; step = of the story of that land
	SWINGS = {
		toon = { x = -292, z = -300, r = 18, up = 111, long = 97, step = 5 }, -- from the line on which the pants hung
		plush = { x = PLUSH.HOLE.x + 10, z = PLUSH.HOLE.z, r = 18, up = 92, long = 78, step = 3 }, -- from the eye of the needle
	},
	BRIDGE = { x = -10, z = 352 },
	HOME = 46, -- studs from the middle of her ranch: she is there, it is hers
	GARDEN = 34, -- studs from the middle of her ranch: here she hops off when she comes home for the first time
	BANK = { x = -125, z = 395 }, -- four mushrooms in four sizes: the first things a finger is tried on
	LAKE = { x = 0, z = -9 }, -- the heel of the first footprint
	-- When nothing happens the light on her shoulder flies ahead: so long after the last step, or once she has stood still, and again.
	-- home = so near to her ranch she sees herself what waits; most = so often in one visit it flies home, and to a land with somebody new
	-- wool = a cloud this near is worth a look for a hill; tall = so many seconds after she has become one the light flies up to it
	LEAD = {
		stands = 10,
		again = 22,
		first = { stands = 3, again = 9 }, -- before the one on the bridge has come along: nobody knows yet what the light is (first play in Studio: 85 seconds without an aim)
		strays = 26, -- studs from where the film has ended: she has walked off as a kitten
		home = 90,
		most = 3,
		forget = 600,
		wild = 500,
		tired = 350,
		dull = 60, -- seconds without anything new: then to what she has never done (NUMBERS.md 22.16: two minutes at most)
		wool = 700,
		door = 60, -- seconds the way into a Hollow has to stay open, or she would come to a closed one
		tall = 4,
		-- shared/Lead: one goal, until she is there
		there = 42, -- studs: she stands before it
		leaves = 60, -- so many further away, and she has left it
		shows = 4, -- seconds she looks at it herself before the light shows what to do
		helps = 9, -- and until a finger does
		points = 7, -- seconds a finger shows it; then it leaves her alone (first play in Studio: "it points for a long time, and I do not know why")
		pause = 24, -- and shows it once more after so long, so that whoever did not look has not missed it
		tires = 75, -- nothing has come of it for so long, or she has not come any nearer: something else
		thanks = 3, -- the light dances for her before it looks for the next thing
	},
	HOW = 260, -- studs from the middle of a place at which one hears how it goes (a race and a herd are long)
	-- The gold on the way there, in the order in which his bag loses it: { x, z, studs over the ground }. Two rows: a short one over a
	-- bale, and a long one round through a puddle; the first and the last drop belong to both.
	GOLD = {
		{ 126, 361, 0 },
		{ 113, 366, 0 },
		{ 102, 371, 8 },
		{ 92, 369, 13 },
		{ 80, 367, 8 },
		{ 64, 364.5, 0 },
		{ 48, 362, 0 },
		{ 121, 378, 0 },
		{ 111, 395, 0 },
		{ 98, 409, 0 },
		{ 83, 412, 0 },
		{ 67, 410, 0 },
		{ 52, 401, 0 },
		{ 40, 388, 0 },
		{ 30, 373, 0 },
		{ 20, 358, 0 },
	},
	-- And what lies there (client/Hop). up = its middle over the ground; leaps = studs before the bale where she is thrown, with `throw`
	-- upwards.
	HOP = {
		bale = { x = 92, z = 369, up = 4.3, scale = 0.58, turn = 80 },
		ring = { x = 68, z = 365, up = 33, scale = 2.4 },
		puddle = { x = 83, z = 412, up = 0.1, scale = 7, r = 13, turn = 20 },
		leaps = 14,
		throw = 74,
	},
	NEAR = 34, -- studs from the bridge at which the big one gets up
	GREETS = 1.4, -- seconds it is glad to see her before there can be a match
	UP_TO = 22, -- studs: she has come up to it
	STARES = 5, -- so many seconds she may stand there and only look
	AGAIN = 4, -- seconds until it wants to play once more after a fight that was not won
	WAIT = 15, -- seconds after the fight until it comes along by itself, if nobody offered it to her hands
	LOSES = 2, -- so many fights lost: the big one laughs so much that it falls over, and lies in her hands
	ROLLS = 3, -- ... after rolling about for so many seconds
	TRIES = 3, -- the ring said no so many times: the big one laughs, and comes along without a fight

	-- The eye opens when all of these have happened, at home, and not before that many minutes.
	EYE = { needs = { "friend", "place", "hill" }, minutes = 20 },

	-- The first Hill she sees get up: when `after` has happened and she has played for so many minutes, the story asks for one in the
	-- land she is in (Hills:Want): one turns over now. If she missed it, again. within = 0: it waits for no gong, a wonder could push that
	-- one away for ten minutes. long = the seconds that are booked for it as soon as she begins (Hills:Claim): no wonder takes them. A minute
	-- more than a Hill lasts, because it only turns over first, and she may ask for it a little later.
	GONG = { after = "team", minutes = 17, within = 0, again = 600, long = 480 },

	-- The biggest underpants of the world (server/Toon, client/Toon; lands/toon.md 5): four ropes, one for each size of a body.
	TOON = {
		HEARTS = 2, -- from so many hearts on the story calls by itself; nobody is kept from doing it earlier
		PLACES = {
			mole = { x = -300, z = -262, r = 16, size = 0 }, -- he sleeps on the end of it in his drain: tickle him
			snail = { x = -358, z = -325, r = 16, size = 0 }, -- her hat is the peg: hum, and she looks up
			rope = { x = -262, z = -340, r = 24, size = 1 }, -- its loose end lies in the grass: take it and run away with it
			wind = { x = -330, z = -300, r = 30, size = 2 }, -- this one is stuck: a wind as large as a house
		},
		PULL = { studs = 70, seconds = 9 }, -- so far away from the washing, wherever to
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
	-- The brush as thin as a match (server/Painted, client/Lion; lands/painted.md 6), all places in the world. The lion is a head that
	-- hangs over his hill and looks west. RING: the mane as one rides it; LINES: the whiskers, both ends; EYES: a dot each.
	PAINTED = PAINTED,
	-- The hole that has to be sewn (server/Plush, client/Seam; lands/plush.md 6), all places in the world. WAY: how the red thread lies,
	-- from the cat to the hole. CLAP: seconds the paw hangs in the air before it falls: at first, more after each time it caught her, at
	-- most; and how near to the tear she has to lie.
	PLUSH = PLUSH,
	JELLY = JELLY,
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
		plush = BEDS.plush,
		jelly = BEDS.jelly,
	},
	-- With this step the story of what the Baron did to a land is told to the end, and its piece of the patch is sewn.
	TOLD = { toon = 5, fluff = 4, painted = 2, plush = 3, jelly = 1 },
	ENOUGH = 6, -- hearts until the Hill of the first land may be called; one more for each land after it, ten at most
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
		-- The hedgehog's table: 24 white plates. A horse with paint on its paws from one end to the other, and one of them stays white:
		-- it is none. PLATES of client/Plate stand between the first two.
		painted = {
			heel = { x = Lands.ById.painted.x - 228, z = Lands.ById.painted.z + 486, r = 3 },
			stands = {
				{ x = Lands.ById.painted.x - 292, z = Lands.ById.painted.z + 494, r = 11, size = 1 },
				{ x = Lands.ById.painted.x - 168, z = Lands.ById.painted.z + 482, r = 13, size = 1 },
				{ x = Lands.ById.painted.x - 228, z = Lands.ById.painted.z + 486, r = 4, size = 0 },
			},
		},
		-- A pea below eight cushions: a house sits up again, a hill cannot lie there at all, a kitten finds out why.
		fluff = {
			heel = { x = Lands.ById.fluff.x + 511, z = Lands.ById.fluff.z - 170, r = 3 },
			stands = {
				{ x = Lands.ById.fluff.x + 540, z = Lands.ById.fluff.z - 200, r = 58, size = 2 },
				{ x = Lands.ById.fluff.x + 540, z = Lands.ById.fluff.z - 200, r = 92, size = 3 },
				{ x = Lands.ById.fluff.x + 511, z = Lands.ById.fluff.z - 170, r = 4.5, size = 0 },
			},
		},
	} :: { [string]: any },
	PRINT_LEAST = 2, -- studs: the smallest place for the middle of a body, also in a pinhead
}
