-- What Build/Balloon draws, each thing for itself.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Balloon = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Build.Balloon)
	local hero = P.hero(s, { set = "dontletgo", turn = math.pi })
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
	for i = 1, 4 do
		put(Balloon.lost(kit, i, if i % 2 == 0 then "oh" else "smile"), -21 + i * 5, 13, 2)
	end
	put(Balloon.heart(kit), 9, 12.4, 4)
	put(Balloon.dog(kit), -15, 1, 2)
	put(Balloon.pump(kit), -8, 1, 1.8)
	put(Balloon.doll(kit), -1, 0.6, 1.4)
	put(Balloon.arm(kit), 5, 1, 1.6)
	put(Balloon.leg(kit), 9, 1, 1.6)
	put(Balloon.weight(kit), 14, 4.4, 2.4)
	put(Balloon.bow(kit, "tied"), 14, 2.4, 1.4)
	shot("small")
	put(Balloon.wheel(kit), -11, 8, 0.8)
	put(Balloon.car(kit, 1, true), 0, 14, 1.5)
	put(Balloon.car(kit, 2), 4.4, 14, 1.5)
	put(Balloon.bell(kit), 9, 14, 1.6)
	put(Balloon.tower(kit), 13, 1, 2)
	put(Balloon.gown(kit), 2, 3.4, 5.4)
	put(Balloon.crew(kit, 1), 5, 0.6, 2)
	shot("large")
	s:Camera(CFrame.lookAt(Vector3.new(0, 5, 17), Vector3.new(0, 7.4, 0)), 62)
	hero:Place(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0))
	put(Balloon.room(kit, 1), 0, 0, 1)
	all[1]:Put(CFrame.Angles(0, math.pi, 0), Vector3.new(1, 1, 1))
	shot("fair")
end
