-- The team: one place, then six and three seats with 36 pets, a swap, and the best.
return function(s)
	local Laws, Lines, Ranch, Sky = s.Content.Laws, s.Content.Lines, s.Content.Ranch, s.Content.Sky
	local plot = Sky.plot(1)

	-- A meadow with its fence, and pets in the save: { line, kg, rank, coat, gift }.
	local function ranch(list, team, stars, places, seats)
		local c, h, player = s:Play(
			{ systems = { "pets", "seesaw", "worlds", "flight", "eggs" }, clients = { "pets" } },
			function(c, h, player)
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
				local bought = h:Section(player, "Seesaw")
				bought.places, bought.seats = places or 1, seats or 1
				local usable = h:Session(player, "Seesaw")
				usable.places, usable.seats = bought.places, bought.seats
				h.kernel.State:Dirty(player, { "session", "Seesaw" })
				for _, key in { "pets", "team", "jar" } do
					h.kernel.State:Dirty(player, { "profile", "Pets", key })
				end
				h.kernel.State:FlushAll()
				c:Advance(0.1)
			end
		)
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

	local function press(c, name)
		c:Click(c.playerGui:FindFirstChild(name, true))
	end
	local c = ranch({ { "staticat", 137, 1, "golden", 1 }, { "budling", 31 } }, { jump = { "budling" } }, 90)
	look(Vector3.new(10, 9, -40), Vector3.new(-14, 2, -10), 65)
	s:Step(0.5)
	s.kernel.Router:Open("Pets.Team")
	s:Step(1)
	s:Shot("the first day")

	local list = {}
	for index = 1, 36 do
		local line = Lines.List[(index * 5 - 5) % 36 + 1].id
		list[index] = { line, 20 * 1.95 ^ (index * 13 / 36), index % 4, nil, 0 }
	end
	c = ranch(list, {
		jump = { list[3][1], list[9][1], list[14][1], list[20][1] },
		fly = { list[5][1], list[7][1] },
	}, 9000, 5, 3)
	look(Vector3.new(10, 9, -40), Vector3.new(-14, 2, -10), 65)
	s:Step(0.5)
	s.kernel.Router:Open("Pets.Team")
	s:Step(1.2)
	s:Shot("four and two")
	press(c, "Take_" .. list[33][1])
	s:Step(0.7)
	s:Shot("one more")
	press(c, "Best")
	s:Step(1)
	s:Shot("best")
	s:Step(1)
end
