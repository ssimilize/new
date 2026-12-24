-- Crumbs, by size: kitten, horse, house, hill (design/wild/NUMBERS.md 20.10).
return {
	CELL = 40, -- studs: one crumb in each square of the open land and each game day
	N = { 1, 2, 3, 3 }, -- units of stuff
	REACH = { 4.5, 7, 16, 46 }, -- studs from the middle of her body
	HIGH = { 5, 12, 34, 110 }, -- so far over the ground she still finds some: in a jump yes, from a balloon no
	TREE = 28, -- a house shakes it out of what stands so near to its place

	-- What one can find in a minute: FULL is there at once, the rest comes back evenly. Never more than FULL + BACK in any minute.
	FULL = 4,
	BACK = 8,

	TICK = 0.25, -- seconds between two looks of the server
	EXTRA = 2.5, -- studs the server is more generous than what she sees
	LEAP = 80, -- further than this between two looks is no walk

	SHOW = 12, -- so many lie there for the eye
	SEE = { 62, 120, 110, 0 }, -- studs
	SCALE = { 0.75, 1.7, 4.2, 12 },

	-- The law of golden light (NUMBERS.md 21.2): as big as apples, every size sees them, each counts three times. The purse pays for one.
	GOLD = { counts = 3, big = 1.8, see = 130 },
}
