-- The herd at home: 12 pets, then all 36, from kittens to a mountain behind the fence.
return function(s)
	local Laws, Lines, Ranch, Sky = s.Content.Laws, s.Content.Lines, s.Content.Ranch, s.Content.Sky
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

	local function herd(count)
		local list, team = {}, { jump = {}, fly = {} }
		for index = 1, count do
			local line = Lines.List[(index * 5 - 5) % 36 + 1].id
			local coat = index % 5 == 0 and "golden" or index % 7 == 0 and "comet" or nil
			list[index] = { line, 20 * 1.95 ^ (index * 13 / count), index % 4, coat, index % 3 }
			if index <= 3 then
				table.insert(team.jump, line)
			elseif index == 4 then
				table.insert(team.fly, line)
			end
		end
		return list, team
	end
	for _, count in { 12, 36 } do
		local list, team = herd(count)
		ranch(list, team, 400)
		look(Vector3.new(34, 17, -30), Vector3.new(-2, 7, 40), 62)
		s:Step(1.5)
		s:Shot(count .. " from the gate")
		s:Step(5)
		look(Vector3.new(-20, 9, -2), Vector3.new(4, 5, 34), 60)
		s:Step(0.2)
		s:Shot(count .. " in the meadow")
		s:Step(6)
		look(Vector3.new(30, 22, 30), Vector3.new(0, 14, 90), 65)
		s:Step(0.2)
		s:Shot(count .. " over the fence")
	end
end
