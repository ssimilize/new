-- Who wants to cross, and what is left of the old bridge.
-- python tools/shot.py tasks/bridge_folk --size 1136x640
return function(s)
	local Kit = s.Core.World.Kit
	local names = {
		"toon/task_ant",
		"toon/task_guest",
		"toon/task_bride",
		"toon/task_groom",
		"toon/task_snail",
		"toon/task_stump",
	}
	Kit:Ready(names, 60)
	local ground = s.c.Instance.new("Part")
	ground.Size, ground.Position, ground.Anchored = Vector3.new(300, 2, 300), Vector3.new(0, -1, 0), true
	ground.Color, ground.Parent = Color3.fromRGB(116, 219, 76), s.workspace
	local x = -17
	for index, name in names do
		local wide = ({ 5, 5, 5, 5, 11, 12 })[index]
		x += wide / 2
		Kit:Put(name, CFrame.new(x, 0, 0) * CFrame.Angles(0, math.rad(-32), 0))
		x += wide / 2
	end
	s:Camera(CFrame.lookAt(Vector3.new(0, 11, 34), Vector3.new(0, 4, 0)), 50)
	s:Step(0.5)
	s:Shot("folk")
	s:Camera(CFrame.lookAt(Vector3.new(-9, 5, 14), Vector3.new(-9, 2.4, 0)), 50)
	s:Step(0.1)
	s:Shot("the wedding")
end
