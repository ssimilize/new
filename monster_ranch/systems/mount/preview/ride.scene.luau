-- Big Mama and the hero under one thumb in all four sizes: the real client and server, the real land, the camera of the game. A house and a
-- hill twice: how one sees them while she runs, and when she stands.
-- The hill has a scene of its own (high.scene.luau is this one with HIGH = true): all six together took longer than a run may.
-- python tools/shot.py mount/ride --strip 2 --size 844x390
local HIGH = false
return function(s)
	s:Play({
		systems = { "big", "land", "friends", "mount", "bag", "hero", "hero_studio" },
		clients = { "big", "land", "friends", "mount", "hud", "hero", "hero_studio" },
	}, function() end)
	local h, c = s.h, s.c
	local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	function Big:Pool()
		return 12
	end
	local X, Z = 60, 560
	s:PaintedSky()
	for x = -512, 512, 256 do
		for z = -512, 512, 256 do
			local tile = Far.tile(x, z, 256, if x > -300 and x < 260 then 64 else 24)
			tile.Parent = s.workspace
		end
	end
	Mount:Put(s.player, X, Land:Height(X, Z), Z, "film", 0)
	local Hero = c.kernel:Get("Hero")
	for _ = 1, 60 do
		s:Step(0.25)
		local walker = Hero:Mine()
		if walker and walker:Ready() and c.kernel:Get("Land"):Settled() then
			break
		end
	end
	local human = c.character:FindFirstChildOfClass("Humanoid")
	local function thumb(way) -- the engine writes this property, a script may only read it
		s._dump.records[human].props.MoveDirection = way
	end
	local mine = c.kernel:Get("Big")
	for i, name in { "kitten", "horse", "house", "hill" } do
		if (i > 3) ~= HIGH then
			continue
		end
		mine:Tap(i - 1)
		s:Step(1.2)
		thumb(Vector3.new(-0.12, 0, -1).Unit)
		s:Step(if i > 2 then 1.6 else 0.6)
		s:Shot(name)
		thumb(Vector3.zero)
		s:Step(if i > 2 then 4 else 0.8)
		if i > 2 then
			s:Shot(name .. ", she stands")
		end
	end
	for _, problem in c:Problems() do
		print(problem)
	end
end
