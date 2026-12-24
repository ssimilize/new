-- Who Else: the awakening in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"gemqueen",
		{ 0.3, 0.72, 0.95, 1.12, 1.5, 1.85, 2.25, 2.7, 3.05, 3.36, 3.85, 4.25, 4.7, 5.6, 6.2, 6.85 }
	)
end
