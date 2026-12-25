-- The first seconds after the film, with the whole screen: what shows her where to go, when she stands, when she is a horse and when she
-- rides. (First play in Studio: "the film is over, all buttons are there, no aim", for 85 seconds.)
-- python tools/shot.py story/after --strip 3 --size 960x540
return function(s)
	s:Play({
		systems = { "big", "land", "friends", "mount", "bag", "wild", "ring", "story", "hero", "hero_studio" },
		clients = {
			"big",
			"land",
			"friends",
			"mount",
			"bag",
			"wild",
			"hud",
			"ring",
			"story",
			"hero",
			"hero_studio",
		},
		save = function(h, p)
			h:Call(p, "Story.Seen", { step = "mama" })
		end,
	})
	local h, c = s.h, s.c
	local C = require(s.game:GetService("ReplicatedStorage").Systems.Story.Config)
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	s:PaintedSky()
	for x = -1024, 512, 256 do
		for z = -512, 1024, 256 do
			local near = math.abs(x + 128 - C.SNEEZE.x) < 260 and math.abs(z + 128 - C.SNEEZE.z) < 260
			Far.tile(x, z, 256, if near then 64 else 24).Parent = s.workspace
		end
	end
	local function go(x: number, z: number)
		local turn = math.atan2(x - C.BRIDGE.x, z - C.BRIDGE.z)
		h:System("Mount"):Put(s.player, x, h:System("Land"):Height(x, z), z, "story", turn)
	end
	go(C.SNEEZE.x, C.SNEEZE.z)
	local Hero = c.kernel:Get("Hero")
	for _ = 1, 60 do
		s:Step(0.05)
		s.Core.World.Kit:Ready(nil, 20)
		local walker = Hero:Mine()
		if walker and walker:Ready() and c.kernel:Get("Land"):Settled() then
			break
		end
	end
	s:Step(0.5)
	s:Shot("yours again")
	s:Step(4.5)
	s:Shot("she stands, five seconds")
	s:Step(8)
	s:Shot("she stands, thirteen seconds")
	c.kernel:Get("Big"):Tap(1)
	s:Step(1.2)
	s:Shot("a horse")
	go(100, 368)
	s:Step(1)
	s:Shot("on the gold")
	go(34, 360)
	s:Step(1.5)
	s:Shot("before the bridge")
end
