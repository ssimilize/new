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
	local Ground, Things = require(Systems.Land.Ground), require(Systems.Land.Things)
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
	local walls = {}
	for _, row in Things.list(home.id) do
		if row.wide and row.wide > 8 then
			table.insert(walls, { x = row.x - home.x, z = row.z - home.z, r = row.wide / 2 })
		end
	end
	local function free(x, z, room)
		for _, wall in walls do
			if (wall.x - x) ^ 2 + (wall.z - z) ^ 2 < (wall.r + room) ^ 2 then
				return false
			end
		end
		return true
	end
	-- From where she sees (mx, mz) best, so many studs away: on dry land, nothing in between and nobody as tall as a house at her
	-- shoulder. Prefers to look past them at the sky.
	local function look(mx, mz, far, high, up, fov)
		local best, most
		for turn = 0, 23 do
			for _, d in { far, far * 1.3, far * 0.8 } do
				local dx, dz = math.cos(turn / 24 * math.pi * 2), math.sin(turn / 24 * math.pi * 2)
				local x, z = mx + dx * d, mz + dz * d
				local foot = Ground.Height(x + home.x, z + home.z)
				local eye, goal = foot + up, Ground.Height(mx + home.x, mz + home.z) + high
				local good = if foot > 1 and free(x, z, 14) then 100 - math.abs(d - far) / far * 20 else -1000
				for i = 0, 9 do
					local t = i / 10
					local px, pz = x + (mx - x) * t, z + (mz - z) * t
					local over = eye + (goal - eye) * t - Ground.Height(px + home.x, pz + home.z)
					good -= if over < 3 then 40 else 0
					good -= if t < 0.7 and not free(px, pz, 5) then 30 else 0
				end
				for _, row in Wild:Near(x + home.x, z + home.z, 210) do
					local near = math.sqrt((row.x - x - home.x) ^ 2 + (row.z - z - home.z) ^ 2)
					good -= if row.size == 3 and near < 210
						then 160
						elseif row.size == 2 and near < 60 then 60
						else 0 -- no belly over the eye
					good -= if row.size == 1 and near < 16 then 40 else 0
				end
				if not most or good > most then
					best, most = { x = x, z = z }, good
				end
			end
		end
		print(string.format("eye %d %d, %d studs, %d", best.x, best.z, far, most))
		stand(best.x, best.z, mx, mz, high, up, fov)
	end
	local function herd(line, size, x, z, reach)
		local n, sx, sz = 0, 0, 0
		for _, row in Wild:Near(home.x + x, home.z + z, reach) do
			if row.line == line and row.size == size then
				n, sx, sz = n + 1, sx + row.x, sz + row.z
			end
		end
		print(line, size, n)
		return if n > 0 then sx / n - home.x else x, if n > 0 then sz / n - home.z else z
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
		go(8)
		local x, z = herd("tempestray", 1, 90, 235, 200)
		look(x, z, 62, 7, 10, 62)
		go(8)
		s:Shot("day")
		count("day")
		Land:SetWeather("jelly", "thunder", 240)
		go(9)
		for shot = 1, 2 do
			x, z = herd("tempestray", 1, 60, 400, 330)
			look(x, z, if shot == 1 then 56 else 84, 8, if shot == 1 then 7 else 14, 64)
			go(3)
			s:Shot("storm " .. shot)
			count("storm")
		end
	end
end
