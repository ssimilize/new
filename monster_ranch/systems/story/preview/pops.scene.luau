-- The first minute, part four: pop, pop, pop. python tools/shot.py story/pops --strip 3 --size 960x540
return function(s)
	local g = require("../tests/Ground")(s)
	g.to("pull", 1.1)
	g.shot("she braces")
	g.to("pull", 1.75)
	g.shot("pop")
	g.to("pull", 3)
	g.shot("pop pop")
end
