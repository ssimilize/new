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
	} :: { { number } },
	SOFT = 7, -- studs: nearer than this the water pushes him off
	PUSH = 3, -- studs a second at most

	-- ── weight ──
	WEIGHS = { 1, 4, 12, 30 }, -- of each size
	HIMSELF = 6, -- against which it pulls
	SAGS = { 0, 0.1, 0.6, 2.4 }, -- studs the water rises on him under each size
	DENT = { 0.25, 0.8, 2.2, 5 }, -- studs she sinks into his belly
	LEAN = 4.5, -- degrees he lies aslant when all sit on one side

	-- ── the leaf between his toes ──
	LEAF = "r_leaf", -- its body key (Big)
	SAIL = { 1, 1.5, 2.2, 3.2 }, -- times as fast, by its size
	HAUL = 4, -- times as fast behind the whale
	HAULS = 60, -- seconds she pulls
}
