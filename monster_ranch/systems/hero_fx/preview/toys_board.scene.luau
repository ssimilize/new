-- What Build/Toys draws, each thing for itself.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Toys = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Build.Toys)
	local hero = P.hero(s, { set = "windup", turn = math.pi })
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
	for i, kind in { "bear", "duck", "cat" } do
		put(Toys.band(kit, kind, 1, "happy"), -20 + i * 4, 0.2, 2)
		put(Toys.band(kit, kind, 2, "sleep"), -20 + i * 4, 5.4, 2)
	end
	for i, how in { "stand", "push", "idea", "tired" } do
		put(Toys.mouse(kit, how), -5 + i * 4, 0.2, 2.2)
	end
	for i = 1, 3 do
		put(Toys.gear(kit, i), -5 + i * 4, 6.4, 1.8)
	end
	put(Toys.gauge(kit), 14, 6.4, 2.4)
	put(Toys.needle(kit), 14, 6.4, 2.4, 0.5)
	put(Toys.key(kit), -12, 12, 1.5)
	put(Toys.screw(kit), -8, 12, 2)
	put(Toys.spring(kit), -5, 11, 2.6)
	put(Toys.claw(kit, 1), 0, 13.6, 1.4)
	put(Toys.claw(kit, 2), 5, 13.6, 1.4)
	shot("band")
	put(Toys.ride(kit, "horse", 1), -13, 6, 1.7)
	put(Toys.ride(kit, "duck", -1), -5, 6, 1.7)
	put(Toys.roof(kit, 1), 8, 6, 1.7)
	put(Toys.drum(kit), 8, 5, 1.4)
	shot("round")
	put(Toys.sign(kit, "open"), -9, 7, 3)
	put(Toys.sign(kit, "sleep"), 9, 7, 3)
	shot("sign")
	put(Toys.room(kit, 1), 0, 0, 1)
	s:Camera(CFrame.lookAt(Vector3.new(0, 4, 13), Vector3.new(0, 5, 0)), 60)
	shot("room")
	put(Toys.room(kit, 2), 0, 0, 1)
	s:Camera(CFrame.lookAt(Vector3.new(0, 4, 20), Vector3.new(0, 9, 0)), 60)
	shot("tent")
end
