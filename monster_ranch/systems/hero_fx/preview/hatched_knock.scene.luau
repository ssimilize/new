-- Knock Knock: the awakening in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"hatched",
		{ 0.2, 0.7, 1.0, 1.65, 2.0, 2.6, 2.93, 3.2, 3.45, 3.8, 4.6, 5.3, 5.75, 6.2, 6.6, 7.2 }
	)
end
