--[[
	Home: what stands on the ranch for the eggs, in the craft of the Toon Meadows.

		toon/cradle        a wreath of straw; its pivot is on the ground
		toon/cradle_bed    the cushion in it, Home.FLOOR high, and flowers; same pivot
		toon/egg_paw_lit   a paw of white light, for a nest that is full; coloured when it is placed
		toon/egg_basket    a handful of straw for one egg on a card
		toon/cradle_band   the cloth around it with eight hollows for paw prints (Paws); same pivot
		toon/egg_eye       somebody looks out through a crack
		toon/forecast      the board with the weather; its pivot is on the ground, front +z; the picture is Home.SCREEN
		toon/forecast_coil      a spring, its foot at the pivot; on the board they stand at Home.COILS
		toon/forecast_sun       turned by hand around z, at Home.SUN
]]

local Paws = require(script.Parent.Paws)

type Any = any

local Home = { Recipes = {} }

Home.FLOOR = 0.62
Home.CRADLE = { "toon/cradle", "toon/cradle_bed", "toon/cradle_band" }
Home.SCREEN = { at = Vector3.new(0, 3.95, 0.42), size = Vector2.new(8.8, 5) }
Home.COILS = { Vector3.new(-2.9, 6.85, 0), Vector3.new(0, 7.05, 0), Vector3.new(2.9, 6.85, 0) }
Home.COIL = 1.5 -- how tall one is
Home.SUN = Vector3.new(5.15, 3.9, 0.55)

local TAU = 2 * math.pi

Home.Recipes["toon/cradle"] = function(make: Any)
	local Shape = make.Shape
	local nest = Shape.new()
	-- A wreath of straw, four strands wound around each other like a rope, and a thin one that lies on the grass.
	local COLOURS = { 0xFFD254, 0xFFE89C, 0xF2B93C, 0xFFDF78, 0xF7C94A }
	for strand = 1, 4 do
		local points = {}
		local count = 24
		for index = 1, count do
			local a = index / count * TAU
			local turn = a * 6 + strand / 4 * TAU
			local r = 2.24 + 0.2 * math.cos(turn) + 0.04 * math.sin(a * 5 + strand)
			points[index] = { math.cos(a) * r, 1.24 + 0.17 * math.sin(turn), math.sin(a) * r }
		end
		nest:Add(Shape.tube(points, 0.22, { closed = true, sides = 4, smooth = 1, colour = COLOURS[strand] }))
	end
	local foot = {}
	for index = 1, 14 do
		local a = index / 14 * TAU
		foot[index] = { math.cos(a) * 2.72, 0.1 + 0.03 * math.sin(a * 3), math.sin(a) * 2.72 }
	end
	nest:Add(Shape.tube(foot, 0.24, { closed = true, sides = 3, smooth = 1, colour = 0xF2B93C }))
	-- Ends that stick out of it.
	for index = 1, 10 do
		local a = index / 10 * TAU + 0.3 * math.sin(index * 3)
		local lean = math.sin(index * 7)
		nest:Add(Shape.tube({
			{ math.cos(a) * 2.3, 1.3, math.sin(a) * 2.3 },
			{
				math.cos(a + 0.22) * (2.86 + lean * 0.2),
				1.5 + lean * 0.24,
				math.sin(a + 0.22) * (2.86 + lean * 0.2),
			},
		}, { 0.12, 0.04 }, {
			sides = 3,
			smooth = 1,
			cap = "flat",
			colour = COLOURS[index % 5 + 1],
		}))
	end
	local pieces =
		make.Craft.toon(nest, { unit = 3.6, line = 0.06, strokes = 0, shine = false, shade = 0.26 })
	return pieces
end

Home.Recipes["toon/cradle_bed"] = function(make: Any)
	local Shape, c = make.Shape, make.colours
	local soft = Shape.lathe(
		{ { 0, 0.5 }, { 0.9, 0.53 }, { 1.5, 0.72 }, { 1.95, 1.05 }, { 2.05, 0.6 } },
		{ sides = 14, smooth = 1, colour = 0xFF9CC4 }
	)
	soft:Split(function(x, _, z)
		return math.sin(math.atan2(z, x) * 6)
	end, 0xFFC7DD)
	-- Flowers that somebody stuck between the straw.
	for index, colour in { 0xFFFFFF, c.accent, c.second, 0xFFE14D } do
		local a = ({ 0.42, 1.7, 3, 3.9 })[index] -- not over the prints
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
		soft:Add(flower, math.cos(a) * 2.5, 1.4, math.sin(a) * 2.5)
	end
	return { make.Craft.piece(soft:Shade({ contact = 0.2 }), "SmoothPlastic") }
end

Home.Recipes["toon/egg_paw_lit"] = function(make: Any)
	return { make.Craft.lamp(Paws.shape(make.Shape, 0xFFFFFF, 0.3), { depth = 0.6 }) }
end

Home.Recipes["toon/egg_basket"] = function(make: Any)
	local Shape = make.Shape
	local straw = Shape.new()
	for strand = 1, 3 do
		local points = {}
		for index = 1, 15 do
			local a = index / 15 * TAU
			local turn = a * 4 + strand / 3 * TAU
			local r = 1.42 + 0.2 * math.cos(turn)
			points[index] = { math.cos(a) * r, 0.34 + 0.2 * math.sin(turn), math.sin(a) * r }
		end
		straw:Add(Shape.tube(points, 0.24, {
			closed = true,
			sides = 4,
			smooth = 1,
			colour = ({ 0xFFD254, 0xFFE89C, 0xF2B93C })[strand],
		}))
	end
	return make.Craft.toon(straw, { unit = 2.4, line = 0.08, strokes = 0, shine = false, shade = 0.26 })
end

-- The cloth around it, with a hollow for each paw.
Home.Recipes["toon/cradle_band"] = function(make: Any)
	return make.Craft.pieces(
		make.Craft.toon(
			Paws.band(make.Shape),
			{ unit = 3.6, line = 0.06, strokes = 0, shine = false, shade = 0.16 }
		),
		{ make.Craft.piece(Paws.hollows(make.Shape), "SmoothPlastic") }
	)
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
