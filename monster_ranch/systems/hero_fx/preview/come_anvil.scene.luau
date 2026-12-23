-- The entrance anvil.
return function(s)
	require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview).come(
		s,
		"anvil",
		{ 0.3, 0.55, 0.8, 0.98, 1.2, 1.55, 1.95, 2.6 }
	)
end
