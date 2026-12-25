-- The same fight in the evening on the felt of Plush, first from the side that was taken until 24 December 2026 (into the sun), then from
-- the one that shared/Side takes.
--   python tools/line.py ring + shot ring/side --size 568x320 --scale 1 --strip 2
return function(s)
	local Fight = require("../tools/Fight")
	for _, was in { true, false } do
		local f = Fight.open(s, {
			mine = "staticat",
			lights = 4,
			hour = 17.5,
			x = -1071,
			z = -17,
			wild = { line = "budling", stuff = "plush", size = 2 },
		})
		if was then
			local Side = f.c:require(f.c.world.game:GetService("ReplicatedStorage").Systems.Ring.Side)
			Side.pick = function()
				return -1004, -50, 1.9635
			end
		end
		s:PaintedSky()
		f:Begin()
		f:Play(2.4, 1.2)
	end
end
