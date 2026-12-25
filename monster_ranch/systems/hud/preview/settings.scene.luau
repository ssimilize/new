-- The settings in four stuffs and two languages: python labs/hud/dry.py settings --size 568x320 --strip 2
return function(s)
	s:Play({ systems = {}, clients = { "hud" } }, function(c, _h, _player)
		local Hud = c.kernel:Get("Hud")
		Hud.Kit.Loom.Share = 5
		c.kernel.Store:ApplyPatches({
			{ "profile.Folk", { asks = "friends" } },
			{ "profile.Hud", { hides = { u7 = 1 } } },
		})
		s:Camera(CFrame.lookAt(Vector3.new(0, 14, 30), Vector3.new(0, 6, 0)), 60)
		for i, land in { "toon", "plush", "foil", "moon" } do
			s.Core.UI.Skin(land)
			c.kernel.Prefs.Language(if i == 2 then "es" elseif i == 3 then "pt" else "en")
			c.kernel.Router:Open("Hud.Settings")
			s:Step(2)
			s:Shot(land)
			c:Click(c.kernel.Router:Root("Hud.Settings"):FindFirstChild("ToEasier", true))
			s:Step(1.6)
			s:Shot(land .. "_easier")
			c.kernel.Router:Close()
			s:Step(0.6)
		end
	end)
end
