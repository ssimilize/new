-- A whole set tried on.
return function(s)
	local play =
		require(game:GetService("ReplicatedStorage").Systems.HeroStudio.Gallery)(s, { page = "sets" })
	s:Step(0.8)
	play.click("Set_stormstar", 1)
	play.wait(1.2)
	s:Shot("sets")
end
