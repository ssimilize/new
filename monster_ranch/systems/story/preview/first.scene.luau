-- The whole first minute in twenty-one pictures. python tools/shot.py story/first --strip 4 --size 800x450
return function(s)
	local g = require("../tests/Ground")(s)
	-- phase, seconds, name, and the silhouette that was tapped just before
	local PICTURES = {
		{ "wake", 0.3, "she sleeps, and he waves" },
		{ "wake", 1.25, "one eye opens" },
		{ "wake", 2.3, "and up he hops" },
		{ "wake", 2.9, "round him" },
		{ "ride", 1.5, "yours" },
		{ "ride", 6, "a kitten", 0 },
		{ "ride", 8, "a house", 2 },
		{ "ride", 12, "a hill again", 3 },
		{ "lake", 1.5, "through the lake" },
		{ "lake", 3.2, "and he" },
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
		if row[1] == "lake" then
			local reel = g.story:Reel()
			g.till(function()
				return (reel.wade or 0) >= row[2]
			end, 40)
			g.shot(row[3])
		elseif g.to(row[1], row[2]) then
			g.shot(row[3])
		end
	end
end
