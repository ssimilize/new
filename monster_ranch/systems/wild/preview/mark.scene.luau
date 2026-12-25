-- What says that somebody is wild: leaf, pin and berry in the fur, beside one of ours that has none; from behind; and shaken off.
-- python tools/shot.py wild/mark --strip 2 --size 568x320
return function(s)
	s:Play(
		{ systems = { "big", "land", "friends", "mount", "wild" }, clients = { "big", "land", "wild" } },
		function() end
	)
	local h, c = s.h, s.c
	local Land = h:System("Land")
	local Ground = require(s.game:GetService("ReplicatedStorage").Systems.Land.Ground)
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	h:Advance(((10 - Land:Hour()) % 24) * 60)
	s:PaintedSky()
	for x = 0, 512, 256 do
		for z = 0, 512, 256 do
			Far.tile(x, z, 256, 48).Parent = s.workspace
		end
	end
	local X, Z = 300, 330
	local Wild = c.kernel:Get("Wild")
	local offs = {}
	local function on(line, stuff, form, x, z, studs, wild)
		local one = s.Core.Critters.New({ line = line, form = form, stuff = stuff, size = studs })
		one:Place(CFrame.new(X + x, Ground.Height(X + x, Z + z), Z + z) * CFrame.Angles(0, math.pi, 0))
		if wild then
			table.insert(offs, Wild:Wear(one, stuff))
		end
	end
	on("staticat", "ink", 2, -9, 0, 6, false)
	on("staticat", "ink", 2, -3, 0, 6, true)
	on("mochibun", "plush", 2, 3, 0, 6, true)
	on("bubblin", "jelly", 2, 9, 0, 6, true)
	local mid = Vector3.new(X, Ground.Height(X, Z) + 3.4, Z)
	s:Camera(CFrame.lookAt(mid + Vector3.new(0, 3, 21), mid), 48)
	local function go(seconds)
		for _ = 1, math.round(seconds * 30) do
			s:Step(1 / 30)
		end
	end
	go(6)
	s:Shot("wild ones")
	s:Camera(CFrame.lookAt(mid + Vector3.new(0, 4, -21), mid), 48)
	go(0.3)
	s:Shot("from behind")
	-- Forty studs away, on a phone.
	s:Camera(CFrame.lookAt(mid + Vector3.new(0, 8, 40), mid), 60)
	go(0.3)
	s:Shot("forty studs away")
	s:Camera(CFrame.lookAt(mid + Vector3.new(0, 3, 21), mid), 48)
	for _, off in offs do
		off(true)
	end
	go(0.75)
	s:Shot("shaken off")
end
