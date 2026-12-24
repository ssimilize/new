--[[
	The land of the Block Meadow, every hill, cloud and crown counted out in cubes. Ground on y = 0.
		hill          what the round one lives on: a stepped hill with a path, a pond and flowers, 11 x 11 cubes of 9
		isle          a floating piece of meadow with a tree, a fence and wheat, 54 across
		mill          a windmill without sails; sails       its sails, turned around z
		mountain      for the horizon: snow on top, a waterfall, 120 across
		cloud         a cloud, 44 wide
		turf          a piece of the floor seen from below, 40 across: earth, roots, carrots with a face, its grass on top
		turf_open     what is left of it when somebody came through
		log           a piece of the ring somebody builds round the way: a block of wood, 20 long along x
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Cube = require(script.Parent.Parent.Cube)

-- A flower of five cubes on a stalk.
local function flower(Shape: any, into: any, x: number, y: number, z: number, colour: any, size: number)
	into:Add(Cube.box(Shape, size * 0.3, size * 1.6, size * 0.3, Cube.DEEP, 0), x, y + size * 0.8, z)
	for i = 0, 3 do
		local dx, dz = ({ 1, 0, -1, 0 })[i + 1], ({ 0, 1, 0, -1 })[i + 1]
		into:Add(
			Cube.box(Shape, size * 0.7, size * 0.6, size * 0.7, colour, 0),
			x + dx * size * 0.6,
			y + size * 1.8,
			z + dz * size * 0.6
		)
	end
	into:Add(Cube.box(Shape, size * 0.7, size * 0.8, size * 0.7, 0xFFE27A, 0), x, y + size * 1.9, z)
end

local function hill(make)
	local Shape = make.Shape
	local cells = {}
	-- How high the meadow is at a place.
	local function high(x: number, z: number): number
		local far = math.max(math.abs(x), math.abs(z)) + 0.4 * math.min(math.abs(x), math.abs(z))
		return math.floor(5.8 - far * 0.92 + 0.5 * math.sin(x * 1.7 + z * 2.3) + 0.5)
	end
	for x = -5, 5 do
		for z = -5, 5 do
			local far = math.sqrt(x * x + z * z)
			if far < 6.1 then
				local top = math.max(0, high(x, z))
				for y = -1, top do
					Cube.set(
						cells,
						x,
						y,
						z,
						if y == top then Cube.GRASS elseif y == top - 1 then Cube.EARTH else Cube.CLAY
					)
				end
				-- Below, the rock gets narrower.
				local deep = math.floor((6.2 - far) * 1.15 + 0.6 * math.sin(x * 2.1 + z))
				for y = -deep - 1, -2 do
					Cube.set(
						cells,
						x,
						y,
						z,
						if y % 3 == 0 then Cube.CLAY elseif y > -4 then Cube.EARTH else Cube.STONE
					)
				end
			end
		end
	end
	-- A path up the front, a pond beside it.
	for z = 1, 5 do
		local top = math.max(0, high(0, z))
		if cells["0," .. top .. "," .. z] then
			Cube.set(cells, 0, top, z, 0xF2D79A)
		end
	end
	for x = 3, 4 do
		for z = 1, 2 do
			local top = math.max(0, high(x, z))
			Cube.set(cells, x, top, z, Cube.BLUE)
		end
	end
	local out = Cube.land(Shape, 9, cells)
	for _, f in
		{
			{ -3, 2, Cube.RED },
			{ -2, 4, 0xFFFFFF },
			{ 3, -2, Cube.ROSE },
			{ -4, -1, 0xFFFFFF },
			{ 2, 4, Cube.ROSE },
			{ 1, -4, Cube.RED },
		} :: { any }
	do
		flower(Shape, out, f[1] * 9, (math.max(0, high(f[1], f[2])) + 1) * 9, f[2] * 9, f[3], 3)
	end
	return Cube.with(make, Cube.lit(out, { deep = 0.55 }))
end

local function tree(Shape: any, size: number, colour: any): any
	local cells = {}
	Cube.fill(cells, 0, 0, 0, 3, 0, 0, Cube.BARK)
	Cube.fill(cells, -2, 2, 4, 5, -2, 2, colour)
	for _, x in { -2, 2 } do
		for _, z in { -2, 2 } do
			cells[x .. ",5," .. z] = nil
		end
	end
	Cube.fill(cells, -1, 1, 6, 6, -1, 1, colour)
	Cube.set(cells, 0, 7, 0, colour)
	-- Apples.
	Cube.set(cells, 1, 4, 3, Cube.RED)
	Cube.set(cells, 3, 5, -1, Cube.RED)
	Cube.set(cells, -3, 4, 1, Cube.RED)
	return Cube.land(Shape, size, cells)
end

local function isle(make)
	local Shape = make.Shape
	local cells = {}
	for x = -4, 4 do
		for z = -4, 4 do
			local far = math.sqrt(x * x + z * z) + 0.35 * math.sin(x * 2 + z * 3)
			if far < 4.7 then
				local up = if x < -1 and z < 0 and far < 4 then 1 else 0
				Cube.set(cells, x, up, z, Cube.GRASS)
				for y = 0, up - 1 do
					Cube.set(cells, x, y, z, Cube.EARTH)
				end
				local deep = math.floor((4.9 - far) * 1.1)
				for y = -1 - deep, -1 do
					Cube.set(
						cells,
						x,
						y,
						z,
						if y == -1 then Cube.EARTH elseif y % 2 == 0 then Cube.CLAY else Cube.STONE
					)
				end
			end
		end
	end
	local out = Cube.land(Shape, 6, cells)
	out:Add(tree(Shape, 4.4, Cube.LEAF), -14, 12, -8)
	-- A field of wheat, and a fence before it.
	for i = 0, 8 do
		local x, z = 7 + i % 3 * 4.6, -8 + i // 3 * 4.6
		out:Add(Cube.box(Shape, 1, 6, 1, 0xD9A43A, 0), x, 9, z)
		out:Add(Cube.box(Shape, 2.4, 3.6, 2.4, Cube.WHEAT, 0), x, 13, z)
	end
	for i = 0, 2 do
		out:Add(Cube.box(Shape, 1.8, 6, 1.8, Cube.WOOD, 0), 5 + i * 6.6, 9, 9)
	end
	for y = 8.4, 11, 2.4 do
		out:Add(Cube.box(Shape, 15, 1.2, 0.9, Cube.WOOD, 0), 11.6, y, 9)
	end
	flower(Shape, out, -6, 6, 12, Cube.ROSE, 2.4)
	flower(Shape, out, -13, 6, 9, 0xFFFFFF, 2.2)
	return Cube.with(make, Cube.lit(out, { deep = 0.55 }))
end

local function mill(make)
	local Shape = make.Shape
	local cells = {}
	for x = -4, 4 do
		for z = -4, 4 do
			local far = math.sqrt(x * x + z * z)
			if far < 4.6 then
				Cube.set(cells, x, -1, z, Cube.GRASS)
				for y = -2 - math.floor((4.8 - far) * 0.9), -2 do
					Cube.set(cells, x, y, z, if y == -2 then Cube.EARTH else Cube.CLAY)
				end
			end
		end
	end
	local out = Cube.land(Shape, 6, cells)
	-- The tower gets narrower in three steps; a face with a door for a mouth.
	for i = 0, 2 do
		out:Add(
			Cube.box(Shape, 22 - i * 3, 14, 22 - i * 3, if i % 2 == 0 then 0xFFF4E2 else 0xF4DCD0, 0.9),
			0,
			7 + i * 13.4,
			0
		)
	end
	out:Add(Cube.box(Shape, 21, 6, 21, Cube.RED, 1), 0, 43, 0)
	out:Add(Cube.box(Shape, 15, 6, 15, Cube.RED, 1), 0, 48.4, 0)
	out:Add(Cube.box(Shape, 8, 5, 8, Cube.RED, 1), 0, 53, 0)
	out:Add(Cube.box(Shape, 7.4, 10, 1.4, Cube.BARK, 0.4), 0, 5, 11)
	out:Add(Cube.box(Shape, 1, 1, 1, Cube.WHEAT, 0.2), 2.2, 5, 12)
	for side = -1, 1, 2 do
		Cube.eye(Shape, out, side * 4.4, 21, 9.8, 4.2, "shut")
		out:Add(Cube.box(Shape, 3, 1.8, 0.6, 0xFFA8A8, 0.2), side * 6, 17.4, 9.8)
	end
	out:Add(Cube.box(Shape, 4, 4, 9, Cube.WOOD, 0.5), 0, 36, 10)
	return Cube.with(make, Cube.lit(out, { deep = 0.5 }))
end

local function sails(make)
	local Shape = make.Shape
	local out = Shape.new()
	for i = 0, 3 do
		local one = Shape.new()
		one:Add(Cube.box(Shape, 1.6, 25, 1.4, Cube.WOOD, 0.2), 0, 13, 0)
		for k = 0, 3 do
			one:Add(
				Cube.box(Shape, 6.4, 4.6, 0.8, if k % 2 == 0 then 0xFFFFFF else 0xFFB8C2, 0.2),
				4,
				6 + k * 5.4,
				0
			)
		end
		out:Add(one:Turn(0, 0, i * 90))
	end
	out:Add(Cube.box(Shape, 5, 5, 2.6, Cube.WHEAT, 0.6), 0, 0, 0.6)
	return Cube.with(make, Cube.lit(out, { deep = 0.45 }))
end

local function mountain(make)
	local Shape = make.Shape
	local cells = {}
	local function high(x: number, z: number): number
		local a = 9.4 - 1.75 * math.sqrt((x + 1) ^ 2 + (z * 1.4) ^ 2)
		local b = 6 - 1.6 * math.sqrt((x - 4) ^ 2 + (z * 1.4) ^ 2)
		return math.floor(math.max(a, b) + 0.7 * math.sin(x * 2.3 + z * 1.1) + 0.5)
	end
	for x = -6, 7 do
		for z = -3, 3 do
			local top = high(x, z)
			if top >= -1 then
				for y = -3, top do
					local colour = if y == top and y >= 6
						then Cube.SNOW
						elseif y >= 6 then 0xE8DDF6
						elseif y == top and y < 3 then Cube.GRASS
						elseif y < 2 then Cube.EARTH
						else Cube.STONE
					Cube.set(cells, x, y, z, colour)
				end
				for y = -4 - math.max(0, 3 - math.abs(x - 0)), -4 do
					Cube.set(cells, x, y, z, Cube.CLAY)
				end
			end
		end
	end
	-- A waterfall down the front.
	for y = -3, 3 do
		for x = 1, 2 do
			for z = 3, 1, -1 do
				if cells[x .. "," .. y .. "," .. z] then
					Cube.set(cells, x, y, z, if y % 2 == 0 then 0x9ADCFA else Cube.BLUE)
					break
				end
			end
		end
	end
	return Cube.with(make, Cube.lit(Cube.land(Shape, 9, cells), { deep = 0.5 }))
end

local function cloud(make)
	local Shape = make.Shape
	local out = Shape.new()
	for _, b in
		{
			{ 16, 11, 13, -10, 5.5, 0 },
			{ 19, 17, 15, 3, 8.5, -0.6 },
			{ 13, 9, 12, 15, 4.5, 0.4 },
			{ 9, 7, 10, -19, 3.5, 0 },
		}
	do
		out:Add(Cube.box(Shape, b[1], b[2], b[3], 0xFFFFFF, 1.6), b[4], b[5], b[6])
	end
	-- It sleeps; one eye checks.
	Cube.eye(Shape, out, -1.4, 9.4, 7.1, 3, "shut")
	Cube.eye(Shape, out, 7, 9.4, 7.1, 3, "shut")
	out:Add(Cube.box(Shape, 2.4, 1.5, 0.5, 0xFFB4C0, 0.2), -3.6, 6.6, 7)
	out:Add(Cube.box(Shape, 2.4, 1.5, 0.5, 0xFFB4C0, 0.2), 9.4, 6.6, 7)
	out:Add(Cube.box(Shape, 2.2, 1.2, 0.5, Cube.INK, 0.2), 2.8, 6.8, 7)
	return Cube.with(make, Cube.lit(out, { deep = 0.42 }))
end

-- ─── The floor ──────────────────────────────────────────────────────────────────────

local function carrot(Shape: any, into: any, x: number, z: number, size: number, face: boolean)
	for i = 0, 3 do
		local w = size * (1 - i * 0.22)
		into:Add(
			Cube.box(Shape, w, size * 0.62, w, if i % 2 == 0 then 0xFF9234 else 0xFFA850, size * 0.08),
			x,
			-8.4 - i * size * 0.58,
			z
		)
	end
	if face then
		-- It looks along the way of whoever comes.
		for side = -1, 1, 2 do
			into:Add(
				Cube.box(Shape, size * 0.2, size * 0.26, size * 0.1, Cube.INK, 0.05),
				x + side * size * 0.24,
				-8.6,
				z - size * 0.52
			)
		end
		into:Add(Cube.box(Shape, size * 0.24, size * 0.1, size * 0.1, Cube.INK, 0), x, -9.9, z - size * 0.52)
	end
end

local function turfcells(open: boolean): any
	local cells = {}
	for x = -3, 3 do
		for z = -3, 3 do
			local far = math.sqrt(x * x + z * z)
			local corner = math.abs(x) == 3 and math.abs(z) == 3
			if not corner and (not open or far > 2.3) then
				Cube.set(cells, x, 0, z, Cube.GRASS)
				Cube.set(cells, x, -1, z, if (x * 3 + z * 5) % 4 == 0 then Cube.CLAY else Cube.EARTH)
				if not open and far < 2.3 then
					Cube.set(cells, x, -2, z, if (x + z) % 3 == 0 then Cube.STONE else Cube.CLAY)
				end
			end
		end
	end
	return cells
end

local function turf(make)
	local Shape = make.Shape
	local out = Cube.land(Shape, 6, turfcells(false))
	carrot(Shape, out, -13, -7, 5.4, true)
	carrot(Shape, out, 13, 3, 4.6, true)
	carrot(Shape, out, -7, 14, 4, false)
	-- A square worm says hello.
	for i = 0, 3 do
		out:Add(
			Cube.box(Shape, 2.2, 2.6, 2.2, if i % 2 == 0 then 0xFF9DB4 else 0xF07E9C, 0.3),
			4 + i * 1.3,
			-13.2 - i * 1.9,
			-4
		)
	end
	for side = -1, 1, 2 do
		out:Add(Cube.box(Shape, 0.7, 0.9, 0.3, Cube.INK, 0.05), 7.9 + side * 0.6, -19, -5.2)
	end
	-- Grass on top, for whoever comes home.
	for i = 0, 6 do
		local a = i * 2.4
		flower(
			Shape,
			out,
			math.cos(a) * (5 + i * 1.8),
			6,
			math.sin(a) * (5 + i * 1.8),
			({ 0xFFFFFF, Cube.ROSE, Cube.RED })[i % 3 + 1],
			2.2
		)
	end
	return Cube.with(make, Cube.lit(out, { deep = 0.5 }))
end

local function turf_open(make)
	local Shape = make.Shape
	local out = Cube.land(Shape, 6, turfcells(true))
	carrot(Shape, out, -15, -9, 4.4, true)
	return Cube.with(make, Cube.lit(out, { deep = 0.5 }))
end

local function log(make)
	local Shape = make.Shape
	local out = Cube.box(Shape, 21, 9, 15, Cube.WOOD, 1)
	for side = -1, 1, 2 do
		out:Add(Cube.box(Shape, 2.4, 9.8, 15.8, Cube.BARK, 0.5), side * 7, 0, 0)
	end
	out:Add(Cube.box(Shape, 20.6, 2.6, 14, Cube.GRASS, 0.6), 0, 4.6, 0)
	return Cube.with(make, Cube.lit(out, { deep = 0.5 }))
end

return Far.Recipes({
	["meadow/hill"] = { landmark = true, make = hill },
	["meadow/isle"] = { landmark = true, make = isle },
	["meadow/mill"] = { landmark = true, make = mill },
	["meadow/sails"] = sails,
	["meadow/mountain"] = { landmark = true, make = mountain },
	["meadow/cloud"] = cloud,
	["meadow/turf"] = { landmark = true, make = turf },
	["meadow/turf_open"] = { landmark = true, make = turf_open },
	["meadow/log"] = log,
}, { "meadow/isle", "meadow/mill", "meadow/cloud", "meadow/turf" }, {
	["meadow/hill"] = 0.003,
	["meadow/mountain"] = 0.005,
	["meadow/mill"] = 0.003,
	["meadow/sails"] = 0.002,
	["meadow/turf"] = 0.003,
})
