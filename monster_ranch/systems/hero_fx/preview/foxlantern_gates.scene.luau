-- Road of Gates: the awakening of the fox in sixteen pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(
		s,
		"foxlantern",
		{ 0.12, 0.35, 0.85, 1.3, 1.95, 2.3, 2.95, 3.3, 3.68, 4.05, 4.35, 5.1, 5.9, 6.45, 6.92, 7.35 }
	)
end
