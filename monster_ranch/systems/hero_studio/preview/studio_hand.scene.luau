-- Things for her right hand: the line of them, one picked up (she looks at it, twirls, holds it high), another in its place.
return function(s)
	local play =
		require(game:GetService("ReplicatedStorage").Systems.HeroStudio.Gallery)(s, { page = "outfit" })
	s:Step(0.8)
	play.slot("hand", 0.4)
	play.wait(5)
	play.click("Piece_hand_balloon", 1.1)
	s:Shot("looks at it")
	play.wait(0.9)
	s:Shot("up")
	play.wait(2.5)
	play.click("Piece_hand_bubblewand", 5)
	s:Shot("another")
end
