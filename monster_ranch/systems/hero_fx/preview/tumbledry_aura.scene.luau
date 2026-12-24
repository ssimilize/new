-- Tumble Dry Low: the aura.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "tumbledry" })
	hero:Effect("aura/tumbledry")
	hero:Pose("stand")
	local function look(from, at, lens)
		s:Camera(CFrame.lookAt(from, at), lens or 40)
	end
	look(Vector3.new(0, 4.4, -16), Vector3.new(0, 3.9, 0), 38)
	local clock = 0
	for _, time in { 1.85, 2.6, 4.4 } do
		P.run(s, hero, time - clock)
		clock = time
		s:Shot(string.format("%.1f", time))
	end
end
