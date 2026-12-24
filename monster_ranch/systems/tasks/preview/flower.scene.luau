-- python tools/shot.py tasks/flower --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local task = "flower_door"
	local f = Film.new(s, { task = task, at = { 0, 44 }, size = 0, lights = 3 })
	f:Look({ 34, 26, 44 }, { 0, 4, 2 }, 56)
	s:Step(1.2)
	s:Shot("what one sees who comes by")
	f:Go(0, 34, math.pi)
	local was, clock, shots = 0, 0, 0
	for _ = 1, 700 do
		if f:View().done then
			break
		end
		local hint = f.real.Tasks:Hint(s.player, task)
		if hint then
			local at = f.frame:PointToObjectSpace(Vector3.new(hint.x, 0, hint.z))
			f:Go(at.X, at.Z, math.pi)
			if hint.size ~= was then
				was = hint.size
				f:Size(hint.size)
			end
		end
		s:Step(0.1)
		clock += 0.1
		if clock > 2.6 and shots < 6 then
			clock, shots = 0, shots + 1
			s:Shot("play " .. shots)
		end
	end
	s:Step(1)
	s:Shot("done")
end
