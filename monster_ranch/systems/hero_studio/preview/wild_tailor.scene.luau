-- The open world: a fitting with the tailor of Toon Meadows.
return function(s)
	local play = require(game:GetService("ReplicatedStorage").Systems.HeroStudio.Gallery)(
		s,
		{ tailor = "toon", wild = true }
	)
	play.wait(1.6)
	s:Shot("line")
	play.click("Piece_hair_runnyink", 1.6)
	s:Shot("pinned on")
end
