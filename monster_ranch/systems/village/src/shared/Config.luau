--!strict
--[[
	Village: the numbers (design/wild/home/TOGETHER.md 5 to 7, HOME.md 3 and 6). Studs in the frame of the ranch, as in home.
]]
return {
	BESIDE = 14, -- studs between the rims of two things that stand beside each other
	MOST = 9, -- shops on one ranch, once they are there at all (content/Opening "shops")
	HOUSE = 2, -- so large a house must be before somebody sits down in front of it
	PRICES = { 20, 60, 150, 400 }, -- stars for what a shop has, by its size
	OPEN = { 7, 21 }, -- hours of the day in the land

	-- The ways between the doors
	WAY = {
		CELL = 2,
		DOOR = 1.5, -- studs in front of a house where its way begins
		UNDER = 9, -- a step under a thing is so much dearer than one beside it
		SPUR = 5, -- what a shop likes gets a way of its own when it stands further off than this
		LOOKS = { 1, 3, 10, 20 }, -- real days: trodden grass, stepping stones, cobbles, lanterns at the bends
		LAMPS = 10, -- studs between two lanterns at least
		LINE = 30, -- studs a washing line reaches from shop to shop
	},

	-- Wishes
	SECONDS = 10, -- so long it has to fit
	HAND = 90, -- seconds the light of a stranger stays in a wished thing
	PAST = 9, -- nobody asks for the same again within so many
	FIRST = 2, -- a first wish of its kind pays so many times
	-- Visitors give things, never stars (NUMBERS.md 21.28): own = pieces of the stuff they are made of themselves
	GIVES = { stuff = 12, own = 10, treat = 2, thing = 1, seed = 1, photo = 1, like = 1 },
	HELPER = { treat = 1 }, -- for a stranger who gave the light
	EVERY = 6, -- hours: so often one of the folk comes by with a wish, if nobody waits already
	SOON = { seek = true }, -- until somebody can hide (the client)
	RIDES = { view = true, sea = true }, -- only where he has got up once (home, Giant)
	STAND = { x = 11, z = 53 }, -- beside the gate: there one of the folk waits
	REACH = 62, -- studs from the middle: who is at this ranch
	WAS = 10, -- seconds a size is remembered, for a wish that wants to see something grow
	JOY = 7, -- seconds of joy until it goes, for everybody to see
}
