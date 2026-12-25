-- What the toys do with a hill: she plugs the cannon, the cannon flies; three balloons by the rope, four lift her, one has burst.
-- The real client and server, the real land, the camera of the game.   python tools/shot.py toon/hill --strip 2 --size 844x475
return function(s)
	s:Play({
		systems = { "big", "bag", "land", "friends", "mount", "toon" },
		clients = { "big", "land", "friends", "mount", "toon" },
	}, function() end)
	local h, c = s.h, s.c
	local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
	local scripts = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems
	local Far = require(scripts.Land.Far)
	local Config = require(s.game:GetService("ReplicatedStorage").Systems.Toon.Config)
	function Big:Pool()
		return 12
	end
	local toon = c.kernel:Get("Toon")
	s:PaintedSky()
	local function ground(mx, mz)
		for x = mx - 384, mx + 128, 256 do
			for z = mz - 384, mz + 128, 256 do
				if math.max(math.abs(x), math.abs(z)) < 1000 then
					Far.tile(x, z, 256, 32).Parent = s.workspace
				end
			end
		end
	end
	local function put(x, z)
		Mount:Put(s.player, x, Land:Height(x, z), z, "film", 0)
		for _ = 1, 60 do
			s:Step(0.25)
			if c.kernel:Get("Land"):Settled() then
				break
			end
		end
	end
	local C, P = Config.CANNON, Config.POST
	ground(C.x, C.z)
	put(C.x + 50, C.z - 30)
	c.kernel:Get("Big"):Tap(3)
	s:Step(1.5)
	c.world:Run(function()
		toon._shot:Load()
	end)
	s:Step(2.1)
	s:Shot("she sits on it")
	for _ = 1, 40 do
		s:Step(0.1)
		if toon._shot.away and toon._shot.away > 0.8 then
			break
		end
	end
	s:Shot("it flies")
	s:Step(5)
	ground(P.x, P.z)
	put(P.x, P.z)
	for n = 1, 4 do
		c.world:Run(function()
			toon._float:Go()
		end)
		s:Step(0.9)
		if n == 3 then
			s:Shot("three are too few")
		end
	end
	s:Step(1.6)
	s:Shot("four lift her")
	s:Step(2.6)
	s:Shot("one has burst")
	for _, problem in c:Problems() do
		print(problem)
	end
end
