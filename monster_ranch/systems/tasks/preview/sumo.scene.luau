-- The match on the pancake. python tools/shot.py tasks/sumo --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local Plan = require(s.game:GetService("ReplicatedStorage").Systems.Tasks.Kinds.Sumo)
	local f = Film.new(s, { task = "big_pan", at = { 14, 62 }, size = 1, lights = 3 })
	s:Shot("a pan as wide as a pond, and somebody in it")
	f:Go(0, 20, math.pi)
	local seen: { [string]: boolean } = {}
	local said = {
		wind = "he leans back, the butter runs ahead",
		slide = "he shoots across",
		dizzy = "on the rim he rows with his arms",
		fall = "a nudge",
	}
	for _ = 1, 260 do
		if f:View().done then
			break
		end
		local hint = f.real.Tasks:Hint(f.real.p, "big_pan")
		if hint then
			f:Size(hint.size)
			local me = f.real.h:System("Mount"):Where(s.player)
			local dx, dz = hint.x - me.x, hint.z - me.z
			if dx * dx + dz * dz > 9 then
				f.real:Go(hint.x, hint.z, math.atan2(-dx, -dz))
			end
		end
		s:Step(0.1)
		local now = f:Now()
		local _, _, phase, share = Plan.at(now, f:View().shelf.Now())
		if said[phase] and not seen[phase] and share > 0.35 then
			seen[phase] = true
			s:Shot(said[phase])
		end
	end
	s:Step(1.4)
	s:Shot("best of three")
end
