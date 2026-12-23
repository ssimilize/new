-- Raid: the awakening of the streaming cat in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"streamcat",
		{ 0.16, 0.34, 0.75, 1.4, 1.95, 2.2, 2.5, 3.1, 3.7, 4.0, 4.4, 5.2, 5.85, 6.25, 6.6, 6.88 }
	)
end
