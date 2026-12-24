-- The footprint of Foil Fair: somebody has itself measured. python tools/shot.py story/tub --strip 2 --size 960x540
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function(h, p)
		h:Section(p, "Story").seen.friend = true
		for _, row in require(s.game:GetService("ReplicatedStorage").Content.Hearts).List do
			h:System("Story"):Sew(p, "foil", row.id)
		end
	end, true)
	local C = require(s.game:GetService("ReplicatedStorage").Systems.Story.Config).PRINTS.foil
	local at = V(C.heel.x, 54, C.heel.z)
	local from, to = at + V(-40, 34, 170), at + V(6, 48, 0)
	g.look(at + V(-14, 16, 62), at + V(0, 14, 0), 60, 3)
	g.shot("a frame without a door")
	g.print("foil"):Play()
	g.look(from, to, 55, 2.4)
	g.shot("full to the top")
	g.look(from, to, 55, 3)
	g.shot("it gives its lights away")
	g.look(from, to, 55, 4)
	g.shot("somebody to look up at")
	g.look(from, to, 55, 1.7)
	g.shot("as small as a house, and proud")
end
