-- What Build/Gems draws, each thing for itself.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Gems = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Build.Gems)
	local hero = P.hero(s, { set = "gemqueen", turn = math.pi })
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
	for i, mood in Gems.LOOKS do
		put(Gems.mirror(kit), -18 + i * 6, 0.2, 1, -2)
		put(Gems.look(kit, mood), -18 + i * 6, 5.2, 1, -1)
	end
	put(Gems.cloth(kit), 16, 0.2, 1)
	for i, mood in { "smirk", "oh", "love" } do
		put(Gems.duck(kit, mood), -14 + i * 4, 12.4, 1.6)
	end
	for i = 1, 3 do
		put(Gems.crack(kit, i), -18 + i * 6, 0.2, 1, 0)
	end
	put(Gems.tape(kit), 3, 12, 1.4)
	put(Gems.heart(kit), 7, 12, 1.2)
	put(Gems.roll(kit), 10, 12, 2)
	put(Gems.paper(kit), 18, 12, 6)
	shot("mirror")
	hero:Place(CFrame.new(0, 0, 60))
	for i = 1, 5 do
		put(Gems.feather(kit, i % 2 + 1), -19 + i * 3, 0, 1.2)
		put(Gems.eye(kit, if i < 3 then "open" else "love"), -19 + i * 3, 11, 1.1, 0.5)
	end
	for i, mood in { "cool", "sulk", "happy" } do
		put(Gems.diva(kit, mood), -2 + i * 4, 0, 1.8)
	end
	for i = 1, 4 do
		put(Gems.shard(kit, i), -2 + i * 3, 6, 2)
	end
	for i, mood in { "love", "oh", "sleep" } do
		put(Gems.hand(kit, mood), -2 + i * 4, 12, 1.4)
	end
	put(Gems.gem(kit, 1, 1), 14, 0.1, 1.6)
	put(Gems.gem(kit, 2, 2), 17, 0.1, 1.6)
	put(Gems.mist(kit), 16, 10, 2.4)
	shot("crystal")
	for i, how in { "calm", "press", "big", "oh" } do
		put(Gems.bottle(kit, how), -17 + i * 5.4, 0.2, 1.1)
	end
	put(Gems.fan(kit), 12, 1, 2.4)
	shot("bottle")
	put(Gems.room(kit, 1), 0, 0, 1)
	s:Camera(CFrame.lookAt(Vector3.new(0, 4, 13), Vector3.new(0, 5, 0)), 60)
	shot("room")
end
