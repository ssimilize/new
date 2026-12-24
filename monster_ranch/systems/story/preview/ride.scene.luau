-- The first minute, part one: who one sits on. python tools/shot.py story/ride --strip 3 --size 960x540
return function(s)
	local g = require("../tests/Ground")(s)
	g.to("wake", 0.4)
	g.shot("0.4 s, you")
	g.to("wake", 2.2)
	g.shot("back and back: her")
	g.to("ride", 1.2)
	g.shot("yours")
end
