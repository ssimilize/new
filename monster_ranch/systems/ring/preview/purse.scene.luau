-- Big gets used up (Laws, cup 11): eight lights circle each of the two, and what a body costs goes out with the beat.
--   python tools/line.py ring + shot ring/purse --size 568x320 --scale 1 --strip 4
return function(s)
	local f = require("../tools/Fight").open(s, {
		mine = "staticat",
		friends = { "budling", "inklet" },
		lights = 8,
		clients = { "big", "land", "hud", "ring", "wild" },
		wild = {
			line = "budling",
			size = 2,
			brain = "timetable",
			law = 11,
			cup = 8,
			name = "Conductor Baa",
			team = {
				{ line = "staticat", stuff = "ink" },
				{ line = "inklet", stuff = "ink" },
				{ line = "staticat", stuff = "ink" },
			},
		},
	})
	f:Ground(300, 300)
	s:PaintedSky()
	f:Begin()
	for beat = 1, 3 do
		f:Until(8, function(show)
			return show.beat == beat and show.phase == "wait" and show.t > -0.8
		end, "asks_" .. beat, beat == 1)
		f:Until(8, function(show)
			return show.beat == beat and show.meeting ~= nil and show.meeting.t > 0.15
		end, "meets_" .. beat)
	end
end
