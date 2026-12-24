-- THE LIGHT at noon and at night: around a kitten, lying in the grass, eight in a bag, flying out, around a house.
-- python tools/shot.py big/light --strip 4 --size 844x390
return function(s)
	s:Play({
		systems = { "big", "land", "friends", "mount" },
		clients = { "big", "land", "friends", "mount" },
	}, function() end)
	local h, c = s.h, s.c
	local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	function Big:Pool()
		return 12
	end
	local X, Z = -20, 250
	s:PaintedSky()
	Land:SetWeather("toon", "clear", 1e5)
	for x = -512, 512, 256 do
		for z = -256, 512, 256 do
			local tile = Far.tile(x, z, 256, if x > -300 and x < 260 then 64 else 24)
			tile.Parent = s.workspace
		end
	end
	local mine = c.kernel:Get("Big")
	local function ground(x, z)
		return Vector3.new(x, Land:Height(x, z), z)
	end
	for _, time in { { "noon", 12 }, { "night", 0 } } do
		h:Advance(((time[2] - Land:Hour()) % 24) * 60)
		Mount:Put(s.player, X, Land:Height(X, Z), Z, "film", 0)
		mine:Tap(0)
		s:Step(4)
		local lights = mine:Lights()
		lights:Lay("one", { at = ground(X - 3.6, Z - 6), count = 1, size = 0.7 })
		lights:Lay("bag", { at = ground(X + 3.4, Z - 5) + Vector3.new(0, 0.5, 0), count = 8, size = 0.5 })
		s:Step(1.1)
		s:Shot(time[1] .. ": a kitten, one in the grass, eight in a bag")
		s:Camera(
			CFrame.lookAt(
				ground(X - 5, Z - 3.2) + Vector3.new(0, 1.3, 0),
				ground(X - 3.6, Z - 6) + Vector3.new(0, 0.9, 0)
			),
			40
		)
		s:Shot(time[1] .. ": lying, close by")
		s:Step(0.1)
		lights:Fly({ from = s.player.UserId, to = ground(X + 1, Z - 26), count = 8 })
		s:Step(0.42)
		s:Shot(time[1] .. ": eight fly out")
		s:Step(1.5)
		lights:Lay("one")
		lights:Lay("bag")
		mine:Tap(2)
		s:Step(2)
		s:Shot(time[1] .. ": a house")
	end
	for _, problem in c:Problems() do
		print(problem)
	end
end
