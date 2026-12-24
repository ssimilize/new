-- You Dropped This: the awakening in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"crosswind",
		{ 0.3, 0.72, 1.0, 1.32, 1.75, 2.05, 2.36, 2.9, 3.2, 3.42, 3.68, 3.95, 4.4, 5.3, 6.2, 7.0 }
	)
end
