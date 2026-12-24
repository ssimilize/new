-- One whole fight against a wild house, from the bow to the lights in the hand, as a phone shows it.
--   python tools/shot.py ring/try --size 568x320 --strip 5
return function(s)
	local Fight = require("../tools/Fight")
	local f = Fight.open(s, {
		mine = "staticat",
		lights = 4,
		wild = { line = "budling", size = 2 },
		clients = { "big", "hud", "land", "ring" },
	})
	f.wrong = { [3] = true }
	f:Ground(300, 300)
	s:PaintedSky()
	f:Begin()
	f:Play(30, 0.5)
end
