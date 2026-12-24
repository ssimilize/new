-- Film City on one sheet: eight pictures of the awakening, four of the entrance, four of the aura.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(s, "taketwo", { 0.6, 0.95, 1.7, 2.3, 2.8, 4.5, 5.2, 6.2 }):Destroy()
	P.come(s, "taketwo", { 0.45, 1.7, 2.2, 3.0 }, { set = "taketwo" }):Destroy()
	local hero = P.hero(s, { set = "taketwo", turn = math.pi })
	s:Camera(CFrame.lookAt(Vector3.new(0, 3.8, 11), Vector3.new(0, 2.6, 0)), 42)
	hero:Pose("stand")
	hero:Effect("aura/taketwo")
	local now = 0
	for _, t in { 1.5, 3.3, 5.1, 7.3 } do
		P.run(s, hero, t - now)
		now = t
		s:Shot(string.format("%.2f", t))
	end
end
