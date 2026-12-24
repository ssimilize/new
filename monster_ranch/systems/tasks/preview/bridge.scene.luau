-- The living bridge at its brook, from the queue to the feast. python tools/shot.py tasks/bridge --strip 3 --size 568x320
-- Another crew: SEED below.
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "sheep_bridge", at = { -14, 36 }, size = 1, lights = 3 })
	local c = f.real.c
	s:Shot("riding up to it")
	f:Look({ -34, 20, 44 }, { 0, 3, 0 }) -- from the south-west: in the east lies a boulder, in the north the paw of the dog
	s:Step(3)
	s:Shot("a queue that looks down")
	f:Ask()
	s:Step(0.35)
	s:Shot("a horse is too short")
	s:Step(2.5)
	f:Size(2)
	s:Step(0.5)
	f:Ask()
	s:Step(1.4)
	s:Shot("a house reaches")
	f:Eyes()
	s:Step(1)
	local finger = c:Finger(Vector2.new(440, 220))
	local view = f:View()
	local shown = {}
	for _ = 1, 400 do
		s:Step(0.1)
		local mode = view.lie and view.lie.mode or "over"
		if mode == "tickle" and finger then
			if not shown.tickle then
				s:Step(0.3)
				s:Shot("it tickles")
				shown.tickle = true
			end
			if shown.burst then
				finger:Up()
				finger = nil
			end
		elseif mode == "burst" and not shown.burst then
			s:Step(0.7)
			s:Shot("who does not let go bursts")
			shown.burst = true
		elseif (mode == "rest" or mode == "laugh") and not finger then
			finger = c:Finger(Vector2.new(440, 220))
		elseif mode == "walk" and shown.burst and not shown.walk then
			s:Step(1.2)
			s:Shot("every step a note")
			shown.walk = true
		end
		if view.done then
			break
		end
	end
	s:Step(1.2)
	f:Look({ -34, 20, 44 }, { 0, 6, 0 })
	s:Shot("all across")
end
