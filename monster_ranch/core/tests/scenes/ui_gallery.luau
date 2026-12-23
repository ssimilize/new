-- Every block of the interface kit in every state, once in each of the nine crafts.
--   python tools/shot.py ui_gallery --size 1136x640
return function(s)
	local Live = s.Packages.Live
	local UI = s.Core.UI
	local ORDER = { "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }

	for _, world in ORDER do
		local row = s.Content.Worlds.ById[world]
		UI.Skin(world)
		s.kernel.Core.UI.Hud:Mode("off")
		local stop = UI.Mount(s.kernel.Router.Layer, function()
			local tab, on, off, volume =
				Live.Value("crew"), Live.Value(true), Live.Value(false), Live.Value(0.6)
			local function at(x: number, y: number)
				return UDim2.fromOffset(x, y)
			end
			local function text(style: string, y: number, words: string)
				return UI.Text({
					Text = words,
					Raw = true,
					Style = style,
					Align = "left",
					Position = at(0, y),
					Size = UDim2.new(1, 0, 0, 30),
				})
			end
			return UI.Make("Frame", {
				Size = UDim2.fromScale(1, 1),
				Children = {
					UI.Make(
						"UIGradient",
						{ Rotation = 90, Color = ColorSequence.new(row.sky.top, row.sky.horizon) }
					),
					UI.Thumb({ Icon = "jump", Text = "Jump", Position = at(20, 14), Wants = true }),
					UI.Thumb({
						Icon = "feed",
						Text = "Feed",
						Position = at(130, 32),
						Size = 76,
						Kind = "soft",
					}),
					UI.Trick({
						Icon = "bolt",
						Text = "Thunder",
						Fill = Live.Value(0.45),
						Position = at(222, 32),
					}),
					UI.Trick({ Icon = "flame", Text = "Ember", Fill = Live.Value(1), Position = at(314, 32) }),
					UI.Button({
						Text = "Fly again",
						Icon = "rocket",
						Kind = "main",
						Big = "large",
						Width = 210,
						Position = at(20, 142),
					}),
					UI.Button({ Text = "Rename", Icon = "book", Width = 160, Position = at(242, 148) }),
					UI.Button({
						Text = "Later",
						Kind = "plain",
						Big = "small",
						Width = 104,
						Position = at(414, 154),
					}),
					UI.Button({
						Text = "Hatch",
						Icon = "egg",
						Kind = "good",
						Width = 140,
						Position = at(20, 222),
					}),
					UI.Button({ Text = "Let go", Kind = "bad", Width = 122, Position = at(172, 222) }),
					UI.Button({
						Text = "Wear",
						Icon = "bag",
						Off = "First reach the Moon",
						Width = 132,
						Position = at(306, 222),
					}),
					UI.Button({ Text = "Wait", Busy = true, Width = 90, Position = at(450, 222) }),
					UI.Round({ Icon = "friends", Position = at(414, 34), Badge = 3 }),
					UI.Round({ Icon = "book", Position = at(470, 34), Kind = "card" }),
					UI.Round({ Icon = "gear", Position = at(414, 92), Kind = "main" }),
					UI.Round({ Icon = "lock", Position = at(470, 92), Off = true }),
					UI.Toggle({ Value = on, Position = at(20, 290) }),
					UI.Toggle({ Value = off, Position = at(114, 290) }),
					UI.Slider({
						Value = volume,
						Icon = "music",
						Size = UDim2.fromOffset(200, 46),
						Position = at(214, 290),
					}),
					UI.Ring({
						Value = Live.Value(0.7),
						Size = 62,
						Position = at(430, 284),
						Children = UI.Icon("clock", { Size = UDim2.fromScale(1, 1) }),
					}),
					UI.Tabs({
						Tabs = {
							{ id = "crew", text = "Crew", icon = "paw" },
							{ id = "bag", text = "Bag", icon = "bag" },
							{ id = "map", text = "Map", icon = "tower" },
						},
						Value = tab,
						Position = at(20, 348),
						Size = UDim2.fromOffset(330, 48),
					}),
					UI.Bar({
						Value = Live.Value(0.45),
						Ghost = Live.Value(0.7),
						Icon = "star",
						Text = "45 kg",
						Position = at(20, 412),
						Size = UDim2.fromOffset(250, 24),
					}),
					UI.Bar({
						Value = Live.Value(0.8),
						Kind = "good",
						Position = at(290, 412),
						Size = UDim2.fromOffset(200, 24),
					}),
					UI.Stars({ Value = Live.Value(12480), Position = at(365, 350) }),

					UI.Panel({
						Title = "Team",
						Icon = "friends",
						AnchorPoint = Vector2.zero,
						Position = at(560, 24),
						Size = UDim2.fromOffset(276, 250),
						Scroll = false,
						Main = { UI.Button({ Text = "Best", Kind = "main", Icon = "crown", Width = 130 }) },
						Children = {
							text("title", 0, "Headline 123"),
							text("head", 32, "A smaller headline"),
							text("body", 60, "Plain words, easy to read."),
							text("small", 84, "Small, but never below 15."),
						},
					}),
					UI.Card({
						Position = at(560, 296),
						Size = UDim2.fromOffset(140, 96),
						Children = {
							UI.Icon("gift", { Size = 48, Position = at(0, 14) }),
							UI.Text({
								Text = "Gift",
								Raw = true,
								Style = "head",
								Position = at(50, 6),
								Size = UDim2.new(1, -50, 0, 30),
							}),
							UI.Text({
								Text = "2h 10m",
								Raw = true,
								Style = "small",
								Muted = true,
								Position = at(50, 38),
								Size = UDim2.new(1, -50, 0, 22),
							}),
						},
					}),
					UI.Portrait({
						Pet = { line = "staticat", form = 2 },
						Text = "340 kg",
						Raw = true,
						Position = at(712, 296),
						Size = 84,
					}),
					UI.Portrait({ Position = at(806, 296), Size = 52, Pet = nil }),
					UI.Count({
						Value = Live.Value(1234567),
						Style = "huge",
						On = "sky",
						Position = at(560, 398),
						Size = UDim2.fromOffset(280, 50),
					}),
				},
			})
		end)
		s:Step(1.3)
		s:Shot(row.name)
		stop()
	end
end
