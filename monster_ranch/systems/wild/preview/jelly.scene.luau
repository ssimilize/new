-- Jelly: the herds of the lagoon by day; then thunder, and the Tempestrays come in from the sea.
-- The real server, the real stream, the real land: python tools/shot.py wild/jelly --strip 3 --size 568x320 --limit 900
return function(s)
	s:Play(
		{ systems = { "big", "land", "friends", "mount", "wild" }, clients = { "big", "land", "wild" } },
		function() end
	)
	local h, c = s.h, s.c
	local Wild, Land = h:System("Wild"), h:System("Land")
	local Systems = s.game:GetService("ReplicatedStorage").Systems
	local Ground = require(Systems.Land.Ground)
	local Lands = require(s.game:GetService("ReplicatedStorage").Content.Lands)
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	local home = Lands.ById.jelly
	local body = s:Avatar(CFrame.new(0, 50, 0))
	local root = Instance.new("Part")
	root.Name, root.Anchored, root.Transparency = "HumanoidRootPart", true, 1
	root.Parent = body
	body.PrimaryPart = root
	s.player.Character = body
	s.game:GetService("Players").LocalPlayer.Character = body
	s:PaintedSky()
	local function go(seconds)
		for _ = 1, math.round(seconds * 15) do
			s:Step(1 / 15)
			h.adapters._step()
			h.adapters._step()
		end
	end
	local tiles = {}
	local function ground(x, z)
		for tx = x // 256 * 256 - 256, x // 256 * 256 + 256, 256 do
			for tz = z // 256 * 256 - 256, z // 256 * 256 + 256, 256 do
				if not tiles[tx .. " " .. tz] then
					tiles[tx .. " " .. tz] = true
					Far.tile(tx, tz, 256, 48).Parent = s.workspace
				end
			end
		end
	end
	-- She stands at (x, z) and looks at (tx, tz), so high over the ground.
	local function stand(x, z, tx, tz, high, up, fov)
		x, z, tx, tz = x + home.x, z + home.z, tx + home.x, tz + home.z
		ground(x, z)
		ground(tx, tz)
		local feet = Vector3.new(x, Ground.Height(x, z), z)
		body:PivotTo(CFrame.new(feet))
		root.CFrame = CFrame.new(feet + Vector3.new(0, 3, 0))
		h:System("Mount"):Put(s.player, x, feet.Y, z, home.id, 0)
		s:Camera(
			CFrame.lookAt(feet + Vector3.new(0, up, 0), Vector3.new(tx, Ground.Height(tx, tz) + high, tz)),
			fov or 60
		)
	end
	local function count(what)
		local mine, theirs = c.kernel:Get("Wild"):Stats(), Wild:Stats()
		print(
			string.format(
				"%s: all %d bodies %d aloft %d pictures %d scarves %d, %.2f ms; server %d awake, %.2f ms",
				what,
				mine.all,
				mine.bodies,
				mine.aloft,
				mine.pictures,
				mine.scarves,
				mine.ms,
				theirs.awake,
				theirs.ms
			)
		)
	end
	do
		h:Advance(((12 - Land:Hour()) % 24) * 60)
		stand(100, 330, 85, 235, 2, 9, 66)
		go(16)
		s:Shot("day")
		count("day")
		Land:SetWeather("jelly", "thunder", 240)
		go(9)
		for shot = 1, 2 do
			local n, x, z = 0, 0, 0
			for _, row in Wild:Near(home.x + 60, home.z + 400, 330) do
				if row.line == "tempestray" and row.size == 1 then
					n, x, z = n + 1, x + row.x, z + row.z
				end
			end
			print("in the storm", n)
			if n > 0 then
				local mx, mz = x / n - home.x, z / n - home.z
				stand(mx + 34, mz - 44, mx, mz, 4, 9, 66)
			end
			go(if shot == 1 then 2 else 3)
			s:Shot("storm " .. shot)
			count("storm")
		end
	end
end
