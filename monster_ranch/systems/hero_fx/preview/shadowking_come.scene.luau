-- Put Down Gently: the entrance of the King of Shadows in eight pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "shadowking" })
	P.run(s, hero, 0.1)
	hero:Effect("entrance/shadowking")
	s:Camera(CFrame.lookAt(Vector3.new(-2.5, 4.2, -14), Vector3.new(0, 3.5, 0)), 44)
	for _, t in { 0.2, 0.45, 0.8, 1.05, 1.62, 2.0, 2.35, 2.95 } do
		P.run(s, hero, t - (P.clock or 0))
		P.clock = t
		s:Shot(string.format("%.2f", t))
	end
end
