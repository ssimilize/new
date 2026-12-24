-- The footsteps doors: four pictures from behind her, four from the side.
return function(s)
	require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview).steps(s, "doors")
end
