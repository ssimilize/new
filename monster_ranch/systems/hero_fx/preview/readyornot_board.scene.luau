-- What Build/Quilt draws, each thing for itself.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Quilt = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Build.Quilt)
	local hero = P.hero(s, { set = "readyornot", turn = math.pi })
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
	for i, how in { "hide", "peek", "oh", "joy" } do
		put(Quilt.rabbit(kit, how), -20 + i * 5.4, 9, 3)
	end
	put(Quilt.bundle(kit), 8, 11, 1.4)
	put(Quilt.cotton(kit), 15, 11, 1.8)
	put(Quilt.stitch(kit), -17, 6.5, 4)
	put(Quilt.needle(kit), -13, 1.5, 2)
	put(Quilt.slider(kit), -9, 5, 2)
	for i = 1, 3 do
		put(Quilt.runner(kit, i), -9 + i * 5, 1, 1.7)
	end
	shot("small")
	put(Quilt.lump(kit, "still"), -13, 1, 1.8)
	put(Quilt.lump(kit, "tug"), 0, 1, 1.8)
	put(Quilt.cloth(kit, 1), 13, 11, 1.2)
	put(Quilt.cloth(kit, 2), 13, 5, 1.2)
	shot("blankets")
	put(Quilt.ear(kit), 1.8, 7.6, 0.8, -0.4)
	put(Quilt.ear(kit, true), -1.8, 7.6, 0.8, -0.4)
	put(Quilt.hill(kit), 0, 0, 0.9)
	put(Quilt.gap(kit), 12.5, 9, 0.9)
	put(Quilt.shine(kit), -13, 7, 5)
	shot("hill")
	s:Camera(CFrame.lookAt(Vector3.new(0, 0, 30), Vector3.new(0, 0, 0)), 4.02)
	put(Quilt.paw(kit, 1), 0.9, 0, 1)
	put(Quilt.paw(kit, -1), -0.9, 0, 1, 0.1)
	shot("paws")
	hero:Place(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0))
	for i, pose in { "seek", "spy" } do
		s:Camera(CFrame.lookAt(Vector3.new(0, 5, 17), Vector3.new(0, 5.4, 0)), 60)
		hero:Pose(pose)
		P.run(s, hero, 0.6)
		put(Quilt.room(kit, i), 0, 0, 1)
		all[1]:Put(CFrame.Angles(0, math.pi, 0), Vector3.new(1, 1, 1))
		put(Quilt.field(kit), 0, 0, 1)
		all[2]:Put(CFrame.Angles(0, math.pi, 0), Vector3.new(1, 1, 1))
		shot("room" .. i)
	end
	for _, pose in { "seek", "spy" } do
		s:Camera(CFrame.lookAt(Vector3.new(0, 4, 9), Vector3.new(0, 3, 0)), 45)
		hero:Pose(pose)
		P.run(s, hero, 0.7)
		shot(pose)
	end
end
