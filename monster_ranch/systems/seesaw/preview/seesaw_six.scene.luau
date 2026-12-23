-- Six jumpers of mixed sizes: the pile, the bend of the plank, the camera that steps back.
return function(s)
	local Laws, Ranch, Sky, Vector2 = s.Content.Laws, s.Content.Ranch, s.Content.Sky, Vector2
	local plot = Sky.plot(1)

	-- A meadow with its fence; the pets { line, kg } of the save; everybody of `team` stands on the ramp's side.
	local function ranch(list, team, more)
		more = more or {}
		local c, h, player = s:Play(
			{ systems = { "pets", "worlds", "eggs", "flight", "seesaw" }, clients = { "seesaw" } },
			function(c, h, player)
				local save = h:Section(player, "Pets")
				for _, row in list do
					h:System("Pets"):Welcome(player, row[1])
					save.pets[row[1]].eaten = Laws.eatenFor(row[2])
				end
				save.team.jump, save.team.fly = team, more.fly or {}
				save.jar = more.jar or 0
				h:Section(player, "Seesaw").places = math.max(1, #team)
				h:Section(player, "Worlds").open = more.open or 1
				for section, keys in
					{ Pets = { "pets", "team", "jar" }, Seesaw = { "places" }, Worlds = { "open" } }
				do
					for _, key in keys do
						h.kernel.State:Dirty(player, { "profile", section, key })
					end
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
		block(Vector3.new(14, 170, 14), Vector3.new(0, 85, -240), Color3.fromRGB(96, 190, 120)) -- the tower, far off
		for x = -60, 60, 10 do
			block(Vector3.new(1.4, 6, 1.4), Vector3.new(x, 3, 60), Color3.fromRGB(255, 250, 240))
		end
		block(Vector3.new(120, 1.2, 0.7), Vector3.new(0, 4.4, 60), Color3.fromRGB(255, 250, 240))
		c.character:PivotTo(plot * CFrame.new(Ranch.PAD + Vector3.new(-6, 3, 6)))
		return c, h, player
	end
	local function look(from, at, fov)
		s:Camera(plot * CFrame.lookAt(from, at), fov)
	end
	-- Runs until second `t` after the tap.
	local began = 0
	local function jump(c)
		began = c.world:Clock()
		c:Click(c:Button("Jump"))
	end
	local function to(c, t, label)
		s:Step(math.max(0.001, t - (c.world:Clock() - began)))
		if label then
			s:Shot(label)
		end
	end
	local function drum(c, landings, last, watch)
		for index, landing in landings do
			for _, at in watch and watch[index] or {} do
				to(c, landing + at, string.format("%d %+.2f", index, at))
			end
			to(c, landing + (if index % 3 == 0 then 0.09 else 0.02))
			local finger = c:Finger(Vector2.new(s.size.X / 2, s.size.Y / 2))
			s:Step(0.03)
			finger:Up()
			if index == last then
				return
			end
		end
	end

	local Lines = s.Content.Lines
	local team, list = {}, {}
	local kg = { 60, 24, 900, 40, 7000, 200 }
	for _, line in Lines.List do
		if #team < 6 then
			table.insert(team, line.id)
			table.insert(list, { line.id, kg[#team] })
		end
	end
	local c = ranch(list, team, { open = 4 })
	look(Vector3.new(24, 9, 0), Vector3.new(2, 5, -34), 62)
	s:Step(1)
	local falls = {}
	for index, line in team do
		falls[index] = Lines.ById[line].fall
	end
	local landings = c:require(s.game.ReplicatedStorage.Systems.Seesaw.Rules).timetable(falls).landings
	jump(c)
	to(c, 1.3, "run-up")
	drum(c, landings, 6, { { -0.2, 0.01 }, { -0.1 }, { -0.12, 0.01 }, { 0.01 }, { -0.2, 0.01 }, { -0.1 } })
	s:Shot("bang")
	s:Step(0.25)
	s:Shot("+0.3")
end
