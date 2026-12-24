-- Whale Bay before, on the way, and for ever after, from the eyes of who rides there. python tools/shot.py story/stays_bay --strip 3 --size 568x320
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function(h, p)
		h:Section(p, "Story").seen.friend = true
	end)
	local shared = s.game:GetService("ReplicatedStorage").Systems.Story
	local C, Belly = require(shared.Config).JELLY, require(shared.Belly)
	local Story, Big, player = g.server:System("Story"), g.server:System("Big"), g.player
	local mine = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems
	local Whale = require(mine.Story.Whale)
	local whale
	local step = Whale.Step
	function Whale.Step(self, ...)
		whale = self
		return step(self, ...)
	end
	local pet = s.Core.Critters.New({ line = "budling", form = 1, size = 11, stuff = "ink", still = true })
	-- She stands here and looks there; the eye is behind her, as in the game.
	local function rides(at: Vector3, to: Vector3, seconds: number, up: number?, back: number?)
		local way = V(to.X - at.X, 0, to.Z - at.Z).Unit
		pet:Place(CFrame.lookAlong(at, way))
		g.look(at - way * (back or 26) + V(0, up or 15, 0), at + way * 30 + V(0, 8, 0), 62, seconds)
	end
	local bay = V(C.BAY.x, 0, C.BAY.z)
	local tub, hole = V(C.TUB.x, 0, C.TUB.z), V(C.HOLE.x, 0, C.HOLE.z)
	-- before
	rides(bay + V(-60, C.BAY.up, -205), bay + V(-10, 0, 30), 2, 30, 40)
	g.shot("from the road: a bay without its sea")
	rides(tub + V(-30, 6, -26), tub + V(6, 0, 4), 1, 16, 22)
	g.shot("a sea in a tub")
	rides(hole + V(-34, C.BAY.up, -14), hole + V(60, 0, 50), 1)
	g.shot("the hole, shells, the shoes of a thief")
	-- on the way
	Story:Turn(player, "jelly", 0, "hat")
	Big:SetSize(player, "s_duck", 1)
	Story:Turn(player, "jelly", 0, "plug")
	Big:SetSize(player, "s_plug", 2)
	Story:Turn(player, "jelly", 0, "tub")
	Story:Turn(player, "jelly", 1)
	rides(bay + V(-120, 6, -110), bay + V(0, 0, 40), 1.1, 24, 34)
	g.shot("it comes back")
	rides(bay + V(-120, 6, -110), bay + V(0, 0, 40), 2.2, 24, 34)
	g.shot("out she leaps")
	rides(bay + V(-120, 6, -110), bay + V(0, 0, 40), 4, 24, 34)
	g.shot("a sea, and a boat on it")
	-- for ever
	local function there(z: number, y: number): Vector3
		return (Belly.at(s.kernel:Now(), bay) * CFrame.new(0, y, z)).Position
	end
	rides(there(175, -24), there(0, -24), 0.1, 17, 30)
	g.shot("into her mouth")
	for n = 1, 7 do
		whale.lit[n] = true
	end
	whale.away = 0
	rides(there(6, -23), there(-90, -23), 0.1, 14, 26)
	g.shot("past twelve ribs")
	for n = 8, 12 do
		whale.lit[n] = true
	end
	for _ = 1, 20 do
		whale.away = 0
		s:Step(1 / 30, 1 / 30)
	end
	whale.away = 0
	rides(there(-150, 10), there(-20, 0), 0.1, 14, 60)
	g.shot("and out at the back")
end
