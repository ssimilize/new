-- The first evening at home, played through on the real ground with everything it needs: she comes home, puts a house down and makes it
-- large, somebody comes and plays with it, the mill turns, the home grows, he opens his eye and wants to get up.
-- python tools/shot.py home/first --strip 3 --size 568x320
return function(s)
	local Real = require("../../tasks/tests/Real")
	local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)
	local server, client = table.clone(Real.SERVER), table.clone(Real.CLIENT)
	for _, list in { server, client } do
		table.insert(list, "home")
		table.insert(list, "work")
	end
	-- What o'clock it is follows from the seconds since 1970: the server waits until it is so late.
	local function till(h, hour)
		local now = h.adapters.Clock.Unix() % Lands.DAY
		h:Advance((hour / 24 * Lands.DAY - now) % Lands.DAY)
	end
	local c, h, p = s:Play({
		systems = server,
		clients = client,
		save = function(h, p)
			Real.ready(h, p)
			till(h, 10.5)
		end,
	})
	local real = Real.new(h, c, p, 3)
	local Home, Bag, Friends = h:System("Home"), h:System("Bag"), h:System("Friends")
	local home = c.kernel:Get("Home")
	local lead = Friends:Lead(p)
	real:Run(function()
		c.kernel:Get("Land"):Ask(nil, "clear")
	end)
	local function go(x, z, turn)
		local X, Z = Home:Spot(p, x, z)
		real:Go(X, Z, turn)
	end
	local function settle()
		for _ = 1, 60 do
			s:Step(0.1)
			if c.kernel:Get("Land"):Settled() then
				break
			end
		end
		s.Core.World.Kit:Ready(nil, 30)
		s:Step(0.1)
	end
	local function press(name)
		c:Click(s.gui:FindFirstChild(name, true) or error("nothing is called " .. name))
	end
	s:PaintedSky()
	real:Size(1)
	local site = Home:Site(p)
	local home_ = math.atan2(-(site.x - 0), -(site.z - 0)) -- from the middle of the land she rides toward it
	go(0, 74, home_)
	s:Step(3)
	settle()
	s:Shot("home, for the first time")
	Bag:Add(p, "thing", "toon/cottage", 1, "scene")
	go(4, 26, home_)
	s:Step(2)
	settle()
	press("HomeBuild")
	s:Step(1.5)
	s:Shot("what was in the pocket")
	press("Shelf_toon/cottage")
	s:Step(1.5)
	press("HomeSize1")
	s:Step(1.2)
	settle()
	s:Shot("a horse")
	press("HomeSize2")
	s:Step(1.6)
	settle()
	s:Shot("a house")
	press("HomeDone")
	s:Step(2)
	settle()
	s:Shot("and I stand before it")
	-- Whoever saw it from afar comes in through the gate.
	local folk = home:Yard().extras.folk
	local guest: any = nil
	for _ = 1, 60 do
		s:Step(0.5)
		local _, one = next(folk.all)
		guest = one
		if guest then
			break
		end
	end
	print("a visitor", guest and guest.row.line, guest and guest.row.stuff)
	s:Step(2)
	settle()
	s:Shot("somebody comes, with a present")
	if guest then
		s:Step(3)
		s:Shot("and runs to me")
		real:Run(function()
			folk:Greet(guest.name)
		end)
		s:Step(0.8)
		s:Shot("for me")
		for _ = 1, 40 do
			s:Step(0.5)
			if guest.guest then
				break
			end
		end
		s:Step(0.8)
		s:Shot("it tries the house")
	end
	-- The mill.
	local _, mill = Home:Find(p, "work_mill")
	go(mill.x + 2, mill.z + 13, home_)
	s:Step(1.5)
	real:Run(function()
		c.kernel:Get("Work"):Show("mill")
	end)
	s:Step(3)
	settle()
	s:Shot("shown once")
	print("at the mill", h:System("Work"):Busy(p, lead))
	-- The second step.
	for _, line in { "inklet", "cometkit" } do
		Friends:Join(p, { line = line, stuff = "ink", way = "giveBack", start = 1 })
	end
	Bag:Add(p, "star", "all", 300, "scene")
	Bag:Add(p, "stuff", "ink", 20, "scene")
	go(-8, 60, home_)
	s:Step(2.5)
	settle()
	s:Shot("he looks: it is enough")
	real:Run(function()
		home:Yard().extras.place:Grow()
	end)
	s:Step(0.35)
	s:Shot("the edge runs outward")
	s:Step(3)
	print("step", Home:Step(p), "lights", Home:Lights(p))
	-- Evening.
	till(h, 20.4)
	go(-6, 62, home_)
	s:Step(2)
	settle()
	s:Shot("evening")
	local save = h:Section(p, "Story")
	for _, step in { "friend", "place", "hill" } do
		save.seen[step] = true
	end
	h.kernel.Data:Get(p)._meta.playSeconds = 3600
	for _ = 1, 40 do
		s:Step(0.5)
		if c.kernel:Get("Mount"):Busy() == "film" then
			break
		end
	end
	s:Step(2.6)
	s:Shot("the eye")
	s:Step(9)
	print("the eye", h:System("Story"):Did(p, "eye"), "giant", Home:Giant(p))
	h:Advance(21)
	h.kernel.Bus:Publish("Hills.Up", nil, { key = "g_toon_1", land = "toon", called = false })
	s:Step(1.55)
	s:Shot("he has seen a hill get up")
	s:Step(0.5)
	s:Shot("and wants to as well")
	print("giant", Home:Giant(p))
end
