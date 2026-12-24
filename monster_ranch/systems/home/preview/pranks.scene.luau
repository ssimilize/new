-- What the friends at home were up to over night: the gate as one comes in the morning, then each of the eight scenes, on and at its end.
-- python tools/shot.py home/pranks --strip 3 --size 568x320
return function(s)
	local Set = require("./Set")
	local Pranks = require(game:GetService("ReplicatedStorage").Systems.Home.Pranks)
	local set = Set.new(s, {}, function(h, p)
		local Home = h:System("Home")
		h:Section(p, "Home").step = 2
		Home:Add(p, "toon/cottage", 8, -14, 0)
		Home:Add(p, "toon_snail", -20, -4, 1)
	end, 8)
	local p, home = set.p, set.home
	local names = {}
	for id, pal in set.h:System("Home"):Pals(p) do
		if pal.size < 2 then
			table.insert(names, id)
		end
	end
	table.sort(names)
	print("friends at home", #names)
	set.real:Size(1)
	set:Go(0, 40)
	s:Step(2, 1 / 8)
	set:Settle()
	local yard = home:Yard()
	local scenes = yard.extras.pranks
	set:Wait(6, function()
		return next(scenes.all) ~= nil
	end)
	set:Shot("she comes home")
	set.real:Run(function()
		for n in table.clone(scenes.all) do
			scenes:_drop(n)
		end
	end)
	scenes._sync = function() end
	for _, row in Pranks.List do
		set.real:Run(function()
			scenes:_begin(
				3,
				{ id = row.id, who = table.move(names, 1, math.min(#names, row.cast), 1, {}), x = 0, z = 22 }
			)
		end)
		local scene = scenes.all[3]
		if scene then
			s:Step(1.6, 1 / 12)
			set:Shot(row.id)
			scene.give = function() end
			scene.state, scene.t, scene.was = "ends", 0, 0
			s:Step(1.1, 1 / 15)
			set:Shot(row.id .. ", helped")
			set.real:Run(function()
				scenes:_drop(3)
			end)
		else
			print("not begun", row.id)
		end
	end
end
