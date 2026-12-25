--[[
	The cloud a visitor thinks in.

	  village/thought    a flat cloud, 8 wide and 5.4 high, origin in its middle, front +z; two drops lead down to whoever thinks it

	Its edge is drawn like with a pencil around a handful of circles, not cut out of lumps: seen from near a lump has corners.
]]
local PALE, FOLD = 0xF7F4EA, 0xD5E2F6 -- paper, and the lower rim behind it
local TAU = math.pi * 2

local CLOUD = {
	{ -2.55, -0.25, 1.42 },
	{ -1.25, 0.95, 1.55 },
	{ 0.75, 1.15, 1.6 },
	{ 2.45, 0.2, 1.45 },
	{ 1.65, -1.2, 1.3 },
	{ -0.1, -1.35, 1.3 },
	{ -1.7, -1.3, 1.25 },
	{ 0, 0, 1.9 },
}

local kit = {}

-- How far the edge of these circles is from their middle in this direction.
local function reach(circles: any, x: number, y: number): number
	local far = 0
	for _, one in circles do
		local along = one[1] * x + one[2] * y
		local rest = one[3] ^ 2 - (one[1] ^ 2 + one[2] ^ 2 - along ^ 2)
		if rest > 0 then
			far = math.max(far, along + math.sqrt(rest))
		end
	end
	return far
end

-- A plate with that edge: a front, a back and the narrow side between them.
local function plate(shape: any, circles: any, many: number, at: { number }, thick: number, colour: number)
	local owner = shape:Part("ball")
	local x, y, z = at[1], at[2], at[3]
	local front, back = shape:Vertex(x, y, z + thick / 2), shape:Vertex(x, y, z - thick / 2)
	local near, far = {}, {}
	for index = 1, many do
		local a = index / many * TAU
		local r = reach(circles, math.cos(a), math.sin(a))
		near[index] = shape:Vertex(x + math.cos(a) * r, y + math.sin(a) * r, z + thick / 2)
		far[index] = shape:Vertex(x + math.cos(a) * r, y + math.sin(a) * r, z - thick / 2)
	end
	for index = 1, many do
		local after = index % many + 1
		shape:Triangle(front, near[index], near[after], colour, 0, owner)
		shape:Triangle(back, far[after], far[index], colour, 0, owner)
		shape:Quad(near[index], far[index], far[after], near[after], colour, 0, owner)
	end
end

kit["village/thought"] = function(make)
	local shape = make.Shape.new()
	plate(shape, CLOUD, 96, { 0, 0, 0 }, 0.24, PALE)
	plate(shape, CLOUD, 96, { 0.08, -0.24, -0.16 }, 0.14, FOLD)
	plate(shape, { { 0, 0, 0.66 } }, 28, { -0.95, -3.35, 0 }, 0.2, PALE)
	plate(shape, { { 0, 0, 0.36 } }, 20, { -0.45, -4.25, 0 }, 0.2, PALE)
	-- It is drawn, not lit: with the sun behind it a cloud of cloth was grey, and one could hardly read it.
	local list = make.Craft.toon(shape, { unit = 3, line = 0.1, strokes = 0, shine = false, shade = 0 })
	for _, one in list do
		one.material, one.light = "Neon", true
	end
	return list
end

return kit
