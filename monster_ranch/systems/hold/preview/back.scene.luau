-- Holding a wild house: its belly is rubbed, it gets its Big back, and it comes along.
--   python tools/shot.py hold/back --size 568x320 --strip 4
return function(s)
	local Held = require("../tools/Held")
	local held = Held.open(s, { line = "budling", size = 2 })
	held:Play(8, 0.8)
	held:Click("Back")
	held:Play(6, 0.4)
end
