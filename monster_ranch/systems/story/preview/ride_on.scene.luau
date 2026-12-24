-- The first minute, part two: whatever is in the way. python tools/shot.py story/ride_on --strip 2 --size 960x540
return function(s)
	local g = require("../tests/Ground")(s)
	g.to("ride", 4.5)
	g.shot("things fly aside")
	g.to("ride", 9)
	g.shot("the mill")
	g.to("ride", 14)
	g.shot("the lake")
	g.to("ride", 17)
	g.shot("somebody sits on her nose")
end
