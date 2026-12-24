--[[
	Powers, the things: the leaf that every wind of an Updraft carries. White, so that Kit:Put(..., { colour }) gives it its green.
	Its origin is its middle; it is 3.4 studs long, bent a little and has a rib, so it reads as a leaf from any side.
]]

local recipes: { [string]: any } = {}

recipes["toon/gust_leaf"] = function(make)
	local Shape = make.Shape
	local blade =
		Shape.slab(Shape.Outline.leaf(3.4, 1.9, 8), 0.16, { puff = 0.3, rings = 1, colour = 0xFFFFFF })
			:Move(0, -1.7, 0)
	local rib = Shape.tube(
		{ { 0, -2.3, 0 }, { 0, -1.2, 0 }, { 0, 1.3, 0 } },
		0.15,
		{ sides = 5, colour = 0xD5DDE0 }
	)
	blade:Add(rib):Bend(26, 90)
	return make.Craft.toon(blade, { unit = 2, strokes = 0, shine = false, seed = 5 })
end

return recipes
