-- The materials the game may use, on light pink balls and blocks: compare with the pictures from Studio.
return function(s)
	s:Bare()
	local M = Enum.Material
	local rows = {
		{ M.SmoothPlastic, M.Plastic, M.Ice, M.Glass, M.CeramicTiles, M.Neon, M.ForceField, M.Foil },
		{ M.Snow, M.Sand, M.Salt, M.Limestone, M.Plaster, M.Leather, M.Wood, M.Glacier },
		{ M.Carpet, M.Marble, M.Concrete, M.Rubber, M.Metal, M.Cardboard, M.Slate, M.Sandstone },
		{ M.Fabric, M.Granite, M.Rock, M.Basalt, M.Mud, M.Ground, M.Grass, M.LeafyGrass },
	}
	workspace.Ground.Color = Color3.fromRGB(116, 219, 76)
	workspace.Ground.Material = M.SmoothPlastic
	for r, row in rows do
		for i, material in row do
			local ball = Instance.new("Part")
			ball.Shape = Enum.PartType.Ball
			ball.Size = Vector3.new(4, 4, 4)
			ball.Color = Color3.fromRGB(255, 190, 220)
			ball.Material = material
			ball.Transparency = if material == M.Glass then 0.4 else 0
			ball.Anchored = true
			ball.CFrame = CFrame.new((i - 4.5) * 5, 2, (r - 1) * 60)
			ball.Parent = workspace
			local sign = Instance.new("BillboardGui")
			sign.Size = UDim2.fromScale(5, 0.9)
			sign.StudsOffsetWorldSpace = Vector3.new(0, 2.8, 0)
			sign.LightInfluence = 0
			sign.Parent = ball
			local label = Instance.new("TextLabel")
			label.Size = UDim2.fromScale(1, 1)
			label.BackgroundTransparency = 1
			label.TextScaled = true
			label.Text = material.Name
			label.Parent = sign
		end
	end
	for r = 1, #rows do
		s:Camera(CFrame.lookAt(Vector3.new(0, 5, (r - 1) * 60 + 27), Vector3.new(0, 2, (r - 1) * 60)), 50)
		s:Step(0.05)
		s:Shot("materials " .. r)
	end
end
