-- The mouse hole: the entrance, and every room from the eyes of a kitten. python tools/shot.py tasks/hole --strip 3 --size 568x320
return function(s)
	local Film = require("../tests/Film")
	local f = Film.new(s, { task = "under_the_dog", at = { 5, 16 }, turn = 2.8, size = 0, lights = 1 })
	s:Shot("a light in a small round hole")
	f:Look({ -14, 9, 24 }, { 0, 3, 0 }, 50)
	s:Shot("from outside")
	f:Eyes()
	f:Ask()
	s:Step(1.6)
	s:Shot("below")
	local view = f:View()
	local Tasks, Mount = f.real.Tasks, f.real.Mount
	local room = 0
	for _ = 1, 30 do
		if not view.rooms then
			break
		end
		local hint = Tasks:Hint(s.player, "under_the_dog")
		if hint.x then
			Mount:Put(s.player, hint.x, -240, hint.z, "film", math.pi)
		end
		s:Step(1.2)
		if hint.key and room < 3 then
			room += 1
			s:Shot("what is in the way " .. view.rooms[room].kind)
		end
		if hint.key then
			f:Slide(hint.key, hint.to)
			s:Step(0.9)
			s:Shot("it gives way")
		end
	end
	s:Step(0.7)
	s:Shot("daylight")
end
