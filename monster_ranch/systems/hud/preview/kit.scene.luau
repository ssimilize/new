-- Every part of the kit in all nine stuffs. Quick: python labs/hud/dry.py kit --size 390x410
--   python tools/shot.py hud/kit --size 390x410 --strip 3   (the whole game around it; long)
local LANDS = { "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
local BACK = { 0x74C46C, 0x79BDEB, 0xD8986A, 0xC6B4E4, 0x7A52A8, 0x69A07E, 0x77736B, 0xB8CDF2, 0x3E4680 }
local LINES =
	{ "cindlet", "bubblin", "cometkit", "budling", "brassling", "aurowl", "boolet", "batterfly", "dawnling" }

local FIRST, LAST = 1, 9

return function(s)
	s:Play({ systems = {}, clients = { "hud" } }, function(c, _h, _player)
		local ctx = c.kernel:Get("Hud")
		local Kit = ctx.Kit
		local UI = s.Core.UI
		local Make = UI.Make
		Kit.Loom.Share = 5
		for index = FIRST, LAST do
			local land = LANDS[index]
			UI.Skin(land)
			local value = 0.35 + index * 0.06
			local stop = UI.Mount(s.gui, function()
				return Make("ScreenGui", {
					DisplayOrder = 50,
					ScreenInsets = Enum.ScreenInsets.None,
					Children = {
						Make("Frame", {
							Size = UDim2.fromScale(1, 1),
							BackgroundColor3 = Color3.fromHex(string.format("%06x", BACK[index])),
						}),
						Kit.Page({
							Title = "Album",
							Width = 330,
							Height = 226,
							Position = UDim2.fromOffset(14, 16),
							Close = function() end,
							Children = {
								Kit.Text({
									Text = "She sleeps where the hill is warm.",
									Raw = true,
									Align = "left",
									Size = UDim2.fromOffset(180, 50),
								}),
								Kit.Text({
									Text = "¿Mañana? Às três, coração.",
									Raw = true,
									Style = "small",
									Align = "left",
									Position = UDim2.fromOffset(0, 52),
									Size = UDim2.fromOffset(180, 22),
								}),
								Kit.Thread({ Value = value, Width = 180, Position = UDim2.fromOffset(0, 84) }),
								Kit.Picture({
									Line = LINES[index],
									Form = 3,
									Size = 100,
									Still = true,
									Position = UDim2.fromOffset(192, 6),
								}),
								Kit.Button({
									Text = "Feed",
									Icon = "bowl",
									Width = 138,
									Position = UDim2.fromOffset(0, 112),
									Do = function() end,
								}),
								Kit.Button({
									Text = "Later",
									Tone = "soft",
									Width = 110,
									Position = UDim2.fromOffset(150, 112),
									Do = function() end,
								}),
							},
						}),
						Kit.Label({
							Text = "Giggle Meadow",
							Raw = true,
							Position = UDim2.fromOffset(16, 256),
						}),
						Kit.Label({
							Text = "3 / 8",
							Raw = true,
							Icon = "egg",
							Position = UDim2.fromOffset(16, 294),
						}),
						Kit.Button({ Icon = "book", Position = UDim2.fromOffset(186, 252) }),
						Kit.Button({
							Icon = "map" and "feather",
							Tone = "main",
							Position = UDim2.fromOffset(248, 252),
						}),
						Kit.Button({
							Icon = "moon",
							Off = true,
							Size = 48,
							Position = UDim2.fromOffset(312, 256),
						}),
						Kit.Pin({ Position = UDim2.fromOffset(176, 340) }),
						Kit.Bead({ Position = UDim2.fromOffset(196, 322) }),
						Kit.Bead({ Free = false, Position = UDim2.fromOffset(214, 322) }),
						Kit.Bead({ Hollow = true, Position = UDim2.fromOffset(232, 322) }),
						Kit.Line({
							From = Vector2.new(256, 330),
							To = Vector2.new(360, 322),
							Bend = 8,
							Sewn = true,
						}),
						Kit.Outline({
							Line = LINES[index],
							Form = 1,
							Size = 46,
							State = "chalk",
							Position = UDim2.fromOffset(12, 342),
						}),
						Kit.Outline({
							Line = LINES[index],
							Form = 1,
							Size = 46,
							State = "no",
							Position = UDim2.fromOffset(66, 342),
						}),
						Kit.Outline({
							Line = LINES[index],
							Form = 2,
							Size = 56,
							State = "can",
							Position = UDim2.fromOffset(124, 334),
						}),
						Kit.Outline({
							Line = LINES[index],
							Form = 3,
							Size = 64,
							State = "now",
							Position = UDim2.fromOffset(190, 330),
						}),
					},
				})
			end)
			for _ = 1, 20 do
				s:Step(1 / 60)
			end
			s:Step(0.8)
			s:Shot(land)
			stop()
		end
	end)
end
