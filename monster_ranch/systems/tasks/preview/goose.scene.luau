-- The goose on foot, from two sides. python tools/shot.py tasks/goose --size 568x320
return function(s)
	local Kit = s.Core.World.Kit
	Kit:Ready({ "toon/task_goose" }, 60)
	local ground = s.c.Instance.new("Part")
	ground.Size, ground.Position, ground.Anchored = Vector3.new(300, 2, 300), Vector3.new(0, -1, 0), true
	ground.Color, ground.Parent = Color3.fromRGB(116, 219, 76), s.workspace
	for n, turn in { -30, 70, 200 } do
		Kit:Put("toon/task_goose", CFrame.new(n * 9 - 18, 0, 0) * CFrame.Angles(0, math.rad(turn), 0))
	end
	s:Camera(CFrame.lookAt(Vector3.new(0, 8, 24), Vector3.new(0, 4, 0)), 50)
	s:Step(0.5)
	s:Shot("a goose on foot")
end
