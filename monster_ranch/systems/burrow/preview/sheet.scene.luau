-- What this system draws, beside the hero. python tools/shot.py burrow/sheet --strip 3 --size 568x320
return function(s)
	local Kit = s.Core.World.Kit
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position = true, Vector3.new(600, 2, 600), Vector3.new(0, -1.05, 0)
	ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	local function show(land, names, from, to, caption)
		s.Core.Stage.World(land, 0)
		local made = {}
		for _, row in names do
			table.insert(made, Kit:Put(row[1], row[2]))
		end
		local names2 = {}
		for n, row in names do
			names2[n] = row[1]
		end
		Kit:Ready(names2, 90)
		s:Camera(CFrame.lookAt(from, to), 55)
		s:Step(0.3)
		s:Shot(caption)
		for _, one in made do
			Kit:Drop(one)
		end
	end
	local CF, V = CFrame.new, Vector3.new
	show("toon", {
		{ "toon/task_turnip", CF(-13, 0, 0) },
		{ "toon/task_turnip_awake", CF(13, 0, 0) },
		{ "toon/task_turnip_soil", CF(13, 0, 0) },
	}, V(0, 24, 58), V(0, 14, 0), "asleep and awake")
	for _, land in { "toon", "plush", "jelly" } do
		show(land, {
			{ land .. "/task_pass", CF(0, 0, 0) },
			{ land .. "/task_pass", CF(0, 0, 40) },
			{ land .. "/task_pass_end", CF(0, 0, 80) },
			{ land .. "/task_pass_fold", CF(-10, 0, 27) },
			{ land .. "/task_pass_fold", CF(10, 0, 27) * CFrame.Angles(0, math.pi, 0) },
		}, V(1, 6, 3), V(0, 5, 40), land .. " from inside")
	end
end
