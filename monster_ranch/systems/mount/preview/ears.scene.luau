-- The seat behind the ears of a hill that runs (Config.NEAR): the seats that were compared, on the real Big Mama, and the wide eye when
-- she stands. python tools/shot.py mount/ears --strip 2 --size 844x390
local SEATS = {
	{ name = "now" },
	{ name = "low, between the ears", tall = 96, back = 24, over = 16, pitch = 7.5, fov = 62 },
	{ name = "middle", tall = 96, back = 32, over = 26, pitch = 11, fov = 64 },
	{ name = "high", tall = 96, back = 40, over = 42, pitch = 16, fov = 62 },
}
return function(s)
	s:Play({
		systems = { "big", "land", "friends", "mount" },
		clients = { "big", "land", "friends", "mount" },
	}, function() end)
	local h, c = s.h, s.c
	local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	local Config = require(s.game:GetService("ReplicatedStorage").Systems.Mount.Config)
	function Big:Pool()
		return 12
	end
	local X, Z = 60, 560
	s:PaintedSky()
	for x = -512, 512, 256 do
		for z = -512, 512, 256 do
			local tile = Far.tile(x, z, 256, if x > -300 and x < 260 then 48 else 24)
			tile.Parent = s.workspace
		end
	end
	Mount:Put(s.player, X, Land:Height(X, Z), Z, "film", 0)
	local human = c.character:FindFirstChildOfClass("Humanoid")
	local function thumb(way)
		s._dump.records[human].props.MoveDirection = way
	end
	local mine, my = c.kernel:Get("Mount"), c.kernel:Get("Big")
	s:Step(3)
	my:Tap(3)
	s:Step(1.5)
	local was = table.clone(Config.NEAR)
	thumb(Vector3.new(-0.12, 0, -1).Unit)
	s:Step(2.2)
	local body = mine:Body()
	print("head", tostring(body:Local("head").Position), "height", body.height)
	for _, seat in SEATS do
		for key, value in was do
			Config.NEAR[key] = seat[key] or value
		end
		s:Step(0.45)
		local eye = body.place:PointToObjectSpace(s.workspace.CurrentCamera.CFrame.Position)
		print(seat.name, "eye in her own space", tostring(eye))
		s:Shot(seat.name)
	end
	for key, value in was do
		Config.NEAR[key] = value
	end
	thumb(Vector3.zero)
	s:Step(5)
	s:Shot("she stands")
	for _, problem in c:Problems() do
		print(problem)
	end
end
