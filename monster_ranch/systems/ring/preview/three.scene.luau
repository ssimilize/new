-- Three against three: both hide what they will be, everybody has two friends on the bench, one of hers hops in, and whoever has
-- three stars sits down.
--   python tools/line.py ring + shot ring/three --size 568x320 --scale 1 --strip 4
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
	f:Until(6, function(show)
		return show.phase == "wait" and show.t > -1.2
	end, "both_hide", true)
	f:Until(6, function(show)
		return show.meeting ~= nil and show.meeting.t > 0.1
	end, "open")
	f:Until(8, function(show)
		return show.phase == "wait" and show.beat >= 3
	end)
	s.c:Click(s.c.kernel:Get("Hud"):Find("ring"):FindFirstChild("Bench1"))
	f:Until(6, function(show)
		return show.meeting ~= nil and show.meeting.t > 0.1
	end, "hopped_in", true)
	f:Until(40, function(show)
		return show.stars == 0 and (show.row.foe.act or 1) > 1
	end, "next_one")
end
