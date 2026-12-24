-- This Way Out: the entrance in twelve pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(
		s,
		"yellowrooms",
		{ 0.3, 0.7, 1.04, 1.24, 1.5, 1.8, 2.04, 2.22, 2.38, 2.6, 2.9, 3.2 },
		{ set = "yellowrooms" }
	)
end
