-- Wishes: three bubbles, one of them says it, the screen, the flight to her, and how it comes true.
-- python tools/shot.py ranch/ranch_wishes --strip 4
return function(s)
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local c, h, player, Ranch, plot = home({
		pets = {
			{ "staticat", 60 },
			{ "budling", 900 },
			{ "inklet", 40 },
			{ "cometkit", 160 },
			{ "bubblin", 25 },
			{ "jellow", 2600 },
			{ "pebblet", 320 },
			{ "mudpuff", 90 },
		},
		jump = { "budling", "jellow" },
		fly = { "staticat" },
		open = 3,
		eggs = 9,
		last = 1840,
		jar = 700,
		mama = false,
		wishes = {
			{ line = "inklet", kind = "pat" },
			{ line = "pebblet", kind = "storm" },
			{ line = "mudpuff", kind = "chain" },
		},
	})
	local root = c.character.PrimaryPart
	root.CFrame = plot * CFrame.new(6, 3, 30)
	s:Avatar(plot * CFrame.new(6, 0, 30))
	s:Step(2)
	s:Camera(plot * CFrame.lookAt(Vector3.new(8, 9, 44), Vector3.new(-2, 3, 8)), 65)
	s:Step(0.3)
	s:Shot("bubbles")
	local function named(name)
		return s.gui:FindFirstChild(name, true)
	end
	c:Click(named("Wish_chain"))
	s:Step(0.6)
	s:Shot("she says it")
	print(c:Store("profile.Eggs.hatched"), named("Wishes"))
	c:Click(named("Wishes"))
	s:Step(0.8)
	s:Shot("screen")
	c:Click(named("Wish1"))
	s:Step(1.4)
	s:Shot("to her")
	s:Step(3)
	s:Camera(plot * CFrame.lookAt(Vector3.new(8, 9, 44), Vector3.new(-2, 3, 8)), 65)
	h:System("Pets"):AddStars(player, 1840, "wish")
	h:Section(player, "Ranch").wishes = {}
	h.kernel.State:Dirty(player, { "profile", "Ranch", "wishes" })
	Ranch:_parts().wishes:Granted({ line = "inklet", kind = "pat", stars = 1840, hearts = 1 })
	s:Step(0.7)
	s:Shot("came true")
	c:Open("Ranch.Wishes")
	s:Step(0.8)
	s:Shot("nobody wishes")
end
