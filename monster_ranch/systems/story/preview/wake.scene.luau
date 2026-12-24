-- The first three seconds of the game, and how one rides a hill. python tools/shot.py story/wake --strip 3 --size 800x450
return function(s)
	local g = require("../tests/Ground")(s)
	for _, row in
		{
			{ "wake", 0.3, "she sleeps, and he waves" },
			{ "wake", 0.9, "one eye" },
			{ "wake", 1.3, "both" },
			{ "wake", 2, "over one ear" },
			{ "wake", 2.6, "round him" },
			{ "ride", 1.5, "yours" },
			{ "ride", 5, "along" },
		}
	do
		if g.to(row[1], row[2]) then
			g.shot(row[3])
		end
	end
	s.kernel:Get("Big"):Tap(2)
	g.to("ride", 6.2)
	s.kernel:Get("Big"):Tap(3)
	g.to("ride", 7.2)
	g.shot("a hill again")
	g.to("ride", 10.4)
	g.shot("and behind her ears again")
end
