-- Who Else: the entrance in twelve pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(
		s,
		"gemqueen",
		{ 0.2, 0.5, 0.75, 1.1, 1.3, 1.7, 1.9, 2.05, 2.25, 2.5, 2.75, 3.2 },
		{ set = "gemqueen" }
	)
end
