--[[
	  chords/stage       a round of planks with bunting, 44 wide, its top 1.2 over the origin; the front is +z
	  chords/cushion     what one sits on, 9 wide, takes a colour; stands on the origin
	  chords/cushion4    the fourth one, with a dent, a tassel and a mouth that hums; front +z
	  chords/note0 .. 3  a sign on a stick beside a cushion: how large whoever sits there has to be; front +z
]]
local PLANK, PLANK2, EDGE, CREAM, NIGHT, GOLD, DIM =
	0xE8B878, 0xDBA461, 0xA8683C, 0xFFF4DC, 0x3B2C5E, 0xFFD24A, 0x7A6AA8
local ROSE, ROSE2, INK = 0xFF7FA6, 0xE05583, 0x452046
local FLAGS = { 0xFF7FA6, 0xFFD24A, 0x6FD3F2, 0x9BE070, 0xB9A2FF }

local function pillow(Shape: any, wide: number, high: number, colour: number): any
	local shape = Shape.lathe({
		{ 0, 0 },
		{ wide * 0.34, 0 },
		{ wide * 0.46, high * 0.22 },
		{ wide * 0.5, high * 0.5 },
		{ wide * 0.45, high * 0.8 },
		{ wide * 0.3, high },
		{ 0, high * 0.86 },
	}, { sides = 22, colour = colour })
	return shape
end

local function pet(Shape: any, k: number, colour: number): any
	local shape = Shape.ball(Vector3.new(0.72 * k, 0.6 * k, 0.2), 2)
	shape:Move(0, 0.3 * k, 0)
	shape:Add(Shape.ball(Vector3.new(0.6 * k, 0.5 * k, 0.22), 2), 0, 0.68 * k, 0.02)
	for side = -1, 1, 2 do
		shape:Add(
			Shape.ball(Vector3.new(0.17 * k, 0.34 * k, 0.18), 1):Turn(0, 0, -side * 20),
			side * 0.2 * k,
			0.94 * k,
			0
		)
	end
	return shape:Paint(colour)
end

local Kit = {
	["chords/stage"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local shape = Shape.lathe(
			{ { 0, -0.6 }, { 21.6, -0.6 }, { 22, 0.2 }, { 22, 0.9 }, { 21.4, 1.2 }, { 0, 1.2 } },
			{ sides = 36, colour = EDGE }
		)
		-- planks, each a little different
		for n = -6, 6 do
			local x = n * 3.2
			local long = 2 * math.sqrt(math.max(1, 20.6 ^ 2 - x * x))
			shape:Add(
				Shape.box(Vector3.new(2.95, 0.3, long), { bevel = 0.1 })
					:Paint(if n % 2 == 0 then PLANK else PLANK2),
				x,
				1.18 + 0.02 * (n % 3),
				0.25 * ((n * 5) % 3 - 1)
			)
		end
		-- two poles with a string of flags at the back
		for side = -1, 1, 2 do
			shape:Add(
				Shape.tube(
					{ { side * 10, 0, -19 }, { side * 10.3, 9, -19.4 }, { side * 10, 18, -19.2 } },
					0.45,
					{
						sides = 7,
						smooth = 2,
						cap = "round",
						colour = EDGE,
					}
				)
			)
			shape:Add(Shape.ball(Vector3.new(1.8, 1.8, 1.8), 2):Paint(GOLD), side * 10, 18.8, -19.2)
		end
		local rope = {}
		for n = 0, 12 do
			local k = n / 6 - 1
			rope[n + 1] = { k * 10, 14.6 + 3 * k * k, -19.2 }
		end
		shape:Add(Shape.tube(rope, 0.14, { sides = 5, colour = CREAM }))
		for n = 1, 11, 2 do
			local at = rope[n + 1]
			shape:Add(
				Shape.slab({ { -1.05, 0 }, { 1.05, 0 }, { 0, -2.3 } }, 0.16, { bevel = 0.05 })
					:Paint(FLAGS[n % #FLAGS + 1]),
				at[1],
				at[2],
				at[3]
			)
		end
		return Craft.toon(shape, { unit = 30, seed = 31 })
	end,
	["chords/cushion"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local shape = pillow(Shape, 9, 1.8, 0xFFFFFF)
		local seam = {}
		for n = 0, 26 do
			local a = n / 26 * 2 * math.pi
			seam[n + 1] = { math.sin(a) * 4.52, 0.92, math.cos(a) * 4.52 }
		end
		shape:Add(Shape.tube(seam, 0.17, { sides = 6, colour = 0xF2E4C8 }))
		shape:Add(Shape.ball(Vector3.new(0.9, 0.5, 0.9), 2):Paint(0xF2E4C8), 0, 1.62, 0)
		return Craft.toon(shape, { unit = 9, seed = 3 })
	end,
	["chords/cushion4"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local shape = pillow(Shape, 9.6, 2.8, ROSE)
		for side = -1, 1, 2 do
			-- it hums with its eyes shut
			shape:Add(Shape.tube({
				{ side * 2.3, 1.7, 4.05 },
				{ side * 1.7, 1.42, 4.42 },
				{ side * 1.1, 1.7, 4.45 },
			}, 0.14, { sides = 5, smooth = 3, cap = "round", colour = INK }))
			shape:Add(
				Shape.ball(Vector3.new(0.9, 0.5, 0.3), 2):Paint(0xFFB3C9):Turn(0, side * 34, 0),
				side * 2.7,
				1.1,
				3.86
			)
		end
		shape:Add(Shape.ball(Vector3.new(0.62, 0.72, 0.4), 2):Paint(INK), 0, 0.98, 4.62)
		for n = 0, 3 do
			local a = n * math.pi / 2 + math.pi / 4
			shape:Add(
				Shape.ball(Vector3.new(1.2, 1.2, 1.2), 2):Paint(ROSE2),
				math.sin(a) * 4.7,
				1.4,
				math.cos(a) * 4.7
			)
		end
		return Craft.toon(shape, { unit = 9, seed = 6 })
	end,
}
for size = 0, 3 do
	Kit["chords/note" .. size] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local shape = Shape.tube(
			{ { 0, 0, 0 }, { 0.12, 3, 0 }, { 0, 5, 0 } },
			0.22,
			{ sides = 6, colour = EDGE }
		)
		shape:Add(
			Shape.slab({ { -4.4, 9.4 }, { 4.4, 9.6 }, { 4.5, 4.7 }, { -4.5, 4.6 } }, 0.4, { bevel = 0.14 })
				:Paint(CREAM)
		)
		shape:Add(
			Shape.slab({ { -4, 9.1 }, { 4, 9.2 }, { 4.1, 5.1 }, { -4.1, 5 } }, 0.16, { bevel = 0.05 })
				:Paint(NIGHT),
			0,
			0,
			0.22
		)
		local x = { -3.35, -2.2, -0.55, 2.2 }
		for n, k in { 0.85, 1.4, 2.1, 3.3 } do
			local mine = n - 1 == size
			if mine then
				shape:Add(pet(Shape, k * 1.14, CREAM), x[n], 5.25, 0.3)
			end
			shape:Add(pet(Shape, k, if mine then GOLD else DIM), x[n], 5.35, if mine then 0.38 else 0.3)
		end
		return Craft.toon(shape, { unit = 10, seed = 12 + size })
	end
end
return Kit
