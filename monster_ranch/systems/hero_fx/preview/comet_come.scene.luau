-- Page One: the entrance in twelve pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(
		s,
		"comet",
		{ 0.3, 0.62, 0.84, 0.98, 1.14, 1.4, 1.7, 1.96, 2.14, 2.42, 2.8, 3.3 },
		{ set = "comet" }
	)
end
