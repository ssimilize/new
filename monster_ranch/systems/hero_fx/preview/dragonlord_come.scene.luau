-- Laundry Day: the entrance of the dragon.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "dragonlord" })
	P.run(s, hero, 0.1)
	hero:Effect("entrance/dragonlord")
	s:Camera(CFrame.lookAt(Vector3.new(-2.5, 4.2, -14), Vector3.new(0, 3.5, 0)), 44)
	for _, t in { 0.18, 0.45, 1.0, 1.4, 1.68, 2.05, 2.62, 3.0 } do
		P.run(s, hero, t - (P.clock or 0))
		P.clock = t
		s:Shot(string.format("%.2f", t))
	end
end
