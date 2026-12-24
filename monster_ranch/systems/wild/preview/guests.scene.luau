-- Three of today's guests in Toon, as somebody on foot meets them. Like meadow.scene: the real server, stream and land.
-- One of each family looks up to its home. python tools/shot.py wild/guests --strip 2 --size 960x540
return function(s)
	s:Play(
		{ systems = { "big", "land", "friends", "mount", "wild" }, clients = { "big", "land", "wild" } },
		function() end
	)
	local h, c = s.h, s.c
	local Wild, Land = h:System("Wild"), h:System("Land")
	local Systems = s.game:GetService("ReplicatedStorage").Systems
	local Ground = require(Systems.Land.Ground)
	local Content = s.game:GetService("ReplicatedStorage").Content
	local Lands, Lines = require(Content.Lands), require(Content.Lines)
	local Far = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	h:Advance(((10 - Land:Hour()) % 24) * 60)

	-- Today's guests in Toon: out from under the cloud, in ink, a bit of cloud still on their heads.
	local places, seen = {}, {}
	for _, row in Wild:Near(0, 0, 650) do
		if row.guest and row.land == "toon" and not seen[row.line] then
			seen[row.line] = true
			local best = Wild:Clearing(row.x, row.z, 34)[1]
			if best then
				table.insert(places, { set = { line = row.line }, at = best })
			end
		end
	end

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
		for _ = 1, math.round(seconds * 15) do
			s:Step(1 / 15)
			h.adapters._step()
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
		s:Camera(CFrame.lookAt(middle + away.Unit * 26 + Vector3.new(0, 6, 0), middle), 55)
		go(3)
		s:Shot(set.line)
		-- One of them looks up, to its home under the cloud.
		local one = Wild:Near(at.x, at.z, 60)
		for _, row in one do
			if row.guest and row.size > 0 then
				local home = Lands.ById[Lines.ById[row.line].world]
				Wild:Tell(row.key, "awe", 6)
				Wild:Face(row.key, home.x, home.z)
				break
			end
		end
		go(2)
		s:Shot(set.line .. " looks home")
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
