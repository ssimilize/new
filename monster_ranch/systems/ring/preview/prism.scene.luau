-- The same fight under a prism: the body each has just been stays beside it for a beat, made of glass, and hits what it beats.
--   python tools/shot.py ring/prism --size 568x320 --strip 4
return function(s)
	local Fight = require("../tools/Fight")
	local f = Fight.open(
		s,
		{ mine = "staticat", lights = 8, weather = "prism", wild = { line = "budling", size = 2 } }
	)
	f:Ground(300, 300)
	s:PaintedSky()
	f:Begin()
	f:Play(12, 0.5)
end
