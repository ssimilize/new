-- Numbers of Eggs: sizes, odds, the promise, the weather.
return {
	-- Percent for common, uncommon, rare and legendary, by the size of the egg. The shell shows them.
	ODDS = {
		{ 72, 24, 3.9, 0.1 },
		{ 64, 29, 6.7, 0.3 },
		{ 56, 33, 10.4, 0.6 },
		{ 48, 36, 15, 1 },
	},
	SIZES = { "Small egg", "Middle egg", "Big egg", "Giant egg" },
	GLOW = 0.1, -- each glow ring adds this share to rare and legendary
	GLOW_RINGS = 8,
	PRINTS = 8, -- so many twins in a world and its next egg is somebody who is missing there (never the legendary), else a new coat
	PROMISE = 100, -- so many counting eggs without a legendary and the last of them is one

	SLOT = 300, -- seconds one weather stays; three worlds have it at a time, all nine within 15 minutes
	STORMS = 3,
	PRISM_SECONDS = 600, -- at the end of each UTC day every storm carries the prism coat
	GRACE = 5, -- the old weather still counts so long after a change
	WEATHER_FROM = 3, -- no weather before this place is open
	FIRST_COAT_EGG = 40, -- from this egg on a player without a coat always finds a storm ...
	FIRST_COAT = "thunder", -- ... with this one; Storm Season has it as well
}
