-- Page One: the awakening in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"comet",
		{ 0.34, 0.8, 1.16, 1.56, 2.12, 2.5, 2.84, 3.24, 3.6, 3.86, 4.16, 4.6, 5.3, 6.02, 6.44, 6.94 }
	)
end
