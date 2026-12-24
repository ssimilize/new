-- The first evening at home, two: the mill turns, he looks, the home grows, it gets dark, he opens his eye; and when a Hill has got up
-- he wants to as well. One: home/first.
-- python tools/shot.py home/first_b --strip 3 --size 568x320
return function(s)
	local Set = require("./Set")
	local slot
	local set = Set.new(s, { "work" }, function(h, p)
		local Home = h:System("Home")
		slot = Home:Add(p, "toon/cottage", 10, 2)
		h:System("Big"):SetSize(p, "h_" .. p.UserId .. "_" .. string.match(slot, "%d+"), 2)
		for _, line in { "inklet", "cometkit" } do
			h:System("Friends"):Join(p, { line = line, stuff = "ink", way = "giveBack", start = 1 })
		end
	end, 13)
	local h, p, c = set.h, set.p, set.c
	local Home, Bag = h:System("Home"), h:System("Bag")
	set.real:Size(1)
	local _, mill = Home:Find(p, "work_mill")
	set:Go(mill.x + 2, mill.z + 13)
	s:Step(1.5, 1 / 8)
	set:Settle()
	set.real:Run(function()
		c.kernel:Get("Work"):Show("mill")
	end)
	s:Step(3, 1 / 15)
	set:Shot("shown once")
	print("at the mill", h:System("Work"):Busy(p, h:System("Friends"):Lead(p)))
	-- The second step.
	Bag:Add(p, "star", "all", 300, "scene")
	Bag:Add(p, "stuff", "ink", 20, "scene")
	set:Go(-8, 60)
	s:Step(2.5, 1 / 15)
	set:Settle()
	set:Shot("he looks: it is enough")
	set.real:Run(function()
		set.home:Yard().extras.place:Grow()
	end)
	s:Step(0.4)
	set:Shot("the edge runs outward")
	s:Step(3, 1 / 15)
	print("step", Home:Step(p), "lights", Home:Lights(p))
	-- Evening.
	set:Till(20.4)
	set:Go(-6, 62)
	s:Step(2, 1 / 8)
	set:Settle()
	set:Shot("evening")
	local save = h:Section(p, "Story")
	for _, step in { "friend", "place", "hill" } do
		save.seen[step] = true
	end
	h.kernel.Data:Get(p)._meta.playSeconds = 3600
	set:Wait(30, function()
		return c.kernel:Get("Mount"):Busy() == "film"
	end)
	s:Step(2.6, 1 / 15)
	set:Shot("the eye")
	s:Step(8, 1 / 8)
	print("the eye", h:System("Story"):Did(p, "eye"), "giant", Home:Giant(p))
	h:Advance(21)
	h.kernel.Bus:Publish("Hills.Up", nil, { key = "g_toon_1", land = "toon", called = false })
	s:Step(1.6, 1 / 15)
	set:Shot("he has seen a hill get up")
	s:Step(0.5)
	set:Shot("and wants to as well")
	print("giant", Home:Giant(p))
end
