-- What Build/Lint draws, each thing for itself.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Lint = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Build.Lint)
	local hero = P.hero(s, { set = "tumbledry", turn = math.pi })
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
		put(Lint.ball(kit, i, if i % 2 == 0 then "end" else "calm"), -21 + i * 5, 13, 1.7)
		put(Lint.sock(kit, i), -21 + i * 4, 8.6, 2.2)
	end
	put(Lint.clump(kit, "calm"), 8, 12.6, 1.9)
	put(Lint.ring(kit), 1.6, 5.4, 3.6)
	put(Lint.wash(kit), 1.6, 5.4, 3.6, 0.2)
	put(Lint.glass(kit), 7, 5.4, 3.6)
	put(Lint.heap(kit), -11, 0.4, 2)
	put(Lint.zap(kit), 15.6, 13, 4)
	put(Lint.steam(kit), 16, 4, 1.8)
	shot("small")
	put(Lint.fuzz(kit, 1), -13, 9, 4)
	put(Lint.fuzz(kit, 3), -3, 9, 5)
	put(Lint.bolt(kit), 6, 1, 13)
	put(Lint.wool(kit), 9, 9, 4)
	put(Lint.flock(kit, 1), -10, 2, 2)
	shot("large")
	s:Camera(CFrame.lookAt(Vector3.new(0, 5, 17), Vector3.new(0, 6.4, 0)), 62)
	hero:Place(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0))
	put(Lint.room(kit, 2), 0, 0, 1)
	all[1]:Put(CFrame.Angles(0, math.pi, 0), Vector3.new(1, 1, 1))
	put(Lint.line(kit), 0, 9, 1)
	shot("warm")
end
