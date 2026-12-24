-- The party cake: its flame, the moment it is lit, everybody around it, what is left.
-- python tools/shot.py work/party --strip 2 --size 568x320
return function(s)
	local Real = require("../../tasks/tests/Real")
	local Rules = require(game:GetService("ReplicatedStorage").Systems.Home.Rules)
	local server, client = table.clone(Real.SERVER), table.clone(Real.CLIENT)
	for _, list in { server, client } do
		table.insert(list, "home")
		table.insert(list, "work")
	end
	local c, h, p = s:Play({ systems = server, clients = client, save = Real.ready })
	local real = Real.new(h, c, p, 8)
	local Home, Friends = h:System("Home"), h:System("Friends")
	Home:RegisterLights("film", function()
		return 12
	end)
	h:Section(p, "Home").step = 3
	Home:Add(p, "work_oven", 14, -10)
	local slot = Home:Add(p, "made_party", -4, 14)
	h:System("Big"):SetSize(p, Rules.key(p.UserId, slot), 2)
	local save, n = h:Section(p, "Work"), 0
	for place, line in { mill = "budling", oven = "inklet" } do
		n += 1
		local id = Friends:Join(p, { line = line, stuff = "ink", way = "giveBack", start = 1 })
		save.places[place] = { id = id, size = n - 1, since = 1, work = 0 }
	end
	for _, line in { "staticat", "nullkit", "brassling" } do
		Friends:Join(p, { line = line, stuff = "ink", way = "giveBack", start = 1 })
	end
	save.cake = "fresh"
	h:Advance(21)
	local cake = Home:Pieces(p)[slot]
	real:Run(function()
		c.kernel:Get("Land"):Ask(18.6, "clear")
	end)
	real:Go(Home:Spot(p, cake.x + 6, cake.z + 34))
	s.Core.World.Kit:Ready({ "toon/made_party", "toon/work_oven", "toon/work_mill" }, 60)
	s:Step(3)
	s:Shot("its flame")
	c.world:Run(function()
		local yard = c.kernel:Get("Home"):Yard()
		yard.extras.work_party:Light()
	end)
	s:Step(0.8)
	s:Shot("lit")
	s:Step(6)
	s:Shot("everybody")
	s:Step(3.2)
	s:Shot("dances")
	h:Advance(300)
	s:Step(0.4)
	s:Shot("the last piece")
end
