-- The fan behind More, the settings, and both for a left hand in Spanish.
return function(s)
	local c = s:Play({
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "settings" },
		clients = { "pets", "eggs", "flight", "seesaw", "ranch", "settings" },
		startTime = 86400 * 20000 + 3600,
		save = function(h, player)
			h:System("Pets"):Welcome(player, "staticat")
			h:Section(player, "Eggs").hatched = 9
		end,
	})
	c.character:PivotTo(s.Content.Sky.plot(1) * CFrame.new(s.Content.Ranch.PAD + Vector3.new(0, 3, 0)))
	s:Step(1)
	s:Shot("home")
	local Router = c.kernel.Router
	local Settings = c.kernel:Get("Settings")
	local real = Settings.Fan
	-- All six, as when every lane is in.
	Settings.Fan = function(self)
		local list = {}
		for _, row in require(game:GetService("ReplicatedStorage").Systems.Settings.Config).FAN do
			table.insert(list, { id = row.system, icon = row.icon, text = row.text, open = function() end })
		end
		return if self.few then real(self) else list
	end
	Router:Open("Settings.More")
	s:Step(1)
	s:Shot("more")
	Router:Open("Settings.Settings")
	s:Step(1)
	s:Shot("settings")
	local page = c.playerGui:FindFirstChild("Settings", true):FindFirstChild("Content", true)
	page.CanvasPosition = Vector2.new(0, 400)
	s:Step(0.2)
	s:Shot("settings, further down")
	Router:Close()
	c.kernel.Prefs.LeftHanded(true)
	c.kernel.Prefs.Language("es")
	s:Step(0.6)
	Router:Open("Settings.More")
	s:Step(1)
	s:Shot("left hand, Spanish")
end
