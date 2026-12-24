-- Wound Up: the awakening in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"windup",
		{ 0.34, 0.8, 1.08, 1.4, 1.9, 2.4, 2.8, 3.05, 3.3, 3.7, 4.12, 4.45, 5.0, 5.7, 6.2, 6.75 }
	)
end
