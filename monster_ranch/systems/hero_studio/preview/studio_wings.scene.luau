-- Wings on loan, seen from behind.
return function(s)
	local play =
		require(game:GetService("ReplicatedStorage").Systems.HeroStudio.Gallery)(s, { page = "back" })
	s:Step(0.8)
	play.click("Piece_wings_starfeather", 1.6)
	play.wait(0.5)
	s:Shot("wings")
end
