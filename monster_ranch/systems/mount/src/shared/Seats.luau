--[[
	Seats: from where one sees the hero while she runs as a house or as a hill, for every monster. Made by labs/body/seat.py from the
	points of her own body; do not write in here. { studs behind the hero, over his feet, degrees down, field of view }; false = no seat
	near him is good, she is seen from as far as when she stands.
	A fifth: he is not on her head but on this bone, at x, y, z in shares of her height (labs/body/steady: it does not swing)
]]

return {
	aurowl = {
		[2] = { 15.8, 10.5, 8.1, 62 },
		[3] = { 19.8, 13.2, 8.1, 62, { "moon1", 0, 1.428, 0.126 } },
	},
	batterfly = { [2] = { 38.5, 13.2, -1.5, 50 } },
	boolet = { [2] = { 38.5, 13.2, -1.5, 50 } },
	brassling = { [2] = { 17.9, 11.6, 10.1, 56 } },
	bubblin = { [2] = { 15.8, 10.5, 8.1, 62, { "sea2", 0, 1.523, -0.341 } } },
	budling = { [2] = { 17.9, 11.6, 10.1, 56 } },
	castlet = { [2] = { 15.8, 10.5, 8.1, 62 } },
	cindlet = { [2] = { 15.8, 10.5, 8.1, 62, { "fluffh", 0, 1.196, -0.389 } } },
	cometkit = { [2] = { 15.8, 10.5, 8.1, 62 }, [3] = { 24.6, 23.3, 17.8, 62 } },
	dawnling = {
		[2] = { 15.8, 10.5, 8.1, 62, { "sun", 0, 1.474, 0.149 } },
		[3] = { 19.8, 13.2, 8.1, 62, { "sun", 0, 1.402, 0.109 } },
	},
	drizzlet = { [2] = { 21.6, 24.5, 22.9, 62 } },
	eclipsette = {
		[2] = { 15.8, 10.5, 8.1, 62, { "rays", 0, 1.601, -0.118 } },
		[3] = { 19.8, 13.2, 8.1, 62, { "phases", 0, 1.844, -0.063 } },
	},
	floelet = {
		[2] = { 15.8, 10.5, 8.1, 62, { "crown", 0, 0.928, -0.547 } },
		[3] = { 19.8, 13.2, 8.1, 62, { "crown", 0, 1.092, -0.524 } },
	},
	frostfly = { [2] = { 26.7, 9.8, -0.3, 50 } },
	gravitoad = { [2] = { 15.8, 10.5, 8.1, 62, { "crown", 0, 1.204, 0.062 } } },
	gulperling = {
		[2] = { 15.8, 10.5, 8.1, 62 },
		[3] = { 19.8, 13.2, 8.1, 62, { "starB", 0, 1.64, -0.205 } },
	},
	inklet = { [2] = { 15.8, 10.5, 8.1, 62 } },
	jellow = { [2] = { 15.8, 10.5, 8.1, 62 } },
	lanternling = {
		[2] = { 38.5, 13.2, -1.5, 50 },
		[3] = { 19.8, 13.2, 8.1, 62, { "crown", 0, 2.025, -0.48 } },
	},
	lodebug = { [2] = { 26.7, 9.8, -0.3, 50, { "wheelturn", 0, 2.031, 0.186 } } },
	mochibun = { [2] = { 15.8, 10.5, 8.1, 62 } },
	mossbun = { [2] = { 15.8, 10.5, 8.1, 62, { "tree", 0, 1.541, -0.224 } } },
	mudpuff = { [2] = { 25.8, 12.6, 5.5, 50 } },
	nullkit = { [2] = { 15.8, 10.5, 8.1, 62, { "gate", 0, 1.591, -0.093 } } },
	orbiton = { [2] = { 26.7, 9.8, -0.3, 50, { "whirl", 0, 1.502, 0.177 } } },
	pebblet = { [2] = { 15.8, 10.5, 8.1, 62, { "bird", 0, 1.596, -0.1 } } },
	pengling = { [2] = { 15.8, 10.5, 8.1, 62 } },
	prismite = { [2] = { 15.8, 10.5, 8.1, 62, { "crown", 0, 1.681, -0.482 } } },
	scarabit = {
		[2] = { 15.8, 10.5, 8.1, 62, { "sun", 0, 1.757, -0.034 } },
		[3] = { 44.5, 26.3, 10.2, 50, { "court", 0, 1.7, -0.155 } },
	},
	silklet = { [2] = { 15.8, 10.5, 8.1, 62 } },
	staticat = {
		[2] = { 15.8, 10.5, 8.1, 62 },
		[3] = { 18.6, 15.3, 13.7, 62 },
	},
	tempestray = { [2] = { 16.5, 16, 18.4, 62 } },
	tinselkit = { [2] = { 15.8, 10.5, 8.1, 62 }, [3] = { 17.2, 17.1, 19.2, 62 } },
	twinklet = { [2] = { 35.4, 21, 10.2, 50 } },
	wyrmlet = { [2] = { 15.8, 10.5, 8.1, 62, { "smoke1", 0, 1.474, 0.018 } } },
	yetikit = { [2] = { 26.7, 9.8, -0.3, 50 } },
}
