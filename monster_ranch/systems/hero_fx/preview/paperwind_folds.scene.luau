-- Thousand Folds: the awakening of the Paper Wind in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"paperwind",
		{ 0.2, 0.55, 0.9, 1.2, 1.5, 1.9, 2.35, 2.8, 3.3, 3.9, 4.2, 5.0, 5.75, 6.4, 6.9, 7.2 }
	)
end
