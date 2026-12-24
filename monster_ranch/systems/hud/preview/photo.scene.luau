-- Photo mode: what holds the picture, and the print. python labs/hud/dry.py photo --size 568x320 --strip 2
return function(s)
	s:Play({ systems = {}, clients = { "hud" } }, function(c, _h, _player)
		local Hud = c.kernel:Get("Hud")
		Hud.Kit.Loom.Share = 5
		s:Avatar(CFrame.new(0, 0, 0))
		s:Camera(CFrame.lookAt(Vector3.new(4, 4, -13), Vector3.new(0, 3, 0)), 50)
		for _, land in { "toon", "fluff" } do
			s.Core.UI.Skin(land)
			c.kernel.Router:Open("Hud.Photo")
			s:Step(1.2)
			s:Shot(land)
			c:Click(s.gui:FindFirstChild("Shutter", true))
			s:Step(4)
			s:Shot(land .. " print")
			c.kernel.Router:Close("Hud.Photo")
			s:Step(0.6)
		end
	end)
end
