-- The same fight under a sky of shadow: nobody sees what the other one becomes before the clash.
--   python tools/shot.py ring/weather --size 568x320 --strip 4
return function(s)
	local Fight = require("../tools/Fight")
	local f = Fight.open(
		s,
		{ mine = "staticat", lights = 4, weather = "shadow", wild = { line = "budling", size = 2 } }
	)
	f:Ground(300, 300)
	s:PaintedSky()
	f:Begin()
	f:Play(14, 0.5)
end
