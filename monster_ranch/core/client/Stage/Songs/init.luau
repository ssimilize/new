-- One song a world, by its id. How to write one: the header of Music.luau.
local Songs = {}
for _, module in script:GetChildren() do
	Songs[module.Name] = require(module)
end
return Songs
