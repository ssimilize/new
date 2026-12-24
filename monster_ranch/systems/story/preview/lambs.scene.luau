-- The sheep like snowflakes in the Fluff Field. python tools/shot.py story/lambs --strip 2 --size 960x540
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function(h, p)
		h:Section(p, "Story").seen.friend = true
	end, true)
	local server, player = g.server, g.player
	local C = require(s.game:GetService("ReplicatedStorage").Systems.Story.Config).FLUFF
	local Story = server:System("Story")
	local function near(id: string, from: Vector3, up: number, fov: number, seconds: number)
		local at = C.PLACES[id]
		local y = g.floor.Floor(at.x, at.z)
		local to = V(at.x, y + up, at.z)
		g.look(to + from, to, fov, seconds)
	end
	near("back", V(60, 60, 90), 60, 55, 4)
	g.shot("three in the fur")
	near("bag", V(50, 40, 50), 60, 50, 1)
	g.shot("somebody sleeps on the bag")
	for spot in C.SPOTS do
		Story:Turn(player, "fluff", 0, spot)
	end
	Story:Turn(player, "fluff", 2)
	near("bag", V(50, 40, 50), 60, 50, 2)
	g.shot("he has rolled over")
	near("pen", V(30, 22, 46), 2, 55, 1)
	g.shot("twelve in the pen")
	Story:Turn(player, "fluff", 4)
	near("fence", V(-20, 30, 85), 12, 60, 4.5)
	g.shot("over the fence")
	near("fence", V(-20, 30, 85), 12, 60, 6)
	g.shot("everybody sleeps")
end
