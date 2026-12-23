-- A meal: the camera comes, stars out of the jar into her mouth, the belly swells, the kilograms roll; then a giant.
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
	local list = {
		{ "staticat", 34 },
		{ "budling", 300, 1, "golden", 1 },
		{ "mochibun", 26 },
		{ "pebblet", 2600, 2, nil, 2 },
		{ "drizzlet", 24000, 1 },
	}
	local c = ranch(list, { jump = { "staticat" } }, 260)
	look(Vector3.new(31, 8, -32), Vector3.new(48, 4.5, -18), 50)
	s:Step(1.2)
	s:Shot("the jar at rest")
	look(Vector3.new(10, 12, -45), Vector3.new(-14, 2, -10), 65)
	s:Step(0.4)
	local finger = thumb(c)
	s:Step(0.5)
	s:Shot("0.5 s")
	s:Step(0.35)
	s:Shot("0.85 s")
	s:Step(0.3)
	s:Shot("1.15 s")
	s:Step(0.1)
	finger:Up()
	s:Step(0.95)
	s:Shot("up: thanks")

	c = ranch(list, { jump = { "drizzlet" } }, 9000)
	look(Vector3.new(10, 12, -45), Vector3.new(-14, 2, -10), 65)
	s:Step(0.6)
	finger = thumb(c)
	s:Step(1.3)
	s:Shot("a giant, 1.3 s")
	finger:Up()
	s:Step(0.2)
end
