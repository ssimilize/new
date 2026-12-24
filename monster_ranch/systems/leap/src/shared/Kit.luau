--[[
	Leap, the things: the star that hangs on the way. White, so that Kit:Put(..., { colour }) gives it its colour: gold is Big's alone.
	Its origin is its middle; it is 2.6 studs wide.
]]

local recipes: { [string]: any } = {}

recipes["toon/leap_star"] = function(make)
	local Shape = make.Shape
	local star =
		Shape.slab(Shape.Outline.star(5, 1.3, 0.72, 0.5), 0.45, { puff = 0.5, rings = 2, colour = 0xFFFFFF })
	return make.Craft.toon(star, { unit = 2, strokes = 0, shine = false, seed = 7 })
end

return recipes
