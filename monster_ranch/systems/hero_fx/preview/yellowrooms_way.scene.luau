-- This Way Out: the awakening in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"yellowrooms",
		{ 0.3, 0.85, 1.4, 1.72, 2.2, 2.62, 2.92, 3.14, 3.5, 3.8, 4.16, 4.6, 5.3, 6.05, 6.42, 6.84 }
	)
end
