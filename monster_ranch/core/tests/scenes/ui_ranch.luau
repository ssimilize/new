-- The screen at home: Jump, Feed, stars, the round buttons, a bubble with a wish. Jump breathes on the beat.
--   python tools/shot.py ui_ranch --size 568x320        python tools/shot.py ui_ranch --size 1136x640
local function world(s)
	local Instance = s.c.Instance
	local function part(size, at, colour, shape)
		local p = Instance.new("Part")
		p.Size, p.Position, p.Color, p.Anchored = size, at, colour, true
		p.Material = Enum.Material.SmoothPlastic
		if shape then
			p.Shape = shape
		end
		p.Parent = s.workspace
		return p
	end
	part(Vector3.new(400, 4, 400), Vector3.new(0, -2, 0), Color3.fromRGB(116, 219, 76))
	for index = 0, 5 do
		local tower = part(
			Vector3.new(7, 24 - index * 2.5, 24 - index * 2.5),
			Vector3.new(-16, 5 + index * 9, -70),
			s.Content.Worlds.List[index + 1].colours.second,
			Enum.PartType.Cylinder
		)
		tower.CFrame = tower.CFrame * CFrame.Angles(0, 0, math.pi / 2)
	end
	for index = 1, 7 do
		part(
			Vector3.new(6, 6, 6) * (1 + index % 3 * 0.5),
			Vector3.new(-60 + index * 19, 3, -45 - index % 2 * 12),
			Color3.fromRGB(87, 194, 46),
			Enum.PartType.Ball
		)
	end
	s:Camera(CFrame.lookAt(Vector3.new(4, 7, 14), Vector3.new(0, 8, -20)), 70)
	return part
end

return function(s)
	local Live = s.Packages.Live
	local UI = s.Core.UI
	local part = world(s)
	local pet =
		part(Vector3.new(4, 4, 4), Vector3.new(-6, 2, -8), Color3.fromRGB(255, 210, 63), Enum.PartType.Ball)
	local stars = Live.Value(1250)
	local stop = UI.Mount(nil, function()
		UI.Hud:Add({
			id = "stars",
			slot = "topLeft",
			build = function()
				return UI.Stars({ Value = stars })
			end,
		})
		for index, item in
			{ { "friends", "Team" }, { "book", "Book" }, { "cloud", "Wishes" }, { "gear", "More" } }
		do
			UI.Hud:Add({
				id = item[2],
				slot = "left",
				order = index,
				build = function()
					return UI.Round({ Icon = item[1], Text = item[2] })
				end,
			})
		end
		UI.Hud:Add({
			id = "jump",
			slot = "bottomRight",
			order = 1,
			build = function()
				return UI.Thumb({ Icon = "jump", Text = "Jump", Wants = true })
			end,
		})
		UI.Hud:Add({
			id = "feed",
			slot = "bottomRight",
			order = 2,
			build = function()
				return UI.Thumb({ Icon = "feed", Text = "Feed", Size = 76, Kind = "soft" })
			end,
		})
		UI.Bubble({
			At = pet,
			Up = 2.4,
			Size = Vector2.new(66, 62),
			Wants = true,
			Children = UI.Icon(
				"bowl",
				{ Size = 44, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }
			),
		})
		return nil
	end)
	s:Step(0.35)
	s:Shot("arriving")
	s:Step(1.4)
	s:Shot("toon")
	UI.Toast({ Text = "A twin was born!", Icon = "twin", Kind = "good" })
	stars(12400)
	s:Step(0.5)
	s:Shot("news")
	s:Step(4)
	for _, id in { "plush", "moon" } do
		UI.Skin(id)
		s:Step(0.7)
		s:Shot(id)
	end
	UI.Skin("toon")
	s.kernel.Prefs.LeftHanded(true)
	s.kernel.Prefs.Language("pt")
	s:Step(1)
	s:Shot("left hand, pt")
	stop()
end
