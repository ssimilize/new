-- Film, Fluff and the Moon on the back of Big Mama: a gallop each, then the way to sit where the outfit has the most to lose.
-- python tools/shot.py hero_wear/ride_film_fluff_moon --strip 2 --size 844x390
local ride = require("../tools/Ride")

return function(s)
	ride(s, {
		{ "taketwo", "gallop", 1, true, 35 },
		{ "tumbledry", "house", 2, false, 145 },
		{ "fallsup", "hill", 3, true, 35 },
	})
end
