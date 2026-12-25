-- It has lost all of it in the body it loves: the end of such a fight, into the hands.
--   python tools/line.py ring + shot ring/hug --size 568x320 --scale 1 --strip 4
return function(s)
	local Fight = require("../tools/Fight")
	local f = Fight.open(s, {
		mine = "staticat",
		lights = 8,
		wild = { line = "inklet", size = 1 },
		clients = { "big", "hud", "land", "ring", "wild" },
	})
	f:Ground(300, 300)
	s:PaintedSky()
	f:Begin()
	f:Until(60, function(show)
		return show.over ~= nil
	end, "over", false)
	for _, t in { 0.2, 0.42, 0.6, 0.8, 1, 1.2, 1.5, 1.8, 2.3, 2.9 } do
		f:Until(5, function(show)
			return show.hug ~= nil and show.hug.t >= t
		end, "hug " .. t, true)
	end
end
