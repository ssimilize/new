-- The studio as it opens: tops on the line.
return function(s)
	local play =
		require(game:GetService("ReplicatedStorage").Systems.HeroStudio.Gallery)(s, { page = "outfit" })
	play.wait(1.6)
	s:Shot("outfit")
end
