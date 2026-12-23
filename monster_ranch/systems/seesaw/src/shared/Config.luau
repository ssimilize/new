-- Numbers of the Seesaw: the time table of a launch and what places and seats cost.
return {
	RUN_UP = 2, -- seconds from the button to the first leap
	OVERLAP = 0.15, -- the next one leaves so long before a landing
	REACH = 0.25, -- seconds beside a landing in which a tap still belongs to it
	EARLY = 0.4, -- taps that reach the server so long before the last landing were made up: all Good
	WAIT = 10, -- seconds after the last landing without taps: the launch ends

	-- By number. `place` = the world or zone that must be open.
	PLACES = {
		{ stars = 0, place = 1 },
		{ stars = 300, place = 2 },
		{ stars = 6000, place = 4 },
		{ stars = 225000, place = 6 },
		{ stars = 75e6, place = 10 },
		{ stars = 7.5e9, place = 12 },
	},
	SEATS = {
		{ stars = 0, place = 1 }, -- counts from the second pet on
		{ stars = 1500, place = 3 },
		{ stars = 75000, place = 5 },
	},

	-- The ruler's advice
	NEAR_RINGS = 15, -- so many rings and fewer: the next world is one good flight away
	WAYS = 2,
}
