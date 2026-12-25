-- Entrances of the first three lands on the back of a monster as large as a hill, as the player sees them: is it still told?
-- python tools/shot.py hero_wear/hill_entrance --strip 2 --size 844x390
local ride = require("../tools/Ride")

return function(s)
	ride(s, {
		{ "stillwet", "hill", 3, false, 35, { "entrance", 1.0, 2.0 } },
		{ "wobble", "hill", 3, false, 35, { "entrance", 1.4, 2.6 } },
		{ "readyornot", "hill", 3, false, 35, { "entrance", 1.2, 2.4 } },
	})
end
