-- The entrance saucer.
return function(s)
	require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview).come(
		s,
		"saucer",
		{ 0.3, 0.85, 1.2, 1.4, 1.75, 2.3, 2.75, 3.2 }
	)
end
