-- The twelve jobs with what she has in her hands, each at the moment its tool does the work.
-- python tools/shot.py hero/tools --strip 2 --size 1136x640
return function(s)
	s:Play({ systems = {}, clients = { "hero" } }) -- a scene has no systems of its own; this one wants her tools
	local Scripts = game:GetService("Players").LocalPlayer.PlayerScripts
	local Hero = require(Scripts.Core.Hero)
	local Tools = require(Scripts.Systems.Hero.Tools)
	local Looks = require(game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	local Kit = s.Core.World.Kit
	s.Core.Stage.Light:Look("toon", 0)
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position = true, Vector3.new(400, 2, 400), Vector3.new(0, -1.05, 0)
	ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	local tools = Tools.new({ World = { Kit = Kit } })
	local names = {}
	for _, rows in Tools.OF do
		for _, row in rows do
			table.insert(names, "toon/tool_" .. row.thing)
		end
	end
	Kit:Expect(names)
	Kit:Ready(names, 90)
	local ALL = {
		{
			{ "garden", 0.6 },
			{ "mill", 0.8 },
			{ "fetch", 0.3 },
			{ "collector", 0.8 },
			{ "post", 0.2 },
			{ "oven", 1.25 },
		},
		{
			{ "press", 0.42 },
			{ "dye", 0.7 },
			{ "rain", 0.7 },
			{ "dynamo", 0.7 },
			{ "copier", 0.4 },
			{ "tower", 0.6 },
		},
	}
	for i, list in ALL do
		local walkers = {}
		for n, one in list do
			local hero = Hero.New({ look = Looks.storm, now = true, stage = s.Core.Stage })
			hero.Floor = 0
			hero:Place(CFrame.new(-(n - 3.5) * 3.5, 0, 0) * CFrame.Angles(0, 0.45, 0))
			local act = "job" .. one[1]
			local walker = { Hero = hero, _gesture = act }
			hero:Pose(act)
			hero:Do(act, {})
			tools:Begin(walker, one[1])
			for _ = 1, math.floor(one[2] * 60) do
				hero:Step(1 / 60)
				tools:Step(1 / 60)
			end
			tools.shows[walker] = nil -- it stays as it is now
			walkers[n] = walker
		end
		s:Camera(CFrame.lookAt(Vector3.new(0, 4.4, -17), Vector3.new(0, 2.6, 0)), 44)
		s:Step(1 / 60)
		s:Shot("jobs " .. i)
		for _, walker in walkers do
			walker.Hero:Destroy()
		end
		for _, one in workspace:GetChildren() do
			if string.match(one.Name, "^toon/tool_") or string.match(one.Name, "tool_") then
				one:Destroy()
			end
		end
	end
end
