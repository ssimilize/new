-- Decor of Toon Meadows: ink, flat colour, a face wherever one fits. What each does: src/client/Acts/toon.luau.
local Bits = require(script.Parent.Parent.Bits)

local GOLD, BARK, CREAM, INK = Bits.GOLD, Bits.BARK, Bits.CREAM, Bits.INK
local RED, BLUE, GREEN = 0xFF5A5F, 0x3FB4FF, 0x74DB4C

-- Ink and two tones; what is drawn on comes after, so that it gets no line of its own.
local function toon(make, shape, face, options)
	local o = options or {}
	o.unit, o.strokes, o.shine = o.unit or 5, o.strokes or 2, o.shine or false
	o.line = o.line or 0.15
	local pieces = make.Craft.toon(shape, o)
	if face then
		pieces[1].shape:Add(face)
	end
	return pieces
end

return {
	-- A mushroom that loves to be jumped on. Its cap is a thing of its own: it squashes.
	["toon/decor_bouncer"] = function(make)
		local Shape = make.Shape
		local stem = Bits.pot(
			Shape,
			{ { 0, 0 }, { 2.5, 0 }, { 2.2, 0.8 }, { 1.9, 2 }, { 2.3, 3.1 }, { 0, 3.2 } },
			CREAM,
			14
		)
		local face = Bits.on(stem, Bits.face(Shape, 2.4, { mood = "laugh" }), 0, 1.45, Shape.new())
		for i, at in { { 3.1, 0.6 }, { -2.9, 1.1 }, { 2.2, -2.3 } } do
			local small = Bits.pot(
				Shape,
				{ { 0.32, 0 }, { 0.28, 0.7 }, { 0.8, 0.75 }, { 0.6, 1.15 }, { 0, 1.35 } },
				if i == 2 then GOLD else RED,
				9
			)
			stem:Add(small:Scale(0.8 + 0.25 * i), at[1], 0, at[2])
		end
		return toon(make, stem, face)
	end,
	["toon/decor_bouncer_cap"] = function(make)
		local Shape = make.Shape
		local cap = Bits.pot(Shape, {
			{ 0, 1.7 },
			{ 2.2, 1.5 },
			{ 4.1, 0.55 },
			{ 4.7, -0.35 },
			{ 4.2, -0.75 },
			{ 2.4, -0.3 },
			{ 0, -0.2 },
		}, RED, 22)
		cap:Scatter(Shape.ball(Vector3.new(1.5, 0.35, 1.5), 1):Paint(0xFFFFFF), 8, 4, {
			apart = 2.1,
			where = function(_, y)
				return y > 0.35
			end,
		})
		return toon(make, cap, nil, { strokes = 0, shine = true, unit = 6 })
	end,

	-- A big soft monster that puts its tongue out: that is the slide. Steps go up its back.
	["toon/decor_slide"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local blue = 0x8A6BFF
			local body = Shape.bunch(
				{ { 0, 3.4, -3, 3.9 }, { 0, 6.9, -2.6, 3.1 }, { 0, 1.4, -6.2, 2.1 } },
				{ detail = 3, colour = blue }
			)
			body:Flat(0)
			for _, side in { -1, 1 } do
				body:Add(
					Shape.ball(Vector3.new(1.4, 2.8, 1.2), 2):Paint(blue):Turn(0, 0, -side * 26),
					side * 2.3,
					10,
					-2.8
				)
				body:Add(Shape.ball(Vector3.new(2.6, 1.2, 3), 2):Paint(0x6E50E0), side * 2.9, 0.4, 0.4)
				body:Add(
					Shape.tube(
						{ { side * 3.4, 4.8, -2.4 }, { side * 4.6, 3.2, -0.8 }, { side * 3, 2.7, 1.4 } },
						0.75,
						{ sides = 6, smooth = 1, cap = "round", colour = blue }
					)
				)
			end
			-- The tongue: a gutter of a slide.
			local tongue = Shape.sheet(3, 10.6, {
				cells = { 5, 9 },
				thick = 0.6,
				colour = 0xFF7F96,
				at = function(u, v)
					local x = (u - 0.5) * 3
					local lift = 0.75 * (2 * u - 1) ^ 2
					local z = 0.4 + v * 9.6
					local y = 5.9 * (1 - v) ^ 1.7 + 0.45 + 0.5 * math.max(0, v - 0.8) * 4
					return x, y + lift, z
				end,
			})
			body:Add(tongue)
			for step = 1, 4 do
				body:Add(
					Shape.box(Vector3.new(2.6, 0.7, 1.4), { round = 0.25, steps = 1, colour = GOLD }),
					0,
					step * 1.45 - 0.7,
					-8.6 + step * 0.62
				)
			end
			local face = Shape.new()
			for _, side in { -1, 1 } do
				Bits.on(body, Bits.eye(Shape, 1.7, { look = { -side * 0.3, -0.7 } }), side * 1.15, 8, face)
				Bits.on(body, Bits.disc(Shape, 1.1, 0.7, 0xFF9FD0, 10), side * 2.2, 6.6, face)
			end
			return toon(make, body, face, { unit = 9, line = 0.2, strokes = 3 })
		end,
	},

	-- Seven keys on the grass, wide enough for a paw. Each key is its own thing (it goes down).
	["toon/decor_piano"] = function(make)
		local Shape = make.Shape
		local box = Shape.box(Vector3.new(11.6, 0.7, 5.6), { round = 0.3, steps = 1, colour = RED })
			:Move(0, 0.3, 0)
		box:Add(Shape.box(Vector3.new(11.6, 1.7, 1.3), { round = 0.45, steps = 2, colour = RED }), 0, 1, -2.7)
		for _, side in { -1, 1 } do
			box:Add(Shape.ball(Vector3.new(1.7, 1.7, 1.7), 2):Paint(GOLD), side * 5.6, 1.6, -2.7)
		end
		local face = Bits.face(Shape, 2.2, { mood = "smile" }):Move(0, 1.15, -1.98)
		return toon(make, box, face, { strokes = 1 })
	end,
	["toon/decor_piano_key"] = function(make)
		local Shape = make.Shape
		local key = Shape.box(Vector3.new(1.42, 0.55, 4), { round = 0.2, steps = 1, colour = 0xFFFFFF })
		-- A paw print where the paw goes.
		local ink = Shape.new()
		ink:Add(Shape.ball(Vector3.new(0.62, 0.1, 0.52), 1):Paint(0xFFC2CC), 0, 0.3, 1)
		for i = -1, 1 do
			ink:Add(
				Shape.ball(Vector3.new(0.24, 0.1, 0.28), 1):Paint(0xFFC2CC),
				i * 0.3,
				0.3,
				0.55 - 0.08 * (1 - i * i)
			)
		end
		return toon(make, key, ink:Minor(), { strokes = 0, line = 0.1, shade = 0.2 })
	end,

	-- A frog in a stone basin who spits a fountain. When a giant drinks it empty, she sulks.
	["toon/decor_fountain"] = function(make)
		local Shape = make.Shape
		local basin = Bits.pot(
			Shape,
			{ { 4.6, 0 }, { 5, 0.7 }, { 4.8, 1.6 }, { 4.1, 1.7 }, { 3.9, 1 }, { 0, 0.9 } },
			0xB9C4D8,
			16,
			{
				wave = function(a)
					return 1 + 0.03 * math.sin(a * 5)
				end,
			}
		)
		basin:Add(Bits.pot(Shape, { { 1.5, 0.6 }, { 1.3, 1.6 }, { 1.8, 2.2 }, { 0, 2.3 } }, 0x97A3BA, 9))
		local frog = Shape.ball(Vector3.new(3.8, 3, 3.2), 2):Paint(0x57D66B):Move(0, 3.5, 0)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			frog:Add(Shape.ball(1.5, 2):Paint(0x57D66B), side * 0.95, 4.95, 0.5)
			face:Add(Bits.eye(Shape, 1.05, { look = { 0, 0.8 } }), side * 0.95, 5.05, 1.3)
			frog:Add(Shape.ball(Vector3.new(1.7, 0.7, 1.9), 1):Paint(0x3FBF62), side * 1.6, 2.3, 1)
		end
		-- Lips made for spitting.
		frog:Add(
			Shape.tube(Bits.ring(8, 0.42), 0.24, { closed = true, sides = 5, colour = 0x2F9E54 })
				:Turn(-40, 0, 0),
			0,
			4.05,
			1.65
		)
		basin:Add(frog)
		return toon(make, basin, face, { strokes = 3 })
	end,
	["toon/decor_water"] = function(make)
		local Shape = make.Shape
		local water = Bits.pot(Shape, { { 0, 0 }, { 4.1, 0 }, { 4.1, 0.2 }, { 0, 0.26 } }, 0x63CDFF, 18)
		water:Split(function(x, _, z)
			return math.sin(math.sqrt(x * x + z * z) * 3.4 + 0.6 * math.sin(math.atan2(z, x) * 3)) - 0.75
		end, 0xE6FAFF)
		return { make.Craft.piece(water, "SmoothPlastic", { transparency = 0.12 }) }
	end,

	-- A swing that hangs from a cloud. The cloud holds the ropes in its fists and hums.
	["toon/decor_swing"] = function(make)
		local Shape = make.Shape
		local cloud = Shape.bunch({
			{ 0, 0.4, 0, 2.2 },
			{ 2.5, 0, 0.2, 1.7 },
			{ -2.5, 0, 0.2, 1.8 },
			{ 4.1, -0.4, 0, 1.1 },
			{ -4.1, -0.4, 0, 1.1 },
			{ 0.9, 1.5, 0, 1.5 },
		}, { detail = 3, colour = 0xFFFDF5 })
		local face = Bits.on(cloud, Bits.face(Shape, 2.4, { mood = "sleep" }), 0, 0.3, Shape.new())
		return toon(make, cloud, face, { shade = 0.17, level = -0.05, strokes = 0 })
	end,
	["toon/decor_swing_seat"] = function(make)
		-- Hangs from the origin: ropes and half a tyre.
		local Shape = make.Shape
		local seat = Shape.new()
		for _, side in { -1, 1 } do
			seat:Add(
				Shape.tube(
					{ { side * 2.2, 0, 0 }, { side * 2, -4, 0 }, { side * 1.75, -7.4, 0 } },
					0.17,
					{ sides = 5, colour = 0xD9A05B }
				)
			)
			seat:Add(Shape.ball(0.7, 2):Paint(GOLD), side * 1.8, -6.7, 0)
		end
		seat:Add(
			Shape.sheet(4, 2.6, {
				cells = { 6, 2 },
				thick = 0.45,
				colour = RED,
				height = function(u)
					return 0.8 * (2 * u - 1) ^ 2
				end,
			}),
			0,
			-8,
			0
		)
		return toon(make, seat, nil, { strokes = 0, line = 0.12 })
	end,

	-- A present that is far too quiet.
	["toon/decor_box"] = function(make)
		local Shape = make.Shape
		local box = Shape.box(
			Vector3.new(4.6, 4, 4.6),
			{ round = 0.4, steps = 2, cells = 3, bulge = 0.2, colour = BLUE }
		)
			:Taper(1.08, 0.95)
			:Move(0, 2, 0)
		box:Split(function(x, y, z)
			return math.sin((x + z) * 1.6 + y * 0.2) - 0.2
		end, 0x8FD6FF)
		local face =
			Bits.on(box, Bits.face(Shape, 2.6, { mood = "smile", look = { 0.6, 0.3 } }), 0, 2, Shape.new())
		return toon(make, box, face, { strokes = 0 })
	end,
	["toon/decor_box_lid"] = function(make)
		-- Hinged at its back edge.
		local Shape = make.Shape
		local lid = Shape.box(Vector3.new(5.2, 0.9, 5.2), { round = 0.35, steps = 2, colour = RED })
			:Move(0, 0.45, 2.5)
		for _, side in { -1, 1 } do
			lid:Add(
				Shape.ball(Vector3.new(2.1, 1.2, 0.9), 2):Paint(GOLD):Turn(0, 0, side * 24),
				side * 1,
				1.4,
				2.5
			)
		end
		lid:Add(Shape.ball(0.9, 2):Paint(GOLD), 0, 1.1, 2.5)
		return toon(make, lid, nil, { strokes = 0 })
	end,
	["toon/decor_box_duck"] = function(make)
		-- On a spring; its foot at the origin.
		local Shape = make.Shape
		local coil = {}
		for i = 0, 26 do
			local a = i / 26 * 5 * 2 * math.pi
			coil[i + 1] = { math.cos(a) * 0.9, i / 26 * 4, math.sin(a) * 0.9 }
		end
		local duck = Shape.tube(coil, 0.2, { sides = 4, smooth = 1, colour = 0xB9C4D8 })
		duck:Add(Shape.ball(Vector3.new(3.4, 3.2, 3.2), 3):Paint(GOLD), 0, 5.4, 0)
		duck:Add(Shape.ball(Vector3.new(1.9, 0.6, 1.5), 2):Paint(0xFF9F2E), 0, 5, 1.7)
		duck:Add(Shape.ball(Vector3.new(0.5, 1.4, 0.5), 1):Paint(GOLD):Turn(0, 0, -20), 0.2, 7.2, 0)
		for _, side in { -1, 1 } do
			duck:Add(
				Shape.ball(Vector3.new(0.7, 1.6, 1.4), 2):Paint(0xFFB52E):Turn(0, 0, side * 40),
				side * 1.8,
				5.2,
				0
			)
		end
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Bits.eye(Shape, 0.95, { look = { side * 0.8, side * 0.5 } }), side * 0.62, 6, 1.52)
		end
		return toon(make, duck, face, { strokes = 0 })
	end,

	-- A bowl that fills itself: berries come up from below for as long as somebody is hungry.
	["toon/decor_bowl"] = function(make)
		local Shape = make.Shape
		local bowl = Bits.pot(
			Shape,
			{ { 0, 0 }, { 2.4, 0 }, { 3.7, 1.1 }, { 4, 2.3 }, { 3.4, 2.4 }, { 3, 1.5 }, { 0, 1.2 } },
			0xFF9F2E,
			20
		)
		bowl:Split(function(_, y)
			return 0.32 - math.abs(y - 1.75)
		end, CREAM)
		local face =
			Bits.on(bowl, Bits.face(Shape, 2.4, { mood = "tongue", cheeks = 0xFF6F61 }), 0, 1.15, Shape.new())
		return toon(make, bowl, face, { strokes = 1 })
	end,
	["toon/decor_berries"] = function(make)
		-- The heap in the bowl, its middle at the origin.
		local Shape = make.Shape
		local heap = Shape.new()
		local list = { { 0, 1, 0, 1.7 } }
		Bits.around(5, function(a, i)
			table.insert(list, { math.cos(a) * 1.4, 0.6, math.sin(a) * 1.4, 1.5 + 0.1 * (i % 3) })
		end)
		Bits.around(8, function(a, i)
			table.insert(list, { math.cos(a) * 2.5, 0, math.sin(a) * 2.5, 1.35 + 0.1 * (i % 2) })
		end, 0.3)
		for i, b in list do
			heap:Add(
				Shape.ball(b[4], if b[1] == 0 then 2 else 1)
					:Paint(if i % 3 == 0 then 0x9A5BFF elseif i % 3 == 1 then RED else 0xFF7FA8),
				b[1],
				b[2],
				b[3]
			)
			if i % 3 == 1 then
				heap:Add(
					Shape.slab(Shape.Outline.leaf(0.9, 0.4, 2), 0.12, { colour = GREEN })
						:Turn(-60, i * 60, 0)
						:Minor(),
					b[1],
					b[2] + 0.75,
					b[3]
				)
			end
		end
		return toon(make, heap, nil, { strokes = 0, line = 0.11, unit = 2.4 })
	end,

	-- A cannon that shoots hats. They land on whoever stands around.
	["toon/decor_cannon"] = function(make)
		local Shape = make.Shape
		local cart = Shape.box(Vector3.new(2.6, 0.9, 4.8), { round = 0.3, steps = 1, colour = BARK })
			:Move(0, 1.4, -0.4)
		for _, side in { -1, 1 } do
			local wheel = Shape.lathe(
				{ { 0, 0.32 }, { 1.2, 0.3 }, { 1.7, 0.26 }, { 1.7, -0.26 }, { 1.2, -0.3 }, { 0, -0.32 } },
				{ sides = 14, colour = RED }
			)
			wheel:Add(Shape.ball(Vector3.new(0.8, 0.5, 0.8), 1):Paint(GOLD), 0, 0.3 * side, 0)
			cart:Add(wheel:Turn(0, 0, -90), side * 1.75, 1.7, 0.4)
		end
		return toon(make, cart, nil, { strokes = 0 })
	end,
	["toon/decor_cannon_barrel"] = function(make)
		-- Turns around the origin; looks along +z.
		local Shape = make.Shape
		local barrel = Bits.pot(Shape, {
			{ 0, -2.4 },
			{ 1, -2.2 },
			{ 1.7, -1.4 },
			{ 1.6, 0.4 },
			{ 1.35, 2.4 },
			{ 1.7, 2.9 },
			{ 1.7, 3.4 },
			{ 1.2, 3.5 },
			{ 1.1, 2.4 },
			{ 0, 2.2 },
		}, 0x4C5FA8, 14, { smooth = 1 })
		barrel:Split(function(_, y)
			return 0.3 - math.abs(y - 0.6)
		end, GOLD)
		barrel:Turn(90, 0, 0)
		barrel:Add(
			Shape.tube(Bits.ring(10, 1.5), 0.36, { closed = true, smooth = 1, sides = 4, colour = RED }),
			0,
			0,
			3.4
		)
		local top = Shape.new()
		-- The muzzle is the mouth; the eyes stand above it like a frog's.
		for _, side in { -1, 1 } do
			barrel:Add(Shape.ball(1.8, 1):Paint(0x4C5FA8), side * 0.95, 2, 2.2)
			top:Add(Bits.eye(Shape, 1.5, { look = { -side * 0.3, 0.2 } }), side * 0.95, 2.2, 3.12)
		end
		return toon(make, barrel, top, { strokes = 0 })
	end,

	-- Arrows that spin, slow down, and point at somebody: today's star.
	["toon/decor_sign"] = function(make)
		local Shape = make.Shape
		local post = Shape.tube(
			{ { 0, 0, 0 }, { 0.25, 2.6, 0 }, { -0.1, 5.2, 0 }, { 0, 6.8, 0 } },
			function(t)
				return 0.62 - 0.2 * t
			end,
			{ sides = 8, smooth = 2, cap = "round", colour = BARK }
		)
		post:Add(Shape.ball(1.1, 2):Paint(GOLD), 0, 7.1, 0)
		Bits.around(5, function(a, i)
			post:Add(
				Shape.ball(Vector3.new(1.4, 0.9, 1.2), 1, 2.6)
					:Paint(if i % 2 == 0 then 0xA9B4C8 else 0x97A3BA),
				math.cos(a) * 1,
				0.25,
				math.sin(a) * 1
			)
		end)
		return toon(make, post, nil, { strokes = 2 })
	end,
	["toon/decor_sign_arrow"] = function(make)
		-- Points along +z, turns around the origin; it hangs in front of the post.
		local Shape = make.Shape
		local arrow = Shape.slab({
			{ -2.6, -0.8 },
			{ 1.4, -0.9 },
			{ 1.4, -1.5 },
			{ 3.5, 0 },
			{ 1.4, 1.5 },
			{ 1.4, 0.9 },
			{ -2.6, 0.8 },
			{ -2.1, 0 },
		}, 0.5, { round = 0.15, steps = 1, colour = GOLD }):Move(0, 0, 0.95)
		local face = Bits.face(Shape, 1.9, { mood = "wow", cheeks = false }):Move(0.6, 0.1, 1.28)
		local back =
			Bits.face(Shape, 1.9, { mood = "laugh", cheeks = false }):Turn(0, 180, 0):Move(1.7, 0.1, 0.62)
		local pieces = toon(make, arrow, face:Add(back), { strokes = 0, shade = 0.15 })
		pieces[1].shape:Turn(0, -90, 0)
		return pieces
	end,

	-- An apple tree with a cold.
	["toon/decor_tree"] = function(make)
		local Shape = make.Shape
		local tree = Shape.tube({ { 0, 0, 0 }, { -0.3, 2.4, 0 }, { 0.2, 5, 0 } }, function(t)
			return 1.5 - 0.5 * t + 0.9 * math.max(0, 0.22 - t) * 4
		end, { sides = 10, smooth = 2, colour = BARK })
		local face =
			Bits.on(tree, Bits.face(Shape, 1.9, { mood = "wow", look = { 0, 0.7 } }), 0, 2.7, Shape.new())
		tree:Add(Shape.ball(Vector3.new(0.9, 0.75, 0.9), 2):Paint(RED), 0, 2.5, 1.45)
		return toon(make, tree, face, { strokes = 2 })
	end,
	["toon/decor_tree_crown"] = function(make)
		local Shape = make.Shape
		local crown = Shape.bunch({
			{ 0, 0, 0, 3 },
			{ 2.5, -0.7, 0.5, 2.1 },
			{ -2.6, -0.5, 0.2, 2.2 },
			{ -0.5, 2, 0, 2.3 },
			{ 1.2, 1.2, 1.2, 1.8 },
		}, { detail = 3, colour = GREEN })
		local fruit = Shape.new()
		for _, at in
			{
				{ 2.4, -0.9, 2.3 },
				{ -2.3, -1.2, 2 },
				{ -0.6, 1.5, 2.5 },
				{ 0.3, -1.6, 2.8 },
				{ 3.4, 0.4, 0.8 },
			}
		do
			fruit:Add(Shape.ball(1.15, 2):Paint(RED), at[1], at[2], at[3])
		end
		return make.Craft.pieces(
			toon(make, crown, nil, { shine = true }),
			toon(make, fruit:Minor(), nil, { strokes = 0, unit = 2 })
		)
	end,
	["toon/decor_apple"] = function(make)
		local Shape = make.Shape
		local apple = Bits.pot(
			Shape,
			{ { 0, 0.05 }, { 0.4, 0 }, { 0.72, 0.5 }, { 0.62, 1 }, { 0.2, 1.1 }, { 0, 0.95 } },
			RED,
			9
		)
		apple:Add(
			Shape.slab(Shape.Outline.leaf(0.7, 0.35, 2), 0.12, { colour = GREEN }):Turn(-50, 0, 0),
			0.2,
			1.25,
			0
		)
		return toon(make, apple, nil, { strokes = 0, line = 0.09, unit = 1.2, shine = true })
	end,

	-- A hole. Two of them. Where one ends the other begins.
	["toon/decor_hole"] = function(make)
		local Shape = make.Shape
		local rim = Shape.tube(
			Bits.ring(18, function(a)
				return 2.55 + 0.14 * math.sin(a * 5 + 1)
			end, true, 0.12),
			0.24,
			{ closed = true, sides = 5, colour = 0x3A3357 }
		)
		local hole = Bits.pot(Shape, { { 0, 0.02 }, { 2.5, 0.02 }, { 2.5, 0.12 }, { 0, 0.14 } }, 0x0D0B1C, 18)
		-- Two eyes in the dark.
		local eyes = Shape.new()
		for _, side in { -1, 1 } do
			eyes:Add(Bits.eye(Shape, 0.62, { look = { 0, 0.6 } }):Turn(-90, 0, 0), side * 0.42, 0.24, -0.5)
		end
		local pieces = toon(make, rim, nil, { strokes = 0, line = 0.1 })
		pieces[1].shape:Add(hole:Calm(1)):Add(eyes)
		return pieces
	end,

	-- The Meadow Express: a snail with a saddle, always on her round.
	["toon/decor_snail"] = function(make)
		local Shape = make.Shape
		local skin = 0xFFD9A0
		local snail = Shape.tube(
			{ { 0, 0.75, -4.2 }, { 0, 0.85, -1 }, { 0, 0.95, 2 }, { 0, 2, 3.7 }, { 0, 3.3, 4.2 } },
			function(t)
				return 0.35 + 1 * math.sin(math.min(1, t * 1.35 + 0.05) * math.pi * 0.62)
			end,
			{ sides = 9, smooth = 2, colour = skin }
		)
		snail:Flat(0.05)
		local shell = Shape.lathe(
			{ { 0, 1.4 }, { 1.4, 1.25 }, { 2.7, 0.4 }, { 2.7, -0.4 }, { 1.4, -1.25 }, { 0, -1.4 } },
			{ sides = 14, colour = 0xFF6F9F }
		)
		for _, side in { -1, 1 } do
			local swirl = {}
			for i = 0, 10 do
				local a = i / 10 * 3.6 * math.pi
				local r = 0.3 + i / 10 * 1.9
				swirl[i + 1] = { math.cos(a) * r, side * (1.42 - 0.13 * r * r), math.sin(a) * r }
			end
			shell:Add(Shape.tube(swirl, 0.24, { sides = 4, smooth = 1, colour = 0xFFE3EE }):Minor())
		end
		snail:Add(shell:Turn(0, 0, -90), 0, 3.2, -1)
		snail:Add(
			Shape.box(Vector3.new(2.2, 0.6, 2.4), { round = 0.28, steps = 1, colour = BLUE }),
			0,
			5.95,
			-1
		)
		snail:Add(
			Shape.box(Vector3.new(2.2, 1.6, 0.55), { round = 0.25, steps = 1, colour = BLUE }),
			0,
			6.7,
			-2.1
		)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			snail:Add(
				Shape.tube(
					{ { side * 0.4, 3.6, 4.2 }, { side * 0.9, 5.4, 4.5 } },
					0.2,
					{ sides = 5, colour = skin }
				)
			)
			snail:Add(Shape.ball(0.95, 2):Paint(skin), side * 0.9, 5.7, 4.4)
			face:Add(Bits.eye(Shape, 1, { look = { 0, -0.1 } }), side * 0.9, 5.7, 4.75)
		end
		face:Add(Bits.line(Shape, { { -0.6, 0.2 }, { 0, -0.2 }, { 0.6, 0.2 } }, 0.13), 0, 3, 5.35)
		return toon(make, snail, face, { strokes = 0 })
	end,

	-- A gong of a sun: whoever hits it wakes the whole ranch up.
	["toon/decor_gong"] = function(make)
		local Shape = make.Shape
		local frame = Shape.new()
		for _, side in { -1, 1 } do
			frame:Add(
				Shape.tube(
					{ { side * 3.4, 0, 0 }, { side * 3.2, 4, 0 }, { side * 3.6, 7.6, 0 } },
					0.42,
					{ sides = 7, smooth = 1, cap = "round", colour = BARK }
				)
			)
			frame:Add(Shape.ball(Vector3.new(1.8, 0.9, 2.6), 2):Paint(0x97A3BA), side * 3.4, 0.35, 0)
			frame:Add(Shape.ball(1.1, 2):Paint(RED), side * 3.6, 7.8, 0)
		end
		frame:Add(
			Shape.tube(
				{ { -4.4, 6.9, 0 }, { 0, 7.5, 0 }, { 4.4, 6.9, 0 } },
				0.42,
				{ sides = 7, smooth = 2, cap = "round", colour = BARK }
			)
		)
		return toon(make, frame, nil, { strokes = 2 })
	end,
	["toon/decor_gong_sun"] = function(make)
		-- Hangs from the origin.
		local Shape = make.Shape
		local rays = {}
		for i = 0, 23 do
			local a = i / 24 * 2 * math.pi
			local r = if i % 2 == 0 then 3 else 2.1
			rays[i + 1] = { math.cos(a) * r, math.sin(a) * r }
		end
		local sun = Shape.slab(rays, 0.6, { round = 0.2, steps = 1, colour = 0xFF9F2E }):Move(0, -3, 0)
		sun:Add(
			Shape.lathe(
				{ { 0, 0.6 }, { 1.4, 0.5 }, { 2.1, 0 }, { 0, 0 } },
				{ sides = 16, smooth = 1, colour = GOLD }
			)
				:Turn(90, 0, 0),
			0,
			-3,
			0.2
		)
		for _, side in { -1, 1 } do
			sun:Add(
				Shape.tube(
					{ { side * 1.3, 0, 0 }, { side * 1.1, -1.4, 0 } },
					0.12,
					{ sides = 4, colour = CREAM }
				)
					:Minor()
			)
		end
		local face = Bits.face(Shape, 2.2, { mood = "smile" }):Move(0, -2.95, 0.88)
		return toon(make, sun, face, { strokes = 0 })
	end,
}
