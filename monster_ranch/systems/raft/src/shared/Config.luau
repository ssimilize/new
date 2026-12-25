--!strict
--[[
	Raft, numbers: Uncle Bob, a giant who swims on his back through the Jelly Lagoon. Places are studs from the middle of the land.
]]
local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)

return {
	X = Lands.ById.jelly.x,
	Z = Lands.ById.jelly.z,
	SEES = 500, -- studs: nearer than this the rest of the code is loaded and he is drawn whole
	FORGETS = 700, -- further away than this for a minute, and it is put away
	KEEPS = 60,

	-- ── how he swims (shared/Course) ──
	STEP = 0.25, -- seconds of one step
	LEAD = 1, -- a change of his way begins so many seconds after it was decided: by then every phone knows it
	AGAIN = 20, -- seconds after which a new row is written anyway, so that nobody has to count far
	FAST = 2, -- studs a second by himself: there and back takes about twelve minutes
	RUSH = 0.9, -- studs/s² he gets faster and slower by
	TURN = 0.075, -- radians a second at most, by himself
	LEANS = 0.105, -- the same when all the weight lies on one side
	EASE = 0.035, -- radians/s² of it
	AHEAD = 44, -- studs ahead on his lane he looks
	-- His lane: an arc round Medusa, from the cake in the north east over north and west to the tub of `care` before Aunt Pancake.
	LANE = { r = 202, from = -68, span = 184 }, -- degrees, from east over south; he goes the other way round, over the north

	-- What he keeps away from: x, z, radius.
	SHORE = 289, -- from the middle: there it gets shallow
	BELL = 137, -- Medusa and her arms
	ROCKS = {
		{ 246, 69, 42 }, -- Aunt Pancake
		{ 189, 62, 40 },
		{ 220, 4, 42 },
		{ 215, 108, 42 },
		{ 238, -38, 32 },
		{ 203, 156, 32 },
		{ 73, 156, 62 }, -- the tub of `care`
		{ 122, 252, 24 }, -- nothing: but behind the tub he would only get stuck
		{ 190, -120, 19 }, -- the lower slices of the cake
		{ 235, -165, 19 },
		-- the octopus and the eight who sleep round him
		{ -235, 117, 20 },
		{ -167, 199, 8 },
		{ -196, 196, 8 },
		{ -196, 165, 9 },
		{ -227, 159, 9 },
		{ -263, 86, 9 },
		{ -249, 58, 10 },
		{ -274, 39, 8 },
		{ -260, 14, 8 },
		-- the islets of the day (PLACES)
		{ 21, -151, 10 },
		{ -109, -106, 10 },
		{ -150, -26, 10 },
		{ -113, 102, 10 },
		{ -61, -248, 10 },
	} :: { { number } },
	DULL = 7, -- seconds without headway until he swims out of a corner by himself
	OWN = 14, -- so many seconds of real headway
	SOFT = 7, -- studs: nearer than this the water pushes him off
	PUSH = 3, -- studs a second at most

	-- ── weight ──
	WEIGHS = { 1, 4, 12, 30 }, -- of each size
	HIMSELF = 6, -- against which it pulls
	SAGS = { 0, 0.1, 0.6, 2.4 }, -- studs the water rises on him under each size
	DENT = { 0.25, 0.8, 2.2, 5 }, -- studs she sinks into his belly
	LEAN = 4.5, -- degrees he lies aslant when all sit on one side

	-- ── the leaf between his toes ──
	LEAF = "b_leaf", -- its body key (Big)
	STEM = Vector3.new(0, 4, 56), -- where it stands on him
	SAIL = { 1, 1.5, 2.2, 3.2 }, -- times as fast, by its size
	HAUL = 4, -- times as fast behind the whale
	HAULS = 60, -- seconds she pulls

	-- ── fishing with one's tail ──
	SITS = 1.1, -- seconds she stands still at his rim until her tail is in the water
	RIM = 7.5, -- studs from his rim
	BITES = { 3.5, 7 }, -- seconds until something pulls
	PULLS = 2.8, -- so long it pulls: a hop, and it is out
	LATE = 0.5, -- seconds a slow line may be behind
	WHALES = 240, -- seconds between two whales
	KEEPS_CATCH = 4, -- so many lie round his navel, until the day is over

	-- ── tickling ──
	HOPS = 4, -- hops on his belly within TICKLE seconds; a horse counts as two, a house as four
	TICKLE = 4,
	RESTS = 12, -- seconds after he has laughed
	THROWS = 52, -- studs a second upwards for everybody on him

	-- ── islets ──
	PLACES = { -- x, z from the middle of the lagoon, degrees
		{ 21, -151, 160 },
		{ -109, -106, 230 },
		{ -150, -26, 280 },
		{ -113, 102, 310 },
		{ -61, -248, 10 },
	},
	TOP = 2.2, -- studs over the water
	WIDE = 11,
	STAYS = 75, -- seconds a scene stays as she has made it, then it can be done again

	-- ── what it pays: 130 stars for a minute of play (NUMBERS.md 22.42), in full once a day of the land, then a tenth ──
	STARS = { isle = 43, catch = 65, whale = 130, laugh = 22 },
	GIVES = { catch = 3, laugh = 2, whale = 1 }, -- so many times a day in full; an islet once each
	THEN = 0.1, -- the share afterwards, and all of it together
	MOST = 13, -- a minute: whoever only fishes on and on gets no more than a tenth of the full pay
}
