-- Way 16: somebody in my clothes with a tail, a beat late; tangled, over, and who it was.
--   python tools/shot.py odd/copy --strip 2 --size 568x320 --limit 1500
local Film = require("../tests/Film")

return function(s)
	local r = Film.new(s, { hour = 11 })
	local x0, z0 = r:Meadow()
	r:Go(x0, z0)
	r:Ground(x0, z0)
	s:Step(1)
	r:Begin("extraPlayer")
	local run = r.Odd:Now(r.p, "extraPlayer")
	r:Go(run.x + 4, run.z + 24, 0)
	r:Baked({ "odd/tail" })
	s:Step(2)
	s:Shot("somebody in my clothes")
	local ground = r.Land:Height(run.x, run.z)
	r:Look(Vector3.new(run.x + 17, ground + 9, run.z + 3), Vector3.new(run.x, ground + 6, run.z), 45)
	s:Step(1)
	s:Shot("with a tail")
	-- From the side: she on the one hand, it on the other.
	r:Go(run.x, run.z + 40, 0)
	r:Look(Vector3.new(run.x + 74, ground + 26, run.z + 20), Vector3.new(run.x, ground + 12, run.z + 20), 55)
	r:Tap(2)
	s:Step(0.9)
	s:Shot("I pop, and it does not yet")
	s:Step(2)
	for _, size in { 0, 1, 2 } do
		r:Tap(size)
		s:Step(0.45)
	end
	s:Step(0.5)
	s:Shot("tangled")
	-- She turns round, so that both faces are in the picture.
	local here = r.Mount:Where(r.p)
	r:Go(here.x, here.z, math.pi)
	r:Look(
		Vector3.new(here.x + 8, ground + 24, here.z + 74),
		Vector3.new(here.x + 6, ground + 13, here.z),
		50
	)
	s:Step(1.4)
	s:Shot("who it was")
end
