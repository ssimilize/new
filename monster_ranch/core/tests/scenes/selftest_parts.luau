-- Every shape of part, a mesh made at run time with an ink shell, a glass ball, neon, text on the screen.
return function(s)
	s:Bare()
	local workspace = s.workspace
	local function part(shape, x, z, color, material, size)
		local p = Instance.new("Part")
		p.Shape = shape
		p.Size = size or Vector3.new(3, 3, 3)
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CFrame = CFrame.new(x, p.Size.Y / 2, z)
		p.Parent = workspace
		return p
	end
	workspace.Ground.Color = Color3.fromRGB(116, 219, 76)
	workspace.Ground.Material = Enum.Material.SmoothPlastic
	part(Enum.PartType.Block, -8, 0, Color3.fromRGB(255, 90, 95))
	part(Enum.PartType.Ball, -4, 0, Color3.fromRGB(255, 170, 225))
	part(Enum.PartType.Cylinder, 0, 0, Color3.fromRGB(63, 180, 255))
	part(Enum.PartType.Wedge, 4, 0, Color3.fromRGB(255, 210, 63))
	part(Enum.PartType.CornerWedge, 8, 0, Color3.fromRGB(160, 100, 255))
	part(Enum.PartType.Ball, -6, 5, Color3.fromRGB(120, 255, 200), Enum.Material.Neon, Vector3.new(2, 2, 2))

	local mesh = game:GetService("AssetService"):CreateEditableMesh()
	local function ball(r, flip, paint)
		local rows, cols, ids = 12, 18, {}
		for i = 0, rows do
			for j = 0, cols do
				local a, b = math.pi * i / rows, 2 * math.pi * j / cols
				local n = Vector3.new(math.sin(a) * math.cos(b), math.cos(a), math.sin(a) * math.sin(b))
				local color = paint or Color3.fromHSV(j / cols, 0.45, if n.Y > 0 then 1 else 0.7)
				ids[i * (cols + 1) + j] = {
					mesh:AddVertex(n * r),
					mesh:AddNormal(if flip then -n else n),
					mesh:AddColor(color, 1),
				}
			end
		end
		for i = 0, rows - 1 do
			for j = 0, cols - 1 do
				local a = ids[i * (cols + 1) + j]
				local b = ids[(i + 1) * (cols + 1) + j]
				local c = ids[(i + 1) * (cols + 1) + j + 1]
				local d = ids[i * (cols + 1) + j + 1]
				local quad = if flip then { a, b, c, d } else { a, d, c, b }
				for t = 3, 4 do
					local face = mesh:AddTriangle(quad[1][1], quad[t - 1][1], quad[t][1])
					mesh:SetFaceNormals(face, { quad[1][2], quad[t - 1][2], quad[t][2] })
					mesh:SetFaceColors(face, { quad[1][3], quad[t - 1][3], quad[t][3] })
				end
			end
		end
	end
	ball(1.5, false)
	ball(1.6, true, Color3.new(0, 0, 0))
	local made = game:GetService("AssetService"):CreateMeshPartAsync(Content.fromObject(mesh))
	made.Anchored = true
	made.CFrame = CFrame.new(1, 1.7, 5)
	made.Parent = workspace
	s:Avatar(CFrame.new(6, 0, 4) * CFrame.Angles(0, math.pi, 0))

	local gui = Instance.new("ScreenGui")
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = s.gui
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromOffset(300, 60)
	label.Position = UDim2.new(0.5, 0, 0, 10)
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.BackgroundColor3 = Color3.fromRGB(255, 210, 63)
	label.FontFace = Font.fromEnum(Enum.Font.FredokaOne)
	label.TextSize = 32
	label.Text = "Shapes and light"
	label.Parent = gui
	Instance.new("UICorner", label).CornerRadius = UDim.new(0, 16)

	local eye = CFrame.lookAt(Vector3.new(0, 7, 17), Vector3.new(0, 1.5, 1))
	for index = 1, 4 do
		s:Camera(CFrame.Angles(0, math.rad(12 * (index - 2)), 0) * eye, 50)
		s:Step(0.05)
		s:Shot("turn " .. index)
	end
	s:Camera(CFrame.lookAt(Vector3.new(3, 5.5, -13), Vector3.new(0, 1.5, 0)), 50)
	s:Shot("from behind")
	s:Camera(CFrame.lookAt(Vector3.new(0, 30, 0.1), Vector3.new(0, 0, 0)), 40)
	s:Shot("from above")
end
