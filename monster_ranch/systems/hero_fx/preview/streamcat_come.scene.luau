-- Now Loading: the entrance of the streaming cat.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "streamcat" })
	P.run(s, hero, 0.1)
	hero:Effect("entrance/streamcat")
	s:Camera(CFrame.lookAt(Vector3.new(-2.5, 4.2, -14), Vector3.new(0, 3.5, 0)), 44)
	for _, t in { 0.25, 0.65, 1.05, 1.6, 2.0, 2.3, 2.65, 3.3 } do
		P.run(s, hero, t - (P.clock or 0))
		P.clock = t
		s:Shot(string.format("%.2f", t))
	end
end
