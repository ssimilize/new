-- Way 14: five lamps where four were put up; the ground shakes, one holds on; from near; and what it was.
--   python tools/shot.py odd/lamp --strip 2 --size 568x320
local Film = require("../tests/Film")

return function(s)
	local r = Film.new(s, { hour = 10, more = { "home" } })
	local x, z = r:Ranch()
	r:Ground(x, z)
	r:Go(x, z + 6, 0)
	r:Tap(1)
	s:Step(2)
	r:Begin("extraLamp")
	local lamp = r.Odd:Now(r.p, "extraLamp")
	r:Baked({ "odd/hands", "odd/peep" })
	s:Step(2)
	local ground = r.Land:Height(x, z)
	-- From within the yard: whatever stands around it is behind the eye.
	local from, at = Vector3.new(x + 4, ground + 47, z + 28), Vector3.new(x, ground + 2, z - 3)
	r:Look(from, at)
	s:Step(0.5)
	s:Shot("five lamps")
	r:Tap(2)
	s:Step(0.35)
	s:Shot("the ground shakes")
	if Film.short then
		return
	end
	s:Step(0.7)
	local lx, lz = r.h:System("Home"):Spot(r.p, lamp.x, lamp.z)
	r:Look(Vector3.new(lx + 9, ground + 7, lz + 15), Vector3.new(lx, ground + 4, lz))
	s:Step(0.6)
	s:Shot("one holds on")
	r:Eyes()
	r:Tap(1)
	r:Go(lx + 5, lz + 8, 0)
	s:Step(0.6)
	s:Shot("tap it")
	r:Offer()
	s:Step(0.7)
	s:Shot("it lets go")
	s:Step(1.2)
	s:Shot("a lamp no more")
end
