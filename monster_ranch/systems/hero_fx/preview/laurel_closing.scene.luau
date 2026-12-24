-- After Closing Time: the awakening in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"laurel",
		{ 0.31, 0.76, 1.36, 1.62, 2.1, 2.5, 2.86, 3.3, 3.66, 3.86, 4.2, 4.6, 5.3, 5.94, 6.34, 6.9 }
	)
end
