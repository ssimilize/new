-- At the Moon: the rings fire, the egg floats down, and the player sees who flies there, once, from the front.
--   python tools/shot.py opening/opening_shot --strip 8 --size 568x320
return function(s)
	local c = s:Play({
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "opening" },
		clients = { "pets", "worlds", "eggs", "flight", "seesaw", "opening" },
	})
	local opening, Flight = c.kernel:Get("Opening"), c.kernel:Get("Flight")
	local function to(done: () -> boolean, most: number)
		local waited = 0
		while not done() and waited < most do
			s:Step(0.1)
			waited += 0.1
		end
	end
	to(function()
		return opening:_now() == "throw"
	end, 14)
	to(function()
		local now = Flight:Now()
		return now ~= nil and now.phase == "gift"
	end, 60)
	local before = 0
	for _, at in { 0.2, 0.7, 1.4, 2.1, 2.6, 3.1, 3.7, 4.3 } do
		s:Step(at - before)
		before = at
		s:Shot(string.format("%.2f s", at))
	end
end
