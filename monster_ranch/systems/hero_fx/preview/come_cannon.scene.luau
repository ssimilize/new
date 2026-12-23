-- The entrance cannon.
return function(s)
	require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview).come(
		s,
		"cannon",
		{ 0.35, 0.8, 1.15, 1.4, 1.9, 2.08, 2.35, 3.05 },
		{ wide = 56 }
	)
end
