-- The footprint of the Painted Forest: 24 plates, and one is none. python tools/shot.py story/plate --strip 2 --size 960x540
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function(h, p)
		h:Section(p, "Story").seen.friend = true
		for _, row in require(s.game:GetService("ReplicatedStorage").Content.Hearts).List do
			h:System("Story"):Sew(p, "painted", row.id)
		end
	end, true)
	local C = require(s.game:GetService("ReplicatedStorage").Systems.Story.Config).PRINTS.painted
	local at = V(C.heel.x, 17, C.heel.z)
	local show = g.print("painted")
	g.look(at + V(8, 34, 44), at + V(-6, 0, -4), 60, 2)
	g.shot("24 plates")
	g.down("painted", 1, 2)
	g.look(at + V(8, 34, 44), at + V(-6, 0, -4), 60, 1)
	g.shot("one stays white")
	show:Play()
	local from, to = at + V(6, 16, 46), at + V(0, 62, -120)
	g.look(from, to, 66, 3.2)
	g.shot("a pencil begins")
	g.look(from, to, 66, 3.4)
	g.shot("somebody enormous")
	g.look(from, to, 66, 2.2)
	g.shot("rubbed out")
	g.look(from, to, 66, 2.2)
	g.shot("a paw stays")
end
