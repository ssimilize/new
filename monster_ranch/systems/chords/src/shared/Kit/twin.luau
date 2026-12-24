--[[
	  chords/twinegg     an egg for two: 2 wide (times HALF), stands on the origin; left half mint, right half apricot, a zip of hearts between them
	  chords/twinheart   one of the two hearts that beat in it, 1 wide, front +z
	  chords/twingate0 .. 3    a gate of branches, 26 wide inside, whose sign shows the four sizes and which one goes through; front +z
	  chords/twinnest    straw, blossoms and two dents, 22 wide
]]
local MINT, APRICOT, CREAM, PINK, RED = 0x8FE8C8, 0xFFC08A, 0xFFF6E2, 0xFF8FB1, 0xFF4F7B
local WOOD, DARK, LEAF, FRESH, NIGHT, GOLD, DIM =
	0xB9794B, 0x8A5536, 0x5DBB5A, 0x9BE070, 0x3B2C5E, 0xFFD24A, 0x7A6AA8
local STRAW, STRAW2 = 0xF2CE72, 0xDDA84B

local function heart(Shape: any, r: number, deep: number): any
	local line = {}
	for n = 0, 21 do
		local a = n / 22 * 2 * math.pi
		local x = 16 * math.sin(a) ^ 3
		local y = 13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a)
		line[n + 1] = { x / 17 * r, (y + 2) / 17 * r }
	end
	return Shape.slab(line, deep, { bevel = deep * 0.35 })
end

-- A sitting kitten as a sign painter does it: k high.
local function pet(Shape: any, k: number, colour: number): any
	local shape = Shape.ball(Vector3.new(0.72 * k, 0.6 * k, 0.24), 2)
	shape:Move(0, 0.3 * k, 0)
	shape:Add(Shape.ball(Vector3.new(0.6 * k, 0.5 * k, 0.26), 2), 0, 0.68 * k, 0.02)
	for side = -1, 1, 2 do
		shape:Add(
			Shape.ball(Vector3.new(0.17 * k, 0.34 * k, 0.2), 1):Turn(0, 0, -side * 20),
			side * 0.2 * k,
			0.94 * k,
			0
		)
	end
	return shape:Paint(colour)
end

local function gate(size: number)
	return function(make)
		local Shape, Craft = make.Shape, make.Craft
		local shape = Shape.new()
		-- two trunks that lean towards each other and hold a beam
		for side = -1, 1, 2 do
			shape:Add(Shape.tube({
				{ side * 14.2, -1, 0 },
				{ side * 13.7, 9, 0.5 },
				{ side * 14.3, 18, -0.3 },
				{ side * 12.8, 26, 0 },
			}, 1.05, { sides = 8, smooth = 3, colour = WOOD }))
			shape:Add(Shape.tube({
				{ side * 14.6, 14, 0 },
				{ side * 17, 18.5, 0.6 },
				{ side * 17.6, 22, 0.4 },
			}, 0.42, { sides = 6, smooth = 2, cap = "round", colour = DARK }))
			for n, tuft in
				{
					{ 17.6, 22.4, 0.4, 3.4 },
					{ 15.4, 26.2, 0.6, 5 },
					{ 12, 28, -0.4, 4.6 },
					{ 15.2, 1, 1.2, 2.6 },
					{ 12.8, 0.6, -1.2, 2.2 },
				}
			do
				shape:Add(
					Shape.ball(Vector3.new(tuft[4], tuft[4] * 0.78, tuft[4] * 0.9), 2)
						:Paint(if n % 2 == 0 then FRESH else LEAF),
					side * tuft[1],
					tuft[2],
					tuft[3]
				)
			end
		end
		shape:Add(Shape.tube({
			{ -13.6, 25.4, 0 },
			{ -5, 26.8, 0 },
			{ 5, 26.8, 0 },
			{ 13.6, 25.4, 0 },
		}, 0.85, { sides = 8, smooth = 3, colour = WOOD }))
		-- its sign on two ropes: four of us, one in gold
		for side = -1, 1, 2 do
			shape:Add(
				Shape.tube(
					{ { side * 6, 26.6, 0 }, { side * 6.2, 24.6, 0.2 } },
					0.16,
					{ sides = 5, colour = CREAM }
				)
			)
		end
		shape:Add(
			Shape.slab(
				{ { -8.6, 24.6 }, { 8.6, 24.8 }, { 8.9, 15.8 }, { -8.8, 15.6 } },
				0.8,
				{ bevel = 0.25 }
			)
				:Paint(CREAM),
			0,
			0,
			0.4
		)
		shape:Add(
			Shape.slab({ { -8, 24.1 }, { 8, 24.2 }, { 8.2, 16.4 }, { -8.2, 16.2 } }, 0.3, { bevel = 0.08 })
				:Paint(NIGHT),
			0,
			0,
			0.82
		)
		local x = { -6.6, -4.2, -0.7, 4.7 }
		for n, k in { 1.7, 2.9, 4.5, 6.8 } do
			local mine = n - 1 == size
			if mine then
				shape:Add(pet(Shape, k * 1.12, CREAM), x[n], 16.7, 0.98)
			end
			shape:Add(pet(Shape, k, if mine then GOLD else DIM), x[n], 16.9, if mine then 1.14 else 1)
		end
		return Craft.toon(shape, { unit = 30, seed = 21 + size })
	end
end

local Kit = {
	["chords/twinegg"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local line = { { 0, 0 } }
		for n = 1, 15 do
			local t = n / 16
			local y = 2.44 * (1 - math.cos(t * math.pi)) / 2
			line[n + 1] = { math.sin(t * math.pi) ^ 0.92 * (1.03 - 0.15 * t), y }
		end
		table.insert(line, { 0, 2.44 })
		local shape = Shape.lathe(line, {
			sides = 30,
			colour = function(x: number, _: number, _: number): number
				return if x < 0 then MINT else APRICOT
			end,
		})
		-- spots: large ones on her side, rings on his
		for n = 0, 6 do
			local a = 0.55 + n * 0.42
			local y = 0.55 + 1.35 * ((n * 3) % 7) / 7
			local r = math.sqrt(math.max(0.05, 1 - ((y - 1.1) / 1.32) ^ 2)) * 0.955
			for side = -1, 1, 2 do
				local size = 0.24 + 0.1 * (n % 3)
				shape:Add(
					Shape.ball(Vector3.new(size, size * 1.1, 0.12), 2)
						:Paint(if side < 0 then 0xC9F7E4 else 0xFFDDB8)
						:Turn(0, side * math.deg(a), 0),
					side * math.sin(a) * r,
					y,
					math.cos(a) * r
				)
			end
		end
		-- the seam between the two
		local seam = {}
		for n = 0, 26 do
			local t = n / 26 * 2 * math.pi
			seam[n + 1] = { 0, 1.2 - 1.22 * math.cos(t), 0.99 * math.sin(t) * (1 - 0.08 * -math.cos(t)) }
		end
		shape:Add(Shape.tube(seam, 0.05, { sides = 6, colour = CREAM }))
		return Craft.toon(shape, { unit = 2, seed = 2, shine = 0.3 })
	end,
	["chords/twinheart"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local shape = heart(Shape, 0.56, 0.3):Paint(CREAM)
		shape:Add(heart(Shape, 0.46, 0.34):Paint(RED), 0, 0, 0.03)
		shape:Add(Shape.ball(Vector3.new(0.18, 0.12, 0.08), 2):Paint(PINK):Turn(0, 0, 30), -0.18, 0.2, 0.2)
		return Craft.toon(shape, { unit = 1, seed = 5 })
	end,
	["chords/twinnest"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local shape = Shape.lathe({
			{ 0, 0.5 },
			{ 6, 0.6 },
			{ 8.4, 1.8 },
			{ 9.6, 3.4 },
			{ 10.8, 3 },
			{ 11.2, 1.2 },
			{ 10.6, -0.5 },
			{ 0, -0.5 },
		}, { sides = 26, colour = STRAW })
		for n = 0, 21 do
			local a = n * 2.4
			local r, y = 9.4 + 1.2 * (n % 3) / 3, 1.2 + 0.95 * (n % 4)
			local b = a + 0.62
			shape:Add(
				Shape.tube(
					{
						{ math.sin(a) * r, y, math.cos(a) * r },
						{ math.sin((a + b) / 2) * (r + 0.9), y + 0.5, math.cos((a + b) / 2) * (r + 0.9) },
						{ math.sin(b) * (r + 0.2), y - 0.2, math.cos(b) * (r + 0.2) },
					},
					0.34,
					{ sides = 5, smooth = 2, cap = "round", colour = if n % 2 == 0 then STRAW2 else STRAW }
				)
			)
		end
		for n = 0, 6 do
			local a = n * 0.9 + 0.2
			for leaf = 0, 4 do
				local c = leaf / 5 * 2 * math.pi
				shape:Add(
					Shape.ball(Vector3.new(0.8, 0.4, 0.8), 1):Paint(if n % 2 == 0 then PINK else CREAM),
					math.sin(a) * 10.4 + math.sin(c) * 0.62,
					3.5,
					math.cos(a) * 10.4 + math.cos(c) * 0.62
				)
			end
			shape:Add(
				Shape.ball(Vector3.new(0.6, 0.5, 0.6), 1):Paint(GOLD),
				math.sin(a) * 10.4,
				3.72,
				math.cos(a) * 10.4
			)
		end
		return Craft.toon(shape, { unit = 20, seed = 9 })
	end,
}
for size = 0, 3 do
	Kit["chords/twingate" .. size] = gate(size)
end
return Kit
