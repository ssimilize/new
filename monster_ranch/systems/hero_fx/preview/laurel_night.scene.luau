-- After Closing Time: night.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "laurel", world = "night", turn = math.pi })
	s:Camera(CFrame.lookAt(Vector3.new(0, 3.8, 11), Vector3.new(0, 2.6, 0)), 42)
	hero:Pose("stand")
	hero:Effect("aura/laurel")
	P.run(s, hero, 1.5)
	s:Shot("aura")
	hero:Destroy()
	P.awaken(s, "laurel", { 1 }, { as = "far", world = "night" })
end
