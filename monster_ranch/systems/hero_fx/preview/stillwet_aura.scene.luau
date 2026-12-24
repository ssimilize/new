-- It Won't Stay Put: near, over seven seconds, ten pictures, from above.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "stillwet" })
	hero:Effect("aura/stillwet")
	hero:Pose("stand")
	local function look(from, at, lens)
		s:Camera(CFrame.lookAt(from, at), lens or 40)
	end
	look(Vector3.new(0, 3.4, -12), Vector3.new(0, 2.5, 0))
	P.film(s, hero, { from = 0.4, to = 7.5, count = 10, label = "front " })
	look(Vector3.new(-3.2, 2.2, -6), Vector3.new(-0.9, 1.1, -0.6), 40)
	P.film(s, hero, { from = 0.1, to = 0.1, count = 1, label = "near " })
	look(Vector3.new(6, 9, -9), Vector3.new(0, 1.6, 0))
	P.film(s, hero, { from = 0.2, to = 0.2, count = 1, label = "above " })
end
