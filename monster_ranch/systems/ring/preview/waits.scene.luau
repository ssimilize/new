-- The bow waits for a body that has not come to this phone yet: they circle and sniff at each other until it is there.
--   python tools/line.py ring + shot ring/waits --size 568x320 --scale 1 --strip 4
return function(s)
	local f = require("../tools/Fight").open(s, {
		mine = "staticat",
		lights = 4,
		clients = { "big", "land", "hud", "ring", "wild" },
		wild = { line = "budling", size = 1 },
	})
	f:Ground(300, 300)
	s:PaintedSky()
	local Fighter = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Ring.Fighter)
	Fighter.Ready = function()
		return false
	end
	f:Begin(true)
	for n = 1, 4 do
		for _ = 1, if n == 1 then 45 else 24 do
			s:Step(1 / 30, 1 / 30)
		end
		s:Shot("sniffs_" .. n)
	end
end
