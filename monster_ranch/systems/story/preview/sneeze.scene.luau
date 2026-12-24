-- The first minute, part five: one light. python tools/shot.py story/sneeze --strip 3 --size 960x540
return function(s)
	local g = require("../tests/Ground")(s)
	g.to("sneeze", 0.6)
	g.shot("in your hands")
	g.to("sneeze", 1.9)
	g.shot("one light")
	g.to("flight", 1.6)
	g.shot("off he goes")
end
