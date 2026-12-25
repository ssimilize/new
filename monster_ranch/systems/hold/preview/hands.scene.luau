-- Her own hands (systems/hero, "Her hands from near"): they carry it, one strokes its belly, scratches an ear, and the mitten of chalk shows
-- how it is done while she does nothing.
--   python tools/line.py ring + shot hold/hands --size 568x320 --scale 1 --strip 3
return function(s)
	local Held = require("../tools/Held")
	for _, one in { { "budling", "rub" }, { "staticat", "scratch" } } do
		local held = Held.open(s, {
			line = one[1],
			size = 0,
			game = one[2],
			clients = { "big", "bag", "land", "hero", "hold", "hud", "wild" },
		})
		held:Play(3.6, 1.2)
	end
	local held = Held.open(s, {
		line = "budling",
		size = 0,
		game = "rub",
		clients = { "big", "bag", "land", "hero", "hold", "hud", "wild" },
	})
	held:Play(4.8, 1.6, function()
		return { down = false, x = 0, y = 0 }
	end)
end
