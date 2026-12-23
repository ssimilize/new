-- The egg of Toon Meadows: fat ink, bold patches, a curled sprout on its head.
local Clouds = require(script.Parent.Parent.Clouds)
local Home = require(script.Parent.Parent.Home)
local Marks = require(script.Parent.Parent.Marks)
local Shell = require(script.Parent.Parent.Shell)

local kit = Shell.halves("toon", { inside = 0xFFE9B8, edge = 0xFFFDF5 }, function(make)
	local Shape, c = make.Shape, make.colours
	local egg = Shell.body(Shape, { sides = 14, colour = 0xFFF9E8 })
	-- Patches with a clean edge, as if cut out of coloured paper.
	local spots = {
		{ 0.75, 0.5, 1.2, 0.72, c.accent },
		{ -1.05, -0.4, 1.05, 0.62, c.second },
		{ 0.35, -1.2, 1.2, 0.5, c.base },
		{ -0.4, 1.45, 0.8, 0.46, c.base },
		{ 1.3, -0.6, -0.5, 0.7, c.second },
		{ -1.1, 0.7, -0.6, 0.6, c.accent },
		{ 0.3, 0.1, -1.5, 0.72, c.base },
		{ -0.6, -1.2, -1.1, 0.56, c.accent },
	}
	for _, spot in spots do
		egg:Split(function(x, y, z)
			local dx, dy, dz = x - spot[1], y - spot[2], z - spot[3]
			return spot[4] - math.sqrt(dx * dx + dy * dy + dz * dz)
		end, spot[5])
	end
	local pieces = make.Craft.toon(egg, { unit = 3.6, line = 0.1, strokes = 0, seed = 2 })
	local sprout = Shape.tube(
		{ { 0, 1.85, 0 }, { 0.03, 2.2, 0 }, { 0.12, 2.5, 0.02 } },
		0.1,
		{ sides = 4, smooth = 2, colour = c.base }
	)
	for _, side in { -1, 1 } do
		sprout:Add(
			Shape.slab(Shape.Outline.leaf(1.15, 0.85, 3), 0.16, { colour = c.base })
				:Turn(-14, 0, if side > 0 then -52 else 60),
			0.1,
			if side > 0 then 2.42 else 2.3,
			0.04
		)
	end
	return make.Craft.pieces(
		pieces,
		make.Craft.toon(sprout:Minor(), { unit = 2, line = 0.09, strokes = 0, shine = false })
	)
end)

-- What lies on every shell, whatever its world: cracks, light and the pattern of the weather.
for name, recipe in Clouds do
	kit["toon/cloud_" .. name] = recipe
end
for name, recipe in Marks do
	kit["toon/egg_" .. name] = recipe
end
for name, recipe in Home.Recipes do
	kit[name] = recipe
end

return kit
