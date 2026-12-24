-- Each part of the kit alone, for the pictures of README.md: python labs/hud/readme.py
local GRASS = Color3.fromRGB(116, 196, 108)

return function(s)
	s:Play({ systems = {}, clients = { "hud" } }, function(c, _h, _player)
		local Kit = c.kernel:Get("Hud").Kit
		local UI = s.Core.UI
		local Make = UI.Make
		Kit.Loom.Share = 5
		local V2 = Vector2.new
		local function at(x, y)
			return UDim2.fromOffset(x, y)
		end
		local function show(name, land, build)
			UI.Skin(land)
			local stop = UI.Mount(s.gui, function()
				return Make("ScreenGui", {
					DisplayOrder = 50,
					ScreenInsets = Enum.ScreenInsets.None,
					Children = {
						Make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = GRASS }),
						build(),
					},
				})
			end)
			for _ = 1, 12 do
				s:Step(1 / 60)
			end
			s:Step(0.8)
			s:Shot(name)
			stop()
		end
		show("buttons", "toon", function()
			return {
				Kit.Button({ Icon = "egg", Position = at(14, 14) }),
				Kit.Button({ Icon = "heart", Tone = "main", Position = at(84, 14) }),
				Kit.Button({ Icon = "bolt", Tone = "main", Off = true, Fill = 0.66, Position = at(156, 14) }),
				Kit.Button({ Text = "Feed", Raw = true, Icon = "bowl", Width = 150, Position = at(226, 20) }),
				Kit.Button({ Text = "Later", Raw = true, Tone = "soft", Width = 120, Position = at(14, 84) }),
			}
		end)
		show("words", "plush", function()
			return {
				Kit.Label({ Text = "Giggle Meadow", Raw = true, Position = at(14, 14) }),
				Kit.Label({ Text = "3 / 8", Raw = true, Icon = "egg", Position = at(240, 14) }),
				Kit.Patch({
					Size = at(360, 84),
					Position = at(14, 62),
					Children = {
						Kit.Letters({
							Text = "Album",
							Raw = true,
							Tall = 22,
							Align = "left",
							Position = at(20, 28),
						}),
						Kit.Text({
							Text = "Words to read.",
							Raw = true,
							Align = "left",
							Position = at(20, 46),
							Size = at(200, 24),
						}),
						Kit.Thread({ Value = 0.6, Width = 130, Position = at(206, 36) }),
					},
				}),
			}
		end)
		show("monsters", "toon", function()
			local list = {}
			for i, state in { "now", "can", "no", "chalk" } do
				list[i] = Kit.Outline({
					Line = "cometkit",
					Form = i,
					Size = 34 + i * 7,
					State = state,
					Loop = Color3.fromRGB(255, 200, 60),
					AnchorPoint = V2(0, 1),
					Position = at(14 + (i - 1) * 62, 110),
				})
			end
			list[5] =
				Kit.Picture({ Line = "bubblin", Form = 3, Size = 100, Still = true, Position = at(272, 22) })
			return list
		end)
		show("small", "jelly", function()
			return {
				Kit.Bead({ Size = 16, Free = true, Position = at(20, 30) }),
				Kit.Bead({ Size = 16, Free = false, Position = at(50, 30) }),
				Kit.Bead({ Size = 16, Hollow = true, Position = at(80, 30) }),
				Kit.Pin({ Size = 50, Position = at(130, 66) }),
				Kit.Line({ From = V2(170, 30), To = V2(260, 40), Bend = 10, Sewn = true }),
				Kit.Line({ From = V2(170, 60), To = V2(260, 70), Bend = 10, Sewn = false }),
				Kit.Pennant({ Width = 56, Height = 66, Position = at(280, 14) }),
				Kit.Quilt({ Size = 50, Position = at(20, 84) }),
				Kit.Icon("feather", { Size = 44, Position = at(90, 88) }),
				Kit.Icon("feather", { Size = 44, Chalk = true, Position = at(146, 88) }),
			}
		end)
	end)
end
