-- The hat thief. python tools/shot.py tasks/hat --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local Plan = require(s.game:GetService("ReplicatedStorage").Systems.Tasks.Kinds.Hat)
	local task = "hat_den"
	local f = Film.new(s, { task = task, at = { 10, 100 }, size = 0, lights = 1 })
	f:Look({ 24, 20, 62 }, { 0, 3, 0 }, 50)
	s:Step(1.6)
	s:Shot("a hat runs, a bald man after it")
	f:Go(4, 58, math.pi)
	s:Step(0.6)
	f:Eyes()
	local said = {}
	local function shot(what: string)
		if not said[what] then
			said[what] = true
			s:Shot(what)
		end
	end
	for _ = 1, 400 do
		if f:View().done then
			break
		end
		local hint = f.real.Tasks:Hint(s.player, task)
		if hint then
			f:Size(hint.size)
			local me = f.real.h:System("Mount"):Where(s.player)
			local dx, dz = hint.x - me.x, hint.z - me.z
			if dx * dx + dz * dz > 1 then
				f.real:Go(hint.x, hint.z, math.atan2(-dx, -dz))
			end
		end
		s:Step(0.1)
		local now = f:Now()
		local lift = Plan.looks(now, f:View().shelf.Now())
		if now.bald and f:View().shelf.Now() - now.bald > 0.3 then
			shot("grown beside it: off flies hat " .. now.caught)
		elseif lift == 1 and hint and now.caught == 0 then
			shot("the brim goes up: stand still")
		end
	end
	f:Look({ 16, 16, 58 }, { -6, 6, 6 }, 50)
	s:Step(1)
	s:Shot("the last one")
	s:Step(1.6)
	s:Shot("all on one head")
end
