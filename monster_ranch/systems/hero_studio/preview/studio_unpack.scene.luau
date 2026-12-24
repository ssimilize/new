-- A parcel is opened: it drops, jumps, Gulp swallows it, and there it is.
return function(s)
	local play = require(game:GetService("ReplicatedStorage").Systems.HeroStudio.Gallery)(
		s,
		{ unpack = "wings/starfeather" }
	)
	s:Step(0.5)
	s:Shot("it drops")
	s:Step(1.55)
	s:Shot("Gulp cannot wait")
	s:Step(0.75)
	s:Shot("out again")
	s:Step(1)
	s:Shot("its moment")
	play.wait(1.5)
	s:Shot("keep it?")
end
