-- The first visit: three questions, then her.
return function(s)
	local play = require(game:GetService("ReplicatedStorage").Systems.HeroStudio.Gallery)(s, { first = true })
	play.wait(1.2)
	s:Shot("who are you")
	play.click("Pick_2", 1.2)
	play.wait(0.5)
	s:Shot("hair")
	play.click("Pick_3", 1.2)
	play.wait(0.5)
	s:Shot("colours")
	play.click("Pick_2", 1.6)
	s:Shot("that is me")
end
