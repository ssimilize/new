-- The beginning in words: catch it, give it light, your hideout, the first thing there, one more. python tools/shot.py story/path --strip 4 --size 844x390
return function(s)
	s:Play({
		systems = {
			"big",
			"land",
			"friends",
			"mount",
			"bag",
			"wild",
			"powers",
			"nests",
			"work",
			"home",
			"story",
			"hero",
			"hero_studio",
		},
		clients = {
			"big",
			"land",
			"friends",
			"mount",
			"bag",
			"wild",
			"powers",
			"nests",
			"work",
			"home",
			"hud",
			"story",
			"hero",
			"hero_studio",
		},
		save = function(h, p)
			h:Call(p, "Story.Seen", { step = "mama" })
		end,
	})
	local h, c = s.h, s.c
	local Config = require(s.game:GetService("ReplicatedStorage").Systems.Story.Config)
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	local site = h:System("Home"):Site(s.player)
	s:PaintedSky()
	for x = -768, 512, 256 do
		for z = 0, 768, 256 do
			Far.tile(x, z, 256, if math.abs(x + 128 + 60) < 260 and z >= 256 then 64 else 20).Parent =
				s.workspace
		end
	end
	local Mount, Land, Friends, Story =
		h:System("Mount"), h:System("Land"), h:System("Friends"), h:System("Story")
	local function go(x: number, z: number, to: any)
		Mount:Put(s.player, x, Land:Height(x, z), z, "story", math.atan2(x - to.x, z - to.z))
	end
	local function settle()
		for _ = 1, 60 do
			s:Step(0.05)
			s.Core.World.Kit:Ready(nil, 20)
			local walker = c.kernel:Get("Hero"):Mine()
			if walker and walker:Ready() and c.kernel:Get("Land"):Settled() then
				break
			end
		end
	end
	local function till(most: number, fn: () -> any)
		for _ = 1, most * 30 do
			if fn() then
				return
			end
			s:Step(1 / 30)
		end
	end
	go(Config.BRIDGE.x + 60, Config.BRIDGE.z + 14, Config.BRIDGE)
	settle()
	s:Step(1)
	s:Shot("one light: a horse")
	c.kernel:Get("Big"):Tap(1)
	s:Step(4)
	s:Shot("the one on the bridge")
	Friends:Join(s.player, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
	h:Section(s.player, "Story").poured = true
	s:Step(4)
	s:Shot("where the hideout is")
	go(site.x + 24, site.z - 30, site)
	settle()
	till(12, function()
		return c.playerGui.Hud.Layer:FindFirstChild("Gift") ~= nil
	end)
	s:Step(1.2)
	s:Shot("it is hers")
	c:Click(c.playerGui.Hud.Layer.Gift:FindFirstChild("PutOn", true))
	till(8, function()
		return Story:Did(s.player, "place")
	end)
	settle()
	s:Step(1.2)
	s:Shot("the first thing, for nothing")
	c.kernel:Get("Home"):_parts().build:Close()
	s:Step(4)
	s:Shot("one more")
	Friends:Join(s.player, { line = "inklet", stuff = "ink", way = "giveBack" })
	s:Step(0.8)
	s:Shot("a light more")
	s:Step(3)
	s:Shot("and that is all")
end
