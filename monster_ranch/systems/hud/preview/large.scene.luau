-- The largest text of Roblox's settings: what the engine does to plain text is done here by hand.
return function(s)
	s:Play({ systems = {}, clients = { "hud" } }, function(c, _h, _player)
		local Hud = c.kernel:Get("Hud")
		local Kit = Hud.Kit
		Kit.Loom.Share = 5
		s:Camera(CFrame.lookAt(Vector3.new(0, 14, 30), Vector3.new(0, 6, 0)), 60)
		Kit.Large(1.36)
		Hud:Toast({ Text = "In your gallery", Icon = "heart" })
		for i, name in { "Settings", "Map" } do
			c.kernel.Prefs.Language(if i == 1 then "es" else "en")
			c.kernel.Router:Open("Hud." .. name)
			s:Step(0.4)
			for _, one in s.gui:GetDescendants() do
				if one:IsA("TextLabel") and one.Name == "Text" then
					one.TextSize *= 1.36
				end
			end
			s:Step(2)
			s:Shot(name)
			c.kernel.Router:Close()
			s:Step(0.6)
		end
	end)
end
