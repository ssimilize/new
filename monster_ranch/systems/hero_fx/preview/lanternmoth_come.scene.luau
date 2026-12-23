-- Unfolded: the entrance of the lantern moth.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "lanternmoth" })
	P.run(s, hero, 0.1)
	hero:Effect("entrance/lanternmoth")
	s:Camera(CFrame.lookAt(Vector3.new(-2.5, 4.2, -14), Vector3.new(0, 3.5, 0)), 44)
	for _, t in { 0.3, 0.62, 0.8, 1.4, 1.85, 2.25, 2.75, 3.1 } do
		P.run(s, hero, t - (P.clock or 0))
		P.clock = t
		s:Shot(string.format("%.2f", t))
	end
end
