--[[
	Dreams: its numbers. Lengths are studs. BODY is indexed by size + 1 (content/Big) and must say what mount really lets a body do.
]]
return {
	SLOTS = 8,
	-- The middle of a slot (design/wild/CONTRACTS.md 1); a floor begins in the south and goes north (-z).
	slot = function(index: number): (number, number)
		return 8000, -7000 + 2000 * (index - 1)
	end,

	FLOOR = 90, -- seconds a floor is meant to take
	SHORTEST = 20, -- faster is not believed
	FLOORS = 3, -- in one dream, five from this depth on:
	LONG_FROM = 6,
	LONG = 5,
	ALLOWS = { 12, 12, 8, 8, 4, 4, 3, 3, 1 }, -- lights, floor by floor; then again from the start with one trouble more
	STARS = 110,
	BEHIND = 3, -- next time she may start so many floors above her record

	CALLS = { 8, 6, 4, 2 }, -- how often a sleeper lends its power, by its size
	CALL = 3, -- seconds
	USERS = 4,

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
	MOON = 3, -- times as far and high
	INK = 2, -- seconds on air, at the speed of the body

	ROOM = { wide = 160, long = 170, hem = 40 },
	WALL = 30, -- a hill strides over it, a house just does not get up
	HIGH = 60, -- where the ground of a dream lies: under 0 riding thinks of water
}
