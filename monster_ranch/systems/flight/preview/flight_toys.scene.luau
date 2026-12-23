-- Everything the crew pets bring along for their shows.    python tools/shot.py flight/flight_toys --size 1600x900
return function(s)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Recipes = require(ReplicatedStorage.Packages.Craft.Recipes)
	local Toys = require(ReplicatedStorage.Systems.Flight.Kit.Toys)
	local Kit = s.Core.World.Kit
	local names = {}
	for name in Toys do
		table.insert(names, name)
	end
	table.sort(names)
	assert(Recipes, "no recipes")
	local up = CFrame.new(0, 400, 0)
	s.Core.Stage.World("toon", 0)
	for index, name in names do
		local x, y = (index - 1) % 10, (index - 1) // 10
		Kit:Put(
			name,
			up * CFrame.new(x * 6 - 27, 12 - y * 6, 0) * CFrame.Angles(0, -0.3, 0),
			{ parent = workspace }
		)
	end
	Kit:Ready(names, 40)
	s:Camera(up * CFrame.lookAt(Vector3.new(0, 0, 60), Vector3.zero), 33)
	s:Step(0.3)
	s:Shot("toys")
end
