-- The lion of the Painted Forest while he is being painted. python tools/shot.py story/lion --strip 2 --size 960x540
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function(h, p)
		h:Section(p, "Story").seen.friend = true
	end, true)
	local C = require(s.game:GetService("ReplicatedStorage").Systems.Story.Config).PAINTED
	local Story, player = g.server:System("Story"), g.player
	local at = V(C.LION.x, 100, C.LION.z)
	local function paint(down)
		g.server.kernel.Net:Fire(player, "Story.Paint", { wet = 80, down = down })
	end
	local from = at + V(-250, 40, 90)
	g.look(from, at, 50, 2)
	g.shot("a pencil drawing")
	g.look(from, at, 50, 0.2)
	paint({ ["1"] = true, ["2"] = true, ["3"] = true, ["4"] = true, ["5"] = true })
	g.look(from, at, 50, 0.9)
	g.shot("a line as wide as a house")
	Story:Turn(player, "painted", 0, "mane")
	for n = 1, 4 do
		Story:Turn(player, "painted", 0, "line" .. n)
	end
	g.look(from, at, 50, 1)
	g.shot("whiskers for a horse")
	for _, name in { "line5", "line6", "eye1" } do
		Story:Turn(player, "painted", 0, name)
	end
	g.look(at + V(-170, 0, 40), at, 45, 1)
	g.shot("one eye")
	Story:Turn(player, "painted", 1, "eye2")
	g.look(from, at + V(0, -20, 0), 50, 4)
	g.shot("eight lights")
	Story:Turn(player, "painted", 2)
	g.look(at + V(-260, 90, 190), at + V(50, 0, -10), 60, 2.1)
	g.shot("a brush is a brush")
	g.look(from, at, 50, 3)
	g.shot("autumn")
end
