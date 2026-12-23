-- Giant for a Moment: the awakening of the small monster in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"tinyterror",
		{ 0.2, 0.75, 1.05, 1.36, 1.55, 1.7, 2.0, 2.3, 2.65, 3.05, 3.55, 4.1, 4.45, 5.2, 5.85, 6.55 }
	)
end
