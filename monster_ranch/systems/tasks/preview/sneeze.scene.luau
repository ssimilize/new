-- Sneeze under Bolster's nose: the itch, the held breath, and what the size does.
-- python tools/shot.py tasks/sneeze --strip 4 --size 844x390
return function(s)
	local Film = require("../tests/Film")
	local Real = require("../tests/Real")
	local f =
		Film.new(s, { task = "bolster_nose", at = { -4, 26 }, size = 0, lights = 4, with = { "hills" } })
	local h, r, place = f.real.h, f.real, f.place
	s:Step(2)
	s:Shot("a feather under a nose, from the saddle")
	f:Look({ 74, 44, 92 }, { 0, 26, -26 }, 60)
	s:Step(0.4)
	s:Shot("asleep")
	local q = h:Join()
	Real.ready(h, q)
	local friend = Real.new(h, r.c, q, 4)
	friend:Body(q.UserId)
	local x, z = f.Fit.out(place, 24, 34)
	friend:Go(x, z)
	friend.Big:SetSize(q, friend.Mount:Lead(q), 2)
	local seen = 0
	for _ = 1, 150 do
		local now = f:Now()
		if now.at then
			break
		end
		if now.step > seen then
			seen = now.step
			s:Shot("breath " .. seen)
		end
		local hint = r.Tasks:Hint(s.player, "bolster_nose")
		r:Go(hint.x, hint.z)
		s:Step(0.2)
	end
	x, z = f.Fit.out(place, -9, 5)
	r:Go(x, z)
	s:Step(1.6)
	s:Shot("it holds its breath")
	for _ = 1, 20 do
		if f:Now().ends then
			break
		end
		s:Step(0.1)
	end
	s:Step(0.15)
	s:Shot("the sneeze")
	s:Step(0.5)
	f:Look({ 120, 80, 150 }, { -20, 40, 40 }, 65)
	s:Step(0.1)
	s:Shot("a kitten flies, a house stands")
	f:Eyes()
	s:Step(0.3)
	s:Shot("as I see it: a print far out")
end
