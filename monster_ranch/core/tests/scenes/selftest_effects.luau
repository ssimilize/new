-- Highlights, beams, trails, particles, lamps, decals, see-through things, at four moments.
return function(s)
	s:Bare()
	local function make(class: string, props, parent)
		local thing = Instance.new(class)
		for key, value in props do
			thing[key] = value
		end
		thing.Parent = parent
		return thing
	end
	local function part(size, at, color, material, more)
		local p = make("Part", {
			Size = size,
			CFrame = CFrame.new(at),
			Color = color,
			Material = material or Enum.Material.SmoothPlastic,
			Anchored = true,
		}, workspace)
		for key, value in more or {} do
			p[key] = value
		end
		return p
	end
	workspace.Ground.Color = Color3.fromRGB(70, 74, 110)
	workspace.Ground.Material = Enum.Material.SmoothPlastic
	game:GetService("Lighting").Brightness = 1.2
	local one = Vector3.one

	-- Highlights: always on top, and only where it can be seen (the wall covers half of both).
	for index, mode in { Enum.HighlightDepthMode.AlwaysOnTop, Enum.HighlightDepthMode.Occluded } do
		local ball = part(
			one * 3,
			Vector3.new(-13 + (index - 1) * 5, 1.5, 0),
			Color3.fromRGB(120, 200, 255),
			nil,
			{ Shape = Enum.PartType.Ball }
		)
		make("Highlight", {
			DepthMode = mode,
			FillColor = Color3.fromRGB(255, 80, 120),
			FillTransparency = 0.5,
			OutlineColor = Color3.new(1, 1, 1),
		}, ball)
	end
	part(Vector3.new(9, 1.6, 0.5), Vector3.new(-10.5, 0.8, 3), Color3.fromRGB(200, 170, 120))

	-- A beam between two attachments, with a texture that runs along it; and one that lies flat.
	local a = part(one, Vector3.new(-5, 1, 0), Color3.new(1, 1, 1))
	local b = part(one, Vector3.new(2, 1, 0), Color3.new(1, 1, 1))
	local a0 = make("Attachment", { CFrame = CFrame.Angles(0, 0, math.pi / 2) }, a)
	local a1 = make("Attachment", { CFrame = CFrame.Angles(0, 0, -math.pi / 2) }, b)
	make("Beam", {
		Attachment0 = a0,
		Attachment1 = a1,
		CurveSize0 = 5,
		CurveSize1 = 5,
		Width0 = 0.4,
		Width1 = 1.4,
		FaceCamera = true,
		Segments = 24,
		Color = ColorSequence.new(Color3.fromRGB(255, 220, 60), Color3.fromRGB(255, 60, 160)),
		LightEmission = 1,
		Transparency = NumberSequence.new(0),
		LightInfluence = 0,
	}, a)
	local f0, f1 = make("Attachment", {}, a), make("Attachment", {}, b)
	make("Beam", {
		Attachment0 = f0,
		Attachment1 = f1,
		Width0 = 1,
		Width1 = 1,
		Texture = "rbxasset://textures/particles/sparkles_main.dds",
		TextureMode = Enum.TextureMode.Wrap,
		TextureLength = 1,
		TextureSpeed = 1,
		LightEmission = 0.5,
		FaceCamera = true,
		Transparency = NumberSequence.new(0),
	}, a)

	-- A trail behind a ball that flies in a circle.
	local ball = part(
		one * 0.8,
		Vector3.zero,
		Color3.fromRGB(255, 240, 120),
		Enum.Material.Neon,
		{ Shape = Enum.PartType.Ball }
	)
	make("Trail", {
		Attachment0 = make("Attachment", { Position = Vector3.new(0, 0.4, 0) }, ball),
		Attachment1 = make("Attachment", { Position = Vector3.new(0, -0.4, 0) }, ball),
		Lifetime = 0.7,
		Color = ColorSequence.new(Color3.fromRGB(255, 240, 120), Color3.fromRGB(255, 80, 60)),
		Transparency = NumberSequence.new(0, 1),
		WidthScale = NumberSequence.new(1, 0.2),
		LightEmission = 0.8,
		FaceCamera = true,
	}, ball)

	-- Particles: a fire that burns all the time and a burst.
	local pot =
		part(Vector3.new(2, 1, 2), Vector3.new(12, 0.5, 0), Color3.fromRGB(90, 60, 50), Enum.Material.Slate)
	make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/fire_main.dds",
		Rate = 40,
		Lifetime = NumberRange.new(0.6, 1),
		Speed = NumberRange.new(3, 5),
		Size = NumberSequence.new(1.6, 0.2),
		LightEmission = 0.9,
		SpreadAngle = Vector2.new(12, 12),
		RotSpeed = NumberRange.new(-90, 90),
		Color = ColorSequence.new(Color3.fromRGB(255, 200, 80), Color3.fromRGB(255, 60, 20)),
	}, pot)
	make("PointLight", { Color = Color3.fromRGB(255, 140, 60), Range = 12, Brightness = 3 }, pot)
	local burst = make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/sparkles_main.dds",
		Enabled = false,
		Lifetime = NumberRange.new(0.8),
		Speed = NumberRange.new(9),
		Size = NumberSequence.new(0.8, 0),
		SpreadAngle = Vector2.new(180, 180),
		Drag = 3,
		LightEmission = 1,
		Color = ColorSequence.new(Color3.fromRGB(160, 230, 255)),
	}, make("Attachment", { WorldPosition = Vector3.new(16, 4, -2) }, workspace.Ground))
	make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds",
		Rate = 6,
		Lifetime = NumberRange.new(1.5),
		Speed = NumberRange.new(2),
		Size = NumberSequence.new(1, 3),
		Transparency = NumberSequence.new(0.4, 1),
		Color = ColorSequence.new(Color3.fromRGB(230, 230, 240)),
	}, part(one, Vector3.new(17, 0.5, 3), Color3.fromRGB(150, 150, 160)))

	-- Glass hides the see-through ball behind it, plastic does not. A spot lamp and a picture on a block.
	part(
		Vector3.new(2.4, 2.4, 0.3),
		Vector3.new(-13, 1.2, 8),
		Color3.fromRGB(180, 230, 255),
		Enum.Material.Glass,
		{ Transparency = 0.6 }
	)
	part(
		Vector3.new(2.4, 2.4, 0.3),
		Vector3.new(-9.6, 1.2, 8),
		Color3.fromRGB(180, 230, 255),
		nil,
		{ Transparency = 0.6 }
	)
	for _, x in { -13, -9.6 } do
		part(
			one * 1.4,
			Vector3.new(x, 1.2, 6),
			Color3.fromRGB(255, 80, 80),
			nil,
			{ Shape = Enum.PartType.Ball, Transparency = 0.4 }
		)
	end
	local lamp = part(Vector3.new(1, 0.3, 1), Vector3.new(-3, 6, 7), Color3.new(1, 1, 1), Enum.Material.Neon)
	make("SpotLight", {
		Face = Enum.NormalId.Bottom,
		Angle = 60,
		Range = 14,
		Brightness = 6,
		Color = Color3.fromRGB(255, 250, 200),
	}, lamp)
	local block = part(one * 2.4, Vector3.new(3, 1.2, 7), Color3.fromRGB(255, 200, 60))
	make(
		"Decal",
		{ Texture = "rbxasset://textures/particles/sparkles_main.dds", Face = Enum.NormalId.Back },
		block
	)
	make("Texture", {
		Texture = "rbxasset://textures/whiteCircle.png",
		Face = Enum.NormalId.Top,
		StudsPerTileU = 0.6,
		StudsPerTileV = 0.6,
		Color3 = Color3.fromRGB(255, 80, 80),
	}, block)
	local hat = part(Vector3.new(2, 2, 2), Vector3.new(7, 1.4, 7), Color3.fromRGB(110, 220, 130))
	make("SpecialMesh", { MeshType = Enum.MeshType.Sphere, Scale = Vector3.new(1.4, 0.7, 1.4) }, hat)

	s:Camera(CFrame.lookAt(Vector3.new(1, 9, 26), Vector3.new(1, 2.5, 2)), 50)
	local time = 0
	local function run(seconds: number)
		local left = seconds
		while left > 0 do
			time += 1 / 30
			left -= 1 / 30
			ball.CFrame = CFrame.new(7 + math.cos(time * 7) * 3, 4.5 + math.sin(time * 7) * 2.4, -1)
			s:Step(1 / 30)
		end
	end
	run(1.2)
	for index = 1, 4 do
		if index == 2 then
			burst:Emit(30)
		end
		run(0.12)
		s:Shot("effects " .. index)
	end
end
