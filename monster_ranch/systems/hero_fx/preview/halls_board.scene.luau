-- What Build/Halls draws, each thing for itself.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Halls = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Build.Halls)
	local hero = P.hero(s, { set = "yellowrooms", turn = math.pi })
	local kit = hero:Effect("aura/surge").kit
	kit.strength = 0
	local all = {}
	local function put(thing, x, y, size, z)
		thing:Put(
			CFrame.new(x, y, z or 0) * CFrame.Angles(0, math.pi, 0),
			Vector3.new(size, size, if size == 1 then 1 else 0.3)
		)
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
	for i, state in { "shut", "ajar", "light", "dark" } do
		put(Halls.door(kit, i, state), -21 + i * 4.2, 9, 1.1)
	end
	put(Halls.chair(kit, "happy"), -15, 1, 1.4)
	put(Halls.chair(kit, "oh"), -9, 1, 1.4)
	put(Halls.rider(kit), -4, 1, 1.8)
	put(Halls.sign(kit, 1), 1, 7, 1.3)
	put(Halls.sign(kit, -1), 1, 12, 1.3)
	put(Halls.peep(kit, "duck", "oh"), 0.5, 2.6, 1.6)
	put(Halls.shadow(kit), 9, 0.4, 0.9)
	put(Halls.gate(kit), 14, 10, 1.6)
	put(Halls.wing(kit, 1), 6, 10, 0.8)
	shot("things")
	put(Halls.wing(kit, 1), 8, 2, 1.7)
	put(Halls.wing(kit, -1), 7, 2, 1.7)
	put(Halls.leaf(kit, 1), -9, 8, 4)
	put(Halls.leaf(kit, -1), -9, 8, 4)
	shot("wings")
	s:Camera(CFrame.lookAt(Vector3.new(0, 3.6, 13), Vector3.new(0, 4, 0)), 55)
	for i = 1, 2 do
		put(Halls.room(kit, i), 0, 0, 1)
		for q = 0, 3 do
			local thing = Halls.arch(kit, i == 1)
			put(thing, 0, 0, 1, -8 - 11 * q)
		end
		shot("rooms " .. i)
	end
	s:Camera(CFrame.lookAt(Vector3.new(0, 1, 18), Vector3.new(0, 7.4, 0)), 60)
	put(Halls.room(kit, 3), 0, 0, 1)
	put(Halls.gate(kit), 0, -2, 7, -24)
	shot("sky")
end
