-- The short awakenings of the first three lands on the back of a monster as large as a hill, as the player sees them: is it still told?
-- python tools/shot.py hero_wear/hill_awakening --strip 2 --size 844x390
local ride = require("../tools/Ride")

return function(s)
	ride(s, {
		{ "stillwet", "hill", 3, false, 35, { "awakening", 0.5, 1.2 } },
		{ "wobble", "hill", 3, false, 35, { "awakening", 0.5, 1.2 } },
		{ "readyornot", "hill", 3, false, 35, { "awakening", 0.5, 1.2 } },
	})
end
