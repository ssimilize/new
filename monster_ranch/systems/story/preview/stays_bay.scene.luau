-- Whale Bay before, on the way, and for ever after, from the eyes of who rides there. python tools/shot.py story/stays_bay --strip 3 --size 568x320
return function(s)
	local V = Vector3.new
	local g = require("../tests/Ground")(s, function(h, p)
		h:Section(p, "Story").seen.friend = true
	end)
	local shared = s.game:GetService("ReplicatedStorage").Systems.Story
	local C, Belly = require(shared.Config).JELLY, require(shared.Belly)
	-- While a picture is baked the clock runs on: she would swim out of it. Here her mouth is at the bank.
	local at, NOW = Belly.at, 0.75 * math.pi / Belly.FAST
	function Belly.at(_, middle)
		return at(NOW, middle)
	end
	function Belly.round()
		return 0.75 * math.pi
	end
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
	local function bank(x: number, z: number): Vector3 -- from the middle of the bay
		return V(bay.X + x, g.floor.Height(bay.X + x, bay.Z + z), bay.Z + z)
	end
	-- before
	rides(bank(95, -165), bay + V(-70, 0, -20), 2, 20, 34)
	g.shot("from the road: a bay without its sea")
	rides(bank(-114, -128), tub, 1, 13, 24)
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
	rides(bank(75, -128), bay + V(-30, 0, 20), 1.1, 17, 28)
	g.shot("it comes back")
	rides(bank(75, -128), bay + V(-30, 0, 20), 2.2, 17, 28)
	g.shot("out she leaps")
	rides(bank(75, -128), bay + V(-30, 0, 20), 4, 17, 28)
	g.shot("a sea, and a boat on it")
	-- for ever
	local function there(z: number, y: number): Vector3
		return (Belly.at(0, bay) * CFrame.new(0, y, z)).Position
	end
	local mouth = there(138, 0)
	rides(bank(mouth.X - bay.X, mouth.Z - bay.Z), there(0, -24), 0.3, 13, 24)
	g.shot("into her mouth")
	for n = 1, 7 do
		whale.lit[n] = true
	end
	whale.away = 0
	rides(there(14, -24), there(-90, -24), 0.1, 15, 27)
	g.shot("past twelve ribs")
	for n = 8, 12 do
		whale.lit[n] = true
	end
	for _ = 1, 20 do
		whale.away = 0
		s:Step(1 / 30, 1 / 30)
	end
	whale.away = 0
	local up = there(-120, 14)
	pet:Place(CFrame.lookAlong(up, (up - there(0, 14)).Unit))
	g.look(there(-172, 34) + V(-26, 0, 10), there(-60, 0), 62, 0.1)
	g.shot("and out at the back")
end
