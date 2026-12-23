-- Another head of hair, on loan, and the words of Gulp.
return function(s)
	local play =
		require(game:GetService("ReplicatedStorage").Systems.HeroStudio.Gallery)(s, { page = "hair" })
	s:Step(0.8)
	play.click("Piece_hair_starfall", 1)
	play.wait(0.6)
	s:Shot("hair")
end
