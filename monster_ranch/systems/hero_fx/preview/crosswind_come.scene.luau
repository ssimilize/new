-- You Dropped This: the entrance in twelve pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(
		s,
		"crosswind",
		{ 0.3, 0.7, 0.95, 1.2, 1.5, 1.7, 1.95, 2.15, 2.35, 2.55, 2.9, 3.3 },
		{ set = "crosswind" }
	)
end
