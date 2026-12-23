-- The King Wakes: the awakening of the King of Shadows in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"shadowking",
		{ 0.3, 0.55, 0.9, 1.6, 1.85, 2.15, 2.6, 2.95, 3.4, 3.62, 4.15, 4.5, 5.2, 6.25, 6.9, 7.45 }
	)
end
