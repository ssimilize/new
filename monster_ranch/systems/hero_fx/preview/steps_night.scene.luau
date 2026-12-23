-- Footsteps by night: the piano, white and dark.
return function(s)
	require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview).steps(
		s,
		"piano",
		{ world = "night" }
	)
end
