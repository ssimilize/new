-- How a fight begins, and what the other one does when nobody says anything.
--   python tools/line.py ring + shot ring/begin --size 568x320 --scale 1 --strip 4
return function(s)
	local Fight = require("../tools/Fight")
	local f = Fight.open(s, {
		mine = "staticat",
		lights = 3,
		wild = { line = "budling", size = 2 },
		clients = { "big", "hud", "land", "ring", "wild" },
	})
	f:Ground(300, 300)
	s:PaintedSky()
	-- Their bodies are here before it begins, as on a phone that has stood beside it for a moment.
	local Critters = s.Core.Critters
	for _ = 1, 80 do
		s:Step(0.1)
		if Critters.Foe("budling", "ink", 3) and Critters.Mine("staticat", "ink", 1) then
			break
		end
	end
	f:Begin()
	for _, clock in { 0.12, 0.34, 0.62, 0.9, 1.15, 1.7, 2.1 } do
		f:Until(5, function(show)
			return show.clock >= clock
		end, "begin " .. clock, true)
	end
	f:Until(12, function(show)
		return show:_quiet() > 8.7
	end, "waves", true)
	f:Until(14, function(show)
		return show:_quiet() > 20.9
	end, "yawns", true)
	f:Until(8, function(show)
		return show:_quiet() > 24
	end, "lies", true)
	for _, clock in { 0.3, 1, 1.5 } do
		f:Until(20, function(show)
			return show.trots ~= nil and show.trots >= clock
		end, "trots " .. clock, true)
	end
end
