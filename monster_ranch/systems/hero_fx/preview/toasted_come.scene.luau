-- Golden Brown: the entrance in twelve pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(
		s,
		"toasted",
		{ 0.3, 0.6, 0.9, 1.15, 1.35, 1.6, 1.95, 2.2, 2.45, 2.7, 3.0, 3.3 },
		{ set = "toasted" }
	)
end
