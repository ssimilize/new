-- The first minute, part three: the thief. python tools/shot.py story/thief --strip 3 --size 960x540
return function(s)
	local g = require("../tests/Ground")(s)
	g.to("thief", 0.6)
	g.shot("who is that")
	g.to("thief", 1.7)
	g.shot("he takes aim")
	g.to("thief", 2.5)
	g.shot("shloop: the mill")
	g.to("thief", 4)
	g.shot("the washing")
	g.to("thief", 4.9)
	g.shot("and now you")
end
