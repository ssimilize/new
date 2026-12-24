-- The hearts of Toon Meadows on the back of the dog. python tools/shot.py story/hearts --strip 2 --size 960x540
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function(h, p)
		h:System("Story"):Sew(p, "toon", "hill")
	end)
	local server, player = g.server, g.player
	local Story = server:System("Story")
	g.look(V(-262, 74, 62), V(-213, 62, 29), 50, 1)
	g.shot("the first one from near")
	g.look(V(-290, 80, -40), V(-228, 62, -63), 50, 0.5)
	g.shot("one that is missing")
	for _, piece in { "champion1", "champion2", "champion3", "baron", "wrong1" } do
		Story:Sew(player, "toon", piece)
	end
	g.look(V(-40, 190, -520), V(0, 40, -60), 58, 3)
	g.shot("six from the north")
	for _, piece in { "wrong2", "wrong3", "game", "shape", "family1", "family2", "hole1", "hole2", "hole3" } do
		Story:Sew(player, "toon", piece)
	end
	g.look(V(-60, 330, 520), V(-10, 20, 20), 58, 3)
	g.shot("ten from the south")
	g.look(V(-60, 118, 300), V(-165, 96, 235), 55, 0.6)
	g.shot("the wreath")
end
