-- The footprint in the Plush Land: hide-and-seek under a quilt. python tools/shot.py story/pool --strip 2 --size 960x540
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function(h, p)
		h:Section(p, "Story").seen.friend = true
		for _, row in require(s.game:GetService("ReplicatedStorage").Content.Hearts).List do
			h:System("Story"):Sew(p, "plush", row.id)
		end
	end)
	local C = require(s.game:GetService("ReplicatedStorage").Systems.Story.Config).PRINTS.plush
	local at = V(C.heel.x, 26, C.heel.z)
	local from, to = at + V(70, 34, 150), at + V(0, 40, 0)
	g.look(from, to, 58, 3)
	g.shot("a pool with three cords")
	g.print("plush"):Play()
	g.look(from, to, 58, 2.9)
	g.shot("somebody hides")
	g.look(from, to, 58, 0.55)
	g.shot("nobody there")
	g.look(from, to, 58, 6.4)
	g.shot("smaller, to hide better")
	g.look(from, to, 58, 5.6)
	g.shot("a flat quilt")
end
