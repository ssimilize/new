-- A quick look at the hands: a belly rubbed on the meadow; two ears scratched and one held still on a plain floor.
--   python tools/slot.py look python tools/shot.py hold/look --size 568x320 --strip 4
return function(s)
	local Held = require("../tools/Held")
	for n, one in { { "budling", "rub" }, { "staticat", "scratch" }, { "cometkit", "still" } } do
		local held = Held.open(s, {
			line = one[1],
			size = 0,
			game = one[2],
			clients = if n > 1 then { "big", "bag", "hold", "hud" } else nil,
		})
		held:Play(if one[2] == "scratch" then 5.6 else 3.2, if one[2] == "scratch" then 1.4 else 1.6)
	end
end
