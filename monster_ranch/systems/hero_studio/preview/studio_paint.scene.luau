-- Pots of paint.
return function(s)
	local play =
		require(game:GetService("ReplicatedStorage").Systems.HeroStudio.Gallery)(s, { page = "outfit" })
	s:Step(0.8)
	play.click("Paint", 0.4)
	play.click("Palette_7", 1.2)
	play.wait(0.5)
	s:Shot("paint")
end
