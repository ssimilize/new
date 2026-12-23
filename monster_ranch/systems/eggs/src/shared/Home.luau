--[[
	Home: what stands on the ranch for the eggs, in the craft of the Toon Meadows.

		toon/cradle        a nest of straw with a cushion; its pivot is on the ground, the hollow is Home.FLOOR high
		toon/egg_eye       somebody looks out through a crack
		toon/forecast      the board with the weather; its pivot is on the ground, front +z; the picture is Home.SCREEN
		toon/forecast_coil      a spring, its foot at the pivot; on the board they stand at Home.COILS
		toon/forecast_sun       turned by hand around z, at Home.SUN
]]

type Any = any

local Home = { Recipes = {} }

Home.FLOOR = 0.62
Home.SCREEN = { at = Vector3.new(0, 3.95, 0.42), size = Vector2.new(8.8, 5) }
Home.COILS = { Vector3.new(-2.9, 6.85, 0), Vector3.new(0, 7.05, 0), Vector3.new(2.9, 6.85, 0) }
Home.COIL = 1.5 -- how tall one is
Home.SUN = Vector3.new(5.15, 3.9, 0.55)

local TAU = 2 * math.pi

Home.Recipes["toon/cradle"] = function(make: Any)
	local Shape, c = make.Shape, make.colours
	local nest = Shape.new()
	-- A bundle of straw, wound around a few times, no strand on top of the other.
	for row = 1, 5 do
		local points = {}
		local count = 10
		for index = 1, count do
			local a = index / count * TAU + row * 0.5
			local r = 1.95 + (if row % 2 == 0 then 0.32 else 0) + 0.09 * math.sin(a * 3 + row * 2)
			points[index] =
				{ math.cos(a) * r, 0.02 + row * 0.2 + 0.1 * math.sin(a * 2 + row * 1.7), math.sin(a) * r }
		end
		nest:Add(Shape.tube(points, 0.21, {
			closed = true,
			sides = 4,
			smooth = 1,
			colour = ({ 0xE9B24A, 0xFFD977, 0xF2C04F, 0xFFE59A, 0xFFD35E })[row],
		}))
	end
	-- Ends that stick out all around.
	for index = 1, 22 do
		local a = index / 22 * TAU + 0.35 * math.sin(index * 3)
		local lean = math.sin(index * 7)
		local low = 0.35 + 0.35 * (index % 3) / 2
		nest:Add(Shape.tube({
			{ math.cos(a) * 2, low, math.sin(a) * 2 },
			{
				math.cos(a + 0.2) * (2.75 + lean * 0.25),
				low + 0.35 + lean * 0.35,
				math.sin(a + 0.2) * (2.75 + lean * 0.25),
			},
		}, { 0.09, 0.03 }, {
			sides = 3,
			smooth = 1,
			cap = "flat",
			colour = if index % 2 == 0 then 0xFFE59A else 0xF2C04F,
		}))
	end
	local pieces = make.Craft.toon(nest, { unit = 3.6, line = 0.07, strokes = 0, shine = false })
	-- The cushion.
	local soft = Shape.lathe(
		{ { 0, 0.5 }, { 0.9, 0.53 }, { 1.5, 0.72 }, { 1.95, 1.05 }, { 2.05, 0.6 } },
		{ sides = 14, smooth = 1, colour = 0xFF9CC4 }
	)
	soft:Split(function(x, _, z)
		return math.sin(math.atan2(z, x) * 6)
	end, 0xFFC7DD)
	-- Flowers that somebody stuck between the straw.
	for index, colour in { 0xFFFFFF, c.accent, c.second, 0xFFE14D } do
		local a = index * 1.55 + 0.4
		local flower = Shape.new()
		for leaf = 0, 4 do
			local b = leaf / 5 * TAU
			flower:Add(
				Shape.ball(Vector3.new(0.34, 0.34, 0.14), 1):Paint(colour),
				math.cos(b) * 0.25,
				math.sin(b) * 0.25,
				0
			)
		end
		flower:Add(
			Shape.ball(Vector3.new(0.28, 0.28, 0.22), 1):Paint(if index == 4 then c.accent else 0xFFD23F),
			0,
			0,
			0.08
		)
		flower:Turn(-28, 90 - math.deg(a), 0)
		soft:Add(flower, math.cos(a) * 2.42, 0.74, math.sin(a) * 2.42)
	end
	return make.Craft.pieces(pieces, { make.Craft.piece(soft:Shade({ contact = 0.2 }), "SmoothPlastic") })
end

Home.Recipes["toon/egg_eye"] = function(make: Any)
	local Shape = make.Shape
	-- A dark hole with a ragged edge, and a big eye in it. Looks to +z.
	local hole = {}
	for index = 0, 10 do
		local a = index / 11 * TAU
		local r = if index % 2 == 0 then 0.62 else 0.46
		hole[index + 1] = { math.cos(a) * r, math.sin(a) * r }
	end
	local eye = Shape.slab(hole, 0.08, { colour = 0x1A1020 })
	eye:Add(Shape.ball(Vector3.new(0.72, 0.8, 0.26), 2):Paint(0xFFFFFF), 0, 0, 0.02)
	eye:Add(Shape.ball(Vector3.new(0.42, 0.5, 0.14), 2):Paint(0x2A1036), 0.04, 0.02, 0.12)
	eye:Add(Shape.ball(Vector3.new(0.15, 0.17, 0.08), 1):Paint(0xFFFFFF), 0.13, 0.13, 0.19)
	return { make.Craft.piece(eye:Calm(0.8), "SmoothPlastic") }
end

Home.Recipes["toon/forecast"] = function(make: Any)
	local Shape = make.Shape
	local WOOD, DARK = 0xE8A65A, 0xC98242
	local board = Shape.new()
	-- Two crooked legs that somebody hammered into the grass.
	for _, side in { -1, 1 } do
		board:Add(
			Shape.tube(
				{ { side * 3.5, -0.3, -0.3 }, { side * 3.2, 1.6, -0.25 }, { side * 3.35, 6.3, -0.25 } },
				{ 0.48, 0.4, 0.36 },
				{ sides = 5, smooth = 1, colour = DARK }
			)
		)
	end
	-- The frame: a fat plank with soft corners, a bit wider on top.
	local frame = Shape.box(Vector3.new(10.2, 6.1, 0.7), { round = 0.3, steps = 1, colour = WOOD })
	frame:Taper(1.04, 0.97)
	board:Add(frame, 0, 3.95, 0)
	board:Add(Shape.box(Vector3.new(9, 5.2, 0.2), { colour = 0x2C5FC4 }), 0, 3.95, 0.29)
	-- A little roof of cloud, so that the weather has something to sit on.
	for index, ball in
		{
			{ -4.1, 6.9, 1.5 },
			{ -2.6, 7.05, 1.8 },
			{ -0.95, 7.2, 2 },
			{ 0.9, 7.2, 2 },
			{ 2.6, 7.05, 1.8 },
			{ 4.1, 6.9, 1.5 },
		}
	do
		board:Add(
			Shape.ball(Vector3.new(ball[3] * 1.15, ball[3] * 0.72, 1.35), 2)
				:Paint(if index % 2 == 0 then 0xFFFFFF else 0xE6F4FF),
			ball[1],
			ball[2] - 0.15,
			0
		)
	end
	board:Shade({ contact = 0.2 })
	return make.Craft.toon(board, { unit = 5, line = 0.09, strokes = 0, shine = false })
end

Home.Recipes["toon/forecast_coil"] = function(make: Any)
	local Shape = make.Shape
	local points = {}
	for index = 0, 15 do
		local u = index / 15
		local a = u * 3 * TAU
		points[index + 1] = { math.cos(a) * 0.36, u * Home.COIL, math.sin(a) * 0.36 }
	end
	return {
		make.Craft.piece(
			Shape.tube(points, 0.09, { sides = 4, smooth = 1, colour = 0xFF6B70 }),
			"SmoothPlastic"
		),
	}
end

Home.Recipes["toon/forecast_sun"] = function(make: Any)
	local Shape = make.Shape
	-- A sun to turn by its rays; its face stays friendly upside down.
	local rays = {}
	for index = 0, 17 do
		local a = index / 18 * TAU
		local r = if index % 2 == 0 then 1.25 else 0.82
		rays[index + 1] = { math.cos(a) * r, math.sin(a) * r }
	end
	local sun = Shape.slab(rays, 0.26, { colour = 0xFF9A2E })
	sun:Add(Shape.ball(Vector3.new(1.6, 1.6, 0.55), 2):Paint(0xFFD84A), 0, 0, 0.12)
	for _, side in { -1, 1 } do
		sun:Add(Shape.ball(Vector3.new(0.2, 0.3, 0.12), 1):Paint(0x2B1E3C):Minor(), side * 0.27, 0.12, 0.38)
		sun:Add(Shape.ball(Vector3.new(0.26, 0.16, 0.1), 1):Paint(0xFF8A7A):Minor(), side * 0.48, -0.1, 0.33)
	end
	sun:Add(Shape.ball(Vector3.new(0.26, 0.15, 0.1), 1):Paint(0x2B1E3C):Minor(), 0, -0.16, 0.39)
	return make.Craft.toon(sun, { unit = 2, line = 0.08, strokes = 0, shine = false })
end

return Home
