-- Joining in at garden, mill and oven: a root that will not come, the top of the sails, dough in the air; a slip at each.
-- python tools/shot.py work/rounds --strip 3 --size 568x320
return function(s)
	local Real = require("../../tasks/tests/Real")
	local server, client = table.clone(Real.SERVER), table.clone(Real.CLIENT)
	for _, list in { server, client } do
		table.insert(list, "home")
		table.insert(list, "work")
	end
	local c, h, p = s:Play({ systems = server, clients = client, save = Real.ready })
	local real = Real.new(h, c, p, 8)
	local Home, Friends = h:System("Home"), h:System("Friends")
	h:Section(p, "Home").step = 3
	Home:Add(p, "work_oven", 20, -6)
	Home:Add(p, "work_garden", -20, -6)
	local save = h:Section(p, "Work")
	for place, line in { garden = "budling", mill = "inklet", oven = "staticat" } do
		local id = Friends:Join(p, { line = line, stuff = "ink", way = "giveBack", start = 1 })
		save.places[place] = { id = id, size = 1, since = 1, work = 0 }
	end
	save.first, save.soon = false, false
	h:Advance(21)
	real:Run(function()
		c.kernel:Get("Land"):Ask(10, "clear")
	end)
	local names = { "toon/work_oven", "toon/work_mill", "toon/work_garden" }
	for _, id in { "root", "mole", "flour", "tray", "dough" } do
		table.insert(names, "toon/round_" .. id)
	end
	s.Core.World.Kit:Ready(names, 60)
	local rounds
	local function hand(down)
		c.world:Run(function()
			if down then
				rounds:Down()
			else
				rounds:Up()
			end
		end)
	end
	local function begin(place)
		local _, piece = Home:Find(p, "work_" .. place)
		real:Go(Home:Spot(p, piece.x, piece.z + 9))
		s:Step(2)
		rounds = c.kernel:Get("Work"):Rounds()
		c.world:Run(function()
			print(place, rounds:Start(place))
		end)
		s:Step(1.1)
	end
	-- Until the round says that a good hand would do it now.
	local function wait(fn)
		for _ = 1, 60 do
			if fn() then
				return
			end
			s:Step(0.1)
		end
		print("waited in vain")
	end
	local function leave()
		c.world:Run(function()
			rounds:Stop()
		end)
		s:Step(1)
	end
	begin("garden")
	hand(true)
	s:Step(0.6)
	s:Shot("she pulls")
	wait(function()
		return rounds.now and rounds.now.squeaked
	end)
	hand(false)
	s:Step(0.35)
	s:Shot("plop")
	s:Step(2)
	hand(true)
	wait(function()
		return rounds.now and rounds.now.mole
	end)
	s:Step(0.4)
	s:Shot("too long: a mole hangs on it")
	leave()
	begin("mill")
	s:Step(0.5)
	s:Shot("on a sail")
	wait(function()
		return rounds:Want().down
	end)
	hand(true)
	s:Step(0.4)
	s:Shot("off at the top")
	s:Step(0.5)
	s:Shot("into the flour")
	leave()
	begin("oven")
	s:Step(0.4)
	s:Shot("dough in the air")
	c.world:Run(function()
		rounds:Steer(rounds:Want().x or 0)
	end)
	wait(function()
		return rounds.now and rounds.now.caught
	end)
	s:Shot("caught")
	leave()
end
