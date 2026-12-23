-- All Systems Purr: the awakening of the robot in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"cometunit",
		{ 0.2, 0.38, 0.72, 0.95, 1.45, 1.8, 2.15, 2.72, 3.05, 3.5, 3.85, 4.05, 4.5, 5.2, 5.95, 6.6 }
	)
end
