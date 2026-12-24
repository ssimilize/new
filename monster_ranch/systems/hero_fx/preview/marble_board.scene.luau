-- What Build/Marble draws, each thing for itself.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Marble = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Build.Marble)
	local hero = P.hero(s, { set = "laurel", turn = math.pi })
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
	for i, pose in { "noble", "dance", "dance2", "caught" } do
		for q, who in { "cat", "bear", "duck" } do
			put(
				Marble.statue(kit, who, pose),
				-23 + (i - 1) * 12.4 + (q - 1) * 4.1,
				if i % 2 == 1 then 7.6 else 0.4,
				0.98
			)
		end
	end
	shot("who")
	for i, how in { 1, 2, "nose", "still", "party", "party2" } do
		put(Marble.guard(kit, how), -19 + i * 4.6, 9.6, 1.6)
	end
	put(Marble.plinth(kit), 15, 10, 1.6)
	put(Marble.beam(kit), 0, 5, 1)
	for i, how in { "sit", "oh", "sleep", "fly", "fly2" } do
		put(Marble.pigeon(kit, how), 2 + i * 3.4, 5, 2)
	end
	for i = 1, 3 do
		put(Marble.block(kit, i), -20 + i * 5, 0.2, 0.8)
	end
	put(Marble.artist(kit, 1, "smile"), 2, 0.4, 1.8)
	put(Marble.artist(kit, 2, "oh"), 7.4, 0.4, 1.8)
	put(Marble.column(kit), 13, 0.4, 2)
	put(Marble.eyes(kit, 1, true), 17, 1, 8)
	shot("work")
	put(Marble.lion(kit, true), -12, 9, 1.8)
	put(Marble.lion(kit, false), -2, 9, 1.4)
	put(Marble.hand(kit, "back"), -12, 0.6, 1)
	put(Marble.hand(kit, "front"), -3, 2.4, 1)
	put(Marble.wing(kit, 1, 1), 10, 6, 1.4)
	put(Marble.wing(kit, -1, 2), 9, 6, 1.4)
	put(Marble.wreath(kit), 6, 2.4, 2)
	shot("gold")
	hero:Place(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0))
	for i = 1, 2 do
		s:Camera(CFrame.lookAt(Vector3.new(0, 3, 18), Vector3.new(0, 6.4, 0)), 60)
		local room = Marble.room(kit, i)
		room:Put(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0), Vector3.new(1, 1, 1))
		table.insert(all, room)
		shot("room" .. i)
	end
end
