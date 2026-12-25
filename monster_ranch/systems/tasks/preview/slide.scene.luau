-- The six holes joined: the pictures over one, down the chute, out at another. python tools/shot.py tasks/slide --strip 4 --size 568x320 --limit 900
return function(s)
	local Film = require("../tests/Film")
	for _, row in { { "drain", "posy_root" }, { "lost_sock", "hem_hole" }, { "glass", "wobble_hole" } } do
		local f = Film.new(s, { task = row[1], at = { 4, 20 }, size = 0, lights = 1 })
		local h, land = f.real.h, f.real.Tasks:Place(row[1]).land
		h:System("Story"):AddHeart(s.player, land, 120, "test") -- a full patch, then the silver one
		h:System("Story"):Sew(s.player, land, "run")
		s:Step(2)
		s:Shot("the others float over it")
		h:Call(s.player, "Tasks.Slide", { from = row[1], to = row[2] })
		s:Step(0.7)
		s:Shot("down")
		s:Step(0.7)
		s:Shot("faster")
		s:Step(1.2)
		s:Shot("out")
	end
end
