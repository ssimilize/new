-- Two of the same kind at night: who is hers and who is the wild one? The ribbon and the leaf, and who has won.
--   python tools/line.py ring + shot ring/night --size 568x320 --scale 1 --strip 4
return function(s)
	local f = require("../tools/Fight").open(s, {
		mine = "staticat",
		lights = 8,
		hour = 22,
		wild = { line = "staticat", size = 2 },
		clients = { "big", "hud", "land", "ring", "wild" },
	})
	f:Ground(300, 300)
	s:PaintedSky()
	f.shuns = true
	f:Begin()
	for beat = 1, 3 do
		f:Until(20, function(show)
			return show.phase == "wait" and show.beat == beat
		end, "beat_" .. beat, false)
	end
	f:Until(90, function(show)
		return show.how ~= nil
	end, nil, false)
	for _, t in { 0.6, 1.6 } do
		f:Until(5, function(show)
			return show.podium ~= nil and show.podium.t >= t
		end, "won_" .. t, true)
	end
end
