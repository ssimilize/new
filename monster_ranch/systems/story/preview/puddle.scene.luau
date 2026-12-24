-- The footprint of Clay Canyon: somebody looks at itself. python tools/shot.py story/puddle --strip 2 --size 960x540
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function(h, p)
		h:Section(p, "Story").seen.friend = true
		for _, row in require(s.game:GetService("ReplicatedStorage").Content.Hearts).List do
			h:System("Story"):Sew(p, "clay", row.id)
		end
	end, true)
	local C = require(s.game:GetService("ReplicatedStorage").Systems.Story.Config).PRINTS.clay
	local at = V(C.heel.x, 8, C.heel.z)
	local from, to = at + V(66, 34, 24), at + V(0, 16, 0)
	g.look(at + V(44, 30, 16), at, 60, 3)
	g.shot("somebody has knelt here")
	g.print("clay"):Play()
	g.look(from, to, 58, 2)
	g.shot("does anybody watch")
	g.look(from, to, 58, 4.4)
	g.shot("all of itself")
	g.look(from, to, 58, 1.6)
	g.shot("and it likes that")
	g.look(from, to, 58, 2.6)
	g.shot("plip")
end
