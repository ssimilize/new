-- Falls Up, the aura of the Moon: the small moon eats, is full, burps, is new; then she runs.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "fallsup", turn = math.pi })
	s:Camera(CFrame.lookAt(Vector3.new(0, 3.8, 11), Vector3.new(0, 2.6, 0)), 42)
	hero:Pose("stand")
	local aura = hero:Effect("aura/fallsup")
	local now = 0
	for _, t in { 1.5, 1.9, 3.3, 5.1, 7.3, 8.85 } do
		P.run(s, hero, t - now)
		now = t
		s:Shot(string.format("%.2f", t))
	end
	aura:Stop(true)
end
