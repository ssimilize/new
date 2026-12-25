-- All her light into the first new friend, and Mama onto its head: the real client and server on the grass behind the bridge.
-- python tools/shot.py story/pour --strip 3 --size 844x390
return function(s)
	s:Play({
		systems = { "big", "land", "friends", "mount", "bag", "story", "hero", "hero_studio" },
		clients = { "big", "land", "friends", "mount", "hud", "story", "hero", "hero_studio" },
		save = function(h, p)
			h:Call(p, "Story.Seen", { step = "mama" })
			h:System("Friends"):Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
			h:Session(p, "Story").pour = true -- the one on the bridge has just come along
			h.kernel.State:Dirty(p, { "session", "Story", "pour" })
		end,
	})
	local h, c = s.h, s.c
	local BANK = require(s.game:GetService("ReplicatedStorage").Systems.Story.Config).BANK
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	s:PaintedSky()
	for x = -768, 512, 256 do
		for z = -256, 768, 256 do
			Far.tile(
				x,
				z,
				256,
				if math.abs(x + 128 - BANK.x) < 260 and math.abs(z + 128 - BANK.z) < 260 then 64 else 20
			).Parent =
				s.workspace
		end
	end
	h:System("Mount"):Put(s.player, BANK.x, h:System("Land"):Height(BANK.x, BANK.z), BANK.z, "film", 0)
	local Hero = c.kernel:Get("Hero")
	for _ = 1, 60 do
		s:Step(0.05)
		s.Core.World.Kit:Ready(nil, 20)
		local walker = Hero:Mine()
		if walker and walker:Ready() and c.kernel:Get("Land"):Settled() then
			break
		end
	end
	local Friends, Big, new = h:System("Friends"), h:System("Big"), nil
	new = Friends:Key(s.player, "m2")
	local function till(most: number, fn: () -> any)
		for _ = 1, most * 30 do
			if fn() then
				return
			end
			s:Step(1 / 30)
		end
	end
	till(10, function()
		return Big:Size(Friends:Key(s.player, "m1")) == 2
	end)
	s:Step(1.4)
	s:Shot("Mama is a house")
	s:Step(1)
	s:Shot("a finger on the small one")
	till(14, function()
		return Big:Size(new) == 2
	end)
	s:Step(0.5)
	s:Shot("over it goes")
	s:Step(0.6)
	s:Shot("up she leaps")
	s:Step(0.4)
	s:Shot("on its head")
	s:Step(1.3)
	s:Shot("both faces")
	s:Step(2.6)
	s:Shot("her hands are free")
end
