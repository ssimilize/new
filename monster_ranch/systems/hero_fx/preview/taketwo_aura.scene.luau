-- Old Stock, the aura of Film City: the cat runs, sits in the light, looks at us, and the film slips.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "taketwo", turn = math.pi })
	s:Camera(CFrame.lookAt(Vector3.new(0, 3.8, 11), Vector3.new(0, 2.6, 0)), 42)
	hero:Pose("stand")
	local aura = hero:Effect("aura/taketwo")
	local now = 0
	for _, t in { 1.2, 2.2, 3.4, 4.8, 6, 7.2 } do
		P.run(s, hero, t - now)
		now = t
		s:Shot(string.format("%.2f", t))
	end
	aura:Stop(true)
end
