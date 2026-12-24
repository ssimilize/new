-- Boo. python tools/shot.py tasks/boo --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "lost_prints", at = { 0, 70 }, size = 0, lights = 3, wild = true })
	local Wild = f.real.h:System("Wild")
	local place = f.place
	local key = Wild:Spawn({ line = "inklet", stuff = "ink", size = 1, x = place.x, z = place.z, life = 120 })
	s:Step(1.5)
	local function behind(far)
		local one = Wild:Get(key)
		f.real:Go(one.x + math.sin(one.r) * far, one.z + math.cos(one.r) * far, one.r)
	end
	behind(30)
	s:Step(0.6)
	s:Shot("somebody shows its back")
	behind(13)
	s:Step(0.6)
	s:Shot("what could a kitten do now")
	f:Size(2)
	s:Step(0.45)
	s:Shot("boo")
	s:Step(1.6)
	s:Shot("and it giggles")
end
