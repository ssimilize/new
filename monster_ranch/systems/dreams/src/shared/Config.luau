--[[
	Dreams: its numbers. Lengths are studs. BODY is indexed by size + 1 (content/Big) and must say what mount really lets a body do.
]]
return {
	SEWS = 4, -- quarters of a heart dreams may sew at the patch of one land, one a real day (NUMBERS.md 20.13)
	SLOTS = 8,
	APART = 2000, -- studs from the middle of one slot to the next
	-- The middle of a slot (design/wild/CONTRACTS.md 1); a floor begins in the south and goes north (-z).
	slot = function(index: number): (number, number)
		return 8000, -7000 + 2000 * (index - 1) -- APART
	end,

	FLOOR = 90, -- seconds a floor is meant to take
	SHORTEST = 20, -- faster is not believed
	FLOORS = 3, -- in one dream, five from this depth on:
	LONG_FROM = 6,
	LONG = 5,
	ALLOWS = { 12, 12, 8, 8, 4, 4, 3, 3, 1 }, -- lights, floor by floor; then again from the start with one trouble more
	BEGINS = { 12, 12, 12, 12, 8, 4, 3, 1 }, -- what a stretch of nine floors begins with: the troubles stop at four, from floor 37 on the lights go
	STARS = 110,
	BEHIND = 3, -- next time she may start so many floors above her record

	-- The dream of the week (shared/Weekly): on her own ranch, for everybody the same.
	WEEK = {
		lights = 4,
		holds = { 2, 1, 1 }, -- how large three of hers must be able to be, the largest first
		sizes = { 2, 1, 0 }, -- of the three who sleep
		long = 80, -- seconds of the first floor,
		less = 4, -- of each further one so many fewer,
		least = 24, -- down to this
		last = 99,
		near = 64, -- studs from the middle of her ranch
		lamps = 3,
		friends = 200, -- so many of her friends are asked for,
		top = 100, -- among the deepest of the week
		keep = 300, -- seconds until they are asked for again
	},

	CALLS = { 8, 6, 4, 2 }, -- how often a sleeper lends its power, by its size
	CALL = 3, -- seconds
	USERS = 4,
	ENTER = 40, -- studs from the bubble that one can step into it from; its button is there from 30

	BODY = {
		high = { 2, 8, 26, 96 },
		wide = { 1.6, 6, 20, 70 },
		long = { 3, 12, 38, 130 },
		-- Measured with the real movement (labs/dreams/leap.luau), less a little: 10 50 41 85 and 6 15 29 89.
		leap = { 9, 46, 37, 80 }, -- a gap it gets over with a run
		step = { 5, 14, 27, 85 }, -- a ledge it gets up on
		weight = { 0, 1, 2, 3 },
	},
	SQUEEZE = 0.15, -- clay: share of its height
	-- Over which hole each size gets with what it is made of. Measured (labs/dreams/leap ink moon foil), less a little:
	-- ink 41 130 83 140, moon 18 86 68 140 (and up 17 41 74 120), foil 15 54 56 103.
	REACH = { ink = { 38, 122, 79, 130 }, moon = { 16, 80, 63, 130 }, foil = { 13, 50, 52, 96 } },

	ROOM = { wide = 160, long = 170, hem = 40 },
	WALL = 30, -- a hill strides over it, a house just does not get up
	HIGH = 60, -- where the ground of a dream lies: under 0 riding thinks of water
}
