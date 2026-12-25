--# selene: allow(undefined_variable)
-- The land as one sees it, without Studio: python tools/shot.py systems/land/preview/land_view.scene.luau --strip 2 --size 960x540
-- Which views: build/labs/land_view.txt, one a line: name  x z height-of-the-eye  x z height-to-look-at  [field of view] [hour] [weather]
-- dog300 at the end: the dog of Toon is up, in second 300 of his twelve minutes
return function(s)
	local RS = s.game:GetService("ReplicatedStorage")
	local text = VIEWS -- set by view.py, as CLIENTS, REACH and ALL below
	if ALL then
		require(RS.Content.Lands).choose()
	end
	s.workspace:SetAttribute("DrawFar", true)
	s:Play({ systems = { "big", "land" }, clients = CLIENTS }, function() end)
	local Dog = require(RS.Systems.Land.Dog)
	local Ground = require(RS.Systems.Land.Ground)
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	local Land = s.c.kernel:Get("Land")
	s:PaintedSky()
	local tiles = {}
	local function tile(x0, z0, size, cells)
		local key = x0 .. " " .. z0 .. " " .. size
		if not tiles[key] then
			tiles[key] = Far.tile(x0, z0, size, cells)
			tiles[key].CastShadow = true
			tiles[key].Parent = s.workspace
		end
	end
	local sea = Instance.new("Part")
	sea.Anchored, sea.Size, sea.Position = true, Vector3.new(2048, 0.4, 2048), Vector3.new(0, -0.2, 0)
	sea.Color, sea.Transparency, sea.Material, sea.CastShadow =
		Color3.fromRGB(38, 176, 224), 0.25, Enum.Material.SmoothPlastic, false
	sea.Parent = s.workspace
	for line in string.gmatch(text, "[^\n]+") do
		local name, rest = string.match(line, "^(%S+)%s+(.+)$")
		local n, coat = {}, "clear"
		Dog.Force = nil
		for word in string.gmatch(rest, "%S+") do
			if string.match(word, "^dog%d+$") then
				Dog.Force = tonumber(string.sub(word, 4))
			elseif tonumber(word) then
				table.insert(n, tonumber(word))
			else
				coat = word
			end
		end
		Land:Ask(n[8] or 11, coat)
		local eye = Vector3.new(n[1], Ground.Height(n[1], n[2]) + n[3], n[2])
		local goal = Vector3.new(n[4], Ground.Height(n[4], n[5]) + n[6], n[5])
		for _, part in tiles do
			part:Destroy()
		end
		table.clear(tiles)
		-- fine ground near the eye, coarser behind it
		local look = (goal - eye).Unit
		for x = -1920, 1664, 256 do
			for z = -1920, 1664, 256 do
				local way = Vector3.new(x + 128, 0, z + 128) - Vector3.new(eye.X, 0, eye.Z)
				local far = way.Magnitude
				if far < 260 or (way.Unit:Dot(look) > 0.35 and far < REACH) then
					tile(x, z, 256, if far < 330 then 64 elseif far < 800 then 32 else 12)
				end
			end
		end
		s:Camera(CFrame.lookAt(eye, goal), n[7] or 60)
		s:Step(if Dog.Force then 2.4 else 0.4) -- all things are looked at once; the server lays out what was lost under him
		for _ = 1, 400 do
			s:Step(0.1)
			if Land:Settled(true) then
				break
			end
		end
		s.Core.World.Kit:Ready(nil, 30)
		s:Step(0.1)
		s:Shot(name)
	end
end
