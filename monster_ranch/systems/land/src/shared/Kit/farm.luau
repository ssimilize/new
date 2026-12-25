-- The vegetable garden of Toon Meadows, row by row: a rounded back of earth, 26 long along x, with what grows in it. One of every row
-- sleeps with its face to +z. For a kitten a wood, for a horse a garden, from a hill green dots in brown lines.
local Ink = require(game:GetService("ReplicatedStorage").Systems.WorldToon.Ink)

local LONG = 26
local sin, cos = math.sin, math.cos

local function hump(x: number, seed: number): number
	return 1.35 + 0.16 * sin(x * 0.9 + seed) + 0.1 * sin(x * 2.3 + seed * 2)
end

local function ridge(Shape, seed: number): any
	local line = {}
	for i = 0, 8 do
		local x = (i / 8 - 0.5) * LONG
		line[i + 1] = { x, 0, 0.35 * sin(x * 0.4 + seed) }
	end
	local earth = Shape.tube(line, function(t)
		return 2.5 * math.sqrt(math.max(0.02, 1 - math.abs(t * 2 - 1) ^ 7))
	end, { sides = 6, smooth = 0, cap = "flat", colour = 0x9A6238, soft = 180 })
	earth:Warp(function(x, y, z)
		return x, if y > 0 then y / 2.5 * hump(x, seed) else y * 0.8, z * 1.08
	end)
	earth:Paint(function(_, y)
		return Shape.Colour.mix(0x7A4A2C, 0xC08A56, math.clamp((y + 0.4) / 1.9, 0, 1))
	end)
	return earth
end

local function line(Shape, points: { { number } }, thick: number): any
	return Shape.tube(points, function(t)
		return thick * (0.5 + 0.5 * sin(t * math.pi))
	end, { sides = 3, smooth = 0, cap = "point", colour = Ink.INK, soft = 180 })
end

local function asleep(Shape, size: number): any -- flat, in the plane of x and y
	local face = Shape.new()
	for _, side in { -1, 1 } do
		local arc = {}
		for i = 0, 4 do
			local a = math.pi * (1 + i / 4)
			arc[i + 1] = { side * size * 0.24 + cos(a) * size * 0.12, sin(a) * size * 0.09, 0 }
		end
		face:Add(line(Shape, arc, size * 0.035))
		face:Add(
			Shape.ball(Vector3.new(size * 0.18, size * 0.11, size * 0.03), 0):Paint(0xFF8FA3),
			side * size * 0.4,
			-size * 0.17,
			-size * 0.02
		)
	end
	face:Add(
		line(
			Shape,
			{ { -size * 0.06, -size * 0.13, 0 }, { 0, -size * 0.18, 0 }, { size * 0.06, -size * 0.13, 0 } },
			size * 0.03
		)
	)
	return face
end

local function carrot(Shape, size: number, seed: number): any
	local out = Shape.lathe({ { 0, 1.5 }, { 0.5, 1.46 }, { 0.98, 1.1 }, { 1.06, 0.4 }, { 0.92, -0.7 } }, {
		sides = 7,
		soft = 180,
		open = true,
		colour = 0xFF8A2E,
	})
	out:Paint(function(_, y)
		return Shape.Colour.mix(0xF26A1B, 0xFFB057, math.clamp((y + 0.2) / 1.6, 0, 1))
	end)
	for i = 0, 3 do -- the green: stalks that lean apart, each a fat drop
		local a = i * 2.39996 + seed
		local lean, tall = 0.45 + 0.16 * i, 2.9 - 0.32 * i
		out:Add(Shape.tube({
			{ 0, 1.35, 0 },
			{ cos(a) * lean * 0.6, 1.4 + tall * 0.5, sin(a) * lean * 0.6 },
			{ cos(a) * lean * 1.9, 1.4 + tall, sin(a) * lean * 1.9 },
		}, function(t)
			return 0.14 + 0.4 * sin(math.clamp(t * 1.15 - 0.15, 0, 1) * math.pi) ^ 0.8
		end, {
			sides = 3,
			smooth = 0,
			cap = "point",
			colour = if i % 2 == 0 then 0x3DB548 else 0x7FDC4C,
			soft = 180,
		}))
	end
	return out:Scale(size, size, size)
end

-- Leaves around a heart: each wreath a shell that goes out and comes back, pleated into leaves.
local function wreath(Shape, many: number, line: { { number } }, low: number, high: number): any
	local far = 0
	for _, p in line do
		far = math.max(far, p[1])
	end
	local out = Shape.lathe(line, { sides = many * 2, soft = 180, open = true, colour = low })
	out:Warp(function(x, y, z)
		local share = math.sqrt(x * x + z * z) / far
		local fold = (0.5 - 0.5 * cos(math.atan2(z, x) * many)) * math.min(share * share * 1.3, 1)
		return x * (1 - 0.2 * fold), y - 0.3 * fold, z * (1 - 0.2 * fold)
	end)
	out:Paint(function(x, y, z)
		local share = math.sqrt(x * x + z * z) / far
		local fold = 0.5 - 0.5 * cos(math.atan2(z, x) * many)
		return Shape.Colour.mix(low, high, math.clamp(share * 0.75 + y * 0.14 - 0.4 * fold, 0, 1))
	end)
	return out
end

local function cabbage(Shape, size: number): any
	local out = wreath(
		Shape,
		5,
		{ { 1.4, 0.7 }, { 2.5, 1.5 }, { 2.75, 1.35 }, { 2.3, 0.35 }, { 0.5, -0.3 } },
		0x2F9E4A,
		0xA6EA5C
	)
	out:Add(
		wreath(Shape, 4, { { 1.1, 1.5 }, { 1.7, 2.2 }, { 1.95, 2.1 }, { 1.75, 0.8 } }, 0x55BE4C, 0xD6F58A):Turn(
			0,
			31,
			0
		)
	)
	out:Add(
		Shape.lathe({ { 0, 1.32 }, { 0.85, 1.05 }, { 1.45, 0.08 } }, {
			sides = 8,
			soft = 180,
			open = true,
			colour = 0xE2F7A0,
		}),
		0,
		1.75,
		0
	)
	return out:Scale(size, size, size)
end

local function row(make, seed: number, one: any, many: number, sleeper: number, face: any): any
	local Shape = make.Shape
	local out, sleepy = ridge(Shape, seed), nil
	for i = 1, many do
		local x = ((i - 0.5) / many - 0.5) * (LONG - 2.4) + 0.4 * sin(i * 2.1 + seed)
		local size = 0.92 + 0.14 * sin(i * 1.7 + seed)
		local y, z = hump(x, seed) - 0.35, 0.35 * sin(x * 0.4 + seed)
		out:Add(one(Shape, size, i + seed):Turn(0, if i == sleeper then 0 else i * 67, 0), x, y, z)
		if i == sleeper then
			sleepy = face(Shape, size, x, y, z)
		end
	end
	local pieces = make.Craft.toon(out, { unit = 5, line = 0.13, strokes = 0, shine = false, shade = 0.22 })
	pieces[1].shape:Add(sleepy:Minor()) -- after the ink, or its lines get a rim of their own
	return pieces
end

return {
	["toon/row_carrots"] = function(make)
		return row(make, 0.4, carrot, 6, 3, function(Shape, size, x, y, z)
			return asleep(Shape, 2.3 * size):Move(x, y + 0.86 * size, z + 1.08 * size)
		end)
	end,
	["toon/row_cabbage"] = function(make)
		return row(make, 2.2, cabbage, 4, 3, function(Shape, size, x, y, z)
			return asleep(Shape, 3 * size):Turn(-24, 0, 0):Move(x, y + 2.4 * size, z + 1.27 * size)
		end)
	end,
}
