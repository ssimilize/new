-- Some Assembly Required: the entrance of the robot.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.hero(s, { set = "cometunit" })
	P.run(s, hero, 0.1)
	hero:Effect("entrance/cometunit")
	s:Camera(CFrame.lookAt(Vector3.new(-2.5, 4.2, -14), Vector3.new(0, 3.5, 0)), 44)
	for _, t in { 0.25, 0.7, 1.0, 1.25, 1.55, 1.9, 2.3, 2.85 } do
		P.run(s, hero, t - (P.clock or 0))
		P.clock = t
		s:Shot(string.format("%.2f", t))
	end
end
