-- The first friend of all: stroked, hic, one light hops back into it, it stays. And one that jumps into her hands by itself.
--   python tools/line.py ring + shot hold/first --size 568x320 --scale 1 --strip 4
return function(s)
	local Held = require("../tools/Held")
	local own = Held.open(s, { line = "budling", size = 2, game = "rub", own = true })
	own:Play(1.6, 1.6)
	own:Play(9.4, 1.5)
	local eager = Held.open(s, {
		line = "staticat",
		size = 2,
		eager = true,
		loves = 2,
		clients = { "big", "bag", "hold", "hud" },
	})
	eager:Play(0.5, 0.15)
	eager:Play(3, 1.5)
end
