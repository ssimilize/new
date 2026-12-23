-- Cut Out: the entrance of the Paper Wind in eight pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "paperwind" })
	P.run(s, hero, 0.1)
	hero:Effect("entrance/paperwind")
	s:Camera(CFrame.lookAt(Vector3.new(-2.5, 4.2, -14), Vector3.new(0, 3.5, 0)), 44)
	for _, t in { 0.15, 0.45, 0.7, 1.25, 1.42, 1.95, 2.55, 3.0 } do
		P.run(s, hero, t - (P.clock or 0))
		P.clock = t
		s:Shot(string.format("%.2f", t))
	end
end
