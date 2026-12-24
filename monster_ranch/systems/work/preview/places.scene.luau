-- The twelve workplaces with what they make, two to a picture. python tools/shot.py work/places --strip 2 --size 1136x640
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Config = require(replicated.Systems.Work.Config)
	local Places = require(replicated.Systems.Work.Places)
	local Rig = require(replicated.Systems.Decor.Rig)
	local Kit = s.Core.World.Kit
	s.Core.Stage.World("toon", 0)
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position = true, Vector3.new(600, 2, 600), Vector3.new(0, -1.05, 0)
	ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	for first = 1, #Config.List, 2 do
		local made, names = {}, {}
		local function put(name, cframe)
			table.insert(made, Kit:Put(name, cframe))
			table.insert(names, name)
		end
		for i = 0, 1 do
			local place = Config.List[first + i]
			local at = CFrame.new(-7.5 + i * 15, 0, 0) * CFrame.Angles(0, math.rad(12 - i * 24), 0)
			for _, part in Places.row(place.id).parts do
				put(part.recipe, at * Rig.Rest(part))
			end
			if place.makes then
				for _, offset in Places.HEAPS do
					put("toon/good_" .. place.makes, at * CFrame.new(offset))
				end
			end
		end
		local avatar = s:Avatar(CFrame.new(0, 3, 5) * CFrame.Angles(0, math.pi, 0))
		Kit:Ready(names, 90)
		s:Camera(CFrame.lookAt(Vector3.new(0, 9.5, 27), Vector3.new(0, 4, 0)), 42)
		s:Step(0.2)
		s:Shot(Config.List[first].name .. ", " .. Config.List[first + 1].name)
		avatar:Destroy()
		for _, thing in made do
			Kit:Drop(thing)
		end
	end
end
