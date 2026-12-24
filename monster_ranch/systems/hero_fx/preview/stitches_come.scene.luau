-- Needs a Hug: the entrance in twelve pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(
		s,
		"stitches",
		{ 0.4, 0.7, 0.95, 1.15, 1.45, 1.8, 2.2, 2.34, 2.44, 2.6, 2.95, 3.4 },
		{ set = "stitches" }
	)
end
