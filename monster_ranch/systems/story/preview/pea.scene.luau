-- The footprint of the Fluff Clouds: a pea below eight cushions. python tools/shot.py story/pea --strip 2 --size 960x540
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function(h, p)
		h:Section(p, "Story").seen.friend = true
		for _, row in require(s.game:GetService("ReplicatedStorage").Content.Hearts).List do
			h:System("Story"):Sew(p, "fluff", row.id)
		end
	end, true)
	local C = require(s.game:GetService("ReplicatedStorage").Systems.Story.Config).PRINTS.fluff
	local at, pile = V(C.heel.x, 22, C.heel.z), V(C.stands[1].x, 22, C.stands[1].z)
	local show = g.print("fluff")
	g.look(at + V(-110, 74, 130), pile + V(0, 62, 0), 60, 2)
	g.shot("the pile")
	g.down("fluff", 1, 2)
	g.look(at + V(-12, 11, 15), at, 50, 1)
	g.shot("what pricks")
	show:Play()
	local from, to = at + V(-130, 46, 160), pile + V(0, 96, 0)
	g.look(from, to, 66, 2.4)
	g.shot("it sits up")
	g.look(from, to, 66, 2.2)
	g.shot("psst")
	g.look(from, to, 66, 1.5)
	g.shot("a light stays")
	g.look(from, to + V(60, 0, 0), 66, 2.4)
	g.shot("on tiptoe")
end
