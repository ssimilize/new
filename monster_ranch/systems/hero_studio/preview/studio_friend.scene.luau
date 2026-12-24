-- Companions: the line of them, one that comes to her (she looks up and holds out a hand), another, and a finger on it.
return function(s)
	local play =
		require(game:GetService("ReplicatedStorage").Systems.HeroStudio.Gallery)(s, { page = "back" })
	s:Step(0.8)
	play.slot("friend", 0.4)
	play.wait(5)
	play.click("Piece_friend_cloudcat", 1.2)
	s:Shot("hello")
	play.wait(3)
	play.click("Piece_friend_mailsnail", 4.5)
	s:Shot("another")
end
