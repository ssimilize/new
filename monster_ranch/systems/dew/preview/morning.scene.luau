-- Dew: what one has not done yet today is wet; done, the drops fly up, and it is dry until tomorrow. python tools/shot.py dew/morning --strip 2 --size 844x390
return function(s)
	local Film = require("../../tasks/tests/Film")
	local TASK = "snail_scale"
	local f = Film.new(s, { task = TASK, at = { 0, 52 }, size = 1, lights = 3, hour = 7, with = { "dew" } })
	local Dew = f.real.c.kernel:Get("Dew")
	s:Step(2)
	s:Shot("in the morning it glitters in the grass around it")
	f:Look({ 26, 9, 34 }, { 14, 3, 0 }, 50)
	s:Shot("drops")
	for _ = 1, 12 do
		local hint = Dew:Fresh("scales") and f.real.Tasks:Hint(s.player, TASK)
		if not hint then
			break
		end
		if hint.key then
			f:Slide(hint.key, hint.to)
		end
		for _ = 1, 24 do -- a tenth of a second at a time: the shower is short
			s:Step(0.1)
			if not Dew:Fresh("scales") then
				break
			end
		end
	end
	s:Step(0.35)
	s:Shot("done for the first time today: up they fly")
	s:Step(2.5)
	f:Look({ 26, 9, 34 }, { 14, 3, 0 }, 50)
	s:Shot("dry until tomorrow")
end
