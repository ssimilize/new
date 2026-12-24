-- The three outfits of the first release at a gallop, as one sees them all the time. (ride_sizes: the other three ways to sit.)
-- python tools/shot.py hero_wear/ride --strip 2 --size 844x390
local ride = require("../tools/Ride")

return function(s)
	ride(s, {
		{ "stillwet", "gallop", 1, true, 35 },
		{ "readyornot", "gallop", 1, true, 150 },
		{ "wobble", "gallop", 1, true, 35 },
	})
end
