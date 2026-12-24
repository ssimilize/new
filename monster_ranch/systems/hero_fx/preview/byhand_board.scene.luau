-- What Build/Thumb draws, each thing for itself.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Thumb = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Build.Thumb)
	local hero = P.hero(s, { set = "byhand", turn = math.pi })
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
	for i = 1, 3 do
		put(Thumb.animal(kit, i, "stand"), -20 + i * 7, 10, 2.6)
		put(Thumb.animal(kit, i, "bow"), -20 + i * 7, 4.4, 2.6)
		put(Thumb.ball(kit, i), 0 + i * 5, 10, 2)
		put(Thumb.worm(kit, i), 0 + i * 5, 4.4, 2)
	end
	shot("small")
	for i = 1, 4 do
		put(Thumb.dough(kit, i), -21 + i * 8, 2, 1.7)
	end
	shot("dough")
	put(Thumb.fist(kit), -15, 6, 1.4)
	put(Thumb.palm(kit), 0, 1, 1.2)
	put(Thumb.clap(kit), 8, 6, 1.5)
	put(Thumb.clap(kit, true), 7.4, 6, 1.5)
	put(Thumb.cup(kit), 11, 9, 1, 1)
	shot("hands")
	s:Camera(CFrame.lookAt(Vector3.new(0, 0, 30), Vector3.new(0, 0, 0)), 4.02)
	put(Thumb.door(kit), 0, 0, 1)
	shot("door")
	put(Thumb.slab(kit), -1.35, 0, 1)
	put(Thumb.pin(kit), 1.4, 0, 1, 0.1)
	shot("slab")
	hero:Place(CFrame.new(0, 0.9, 0) * CFrame.Angles(0, math.pi, 0))
	for i, pose in { "stand", "mended" } do
		s:Camera(CFrame.lookAt(Vector3.new(0, 5, 17), Vector3.new(0, 5.4, 0)), 60)
		hero:Pose(pose)
		P.run(s, hero, 0.6)
		put(Thumb.room(kit, i), 0, 0, 1)
		all[1]:Put(CFrame.Angles(0, math.pi, 0), Vector3.new(1, 1, 1))
		put(Thumb.wheel(kit, if i == 2 then "gold" else "all"), 0, 0, 1)
		all[2]:Put(CFrame.Angles(0, math.pi, 0), Vector3.new(1, 1, 1))
		shot("room" .. i)
	end
	s:Camera(CFrame.lookAt(Vector3.new(0, 4.6, 9), Vector3.new(0, 3.4, 0)), 45)
	put(Thumb.crack(kit, "gold"), 0, 0.9, 1, 0.78)
	shot("mended")
end
