--[[
	One song a world, by its id. How to write one: the header of Music.luau.

	The keys are one long lift. Every floor goes up from the last note at home to the next one, and the way from the ranch
	to the Moon is exactly two octaves: C  D  E minor  A  C minor  F  G  B  C. The last step is the leading note that
	comes home.

	A dream (content/Dreams) has its own song under its own id; without one it plays the song its row names. It is flown on
	the second or third floor, so its key lies between the first and the fourth: 3 to 6.
]]
local Songs = {}
for _, module in script:GetChildren() do
	Songs[module.Name] = require(module)
end
return Songs
