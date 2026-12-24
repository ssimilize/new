-- Big Mama under one thumb in all four sizes: the real client and server, the real land, the camera of the game.
-- python tools/shot.py mount/ride --strip 4 --size 844x390
return function(s)
	s:Play({
		systems = { "big", "land", "friends", "mount" },
		clients = { "big", "land", "friends", "mount", "hud" },
	}, function() end)
	local h, c = s.h, s.c
	local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	function Big:Pool()
		return 12
	end
	local X, Z = -20, 250
	s:PaintedSky()
	for x = -512, 512, 256 do
		for z = -256, 512, 256 do
			local tile = Far.tile(x, z, 256, if x > -300 and x < 260 then 64 else 24)
			tile.Parent = s.workspace
		end
	end
	Mount:Put(s.player, X, Land:Height(X, Z), Z, "film", 0)
	local human = c.character:FindFirstChildOfClass("Humanoid")
	local function thumb(way) -- the engine writes this property, a script may only read it
		s._dump.records[human].props.MoveDirection = way
	end
	local mine = c.kernel:Get("Big")
	s:Step(4)
	for i, name in { "kitten", "horse", "house", "hill" } do
		mine:Tap(i - 1)
		s:Step(1.2)
		thumb(Vector3.new(0.35, 0, -1).Unit)
		s:Step(0.6)
		s:Shot(name)
		thumb(Vector3.zero)
		s:Step(0.8)
	end
	for _, problem in c:Problems() do
		print(problem)
	end
end
