-- Needs a Hug: the awakening in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"stitches",
		{ 0.34, 0.76, 1.3, 1.7, 2.3, 2.66, 2.9, 3.2, 3.42, 3.84, 4.2, 4.6, 5.3, 6.12, 6.4, 6.84 }
	)
end
