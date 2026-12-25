-- Clay, Foil and Painted on the back of Big Mama: a gallop each, then the way to sit where the outfit has the most to lose.
-- python tools/shot.py hero_wear/ride_clay_foil_paint --strip 2 --size 844x390
local ride = require("../tools/Ride")

return function(s)
	ride(s, {
		{ "byhand", "gallop", 1, true, 35 },
		{ "nearlydone", "house", 2, false, 145 },
		{ "dontletgo", "hill", 3, true, 35 },
	})
end
