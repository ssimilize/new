-- Some of the eight games, one after the other: three pictures of each. First nobody touches it and its body asks.
return function(s, games: { string })
	local Held = require("./Held")
	for n, game in games do
		local held = Held.open(s, {
			line = ({ "budling", "staticat", "inklet", "cometkit" })[n],
			size = 0,
			game = game,
			clients = { "big", "bag", "hold", "hud" },
		})
		held:Play(1.6, 1.6, function()
			return { down = false, x = 0, y = 0 }
		end)
		held:Play(2.6, 1.3)
	end
end
