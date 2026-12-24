-- The page of the ways to move: every photo dances.
return function(s)
	local play =
		require(game:GetService("ReplicatedStorage").Systems.HeroStudio.Gallery)(s, { page = "motion" })
	play.wait(1.6)
	s:Shot("dance")
	s:Step(0.4)
	s:Shot("dance2")
end
