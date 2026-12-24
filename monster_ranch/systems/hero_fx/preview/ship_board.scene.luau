-- What Build/Ship draws, each thing for itself.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Ship = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Build.Ship)
	local hero = P.hero(s, { set = "crosswind", turn = math.pi })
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
	s:Camera(CFrame.lookAt(Vector3.new(0, 5, 30), Vector3.new(0, 5, 0)), 40)
	put(Ship.back(kit), 0, 0, 1, -0.7)
	put(Ship.hull(kit), 0, 0, 1, 0.8)
	put(Ship.cloud(kit, 1), 0, -3.4, 1, 3)
	put(Ship.cloud(kit, 2), 0, -1.4, 1, -6)
	shot("ship")
	hero:Place(CFrame.new(0, 0, 60))
	for i, mood in Ship.KRAKEN do
		put(Ship.kraken(kit, mood), ({ -12, 0, 12, -7, 5 })[i], if i < 4 then 11.5 else 1.6, 0.8)
	end
	put(Ship.arm(kit, 1), 11, -3, 0.8)
	put(Ship.arm(kit, 2), 14, -3, 0.8)
	put(Ship.arm(kit, 1, true), -13, -3, 0.8)
	shot("kraken")
	put(Ship.anchor(kit), -13, 15, 2)
	put(Ship.sail(kit), -7, 15, 1.2)
	put(Ship.eye(kit, true), 0, 12, 2.2)
	put(Ship.eye(kit, false), 9, 12, 2.2)
	put(Ship.scope(kit), -14, 6, 2)
	for i, mood in { "sleep", "oh", "side" } do
		put(Ship.gull(kit, mood), -8 + i * 3, 3.4, 2.6)
	end
	put(Ship.plaster(kit), 5, 5.4, 1.6)
	put(Ship.bonk(kit), 9.4, 5.4, 1.6)
	put(Ship.cap(kit), 14, 4.6, 1.8)
	for i = 1, 3 do
		put(Ship.boat(kit, i, i == 2), -16 + i * 6, -1.6, 2)
	end
	put(Ship.chain(kit), 15, 15, 5)
	shot("small")
	put(Ship.sky(kit, 2), 0, 0, 1)
	put(Ship.cloud(kit, 3), 0, -3.4, 1, 3)
	put(Ship.cloud(kit, 4), 0, 0, 1, -6)
	shot("day")
end
