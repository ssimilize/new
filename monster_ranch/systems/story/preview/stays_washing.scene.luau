-- The Washing Street before, on the way, and what stays there, from the eyes of who rides. python tools/shot.py story/stays_washing --strip 3 --size 568x320
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function(h, p)
		h:Section(p, "Story").seen.friend = true
	end)
	local Config = require(s.game:GetService("ReplicatedStorage").Systems.Story.Config)
	local W, row = Config.WASHING, Config.SWINGS.toon
	local Story, player = g.server:System("Story"), g.player
	local mine = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems
	local Swing = require(mine.Story.Swing)
	local swing
	local step = Swing.Step
	function Swing.Step(self, ...)
		if self.look.land == "toon" then
			swing = self
		end
		return step(self, ...)
	end
	local pet = s.Core.Critters.New({ line = "budling", form = 1, size = 11, stuff = "ink", still = true })
	local function rides(at: Vector3, to: Vector3, seconds: number, up: number?, back: number?)
		local way = V(to.X - at.X, 0, to.Z - at.Z).Unit
		pet:Place(CFrame.lookAlong(at, way))
		g.look(at - way * (back or 26) + V(0, up or 15, 0), at + way * 30 + V(0, 8, 0), 62, seconds)
	end
	local floor = g.floor.Height(W.x, W.z)
	local street = V(W.x, floor, W.z)
	local far = V(street.X + 150, g.floor.Height(street.X + 150, street.Z + 130), street.Z + 130)
	pet:Place(CFrame.lookAlong(far, (street - far).Unit))
	g.look(far + V(24, 12, 22), street + V(0, 62, 0), 70, 2)
	g.shot("a street below the largest pants of the world")
	rides(street + V(24, 0, 16), street + V(-22, 0, -30), 3, 20, 20)
	g.shot("evening at noon, and heads that hang")
	Story:Turn(player, "toon", 4)
	Story:Turn(player, "toon", 5)
	rides(street + V(24, 0, 16), street + V(-22, 0, -30), 1.7, 13, 24)
	g.shot("the sun is back, one lifts her head")
	rides(street + V(24, 0, 16), street + V(-22, 0, -30), 3, 13, 24)
	g.shot("and another, and another")
	rides(V(row.x + 26, floor, row.z + 40), V(row.x, floor, row.z), 1, 13, 24)
	g.shot("a rope hangs where the pants were")
	swing.rope:Set(-58, -76, 16, 0, 0, 0)
	for _ = 1, 3 do
		s:Step(1 / 60, 1 / 60)
	end
	local foot = swing.top + V(swing.rope.x, swing.rope.y, swing.rope.z)
	pet:Place(CFrame.lookAlong(foot - V(0, 9, 0), V(1, 0, -0.3).Unit))
	g.look(foot + V(-34, 12, 16), foot + V(24, -10, -8), 66, 0)
	g.shot("high over the street")
end
