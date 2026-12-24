-- Who lives in the mouse holes. python tools/shot.py tasks/insides --strip 3 --size 568x320 --limit 900
return function(s)
	local Film = require("../tests/Film")
	local L = 40
	for _, id in { "drain", "grass_hole", "posy_root", "lost_sock", "glass" } do
		local f = Film.new(s, { task = id, at = { 4, 20 }, size = 0, lights = 1 })
		local Mount = f.real.Mount
		f:Eyes()
		f:Ask()
		s:Step(1.2)
		local view = f:View()
		local function to(ahead, right)
			local at = view.base * Vector3.new(right or 0, 0, ahead)
			Mount:Put(s.player, at.X, -240, at.Z, "film", (view.place.turn or 0) + math.pi)
			s:Step(1.4)
		end
		s:Shot(id .. ": who lives here")
		to(22, 1)
		s:Shot(id .. ": the joke, and what is in the way")
		to(L - 8)
		s:Shot(id .. ": before the door")
	end
end
