-- The small weather this sunrise has laid over one place: from half a land away, from its rim, from below.
-- python tools/shot.py tasks/dyed --strip 3 --size 844x390
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "snore_meadow", at = { 0, 40 }, size = 1, lights = 4 })
	local one
	for _, row in f.real.Tasks:Dyed() do
		one = if row.land == "toon" then row else one
	end
	f:At(one.id, 40, 210, 1)
	s:Step(8)
	s:Shot(one.coat .. " over " .. one.id .. ", from far away")
	f:Go(10, 70)
	s:Step(3)
	s:Shot("at its rim")
	f:Go(4, 22)
	s:Step(3)
	s:Shot("below it: the sky of that weather")
	f:Look({ 90, 60, 120 }, { 0, 22, 0 }, 60)
	s:Step(0.4)
	s:Shot("from beside it")
end
