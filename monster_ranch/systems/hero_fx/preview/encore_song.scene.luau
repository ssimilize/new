-- One More Song: the awakening of the pop star in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"encore",
		{ 0.15, 0.62, 0.95, 1.3, 1.8, 2.3, 2.72, 2.95, 3.1, 3.4, 4.1, 4.75, 5.3, 5.8, 6.55, 7.55 }
	)
end
