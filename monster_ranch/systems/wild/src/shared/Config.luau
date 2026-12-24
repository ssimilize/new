--!strict
--[[
	Wild: the numbers. Speeds are studs a second for kitten, horse, house, hill; the monster you ride goes 20, 60, 36, 44 (content/Big),
	so whoever wants to can catch anybody.
]]
return {
	CEILING = 1000,
	RATE = 10, -- packets a second to each player
	PARTS = 3, -- the herds are moved in so many turns, each of them RATE times a second
	SEEN = { 170, 260, 420, 800 }, -- studs: so far a client hears of a kitten, a horse, a house, a hill: all when they are as small in the picture
	WAKE = 40, -- a herd nobody is so near to (more than SEEN of its largest) does not live, it is only written down
	IDLE = 5, -- who stands still is told only every so many packets
	WALK = { 2.4, 5.2, 9.5, 17 },
	RUN = { 13, 27, 27, 38 },
	RACE = { 21, 57, 35, 42 }, -- beside a player who gallops
	TURN = { 9, 4.2, 2, 1 }, -- radians a second
	SCENE = { 32, 70 }, -- seconds between two things the herd does together
	TRIP = { 150, 320 },
	GROW = 75, -- seconds until a herd that lost one has a new one, when nobody looks
	GUESTS = { n = { 2, 2, 1, 0 }, r = 34, places = 8 }, -- a family from another land, here for three days: how many, how wide, in how many places in turn
	BLANKET = { off = 9, near = 34, sees = 280 }, -- so far beside the road lies who is not due yet; so near it comes out; so far it is drawn
	MARKS = 3,
	BODIES = { 18, 30, 38 }, -- critters at once by Prefs.Quality, those of others included (Critters/Limits); the rest are shapes
	TINY = 9, -- pixels: a critter is not worth it below
	REST = 7200, -- seconds of play a way rests for a player whom it gave a friend
	-- The bowl of stone beside the gate of a home (frame of the ranch: home/Config.GATE is 0, 46). `after` = seconds of play until it stands there.
	BOWL = { x = 9, z = 48, reach = 16, away = 7200, after = 2400, moment = 4 },
	-- The gesture that points at something (Habits.sign): how often instead of an everyday act, how far a big one is seen, and how near
	-- a small one must be to hide behind it.
	SIGN = { often = 0.09, far = 260, small = 40 },
	GOLDEN = 240, -- studs: so near is the one that runs to her in her first great weather
	MEETS = 8, -- first meetings a game day with one family in one size
	ASKS = 3, -- lights of her own: before that only kittens ask her for a fight (NUMBERS.md 15.3)
	WAYS = 5, -- seconds between two looks of a way
}
