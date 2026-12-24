-- It Won't Stay Put: how they follow her on the ground and in the air.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "stillwet" })
	hero:Effect("aura/stillwet")
	hero:Pose("stand")
	local function look(from, at, lens)
		s:Camera(CFrame.lookAt(from, at), lens or 40)
	end
	P.run(s, hero, 0.6)
	-- She walks past.
	local z = 0
	P.run(s, hero, 1, function(_, dt)
		z -= 9 * dt
		hero:Pose("run")
		hero:Place(CFrame.new(0, 0, z))
		look(Vector3.new(7, 4.5, z - 9), Vector3.new(0, 1.8, z + 1.5))
	end)
	s:Shot("walk")
	hero:Pose("fly")
	hero.Floor = nil
	P.run(s, hero, 1.2, function(t, dt)
		z -= 24 * dt
		hero:Place(CFrame.new(0, 6 + 3 * t, z))
		look(Vector3.new(6, 9 + 3 * t, z - 9), Vector3.new(0, 7.5 + 3 * t, z + 1.5), 50)
	end)
	s:Shot("fly")
	P.run(s, hero, 0.5, function(t, dt)
		z -= 24 * dt
		hero:Place(CFrame.new(0, 9.6 + 3 * t, z))
		look(Vector3.new(0, 14 + 3 * t, z + 14), Vector3.new(0, 11 + 3 * t, z), 60)
	end)
	s:Shot("fly behind")
end
