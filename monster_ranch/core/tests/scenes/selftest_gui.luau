-- The interface, piece by piece: every kind of thing gui.js paints, on one screen; then guis in the world.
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
	local rgb, px = Color3.fromRGB, UDim2.fromOffset
	local gui =
		make("ScreenGui", { ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true }, s.gui)
	make(
		"Frame",
		{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(250, 246, 235), BorderSizePixel = 0 },
		gui
	)
	local count = 0
	-- A cell of the grid with its name under it.
	local function cell(name: string, props)
		local x, y = 14 + count % 9 * 124, 10 + count // 9 * 125
		count += 1
		make("TextLabel", {
			Position = px(x, y + 90),
			Size = px(112, 18),
			BackgroundTransparency = 1,
			Text = name,
			TextSize = 14,
			TextColor3 = rgb(60, 60, 80),
			FontFace = Font.fromEnum(Enum.Font.SourceSans),
		}, gui)
		local frame = make("Frame", {
			Position = px(x + 16, y + 8),
			Size = px(80, 74),
			BackgroundColor3 = rgb(90, 160, 255),
			BorderSizePixel = 0,
		}, gui)
		for key, value in props or {} do
			frame[key] = value
		end
		return frame
	end
	local two = ColorSequence.new(rgb(255, 80, 90), rgb(60, 90, 255))
	for _, kind in { "Linear", "Radial", "Conical" } do
		make(
			"UIGradient",
			{ Type = Enum.GradientType[kind], Color = two, Rotation = if kind == "Linear" then 45 else 0 },
			cell(kind, { BackgroundColor3 = Color3.new(1, 1, 1) })
		)
	end
	make(
		"UIGradient",
		{ Color = two, Scale = 0.25, TileMode = Enum.GradientTileMode.Repeat },
		cell("Repeat, 0.25", { BackgroundColor3 = Color3.new(1, 1, 1) })
	)
	make(
		"UIGradient",
		{ Color = two, Scale = 0.25, TileMode = Enum.GradientTileMode.Mirror },
		cell("Mirror, 0.25", { BackgroundColor3 = Color3.new(1, 1, 1) })
	)
	make("UIGradient", { Transparency = NumberSequence.new(0, 1), Rotation = 90 }, cell("fades down"))
	make("UICorner", { CornerRadius = UDim.new(0, 18) }, cell("corner 18"))
	make("UICorner", {
		TopLeftRadius = UDim.new(0, 30),
		TopRightRadius = UDim.new(0, 0),
		BottomLeftRadius = UDim.new(0, 0),
		BottomRightRadius = UDim.new(0.5, 0),
	}, cell("own corners"))
	cell("border 4", { BorderSizePixel = 4, BorderColor3 = rgb(30, 30, 40) })

	for _, at in { "Outer", "Center", "Inner" } do
		local frame = cell("stroke " .. at)
		make("UICorner", { CornerRadius = UDim.new(0, 14) }, frame)
		make(
			"UIStroke",
			{ Thickness = 6, Color = rgb(30, 30, 40), BorderStrokePosition = Enum.BorderStrokePosition[at] },
			frame
		)
	end
	make(
		"UIStroke",
		{ Thickness = 6, LineJoinMode = Enum.LineJoinMode.Miter, Color = rgb(30, 30, 40) },
		cell("stroke, sharp")
	)
	local rainbow = make(
		"UIStroke",
		{ Thickness = 6, Color = Color3.new(1, 1, 1) },
		cell("stroke, gradient", { BackgroundTransparency = 1 })
	)
	make("UIGradient", { Color = two }, rainbow)
	local soft = cell("shadow")
	make("UICorner", { CornerRadius = UDim.new(0, 14) }, soft)
	make("UIShadow", { BlurRadius = UDim.new(0, 14), Offset = px(0, 6), Transparency = 0.4 }, soft)
	local dent = cell("shadow, inset", { BackgroundColor3 = rgb(235, 230, 220) })
	make("UICorner", { CornerRadius = UDim.new(0, 14) }, dent)
	make(
		"UIShadow",
		{ BlurRadius = UDim.new(0, 12), Offset = px(0, 5), Inset = true, Transparency = 0.3 },
		dent
	)
	local turned = cell("turned 20", { Rotation = 20 })
	make("TextLabel", {
		Size = UDim2.fromScale(1, 0.5),
		Text = "with me",
		TextSize = 18,
		BackgroundColor3 = rgb(255, 220, 90),
	}, turned)
	local cut = cell("clips", { ClipsDescendants = true })
	make(
		"Frame",
		{ Size = px(60, 60), Position = px(45, 40), BackgroundColor3 = rgb(255, 120, 90), Rotation = 30 },
		cut
	)

	local group = make(
		"CanvasGroup",
		{ Size = UDim2.fromScale(1, 1), GroupTransparency = 0.5, BackgroundColor3 = rgb(90, 160, 255) },
		cell("CanvasGroup 0.5", { BackgroundTransparency = 1 })
	)
	make("UICorner", { CornerRadius = UDim.new(0, 24) }, group)
	make("Frame", { Size = px(60, 60), Position = px(40, 34), BackgroundColor3 = rgb(255, 120, 90) }, group)
	local path = make(
		"Path2D",
		{ Thickness = 6, Color3 = rgb(230, 60, 120) },
		cell("Path2D", { BackgroundTransparency = 0.8 })
	)
	path:SetControlPoints({
		Path2DControlPoint.new(px(6, 60), px(0, 0), px(10, -60)),
		Path2DControlPoint.new(px(40, 30), px(-20, 0), px(20, 0)),
		Path2DControlPoint.new(px(74, 60), px(-10, 40), px(0, 0)),
	})
	local editable = game:GetService("AssetService"):CreateEditableImage({ Size = Vector2.new(16, 16) })
	local pixels = buffer.create(16 * 16 * 4)
	for index = 0, 255 do
		local x, y = index % 16, index // 16
		buffer.writeu32(
			pixels,
			index * 4,
			0xFF000000 + (x * 16) + (y * 16) * 256 + (if (x + y) % 2 == 0 then 255 else 80) * 65536
		)
	end
	editable:WritePixelsBuffer(Vector2.zero, Vector2.new(16, 16), pixels)
	for _, sample in { "Default", "Pixelated" } do
		make("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			ImageContent = Content.fromObject(editable),
			ResampleMode = Enum.ResamplerMode[sample],
			BackgroundTransparency = 1,
		}, cell("pixels " .. sample))
	end
	local circle = "rbxasset://textures/whiteCircle.png"
	make("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		Image = circle,
		ImageColor3 = rgb(255, 210, 60),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
	}, cell("image, tinted"))
	make("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		Image = circle,
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = px(20, 20),
	}, cell("image, tiled"))
	local lit = make(
		"ImageLabel",
		{ Size = UDim2.fromScale(1, 1), Image = circle, BackgroundTransparency = 1 },
		cell("image, gradient", { BackgroundTransparency = 0.8 })
	)
	make("UIGradient", { Color = two, Transparency = NumberSequence.new(0, 0.8), Rotation = 90 }, lit)
	local small = cell("UIScale 0.5", { BackgroundTransparency = 0.8 })
	local half = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(255, 120, 90) }, small)
	make("UIScale", { Scale = 0.5 }, half)
	local list = cell("list, centred", { BackgroundTransparency = 0.8 })
	make("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4),
	}, list)
	for index = 1, 3 do
		make("Frame", {
			Size = px(20 * index, 16),
			BackgroundColor3 = Color3.fromHSV(index / 4, 0.7, 0.9),
			LayoutOrder = -index,
		}, list)
	end

	local function text(name: string, words: string, props)
		local label = make("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = words,
			TextSize = 20,
			TextColor3 = rgb(30, 30, 40),
			FontFace = Font.fromEnum(Enum.Font.GothamBold),
		}, cell(name, { BackgroundTransparency = 0.85 }))
		for key, value in props do
			label[key] = value
		end
		return label
	end
	text(
		"wrapped, left",
		"Many words here",
		{ TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left }
	)
	text("scaled", "Big", { TextScaled = true })
	text("cut off", "Far too long for this", { TextTruncate = Enum.TextTruncate.AtEnd, TextSize = 16 })
	text(
		"rich",
		'<b>a</b> <i>b</i> <u>c</u> <font color="#FF3355" size="28">D</font> <s>e</s>',
		{ RichText = true, FontFace = Font.fromEnum(Enum.Font.SourceSans) }
	)
	make(
		"UIStroke",
		{ Thickness = 4, Color = rgb(30, 30, 40) },
		text(
			"stroke on text",
			"WOW",
			{ TextSize = 34, TextColor3 = rgb(255, 210, 60), FontFace = Font.fromEnum(Enum.Font.LuckiestGuy) }
		)
	)
	make(
		"UIGradient",
		{ Color = two },
		text("gradient on text", "WOW", {
			TextSize = 34,
			TextColor3 = Color3.new(1, 1, 1),
			FontFace = Font.fromEnum(Enum.Font.LuckiestGuy),
		})
	)
	text("emoji, accents", "ñ ã é ¡", { TextSize = 24 })
	local view = make("ViewportFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = rgb(120, 120, 140),
		LightColor = Color3.new(1, 1, 1),
		LightDirection = Vector3.new(-1, -1, -1),
	}, cell("ViewportFrame"))
	local eye =
		make("Camera", { CFrame = CFrame.lookAt(Vector3.new(3, 3, 5), Vector3.zero), FieldOfView = 40 }, view)
	view.CurrentCamera = eye
	make("Part", {
		Size = Vector3.new(2, 2, 2),
		Color = rgb(255, 120, 90),
		Material = Enum.Material.SmoothPlastic,
		CFrame = CFrame.Angles(0, 0.4, 0),
	}, view)
	local scroll = make("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		CanvasSize = px(0, 200),
		CanvasPosition = Vector2.new(0, 40),
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = rgb(30, 30, 40),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, cell("scrolled 40", { BackgroundTransparency = 0.8 }))
	for index = 0, 5 do
		make("TextLabel", {
			Size = px(60, 28),
			Position = px(4, index * 34),
			Text = "row " .. index,
			TextSize = 16,
			BackgroundColor3 = rgb(255, 255, 255),
		}, scroll)
	end
	s:Step(0.05)
	s:Shot("interface")
	gui:Destroy()

	-- Guis in the world: a sign in the air, one that is always on top, one on a wall.
	workspace.Ground.Color = rgb(116, 200, 90)
	local wall = make("Part", {
		Size = Vector3.new(8, 5, 0.5),
		CFrame = CFrame.new(3, 2.5, 0) * CFrame.Angles(0, -0.4, 0),
		Color = rgb(240, 230, 210),
		Anchored = true,
		Material = Enum.Material.SmoothPlastic,
	}, workspace)
	local face = make("SurfaceGui", {
		Face = Enum.NormalId.Back,
		PixelsPerStud = 40,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
	}, wall)
	local board = make("TextLabel", {
		Size = UDim2.fromScale(0.9, 0.5),
		Position = UDim2.fromScale(0.05, 0.1),
		Text = "On the wall",
		TextScaled = true,
		BackgroundColor3 = rgb(255, 210, 60),
	}, face)
	make("UICorner", {}, board)
	for index, top in { false, true } do
		local post = make("Part", {
			Size = Vector3.new(1, 3, 1),
			CFrame = CFrame.new(-7 + index * 3.4, 1.5, -3),
			Anchored = true,
			Color = rgb(160, 110, 80),
		}, workspace)
		local sign = make("BillboardGui", {
			Size = UDim2.fromScale(3, 1),
			StudsOffset = Vector3.new(0, 2.4, 0),
			AlwaysOnTop = top,
			LightInfluence = 0,
		}, post)
		local label = make("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			Text = if top then "on top" else "hidden",
			TextScaled = true,
			BackgroundColor3 = rgb(255, 255, 255),
		}, sign)
		make("UICorner", { CornerRadius = UDim.new(0.3, 0) }, label)
	end
	make("Part", {
		Size = Vector3.new(8, 4.6, 0.4),
		CFrame = CFrame.new(-2.5, 2.3, 1),
		Anchored = true,
		Color = rgb(120, 180, 255),
		Transparency = 0,
	}, workspace)
	s:Camera(CFrame.lookAt(Vector3.new(0, 7, 14), Vector3.new(0, 2.5, 0)), 50)
	s:Step(0.05)
	s:Shot("in the world")
end
