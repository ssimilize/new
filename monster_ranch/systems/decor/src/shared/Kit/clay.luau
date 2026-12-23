-- Decor of Clay Canyon: pressed, rolled, with thumb prints. What each does: src/client/Acts/clay.luau.
local Bits = require(script.Parent.Parent.Bits)

local RED, OCHRE, SAND, TEAL, DARK = 0xD9694A, 0xE8A33D, 0xF4E1C6, 0x2F8F8B, 0x5A2A1E

-- marks = number of thumbprints, plain = nothing kneaded in, for small and thin things.
local function clay(make, shape, face, options)
	local o = options or {}
	local pieces = make.Craft.clay(shape, {
		unit = o.unit,
		dents = o.marks or 2,
		print = 0.12,
		lumps = if o.plain then 0.004 else 0.012,
		streaks = if o.plain then 0 else 0.25,
		fine = o.fine or 0.5,
	})
	if face then
		pieces[1].shape:Add(face)
	end
	return pieces
end

-- Clay eyes: balls pressed on, not drawn.
local function eyes(Shape, body, into, x, y, size, options)
	local o = options or {}
	for _, side in { -1, 1 } do
		local z = body:Front(side * x, y)
		if z then
			into:Add(Shape.ball(size, 2):Paint(0xFFF8EC), side * x, y, z + size * 0.1)
			into:Add(
				Shape.ball(size * 0.5, 1):Paint(0x2A1712),
				side * x + (o.look or 0) * size * 0.2 - side * size * 0.08,
				y + (o.up or 0) * size * 0.2,
				z + size * 0.42
			)
		end
	end
	return into
end

local function roll(Shape, points, radius, colour)
	return Shape.tube(points, radius, { sides = 7, smooth = 1, cap = "round", colour = colour })
end

local function spiral(Shape, radius, thick, colour, turns)
	local list = {}
	for i = 0, 18 do
		local a = i / 18 * (turns or 2.6) * 2 * math.pi
		local r = 0.12 * radius + i / 18 * 0.88 * radius
		list[i + 1] = { math.cos(a) * r, math.sin(a) * r, 0 }
	end
	return Shape.tube(list, thick, { sides = 5, smooth = 1, cap = "round", colour = colour })
end

return {
	-- A potter's wheel that turns whoever sits on it into a very dizzy pot.
	["clay/decor_wheel"] = function(make)
		local Shape = make.Shape
		local foot =
			Bits.pot(Shape, { { 0, 0 }, { 4.2, 0 }, { 4.4, 0.7 }, { 2, 1.2 }, { 1.7, 2 }, { 0, 2 } }, RED, 14)
		foot:Add(
			Shape.box(Vector3.new(2.6, 0.8, 1.4), { round = 0.3, steps = 1, colour = OCHRE }),
			0,
			0.6,
			4.1
		)
		local face = eyes(Shape, foot, Shape.new(), 0.55, 0.45, 0.8)
		return clay(make, foot, face, { marks = 2 })
	end,
	["clay/decor_wheel_top"] = function(make)
		local Shape = make.Shape
		local top = Shape.lathe(
			{ { 0, 0.7 }, { 3.9, 0.6 }, { 4.2, 0.3 }, { 3.9, 0 }, { 0, 0 } },
			{ sides = 20, smooth = 1, colour = OCHRE }
		)
		top:Add(spiral(Shape, 3.2, 0.2, SAND, 3):Turn(-90, 0, 0), 0, 0.72, 0)
		return clay(make, top, nil, { plain = true, marks = 0 })
	end,

	-- Pots with a skin over them: each its own drum.
	["clay/decor_drum"] = function(make)
		local Shape = make.Shape
		local pot = Bits.pot(
			Shape,
			{ { 0, 0 }, { 0.9, 0 }, { 1.9, 1.2 }, { 1.7, 2.6 }, { 1.4, 3.1 }, { 1.7, 3.5 }, { 0, 3.55 } },
			RED,
			14
		)
		pot:Add(
			Shape.lathe(
				{ { 0, 0.25 }, { 1.7, 0.18 }, { 1.85, 0 }, { 1.7, -0.3 } },
				{ sides = 14, smooth = 1, colour = SAND }
			),
			0,
			3.5,
			0
		)
		pot:Split(function(_, y)
			return 0.2 - math.abs(y - 2.3)
		end, OCHRE)
		local face = eyes(Shape, pot, Shape.new(), 0.55, 1.6, 0.8, { up = 1 })
		face:Add(
			Shape.tube(Bits.ring(8, 0.28), 0.12, { closed = true, sides = 4, colour = DARK }),
			0,
			0.85,
			1.75
		)
		return clay(make, pot, face, { marks = 2 })
	end,

	-- The sculptor's thumb. It presses whoever stands under it into a pancake; they pop back.
	["clay/decor_thumb"] = function(make)
		local Shape = make.Shape
		local arm = Bits.pot(Shape, { { 0, 0 }, { 3.6, 0 }, { 3.8, 0.8 }, { 3, 1.1 }, { 0, 1.1 } }, OCHRE, 16)
		arm:Add(
			roll(Shape, { { 0, 0.6, -3 }, { 0, 5, -3.9 }, { 0, 8.6, -2.6 }, { 0, 9.6, -0.6 } }, 1.05, RED)
		)
		for i = 0, 2 do
			arm:Add(
				Shape.tube(Bits.ring(9, 1.12, true), 0.22, { closed = true, sides = 4, colour = SAND })
					:Turn(-8 + i * 4, 0, 0),
				0,
				2.6 + i * 1.2,
				-3.55 - 0.12 * i
			)
		end
		return clay(make, arm, nil, { marks = 2 })
	end,
	["clay/decor_thumb_tip"] = function(make)
		-- Points down; its top at the origin.
		local Shape = make.Shape
		local thumb = Shape.lathe(
			{ { 0, 0.6 }, { 1.5, 0.3 }, { 1.7, -1.5 }, { 1.95, -3.2 }, { 1.4, -4.4 }, { 0, -4.7 } },
			{ sides = 14, smooth = 2, colour = 0xF0B08A }
		)
		thumb:Add(
			Shape.slab(Shape.Outline.circle(1.05, 12), 0.35, { round = 0.12, steps = 1, colour = 0xFF9FA8 })
				:Scale(Vector3.new(1, 1.25, 1)),
			0,
			-3.1,
			1.75
		)
		local face = eyes(Shape, thumb, Shape.new(), 0.6, -0.75, 1.05, { up = -0.6 })
		return clay(make, thumb, face, { plain = true, marks = 0 })
	end,

	-- A kiln that bakes cookies in the shape of your pets, more or less.
	["clay/decor_kiln"] = function(make)
		local Shape = make.Shape
		local kiln = Bits.pot(Shape, {
			{ 0, 0 },
			{ 3.9, 0 },
			{ 4.1, 1.2 },
			{ 3.7, 3.6 },
			{ 2.4, 5.4 },
			{ 1, 6.1 },
			{ 0.9, 7.6 },
			{ 1.3, 8 },
			{ 0, 7.8 },
		}, RED, 13)
		for i = 1, 3 do
			kiln:Add(
				Shape.tube(
					Bits.ring(12, ({ 4.05, 3.72, 2.7 })[i], true),
					0.24,
					{ closed = true, sides = 4, colour = OCHRE }
				),
				0,
				({ 1.4, 3.6, 5.1 })[i],
				0
			)
		end
		local mouth = Shape.new()
		mouth:Add(Bits.arch(Shape, 3.4, 2.7, 0.7, SAND), 0, 0.2, 3.7)
		mouth:Add(Bits.arch(Shape, 2.6, 2.2, 0.4, 0x3A140C), 0, 0.3, 3.95)
		mouth:Add(Shape.slab(Shape.Outline.cloud(2, 1.1, 4), 0.2, { colour = 0xFF8A2B }), 0, 0.95, 4.08)
		local face = eyes(Shape, kiln, Shape.new(), 1, 4.15, 1.1, { up = -0.5 })
		face:Add(mouth)
		return clay(make, kiln, face, { marks = 1, fine = 0.7 })
	end,
	["clay/decor_cookie"] = function(make)
		-- Lies on its back; a pet with ears.
		local Shape = make.Shape
		local cookie =
			Shape.slab(Shape.Outline.circle(0.9, 12), 0.32, { round = 0.12, steps = 1, colour = 0xD98F4E })
		for _, side in { -1, 1 } do
			cookie:Add(
				Shape.slab(Shape.Outline.circle(0.4, 8), 0.3, { round = 0.1, steps = 1, colour = 0xD98F4E }),
				side * 0.66,
				0.75,
				0
			)
			cookie:Add(
				Shape.ball(Vector3.new(0.24, 0.3, 0.2), 1):Paint(DARK):Minor(),
				side * 0.32,
				0.14,
				0.18
			)
		end
		cookie:Add(
			Bits.line(Shape, { { -0.36, -0.2 }, { 0, -0.42 }, { 0.36, -0.2 } }, 0.09, 0xFFF3DC),
			0,
			0,
			0.2
		)
		cookie:Turn(-90, 0, 0):Move(0, 0.18, 0)
		return clay(make, cookie, nil, { plain = true, marks = 0 })
	end,

	-- A volcano the size of a hen house. It is proud of its smoke rings.
	["clay/decor_volcano"] = function(make)
		local Shape = make.Shape
		local hill = Shape.lathe({
			{ 0, 5 },
			{ 1.2, 5 },
			{ 1.7, 6.2 },
			{ 2.4, 5.4 },
			{ 3.4, 2.6 },
			{ 5, 0.6 },
			{ 5.2, 0 },
			{ 0, 0 },
		}, {
			sides = 16,
			smooth = 1,
			colour = 0xA8492F,
			wave = function(a, t)
				return 1 + 0.06 * math.sin(a * 5) * t
			end,
		})
		local lava = Shape.new()
		lava:Add(Shape.ball(Vector3.new(3.2, 1.2, 3.2), 2):Paint(0xF25A10), 0, 6, 0)
		for i, a in { 0.5, 2.3, 3.8, 5.3 } do
			local long = 2 + 0.9 * (i % 2)
			lava:Add(roll(Shape, {
				{ math.cos(a) * 1.4, 6, math.sin(a) * 1.4 },
				{ math.cos(a) * 2.6, 5.2, math.sin(a) * 2.6 },
				{ math.cos(a) * (2.6 + long * 0.42), 5.2 - long, math.sin(a) * (2.6 + long * 0.42) },
			}, 0.5, 0xF25A10))
		end
		local face = eyes(Shape, hill, Shape.new(), 1.15, 3, 1.4, { up = 1 })
		Bits.on(hill, Bits.disc(Shape, 1, 1.1, DARK, 10), 0, 1.7, face, 0.15)
		return make.Craft.pieces(
			clay(make, hill, face, { marks = 2 }),
			{ make.Craft.piece(lava, "Neon", { light = true }) }
		)
	end,

	-- Three heads on top of each other that copy the face of whoever looks at them.
	["clay/decor_totem1"] = function(make)
		local Shape = make.Shape
		local head = Shape.box(Vector3.new(4, 3, 3.6), { round = 0.7, steps = 2, cells = 3, colour = RED })
			:Move(0, 1.5, 0)
		local face = eyes(Shape, head, Shape.new(), 0.95, 2, 1.15)
		face:Add(roll(Shape, { { -1.2, 0.75, 1.85 }, { 0, 1.05, 2 }, { 1.2, 0.75, 1.85 } }, 0.2, DARK))
		face:Add(Shape.ball(Vector3.new(0.9, 0.8, 0.8), 1):Paint(OCHRE), 0, 1.45, 2)
		for _, side in { -1, 1 } do
			head:Add(
				roll(
					Shape,
					{ { side * 1.9, 1.4, 0 }, { side * 3, 0.9, 0.3 }, { side * 3.3, 0.2, 0.7 } },
					0.42,
					RED
				)
			)
			face:Add(roll(Shape, { { side * 0.4, 2.6, 2 }, { side * 1.5, 3, 1.85 } }, 0.19, DARK))
		end
		return clay(make, head, face, { marks = 2 })
	end,
	["clay/decor_totem2"] = function(make)
		local Shape = make.Shape
		local head = Shape.ball(Vector3.new(4, 3, 3.6), 3, 3):Paint(TEAL):Move(0, 1.5, 0)
		local face = eyes(Shape, head, Shape.new(), 0.85, 1.9, 1.2, { up = 1 })
		Bits.on(head, Bits.mouth(Shape, 1.7, 1, {}), 0, 1.2, face, 0.2)
		for _, side in { -1, 1 } do
			head:Add(spiral(Shape, 0.95, 0.3, OCHRE, 1.4):Turn(0, side * 90, 0), side * 2, 1.6, 0)
		end
		return clay(make, head, face, { marks = 2 })
	end,
	["clay/decor_totem3"] = function(make)
		local Shape = make.Shape
		local head = Shape.ball(Vector3.new(3.6, 3, 3.4), 3, 3):Paint(OCHRE):Move(0, 1.5, 0)
		local face = eyes(Shape, head, Shape.new(), 0.75, 1.8, 1)
		head:Add(
			Shape.lathe(
				{ { 0, 1.7 }, { 0.5, 0.4 }, { 0.75, -0.3 }, { 0, -0.4 } },
				{ sides = 8, smooth = 1, colour = RED }
			):Turn(105, 0, 0),
			0,
			1.3,
			1.7
		)
		for i = -2, 2 do
			head:Add(
				Shape.slab(
					Shape.Outline.leaf(2.6, 0.9, 3),
					0.28,
					{ round = 0.08, steps = 1, colour = if i % 2 == 0 then TEAL else RED }
				):Turn(0, 0, -i * 24),
				i * 0.7,
				3.1 - 0.12 * i * i,
				-0.4
			)
		end
		return clay(make, head, face, { marks = 2 })
	end,

	-- Mud, warm, and it blops.
	["clay/decor_mud"] = function(make)
		local Shape = make.Shape
		local tub = Shape.lathe(
			{ { 5, 0 }, { 5.5, 0.6 }, { 5.2, 1.6 }, { 4.5, 1.6 }, { 4.2, 0.9 }, { 0, 0.8 } },
			{
				sides = 20,
				smooth = 1,
				colour = SAND,
				wave = function(a)
					return 1 + 0.035 * math.sin(a * 4 + 1)
				end,
			}
		)
		Bits.around(7, function(a, i)
			tub:Add(
				Shape.ball(Vector3.new(1.7, 1.2, 1.4), 1, 2.8)
					:Paint(if i % 2 == 0 then RED else OCHRE)
					:Turn(0, i * 40, 0),
				math.cos(a) * 5,
				0.7,
				math.sin(a) * 5
			)
		end, 0.5)
		-- A rubber duck, of clay.
		local duck = Shape.ball(Vector3.new(1.3, 0.9, 1.6), 2):Paint(0xFFD23F)
		duck:Add(Shape.ball(0.95, 2):Paint(0xFFD23F), 0, 0.75, 0.45)
		duck:Add(Shape.ball(Vector3.new(0.5, 0.2, 0.5), 1):Paint(0xFF8A2B), 0, 0.68, 0.95)
		tub:Add(duck:Turn(0, 30, 0), 3, 1.95, -1.4)
		return clay(make, tub, nil, { marks = 2 })
	end,
	["clay/decor_mud_top"] = function(make)
		local Shape = make.Shape
		local mud = Shape.lathe(
			{ { 0, 0.35 }, { 2, 0.3 }, { 4.5, 0 }, { 4.5, -0.3 }, { 0, -0.3 } },
			{ sides = 18, smooth = 1, colour = 0x7A4630 }
		)
		for _, at in { { 1.4, 1.2, 1.2 }, { -1.8, 0.6, 0.9 }, { -0.6, -2, 1.4 } } do
			mud:Add(Shape.ball(Vector3.new(at[3], at[3] * 0.7, at[3]), 2):Paint(0x8E573C), at[1], 0.3, at[2])
		end
		mud:Calm(0.4)
		return { make.Craft.piece(mud, "SmoothPlastic", { reflectance = 0.06 }) }
	end,

	-- A snail so big that her house is a slide.
	["clay/decor_snail"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local snail = Shape.new()
			-- The house: coils that get smaller; the slide is the outermost one, open on top.
			for i, c in { { 3.6, 1.6 }, { 2.9, 3.9 }, { 2, 5.9 }, { 1.1, 7.4 } } do
				snail:Add(
					Shape.lathe(
						{ { 0, 1.1 }, { c[1], 0.8 }, { c[1] + 0.5, 0 }, { c[1], -0.9 }, { 0, -1.1 } },
						{ sides = 15, smooth = 1, colour = if i % 2 == 0 then OCHRE else RED }
					),
					0,
					c[2],
					-1
				)
			end
			snail:Add(Shape.sheet(2, 20, {
				cells = { 4, 24 },
				thick = 0.5,
				colour = TEAL,
				at = function(u, v)
					local a = 1.2 + v * 1.62 * math.pi
					local out = 1.4 + 2.6 * math.min(1, v * 1.3) + u * 2.5
					return math.sin(a) * out,
						6.7 * (1 - v) ^ 1.1 + 0.4 + 0.9 * math.max(0, 2 * u - 1) ^ 2,
						math.cos(a) * out - 1
				end,
			}))
			-- She herself looks out to the side of the slide.
			local neck = Shape.tube(
				{ { -2.4, 0.7, 0 }, { -4, 0.9, 2 }, { -5, 2.2, 3 }, { -5.2, 3.9, 3.4 } },
				function(t)
					return 1.25 - 0.25 * t
				end,
				{ sides = 9, smooth = 2, cap = "round", colour = SAND }
			)
			snail:Add(neck)
			local face = Shape.new()
			for _, side in { -1, 1 } do
				snail:Add(
					roll(
						Shape,
						{ { -5.2 + side * 0.4, 4.6, 3.5 }, { -5.2 + side * 0.85, 6.2, 3.8 } },
						0.2,
						SAND
					)
				)
				face:Add(Shape.ball(1.05, 2):Paint(0xFFF8EC), -5.2 + side * 0.9, 6.4, 3.9)
				face:Add(Shape.ball(0.5, 1):Paint(DARK), -5.2 + side * 0.75, 6.4, 4.3)
			end
			face:Add(
				roll(Shape, { { -5.7, 3.7, 4.35 }, { -5.2, 3.45, 4.5 }, { -4.7, 3.7, 4.35 } }, 0.12, DARK)
			)
			return clay(make, snail, face, { unit = 9, marks = 2 })
		end,
	},

	-- A triceratops on rockers.
	["clay/decor_rocker"] = function(make)
		local Shape = make.Shape
		local dino = Shape.bunch(
			{ { 0, 3.4, -0.8, 2 }, { 0, 3.2, 0.9, 1.7 }, { 0, 4, 2.7, 1.45 } },
			{ detail = 2, colour = TEAL }
		)
		dino:Add(
			Shape.lathe({ { 0, 0.2 }, { 1.6, 0.25 }, { 2.3, 0.6 }, { 2.2, 0.15 }, { 0, -0.2 } }, {
				sides = 14,
				colour = OCHRE,
				wave = function(a)
					return 1 + 0.07 * math.sin(a * 7)
				end,
			}):Turn(68, 0, 0),
			0,
			4.8,
			2
		)
		dino:Add(roll(Shape, { { 0, 3.3, -2.2 }, { 0, 3.6, -3.8 }, { 0, 4.6, -4.8 } }, 0.55, TEAL))
		for _, side in { -1, 1 } do
			for _, z in { -1.8, 1 } do
				dino:Add(roll(Shape, { { side * 1.1, 2.4, z }, { side * 1.5, 0.8, z } }, 0.55, TEAL))
			end
			dino:Add(roll(Shape, {
				{ side * 1.5, 1.4, -4 },
				{ side * 1.5, 0.4, -1.8 },
				{ side * 1.5, 0.3, 0.8 },
				{ side * 1.5, 1.4, 3.4 },
			}, 0.38, RED))
			dino:Add(
				Shape.lathe({ { 0, 1.7 }, { 0.36, 0 }, { 0, -0.2 } }, { sides = 6, colour = SAND })
					:Turn(52, 0, 0),
				side * 0.7,
				5,
				3.4
			)
		end
		dino:Add(
			Shape.lathe({ { 0, 0.9 }, { 0.32, 0 }, { 0, -0.2 } }, { sides = 6, colour = SAND }):Turn(50, 0, 0),
			0,
			4.4,
			4
		)
		dino:Add(Shape.box(Vector3.new(2.4, 0.5, 2), { round = 0.22, steps = 1, colour = RED }), 0, 5.2, -0.9)
		local face = eyes(Shape, dino, Shape.new(), 0.85, 4.15, 0.75)
		face:Add(roll(Shape, { { -0.6, 3.4, 3.9 }, { 0, 3.15, 4.1 }, { 0.6, 3.4, 3.9 } }, 0.1, DARK))
		return clay(make, dino, face, { marks = 2 })
	end,

	-- A lump that makes a clay copy of whoever stands in front of it, and always gets one thing wrong.
	["clay/decor_lump"] = function(make)
		local Shape = make.Shape
		local stand = Bits.pot(
			Shape,
			{ { 0, 0 }, { 3.2, 0 }, { 3.4, 0.6 }, { 2.6, 1 }, { 2.5, 1.4 }, { 0, 1.4 } },
			OCHRE,
			14
		)
		-- Tools in a cup.
		stand:Add(Bits.pot(Shape, { { 0, 0 }, { 0.6, 0 }, { 0.7, 1.1 }, { 0, 1 } }, TEAL, 9), 3.4, 0, 1.6)
		stand
			:Add(roll(Shape, { { 3.3, 0.8, 1.6 }, { 3, 2.4, 1.5 } }, 0.12, SAND))
			:Add(roll(Shape, { { 3.6, 0.8, 1.6 }, { 4, 2.2, 1.9 } }, 0.12, RED))
		return clay(make, stand, nil, { marks = 2 })
	end,
	["clay/decor_lump_clay"] = function(make)
		local Shape = make.Shape
		local lump = Shape.bunch(
			{ { 0, 1.3, 0, 1.8 }, { 0.4, 2.7, 0, 1.3 }, { -1.1, 0.8, 0.3, 1.1 } },
			{ detail = 3, colour = 0xE8B79A }
		)
		lump:Flat(0)
		local face = eyes(Shape, lump, Shape.new(), 0.6, 2.6, 0.85, { up = 0.5 })
		face:Add(roll(Shape, { { -0.4, 1.8, 1.55 }, { 0.2, 1.65, 1.65 }, { 0.8, 1.85, 1.5 } }, 0.1, DARK))
		return clay(make, lump, face, { marks = 4 })
	end,

	-- A cactus strung like a harp.
	["clay/decor_harp"] = function(make)
		local Shape = make.Shape
		local green = 0x5E9E52
		local cactus = Shape.tube({ { -2.4, 0.3, 0 }, { -2.5, 4, 0 }, { -2.2, 7.4, 0 } }, function(t)
			return 1.15 - 0.15 * t
		end, { sides = 10, smooth = 2, cap = "round", colour = green })
		cactus:Add(
			roll(Shape, { { -2, 6.8, 0 }, { 0.4, 7.6, 0 }, { 2.6, 6.6, 0 }, { 3, 5.6, 0 } }, 0.7, green)
		)
		cactus:Add(roll(Shape, { { -2.4, 0.9, 0 }, { 0.6, 1, 0 }, { 3, 1.9, 0 }, { 3.1, 3, 0 } }, 0.7, green))
		cactus:Add(
			Bits.pot(Shape, { { 0, 0 }, { 2, 0 }, { 2.5, 1.5 }, { 2.7, 1.9 }, { 0, 1.6 } }, RED, 12),
			-2.2,
			0,
			0
		)
		cactus:Add(Shape.ball(Vector3.new(1.5, 0.9, 1.5), 1):Paint(0xFF6F9F), -2.2, 8.4, 0)
		for i = 0, 11 do
			local a = i * 2.4
			cactus:Add(
				Shape.lathe({ { 0, 0.5 }, { 0.09, 0 } }, { sides = 3, colour = SAND })
					:Turn(90, 90 - math.deg(a), 0)
					:Minor(),
				-2.4 + math.cos(a) * 1.05,
				2.4 + i * 0.4,
				math.sin(a) * 1.05
			)
		end
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Shape.ball(0.85, 2):Paint(0xFFF8EC), -2.4 + side * 0.45, 4.6, 1)
			face:Add(Shape.ball(0.42, 1):Paint(DARK), -2.35 + side * 0.4, 4.6, 1.34)
		end
		face:Add(roll(Shape, { { -2.8, 3.8, 1.02 }, { -2.4, 3.6, 1.12 }, { -2, 3.8, 1.02 } }, 0.1, DARK))
		return clay(make, cactus, face, { marks = 2 })
	end,
	["clay/decor_string"] = function(make)
		-- One string, its middle at the origin, four studs long.
		return {
			make.Craft.piece(
				Bits.post(make.Shape, { 0, -2, 0 }, { 0, 2, 0 }, 0.09, 0xFFE9B0, 4),
				"SmoothPlastic",
				{ reflectance = 0.1 }
			),
		}
	end,

	-- A bed of earth. Worms look out, say something, and are gone.
	["clay/decor_worms"] = function(make)
		local Shape = make.Shape
		local bed = Shape.box(Vector3.new(9, 1.3, 5), { round = 0.45, steps = 1, cells = 1, colour = OCHRE })
			:Move(0, 0.6, 0)
		bed:Add(
			Shape.box(Vector3.new(7.8, 0.6, 3.8), { round = 0.25, steps = 1, cells = 1, colour = 0x6B3A26 }),
			0,
			1.2,
			0
		)
		for i, at in { { -2.6, 0.7 }, { 0, -0.6 }, { 2.6, 0.7 } } do
			bed:Add(
				Shape.tube(
					Bits.ring(7, 0.8, true),
					0.3,
					{ closed = true, smooth = 1, sides = 4, colour = 0x8E573C }
				),
				at[1],
				1.5,
				at[2]
			)
			bed:Add(Bits.disc(Shape, 1.3, 1.3, 0x2A1712, 10):Turn(-90, 0, 0), at[1], 1.56, at[2])
			local x = -3.2 + i * 1.6 + 0.4
			bed:Add(roll(Shape, { { x, 1.4, -1.6 }, { x, 2.2 + 0.3 * (i % 2), -1.6 } }, 0.14, 0x5E9E52))
			bed:Add(
				Shape.ball(Vector3.new(0.9, 0.5, 0.9), 1):Paint(if i == 2 then TEAL else RED),
				x,
				2.4 + 0.3 * (i % 2),
				-1.6
			)
		end
		return clay(make, bed, nil, { marks = 1, fine = 0.7 })
	end,
	["clay/decor_worm"] = function(make)
		-- Stands on the origin.
		local Shape = make.Shape
		local worm = Shape.tube(
			{ { 0, -1.6, 0 }, { 0.12, 0, 0 }, { 0, 1.5, 0 }, { 0, 2.3, 0.15 } },
			0.55,
			{ sides = 9, smooth = 2, cap = "round", colour = 0xF08A9A }
		)
		for i = 0, 2 do
			worm:Add(
				Shape.tube(Bits.ring(8, 0.52, true), 0.12, { closed = true, sides = 4, colour = 0xD96A7E }),
				0.08,
				-0.2 + i * 0.55,
				0
			)
		end
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Shape.ball(0.58, 2):Paint(0xFFF8EC), side * 0.28, 2.25, 0.6)
			face:Add(Shape.ball(0.28, 1):Paint(DARK), side * 0.25, 2.25, 0.85)
		end
		face:Add(
			Bits.line(Shape, { { -0.22, 0.05 }, { 0, -0.1 }, { 0.22, 0.05 } }, 0.07, DARK),
			0,
			1.75,
			0.62
		)
		return clay(make, worm, face, { plain = true, marks = 0 })
	end,
}
