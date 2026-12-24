--[[
	The egg that two friends lay, before a land has changed it, and what one needs to carry it. All eggs share the shape of
	systems/eggs (Shell): 4 studs tall, middle = pivot, face to +z. So cracks, coats and the shells of the nine lands fit on it.

		nest/egg      cream, with freckles
		nest/marks    a paw print and dots; painted in the colour of the family when it is placed
		nest/hole     somebody has pecked a hole and looks out: white of the eye. Its pivot is the skin, front +z
		nest/pupil    ... and what it looks with
		nest/sling    a knitted cloth around the lower half
		nest/cap      a knitted cap with a bobble, in the measure of the egg; its brim is at y 1
		nest/straps   its two bands over the shoulders, in the measure of the hero, from her waist joint
		nest/boot     one of two, for an egg that walks by itself; pivot = where the leg comes out of the shell
		nest/skirt    woven grass under toon/cradle, same pivot
		nest/print    a paw, flat on the ground, to be lit
]]

local replicated = game:GetService("ReplicatedStorage")
local Paws = require(replicated.Systems.Eggs.Paws)
local Shell = require(replicated.Systems.Eggs.Shell)

type Any = any

local kit: { [string]: Any } = {}
local TAU = 2 * math.pi

-- Turns a thing that looks to +z until it lies on the shell at this angle and height, and lays it there.
local function onto(into: Any, shape: Any, angle: number, y: number, lift: number)
	local r, out, up = Shell.at(y)
	shape:Turn(-math.deg(math.asin(up)), 90 - math.deg(angle), 0)
	into:Add(shape, math.cos(angle) * (r + out * lift), y + up * lift, math.sin(angle) * (r + out * lift))
end

kit["nest/egg"] = function(make: Any)
	local Shape = make.Shape
	local egg = Shell.body(Shape, { sides = 16, colour = 0xFFF6E2 })
	-- Warm at the foot, as if a light were in it.
	egg:Split(function(x, y, z)
		return -1.05 + 0.13 * math.sin(math.atan2(z, x) * 5) - y
	end, 0xFFE3C4)
	-- Freckles: no ink around them, and none in a row.
	local freckles = Shape.new()
	for index = 1, 22 do
		local a = index * 2.4
		local y = -1 + 2.5 * ((index * index * 0.29) % 1)
		local wide = 0.11 + 0.08 * ((index * 0.37) % 1)
		onto(freckles, Shape.ball(Vector3.new(wide, wide * 1.15, 0.05), 1):Paint(0xEBC5A2), a, y, 0.012)
	end
	return make.Craft.pieces(
		make.Craft.toon(egg, { unit = 3.6, line = 0.1, strokes = 0, seed = 4 }),
		{ make.Craft.piece(freckles:Calm(0.7), "SmoothPlastic") }
	)
end

kit["nest/marks"] = function(make: Any)
	local Shape = make.Shape
	local marks = Shape.new()
	local WHITE = 0xFFFFFF
	-- A paw print on the side of whoever walks behind, and one on the other.
	for _, at in { { 0.25, -0.35, 0.82 }, { 1.25, 0.72, 0.62 }, { 0.72, -0.2, 0.7 } } do
		local paw = Shape.new()
		paw:Add(Shape.ball(Vector3.new(0.86, 0.66, 0.1), 3):Paint(WHITE), 0, -0.12, 0)
		for toe, x in { -0.42, -0.15, 0.15, 0.42 } do
			local high = if toe == 1 or toe == 4 then 0.26 else 0.46
			paw:Add(Shape.ball(Vector3.new(0.25, 0.32, 0.09), 2):Paint(WHITE), x, high, 0)
		end
		onto(marks, paw:Scale(at[3]), at[1] * TAU, at[2], 0.03)
	end
	for index, at in
		{ { 0.02, 0.7 }, { 0.47, 0.75 }, { 0.5, -1 }, { 0.96, -0.55 }, { 0.42, 1.35 }, { 0.12, 1.4 } }
	do
		local wide = 0.26 + 0.1 * (index % 3)
		onto(marks, Shape.ball(Vector3.new(wide, wide, 0.08), 2):Paint(WHITE), at[1] * TAU, at[2], 0.02)
	end
	return { make.Craft.piece(marks:Calm(0.7), "SmoothPlastic") }
end

kit["nest/hole"] = function(make: Any)
	local Shape = make.Shape
	local hole = {}
	for index = 0, 10 do
		local a = index / 11 * TAU
		local r = if index % 2 == 0 then 0.6 else 0.47
		hole[index + 1] = { math.cos(a) * r, math.sin(a) * r }
	end
	local eye = Shape.slab(hole, 0.1, { colour = 0x2A1830 })
	eye:Add(Shape.ball(Vector3.new(0.78, 0.84, 0.2), 2):Paint(0xFFFFFF), 0, 0, 0.03)
	return { make.Craft.piece(eye:Calm(0.8), "SmoothPlastic") }
end

kit["nest/pupil"] = function(make: Any)
	local Shape = make.Shape
	local eye = Shape.ball(Vector3.new(0.5, 0.58, 0.12), 2):Paint(0x2A1036)
	eye:Add(Shape.ball(Vector3.new(0.18, 0.2, 0.08), 1):Paint(0xFFFFFF), 0.1, 0.13, 0.05)
	eye:Add(Shape.ball(Vector3.new(0.09, 0.1, 0.06), 1):Paint(0xFFFFFF), -0.1, -0.13, 0.05)
	return { make.Craft.piece(eye:Calm(0.8), "SmoothPlastic") }
end

kit["nest/cap"] = function(make: Any)
	local Shape = make.Shape
	local cloth = Shape.new()
	local rows, first, last = 6, 1, 1.94
	for row = 1, rows do
		local y = first + (last - first) * (row - 1) / (rows - 1)
		local r, points = Shell.at(y), {}
		for index = 1, 16 do
			local a = index / 16 * TAU
			local knit = 0.02 * (if (index + row) % 2 == 0 then 1 else -1)
			local out = math.max(0.12, r) + 0.1 + knit
			points[index] = { math.cos(a) * out, y + 0.05, math.sin(a) * out }
		end
		cloth:Add(Shape.tube(points, if row == 1 then 0.25 else 0.19, {
			closed = true,
			sides = 3,
			smooth = 1,
			colour = if row == 1 then 0xFFF4DC elseif row % 2 == 0 then 0xFF8FA3 else 0xFFC2B4,
		}))
	end
	-- A little fuller than round, so that it reads as wool from behind her as well.
	for index = 1, 7 do
		local a = index * 2.4
		local high = 0.16 * ((index * 0.37) % 1)
		cloth:Add(
			Shape.ball(Vector3.new(0.5, 0.5, 0.5), 1):Paint(if index % 2 == 0 then 0xFFF4DC else 0xFFFFFF),
			math.cos(a) * 0.2,
			2.32 + high,
			math.sin(a) * 0.2
		)
	end
	return make.Craft.toon(cloth, { unit = 3, line = 0.06, strokes = 0, shine = false, shade = 0.22 })
end

kit["nest/sling"] = function(make: Any)
	local Shape = make.Shape
	-- Rows of knitting, each a little fatter in its middle; the hem is rolled.
	local rows, first, last = 7, -1.86, -0.2
	local cloth = Shape.new()
	for row = 1, rows do
		local y = first + (last - first) * (row - 1) / (rows - 1)
		local r = Shell.at(y)
		local points = {}
		local count = if row == rows then 24 else 18
		for index = 1, count do
			local a = index / count * TAU
			-- it hangs lower where the egg looks out
			local sag = 0.16 * math.sin(a) * (row / rows)
			local knit = 0.02 * (if (index + row) % 2 == 0 then 1 else -1)
			points[index] = { math.cos(a) * (r + 0.07 + knit), y - sag, math.sin(a) * (r + 0.07 + knit) }
		end
		cloth:Add(Shape.tube(points, if row == rows then 0.23 else 0.18, {
			closed = true,
			sides = 3,
			smooth = 1,
			colour = if row == rows then 0xFFF4DC elseif row % 3 == 0 then 0x6FD3C4 else 0x35B3A6,
		}))
	end
	-- What it is made of closes the foot.
	cloth:Add(Shape.ball(Vector3.new(1.9, 0.4, 1.9), 2):Paint(0x35B3A6), 0, -1.86, 0)
	-- A flower that somebody has sewn on.
	local button = Shape.new()
	for leaf = 0, 4 do
		local turn = leaf / 5 * TAU + 0.3
		button:Add(
			Shape.ball(Vector3.new(0.32, 0.32, 0.12), 1):Paint(0xFFFFFF),
			math.cos(turn) * 0.2,
			math.sin(turn) * 0.2,
			0
		)
	end
	button:Add(Shape.ball(Vector3.new(0.26, 0.26, 0.18), 1):Paint(0xFF8FB1), 0, 0, 0.05)
	onto(cloth, button, math.rad(118), -0.62, 0.26)
	return make.Craft.toon(cloth, { unit = 3, line = 0.06, strokes = 0, shine = false, shade = 0.22 })
end

kit["nest/straps"] = function(make: Any)
	local Shape = make.Shape
	local bands = Shape.new()
	for _, side in { -1, 1 } do
		bands:Add(Shape.tube({
			{ side * 0.5, 0.02, 0.78 },
			{ side * 0.5, 0.62, 0.62 },
			{ side * 0.45, 0.94, 0.2 },
			{ side * 0.42, 0.86, -0.28 },
			{ side * 0.44, 0.4, -0.6 },
			{ side * 0.55, -0.05, -0.42 },
			{ side * 0.68, -0.22, 0.1 },
			{ side * 0.52, -0.3, 0.72 },
		}, 0.085, { sides = 5, smooth = 2, colour = 0x35B3A6 }))
	end
	return make.Craft.toon(bands, { unit = 1.4, line = 0.03, strokes = 0, shine = false })
end

kit["nest/boot"] = function(make: Any)
	local Shape = make.Shape
	local boot = Shape.lathe({
		{ 0, -0.62 },
		{ 0.3, -0.6 },
		{ 0.3, -0.2 },
		{ 0.27, 0.05 },
		{ 0.34, 0.1 },
		{ 0.34, 0.22 },
		{ 0, 0.22 },
	}, { sides = 8, smooth = 1, colour = 0xFF6B70 })
	boot:Add(Shape.ball(Vector3.new(0.68, 0.5, 0.95), 2):Paint(0xFF6B70), 0, -0.52, 0.2)
	boot:Add(Shape.ball(Vector3.new(0.74, 0.16, 1.02), 2):Paint(0xFFF4DC), 0, -0.72, 0.2)
	boot:Add(Shape.ball(Vector3.new(0.72, 0.18, 0.72), 1):Paint(0xFFF4DC), 0, 0.16, 0)
	return make.Craft.toon(boot, { unit = 1, line = 0.05, strokes = 0 })
end

kit["nest/print"] = function(make: Any)
	return { make.Craft.lamp(Paws.shape(make.Shape, 0xFFFFFF, 0.2):Turn(-90, 0, 0), { depth = 0.2 }) }
end

-- What the wreath of straw stands on: woven grass, so that nobody looks through under it.
kit["nest/skirt"] = function(make: Any)
	local Shape = make.Shape
	local COLOURS = { 0xA9C46C, 0x8FB357, 0xC2D488 }
	local skirt = Shape.lathe(
		{ { 2.6, 0.05 }, { 2.66, 0.3 }, { 2.5, 0.8 }, { 2.3, 1.2 }, { 1.9, 1.1 } },
		{ sides = 20, smooth = 1, colour = COLOURS[2] }
	)
	skirt:Split(function(x, y, z)
		return math.sin(math.atan2(z, x) * 10 + y * 3)
	end, COLOURS[1])
	for index = 1, 9 do
		local a = index / 9 * TAU + 0.35 * math.sin(index * 5)
		local blade = Shape.slab(
			Shape.Outline.leaf(0.8 + 0.25 * math.sin(index * 3), 0.36, 3),
			0.08,
			{ colour = COLOURS[index % 3 + 1] }
		)
		blade:Turn(0, 0, 18 * math.sin(index * 7)):Turn(-14, 90 - math.deg(a), 0)
		skirt:Add(blade, math.cos(a) * 2.62, 0.02, math.sin(a) * 2.62)
	end
	return make.Craft.toon(skirt, { unit = 3.4, line = 0.06, strokes = 0, shine = false, shade = 0.24 })
end

return kit
