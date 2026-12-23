-- Moon on a String: the awakening of the moon witch in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"moonwitch",
		{ 0.3, 0.75, 1.3, 1.65, 1.95, 2.35, 2.85, 3.2, 3.36, 3.7, 4.1, 4.6, 5.4, 6.1, 6.6, 6.82 }
	)
end
