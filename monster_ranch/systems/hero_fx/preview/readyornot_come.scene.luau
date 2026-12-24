-- Ready or Not: the entrance in twelve pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(
		s,
		"readyornot",
		{ 0.18, 0.42, 0.8, 1.05, 1.24, 1.55, 1.9, 2.24, 2.4, 2.62, 3.05, 3.55 },
		{ set = "readyornot" }
	)
end
