-- Three sweets on a pudding. python tools/shot.py tasks/pudding --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local task = "pudding_pond"
	local f = Film.new(s, { task = task, at = { 6, 74 }, size = 0, lights = 1 })
	f:Look({ 30, 34, 74 }, { 0, 0, 4 }, 52)
	s:Step(1)
	s:Shot("a pudding as wide as a pond, somebody waits")
	f:Go(4, 34, math.pi)
	f:Eyes()
	s:Step(0.8)
	s:Shot("over the rim as a kitten")
	local said = {}
	local function shot(what: string)
		if not said[what] then
			said[what] = true
			s:Shot(what)
		end
	end
	local was = 0
	for _ = 1, 400 do
		if f:View().done then
			break
		end
		local hint = f.real.Tasks:Hint(s.player, task)
		if hint then
			if hint.size == 0 and was == 1 and f:View().load > 0.2 then
				shot("a shove, and it cracks")
			end
			was = hint.size
			f:Size(hint.size)
			local me = f.real.h:System("Mount"):Where(s.player)
			local dx, dz = hint.x - me.x, hint.z - me.z
			if dx * dx + dz * dz > 0.5 then
				f.real:Go(hint.x, hint.z, math.atan2(-dx, -dz))
			end
		end
		s:Step(0.1)
		for _, sweet in f:Now().sweets do
			if sweet.out and f:View().shelf.Now() - sweet.out > 0.4 then
				shot("over the rim")
			end
		end
	end
	-- and once too long
	f:Look({ 26, 26, 70 }, { 0, 2, 20 }, 52)
	s:Step(1.5)
	s:Shot("all three")
end
