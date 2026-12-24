-- By Hand: the entrance in twelve pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(
		s,
		"byhand",
		{ 0.14, 0.3, 0.8, 1.05, 1.3, 1.65, 1.78, 2.06, 2.4, 2.7, 3.05, 3.45 },
		{ set = "byhand" }
	)
end
