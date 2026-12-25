-- Suction Night on the real ground, as she sees it: the bell, the table, who comes, a joke, the machine, and the hill from next door.
-- python tools/shot.py night/night --size 568x320 --scale 1 --strip 4
return function(s)
	local began = os.clock()
	local RS = s.game:GetService("ReplicatedStorage")
	local Field = require(RS.Systems.Night.Field)
	local c, h, player = s:Play({
		systems = {
			"big",
			"bag",
			"land",
			"friends",
			"mount",
			"home",
			"ring",
			"wild",
			"story",
			"folk",
			"night",
		},
		clients = { "big", "land", "friends", "mount", "hud", "decor", "home", "folk", "night" },
	}, function(c)
		c:Advance(0.5)
	end)
	local Home, Mount, Land = h:System("Home"), h:System("Mount"), h:System("Land")
	local Night = c.kernel:Get("Night")
	for _, land in { "friend", "toon", "jelly", "clay", "plush" } do
		h:System("Big"):Grant(player, land)
	end
	h:Section(player, "Story").seen.mama = true -- the first film is long over
	Mount:Give(player, "film")
	h:Section(player, "Home").step = 3 -- from here on there is a bell
	h.kernel.State:Dirty(player, { "profile", "Home" })
	h:Section(player, "Night").best = 5 -- some of them are houses by now
	s.Core.World.Kit:Ready(s.Core.World.Kit:Names("night"), 100)
	-- A scene lets the server step once a second (scripts/scene, frames); the night has ten in a second.
	local function go(seconds: number)
		for _ = 1, math.floor(seconds * 10 + 0.5) do
			s:Step(0.1)
			h:Step()
			h.kernel.State:FlushAll()
		end
	end
	local function stand(x, z)
		local wx, wz = Home:Spot(player, x, z)
		Mount:Put(player, wx, Land:Height(wx, wz), wz, "scene")
		go(1)
	end
	local bx, bz = Field.bell(Home:Pieces(player))
	stand(bx, bz + 5)
	s:Shot("at the bell")
	Night:Ring(1)
	go(4)
	s:Shot("the table")
	local function till(seconds, fn)
		for _ = 1, seconds * 5 do
			-- tools/shot.py gives a run up after 420 seconds and then has no picture at all.
			if os.clock() - began > 300 then
				print("the time is over: this picture is not what its name says")
				break
			end
			go(0.2)
			local show = Night:Show()
			if show and fn(show) then
				return show
			end
		end
		return Night:Show()
	end
	till(40, function(show)
		local near = 0
		for _, head in show.heads do
			near += if (head:At() - show.bellAt.Position).Magnitude < 45 then 1 else 0
		end
		return near >= 2
	end)
	s:Shot("they come")
	till(40, function(show)
		for _, head in show.heads do
			if head.rolls and head.rolls.t > 0.7 then
				return true
			end
		end
		return false
	end)
	s:Shot("one rolls")
	local show = Night:Show()
	local who = show and show:Nearest(show.bellAt.X, show.bellAt.Z, 200)
	if who then
		local at, tall = show.heads[who]:At()
		s:Camera(
			CFrame.lookAt(
				at + Vector3.new(tall * 1.1, tall * 0.8, tall * 1.5),
				at + Vector3.new(0, tall * 0.5, 0)
			),
			50
		)
		s:Shot("one of them, near")
	end
	till(140, function(now)
		return now.machine ~= nil
	end)
	go(1)
	s:Shot("the machine")
	show = Night:Show()
	if show then
		local middle = show.frame.Position
		local out = show.frame.RightVector * 210 + show.frame.LookVector * -60
		local floor = Land:Height(middle.X + out.X, middle.Z + out.Z)
		s:Camera(CFrame.lookAt(middle + out + Vector3.new(0, floor + 40, 0), show:World(0, 0, 10)), 60)
		s:Step(0.05)
		s:Shot("from the next hill")
	end
end
