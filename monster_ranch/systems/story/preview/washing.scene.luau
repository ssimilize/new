-- The biggest underpants of the world over the Washing Street. python tools/shot.py story/washing --strip 2 --size 960x540
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function() end)
	local server, player = g.server, g.player
	local Story = server:System("Story")
	g.look(V(-150, 70, -170), V(-330, 60, -300), 55, 1.5)
	g.shot("from the road")
	g.look(V(-296, 15, -238), V(-302, 9, -264), 55, 0.8)
	g.shot("the mole on the rope")
	g.look(V(-343, 14, -303), V(-358, 10, -325), 50, 0.6)
	g.shot("the snail with a peg for a hat")
	for _, id in { "mole", "snail", "rope" } do
		Story:Turn(player, "toon", 0, id)
	end
	g.look(V(-235, 22, -240), V(-330, 62, -300), 62, 1.6)
	g.shot("one rope left")
	Story:Turn(player, "toon", 4, "wind")
	g.look(V(-150, 70, -170), V(-330, 90, -300), 55, 4)
	g.shot("like a balloon")
	server:System("Big"):Grant(player, "friend")
	g.look(V(210, 60, -230), V(115, 40, -350), 55, 0.5)
	Story:Turn(player, "toon", 5)
	g.look(V(230, 50, -190), V(115, 60, -350), 60, 2.4)
	g.shot("the mill is whole")
end
