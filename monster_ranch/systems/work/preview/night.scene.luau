-- The lantern at the gate at night, alone: the offer, both asleep, how long, from above, up again; then on a horse, and at dawn.
-- python tools/shot.py work/night --strip 3 --size 844x390
return function(s)
	local Real = require("../../tasks/tests/Real")
	local server, client = table.clone(Real.SERVER), table.clone(Real.CLIENT)
	for _, list in { server, client } do
		table.insert(list, "home")
		table.insert(list, "work")
	end
	table.insert(client, "hero")
	local c, h, p = s:Play({ systems = server, clients = client, save = Real.ready })
	local real = Real.new(h, c, p, 8)
	local Home, Friends = h:System("Home"), h:System("Friends")
	h:Section(p, "Home").step = 2
	Home:Add(p, "work_garden", -6, -18)
	local Land = c.kernel:Get("Land")
	local hour = 21.4
	Land.Hour = function()
		return hour
	end
	real:Run(function()
		Land:Ask(hour, "clear")
	end)
	local x, z = Home:Spot(p, 0, 40)
	real:Go(x, z)
	s:Step(3)
	local evening = c.kernel:Get("Work"):Evening()
	local at = evening.at.Position
	real:Go(at.X + 4, at.Z + 4)
	s.Core.World.Kit:Ready({ "toon/work_moon", "toon/work_moon_lit", "toon/work_lantern" }, 60)
	s:Step(3)
	s:Shot("one round button with a moon")
	local function press(name)
		c:Click(c.playerGui:FindFirstChild(name, true) or error("no button " .. name))
	end
	press("Offer")
	s:Step(2.5)
	s:Shot("both asleep: until morning")
	s:Step(5)
	s:Shot("how long, and up any time")
	press("WorkUp")
	s:Step(1.5)
	s:Shot("up again")
	local id = Friends:Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
	h:Section(p, "Work").places.garden = { id = id, size = 0, since = 1, work = 0 }
	h:Advance(21)
	real:Size(1)
	s:Step(2)
	press("Offer")
	s:Step(6)
	s:Shot("beside a horse, and somebody works")
	press("WorkTonight")
	s:Step(3)
	s:Shot("from above, with a line for the lamps")
	press("WorkGoodNight")
	s:Step(2)
	hour = 5.7
	real:Run(function()
		Land:Ask(nil, "clear")
	end)
	s:Step(1.2)
	s:Shot("good morning")
end
