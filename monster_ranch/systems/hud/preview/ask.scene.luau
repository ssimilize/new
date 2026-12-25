-- The questions of all systems on our cloth, and the words over them: python labs/hud/dry.py ask --size 568x320 --strip 4
return function(s)
	s:Play({ systems = {}, clients = { "hud" } }, function(c, _h, _player)
		local Hud = c.kernel:Get("Hud")
		Hud.Kit.Loom.Share = 5
		local UI = c.kernel.Core.UI
		s:Camera(CFrame.lookAt(Vector3.new(0, 14, 30), Vector3.new(0, 6, 0)), 60)
		local function ask(name, language, land, q, word)
			s.Core.UI.Skin(land)
			c.kernel.Prefs.Language(language)
			task.spawn(function()
				UI.Ask(q)
			end)
			if word then
				UI.Toast(word)
			end
			s:Step(1.6)
			s:Shot(name)
			c:Press("Backspace")
			s:Step(0.8)
		end
		local gate = {
			Title = "Who may come in?",
			Icon = "friends",
			Choices = {
				{ id = "none", text = "Nobody", icon = "lock" },
				{ id = "friends", text = "Friends", icon = "heart" },
				{ id = "all", text = "Everybody", icon = "home", kind = "main" },
			},
		}
		ask("gate_en", "en", "toon", gate)
		ask("gate_pt", "pt", "jelly", gate, { Text = "Not enough for that yet.", Icon = "hammer" })
		local face = s.Core.UI.Make("ImageLabel", {
			Name = "Face",
			Image = "rbxasset://textures/face.png",
			BackgroundColor3 = Color3.fromRGB(255, 241, 214),
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -18, 0, 12),
			Size = UDim2.fromOffset(52, 52),
			Children = { s.Core.UI.Make("UICorner", { CornerRadius = UDim.new(1, 0) }) },
		})
		ask("together_es", "es", "plush", {
			Title = "Build here together?",
			Text = "You both can move, shrink and pocket what stands here. At the gate you can change your mind.",
			Icon = "hammer",
			Choices = {
				{ id = "yes", text = "Together", icon = "friends" },
				{ id = "out", text = "To the gate", icon = "flag" },
				{ id = "no", text = "Not now" },
			},
			Children = face,
		})
		ask("night_en", "en", "moon", {
			Title = "Tonight, here, together?",
			Text = { "%s would like to help you defend your home.", "Mia" },
			Icon = "moon",
			Choices = {
				{ id = "yes", text = "Ring the bell", icon = "moon" },
				{ id = "no", text = "Not now" },
			},
		})
	end)
end
