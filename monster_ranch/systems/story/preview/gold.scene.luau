-- What his bag has lost on the way to the bridge: two rows. python tools/shot.py story/gold --strip 2 --size 960x540
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function() end)
	-- As a rider on a horse sees it who has just got up from the grass.
	g.look(V(168, 26, 386), V(80, 14, 380), 66, 2)
	g.shot("two rows")
	g.look(V(122, 17, 372), V(68, 24, 366), 66, 0.4)
	g.shot("over the bale, through the ring")
	g.look(V(112, 20, 424), V(64, 9, 402), 62, 0.4)
	g.shot("the long way")
	g.look(V(96, 34, 330), V(20, 10, 372), 60, 0.4)
	g.shot("to the bridge")
end
