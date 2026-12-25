-- Wet run: the chicks, wet from the bath, a drink for the first, the house. python tools/shot.py tasks/wetrun --strip 4 --size 844x390
return function(s)
	local Film = require("../tests/Film")
	local Plan = require(s.game:GetService("ReplicatedStorage").Systems.Tasks.Kinds.WetRun)
	local f = Film.new(s, { task = "ink_run", at = { 6, 34 }, size = 1, lights = 4 })
	local r = f.real
	s:Step(1.5)
	s:Shot("a thirsty chick, from the saddle")
	local x, z = Plan.bath(f.place)
	r:Go(x, z)
	s:Step(1)
	s:Shot("in the bath: five drops")
	for n, chick in f:Now().chicks do
		r:Size(if chick.size == 1 then 0 else 1)
		s:Step(0.4)
		r:Go(chick.x + 5, chick.z + 7)
		s:Step(0.7)
		if n == 1 then
			s:Shot("wet, beside the first")
		end
		r:Size(chick.size)
		s:Step(0.35)
		s:Shot("it drinks: size " .. chick.size)
		s:Step(0.4)
	end
	s:Step(0.5)
	s:Shot("all have drunk")
end
