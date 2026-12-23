-- What a slow phone sees before the pictures are drawn: a head in the shade on every card, never an empty tile.
return function(s)
	local play = require(game:GetService("ReplicatedStorage").Systems.HeroStudio.Gallery)(
		s,
		{ first = true, slow = true }
	)
	s:Step(1.2)
	s:Shot("first visit, nothing drawn yet")
	play.c.kernel.Router:Close("HeroStudio.First")
	s:Step(1.2)
	play.own:Open("hair")
	s:Step(1.2)
	s:Shot("hair, nothing drawn yet")
	play.draw()
	play.wait(1)
	s:Shot("drawn")
end
