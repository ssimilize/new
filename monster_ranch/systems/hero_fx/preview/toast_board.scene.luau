-- What Build/Toast draws, each thing for itself.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Toast = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Build.Toast)
	local hero = P.hero(s, { set = "toasted", turn = math.pi })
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
	for i, mood in { "smile", "happy", "oh", "sleep" } do
		put(Toast.slice(kit, i, mood, (i + 1) % 3), -20 + i * 4, 0.2, 1.5)
	end
	put(Toast.towel(kit), -16, 4.3, 1.5)
	for i, mood in { "smile", "wink", "oh", "flat" } do
		put(Toast.butter(kit, mood, 1), -20 + i * 4, 6, 2)
	end
	put(Toast.egg(kit, "happy", 1), -16, 10, 2.4)
	put(Toast.egg(kit, "oh", 2), -11, 10, 2.4)
	put(Toast.dial(kit), -4, 11.5, 2)
	put(Toast.hand(kit), -4, 11.5, 2, 0.5)
	put(Toast.slot(kit), 9, 0.2, 1.6, -1)
	put(Toast.toaster(kit, "smile"), 9, 0.2, 1.6)
	put(Toast.lever(kit), 14.4, 6, 1.6, 0.5)
	put(Toast.cakes(kit), 7, 11.5, 1.6)
	put(Toast.plate(kit), 0, 2, 0.9, 1)
	shot("who")
	put(Toast.sun(kit, "cool"), -11, 7, 3.6)
	put(Toast.wing(kit, 1), 8, 2, 1.7)
	put(Toast.wing(kit, -1), 7, 2, 1.7)
	put(Toast.bite(kit), 1, 12, 2)
	shot("sun")
	for i = 1, 4 do
		put(Toast.room(kit, i), 0, 0, 1)
		s:Camera(CFrame.lookAt(Vector3.new(0, 4, 13), Vector3.new(0, if i == 4 then 9 else 5, 0)), 60)
		shot("room " .. i)
	end
end
