-- One Cut: the awakening of the lantern moth in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"lanternmoth",
		{ 0.27, 0.8, 1.4, 1.9, 2.22, 2.6, 3.2, 3.55, 3.75, 4.15, 4.5, 5.3, 5.95, 6.2, 6.85, 7.4 }
	)
end
