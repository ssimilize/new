-- Lit: the entrance of Candlelight in eight pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "surge" })
	P.run(s, hero, 0.1)
	hero:Effect("entrance/surge")
	s:Camera(CFrame.lookAt(Vector3.new(-2.5, 4.2, -14), Vector3.new(0, 3.5, 0)), 44)
	for _, t in { 0.27, 0.42, 0.75, 1.2, 1.5, 1.64, 1.95, 2.4 } do
		P.run(s, hero, t - (P.clock or 0))
		P.clock = t
		s:Shot(string.format("%.2f", t))
	end
end
