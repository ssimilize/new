--[[
	Rides, the things: a washing line between two polite posts, what hangs on it, and the start and the finish of a race.
	Fronts are +z.
]]

local CREAM, WOOD, GOLD, RED, INK = 0xFFF6DC, 0xD9954F, 0xFFD23F, 0xFF5A5F, 0x2A2140
local BLUE, PINK, GREEN, WHITE = 0x4FC3FF, 0xFF8FC6, 0x6CDD4C, 0xFFFFFF

local recipes: { [string]: any } = {}

local function thing(name: string, unit: number, build: (any) -> any)
	recipes["toon/" .. name] = function(make)
		return make.Craft.toon(build(make.Shape), { unit = unit, strokes = 0 })
	end
end

local function eyes(Shape: any, shape: any, wide: number, y: number, z: number, size: number)
	for _, side in { -1, 1 } do
		shape:Add(Shape.ball(Vector3.new(size, size * 1.25, size * 0.5), 2):Paint(INK), side * wide, y, z)
		shape:Add(
			Shape.ball(Vector3.new(size, size, size) * 0.36, 1):Paint(WHITE):Minor(),
			side * wide + size * 0.16,
			y + size * 0.3,
			z + size * 0.22
		)
	end
end

-- Its rope is tied at the origin; the pole goes 34 down, so it can stretch as high as it likes.
thing("ride_post", 4, function(Shape)
	local post = Shape.tube(
		{ { 0, -34, 0 }, { 0.1, -8, 0 }, { 0, 0.6, 0 } },
		0.55,
		{ sides = 7, colour = WOOD, cap = "round" }
	)
	post:Add(Shape.ball(Vector3.new(2.7, 2.5, 2.3), 3):Paint(GOLD), 0, 1.5, 0)
	eyes(Shape, post, 0.52, 1.7, 1.08, 0.5)
	post:Add(Shape.tube({ { -0.45, 1, 1.12 }, { 0, 0.78, 1.18 }, { 0.45, 1, 1.12 } }, 0.1, {
		sides = 4,
		smooth = 2,
		colour = INK,
	}))
	post:Add(Shape.lathe({ { 0, 1.6 }, { 1, 0, true }, { 0, 0 } }, { sides = 8, colour = RED }), 0, 2.5, 0)
	for _, side in { -1, 1 } do
		post:Add(Shape.ball(Vector3.new(0.6, 0.4, 0.3), 1):Paint(PINK):Minor(), side * 0.95, 1.15, 0.95)
	end
	return post
end)

-- 28 long, its middle hangs 1.6 lower than its ends.
thing("ride_rope", 6, function(Shape)
	local points = {}
	for index = 0, 6 do
		local u = index / 3 - 1
		points[index + 1] = { u * 14, -1.6 * (1 - u * u), 0 }
	end
	return Shape.tube(points, 0.16, { sides = 4, smooth = 1, colour = CREAM })
end)

local function pegs(Shape: any, shape: any, wide: number)
	for _, side in { -1, 1 } do
		shape:Add(Shape.box(Vector3.new(0.28, 0.9, 0.5), { colour = WOOD }):Minor(), side * wide, 0.05, 0)
	end
end

-- What hangs there hangs from the origin.
thing("ride_pants", 3, function(Shape)
	local pants = Shape.slab({
		{ -1.7, 0 },
		{ -1.95, -3.4 },
		{ -0.35, -3.5 },
		{ 0, -1.7 },
		{ 0.35, -3.5 },
		{ 1.95, -3.4 },
		{ 1.7, 0 },
	}, 0.7, { puff = 0.4, colour = RED })
	for _, at in { { -1, -0.9 }, { 0.9, -1.3 }, { -1.2, -2.5 }, { 1.15, -2.7 } } do
		pants:Add(Shape.ball(Vector3.new(0.6, 0.6, 0.24), 2):Paint(WHITE):Minor(), at[1], at[2], 0.36)
	end
	pants:Add(Shape.box(Vector3.new(3.5, 0.45, 0.85), { colour = CREAM }), 0, -0.15, 0)
	pegs(Shape, pants, 1.3)
	return pants
end)

thing("ride_sock", 3, function(Shape)
	local sock = Shape.tube(
		{ { 0, 0, 0 }, { 0, -2, 0 }, { 0.15, -3, 0 }, { 1.3, -3.5, 0 } },
		0.62,
		{ sides = 7, smooth = 2, cap = "round", colour = BLUE }
	)
	sock:Split(function(_, y)
		return math.sin(y * 4.2)
	end, WHITE)
	pegs(Shape, sock, 0.2)
	return sock
end)

thing("ride_shirt", 3, function(Shape)
	local shirt = Shape.slab({
		{ -1.2, 0 },
		{ -2.6, -1 },
		{ -2, -2 },
		{ -1.3, -1.5 },
		{ -1.4, -3.6 },
		{ 1.4, -3.6 },
		{ 1.3, -1.5 },
		{ 2, -2 },
		{ 2.6, -1 },
		{ 1.2, 0 },
	}, 0.6, { puff = 0.35, colour = GOLD })
	eyes(Shape, shirt, 0.5, -1.8, 0.35, 0.4)
	shirt:Add(Shape.tube({ { -0.6, -2.5, 0.38 }, { 0, -2.85, 0.4 }, { 0.6, -2.5, 0.38 } }, 0.12, {
		sides = 4,
		smooth = 2,
		colour = INK,
	}))
	pegs(Shape, shirt, 0.95)
	return shirt
end)

thing("ride_cap", 3, function(Shape)
	-- A sleeping cap: long, soft, with a bobble.
	local cap = Shape.tube(
		{ { 0, 0, 0 }, { 0.1, -1.3, 0 }, { -0.2, -2.6, 0 }, { 0.5, -3.8, 0 } },
		function(share)
			return 1.15 - 0.95 * share
		end,
		{ sides = 8, smooth = 2, cap = "round", colour = 0xB78BFF }
	)
	cap:Add(Shape.ball(Vector3.new(1.1, 1.1, 1.1), 2):Paint(WHITE), 0.7, -4.2, 0)
	cap:Add(Shape.tube({ { -1.2, 0, 0 }, { 1.2, 0, 0 } }, 0.42, { sides = 6, cap = "round", colour = WHITE }))
	pegs(Shape, cap, 0.7)
	return cap
end)

-- The sign at the start: a snail in a hurry on a board, and a chequered flag. Stands on the origin.
thing("ride_sign", 5, function(Shape)
	local sign = Shape.tube({ { 0, 0, 0 }, { 0.1, 3, 0 } }, 0.32, { sides = 6, colour = WOOD })
	sign:Add(
		Shape.box(Vector3.new(4.6, 3.1, 0.5), { round = 0.18, steps = 1, cells = 1, colour = WOOD })
			:Turn(0, 0, 3),
		0,
		4.2,
		0
	)
	sign:Add(Shape.box(Vector3.new(3.9, 2.4, 0.4), { colour = CREAM }):Turn(0, 0, 3), 0, 4.2, 0.14)
	local shell = Shape.ball(Vector3.new(1.7, 1.6, 0.6), 3):Paint(PINK)
	sign:Add(shell, -0.35, 4.35, 0.42)
	sign:Add(
		Shape.tube(
			{ { -0.75, 4.3, 0.75 }, { -0.35, 4.75, 0.78 }, { 0, 4.3, 0.78 }, { -0.4, 4.1, 0.78 } },
			0.1,
			{
				sides = 4,
				smooth = 2,
				colour = RED,
			}
		)
			:Minor()
	)
	sign:Add(Shape.tube({ { -1.3, 3.5, 0.42 }, { 0.5, 3.5, 0.42 }, { 1, 4.5, 0.42 } }, 0.34, {
		sides = 6,
		smooth = 2,
		cap = "round",
		colour = GREEN,
	}))
	eyes(Shape, sign, 0.24, 4.75, 0.72, 0.26)
	return sign
end)

-- A flag in squares on a pole, for both ends of the finish. The cloth points to +x.
thing("ride_flag", 5, function(Shape)
	local flag = Shape.tube({ { 0, 0, 0 }, { 0, 9, 0 } }, 0.26, { sides = 6, colour = WOOD })
	flag:Add(Shape.ball(Vector3.new(0.9, 0.9, 0.9), 2):Paint(GOLD), 0, 9.2, 0)
	for column = 0, 3 do
		for row = 0, 2 do
			flag:Add(
				Shape.box(
					Vector3.new(1, 0.95, 0.16),
					{ colour = if (column + row) % 2 == 0 then INK else WHITE }
				),
				0.7 + column,
				6.4 + row * 0.95,
				0.35 * math.sin(column * 1.3)
			)
		end
	end
	return flag
end)

return recipes
