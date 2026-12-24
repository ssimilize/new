-- The hat thief. python tools/shot.py tasks/hat --strip 2 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "hat_den", at = { 10, 78 }, size = 0, lights = 1 })
	f:Look({ 14, 12, 40 }, { 0, 4, 0 }, 50)
	s:Step(2.3)
	s:Shot("a hat runs, a bald man after it")
	f:Go(2, 24)
	f:Eyes()
	s:Step(1.6)
	s:Shot("it is in there")
	f:Ask()
	s:Step(1.6)
	local task = "hat_den"
	for n = 1, 3 do
		local view = f:View()
		if not view.den then
			break
		end
		local hint = f.real.Tasks:Hint(s.player, task)
		f.real.Mount:Put(s.player, hint.x, -240, hint.z, "film", math.pi)
		s:Step(1.4)
		s:Shot("hat " .. n .. " does not fit")
		f:Slide(hint.key, hint.to)
		s:Step(1.7)
		s:Shot("this one does")
		s:Step(1.5)
	end
	f:Look({ 12, 12, 40 }, { -3, 6, 6 }, 50)
	s:Step(0.6)
	s:Shot("all hats fly out")
	s:Step(1.4)
	s:Shot("and one is his")
end
