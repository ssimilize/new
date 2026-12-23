-- A trail by night: the ghosts, the palest of them.
return function(s)
	require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview).trail(
		s,
		"ghosts",
		{ world = "night" }
	)
end
