--[[
	Rules: the numbers of a Suction Night (design/wild/home/NIGHT.md; played through in home/night.py). Sizes 0 kitten, 1 horse, 2 house, 3 hill.

	  by size + 1    PACE studs a second   BREATH seconds a thing pants after its joke   GROW until it can do something again
	                 REACH studs along the way   MOST how many one joke hits   LAUGHS until somebody rolls down the hill
	  KINDS          { id, size, pace, loves, never (acts: Acts.luau), from = first night, wants, three = who jumps out of him when he rolls }
	  MACHINES       { id, name, from, asks = { { sizes that must be awake at once }, ... } }
	  TRICKS         { id, from, ... } what one of them can do besides walking and sucking: a new one every five nights from 20 to 50
	  TRAITS         { id, name, many, ... } what a night does to all of them; what is not said is as always
	  Rules.beats(a, b)   does a thing of size a make somebody of size b laugh: the rule of the ring (content/Big)
	  Rules.traits(list) -> { pace, sight, breath, reach, grow, size = 0..3 | nil, ways, many, tough }     all of a night in one
]]

local Big = require(game:GetService("ReplicatedStorage").Content.Big)

local Rules = {
	PACE = { 6.5, 5, 3.6, 2.2 },
	BREATH = { 4, 6, 9, 12 },
	GROW = { 0.2, 0.5, 1, 2.2 },
	REACH = { 6, 10, 17, 60 },
	MOST = { 1, 3, 6, 40 },
	LAUGHS = { 1, 1, 2, 3 },

	AWAKE = 12, -- lights of a night, and so many more for each guest
	GUEST = 6,
	LENT = 8, -- the giant lends a small home so many
	RIDERS = 6,

	FLY = { 0.5, 0.12 }, -- seconds a light is on its way, and so much more for each
	HAND = 0.25, -- seconds between two draws of one hand
	HANDFUL = 8, -- lights that circle one rider
	SUCK = 1.8, -- seconds until he has one out
	FULL = 1.2, -- times as fast when he goes home
	OLD = 12, -- seconds until the crowd has forgotten one telling of a joke; the fourth in a row makes nobody laugh
	STALE = 3,
	BUMP = 2.6, -- seconds between two bumps of a rider

	GAP = 50, -- seconds from wave to wave
	PAUSE = 5, -- but no longer than this when nobody is left
	POLISH = 2, -- seconds he polishes a thing as large as himself before he sucks at it

	-- Beside itself: a thing that wakes for somebody who is already coming. Found in the browser (labs/webnight): the best moment of the night.
	HOT = {
		sees = 28, -- studs before it, so near somebody has to be
		behind = 4,
		far = 1.5, -- its joke reaches so much further
		joy = 1, -- one laugh more
		more = 1, -- one more of them at once
		breath = 0.35, -- and it is hardly out of breath
	},
	BOWL = { after = 0.55, from = 9, gain = 42, most = 46 }, -- whom it sends down the hill takes along all of his size and smaller
	CLOSE = 0.6, -- of its reach: so near he comes before a thing makes its joke
	CLOSEST = 4.8,
	RUSH = 0.25, -- the later the night the faster, up to so much
	ARRIVE = 20, -- so long they keep coming
	MOST_AT_ONCE = 40,
	WISH = 14, -- seconds a machine waits for its sizes
	GRAB = 10, -- then it takes a light and asks again
	GRABS = 4, -- and is full
	POKE = 0.6, -- seconds it has asked for a kitten before one can tickle it oneself
	TRIPS = 5, -- studs before the gate: in the first night whoever carries light falls over there
	MACHINE = { x = 13, z = 1, reach = 12 }, -- where it stands, from the first gate
}

Rules.KINDS = {
	{ id = "nib", size = 1, pace = 1, loves = "bounce", never = "hug", from = 1, wants = "near" },
	{ id = "pip", size = 0, pace = 1, loves = "slide", never = "roll", from = 1, wants = "small" },
	{ id = "tub", size = 2, pace = 1, loves = "wet", never = "spin", from = 2, wants = "large" },
	{ id = "vroom", size = 1, pace = 1.7, loves = "spin", never = "music", from = 3, wants = "far" },
	{ id = "snatch", size = 0, pace = 1.3, loves = "throw", never = "light", from = 4, wants = "hats" },
	{ id = "dusty", size = 1, pace = 0.9, loves = "leaf", never = "wet", from = 5, wants = "panting" },
	{ id = "drip", size = 0, pace = 0.8, loves = "light", never = "slide", from = 6, wants = "high" },
	{
		id = "coat",
		size = 2,
		pace = 0.9,
		loves = "music",
		never = "leaf",
		from = 7,
		wants = "near",
		three = "pip",
	},
	{ id = "shh", size = 1, pace = 0.8, loves = "ring", never = "throw", from = 8, wants = "unseen" },
	{ id = "plug", size = 2, pace = 0.7, loves = "roll", never = "bounce", from = 9, wants = "distant" },
	{ id = "doze", size = 2, pace = 0.6, loves = "room", never = "ring", from = 10, wants = "bed" },
	{ id = "stamp", size = 1, pace = 1.4, loves = "slide", never = "room", from = 11, wants = "sacks" },
	{ id = "nephew", size = 2, pace = 1, loves = "hug", never = "slide", from = 12, wants = "honour" },
	{ id = "same", size = 1, pace = 1, from = 13, wants = "last" },
} :: { any }

Rules.MACHINES = {
	{ id = "nose", name = "The Long Nose", from = 1, asks = { { 0 }, { 0 }, { 0 } } },
	{ id = "boxes", name = "Box in the Box", from = 3, asks = { { 0 }, { 0 }, { 2 }, { 1 } } },
	{ id = "wash", name = "The Wash", from = 6, asks = { { 2, 2 }, { 0 } } },
	{ id = "stork", name = "The Stork", from = 9, asks = { { 1, 1, 1, 1 }, { 0 } } },
	{ id = "fan", name = "The Fan", from = 12, asks = { { 3 }, { 0 } } },
	{ id = "scales", name = "The Scales", from = 15, asks = { { 1, 1 }, { 2, 2 } } },
	{ id = "organ", name = "The Organ", from = 18, asks = { { 0 }, { 1 }, { 2 }, { 1 } } },
	{ id = "mirror", name = "The Mirror", from = 21, asks = { { 0 }, { 1 } } },
	{ id = "plughole", name = "The Plughole", from = 24, asks = { { 2 }, { 2 } } },
	{ id = "bath", name = "The Baron's Bath", from = 27, asks = { { 0 }, { 1 }, { 2 }, { 0, 1, 2 } } },
} :: { any }

-- One in each wave has one. All of it is seen on bodies that are there already: a hat, a sheet, a rope between two.
Rules.TRICKS = {
	{ id = "umbrella", name = "The Umbrella", from = 20 }, -- the first joke runs off it, then it flies away
	{ id = "rope", name = "Two on a Rope", from = 25 }, -- one rolls, so does the other
	{ id = "pillow", name = "The Pillow", from = 30, sleep = 8 }, -- lays it on a thing: that one dozes
	{ id = "sheet", name = "Under a Sheet", from = 35, waits = 7, at = 0.5 }, -- stands halfway up the hill and is a chair. Bump it
	{ id = "parcel", name = "The Parcel", from = 40, pace = 1.5 }, -- sucks nothing, runs: who makes him laugh gets what is in it
	{ id = "cousin", name = "The Big Cousin", from = 45, size = 3 }, -- as large as a hill, and only kittens tickle
	{ id = "baron", name = "The Baron on Foot", from = 50, size = 2, haste = 1.25 }, -- all hurry; he laughs only at what is beside itself
} :: { any }

-- Tuned in the browser with bowling and "beside itself" in it (labs/webnight, 5,000 nights). The nine that were played through; the other fourteen of the page come in when their rule is built.
Rules.TRAITS = {
	{ id = "fog", name = "Fog", pace = 0.85, sight = 7, many = 0.9 },
	{ id = "snow", name = "Snow", pace = 0.75, breath = 1.3, grow = 1.5, many = 0.95 },
	{ id = "nomoon", name = "No moon", reach = 0.8, sight = 10, many = 1 },
	{ id = "kittens", name = "All kittens", size = 0, many = 1.2, not_with = "boots" },
	{ id = "boots", name = "Riding boots", size = 1, many = 0.8, not_with = "kittens" },
	{ id = "tail", name = "Tail wind", pace = 1.35, many = 0.9 },
	{ id = "sleepy", name = "Sleepy yard", pace = 0.85, breath = 1.5, many = 1 },
	{ id = "backdoor", name = "Back door", pace = 0.9, sight = 14, ways = 2, many = 1 },
	{ id = "tough", name = "Tough crowd", pace = 0.9, tough = 1, many = 0.6 },
} :: { any }

local function byId(list: { any }): { [string]: any }
	local map = {}
	for _, row in list do
		map[row.id] = row
	end
	return map
end
Rules.KindById, Rules.MachineById, Rules.TraitById, Rules.TrickById =
	byId(Rules.KINDS), byId(Rules.MACHINES), byId(Rules.TRAITS), byId(Rules.TRICKS)

function Rules.beats(a: number, b: number): boolean
	return Big.clash(a, b) == 1
end

function Rules.traits(list: { string }): any
	local all: any = { pace = 1, sight = 18, breath = 1, reach = 1, grow = 1, ways = 0, many = 1, tough = 0 }
	for _, id in list do
		local row = Rules.TraitById[id]
		for _, key in { "pace", "breath", "reach", "grow", "many" } do
			all[key] *= row[key] or 1
		end
		all.sight = math.min(all.sight, row.sight or all.sight)
		all.ways += row.ways or 0
		all.tough += row.tough or 0
		all.size = row.size or all.size
	end
	return all
end

return Rules
