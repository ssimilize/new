-- Ready or Not: the aura.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "readyornot" })
	hero:Effect("aura/readyornot")
	hero:Pose("stand")
	local function look(from, at, lens)
		s:Camera(CFrame.lookAt(from, at), lens or 40)
	end
	look(Vector3.new(0, 4.4, -16), Vector3.new(0, 3.9, 0), 38)
	local clock = 0
	for _, time in { 1.5, 2.6, 4.2, 5.2, 5.8, 8.6, 10.3, 11.4, 14.8, 16.6 } do
		P.run(s, hero, time - clock)
		clock = time
		s:Shot(string.format("%.1f", time))
	end
	P.run(s, hero, 18.6 + 2.2 - clock)
	look(Vector3.new(-3.6, 2.6, -8), Vector3.new(-1, 1.8, -0.6), 40)
	P.run(s, hero, 0.05)
	s:Shot("near")
	look(Vector3.new(7, 9, -11), Vector3.new(0, 2.4, 0))
	P.run(s, hero, 1)
	s:Shot("above")
end
