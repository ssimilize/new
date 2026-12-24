-- Two people: both hide what they will be, both change on the beat, then they run.
--   python tools/line.py ring + shot ring/duel --size 568x320 --scale 1 --strip 4
return function(s)
	local f = require("../tools/Fight").open(s, {
		mine = "staticat",
		lights = 12,
		clients = { "big", "land", "hud", "ring", "wild" },
		wild = { line = "inklet", size = 0 },
		rival = { line = "cometkit", sizes = { 2, 0, 3, 1, 2 } },
	})
	f:Ground(300, 300)
	s:PaintedSky()
	f:Begin()
	f:Play(12, 0.5)
end
