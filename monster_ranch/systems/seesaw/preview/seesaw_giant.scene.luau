--# selene: allow(unused_variable)
-- A mountain leaps over the fence and over our heads; a kitten sits on the plank already.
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
	local c = ranch({ { "staticat", 20 }, { "drizzlet", 60000 } }, { "staticat", "drizzlet" }, { open = 6 })
	look(Vector3.new(30, 9, 10), Vector3.new(2, 9, -34), 66)
	s:Step(1.2)
	s:Shot("at rest")
	jump(c)
	local first = 2 + Lines.ById.staticat.fall
	local last = first - 0.15 + Lines.ById.drizzlet.fall
	to(c, first + 0.02, "the kitten sits")
	for _, u in { 0.75, 0.6, 0.45, 0.3, 0.15, 0.04, -0.02, -0.2, -0.6 } do
		to(c, last - u, string.format("%+.2f", -u))
	end
	-- Alone: she is looked in the eye first.
	c = ranch({ { "drizzlet", 60000 } }, { "drizzlet" }, { open = 6 })
	look(Vector3.new(30, 9, 10), Vector3.new(2, 9, -34), 66)
	s:Step(1)
	jump(c)
	to(c, 0.7, "eye to eye")
	to(c, 1.6, "the crouch")
	to(c, 2 + Lines.ById.drizzlet.fall * 0.5, "over us")
end
