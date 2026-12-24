-- Way 28: the picture is taken and somebody stands in it; the print in the grass; chalk after wrong ones; the same picture again.
--   python tools/shot.py odd/photo --strip 2 --size 568x320
local Film = require("../tests/Film")

return function(s)
	local r = Film.new(s, { hour = 11 })
	local home = {}
	home.x, home.z = r:Meadow()
	r:Go(home.x, home.z)
	r:Ground(home.x, home.z)
	r:Tap(1)
	r:Begin("photo")
	s:Step(2)
	r:Baked({ "odd/photo", "odd/photo_moon", "odd/ring", "odd/photo_blank" })
	local gui = s.game:GetService("Players").LocalPlayer.PlayerGui
	local function open()
		r.c.kernel.Router:Open("Hud.Photo")
		s:Step(1.5)
	end
	local function close()
		r.c.kernel.Router:Close("Hud.Photo")
		s:Step(1.2)
	end
	open()
	s:Shot("nobody but us")
	r.c:Click(gui:FindFirstChild("Shutter", true))
	s:Step(0.1)
	s:Shot("the moment of the picture")
	s:Step(2)
	close()
	s:Shot("the print in the grass")
	r:Tap(2)
	s:Step(1)
	for _ = 1, 2 do
		open()
		r.c:Click(gui:FindFirstChild("Shutter", true))
		s:Step(2)
		close()
	end
	s:Shot("chalk after two wrong ones")
	r:Tap(1)
	s:Step(1)
	open()
	r.c:Click(gui:FindFirstChild("Shutter", true))
	s:Step(0.9)
	close()
	s:Shot("beside me")
end
