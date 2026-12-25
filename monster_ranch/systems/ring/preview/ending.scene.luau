-- How a fight ends: two of the same kind, first lost and then, after one press on Again, won.
--   python tools/line.py ring + shot ring/ending --size 568x320 --scale 1 --strip 4
return function(s)
	local f = require("../tools/Fight").open(s, {
		mine = "staticat",
		lights = 8,
		wild = { line = "staticat", size = 1 },
		clients = { "big", "hud", "land", "ring", "wild" },
	})
	f:Ground(300, 300)
	s:PaintedSky()
	f.wrong = setmetatable({}, {
		__index = function()
			return true
		end,
	})
	f:Begin()
	f:Until(20, function(show)
		return show.phase == "wait" and show.beat == 2
	end, "who_is_who", false)
	local lost
	f:Until(90, function(show)
		lost = show
		return show.how ~= nil
	end, nil, false)
	for _, t in { 0.4, 2 } do
		f:Until(5, function(show)
			return show.podium ~= nil and show.podium.t >= t
		end, "lost_" .. t, true)
	end
	-- Again, and this time as it should be.
	f.wrong, f.shuns = nil, true
	f.c:Click(f.c:Button("Again"))
	f:Until(90, function(show)
		return show ~= lost and show.how ~= nil
	end, nil, false)
	for _, t in { 0.6, 1.4, 2.2 } do
		f:Until(5, function(show)
			return show ~= lost and show.podium ~= nil and show.podium.t >= t
		end, "won_" .. t, true)
	end
end
