--[[
	What belongs to the folk. Origin on the ground unless it says otherwise, front +z.

	  folk/lantern          one of eight around a cup; its flame is folk/flame, origin = the wick, FLAME studs over the ground
	  folk/bowl_3, _8       the bowls one puts a paw on: the Small Cup with 3 lights, the Great Cup with 8
	  folk/blanket          for two who swap; two cushions
	  folk/den              Nib's home: a cooking pot turned over, with a door that was made for him alone
	  folk/line             his washing line between two spoons, nine pegs at LINE.y; folk/peg = one of them
	  folk/prize_peg, _ticket, _leaf      what the champions of Toon give away, for the ranch
]]
local TAU = math.pi * 2
local MUSTARD, CREAM, NIGHT, WOOD = 0xFFC52E, 0xFFF6E0, 0x33204A, 0xB9753C
local ROSE, BLUE, COPPER, LEAF = 0xFF5D8F, 0x3AA5CB, 0xE07A45, 0x55C04B

local function dress(make: any, shape: any, unit: number, line: number): any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = 0.22 })
end

local kit = {}

kit["folk/lantern"] = function(make)
	local Shape = make.Shape
	local all = Shape.lathe({
		{ 0, 0.5 },
		{ 0.75, 0.42 },
		{ 1.0, 0 },
		{ 0, 0 },
	}, { sides = 10, smooth = 1, colour = 0x8C6BD8 })
	all:Add(
		Shape.tube(
			{ { 0, 0.3, 0 }, { 0.12, 2.6, 0 }, { 0, 4.7, 0 } },
			0.2,
			{ sides = 6, smooth = 2, colour = WOOD }
		),
		0,
		0,
		0
	)
	-- A shell like a tulip of paper around the flame.
	for index = 0, 4 do
		local a = index / 5 * TAU
		all:Add(
			Shape.slab(
				Shape.Outline.leaf(1.9, 1.15, 2),
				0.12,
				{ colour = if index % 2 == 0 then ROSE else 0xFF8FB3 }
			)
				:Turn(24, 0, 0)
				:Turn(0, math.deg(a), 0),
			math.sin(a) * 0.45,
			4.6,
			math.cos(a) * 0.45
		)
	end
	return dress(make, all, 2.4, 0.08)
end

kit["folk/flame"] = function(make)
	local Shape = make.Shape
	local flame = Shape.lathe({ { 0, 1.5 }, { 0.22, 0.95 }, { 0.42, 0.42 }, { 0.3, 0.08 }, { 0, 0 } }, {
		sides = 8,
		smooth = 1,
		colour = 0xFFE9C4,
	})
	return { make.Craft.piece(flame, "Neon", { light = true }) }
end

local function bowl(lights: number, wide: number, colour: number)
	return function(make)
		local Shape = make.Shape
		local all = Shape.lathe({
			{ 0, 1.62 },
			{ wide - 0.28, 1.72 },
			{ wide - 0.12, 2.1 },
			{ wide, 2.1 },
			{ wide, 1.85 },
			{ wide * 0.72, 1.15 },
			{ wide * 0.3, 0.82 },
			{ wide * 0.36, 0.3 },
			{ wide * 0.62, 0 },
			{ 0, 0 },
		}, { sides = 18, smooth = 1, colour = colour })
		all:Split(function(_, y)
			return 0.16 - math.abs(y - 1.62)
		end, CREAM)
		-- The lights everybody gets, to be counted: no number needed.
		for index = 1, lights do
			local a = index / lights * TAU
			local r = if lights == 3 then wide * 0.42 else wide * 0.62
			all:Add(
				Shape.ball(Vector3.new(0.66, 0.66, 0.66), 1):Paint(0xBFF3FF),
				math.cos(a) * r,
				2.05,
				math.sin(a) * r
			)
		end
		return dress(make, all, 2.6, 0.08)
	end
end
kit["folk/bowl_3"] = bowl(3, 1.5, 0x5CC8E8)
kit["folk/bowl_8"] = bowl(8, 2.5, 0x8C6BD8)

kit["folk/blanket"] = function(make)
	local Shape = make.Shape
	local cloth = Shape.box(Vector3.new(17, 0.28, 10), { colour = CREAM }):Move(0, 0.16, 0)
	cloth:Split(function(x, _, z)
		return 0.45 - math.abs((x / 3.4) % 1 - 0.5) * 2 + 0 * z
	end, 0xFF9DBB)
	for side = -1, 1, 2 do
		cloth:Add(
			Shape.ball(Vector3.new(4.6, 1.1, 4.6), 2):Paint(if side < 0 then BLUE else ROSE),
			side * 4.4,
			0.6,
			0
		)
		cloth:Add(Shape.ball(Vector3.new(0.5, 0.3, 0.5), 1):Paint(MUSTARD), side * 4.4, 1.12, 0)
		for index = -3, 3 do
			cloth:Add(
				Shape.ball(Vector3.new(0.5, 0.4, 0.95), 1):Paint(MUSTARD),
				side * 8.7,
				0.2,
				index * 1.45
			)
		end
	end
	return dress(make, cloth, 5, 0.08)
end

kit["folk/den"] = function(make)
	local Shape = make.Shape
	local pot = Shape.lathe({
		{ 0, 7.6 },
		{ 3.4, 7.4 },
		{ 4.9, 6.5 },
		{ 5.3, 4.8 },
		{ 5.5, 1.0 },
		{ 6.1, 0.8 },
		{ 6.1, 0 },
		{ 0, 0 },
	}, { sides = 20, smooth = 1, colour = COPPER })
	-- A band where soup once boiled over.
	pot:Split(function(x, y, z)
		local a = math.atan2(z, x)
		return y - 5.6 - 0.5 * math.sin(a * 5) - 0.3 * math.sin(a * 3 + 1)
	end, 0xC65F33)
	-- The door: a round one with a sash window, in a frame of dough.
	pot:Add(Shape.ball(Vector3.new(3.4, 4.7, 0.9), 2):Paint(CREAM), 0, 1.9, 5.05)
	pot:Add(Shape.ball(Vector3.new(2.7, 4.0, 0.9), 2):Paint(0x7A3FD0), 0, 1.7, 5.25)
	pot:Add(Shape.ball(Vector3.new(0.4, 0.4, 0.4), 1):Paint(MUSTARD), 0.75, 1.7, 5.75)
	pot:Add(Shape.ball(Vector3.new(1.0, 1.0, 0.5), 1):Paint(0xBFF3FF), 0, 2.7, 5.55)
	-- The two handles are ears now.
	for side = -1, 1, 2 do
		pot:Add(
			Shape.tube(
				{ { 0, 1.0, 0 }, { side * 1.5, 0.9, 0 }, { side * 1.5, -0.9, 0 }, { 0, -1.0, 0 } },
				0.36,
				{
					sides = 6,
					smooth = 2,
					colour = 0xC65F33,
				}
			),
			side * 5.2,
			3.9,
			0
		)
	end
	-- A ladle for a chimney, and a thimble on it.
	pot:Add(
		Shape.tube(
			{ { 0, 0, 0 }, { 0.2, 1.8, 0 }, { -0.2, 3.4, 0 } },
			0.42,
			{ sides = 8, smooth = 2, colour = 0xCFE4F5 }
		),
		-2,
		6.8,
		-1
	)
	pot:Add(
		Shape.lathe(
			{ { 0, 0.9 }, { 0.75, 0.8 }, { 1.0, 0 }, { 0, 0 } },
			{ sides = 10, smooth = 1, colour = MUSTARD }
		),
		-2.2,
		10.1,
		-1
	)
	-- A mat, and on it somebody's thank-you flower.
	pot:Add(Shape.box(Vector3.new(3.2, 0.24, 1.7), { colour = LEAF }), 0, 0.12, 7.1)
	return dress(make, pot, 5, 0.12)
end

kit["folk/line"] = function(make)
	local Shape = make.Shape
	local all = nil
	for side = -1, 1, 2 do
		local spoon = Shape.tube({ { 0, 0, 0 }, { side * 0.25, 3.4, 0 }, { side * 0.5, 6.4, 0 } }, 0.24, {
			sides = 6,
			smooth = 2,
			colour = WOOD,
		})
		spoon:Add(Shape.ball(Vector3.new(1.5, 2.0, 0.5), 2):Paint(WOOD), side * 0.6, 7.2, 0)
		spoon:Move(side * 10.5, 0, 0)
		if all then
			all:Add(spoon, 0, 0, 0)
		else
			all = spoon
		end
	end
	local rope = {}
	for index = -4, 4 do
		table.insert(rope, { index * 2.75, 5.35 + index * index * 0.066, 0 })
	end
	all:Add(Shape.tube(rope, 0.1, { sides = 5, smooth = 1, colour = 0xE2C08A }), 0, 0, 0)
	return dress(make, all, 4, 0.06)
end

kit["folk/peg"] = function(make)
	local Shape = make.Shape
	local peg = Shape.box(Vector3.new(0.3, 0.95, 0.34), { colour = 0xF0C68A })
	peg:Add(Shape.ball(Vector3.new(0.42, 0.42, 0.42), 1):Paint(0xF0C68A), 0, 0.5, 0)
	return dress(make, peg, 1, 0.05)
end

-- A peg as high as a door, with the goose's handkerchief.
kit["folk/prize_peg"] = function(make)
	local Shape = make.Shape
	local peg = Shape.lathe(
		{ { 0, 1.2 }, { 1.7, 1.0 }, { 2.0, 0 }, { 0, 0 } },
		{ sides = 14, smooth = 1, colour = LEAF }
	)
	for side = -1, 1, 2 do
		peg:Add(
			Shape.box(Vector3.new(0.72, 6.4, 1.1), { colour = 0xF0C68A }):Turn(0, 0, -side * 3),
			side * 0.52,
			4.1,
			0
		)
	end
	peg:Add(Shape.ball(Vector3.new(1.9, 1.9, 1.5), 2):Paint(0xF0C68A), 0, 7.7, 0)
	peg:Add(
		Shape.tube({ { -0.95, 0, 0.62 }, { 0.95, 0, 0.62 }, { 0.95, 0, -0.62 }, { -0.95, 0, -0.62 } }, 0.13, {
			sides = 5,
			smooth = 1,
			closed = true,
			colour = 0x9FB2CC,
		}),
		0,
		5.4,
		0
	)
	local cloth = Shape.box(Vector3.new(3.2, 2.5, 0.18), { colour = 0x5CC8E8 })
	cloth:Split(function(x, y)
		return 0.42 - math.sqrt(((x / 0.95) % 1 - 0.5) ^ 2 + ((y / 0.95) % 1 - 0.5) ^ 2) * 1.6
	end, CREAM)
	peg:Add(cloth:Turn(0, 0, -7), 1.5, 3.1, 0.72)
	return dress(make, peg, 4, 0.1)
end

-- The clock of Conductor Baa, with a ticket for the train that is always on time.
kit["folk/prize_ticket"] = function(make)
	local Shape = make.Shape
	local all = Shape.lathe(
		{ { 0, 0.9 }, { 1.5, 0.8 }, { 1.9, 0 }, { 0, 0 } },
		{ sides = 14, smooth = 1, colour = 0x3B4C9B }
	)
	all:Add(
		Shape.tube(
			{ { 0, 0.6, 0 }, { 0, 3, 0 }, { 0, 5, 0 } },
			0.32,
			{ sides = 8, smooth = 1, colour = 0x3B4C9B }
		),
		0,
		0,
		0
	)
	local clock = Shape.lathe({ { 0, 0.45 }, { 1.75, 0.42 }, { 2.0, 0.1 }, { 2.0, -0.35 }, { 0, -0.42 } }, {
		sides = 20,
		smooth = 1,
		colour = ROSE,
	})
	clock:Split(function(x, _, z)
		return 1.55 - math.sqrt(x * x + z * z)
	end, CREAM)
	all:Add(clock:Turn(90, 0, 0), 0, 6.4, 0)
	all:Add(Shape.box(Vector3.new(0.2, 1.15, 0.12), { colour = NIGHT }), 0, 6.85, 0.5)
	all:Add(Shape.box(Vector3.new(0.85, 0.2, 0.12), { colour = NIGHT }), 0.38, 6.4, 0.5)
	all:Add(
		Shape.puff(
			{ { 0, 0, 0, 0.6 }, { 0.6, 0.1, 0, 0.46 }, { -0.6, 0.1, 0, 0.46 }, { 0, 0.42, 0, 0.5 } },
			{ detail = 1 }
		):Paint(0xFFFFFF),
		0,
		8.5,
		0
	)
	local ticket = Shape.box(Vector3.new(2.4, 1.2, 0.16), { colour = MUSTARD })
	ticket:Split(function(x)
		return 0.09 - math.abs(x - 0.55)
	end, NIGHT)
	all:Add(ticket:Turn(0, 0, 14), 0.9, 3.4, 0.55)
	return dress(make, all, 4, 0.1)
end

-- A chair out of one leaf of the beanstalk: nobody can take this one away.
kit["folk/prize_leaf"] = function(make)
	local Shape = make.Shape
	local all = Shape.lathe(
		{ { 0, 0.7 }, { 1.4, 0.6 }, { 1.8, 0 }, { 0, 0 } },
		{ sides = 12, smooth = 1, colour = 0xC98B4F }
	)
	all:Add(
		Shape.tube(
			{ { 0, 0.4, 0 }, { 0.35, 1.3, 0.1 }, { 0, 2.3, 0 } },
			0.36,
			{ sides = 7, smooth = 2, colour = 0x3F9E3B }
		),
		0,
		0,
		0
	)
	all:Add(Shape.ball(Vector3.new(4.4, 0.8, 4.2), 2):Paint(LEAF), 0, 2.5, 0.2)
	all:Add(Shape.slab(Shape.Outline.leaf(5.2, 4.0, 3), 0.5, { colour = LEAF }):Turn(-14, 0, 0), 0, 2.4, -1.5)
	all:Add(Shape.box(Vector3.new(0.2, 3.8, 0.2), { colour = 0x3F9E3B }):Turn(-14, 0, 0), 0, 4.5, -1.7)
	for side = -1, 1, 2 do
		all:Add(
			Shape.tube(
				{ { 0, 0, 0 }, { side * 0.7, 0.8, 0.5 }, { side * 0.3, 1.4, 1.2 }, { side * -0.1, 1.0, 1.5 } },
				0.16,
				{
					sides = 5,
					smooth = 2,
					colour = 0x3F9E3B,
				}
			),
			side * 1.8,
			2.5,
			-0.4
		)
	end
	all:Add(Shape.ball(Vector3.new(0.75, 1.1, 0.7), 1):Paint(0xFFF0C2):Turn(0, 0, 24), 1.1, 3.1, 0.9)
	return dress(make, all, 4, 0.1)
end

return kit
