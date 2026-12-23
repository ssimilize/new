-- The adults of all 36 lines before one flat colour: tools/stars.py draws their star pictures from these.
return function(s)
	local C = s.Core.Critters
	local wall = Instance.new("Part")
	wall.Anchored, wall.Material, wall.Color = true, Enum.Material.Neon, Color3.new(1, 0, 1)
	wall.Size, wall.CFrame = Vector3.new(90, 90, 1), CFrame.new(0, 0, -30)
	wall.CastShadow = false
	wall.Parent = s.workspace
	local eye = CFrame.lookAt(Vector3.new(0, 503, 60), Vector3.new(0, 502.2, 0))
	wall.CFrame = CFrame.new(0, 502, -30)
	s:Camera(eye, 9)
	for _, line in s.Content.Lines.List do
		local pet = C.New({ line = line.id, form = 3, size = 4, still = true, own = true, detail = "full" })
		pet:Place(CFrame.new(0, 500, 0) * CFrame.Angles(0, math.pi + 0.6, 0))
		s:Step(0.6)
		local at = eye:PointToObjectSpace((pet.place * pet:Local("eyes")).Position)
		warn(string.format("EYES %s %.4f %.4f", line.id, at.X / -at.Z, at.Y / -at.Z))
		s:Shot(line.id)
		pet:Destroy()
		s:Step(0.05)
	end
end
