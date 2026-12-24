-- A bell that hangs too high, and a pillow that blows. python tools/shot.py tasks/bell --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local task = "high_bell"
	local f = Film.new(s, { task = task, at = { 0, 40 }, size = 0, lights = 3 })
	f:Look({ 44, 26, 58 }, { 0, 16, 4 }, 54)
	s:Step(1)
	s:Shot("a bell, and everybody has overslept")
	f:Go(0, 21, math.pi)
	f:Eyes()
	s:Step(1)
	s:Shot("on the mat, as she sees it")
	local said, was = {}, 0
	local function shot(what: string)
		if not said[what] then
			said[what] = true
			s:Shot(what)
		end
	end
	for _ = 1, 600 do
		local view = f:View()
		if view.done then
			break
		end
		local hint = f.real.Tasks:Hint(s.player, task)
		if hint and hint.size ~= was then
			was = hint.size
			f:Size(hint.size)
			if hint.size > 0 then
				s:Step(0.2)
				shot("a puff")
			end
		end
		s:Step(0.1)
		if view.now.woke == 1 then
			shot("it rings, one is awake")
		end
	end
	f:Look({ 40, 24, 60 }, { 0, 16, 4 }, 54)
	s:Step(1)
	s:Shot("all awake")
end
