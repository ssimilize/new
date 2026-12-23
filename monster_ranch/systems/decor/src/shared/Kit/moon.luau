-- Decor of the Moon: stone, crystal, machines from somewhere else. What each does: src/client/Acts/moon.luau.
local Bits = require(script.Parent.Parent.Bits)

local GREY, PALE, NIGHT, VIOLET, MINT, GOLD, STEEL =
	0xA9AEC6, 0xE3E6F2, 0x2A2D52, 0x9B7BFF, 0x7DF0D0, 0xFFD66B, 0xC4CBE0
local CORAL = 0xFF7A8A

local function moon(make, shape, face, options)
	local o = options or {}
	local pieces = make.Craft.moon(shape, {
		unit = o.unit,
		seed = o.seed,
		craters = o.craters or 5,
		crater = o.crater,
		veins = o.veins or false,
		glow = o.glow or MINT,
		crystals = o.crystals or 0,
		dust = o.dust,
		facet = o.facet,
		fine = o.fine or 0.34,
	})
	if face then
		pieces[1].shape:Add(face)
	end
	if o.more then
		return make.Craft.pieces(pieces, { o.more })
	end
	return pieces
end

local function metal(make, shape, face, glow, options)
	shape:Shade()
	if face then
		shape:Add(face)
	end
	local pieces = { make.Craft.piece(shape, "SmoothPlastic", options or { reflectance = 0.08 }) }
	if glow then
		return make.Craft.pieces(pieces, { make.Craft.piece(glow, "Neon", { light = true }) })
	end
	return pieces
end

local function alien(Shape, colour, mood)
	local body = Shape.bunch({ { 0, 1.1, 0, 0.95 }, { 0, 2.3, 0, 1.15 } }, { detail = 2, colour = colour })
	body:Add(Bits.post(Shape, { 0, 3.2, 0 }, { 0.2, 4.1, 0 }, 0.09, colour, 5))
		:Add(Shape.ball(0.5, 1):Paint(GOLD), 0.2, 4.2, 0)
	for _, side in { -1, 1 } do
		body:Add(
			Shape.tube(
				{ { side * 0.8, 1.3, 0 }, { side * 1.4, 1.4, 0.2 }, { side * 1.6, 2.1, 0.3 } },
				0.2,
				{ sides = 5, smooth = 1, cap = "round", colour = colour }
			)
		)
	end
	return body, Bits.face(Shape, 1.35, { mood = mood }):Move(0, 2.35, 1.17)
end

return {
	-- Here the ground does not hold on to you.
	["moon/decor_float"] = function(make)
		local Shape = make.Shape
		local pad = Shape.lathe(
			{ { 0, 0.9 }, { 3, 0.9 }, { 4.2, 1.1 }, { 4.8, 0.5 }, { 4.6, 0 }, { 0, 0 } },
			{ sides = 14, colour = GREY }
		)
		local glow = Shape.tube(Bits.ring(14, 3.4, true), 0.2, { closed = true, sides = 4, colour = MINT })
			:Move(0, 1, 0)
		for i = 0, 2 do
			glow:Add(
				Shape.slab({ { -0.8, -0.3 }, { 0, 0.5 }, { 0.8, -0.3 }, { 0, 0.1 } }, 0.14, { colour = MINT })
					:Turn(-90, 0, 0),
				0,
				1,
				1.2 - i * 1.1
			)
		end
		local face =
			Bits.on(pad, Bits.face(Shape, 1.3, { mood = "wow", cheeks = false }), 0, 0.55, Shape.new(), 0.1)
		return moon(make, pad, face, { craters = 4, more = make.Craft.piece(glow, "Neon", { light = true }) })
	end,

	-- A rocket with a coin slot, and no idea where the real ones go.
	["moon/decor_rocket"] = function(make)
		local Shape = make.Shape
		local rocket = Shape.lathe(
			{ { 0, 7 }, { 0.8, 6.2 }, { 1.7, 4 }, { 1.8, 2 }, { 1.3, 0.3 }, { 0, 0.3 } },
			{ sides = 16, smooth = 1, colour = PALE }
		)
		rocket:Split(function(_, y)
			return y - 5.1
		end, CORAL)
		for i = 0, 3 do
			local a = i * 90 + 45
			rocket:Add(
				Shape.slab(
					{ { 1.1, 0.2 }, { 2.9, -0.7 }, { 2.7, 1.4 }, { 1.5, 2.6 } },
					0.35,
					{ round = 0.12, steps = 1, colour = CORAL }
				):Turn(0, a, 0)
			)
		end
		rocket:Add(
			Shape.box(Vector3.new(1.6, 0.4, 1.5), { round = 0.15, steps = 1, colour = VIOLET }),
			0,
			2.6,
			-2.1
		)
		local face = Shape.lathe({ { 0, 0.2 }, { 0.85, 0.2 }, { 1.05, 0 } }, { sides = 14, colour = GOLD })
			:Turn(90, 0, 0)
			:Move(0, 3.7, 1.62)
		face:Add(Bits.face(Shape, 1.15, { mood = "laugh", cheeks = false }), 0, 3.75, 1.86)
		return metal(make, rocket, face)
	end,
	["moon/decor_spring"] = function(make)
		local Shape = make.Shape
		local coil = {}
		for i = 0, 22 do
			local a = i / 22 * 4 * 2 * math.pi
			coil[i + 1] = { math.cos(a) * 1.1, 0.4 + i / 22 * 2.2, math.sin(a) * 1.1 }
		end
		local base = Shape.lathe(
			{ { 0, 0.6 }, { 1.9, 0.5 }, { 2.2, 0 }, { 0, 0 } },
			{ sides = 12, colour = VIOLET }
		)
		base:Add(Shape.tube(coil, 0.17, { sides = 5, smooth = 1, colour = STEEL }))
		return metal(make, base)
	end,

	-- Looks at whatever is most worth looking at. Often that is you.
	["moon/decor_scope"] = function(make)
		local Shape = make.Shape
		local legs = Shape.new()
		Bits.around(3, function(a)
			legs:Add(
				Bits.post(Shape, { 0, 4, 0 }, { math.cos(a) * 2.2, 0.2, math.sin(a) * 2.2 }, 0.22, VIOLET, 6)
			)
			legs:Add(
				Shape.ball(Vector3.new(0.9, 0.5, 0.9), 1):Paint(NIGHT),
				math.cos(a) * 2.2,
				0.25,
				math.sin(a) * 2.2
			)
		end, 0.5)
		legs:Add(Shape.ball(1.1, 2):Paint(GOLD), 0, 4.1, 0)
		return metal(make, legs)
	end,
	["moon/decor_scope_tube"] = function(make)
		-- Turns around the origin, looks along +z.
		local Shape = make.Shape
		local tube = Shape.lathe({
			{ 0, -3 },
			{ 0.55, -3 },
			{ 0.6, -1.2 },
			{ 0.85, -1.1 },
			{ 0.9, 1.4 },
			{ 1.25, 1.5 },
			{ 1.35, 3.2 },
			{ 1.1, 3.2 },
			{ 0, 2.6 },
		}, { sides = 14, colour = PALE }):Turn(90, 0, 0)
		tube:Split(function(_, _, z)
			return 0.25 - math.abs(z - 1.2)
		end, GOLD)
		local face = Bits.eye(Shape, 1.6, { look = { 0, 0 } }):Move(0, 0, 3.06)
		return metal(make, tube, face)
	end,

	-- Holes with somebody in them. They only want to say hello.
	["moon/decor_craters"] = function(make)
		local Shape = make.Shape
		local ground = Shape.lathe({ { 0, 1.1 }, { 4.4, 0.9 }, { 5.6, 0.3 }, { 5.8, 0 }, { 0, 0 } }, {
			sides = 16,
			colour = GREY,
			wave = function(a)
				return 1 + 0.05 * math.sin(a * 3)
			end,
		})
		for _, at in { { -2.6, 1.3 }, { 2.5, 1.5 }, { 0, -2.4 } } do
			ground:Add(
				Shape.tube(
					Bits.ring(9, 1.35, true),
					0.42,
					{ closed = true, smooth = 1, sides = 5, colour = PALE }
				),
				at[1],
				1,
				at[2]
			)
		end
		local dark = Shape.new()
		for _, at in { { -2.6, 1.3 }, { 2.5, 1.5 }, { 0, -2.4 } } do
			dark:Add(Bits.disc(Shape, 2.5, 2.5, 0x14162E, 10):Turn(-90, 0, 0), at[1], 1.14, at[2])
		end
		return moon(make, ground, dark, { craters = 3 })
	end,
	["moon/decor_alien1"] = function(make)
		local body, face = alien(make.Shape, MINT, "smile")
		return metal(make, body, face, nil, {})
	end,
	["moon/decor_alien2"] = function(make)
		local body, face = alien(make.Shape, 0xFFA3D0, "laugh")
		return metal(make, body, face, nil, {})
	end,
	["moon/decor_alien3"] = function(make)
		local body, face = alien(make.Shape, 0xFFC46B, "tongue")
		return metal(make, body, face, nil, {})
	end,

	-- Four crystals who play you a tune and want to hear it back.
	["moon/decor_echo"] = function(make)
		local Shape = make.Shape
		local base = Shape.lathe(
			{ { 0, 0.9 }, { 4.2, 0.7 }, { 5, 0 }, { 0, 0 } },
			{ sides = 14, colour = GREY }
		)
		local face = Bits.face(Shape, 1.7, { mood = "smile" }):Turn(-74, 0, 0):Move(0, 1, 2.6)
		return moon(make, base, face, { craters = 5 })
	end,
	["moon/decor_crystal"] = function(make)
		-- Stands on the origin; tinted.
		local Shape = make.Shape
		local crystal = Shape.lathe(
			{ { 0, 4 }, { 0.75, 2.9 }, { 0.95, 0.4 }, { 0.6, -0.3 }, { 0, -0.3 } },
			{ sides = 6, colour = 0xFFFFFF }
		)
		crystal:Add(
			Shape.lathe(
				{ { 0, 1.9 }, { 0.4, 1.3 }, { 0.5, -0.1 }, { 0, -0.2 } },
				{ sides = 5, colour = 0xE8E8FF }
			)
				:Turn(0, 20, 22),
			-0.8,
			0,
			0.2
		)
		return { make.Craft.piece(crystal, "Neon", { transparency = 0.12 }) }
	end,

	-- It has come a long way to pick somebody up, turn them round, and put them down again.
	["moon/decor_ufo"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local ship = Shape.lathe(
				{ { 0, 1.1 }, { 2.4, 1 }, { 5, 0 }, { 5.1, -0.35 }, { 3, -1 }, { 1.6, -1.4 }, { 0, -1.4 } },
				{ sides = 22, smooth = 1, colour = STEEL }
			)
			local glow = Shape.lathe(
				{ { 0, -1.42 }, { 1.4, -1.42 }, { 1.4, -1.6 }, { 0, -1.6 } },
				{ sides = 12, colour = MINT }
			)
			Bits.around(10, function(a, i)
				glow:Add(
					Shape.ball(0.7, 1):Paint(if i % 2 == 0 then CORAL else GOLD),
					math.cos(a) * 4.1,
					0.35,
					math.sin(a) * 4.1
				)
			end)
			local body, face = alien(Shape, MINT, "smile")
			ship:Add(body, 0, 0.6, 0)
			face:Move(0, 0.6, 0)
			face:Add(Shape.ball(0.01, 1))
			ship:Shade()
			ship:Add(face)
			local dome = Shape.lathe(
				{ { 0, 5.6 }, { 1.6, 5 }, { 2.4, 3.2 }, { 2.4, 1 } },
				{ sides = 14, smooth = 1, colour = 0xCFF6FF }
			)
			return make.Craft.pieces(
				{ make.Craft.piece(ship, "SmoothPlastic", { reflectance = 0.1 }) },
				{ make.Craft.piece(glow, "Neon", { light = true, blink = 1 }) },
				{ make.Craft.piece(dome, "SmoothPlastic", { transparency = 0.7, reflectance = 0.1 }) }
			)
		end,
	},
	["moon/decor_beam"] = function(make)
		-- From the origin down.
		local Shape = make.Shape
		return {
			make.Craft.piece(
				Shape.lathe({ { 1.3, 0 }, { 3, -8 } }, { sides = 14, open = true, colour = MINT }),
				"Neon",
				{ transparency = 0.75 }
			),
		}
	end,
	["moon/decor_ufo_pad"] = function(make)
		local Shape = make.Shape
		local pad = Shape.lathe(
			{ { 0, 0.5 }, { 2.9, 0.5 }, { 3.4, 0 }, { 0, 0 } },
			{ sides = 14, colour = GREY }
		)
		local ring = Shape.tube(
			Bits.ring(12, 2.4, true),
			0.14,
			{ closed = true, smooth = 1, sides = 4, colour = CORAL }
		):Move(0, 0.52, 0)
		return moon(make, pad, nil, { craters = 2, more = make.Craft.piece(ring, "Neon") })
	end,

	-- Drives round, collects stones, gives them names.
	["moon/decor_rover"] = function(make)
		local Shape = make.Shape
		local rover = Shape.box(Vector3.new(3.4, 1.2, 4.6), { round = 0.4, steps = 1, colour = PALE })
			:Move(0, 1.8, 0)
		for _, side in { -1, 1 } do
			for _, z in { -1.7, 0, 1.7 } do
				rover:Add(
					Shape.lathe({
						{ 0, 0.45 },
						{ 0.7, 0.45 },
						{ 0.95, 0.2 },
						{ 0.95, -0.2 },
						{ 0.7, -0.45 },
						{ 0, -0.45 },
					}, { sides = 9, colour = NIGHT }):Turn(0, 0, 90),
					side * 2,
					0.95,
					z
				)
			end
			rover:Add(
				Shape.box(Vector3.new(2.4, 0.14, 2), { colour = 0x4257B8 }):Turn(0, 0, side * 12),
				side * 2.3,
				3,
				-1
			)
		end
		rover:Add(Bits.post(Shape, { 0, 2.3, 1.2 }, { 0, 4.4, 1.4 }, 0.22, STEEL, 6))
		rover:Add(
			Shape.box(Vector3.new(2.3, 1.4, 1.3), { round = 0.4, steps = 1, colour = CORAL }),
			0,
			5,
			1.5
		)
		-- A basket with what it found.
		rover
			:Add(Shape.ball(1, 1, 2.6):Paint(GREY), -0.6, 2.7, -1.4)
			:Add(Shape.ball(0.8, 1, 2.6):Paint(VIOLET), 0.5, 2.65, -1.2)
		return metal(
			make,
			rover,
			Bits.face(Shape, 1.5, { mood = "smile", cheeks = false }):Move(0, 5.05, 2.2)
		)
	end,

	-- The proof. Take a piece; it grows back.
	["moon/decor_cheese"] = function(make)
		local Shape = make.Shape
		local wedge = Shape.slab(
			{ { -3.6, -2.4 }, { 3.6, -2.4 }, { 0, 3.8 } },
			2.8,
			{ round = 0.35, steps = 1, colour = GOLD }
		)
			:Turn(-90, 0, 0)
			:Move(0, 1.6, 0)
		local holes = Shape.new()
		for _, at in { { -2, 1.1, 2.42, 1.3 }, { 1.9, 2, 2.42, 1 }, { 0.6, 0.8, 2.42, 0.7 } } do
			holes:Add(Bits.disc(Shape, at[4], at[4], 0xC98F2A, 11), at[1], at[2], at[3] + 0.05)
		end
		for _, at in { { -0.8, 0.6, 1.2 }, { 1.4, 1.2, 0.8 }, { 0, -1.8, 0.8 } } do
			holes:Add(Bits.disc(Shape, at[3], at[3], 0xC98F2A, 10):Turn(-90, 0, 0), at[1], 3.06, at[2])
		end
		holes:Add(Bits.face(Shape, 1.7, { mood = "smile" }), 0.1, 1.95, 2.5)
		return moon(make, wedge, holes, { craters = 0 })
	end,
	["moon/decor_mouse"] = function(make)
		-- Looks out of the cheese; feet on the origin.
		local Shape = make.Shape
		local mouse = Shape.ball(Vector3.new(1.2, 1.3, 1.2), 2):Paint(STEEL):Move(0, 0.6, 0)
		mouse:Add(
			Shape.lathe({ { 0, 0.9 }, { 0.4, 0.3 }, { 0.5, 0 } }, { sides = 8, smooth = 1, colour = STEEL })
				:Turn(90, 0, 0),
			0,
			0.75,
			0.25
		)
		mouse:Add(Shape.ball(0.24, 1):Paint(CORAL), 0, 0.75, 1.15)
		for _, side in { -1, 1 } do
			mouse:Add(Shape.ball(Vector3.new(0.85, 0.85, 0.25), 2):Paint(STEEL), side * 0.55, 1.4, 0)
			mouse:Add(Bits.disc(Shape, 0.55, 0.55, 0xFFB3CC, 9), side * 0.55, 1.4, 0.15)
		end
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Bits.eye(Shape, 0.34, {}), side * 0.24, 1.02, 0.55)
		end
		return metal(make, mouse, face, nil, {})
	end,

	-- A net on a pole for shooting stars. What it catches shines all night.
	["moon/decor_catcher"] = function(make)
		local Shape = make.Shape
		local base = Shape.lathe(
			{ { 0, 1 }, { 1.2, 0.9 }, { 2.4, 0.2 }, { 2.5, 0 }, { 0, 0 } },
			{ sides = 12, colour = GREY }
		)
		base:Add(Bits.post(Shape, { 0, 0.6, 0 }, { 0, 7, 0 }, 0.28, VIOLET, 7))
		base:Add(
			Shape.tube(Bits.ring(12, 2, true), 0.24, { closed = true, smooth = 1, sides = 5, colour = GOLD }),
			0,
			9.2,
			0
		)
		base:Add(Bits.post(Shape, { 0, 6.8, 0 }, { 0, 7.4, 0 }, 0.4, GOLD, 7))
		Bits.around(8, function(a)
			base:Add(Shape.tube({
				{ math.cos(a) * 2, 9.2, math.sin(a) * 2 },
				{ math.cos(a) * 1.5, 7.9, math.sin(a) * 1.5 },
				{ 0, 7.2, 0 },
			}, 0.07, { sides = 3, smooth = 1, colour = PALE }))
		end)
		local face = Bits.on(base, Bits.face(Shape, 1.3, { mood = "wow" }), 0, 0.7, Shape.new(), 0.12)
		return moon(make, base, face, { craters = 2, unit = 5 })
	end,
	["moon/decor_star"] = function(make)
		local Shape = make.Shape
		local star =
			Shape.slab(Shape.Outline.star(5, 1.2, 0.62), 0.3, { puff = 0.4, rings = 2, colour = 0xF2B930 })
		star:Add(Bits.face(Shape, 0.9, { mood = "laugh" }), 0, 0, 0.62)
		return { make.Craft.piece(star, "Neon", { light = true }) }
	end,

	-- Three seats on their way round a small sun.
	["moon/decor_orbit"] = function(make)
		local Shape = make.Shape
		local base = Shape.lathe(
			{ { 0, 1.2 }, { 1.2, 1 }, { 2.8, 0.2 }, { 3, 0 }, { 0, 0 } },
			{ sides = 12, colour = GREY }
		)
		base:Add(Bits.post(Shape, { 0, 0.8, 0 }, { 0, 8, 0 }, 0.36, STEEL, 7))
		local sun = Shape.ball(2.6, 2):Paint(0xF2A930):Move(0, 9.2, 0)
		return moon(
			make,
			base,
			nil,
			{ craters = 3, unit = 5, more = make.Craft.piece(sun, "Neon", { light = true }) }
		)
	end,
	["moon/decor_orbit_arms"] = function(make)
		-- Turns around y at the origin; the seats hang four studs out.
		local Shape = make.Shape
		local arms = Shape.lathe(
			{ { 0, 0.4 }, { 0.8, 0.3 }, { 0.8, -0.3 }, { 0, -0.4 } },
			{ sides = 10, colour = GOLD }
		)
		for i, colour in { MINT, CORAL, VIOLET } do
			local a = i / 3 * 2 * math.pi
			local x, z = math.cos(a) * 4.4, math.sin(a) * 4.4
			arms:Add(Bits.post(Shape, { 0, 0, 0 }, { x, 0.5, z }, 0.18, STEEL, 5))
			arms:Add(Bits.post(Shape, { x, 0.5, z }, { x, -3.4, z }, 0.09, PALE, 4))
			arms:Add(
				Shape.lathe(
					{ { 0, -0.5 }, { 0.9, -0.4 }, { 1.3, 0.5 }, { 1.1, 0.5 }, { 0, -0.1 } },
					{ sides = 11, smooth = 1, colour = colour }
				),
				x,
				-3.9,
				z
			)
			-- A ring, like Saturn's.
			arms:Add(
				Shape.lathe({ { 1.35, 0.08 }, { 1.9, 0 }, { 1.35, -0.08 } }, { sides = 14, colour = GOLD })
					:Turn(12, 0, 10),
				x,
				-3.8,
				z
			)
		end
		return metal(make, arms)
	end,

	-- Say something into it. It says it back, but bigger.
	["moon/decor_dish"] = function(make)
		local Shape = make.Shape
		local base = Shape.lathe(
			{ { 0, 2.6 }, { 0.7, 2.4 }, { 1, 1 }, { 2.4, 0.4 }, { 2.6, 0 }, { 0, 0 } },
			{ sides = 12, colour = GREY }
		)
		return moon(make, base, nil, { craters = 3 })
	end,
	["moon/decor_dish_head"] = function(make)
		-- Turns around the origin, listens along +z.
		local Shape = make.Shape
		local dish = Shape.lathe(
			{ { 0, 0 }, { 1.8, 0.35 }, { 3.6, 1.7 }, { 3.8, 1.8 }, { 3.5, 1.4 }, { 1.8, -0.1 }, { 0, -0.5 } },
			{ sides = 18, smooth = 1, colour = PALE }
		):Turn(90, 0, 0)
		dish:Paint(function(x, y, _, _, _, _, colour)
			local r = math.sqrt(x * x + y * y)
			return if r > 2.9 then VIOLET else colour
		end)
		dish:Add(Bits.post(Shape, { 0, 0, 0.2 }, { 0, 0, 2.6 }, 0.12, STEEL, 5))
		local face = Bits.face(Shape, 2, { mood = "wow" }):Move(0, 0.6, 0.85)
		local tip = Shape.ball(0.7, 1):Paint(CORAL):Move(0, 0, 2.8)
		return metal(make, dish, face, tip)
	end,

	-- Helmets for everyone who is going up. Or only as far as the pond.
	["moon/decor_helmets"] = function(make)
		local Shape = make.Shape
		local rack = Shape.box(Vector3.new(7, 0.8, 2.6), { round = 0.3, steps = 1, colour = VIOLET })
			:Move(0, 0.4, 0)
		for i = -1, 1 do
			rack:Add(
				Bits.post(
					Shape,
					{ i * 2.2, 0.6, 0 },
					{ i * 2.2, 2.4 + 0.5 * (1 - math.abs(i)), 0 },
					0.24,
					STEEL,
					6
				)
			)
		end
		-- The flag nobody else may put up.
		rack:Add(Bits.post(Shape, { 3.9, 0, 0 }, { 3.9, 6.4, 0 }, 0.12, STEEL, 5))
		rack:Add(Shape.sheet(1, 1, {
			cells = { 5, 1 },
			thick = 0.12,
			colour = CORAL,
			at = function(u, v)
				return 3.95 + u * 2.6, 6.3 - v * 1.7, 0.22 * math.sin(u * 6)
			end,
		}))
		return metal(
			make,
			rack,
			Bits.face(Shape, 0.9, { mood = "smile", cheeks = false }):Move(-0.1, 0.42, 1.36)
		)
	end,
	["moon/decor_helmet"] = function(make)
		-- Sits on a head whose top is at the origin plus one.
		local Shape = make.Shape
		local shell = Shape.ball(2.5, 3):Paint(0xFFFFFF)
		shell:Add(
			Shape.lathe(
				{ { 0.8, -1 }, { 1.05, -1.05 }, { 1.05, -1.3 }, { 0.8, -1.3 } },
				{ sides = 14, colour = STEEL }
			)
		)
		for _, side in { -1, 1 } do
			shell:Add(
				Shape.lathe({ { 0, 0.25 }, { 0.45, 0.2 }, { 0.5, 0 } }, { sides = 9, colour = CORAL })
					:Turn(0, 0, -side * 90),
				side * 1.2,
				0,
				0
			)
		end
		local visor = Shape.ball(Vector3.new(2.1, 1.6, 1.5), 2):Paint(0x2A2D52):Move(0, 0.1, 0.62)
		return {
			make.Craft.piece(shell, "SmoothPlastic"),
			make.Craft.piece(visor, "SmoothPlastic", { reflectance = 0.3 }),
		}
	end,
}
