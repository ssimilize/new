-- Toon: a hill that is none, inklets on the roofs, cometkits in the lamps and falling.
-- The real server, the real stream, the real land: python tools/shot.py wild/toon --strip 3 --size 568x320 --limit 900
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
	local home = Lands.ById.toon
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
		-- From afar a hill; from in front one sees who it is; then a kitten walks about on it.
		stand(310, 480, 430, 430, 26, 12, 62)
		go(14)
		s:Shot("a hill")
		count("a hill")
		local r = math.rad(135)
		local fx, fz = 430 - math.sin(r) * 118, 430 - math.cos(r) * 118
		stand(fx, fz, 430, 430, 22, 8, 66)
		go(4)
		s:Shot("its face")
		stand(430, 462, 430, 430, 40, 60, 70)
		go(12.4)
		stand(fx, fz, 430, 430, 22, 8, 66)
		go(0.6)
		s:Shot("it looks who that was")
		for _, row in Wild:Near(home.x + 430, home.z + 430, 9) do
			print("the hill:", row.line, row.act)
		end
	end
	do
		h:Advance(((19 - Land:Hour()) % 24) * 60)
		-- The whole street, then one eave from the street below.
		stand(-318, -268, -352, -318, 10, 9, 62)
		go(16)
		s:Shot("street")
		count("street")
		local near = Wild:Near(home.x - 330, home.z - 300, 90)
		for _, row in near do
			if row.line == "inklet" and row.size == 1 and row.act == "hang" then
				-- From the side of the fountain: behind one's back there is only grass, no other cottage.
				local x, z = row.x - home.x, row.z - home.z
				local dx, dz = -330 - x, -300 - z
				local far = math.sqrt(dx * dx + dz * dz)
				stand(x + dx / far * 27, z + dz / far * 27, x, z, 8, 7, 52)
				break
			end
		end
		go(7)
		s:Shot("eave")
		count("eave")
	end
	do
		h:Advance(((12 - Land:Hour()) % 24) * 60)
		stand(-350, -70, -350, -70, 290, 262, 60)
		local eye = Vector3.new(home.x - 330, 268, home.z - 40)
		s:Camera(CFrame.lookAt(eye, Vector3.new(home.x - 366, 276, home.z - 78)), 70)
		go(14)
		s:Shot("asleep")
		count("asleep")
		h:Advance(((20.95 - Land:Hour()) % 24) * 60)
		-- Under their way: up there the lamps they fell out of, down here the meadow they fall to.
		stand(30, -225, -40, -175, 58, 5, 56)
		for shot = 1, 3 do
			go(if shot == 1 then 4.4 else 1.3)
			s:Shot("falling " .. shot)
			count("falling")
		end
	end
end
