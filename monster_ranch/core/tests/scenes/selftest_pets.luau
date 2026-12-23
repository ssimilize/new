-- The pets' real bodies on their bones: standing, walking, leaping, and a crowd in another light.
return function(s)
	local Critters = s.Core.Critters
	workspace.Ground.Color = Color3.fromRGB(116, 219, 76)
	workspace.Ground.Material = Enum.Material.SmoothPlastic
	local lines = {}
	for _, line in Critters.Lines or { "staticat" } do
		table.insert(lines, if type(line) == "table" then line.id else line)
	end
	local one = Critters.New({ line = lines[1] or "staticat", form = 2 })
	one:Place(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.rad(150), 0))
	s:Avatar(CFrame.new(-6, 0, -2) * CFrame.Angles(0, math.pi, 0))
	local function look(from: Vector3, at: Vector3)
		s:Camera(CFrame.lookAt(from, at), 50)
	end
	look(Vector3.new(0, 4, 12), Vector3.new(0, 2, 0))
	s:Step(0.5)
	s:Shot("stands")
	one:WalkTo(Vector3.new(8, 0, 0))
	for step = 1, 3 do
		s:Step(0.12)
		s:Shot("walks " .. step)
	end
end
