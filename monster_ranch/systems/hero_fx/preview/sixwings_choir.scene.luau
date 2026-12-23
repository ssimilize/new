-- Choir Practice: the awakening of the angel in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"sixwings",
		{ 0.2, 0.34, 0.75, 1.15, 1.42, 1.75, 2.3, 2.75, 3.08, 3.35, 3.68, 4.0, 4.5, 5.2, 6.25, 6.75 }
	)
end
