-- One Too Many: near, over seven seconds, from above.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "sixwings" })
	hero:Effect("aura/sixwings")
	hero:Pose("stand")
	local function look(from, at, lens)
		s:Camera(CFrame.lookAt(from, at), lens or 40)
	end
	look(Vector3.new(0, 4.6, -15), Vector3.new(0, 4.1, 0))
	P.film(s, hero, { from = 1.2, to = 5.4, count = 6, label = "front " })
	look(Vector3.new(-3, 7.6, -7), Vector3.new(0, 7, 0), 46)
	P.film(s, hero, { from = 0.1, to = 0.1, count = 1, label = "near " })
	look(Vector3.new(6, 9, -9), Vector3.new(0, 1.6, 0))
	P.film(s, hero, { from = 0.2, to = 0.2, count = 1, label = "above " })
end
