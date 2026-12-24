-- The Moon on one sheet: eight pictures of the awakening, four of the entrance, four of the aura.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(s, "fallsup", { 1.0, 1.7, 2.2, 3.1, 3.75, 4.36, 5.4, 6.1 }):Destroy()
	P.come(s, "fallsup", { 0.6, 1.24, 1.6, 2.6 }, { set = "fallsup" }):Destroy()
	local hero = P.hero(s, { set = "fallsup", turn = math.pi })
	s:Camera(CFrame.lookAt(Vector3.new(0, 3.8, 11), Vector3.new(0, 2.6, 0)), 42)
	hero:Pose("stand")
	hero:Effect("aura/fallsup")
	local now = 0
	for _, t in { 1.9, 3.3, 5.1, 8.85 } do
		P.run(s, hero, t - now)
		now = t
		s:Shot(string.format("%.2f", t))
	end
end
