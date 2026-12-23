-- What the button shows before it is pressed, and the button on her card.
return function(s)
	local Laws = s.Content.Laws
	local TON = 1000
	local c, _, player = s:Play({
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "starbirth" },
		clients = { "pets", "seesaw", "ranch", "starbirth" },
	}, function(_, h, player)
		local save = h:Section(player, "Pets")
		for _, row in { { "staticat", 112 }, { "budling", 80 }, { "inklet", 40 } } do
			h:System("Pets"):Welcome(player, row[1])
			save.pets[row[1]].eaten = math.ceil(Laws.eatenFor(row[2] * TON, 0))
			save.pets[row[1]].shown = 4
		end
		save.pets.staticat.name = "Mia"
		h:Section(player, "Seesaw").places = 3
		h:Section(player, "Flight").last = 225000
		save.team.jump = { "budling", "staticat", "inklet" }
		for _, key in { "pets", "team", "jar" } do
			h.kernel.State:Dirty(player, { "profile", "Pets", key })
		end
		h.kernel.State:Dirty(player, { "profile", "Flight", "last" })
		h.kernel.State:FlushAll()
	end)
	local _ = player
	s:Step(1.5)
	c.kernel.Router:Open("Starbirth.Birth", { line = "staticat" })
	s:Step(1)
	s:Shot("ready")
	c.kernel.Router:Close("Starbirth.Birth")
	s:Step(0.6)
	c.kernel.Router:Open("Starbirth.Birth", { line = "budling" })
	s:Step(1)
	s:Shot("too light")
	c.kernel.Router:Close("Starbirth.Birth")
	s:Step(0.6)
	c.kernel.Router:Open("Pets.PetCard", { line = "staticat" })
	s:Step(1.5)
	s:Shot("her card")
end
