-- The Other Sock: the awakening of the dragon in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"dragonlord",
		{ 0.18, 0.36, 0.85, 1.35, 1.65, 1.95, 2.4, 2.85, 3.2, 3.7, 4.05, 4.35, 5.1, 6.0, 6.6, 7.35 }
	)
end
