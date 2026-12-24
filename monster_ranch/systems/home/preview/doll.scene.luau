-- A house opened: what is seen of it from the doorstep, from the side and from a shelf, on bare ground. python tools/shot.py home/doll --strip 2
return function(s)
	local Kit = s.Core.World.Kit
	local names = {}
	for _, part in { "walls", "roof", "trim", "floor" } do
		for _, shape in { "square", "round" } do
			table.insert(names, "toon/home_" .. part .. "_" .. shape)
		end
	end
	Kit:Ready(names, 60)
	for index, shape in { "square", "round" } do
		local at = CFrame.new((index - 1.5) * 44, 0, 0)
		local paper = if index == 1 then Color3.fromHex("9ed8ff") else Color3.fromHex("ffc4dc")
		local roof = if index == 1 then Color3.fromHex("f0553f") else Color3.fromHex("ff9cc2")
		Kit:Put("toon/home_walls_" .. shape, at, { colour = paper, shadow = false })
		Kit:Put("toon/home_roof_" .. shape, at, { colour = roof, shadow = false })
		Kit:Put("toon/home_trim_" .. shape, at, { shadow = false })
		Kit:Put("toon/home_floor_" .. shape, at, {})
	end
	local floor = Instance.new("Part")
	floor.Size, floor.Color, floor.Anchored = Vector3.new(300, 1, 300), Color3.fromRGB(110, 190, 90), true
	floor.CFrame, floor.Parent = CFrame.new(0, -0.8, 0), workspace
	for _, x in { -22, 22 } do
		for _, yaw in { 0, 35 } do
			local target = Vector3.new(x, 2.8, 3)
			local turn = CFrame.fromOrientation(math.rad(-38), math.rad(yaw), 0)
			s:Camera(CFrame.lookAt(target - turn.LookVector * 27, target), 55)
			s:Step(1 / 60)
			s:Shot(string.format("yaw %d", yaw))
		end
	end
end
