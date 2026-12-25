-- Her hands are not made yet: it sits in the grass, looks up at her, and is lifted when they are here.
--   python tools/slot.py look python tools/shot.py hold/wait --size 568x320 --strip 4
return function(s)
	local Held = require("../tools/Held")
	local held = Held.open(s, { line = "budling", size = 0, game = "rub", late = 1.6 })
	held:Play(3.2, 0.4)
end
