-- Wound Up: the entrance in twelve pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(
		s,
		"windup",
		{ 0.25, 0.44, 0.75, 0.95, 1.3, 1.6, 1.9, 2.1, 2.4, 2.72, 2.95, 3.35 },
		{ set = "windup" }
	)
end
