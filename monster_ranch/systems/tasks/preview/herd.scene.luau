-- The herd crossing. python tools/shot.py tasks/herd --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "goose_crossing", at = { 0, 60 }, size = 1, lights = 3, sight = 200 })
	-- Among them walks somebody who will be my friend.
	local h, p = f.real.h, s.player
	h:Session(p, "Tasks").ways = {
		herd = { line = "mossbun", stuff = "ink", land = "toon", tries = 0 },
	}
	h.kernel.State:Dirty(p, { "session", "Tasks" })
	s:Step(1)
	s:Shot("a crowd on a meadow")
	local plan = f:View().plan
	f:Size(plan.size + 1)
	s:Step(1.5)
	local function lead(times)
		for _ = 1, times do
			local hint = f.real.Tasks:Hint(s.player, "goose_crossing")
			f.real:Go(hint.x, hint.z, math.atan2(hint.x - f:Now().x, hint.z - f:Now().z))
			s:Step(0.4)
		end
	end
	lead(6)
	s:Shot("they come along")
	for _ = 1, 160 do
		if f:View().done then
			break
		end
		lead(1)
	end
	s:Step(0.8)
	s:Shot("home")
	s:Step(4)
	local wait = h:Session(p, "Tasks").ways.herd.wait
	f.real:Go(wait.x + 5, wait.z, math.atan2(-1, 0))
	s:Step(2)
	s:Shot("one is none of them, and turns round")
	f:Size(plan.size)
	s:Step(3)
	s:Shot("we are the same size")
end
