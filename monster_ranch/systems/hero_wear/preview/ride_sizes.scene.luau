-- The other ways to sit: a kitten on her, on a house, on a hill. One outfit each, the one that has the most to lose there.
-- python tools/shot.py hero_wear/ride_sizes --strip 2 --size 844x390
local ride = require("../tools/Ride")

return function(s)
	ride(s, {
		{ "wobble", "kitten", 0, false, 40 },
		{ "readyornot", "house", 2, false, 145 },
		{ "stillwet", "hill", 3, true, 35 },
	})
end
