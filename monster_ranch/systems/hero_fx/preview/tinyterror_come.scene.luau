-- Stomp: the entrance of the small monster.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "tinyterror" })
	P.run(s, hero, 0.1)
	hero:Effect("entrance/tinyterror")
	s:Camera(CFrame.lookAt(Vector3.new(-2.5, 4.2, -14), Vector3.new(0, 3.5, 0)), 44)
	for _, t in { 0.35, 0.55, 0.95, 1.35, 1.8, 2.25, 2.55, 3.0 } do
		P.run(s, hero, t - (P.clock or 0))
		P.clock = t
		s:Shot(string.format("%.2f", t))
	end
end
