-- The herds of Toon as they live there, seen from the road by somebody on foot. The real server, the real stream, the real land.
-- python tools/shot.py wild/meadow --strip 4 --size 960x540
return function(s)
	s:Play(
		{ systems = { "big", "land", "friends", "mount", "wild" }, clients = { "big", "land", "wild" } },
		function() end
	)
	local h, c = s.h, s.c
	local Wild, Land = h:System("Wild"), h:System("Land")
	local Systems = s.game:GetService("ReplicatedStorage").Systems
	local Ground = require(Systems.Land.Ground)
	local Herds = require(Systems.Wild.Herds)
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	h:Advance(((10 - Land:Hour()) % 24) * 60)

	-- Those awake at ten who can be seen best from a road.
	local places = {}
	for _, set in Herds.toon do
		if set.n[4] == 0 and set.n[1] + set.n[2] >= 4 and set.from <= 9 and set.till >= 13 then
			local best = Wild:Clearing(set.x, set.z, set.r)[1]
			if best then
				table.insert(places, { set = set, at = best })
			end
		end
	end
	table.sort(places, function(a, b)
		return a.at.bad < b.at.bad
	end)

	local body = s:Avatar(CFrame.new(0, 50, 0))
	local root = Instance.new("Part")
	root.Name, root.Anchored, root.Transparency = "HumanoidRootPart", true, 1
	root.Parent = body
	body.PrimaryPart = root
	s.player.Character = body
	s.game:GetService("Players").LocalPlayer.Character = body
	s:PaintedSky()

	-- The picture tool lets the server tick once a second; then the herds would fall silent and vanish. Here it ticks at its true
	-- beat, a third of the herds every thirtieth of a second.
	local function go(seconds)
		for _ = 1, math.round(seconds * 30) do
			s:Step(1 / 30)
			h.adapters._step()
		end
	end
	local tiles = {}
	for index = 1, math.min(3, #places) do
		local set, at = places[index].set, places[index].at
		local fx, fz = at.fromX or at.x, at.fromZ or at.z + 34
		print(
			"place",
			index,
			set.line,
			math.floor(at.x),
			math.floor(at.z),
			"bad",
			math.floor(at.bad),
			at.fromX and "road" or "no road"
		)
		for x = at.x // 256 * 256 - 256, at.x // 256 * 256 + 256, 256 do
			for z = at.z // 256 * 256 - 256, at.z // 256 * 256 + 256, 256 do
				if not tiles[x .. " " .. z] then
					tiles[x .. " " .. z] = true
					Far.tile(x, z, 256, 48).Parent = s.workspace
				end
			end
		end
		local ground = Vector3.new(fx, Ground.Height(fx, fz), fz)
		local middle = Vector3.new(at.x, Ground.Height(at.x, at.z) + 3, at.z)
		body:PivotTo(CFrame.new(ground))
		root.CFrame = CFrame.new(ground + Vector3.new(0, 3, 0))
		h:System("Mount"):Put(s.player, fx, ground.Y, fz, "film", 0)
		local away = (ground - middle) * Vector3.new(1, 0, 1)
		s:Camera(CFrame.lookAt(middle + away.Unit * 34 + Vector3.new(0, 7, 0), middle), 55)
		go(4)
		for shot = 1, 4 do
			go(3)
			s:Shot(set.line .. " " .. shot)
		end
		local mine, theirs = c.kernel:Get("Wild"):Stats(), Wild:Stats()
		print(
			string.format(
				"client all %d bodies %d shapes %d %.2f ms; server %d awake of %d, %.2f ms",
				mine.all,
				mine.bodies,
				mine.shapes,
				mine.ms,
				theirs.awake,
				theirs.all,
				theirs.ms
			)
		)
	end
end
