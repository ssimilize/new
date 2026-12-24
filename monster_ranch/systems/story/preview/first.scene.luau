-- The whole first minute in twenty pictures. python tools/shot.py story/first --strip 4 --size 800x450
return function(s)
	local g = require("../tests/Ground")(s)
	-- phase, seconds, name, and the silhouette that was tapped just before
	local PICTURES = {
		{ "wake", 0.3, "she sleeps, and he waves" },
		{ "wake", 0.95, "one eye opens" },
		{ "wake", 2.1, "over one ear" },
		{ "wake", 2.7, "round him" },
		{ "ride", 1.5, "yours" },
		{ "ride", 6, "a kitten", 0 },
		{ "ride", 8, "a house", 2 },
		{ "ride", 12, "a hill again", 3 },
		{ "ride", 28, "through the lake" },
		{ "thief", 0.5, "who is that" },
		{ "thief", 1.6, "a nose" },
		{ "thief", 2.6, "shloop: the mill" },
		{ "thief", 3.4, "full" },
		{ "thief", 4.2, "the washing" },
		{ "thief", 5, "and now you" },
		{ "pull", 0.95, "a house" },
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
