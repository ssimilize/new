--[[
	The three champions and the camp fire of a land where they really stand, as she sees them when she comes from the square: from fifty steps
	(125 studs). Used by folk_seen_<land>.scene.luau:
	  python tools/shot.py folk/folk_seen_toon --strip 3 --size 568x320
	near = true: face to face instead, each champion from two sides, the camp from the road (folk_meet.scene.luau).
]]
local FAR, NEAR, FIRE = 125, 17, 15 -- studs; near: the person fills a third of the picture, the fire is seen from the road with the tent behind it
local REACH = 450 -- studs of ground: more of it takes minutes and shows nothing of the people

return function(s, land: string, only: { [string]: boolean }?, near: boolean?)
	local c = s:Play({ systems = { "big", "land" }, clients = { "big", "land", "folk" } })
	c.kernel.Core.UI.Hud:Mode("off")
	local RS = s.game:GetService("ReplicatedStorage")
	local scripts = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems
	local Ground = c:require(RS.Systems.Land.Ground)
	local Spots = c:require(RS.Systems.Land.Spots)
	local Lands = c:require(RS.Content.Lands)
	local Camp = c:require(RS.Systems.Folk.Camp)
	local Far = c:require(scripts.Land.Far)
	local Fire = c:require(scripts.Folk.World.Fire)
	local Land = c.kernel:Get("Land")
	s:PaintedSky()

	local sea = Instance.new("Part")
	sea.Anchored, sea.Size, sea.Position = true, Vector3.new(2048, 0.4, 2048), Vector3.new(0, -0.2, 0)
	sea.Color, sea.Transparency, sea.Material, sea.CastShadow =
		Color3.fromRGB(38, 176, 224), 0.25, Enum.Material.SmoothPlastic, false
	sea.Parent = s.workspace

	-- The first place of a day that is flat, dry and free: as server/Camps chooses it.
	local function camp(): any
		local list = Camp.places(land, 1)
		for _, at in list do
			local y, good = Ground.Height(at.x, at.z), true
			for step = 0, 3 do
				local a = step * math.pi / 2
				good = good
					and math.abs(Ground.Height(at.x + math.cos(a) * 9, at.z + math.sin(a) * 9) - y) < 2.5
			end
			if y > 1 and good and #Land:Things(at.x, at.z, 9) == 0 then
				return at
			end
		end
		return list[1]
	end

	local places = {}
	for _, spot in Spots.of(land, "champion") do
		if not only or only[spot.id] then
			table.insert(places, { name = spot.id, x = spot.x, z = spot.z })
		end
	end
	local fire
	if not only or only.camp then
		local at = camp()
		table.insert(places, { name = "camp", x = at.x, z = at.z, turn = near and at.turn or nil })
		-- What a system gets as its ctx, for somebody who stands outside of one.
		local ctx = setmetatable({
			Get = function(_, name)
				return c.kernel:Get(name)
			end,
		}, { __index = c.kernel.Core })
		fire = Fire.new(ctx, {
			x = at.x,
			z = at.z,
			turn = at.turn,
			day = 1,
			coat = Camp.coat(land, 1),
			team = Camp.made(land, 1, "seen").team,
		})
		fire:Jar(true)
	end

	local tiles = {}
	local function ground(eye: Vector3, goal: Vector3)
		for _, part in tiles do
			part:Destroy()
		end
		table.clear(tiles)
		local look = ((goal - eye) * Vector3.new(1, 0, 1)).Unit
		for x = -1920, 1664, 256 do
			for z = -1920, 1664, 256 do
				local way = Vector3.new(x + 128 - eye.X, 0, z + 128 - eye.Z)
				local far = way.Magnitude
				if far < 200 or (way.Unit:Dot(look) > 0.35 and far < REACH) then
					local tile = Far.tile(x, z, 256, if far < 330 then 40 else 16)
					tile.CastShadow = true
					tile.Parent = s.workspace
					table.insert(tiles, tile)
				end
			end
		end
	end

	Land:Ask(11, "clear")
	local home = Lands.ById[land]
	local squares = Spots.of(land, "square")
	for _, place in places do
		local at = Vector3.new(place.x, 0, place.z)
		local from, best = Vector3.new(home.x, 0, home.z), math.huge
		for _, square in squares do
			local there = Vector3.new(square.x, 0, square.z)
			if (there - at).Magnitude < best then
				from, best = there, (there - at).Magnitude
			end
		end
		local way = from - at
		way = if way.Magnitude > 1 then way.Unit else Vector3.new(0, 0, 1)
		-- One view for each: seven minutes is all a scene may take, and a land is large. near = true (only one place then) for a closer look.
		local views = { { way, FAR, "from the square" } }
		if near then
			local other = CFrame.Angles(0, math.rad(130), 0):VectorToWorldSpace(way)
			views = { { way, NEAR, "from the square" }, { other, NEAR, "from the other side" } }
			if place.turn then
				local road = CFrame.Angles(0, math.rad(place.turn), 0):VectorToWorldSpace(Vector3.zAxis)
				views = { { road, FIRE, "from the road" } }
			end
		end
		for _, view in views do
			local stand = at + view[1] * view[2]
			local function high(p: Vector3): number
				return math.max(0, Ground.Height(p.X, p.Z))
			end
			-- She rides a horse: her eyes are seven studs over the ground.
			local eye = Vector3.new(stand.X, high(stand) + (if near then 5 else 8), stand.Z)
			local goal =
				Vector3.new(at.X, high(at) + (if not near then 5 elseif place.turn then 3.5 else 6), at.Z)
			if near then
				eye = Vector3.new(eye.X, math.max(eye.Y, high(at) + 4), eye.Z)
			end
			-- near: behind the camera, else she stands in the picture
			c.character:PivotTo(
				CFrame.new(stand.X, high(stand) + 3, stand.Z) + view[1] * (if near then 4 else -2)
			)
			ground(eye, goal)
			s:Camera(CFrame.lookAt(eye, goal), 60)
			s:Step(0.4)
			for _ = 1, 40 do
				s:Step(0.1)
				if fire then
					fire:Step(0.1, stand)
				end
				if Land:Settled() then
					break
				end
			end
			s.Core.World.Kit:Ready(nil, 30)
			for _ = 1, 20 do
				s:Step(1 / 30)
				if fire then
					fire:Step(1 / 30, stand)
				end
			end
			s:Shot(land .. " " .. place.name .. ", " .. view[3])
		end
	end
end
