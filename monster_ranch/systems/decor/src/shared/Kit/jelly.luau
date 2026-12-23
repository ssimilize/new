-- Decor of Jelly Lagoon: clear, round, wet, with something to see inside. What each does: src/client/Acts/jelly.luau.
local Bits = require(script.Parent.Parent.Bits)

local TEAL, PINK, LIME, LEMON, GRAPE = 0x25E0D0, 0xFF4FA0, 0x9CFF5E, 0xFFD84D, 0x9A6BFF
local CREAM = 0xFFF3FA

-- Jelly, and what is solid on it or in it: faces, sticks, cherries.
local function jelly(make, shape, solid, options)
	local pieces = make.Craft.jelly(shape, options)
	if solid then
		return make.Craft.pieces(pieces, { make.Craft.piece(solid, "SmoothPlastic") })
	end
	return pieces
end

local function drop(Shape, r, h, colour, sides)
	return Shape.lathe({
		{ 0, 0 },
		{ r * 0.82, 0 },
		{ r, h * 0.18 },
		{ r * 0.88, h * 0.55 },
		{ r * 0.5, h * 0.92 },
		{ 0, h },
	}, { sides = sides or 12, smooth = 2, colour = colour })
end

local function bear(colour, belly, mood)
	return function(make)
		local Shape = make.Shape
		local body = Shape.ball(Vector3.new(2.3, 2.5, 1.9), 3):Paint(colour):Move(0, 1.5, 0)
		body:Add(Shape.ball(Vector3.new(2.3, 2, 1.9), 3):Paint(colour), 0, 3.3, 0.05)
		for _, side in { -1, 1 } do
			body:Add(Shape.ball(Vector3.new(0.8, 0.85, 0.55), 2):Paint(colour), side * 0.85, 4.25, 0)
			body:Add(
				Shape.ball(Vector3.new(0.85, 1.4, 0.85), 2):Paint(colour):Turn(-50, 0, side * 30),
				side * 1.05,
				1.9,
				0.75
			)
			body:Add(Shape.ball(Vector3.new(1.05, 0.95, 1.5), 2):Paint(colour), side * 0.7, 0.45, 0.75)
		end
		local solid = Shape.new()
		solid:Add(Bits.face(Shape, 1.35, { mood = mood, cheeks = false }), 0, 3.35, 1.06)
		solid:Add(Bits.disc(Shape, 1.1, 1.2, belly, 10), 0, 1.6, 0.98)
		return jelly(make, body, solid, { unit = 3, bubbles = 3, gloss = 2 })
	end
end

return {
	-- A pudding as big as a pony. It never quite stops wobbling.
	["jelly/decor_pudding"] = function(make)
		local Shape = make.Shape
		local pudding = Shape.lathe(
			{ { 0, 0 }, { 4.2, 0 }, { 4.5, 0.5 }, { 4, 2.2 }, { 3.2, 3.9 }, { 2.8, 4.3 }, { 0, 4.4 } },
			{
				sides = 24,
				smooth = 1,
				colour = LEMON,
				wave = function(a, t)
					return 1 + 0.05 * math.sin(a * 8) * math.sin(math.min(1, t * 1.4) * math.pi)
				end,
			}
		)
		local solid = Bits.on(pudding, Bits.face(Shape, 3, { mood = "laugh" }), 0, 2.2, Shape.new(), 0.18)
		-- Caramel runs down.
		local caramel = Shape.lathe(
			{ { 0, 0.32 }, { 2.6, 0.24 }, { 3.15, -0.1 }, { 2.9, -0.35 }, { 0, -0.1 } },
			{
				sides = 20,
				colour = 0xC8642A,
				wave = function(a)
					return 1 + 0.06 * math.sin(a * 7)
				end,
			}
		)
		Bits.around(7, function(a, i)
			local long = 0.8 + 0.5 * (i % 3)
			caramel:Add(
				Shape.ball(Vector3.new(0.9, long * 1.7, 0.6), 1)
					:Paint(0xC8642A)
					:Turn(-20, 90 - math.deg(a), 0),
				math.cos(a) * 3.15,
				-long * 0.5,
				math.sin(a) * 3.15
			)
		end, 0.35)
		solid:Add(caramel:Soft(180), 0, 4.35, 0)
		return jelly(make, pudding, solid, { unit = 7, glow = 0xFF9F2E, bubbles = 5, gloss = 3 })
	end,
	["jelly/decor_cherry"] = function(make)
		local Shape = make.Shape
		local cherry = Shape.ball(Vector3.new(2, 1.8, 2), 3):Paint(0xFF2E55):Move(0, 0.9, 0)
		local solid = Shape.tube(
			{ { 0, 1.6, 0 }, { 0.2, 2.6, 0 }, { 0.8, 3.4, 0 } },
			0.13,
			{ sides = 5, smooth = 1, colour = 0x3FBF62 }
		)
		solid:Add(Bits.face(Shape, 0.95, { mood = "smile", cheeks = false }), 0, 0.95, 1.04)
		return jelly(make, cherry, solid, { unit = 2, bubbles = 0, gloss = 2 })
	end,

	-- A whale who breathes bubbles.
	["jelly/decor_whale"] = function(make)
		local Shape = make.Shape
		local body = Shape.bunch(
			{ { 0, 2.6, 0.6, 2.9 }, { 0, 2.2, -2.4, 2 }, { 0, 2.3, -4.1, 1.15 } },
			{ detail = 2, colour = TEAL }
		)
		body:Flat(0.1)
		for _, side in { -1, 1 } do
			body:Add(
				Shape.ball(Vector3.new(2.6, 0.7, 1.5), 2):Paint(TEAL):Turn(0, side * 24, side * -14),
				side * 3,
				1.4,
				0.6
			)
			body:Add(
				Shape.ball(Vector3.new(2.6, 0.7, 1.5), 2):Paint(TEAL):Turn(0, side * 38, side * 26),
				side * 1.1,
				3.9,
				-5.4
			)
		end
		body:Add(
			Shape.tube(
				{ { 0, 2.3, -4 }, { 0, 3, -5 }, { 0, 3.8, -5.4 } },
				0.65,
				{ sides = 7, smooth = 1, cap = "round", colour = TEAL }
			)
		)
		local solid = Shape.new()
		for _, side in { -1, 1 } do
			Bits.on(body, Bits.eye(Shape, 1, { look = { -side * 0.3, 0.2 } }), side * 1.55, 2.9, solid, 0.2)
			Bits.on(body, Bits.disc(Shape, 0.9, 0.55, Bits.CHEEK, 9), side * 1.95, 2.1, solid, 0.2)
		end
		Bits.on(
			body,
			Bits.line(Shape, { { -1.3, 0.35 }, { 0, -0.25 }, { 1.3, 0.35 } }, 0.16),
			0,
			2,
			solid,
			0.25
		)
		solid:Add(
			Shape.tube(Bits.ring(10, 0.55, true), 0.2, { closed = true, sides = 5, colour = CREAM }),
			0,
			5.5,
			0.4
		)
		return jelly(make, body, solid, { unit = 7, glow = 0x2E9BFF, bubbles = 6 })
	end,

	-- A jellyfish who carries four little ones round and round.
	["jelly/decor_carousel"] = function(make)
		local Shape = make.Shape
		local base = Shape.lathe(
			{ { 0, 0.9 }, { 5, 0.85 }, { 5.6, 0.5 }, { 5.5, 0 }, { 0, 0 } },
			{ sides = 24, smooth = 1, colour = GRAPE }
		)
		local solid = Shape.new()
		Bits.around(10, function(a, i)
			solid:Add(
				Shape.ball(0.7, 1):Paint(if i % 2 == 0 then LEMON else CREAM),
				math.cos(a) * 5.4,
				0.75,
				math.sin(a) * 5.4
			)
		end)
		solid:Add(Bits.post(Shape, { 0, 0.4, 0 }, { 0, 8.6, 0 }, 0.42, CREAM, 8))
		solid:Add(
			Shape.tube(
				{ { 0.42, 1, 0 }, { 0, 2.6, 0.42 }, { -0.42, 4.2, 0 }, { 0, 5.8, -0.42 }, { 0.42, 7.4, 0 } },
				0.18,
				{ sides = 4, smooth = 2, colour = PINK }
			)
		)
		return jelly(make, base, solid, { unit = 6, bubbles = 4, core = 0.3 })
	end,
	["jelly/decor_carousel_top"] = {
		landmark = true,
		make = function(make)
			-- Its middle on the pole, at the origin; the seats hang from it.
			local Shape = make.Shape
			local bell = Shape.lathe({
				{ 0, 3.2 },
				{ 2.6, 2.7 },
				{ 4.6, 1.2 },
				{ 5.2, -0.3 },
				{ 4.8, -0.7 },
				{ 3.6, -0.1 },
				{ 0, 0.4 },
			}, {
				sides = 24,
				smooth = 1,
				colour = PINK,
				wave = function(a, t)
					return 1 + 0.05 * t * math.sin(a * 8)
				end,
			})
			local solid = Shape.new()
			for _, turn in { 0, 180 } do
				solid:Add(
					Bits.on(bell, Bits.face(Shape, 3, { mood = "smile" }), 0, 0.95, Shape.new(), 0.25)
						:Turn(0, turn, 0)
				)
			end
			for i, colour in { TEAL, LIME, LEMON, GRAPE } do
				local a = (i - 0.5) * math.pi / 2
				local x, z = math.cos(a) * 3.9, math.sin(a) * 3.9
				local seat = Shape.new()
				seat:Add(
					Shape.lathe(
						{ { 0, 1.5 }, { 1.1, 1.1 }, { 1.45, 0 }, { 1.1, -0.2 }, { 0, 0.1 } },
						{ sides = 10, smooth = 1, colour = colour }
					)
				)
				bell:Add(seat, x, -5.6, z)
				solid:Add(Bits.post(Shape, { x, -4.2, z }, { x, 0, z }, 0.14, CREAM, 5))
				solid:Add(
					Bits.face(Shape, 1.2, { mood = "laugh", cheeks = false }):Turn(-14, 90 - math.deg(a), 0),
					x + math.cos(a) * 1.4,
					-5.05,
					z + math.sin(a) * 1.4
				)
				for k = -1, 1 do
					solid:Add(
						Shape.tube(
							{ { k * 0.5, 0, 0 }, { k * 0.5 + 0.15, -0.6, 0 }, { k * 0.5 - 0.1, -1.2, 0 } },
							0.13,
							{ sides = 4, smooth = 1, colour = colour }
						),
						x,
						-5.6,
						z
					)
				end
			end
			return jelly(make, bell, solid, { unit = 7, glow = 0xFFB04D, bubbles = 6 })
		end,
	},

	-- Four gummy bears who sing in four parts.
	["jelly/decor_bear1"] = bear(0xFF3B5C, 0xFFB3C0, "smile"),
	["jelly/decor_bear2"] = bear(LEMON, 0xFFF3B8, "laugh"),
	["jelly/decor_bear3"] = bear(0x5BE04A, 0xD9FFC9, "smile"),
	["jelly/decor_bear4"] = bear(0x4D9BFF, 0xC9E4FF, "tongue"),

	-- A glass of soda that gets the hiccups and goes up like a geyser.
	["jelly/decor_soda"] = function(make)
		local Shape = make.Shape
		local glass = Shape.lathe(
			{ { 0, 0 }, { 2.1, 0 }, { 2.4, 0.6 }, { 2.9, 6 }, { 2.7, 6.2 }, { 0, 5.4 } },
			{ sides = 18, smooth = 1, colour = 0xFF7A3D }
		)
		local solid = Shape.new()
		solid:Add(
			Shape.lathe({ { 0, 0 }, { 3.2, 0 }, { 3.4, 0.3 }, { 0, 0.5 } }, { sides = 14, colour = CREAM }),
			0,
			-0.05,
			0
		)
		-- Lemon on the rim, straw, little umbrella.
		local lemon = Shape.lathe(
			{ { 0, 0.2 }, { 1.2, 0.2 }, { 1.5, 0 }, { 1.2, -0.2 }, { 0, -0.2 } },
			{ sides = 14, colour = LEMON }
		)
		solid:Add(lemon:Turn(90, 20, 0), 2.7, 6.3, 0.6)
		solid:Add(
			Shape.tube(
				{ { -0.4, 3, -0.4 }, { -1, 8, -0.6 }, { -1.2, 9, -0.6 }, { -3, 9.8, -0.4 } },
				0.34,
				{ sides = 7, colour = 0xFFFFFF }
			)
		)
		for i = 1, 3 do
			solid:Add(
				Shape.tube(Bits.ring(6, 0.36, true), 0.12, { closed = true, sides = 4, colour = PINK })
					:Turn(0, 0, 7),
				-0.55 - i * 0.12,
				5.2 + i * 0.85,
				-0.5 - 0.02 * i
			)
		end
		Bits.on(glass, Bits.face(Shape, 2.4, { mood = "wow" }), 0, 3.2, solid, 0.2)
		return jelly(make, glass, solid, { unit = 6, glow = PINK, bubbles = 7, core = 0.16, gloss = 2 })
	end,

	-- Lollipops that ring, the small ones high.
	["jelly/decor_xylo"] = function(make)
		local Shape = make.Shape
		local base =
			Shape.box(Vector3.new(12.4, 1.1, 2.6), { round = 0.5, steps = 2, cells = 3, colour = TEAL })
				:Move(0, 0.55, 0)
		local face = Bits.face(Shape, 1.6, { mood = "smile", cheeks = false }):Move(0, 0.6, 1.45)
		return jelly(make, base, face, { unit = 4, bubbles = 6, core = 0.3 })
	end,
	["jelly/decor_lolly"] = function(make)
		-- Its stick's foot at the origin.
		local Shape = make.Shape
		local pop = Shape.lathe(
			{ { 0, 0.42 }, { 0.9, 0.36 }, { 1.35, 0 }, { 0.9, -0.36 }, { 0, -0.42 } },
			{ sides = 16, smooth = 1, colour = 0xFFFFFF }
		)
			:Turn(90, 0, 0)
			:Move(0, 4.4, 0)
		local solid = Bits.post(Shape, { 0, 0, 0 }, { 0, 3.4, 0 }, 0.17, CREAM, 6)
		for _, z in { -1, 1 } do
			local swirl = {}
			for i = 0, 13 do
				local a = i / 13 * 3.4 * math.pi
				local r = 0.1 + i / 13 * 1.02
				swirl[i + 1] = { math.cos(a) * r, 4.4 + math.sin(a) * r, z * (0.5 - 0.1 * r * r) }
			end
			solid:Add(Shape.tube(swirl, 0.2, { sides = 4, smooth = 1, colour = 0xFFFFFF, soft = 180 }))
		end
		return jelly(make, pop, solid, { unit = 2.6, bubbles = 0, gloss = 2, core = false })
	end,

	-- Slime runs around a gumdrop: once around and out.
	["jelly/decor_slime"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local slide = drop(Shape, 3.5, 9.6, GRAPE, 16)
			slide:Add(
				Shape.lathe({ { 0, 0.7 }, { 2.7, 0.6 }, { 3, 0.1 }, { 0, 0 } }, { sides = 14, colour = LIME }),
				0,
				7.3,
				0
			)
			slide:Add(Shape.sheet(3, 20, {
				cells = { 5, 22 },
				thick = 0.5,
				colour = LIME,
				at = function(u, v)
					local a = 0.95 + v * 1.72 * math.pi
					local out = 2.4 + u * 3.1
					local lip = 1.1 * math.max(0, 2 * u - 1) ^ 2 + 0.2 * (1 - u)
					local y = 7.6 * (1 - v) ^ 1.15 + 0.45
					return math.sin(a) * out, y + lip, math.cos(a) * out
				end,
			}))
			local solid = Shape.new()
			Bits.on(slide, Bits.face(Shape, 3.2, { mood = "laugh" }), 0, 4.9, solid, 0.25)
			for i = 0, 5 do
				solid:Add(
					Shape.box(Vector3.new(1.9, 0.35, 0.7), { round = 0.15, steps = 1, colour = CREAM }),
					0.5,
					0.9 + i * 1.2,
					-3.65 + i * 0.28
				)
			end
			return jelly(make, slide, solid, { unit = 9, bubbles = 6, glow = 0x6BFF3D, core = 0.14 })
		end,
	},

	-- A whole sea under a dome.
	["jelly/decor_aqua"] = function(make)
		local Shape = make.Shape
		local solid = Shape.lathe(
			{ { 0, 0 }, { 4.2, 0 }, { 4.5, 0.6 }, { 4.1, 1.3 }, { 0, 1.5 } },
			{ sides = 18, smooth = 1, colour = PINK }
		)
		solid:Add(
			Shape.lathe({ { 0, 0.5 }, { 2.4, 0.3 }, { 3.6, 0 } }, { sides = 14, colour = 0xFFE2A8 }),
			0,
			1.5,
			0
		)
		for i, at in { { 1.8, 0.4, 0xFF7F6B }, { -1.6, 1, 0xFF7F6B }, { 0.4, -1.9, GRAPE } } do
			for k = -1, 1 do
				solid:Add(
					Shape.tube(
						{ { 0, 0, 0 }, { k * 0.35, 0.9, 0 }, { k * 0.6 + 0.1 * i, 1.7, 0.15 } },
						0.22,
						{ sides = 5, smooth = 1, cap = "round", colour = at[3] }
					),
					at[1],
					1.8,
					at[2]
				)
			end
		end
		-- A castle for the fish.
		solid:Add(
			Shape.box(Vector3.new(1.5, 1.4, 1.1), { round = 0.1, steps = 1, colour = LEMON }),
			-0.2,
			2.4,
			0.3
		)
		for _, side in { -1, 1 } do
			solid:Add(
				Shape.lathe(
					{ { 0, 1.9 }, { 0.5, 1.2 }, { 0.38, 1.2 }, { 0.38, 0 }, { 0, 0 } },
					{ sides = 7, colour = LEMON }
				),
				-0.2 + side * 0.8,
				1.7,
				0.3
			)
		end
		solid:Add(Bits.face(Shape, 2.1, { mood = "smile" }):Turn(-4, 0, 0), 0, 0.72, 4.5)
		local dome = Shape.lathe(
			{ { 0, 5.6 }, { 1.9, 5.1 }, { 3.4, 3.7 }, { 4, 1.9 }, { 3.8, 0.4 }, { 3.4, 0 } },
			{ sides = 18, smooth = 1, colour = 0xBFF6FF }
		):Move(0, 1.2, 0)
		return jelly(make, dome, solid, { unit = 7, clear = 0.72, core = false, bubbles = 6, gloss = 4 })
	end,
	["jelly/decor_fish"] = function(make)
		local Shape = make.Shape
		local fish = Shape.ball(Vector3.new(0.75, 1, 1.4), 2):Paint(0xFF9F2E)
		fish:Split(function(_, _, z)
			return 0.12 - math.abs(z - 0.1)
		end, 0xFFFFFF)
		fish:Add(Shape.ball(Vector3.new(0.16, 1, 0.7), 1):Paint(0xFF9F2E), 0, 0, -0.85)
		fish:Add(Shape.ball(Vector3.new(0.14, 0.6, 0.6), 1):Paint(0xFF7A2E), 0, 0.55, 0)
		for _, side in { -1, 1 } do
			fish:Add(Bits.eye(Shape, 0.34, { look = { 0, 0 } }):Turn(0, side * 58, 0), side * 0.3, 0.15, 0.55)
		end
		return { make.Craft.piece(fish, "SmoothPlastic") }
	end,

	-- Turn the nose and somebody gets a gumball, or everybody.
	["jelly/decor_gumball"] = function(make)
		local Shape = make.Shape
		local solid = Shape.lathe(
			{ { 0, 0 }, { 2.6, 0 }, { 2.8, 0.5 }, { 1.8, 1 }, { 2, 2.9 }, { 2.6, 3.6 }, { 0, 3.9 } },
			{ sides = 14, smooth = 1, colour = 0xFF3B5C }
		)
		local list = { TEAL, LEMON, PINK, LIME, GRAPE, 0xFF9F2E }
		for layer = 0, 2 do
			local count = ({ 7, 8, 4 })[layer + 1]
			Bits.around(count, function(a, i)
				local r = ({ 1.7, 1.9, 1.1 })[layer + 1]
				solid:Add(
					Shape.ball(1.15, 1):Paint(list[(i + layer * 2) % 6 + 1]),
					math.cos(a) * r,
					4.4 + layer * 0.95,
					math.sin(a) * r
				)
			end, layer * 0.4)
		end
		solid:Add(
			Shape.lathe(
				{ { 0, 1 }, { 0.7, 0.8 }, { 1.5, 0 }, { 0, -0.1 } },
				{ sides = 12, colour = 0xFF3B5C }
			),
			0,
			9,
			0
		)
		solid:Add(Bits.face(Shape, 2, { mood = "tongue", cheeks = 0xFFB3C0 }):Turn(-6, 0, 0), 0, 2.15, 2.12)
		local globe = Shape.ball(Vector3.new(6, 5.8, 6), 3):Paint(0xD8FBFF):Move(0, 6.4, 0)
		return jelly(make, globe, solid, { unit = 6, clear = 0.7, core = false, bubbles = 0, gloss = 4 })
	end,
	["jelly/decor_gum"] = function(make)
		return jelly(
			make,
			make.Shape.ball(1.5, 3):Paint(0xFFFFFF),
			nil,
			{ unit = 1.5, bubbles = 0, gloss = 2 }
		)
	end,

	-- Whoever walks through comes out wobbling.
	["jelly/decor_arch"] = function(make)
		local Shape = make.Shape
		local arch = Shape.new()
		for i, colour in { PINK, LEMON, TEAL } do
			local r = 5.4 - (i - 1) * 1.05
			local points = {}
			for k = 0, 8 do
				local a = k / 8 * math.pi
				points[k + 1] = { math.cos(a) * r, math.sin(a) * (r + 1.6) + 0.1, 0 }
			end
			arch:Add(Shape.tube(points, 0.66, { sides = 7, smooth = 1, cap = "round", colour = colour }))
		end
		local solid = Shape.new()
		solid:Add(Bits.face(Shape, 2.4, { mood = "smile" }), 0, 6.2, 0.9)
		return jelly(make, arch, solid, { unit = 6, bubbles = 8, gloss = 5, core = 0.4 })
	end,

	-- An octopus who hugs.
	["jelly/decor_octo"] = function(make)
		local Shape = make.Shape
		local head = Shape.bunch(
			{ { 0, 4.6, 0, 2.7 }, { 0, 2.3, 0, 1.9 } },
			{ detail = 3, colour = 0xFF6B4A }
		)
		local solid = Shape.new()
		Bits.on(head, Bits.face(Shape, 2.9, { mood = "smile", look = { 0, 0.3 } }), 0, 4.5, solid, 0.25)
		-- A sailor's hat, a little too small.
		solid:Add(
			Shape.lathe(
				{ { 0, 1 }, { 1.1, 0.9 }, { 1.2, 0.2 }, { 1.5, 0.5 }, { 1.4, -0.1 }, { 0, -0.1 } },
				{ sides = 14, colour = 0xFFFFFF }
			):Turn(0, 0, -14),
			0.6,
			7.1,
			0
		)
		return jelly(make, head, solid, { unit = 6, glow = PINK, bubbles = 5 })
	end,
	["jelly/decor_octo_arm"] = function(make)
		-- Reaches along +z from the body and curls up at the tip.
		local Shape = make.Shape
		local arm = Shape.tube({
			{ 0, 0, 0 },
			{ 0, -0.7, 1.8 },
			{ 0, -0.75, 3.4 },
			{ 0, 0.1, 4.6 },
			{ 0, 1, 4.5 },
			{ 0, 1.1, 3.8 },
		}, function(t)
			return 0.85 - 0.5 * t
		end, { sides = 7, smooth = 2, cap = "round", colour = 0xFF6B4A })
		return jelly(make, arm, nil, { unit = 3, bubbles = 2, gloss = 1 })
	end,

	-- A clam with the hiccups; the pearl has seen everything.
	["jelly/decor_clam"] = function(make)
		local Shape = make.Shape
		local shell = Shape.lathe(
			{ { 0, 0 }, { 2.4, 0.2 }, { 4.2, 1.3 }, { 4.4, 1.9 }, { 3.6, 1.6 }, { 0, 0.9 } },
			{
				sides = 24,
				smooth = 1,
				colour = GRAPE,
				wave = function(a, t)
					return 1 + 0.09 * t * math.sin(a * 9)
				end,
			}
		)
		local solid = Shape.ball(Vector3.new(4.2, 1.2, 3.2), 2):Paint(0xFF9FC6):Move(0, 1.4, 0.2)
		return jelly(make, shell, solid, { unit = 6, glow = PINK, bubbles = 4, core = 0.4 })
	end,
	["jelly/decor_clam_lid"] = function(make)
		-- Hinged at its back edge.
		local Shape = make.Shape
		local lid = Shape.lathe(
			{ { 0, 2.1 }, { 2.4, 1.7 }, { 4.2, 0.4 }, { 4.4, -0.1 }, { 3.6, 0 }, { 0, 1.2 } },
			{
				sides = 24,
				smooth = 1,
				colour = GRAPE,
				wave = function(a, t)
					return 1 + 0.09 * t * math.sin(a * 9)
				end,
			}
		)
			:Move(0, 0, 4)
		local solid = Shape.new()
		for _, side in { -1, 1 } do
			solid:Add(Shape.ball(1.3, 2):Paint(GRAPE), side * 1.1, 1.8, 6)
			solid:Add(Bits.eye(Shape, 1, { look = { 0, -0.2 } }), side * 1.1, 1.9, 6.62)
		end
		return jelly(make, lid, solid, { unit = 6, glow = PINK, bubbles = 4, core = 0.4 })
	end,
	["jelly/decor_pearl"] = function(make)
		local Shape = make.Shape
		local pearl = Shape.ball(1.9, 3):Paint(0xFFF6FF)
		pearl:Add(Bits.face(Shape, 1.1, { mood = "wow" }), 0, 0.1, 0.97)
		return { make.Craft.piece(pearl, "SmoothPlastic", { reflectance = 0.12 }) }
	end,
}
