-- The open world, the first evening: four questions, then her.
return function(s)
	local play = require(game:GetService("ReplicatedStorage").Systems.HeroStudio.Gallery)(
		s,
		{ first = true, wild = true }
	)
	play.wait(1.2)
	s:Shot("who are you")
	if s.size.X > 600 then
		return -- on a tablet the other questions stand in the same places, and a full PC needs minutes for each
	end
	play.click("Pick_2", 1.2)
	play.wait(0.5)
	s:Shot("hair")
	play.click("Pick_3", 1.2)
	play.wait(0.5)
	s:Shot("clothes")
	play.click("Pick_2", 1.2)
	play.wait(0.5)
	s:Shot("colours")
	play.click("Pick_1", 1.6)
	s:Shot("that is me")
end
