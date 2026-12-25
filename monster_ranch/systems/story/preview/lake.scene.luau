-- The first footprint: the lake as smooth as glass, and somebody in it. python tools/shot.py story/lake --strip 2 --size 960x540
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function(h, p)
		h:System("Story"):AddHeart(p, "toon", 96, "test")
	end)
	local server, player = g.server, g.player
	local rider = CFrame.new(0, 3, 12) * CFrame.Angles(0, 0, 0)
	s:Avatar(rider)
	g.look(V(0, 150, 290), V(0, 0, 20), 55, 1)
	g.shot("smooth as glass")
	g.look(V(0, 26, 60), V(0, 0, -6), 62, 0.3)
	g.stage.at[player] = { x = 0, y = 0, z = 10, land = "toon" }
	for _ = 1, 40 do -- the server looks every two seconds whether somebody stands in it
		if server:Section(player, "Story").prints.toon then
			break
		end
		g.look(V(0, 26, 60), V(0, 0, -6), 62, 0.1)
	end
	g.look(V(0, 26, 60), V(0, 0, -6), 62, 1.9)
	g.shot("somebody")
	g.look(V(0, 26, 60), V(0, 0, -6), 62, 2.2)
	g.shot("it has seen what sits there")
	g.look(V(0, 150, 290), V(0, 0, 20), 55, 5)
	g.shot("the toes ring")
	g.look(V(26, 24, 74), V(-4, 2, 0), 55, 1.5)
	g.shot("the ducks have seen it too")
end
