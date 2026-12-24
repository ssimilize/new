-- The open world: the wardrobe sewn of the cloth of the land. Tops, a borrowed one, paint, sets, hangers.
return function(s)
	local play = require(game:GetService("ReplicatedStorage").Systems.HeroStudio.Gallery)(
		s,
		{ page = "outfit", wild = true }
	)
	play.wait(1.6)
	s:Shot("outfit")
	play.own.State:Put("top/stormstar")
	s:Step(1.6)
	play.wait(0.4)
	s:Shot("borrowed")
	play.click("Paint", 0.6)
	s:Shot("paint")
	play.click("Page_sets", 0.8)
	play.wait(0.8)
	s:Shot("sets")
end
