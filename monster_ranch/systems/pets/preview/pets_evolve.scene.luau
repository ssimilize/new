-- Growing up: the long show of a kitten at 100 kg, frame by frame, and a mega with the ground giving way.
return function(s)
	local Laws, Ranch, Sky = s.Content.Laws, s.Content.Ranch, s.Content.Sky
	local plot = Sky.plot(1)

	-- A meadow with its fence, and pets in the save: { line, kg, rank, coat, gift }.
	local function ranch(list, team, stars)
		local c, h, player = s:Play({ systems = { "pets" }, clients = { "pets" } }, function(c, h, player)
			local save = h:Section(player, "Pets")
			for _, row in list do
				h:System("Pets"):Welcome(player, row[1], row[4])
				local pet = save.pets[row[1]]
				pet.rank = row[3] or 0
				pet.eaten = Laws.eatenFor(row[2], pet.rank)
				pet.gift, pet.hearts = row[5] or 0, 40
				pet.shown = Laws.form(row[2])
			end
			save.team.jump, save.team.fly = team.jump, team.fly or {}
			save.jar = stars or 0
			for _, key in { "pets", "team", "jar" } do
				h.kernel.State:Dirty(player, { "profile", "Pets", key })
			end
			h.kernel.State:FlushAll()
			c:Advance(0.1)
		end)
		local function block(size, at, colour)
			local part = c.Instance.new("Part")
			part.Size, part.CFrame, part.Color, part.Anchored = size, plot * CFrame.new(at), colour, true
			part.Material = Enum.Material.SmoothPlastic
			part.Parent = s.workspace
		end
		block(Vector3.new(700, 4, 700), Vector3.new(0, -1.94, 0), Color3.fromRGB(122, 214, 84))
		block(
			Vector3.new(Ranch.PAD_RADIUS * 2, 0.4, Ranch.PAD_RADIUS * 2),
			Ranch.PAD,
			Color3.fromRGB(255, 236, 190)
		)
		for x = -60, 60, 10 do
			block(Vector3.new(1.4, 6, 1.4), Vector3.new(x, 3, 60), Color3.fromRGB(255, 250, 240))
		end
		block(Vector3.new(120, 1.2, 0.7), Vector3.new(0, 4.4, 60), Color3.fromRGB(255, 250, 240))
		block(Vector3.new(120, 1.2, 0.7), Vector3.new(0, 2.2, 60), Color3.fromRGB(255, 250, 240))
		c.character:PivotTo(plot * CFrame.new(Ranch.PAD + Vector3.new(-6, 3, 6)))
		s:Avatar(plot * CFrame.new(Ranch.PAD + Vector3.new(-6, 0, 6)) * CFrame.Angles(0, 2, 0))
		return c, h, player, c.kernel:Get("Pets")
	end
	local function look(from, at, fov)
		s:Camera(plot * CFrame.lookAt(from, at), fov)
	end

	local function thumb(c)
		local button = c.playerGui:FindFirstChild("Feed", true)
		return c:Finger(button.AbsolutePosition + button.AbsoluteSize / 2)
	end
	local c = ranch(
		{ { "staticat", 88 }, { "budling", 22 }, { "mochibun", 26, 0, "candy" }, { "pebblet", 60 } },
		{ jump = { "staticat" }, fly = { "budling" } },
		700
	)
	look(Vector3.new(10, 12, -45), Vector3.new(-14, 2, -10), 65)
	s:Step(0.6)
	local finger = thumb(c)
	s:Step(0.55)
	local clock = 0
	for _, at in { 0.5, 1.6, 3.4, 4.35, 4.6, 5.4, 7.2 } do
		s:Step(at - clock)
		clock = at
		s:Shot(("%.1f s"):format(at))
	end
	finger:Up()

	c = ranch({
		{ "drizzlet", 9700, 1 },
		{ "budling", 22 },
		{ "mochibun", 26, 0, "candy" },
		{ "pebblet", 60 },
		{ "nullkit", 30 },
	}, { jump = { "drizzlet" }, fly = { "budling", "nullkit" } }, 40000)
	look(Vector3.new(10, 12, -45), Vector3.new(-14, 2, -10), 65)
	s:Step(0.6)
	finger = thumb(c)
	s:Step(0.35)
	clock = 0
	for _, at in { 3.8, 4.6, 5.3 } do
		s:Step(at - clock)
		clock = at
		s:Shot(("mega %.1f s"):format(at))
	end
	finger:Up()
	s:Step(3)
	look(Vector3.new(30, 14, -30), Vector3.new(-10, 9, 20), 65)
	s:Step(1.5)
	s:Shot("mega, walking to the fence")
end
