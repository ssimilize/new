-- Touching Up, the aura of the Painted Forest: three brushes paint flowers and argue.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "nearlydone", turn = math.pi })
	s:Camera(CFrame.lookAt(Vector3.new(0, 3.8, 11), Vector3.new(0, 2.6, 0)), 42)
	hero:Pose("stand")
	local aura = hero:Effect("aura/nearlydone")
	local now = 0
	for _, t in { 1.4, 2.4, 3.7, 4.8, 6, 7.6 } do
		P.run(s, hero, t - now)
		now = t
		s:Shot(string.format("%.2f", t))
	end
	aura:Stop(true)
end
