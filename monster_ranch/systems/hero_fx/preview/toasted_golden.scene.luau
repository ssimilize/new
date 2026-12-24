-- Golden Brown: the awakening in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"toasted",
		{ 0.27, 0.42, 0.75, 1.02, 1.25, 1.7, 2.2, 2.75, 3.2, 3.7, 4.14, 4.5, 5.2, 6.05, 6.4, 6.85 }
	)
end
