-- The farewell of a giant, frame by frame, through the interface: her card, the button, the whole show.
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
	s:Step(3)
	s:Shot("the ranch, somebody is ready")
	c.world:Run(function()
		c.kernel:Get("Starbirth"):Go("staticat")
	end)
	local at = 0
	for _, shot in
		{
			{ 1.2, "come" },
			{ 2.4, "on the light end" },
			{ 4.4, "the friends jump" },
		}
	do
		s:Step(shot[1] - at)
		at = shot[1]
		s:Shot(shot[2])
	end
	local Starbirth = c.kernel:Get("Starbirth")
	-- From the bang on by the clock of the show.
	while not Starbirth.Debug().act or Starbirth.Debug().act == "wait" do
		s:Step(0.1)
	end
	at = 0
	for _, shot in
		{
			{ 0.35, "up" },
			{ 1.6, "higher" },
			{ 3.6, "she waves" },
			{ 5.4, "burst" },
			{ 6.4, "stars fly out" },
			{ 8.0, "the thread" },
			{ 9.8, "in the stars" },
			{ 13.9, "the egg falls" },
			{ 15.7, "the egg" },
			{ 17.6, "out" },
			{ 19.4, "hello" },
		}
	do
		s:Step(shot[1] - at)
		at = shot[1]
		s:Shot(shot[2] .. " (" .. tostring(Starbirth.Debug().act) .. ")")
	end
	s:Step(6)
	s:Shot("home")
	warn("problems: " .. table.concat(c:Problems(), " | "))
end
