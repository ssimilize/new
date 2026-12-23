-- The chest, arranging with one thumb, and pets on the things.
-- python tools/shot.py decor/decor_ranch --strip 3 --size 568x320
return function(s)
	local Laws, Sky = s.Content.Laws, s.Content.Sky
	local plot = Sky.plot(1)
	local Rules = require(game:GetService("ReplicatedStorage").Systems.Decor.Rules)
	local c, h, player = s:Play({
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor" },
		clients = { "pets", "worlds", "world_toon", "ranch", "decor" },
	}, function(c, h, player)
		for line, kg in { staticat = 6, budling = 40, inklet = 3 } do
			h:System("Pets"):Welcome(player, line)
			local pet = h:Section(player, "Pets").pets[line]
			pet.eaten, pet.hearts, pet.shown = Laws.eatenFor(kg, 0), 40, Laws.form(kg)
		end
		h.kernel.State:Dirty(player, { "profile", "Pets", "pets" })
		h:Section(player, "Worlds").open = 3
		h.kernel.State:Dirty(player, { "profile", "Worlds", "open" })
		local decor = h:System("Decor")
		for _, row in { { "toon_fountain", 9, 5, 7 }, { "toon_tree", -6, 1, 1 }, { "toon_box", 2, -2, 0 } } do
			decor:Give(player, row[1])
			h:Advance(1)
			local x, z = Rules.near(decor:Placed(player), row[1], row[2] * 2, row[3] * 2)
			h:Call(player, "Decor.Place", { id = row[1], x = x, z = z, turn = row[4] })
			h:Advance(1)
		end
		h.kernel.State:FlushAll()
		c:Advance(0.1)
	end)
	local Kit = s.Core.World.Kit
	Kit:Ready(Kit:Names("toon"), 100)
	local names = {}
	for _, name in Kit:Names("jelly") do
		if string.find(name, "decor", 1, true) then
			table.insert(names, name)
		end
	end
	Kit:Ready(names, 60)
	local root = c.character.PrimaryPart
	root.CFrame = plot * CFrame.new(4, 3, 24)
	s:Avatar(plot * CFrame.new(4, 0, 24))
	s:Step(2)
	local Decor = c.kernel:Get("Decor")
	local parts = Decor:_parts()
	Decor:Open()
	s:Step(1.2)
	s:Shot("chest")
	c.kernel.Router:Close()
	s:Step(0.5)
	Decor:Open("moon")
	s:Step(1.2)
	s:Shot("a shut world")
	c.kernel.Router:Close()
	s:Step(0.5)
	Decor:Arrange()
	s:Step(1.2)
	s:Shot("arranging")
	Decor:Arrange("toon_bouncer")
	s:Step(1)
	s:Shot("in the hand")
	c:Click(s.gui:FindFirstChild("DecorPut", true))
	s:Step(0.25)
	s:Shot("there it lands")
	c:Click(s.gui:FindFirstChild("DecorDone", true))
	s:Step(3)
	s:Camera(plot * CFrame.lookAt(Vector3.new(6, 14, 40), Vector3.new(4, 2, 6)), 60)
	s:Step(0.1)
	s:Shot("somebody comes")
	print("pets on things", parts.troupe.cast:Count())
end
