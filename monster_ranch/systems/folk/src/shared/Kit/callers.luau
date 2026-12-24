--[[
	What the folk carry who come by at a ranch with a wish, and the cloud in which one sees it. Things for a hand hang from the origin.

	  folk/basket     a washing basket with a towel that looks out and three pegs on the rim
	  folk/case       a suitcase of two colours with a patch and a sticker
	  folk/thought    a flat cloud, 8 wide and 5.4 high, origin in its middle, front +z; two puffs lead down to whoever thinks it
]]
local TAU = math.pi * 2
local WOOL, TEAL, ROSE, SUN = 0xF2B35E, 0x5CC8E8, 0xFF8FB3, 0xFFD84D

local PALE = 0xF4F1E6 -- the thought

local kit = {}

local function dress(make: any, shape: any, unit: number, line: number): any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = 0.22 })
end

kit["folk/basket"] = function(make)
	local Shape = make.Shape
	local all = Shape.lathe({
		{ 0, -2.05 },
		{ 0.95, -2.0 },
		{ 1.3, -1.0 },
		{ 1.45, -0.95 },
		{ 1.42, -0.72 },
		{ 1.2, -0.75 },
		{ 0.9, -1.2 },
		{ 0, -1.25 },
	}, { sides = 14, smooth = 1, colour = WOOL })
	all:Split(function(_, y)
		return 0.13 - math.abs(y + 1.55)
	end, 0xD98A3D)
	all:Add(Shape.tube({
		{ -1.3, -0.85, 0 },
		{ -0.95, -0.1, 0 },
		{ 0, 0.18, 0 },
		{ 0.95, -0.1, 0 },
		{ 1.3, -0.85, 0 },
	}, 0.14, { sides = 6, smooth = 2, cap = "round", colour = 0xD98A3D }))
	-- The towel that would rather come along.
	all:Add(Shape.puff({
		{ -0.4, -0.75, 0.1, 0.55 },
		{ 0.35, -0.7, -0.15, 0.6 },
		{ 0.1, -0.55, 0.45, 0.42 },
		{ 0.55, -1.0, 1.0, 0.34 },
	}, { detail = 2 }):Paint(TEAL))
	for index = 0, 2 do
		local a = index / 3 * TAU + 0.5
		all:Add(
			Shape.box(Vector3.new(0.2, 0.66, 0.24), { round = 0.07, steps = 1, colour = ROSE })
				:Turn(0, math.deg(a), 0),
			math.sin(a) * 1.4,
			-0.72,
			math.cos(a) * 1.4
		)
	end
	return dress(make, all, 2, 0.07)
end

kit["folk/case"] = function(make)
	local Shape = make.Shape
	local all = Shape.box(
		Vector3.new(0.95, 1.7, 2.3),
		{ round = 0.28, steps = 2, cells = 2, bulge = 0.08, colour = 0xC9693F }
	):Move(0, -1.25, 0)
	all:Split(function(_, _, z)
		return 0.17 - math.abs(math.abs(z) - 0.62)
	end, 0x8A4630)
	all:Add(Shape.tube({
		{ 0, -0.42, -0.42 },
		{ 0, -0.02, -0.3 },
		{ 0, -0.02, 0.3 },
		{ 0, -0.42, 0.42 },
	}, 0.13, { sides = 6, smooth = 2, cap = "round", colour = 0x8A4630 }))
	for side = -1, 1, 2 do
		all:Add(
			Shape.slab(Shape.Outline.star(5, 0.36, 0.18), 0.1, { colour = SUN }):Turn(0, 90 * side, 0),
			0.52 * side,
			-1.0,
			0.05
		)
		all:Add(
			Shape.slab(Shape.Outline.heart(0.32), 0.1, { colour = ROSE }):Turn(0, 90 * side, 0),
			0.52 * side,
			-1.62,
			-0.12
		)
	end
	return dress(make, all, 2, 0.07)
end

kit["folk/thought"] = function(make)
	local Shape = make.Shape
	local cloud = Shape.puff({
		{ -2.5, -0.3, 0, 1.55 },
		{ -1.2, 0.95, 0, 1.6 },
		{ 0.6, 1.15, 0, 1.55 },
		{ 2.3, 0.4, 0, 1.6 },
		{ 1.7, -1.0, 0, 1.5 },
		{ -0.2, -1.2, 0, 1.45 },
		{ -1.8, -1.2, 0, 1.3 },
		{ 0, 0, 0, 1.9 },
	}, { detail = 3 }):Scale(1, 1, 0.2)
	cloud:Add(Shape.ball(Vector3.new(1.1, 0.95, 0.3), 2), -0.9, -3.3, 0)
	cloud:Add(Shape.ball(Vector3.new(0.62, 0.55, 0.22), 2), -0.45, -4.15, 0)
	cloud:Paint(PALE)
	-- It is drawn, not lit: with the sun behind it a cloud of cloth was grey, and one could hardly read it.
	local list = make.Craft.toon(cloud, { unit = 3, line = 0.1, strokes = 0, shine = false, shade = 0.08 })
	for _, one in list do
		one.material, one.light = "Neon", true
	end
	return list
end

return kit
