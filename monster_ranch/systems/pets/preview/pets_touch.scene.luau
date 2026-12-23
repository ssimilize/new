-- Fingers on pets: a stroke, a hold on a newborn, a gift, and twins who meet.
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
	local function finger(c, line)
		local gui = c.playerGui:FindFirstChild("Pet_" .. line, true)
		return c:Finger(gui.AbsolutePosition + gui.AbsoluteSize / 2),
			gui.AbsolutePosition + gui.AbsoluteSize / 2
	end
	local c, _, _, Pets = ranch(
		{ { "staticat", 420, 2, nil, 1 }, { "budling", 20 } },
		{ jump = { "staticat" } },
		300
	)
	s:Step(0.4)
	local function near(line, away, up)
		local body = Pets:Body(line)
		local at = body.place.Position
		s:Camera(CFrame.lookAt(at + away, at + Vector3.new(0, up, 0)), 52)
		s:Step(0.35)
	end
	near("staticat", Vector3.new(3, 4, -11), 2)
	local hand, at = finger(c, "staticat")
	for index = 1, 14 do
		hand:Move(at + Vector2.new(if index % 2 == 0 then 24 else -24, 0))
		s:Step(0.04)
	end
	s:Shot("stroked")
	for index = 1, 10 do
		hand:Move(at + Vector2.new(if index % 2 == 0 then 24 else -24, 0))
		s:Step(0.05)
	end
	s:Shot("still stroked")
	hand:Up()
	s:Step(1.3)
	s:Shot("after it")
	near("budling", Vector3.new(2, 3, -8), 0.8)
	hand = finger(c, "budling")
	s:Step(0.9)
	s:Shot("a hold feeds the newborn")
	hand:Up()
	s:Step(1.5)
	near("staticat", Vector3.new(3, 4, -11), 2)
	Pets:Gift("staticat", 2)
	s:Step(0.5)
	s:Shot("a gift")
	s:Step(2.5)
	near("staticat", Vector3.new(6, 9, -26), 1.5)
	c.kernel:_cue("Eggs.Hatched"):Fire({ line = "staticat", coat = false, new = false })
	s:Step(1.7)
	s:Shot("a twin comes")
	s:Step(0.7)
	s:Shot("they meet")
end
