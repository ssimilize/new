-- The trail lights.
return function(s)
	require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview).trail(s, "lights")
end
