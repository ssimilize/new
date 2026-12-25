-- The biggest underpants of the world over the Washing Street. python tools/shot.py story/washing --strip 3 --size 960x540
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function() end)
	local server, player = g.server, g.player
	local Story = server:System("Story")
	-- So many studs over the ground, wherever the land lies by now.
	local function over(x: number, up: number, z: number): Vector3
		return V(x, g.floor.Height(x, z) + up, z)
	end
	g.look(V(-150, 70, -170), V(-330, 60, -300), 55, 1.5)
	g.shot("from the road")
	g.look(over(-290, 6, -249), over(-301, 2, -263), 52, 0.8)
	g.shot("the mole on the rope")
	g.look(over(-326, 17, -297), over(-358, 13, -325), 50, 0.6)
	g.shot("the snail with a peg for a hat")
	-- Below the cloth: evening at noon, and heads that hang.
	g.look(over(-326, 4, -282), over(-352, 13, -262), 62, 2.5)
	g.shot("evening at noon below it")
	for _, id in { "mole", "snail", "rope" } do
		Story:Turn(player, "toon", 0, id)
	end
	g.look(V(-235, 22, -240), V(-330, 62, -300), 62, 1.6)
	g.shot("one rope left")
	g.look(over(-342, 4, -290), over(-372, 14, -290), 66, 2)
	Story:Turn(player, "toon", 4, "wind")
	g.look(over(-342, 4, -290), over(-372, 14, -290), 66, 2.4)
	g.shot("one after the other they lift their heads")
	g.look(over(-342, 4.5, -287), over(-356, 13, -267), 66, 3) -- on the road, not over its inked edge
	g.shot("the day is back")
	g.look(V(-150, 70, -170), V(-330, 90, -300), 55, 4)
	g.shot("like a balloon")
	server:System("Big"):Grant(player, "friend")
	g.look(V(210, 60, -230), V(115, 40, -350), 55, 0.5)
	Story:Turn(player, "toon", 5)
	g.look(V(230, 50, -190), V(115, 60, -350), 60, 2.4)
	g.shot("the mill is whole")
end
