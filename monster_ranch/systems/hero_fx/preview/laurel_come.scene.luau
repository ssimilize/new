-- After Closing Time: the entrance in twelve pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(
		s,
		"laurel",
		{ 0.24, 0.5, 0.76, 1.0, 1.22, 1.42, 1.7, 2.12, 2.32, 2.5, 2.8, 3.3 },
		{ set = "laurel" }
	)
end
