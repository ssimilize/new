-- Way 9: the shadow in the evening grass, an ear that sticks out, two that are one, and how it stands up.
--   python tools/shot.py odd/shadow --strip 2 --size 568x320
local Film = require("../tests/Film")

return function(s)
	local r = Film.new(s, { hour = 17.4 })
	local home = {}
	home.x, home.z = r:Meadow()
	r:Go(home.x, home.z)
	r:Ground(home.x, home.z)
	s:Step(1)
	r:Begin("shadow")
	local run = r.Odd:Now(r.p, "shadow")
	r:Ground(run.x, run.z)
	local names = { "odd/shade_eyes", "odd/feet" }
	for n = 1, 6 do
		table.insert(names, "odd/shade" .. n)
	end
	r:Go(run.x - 16, run.z + 26, 0)
	r:Baked(names)
	s:Step(1)
	s:Shot("nobody stands there")
	local function look()
		local tall = ({ 4, 10, 27 })[run.sizes[run.step] + 1]
		local x, z = run.x + run.side * tall * 0.8, run.z
		local ground = r.Land:Height(x, z)
		r:Look(
			Vector3.new(x - tall * 0.2, ground + tall * 1.9 + 3, z + tall * 2 + 4),
			Vector3.new(x, ground, z)
		)
	end
	look()
	s:Step(0.5)
	s:Shot("from above")
	r:Go(run.x - run.side, run.z, 0)
	r:Tap(0)
	s:Step(1.5)
	s:Shot("an ear sticks out")
	r:Eyes()
	for step = 1, 3 do
		r:Go(run.x - run.side, run.z, 0)
		r:Tap(run.sizes[step])
		s:Step(2)
		if step == 1 then
			look()
			s:Shot("two are one")
			r:Eyes()
		end
		s:Step(1.6)
	end
	s:Step(0.5)
	s:Shot("it stands up")
	s:Step(0.7)
	s:Shot("and shakes itself")
	s:Step(1)
	s:Shot("mine")
end
