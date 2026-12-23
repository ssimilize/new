-- Make a Wish: the awakening of Candlelight in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"surge",
		{ 0.33, 0.8, 1.3, 1.95, 2.4, 3.1, 3.7, 4.2, 4.45, 4.7, 5.3, 5.7, 6.0, 6.7, 7.33, 7.55 }
	)
end
