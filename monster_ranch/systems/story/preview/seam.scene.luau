-- The hole of the Plush Land, from the cat to the star. python tools/shot.py story/seam --strip 2 --size 960x540
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function(h, p)
		h:Section(p, "Story").seen.friend = true
	end)
	local C = require(s.game:GetService("ReplicatedStorage").Systems.Story.Config).PLUSH
	local Story, player = g.server:System("Story"), g.player
	local function tell(what: string, n: number)
		g.server.kernel.Net:Fire(player, "Story.Thread", { what = what, n = n })
	end
	local function turn(step: number, names: { string })
		for _, name in names do
			Story:Turn(player, "plush", step, name)
		end
		Story:Turn(player, "plush", step)
	end
	local cat = V(C.CAT.x, 60, C.CAT.z)
	g.look(cat + V(120, 60, 260), cat + V(50, 0, 0), 55, 2)
	g.shot("she has the ball")
	local tear = V(C.TEARS[1].x, 40, C.TEARS[1].z)
	g.look(tear + V(60, 60, 170), tear + V(0, 20, 0), 55, 0.5)
	tell("up", 1)
	g.look(tear + V(60, 60, 170), tear + V(0, 20, 0), 55, 0.8)
	g.shot("a paw")
	tell("catch", 1)
	g.look(tear + V(60, 60, 170), tear + V(0, 10, 0), 55, 2.4)
	g.shot("caught, and happy")
	turn(1, { "tear1", "tear2", "tear3", "needle", "seam1", "seam3", "seam5", "seam2" })
	tell("post", 4)
	local hole = V(C.HOLE.x, 24, C.HOLE.z)
	local from = hole + V(70, 150, 210)
	g.look(from, hole, 55, 2)
	g.shot("four of six stitches")
	turn(2, { "seam4", "seam6", "pull1" })
	g.look(from, hole, 55, 1.2)
	g.shot("a pull")
	turn(3, { "pull2" })
	g.look(from, hole, 55, 2.5)
	g.shot("shut")
end
