-- The trail map.
return function(s)
	require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview).trail(s, "map")
end
