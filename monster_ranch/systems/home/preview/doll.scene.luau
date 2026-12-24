-- A house opened: what is seen of it from the doorstep, from the side and from a shelf, on bare ground. python tools/shot.py home/doll --strip 2
return function(s)
	local Kit = s.Core.World.Kit
	local names, walls = {}, {}
	local Rooms = require(game:GetService("ReplicatedStorage").Systems.Home.Rooms)
	for _, part in { "wall", "coat", "comfort", "roof", "trim", "floor" } do
		for _, shape in { "square", "round" } do
			table.insert(names, "toon/home_" .. part .. "_" .. shape)
		end
	end
	local rooms = {}
	for _, shape in { "square", "round" } do
		table.insert(names, "toon/home_sun_" .. shape)
		rooms[shape] = Rooms.nooks(shape)
		for _, nook in rooms[shape] do
			table.insert(names, nook.recipe)
		end
	end
	Kit:Ready(names, 60)
	for index, shape in { "square", "round" } do
		local at = CFrame.new((index - 1.5) * 44, 0.3, 0) -- as in the game: the floor lies over the grass
		local paper = if index == 1 then Color3.fromHex("9ed8ff") else Color3.fromHex("ffc4dc")
		local roof = if index == 1 then Color3.fromHex("f0553f") else Color3.fromHex("ff9cc2")
		local coat = if index == 1 then Color3.fromHex("ffe9b8") else Color3.fromHex("ffdceb")
		for _, turn in Rooms.walls(shape) do
			local there = at * CFrame.Angles(0, math.rad(turn), 0)
			table.insert(walls, {
				frame = at,
				turn = turn,
				things = {
					Kit:Put("toon/home_wall_" .. shape, there, { colour = paper, shadow = false }),
					Kit:Put("toon/home_coat_" .. shape, there, { colour = coat, shadow = false }),
				},
			})
		end
		Kit:Put("toon/home_comfort_" .. shape, at, { shadow = false })
		Kit:Put("toon/home_roof_" .. shape, at, { colour = roof, shadow = false })
		Kit:Put("toon/home_trim_" .. shape, at, { shadow = false })
		Kit:Put("toon/home_floor_" .. shape, at, {})
		Kit:Put("toon/home_sun_" .. shape, at, { shadow = false })
		for _, nook in rooms[shape] do
			local thing = Kit:Put(nook.recipe, at * nook.frame, { shadow = false })
			for _, wall in walls do
				if wall.frame == at and wall.turn == nook.wall then
					table.insert(wall.things, thing)
				end
			end
			local warm = if nook.recipe == "toon/home_hearth" then Instance.new("Part") else nil
			if warm then -- what World/Inside lights in the belly of the stove
				warm.Transparency, warm.Anchored, warm.Size = 1, true, Vector3.one * 0.2
				warm.CFrame = at * nook.frame * CFrame.new(0, 2, 2.6)
				local light = Instance.new("PointLight")
				light.Color, light.Range, light.Brightness = Color3.fromRGB(255, 150, 70), 11, 1.4
				light.Parent, warm.Parent = warm, workspace
			end
		end
	end
	local floor = Instance.new("Part")
	floor.Size, floor.Color, floor.Anchored = Vector3.new(300, 1, 300), Color3.fromRGB(110, 190, 90), true
	floor.CFrame, floor.Parent = CFrame.new(0, -0.45, 0), workspace
	for _, x in { -22, 22 } do
		for _, yaw in { 0, 35 } do
			local target = Vector3.new(x, 2.8, 3)
			local turn = CFrame.fromOrientation(math.rad(-38), math.rad(yaw), 0)
			s:Camera(CFrame.lookAt(target - turn.LookVector * 33, target), 55)
			local eye = target - turn.LookVector * 33
			for _, wall in walls do
				for _, thing in wall.things do
					thing.Parent = if Rooms.before(wall.frame, wall.turn, 10, eye) then nil else workspace
				end
			end
			s:Step(1 / 60)
			s:Shot(string.format("yaw %d", yaw))
		end
	end
end
