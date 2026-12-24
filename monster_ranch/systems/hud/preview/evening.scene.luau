-- The first minute as it is played, with the glass over it: the silhouettes from the first second, the lights that are taken, the
-- landing with the team and the map. python tools/shot.py hud/evening --strip 3 --size 568x320
return function(s)
	local play = s.Play
	s.Play = function(self, options, ...)
		options.clients = { "big", "land", "story", "hud" }
		return play(self, options, ...)
	end
	local g = require("../../story/tests/Ground")(s)
	local PICTURES = {
		{ "wake", 0.9, "one eye" },
		{ "wake", 2.6, "round him" },
		{ "ride", 1.5, "yours" },
		{ "ride", 4, "along" },
		{ "ride", 6, "a kitten", 0 },
		{ "ride", 8, "a house", 2 },
		{ "ride", 12, "a hill again", 3 },
		{ "thief", 5, "and now you" },
		{ "pull", 1.65, "a horse" },
		{ "catch", 1.2, "a kitten, and lights" },
		{ "sneeze", 1, "one is yours" },
		{ "flight", 1.7, "off he goes" },
	}
	for _, row in PICTURES do
		if row[4] then
			g.to(row[1], row[2] - 0.8)
			s.kernel:Get("Big"):Tap(row[4])
		end
		if g.to(row[1], row[2]) then
			g.shot(row[3])
		end
	end
end
