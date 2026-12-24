-- What Build/Cheese draws, each thing for itself.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Cheese = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Build.Cheese)
	local hero = P.hero(s, { set = "firstcheese", turn = math.pi })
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
	for i, mood in { "look", "beg", "open", "love", "full", "oh" } do
		put(Cheese.giant(kit, mood), -13 + 13 * ((i - 1) % 3), 12.5 - 8.5 * ((i - 1) // 3), 1.75)
	end
	shot("giant")
	put(Cheese.mate(kit, "happy", 0), -16, 11, 2)
	put(Cheese.mate(kit, "oh", 1), -12, 11, 2)
	put(Cheese.capsule(kit, "oh"), -13, 1, 2)
	put(Cheese.chute(kit), -4, 0.4, 1.6)
	put(Cheese.lump(kit, 1), 4.5, 1, 1.6)
	put(Cheese.lump(kit, 2), 12.5, 1, 1.6)
	put(Cheese.flag(kit), 8, 9, 1)
	put(Cheese.piece(kit, 0), -6, 12.5, 1.6)
	put(Cheese.nose(kit), 15, 11.5, 2)
	put(Cheese.earth(kit), 0, 12.5, 1.6)
	shot("things")
	for i = 1, 3 do
		put(Cheese.planet(kit, i), -20 + i * 5, 12, 2)
	end
	put(Cheese.wing(kit, 1), 6, 8, 1.6)
	put(Cheese.wing(kit, -1), 5, 8, 1.6)
	put(Cheese.rest(kit), -10, 5, 1.2)
	put(Cheese.mitts(kit), 6, 4, 1.6)
	shot("planets")
	for i = 1, 3 do
		put(Cheese.room(kit, i), 0, 0, 1)
		if i == 1 then
			put(Cheese.hill(kit), 0, 2.4, 1, -9)
			put(Cheese.earth(kit), -9, 9, 1.6, -14)
		end
		s:Camera(CFrame.lookAt(Vector3.new(0, 4, 13), Vector3.new(0, if i == 1 then 5 else 9, 0)), 60)
		shot("room " .. i)
	end
end
