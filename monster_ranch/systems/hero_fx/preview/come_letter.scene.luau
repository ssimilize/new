-- The entrance letter.
return function(s)
	require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview).come(
		s,
		"letter",
		{ 0.3, 0.65, 0.98, 1.25, 1.44, 1.72, 2.15, 2.75 }
	)
end
