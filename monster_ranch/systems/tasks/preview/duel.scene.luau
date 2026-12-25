-- Two players on the pancake. python tools/shot.py tasks/duel --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local Real = require("../tests/Real")
	local f = Film.new(s, { task = "big_pan", at = { -14, 0 }, size = 1, lights = 4 })
	local h, r, place = f.real.h, f.real, f.place
	local q = h:Join()
	Real.ready(h, q)
	local friend = Real.new(h, r.c, q, 4)
	friend:Body(q.UserId)
	friend:Go(place.x + 14, place.z, -math.pi / 2)
	s:Step(3)
	s:Shot("two on the pancake: he steps aside")
	f:Look({ 30, 34, 62 }, { 0, 4, 0 }, 55)
	s:Step(2.6)
	s:Shot("from beside the pan")
	r.Big:SetSize(s.player, r.Mount:Lead(s.player), 2)
	s:Step(0.6)
	for n = 0, 12 do
		if f:Now().duel and f:Now().duel.hit then
			break
		end
		r:Go(place.x - 14 + n * 3, place.z, -math.pi / 2)
		s:Step(0.2)
	end
	s:Shot("a push")
	s:Step(0.3)
	s:Shot("she flies")
	friend:Go(place.x + 58, place.z)
	s:Step(1)
	s:Shot("a berry over the head")
	f:Eyes()
	s:Step(0.4)
	s:Shot("as I see it")
end
