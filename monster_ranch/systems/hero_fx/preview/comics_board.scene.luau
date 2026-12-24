-- What Build/Comics draws, each thing for itself.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Comics = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Build.Comics)
	local hero = P.hero(s, { set = "comet", turn = math.pi })
	local kit = hero:Effect("aura/surge").kit
	kit.strength = 0
	local all = {}
	local function put(thing, x, y, size, z)
		thing:Put(CFrame.new(x, y, z or 0) * CFrame.Angles(0, math.pi, 0), Vector3.new(size, size, 0.3))
		table.insert(all, thing)
	end
	local function shot(name)
		P.run(s, hero, 0.05)
		s:Shot(name)
		for _, thing in all do
			thing:Hide()
		end
		all = {}
	end
	s:Camera(CFrame.lookAt(Vector3.new(0, 7, 30), Vector3.new(0, 7, 0)), 40)
	hero:Place(CFrame.new(0, 0, 60))
	for i, mood in { "grr", "cross", "sulk", "crack" } do
		put(Comics.meteor(kit, mood), -21 + i * 4.6, 14, 1.8)
	end
	put(Comics.tail(kit, 1), 3, 11, 1.2)
	put(Comics.mother(kit, "look"), 9, 13.5, 2.4)
	put(Comics.mother(kit, "wink"), 15, 13.5, 2.4)
	for i, mood in { "cry", "oh", "smile", "happy" } do
		put(Comics.baby(kit, mood, 1 + i % 2), -21 + i * 4, 7, 1.6)
	end
	for i, what in { "!", "?", "heart", "drop" } do
		put(Comics.say(kit, what), i * 3.2 - 1, 7, 1.3)
	end
	put(Comics.pow(kit), 16.5, 7, 2.4)
	put(Comics.mate(kit, "frog", "smile", 1), -18, 0.6, 2)
	put(Comics.mate(kit, "chick", "happy", "land"), -13, 0.6, 2)
	put(Comics.mate(kit, "mouse", "sulk", "flat"), -8, 0.6, 2)
	put(Comics.mate(kit, "mouse", "smile", 2), -3, 0.6, 2)
	put(Comics.cone(kit), 1, 0.6, 2)
	put(Comics.sweeper(kit, 1, "oh"), 5, 0.6, 2)
	put(Comics.sweeper(kit, 2, "smile"), 10, 0.6, 2)
	shot("who")
	put(Comics.cape(kit, 1, 1), 9, 9, 1.4)
	put(Comics.cape(kit, -1, 2), 8, 9, 1.4)
	Comics.crater(kit, true):Put(CFrame.new(3, 0.1, 9), Vector3.new(2, 0.3, 2))
	Comics.crater(kit, false):Put(CFrame.new(9, 0.1, 9), Vector3.new(2, 0.3, 2))
	put(Comics.leaf(kit), -11, 10, 4)
	put(Comics.flood(kit), -11, 2, 3)
	shot("cape")
	put(Comics.panel(kit, 1), -7.6, 1.6, 0.98)
	put(Comics.panel(kit, 2), 10.6, 1.6, 0.98)
	shot("page")
	put(Comics.panel(kit, 3), -7, 4, 1.5)
	put(Comics.panel(kit, 4), 7, 4, 1.5)
	shot("small")
	s:Camera(CFrame.lookAt(Vector3.new(0, 1, 18), Vector3.new(0, 7.4, 0)), 60)
	local room = Comics.room(kit, 2)
	room:Put(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0), Vector3.new(1, 1, 1))
	shot("splash")
end
