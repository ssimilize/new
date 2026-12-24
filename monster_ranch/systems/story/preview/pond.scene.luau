-- The second footprint: the pond in Jelly Lagoon gets up and dances. python tools/shot.py story/pond --strip 2 --size 960x540
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function(h, p)
		h:Section(p, "Story").seen.friend = true
		for _, row in require(s.game:GetService("ReplicatedStorage").Content.Hearts).List do
			h:System("Story"):Sew(p, "jelly", row.id)
		end
	end)
	local server, player = g.server, g.player
	local C = require(s.game:GetService("ReplicatedStorage").Systems.Story.Config).PRINTS.jelly
	local at = V(C.heel.x, 10, C.heel.z)
	g.look(at + V(30, 75, 120), at + V(0, 0, 10), 55, 3)
	g.shot("a pond with five toes")
	-- She treads on small, middle, large, each time as large as the toe wants.
	local Big, key = server:System("Big"), "m_" .. player.UserId .. "_1"
	Big:RegisterKind("m", {
		Look = function()
			return { natural = 0, cap = 3, owner = player.UserId, purse = "hand", may = true }
		end,
	})
	Big:Grant(player, "friend")
	for _, stand in C.stands do
		Big:SetSize(player, key, stand.size)
		g.stage.at[player] = { x = stand.x, y = 12, z = stand.z, land = "jelly" }
		g.look(at + V(60, 40, 260), at + V(0, 80, 0), 60, 0.8)
	end
	g.look(at + V(60, 40, 260), at + V(0, 80, 0), 60, 2.6)
	g.shot("it gets up")
	g.look(at + V(60, 40, 260), at + V(0, 70, 0), 60, 4.4)
	g.shot("and gives a light away")
	g.look(at + V(60, 40, 260), at + V(0, 40, 0), 60, 3.6)
	g.shot("smaller, and glad")
end
