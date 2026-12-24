-- The Painted Forest on one sheet: eight pictures of the awakening, four of the entrance, four of the aura.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(s, "nearlydone", { 0.9, 1.7, 2.45, 3.1, 3.5, 4.6, 5.15, 6.4 }):Destroy()
	P.come(s, "nearlydone", { 0.5, 0.95, 1.9, 2.9 }, { set = "nearlydone" }):Destroy()
	local hero = P.hero(s, { set = "nearlydone", turn = math.pi })
	s:Camera(CFrame.lookAt(Vector3.new(0, 3.8, 11), Vector3.new(0, 2.6, 0)), 42)
	hero:Pose("stand")
	hero:Effect("aura/nearlydone")
	local now = 0
	for _, t in { 1.4, 3.7, 6, 7.6 } do
		P.run(s, hero, t - now)
		now = t
		s:Shot(string.format("%.2f", t))
	end
end
