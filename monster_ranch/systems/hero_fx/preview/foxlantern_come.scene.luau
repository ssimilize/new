-- Leaf Trick: the entrance of the fox.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "foxlantern" })
	P.run(s, hero, 0.1)
	hero:Effect("entrance/foxlantern")
	s:Camera(CFrame.lookAt(Vector3.new(-2.5, 4.2, -14), Vector3.new(0, 3.5, 0)), 44)
	for _, t in { 0.3, 0.66, 0.95, 1.3, 1.9, 2.28, 2.5, 3.0 } do
		P.run(s, hero, t - (P.clock or 0))
		P.clock = t
		s:Shot(string.format("%.2f", t))
	end
end
