-- The card of a pet: herself, what she wears, two bowls; a small one, a big one, and fed from the card.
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

	local c, _, _, Pets = ranch({
		{ "staticat", 137, 1, "golden", 1 },
		{ "budling", 31 },
		{ "mochibun", 26, 0, "candy" },
		{ "pebblet", 2600, 2, nil, 2 },
		{ "drizzlet", 24000, 1 },
	}, { jump = { "staticat", "budling" } }, 900)
	local save = s.h:Section(s.player, "Pets")
	save.pets.staticat.twins, save.pets.staticat.hearts = 4, 9
	save.pets.staticat.coats = { "golden", "frost", "aurora" }
	save.jar = 901
	s.h.kernel.State:Dirty(s.player, { "profile", "Pets", "pets" })
	local router = s.kernel.Router
	local function press(name)
		local button = c.playerGui:FindFirstChild(name, true)
		c:Click(button)
	end
	look(Vector3.new(10, 9, -40), Vector3.new(-14, 2, -10), 65)
	s:Step(0.6)
	router:Open("Pets.PetCard", { line = "staticat" })
	s:Step(1.3)
	s:Shot("her")
	press("Wear")
	s:Step(0.6)
	s:Shot("wear")
	press("Close")
	s:Step(0.1)
	press("Bowls")
	s:Step(0.8)
	press("Other_pebblet")
	s:Step(0.6)
	s:Shot("swap")
	press("Swap")
	s:Step(1.2)
	s:Shot("swapped: 1.2 s")
	s:Step(2.5)
	s:Shot("after")
	router:Open("Pets.PetCard", { line = "drizzlet" })
	s:Step(1.6)
	s:Shot("a mega")
	router:Open("Pets.PetCard", { line = "mochibun" })
	s:Step(1.4)
	Pets:Feed("mochibun", true)
	s:Step(0.9)
	s:Shot("fed from the card")
	Pets:Feed("mochibun", false)
	s:Step(0.2)
end
