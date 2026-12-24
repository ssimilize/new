-- First Steps: the entrance of the hatchling.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(
		s,
		"hatched",
		{ 0.15, 0.4, 0.6, 0.9, 1.25, 1.42, 1.7, 1.95, 2.12, 2.28, 2.5, 3.0 },
		{ set = "hatched" }
	)
end
