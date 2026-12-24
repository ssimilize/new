-- One Small Bite: the entrance in twelve pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(
		s,
		"firstcheese",
		{ 0.2, 0.5, 0.8, 1.05, 1.25, 1.45, 1.75, 2.1, 2.4, 2.75, 2.95, 3.3 },
		{ set = "firstcheese" }
	)
end
