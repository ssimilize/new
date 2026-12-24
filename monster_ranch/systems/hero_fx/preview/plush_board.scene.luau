-- What Build/Plush draws, each thing for itself.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Plush = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Build.Plush)
	local hero = P.hero(s, { set = "stitches", turn = math.pi })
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
	for i, row in { { "roar", 2 }, { "sad", 1 }, { "oh", 1 }, { "happy", 2 }, { "sleep", 2 } } do
		put(Plush.giant(kit, row[1], row[2]), -21 + i * 7, 5.6, 0.82)
	end
	put(Plush.bed(kit), -10, 0, 1)
	put(Plush.under(kit, "look"), -10, 0.8, 1.6)
	put(Plush.flag(kit), -2.6, 1, 1.4)
	put(Plush.ear(kit), 1, 0.6, 1.2)
	put(Plush.small(kit, "shy"), 5, 0.4, 1.8)
	put(Plush.small(kit, "happy"), 9.6, 0.4, 1.8)
	put(Plush.cotton(kit), 13, 2, 1.4)
	put(Plush.button(kit, 1), 16, 2, 1.4)
	shot("who")
	for i, how in { 1, 2, "look", "happy", "sees", "flat" } do
		put(Plush.doll(kit, "bunny", how), -20 + i * 4, 9.6, 1.6)
	end
	put(Plush.doll(kit, "bear", 1), 8, 9.6, 1.6)
	put(Plush.doll(kit, "bear", "happy"), 12, 9.6, 1.6)
	for i = 1, 6 do
		put(Plush.figure(kit, i), -20 + i * 5, 0.6, 1.1)
	end
	put(Plush.needle(kit), 14, 1, 1.6)
	put(Plush.seam(kit), 17, 8, 1)
	shot("dolls")
	put(Plush.wing(kit, 1, 1), -7, 9, 1.4)
	put(Plush.wing(kit, -1, 2), -8, 9, 1.4)
	put(Plush.blanket(kit), 11, 10, 3.4)
	put(Plush.arm(kit, 1), 1, 3, 1.1)
	put(Plush.arm(kit, -1), 3, 2, 1.1)
	for i = 1, 4 do
		put(Plush.star(kit, i), 9 + i * 0.01 + (i - 1) * 2.6, 2, 1.1)
	end
	shot("wings")
	hero:Place(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0))
	for i = 1, 2 do
		s:Camera(CFrame.lookAt(Vector3.new(0, 3, 18), Vector3.new(0, 6.4, 0)), 60)
		local room = Plush.room(kit, i)
		room:Put(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0), Vector3.new(1, 1, 1))
		table.insert(all, room)
		shot("room" .. i)
	end
end
