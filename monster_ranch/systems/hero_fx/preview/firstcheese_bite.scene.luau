-- One Small Bite: the awakening in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"firstcheese",
		{ 0.3, 0.62, 0.95, 1.36, 2.0, 2.35, 2.65, 2.95, 3.34, 3.75, 4.14, 4.5, 5.2, 6.1, 6.6, 7.0 }
	)
end
