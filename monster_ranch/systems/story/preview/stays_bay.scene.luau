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
	-- What is large grows out of the ground when it is baked. The film of the bay stands still until all of it is up.
	local Bay, still, film = require(mine.Story.Bay), false, nil
	film = Bay.Step
	function Bay.Step(self, ...)
		if not still then
			film(self, ...)
		end
	end
	local function shot(name: string)
		g.ground()
		still = true
		s.Core.World.Kit:Ready(nil, 20)
		for _ = 1, 15 do
			s:Step(1 / 30, 1 / 30)
		end
		still = false
		if whale then
			whale.away = 0
		end
		g.shot(name)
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
	-- The same bank before and after: free of the bear in his bubble (85, -139) and of the gate of ribs on the road (15, -158).
	local function shore(seconds: number)
		rides(bank(-50, -140), bay + V(30, 0, 20), seconds, 17, 28)
	end
	-- before
	shore(2)
	shot("from the road: a bay without its sea")
	rides(bank(-114, -128), tub, 1, 13, 24)
	shot("a sea in a tub")
	rides(hole + V(-34, C.BAY.up, -14), hole + V(60, 0, 50), 1)
	shot("the hole, shells, the shoes of a thief")
	-- on the way
	Story:Turn(player, "jelly", 0, "hat")
	Big:SetSize(player, "s_duck", 1)
	Story:Turn(player, "jelly", 0, "plug")
	Big:SetSize(player, "s_plug", 2)
	Story:Turn(player, "jelly", 0, "tub")
	Story:Turn(player, "jelly", 1)
	shore(1.1)
	shot("it comes back")
	shore(2.2)
	shot("out she leaps")
	shore(4)
	shot("a sea, and a boat on it")
	-- for ever
	local function there(z: number, y: number): Vector3
		return (Belly.at(0, bay) * CFrame.new(0, y, z)).Position
	end
	rides(there(112, -24), there(0, -24), 0.3, 19, 30)
	shot("into her mouth")
	for n = 1, 7 do
		whale.lit[n] = true
	end
	whale.away = 0
	rides(there(14, -24), there(-90, -24), 0.1, 15, 27)
	shot("past twelve ribs")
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
	g.look((Belly.at(0, bay) * CFrame.new(40, 42, -200)).Position, there(-80, 14), 62, 0.1)
	shot("and out at the back")
end
