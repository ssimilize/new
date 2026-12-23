-- Decor of Film City: a cartoon of 1930, black, grey, one gold thing. What each does: src/client/Acts/film.luau.
local Bits = require(script.Parent.Parent.Bits)

local BLACK, DARK, MID, LIGHT, PALE = 0x1C1C1F, 0x3A3A3E, 0x8C8982, 0xC9C4B8, 0xEFEBE0

-- Pie-cut eyes and gloves come from the craft; `add` = what must stay as it is painted.
local function film(make, shape, add, options)
	local o = options or {}
	local pieces = make.Craft.film(shape, {
		unit = o.unit,
		rim = o.rim or 0.14,
		face = o.face,
		shine = o.shine,
		gold = make.colours.accent,
		contrast = o.contrast,
	})
	if add then
		return make.Craft.pieces(pieces, { make.Craft.piece(add, "SmoothPlastic") })
	end
	return pieces
end

local function hose(Shape, points, r, colour)
	return Shape.tube(points, r or 0.24, { sides = 5, smooth = 1, cap = "round", colour = colour or BLACK })
end

local function shoe(Shape, side, x, z)
	return Shape.ball(Vector3.new(1.3, 0.9, 2), 2):Paint(BLACK):Move(x * side, 0.42, z)
end

local function gloves(make, list)
	local out = make.Shape.new()
	for _, at in list do
		local glove = make.Craft.Details.glove(at[4] or 1.3)
		if at[5] then
			glove:Mirror("x")
		end
		out:Add(glove:Turn(0, 0, at[6] or 0), at[1], at[2], at[3])
	end
	return out
end

local function hat(Shape, r, colour, band)
	local out = Shape.lathe({
		{ 0, 1.5 * r },
		{ 0.8 * r, 1.45 * r },
		{ 0.72 * r, 0.2 * r },
		{ 1.3 * r, 0.16 * r },
		{ 1.3 * r, 0 },
		{ 0, 0 },
	}, { sides = 12, colour = colour })
	out:Split(function(_, y)
		return 0.16 * r - math.abs(y - 0.42 * r)
	end, band)
	return out
end

return {
	-- A film camera on legs. It has to have everybody in the picture.
	["film/decor_camera"] = function(make)
		local Shape = make.Shape
		local legs = Shape.new()
		for i = 0, 2 do
			local a = i / 3 * 2 * math.pi + math.pi / 2
			legs:Add(hose(Shape, {
				{ 0, 4.4, 0 },
				{ math.cos(a) * 1.7, 2.6, math.sin(a) * 1.7 },
				{ math.cos(a) * 1.9, 0.5, math.sin(a) * 1.9 },
			}, 0.24))
			legs:Add(
				Shape.ball(Vector3.new(1.2, 0.8, 1.6), 1):Paint(BLACK):Turn(0, 90 - math.deg(a), 0),
				math.cos(a) * 2.2,
				0.4,
				math.sin(a) * 2.2
			)
		end
		legs:Add(
			Shape.lathe({ { 0, 0.4 }, { 1, 0.3 }, { 1.1, -0.3 }, { 0, -0.4 } }, { sides = 10, colour = MID }),
			0,
			4.5,
			0
		)
		return film(make, legs, nil, { unit = 5 })
	end,
	["film/decor_camera_head"] = function(make)
		-- Turns on the legs; looks along +z.
		local Shape = make.Shape
		local body = Shape.box(Vector3.new(2.2, 2.6, 3.4), { round = 0.35, steps = 1, colour = DARK })
			:Move(0, 1.4, 0)
		for i, z in { -0.95, 0.95 } do
			local reel = Shape.lathe(
				{ { 0, 0.4 }, { 1.2, 0.4 }, { 1.3, 0.25 }, { 1.3, -0.25 }, { 1.2, -0.4 }, { 0, -0.4 } },
				{ sides = 14, colour = BLACK }
			):Turn(0, 0, 90)
			body:Add(reel, 0, 3.7 + 0.2 * i, z)
			for k = 0, 4 do
				local a = k / 5 * 2 * math.pi
				for _, side in { -1, 1 } do
					body:Add(
						Bits.disc(Shape, 0.45, 0.45, PALE, 7):Turn(0, side * 90, 0),
						side * 0.44,
						3.7 + 0.2 * i + math.sin(a) * 0.75,
						z + math.cos(a) * 0.75
					)
				end
			end
		end
		body:Add(
			Shape.lathe({ { 0, 1 }, { 1.05, 1.1 }, { 0.8, 0 }, { 0, 0 } }, { sides = 12, colour = BLACK })
				:Turn(90, 0, 0),
			0,
			1.5,
			1.7
		)
		-- The lens is its one eye.
		local eye = Bits.eye(Shape, 1.35, { look = { 0, 0.1 } }):Move(0, 1.5, 2.86)
		eye:Add(Shape.ball(0.5, 1):Paint(make.colours.accent), 0.8, 2.75, 1.6)
		return film(make, body, eye, { unit = 5 })
	end,

	-- A piano that has eaten its own keys and plays with its teeth.
	["film/decor_pianola"] = function(make)
		local Shape = make.Shape
		local box =
			Shape.box(Vector3.new(6.4, 6.4, 2.4), { round = 0.4, steps = 1, bulge = 0.15, colour = BLACK })
				:Move(0, 3.6, -0.6)
		box:Add(
			Shape.box(Vector3.new(6.8, 0.7, 2.9), { round = 0.25, steps = 1, colour = DARK }),
			0,
			6.9,
			-0.6
		)
		for _, side in { -1, 1 } do
			box:Add(shoe(Shape, side, 2.3, 0.4))
		end
		local add = Shape.new()
		for _, side in { -1, 1 } do
			add:Add(make.Craft.Details.eye(1.5, { white = 0xFFFFFF }), side * 1.2, 5.3, 0.62)
		end
		return film(make, box, add, { unit = 6 })
	end,
	["film/decor_pianola_teeth"] = function(make)
		-- The lower jaw with the keys; it goes up and down.
		local Shape = make.Shape
		local jaw = Shape.box(Vector3.new(6.2, 0.8, 1.8), { round = 0.3, steps = 1, colour = DARK })
		local keys = Shape.new()
		for i = 0, 7 do
			keys:Add(
				Shape.box(Vector3.new(0.66, 0.45, 1.7), { round = 0.1, steps = 1, colour = 0xFFFFFF }),
				-2.55 + i * 0.73,
				0.5,
				0.2
			)
			if i % 7 ~= 2 and i % 7 ~= 6 and i < 7 then
				keys:Add(
					Shape.box(Vector3.new(0.36, 0.3, 0.9), { round = 0.08, steps = 1, colour = BLACK }),
					-2.18 + i * 0.73,
					0.8,
					-0.1
				)
			end
		end
		return film(make, jaw, keys, { unit = 5 })
	end,

	-- A gentleman's umbrella stand, full of bananas. Nobody walks past twice.
	["film/decor_bananas"] = function(make)
		local Shape = make.Shape
		local crate = Shape.box(Vector3.new(4, 2.8, 3), { round = 0.2, steps = 1, colour = MID })
			:Move(0, 1.4, 0)
		for _, y in { 0.7, 2.1 } do
			crate:Add(Shape.box(Vector3.new(4.3, 0.5, 3.3), { colour = DARK }), 0, y, 0)
		end
		for _, side in { -1, 1 } do
			crate:Add(hose(Shape, { { side * 2, 1.9, 0 }, { side * 3.2, 1.3, 0.6 }, { side * 3, 2.7, 1.2 } }))
		end
		local add = gloves(make, { { 3, 3, 1.3, 1.2, false, -10 }, { -3, 3, 1.3, 1.2, true, 10 } })
		for i, x in { -1.1, 0, 1.1 } do
			add:Add(
				Shape.tube({ { x, 2.6, 0 }, { x + 0.1 * i - 0.2, 4, 0.2 }, { x + 0.5, 5.1, 0 } }, function(t)
					return 0.42 * math.sin((0.12 + 0.8 * t) * math.pi) + 0.06
				end, { sides = 5, smooth = 1, cap = "round", colour = make.colours.accent })
			)
		end
		return film(make, crate, add, { face = { 0, 1.45, 1.72, 1 } })
	end,
	["film/decor_peel"] = function(make)
		-- Lies on the ground, waiting.
		local Shape = make.Shape
		local peel = Shape.lathe(
			{ { 0, 1 }, { 0.2, 0.95 }, { 0.4, 0.4 }, { 0, 0.3 } },
			{ sides = 7, smooth = 1, colour = make.colours.accent }
		)
		Bits.around(4, function(a)
			peel:Add(Shape.tube({
				{ 0, 0.5, 0 },
				{ math.cos(a) * 0.7, 0.45, math.sin(a) * 0.7 },
				{ math.cos(a) * 1.5, 0.08, math.sin(a) * 1.5 },
			}, function(t)
				return 0.34 - 0.24 * t
			end, { sides = 4, smooth = 1, flat = 0.4, colour = make.colours.accent }))
		end)
		return { make.Craft.piece(peel, "SmoothPlastic") }
	end,

	-- Push down. Everybody holds their ears. Then: a flag that says it.
	["film/decor_plunger"] = function(make)
		local Shape = make.Shape
		local box = Shape.box(Vector3.new(3.6, 2.8, 3), { round = 0.3, steps = 1, colour = DARK })
			:Move(0, 1.4, 0)
		box:Add(
			Shape.lathe({ { 0, 0.4 }, { 0.8, 0.3 }, { 0.8, 0 } }, { sides = 10, colour = MID }),
			0,
			2.8,
			0
		)
		-- Three sticks beside it with a fuse.
		for i, at in { { 3.4, 0 }, { 4.1, 0.5 }, { 4, -0.5 } } do
			box:Add(
				Shape.lathe(
					{ { 0, 1.9 }, { 0.42, 1.8 }, { 0.42, 0.1 }, { 0, 0 } },
					{ sides = 8, colour = if i == 1 then LIGHT else MID }
				),
				at[1],
				0,
				at[2]
			)
		end
		box:Add(hose(Shape, { { 1.6, 0.4, 0.8 }, { 2.4, 0.15, 1.6 }, { 3.2, 0.4, 1 }, { 3.7, 2.4, 0 } }, 0.1))
		return film(make, box, nil, { face = { 0, 1.5, 1.56, 1.1 } })
	end,
	["film/decor_plunger_top"] = function(make)
		-- Goes down into the box; its foot at the origin.
		local Shape = make.Shape
		local top = Bits.post(Shape, { 0, -1, 0 }, { 0, 2.6, 0 }, 0.2, LIGHT, 6)
		top:Add(
			Shape.tube(
				{ { -1.5, 2.6, 0 }, { 0, 2.75, 0 }, { 1.5, 2.6, 0 } },
				0.34,
				{ sides = 7, smooth = 1, cap = "round", colour = make.colours.accent }
			)
		)
		return film(make, top, nil, { rim = 0.1 })
	end,
	["film/decor_flag"] = function(make)
		-- BANG, on a stick, from the origin.
		local Shape = make.Shape
		local flag = Bits.post(Shape, { 0, 0, 0 }, { 0, 4.4, 0 }, 0.12, DARK, 5)
		local burst = {}
		for i = 0, 15 do
			local a = i / 16 * 2 * math.pi
			local r = if i % 2 == 0 then 1 else 0.68
			burst[i + 1] = { math.cos(a) * r * 2.6, math.sin(a) * r * 1.7 }
		end
		flag:Add(Shape.slab(burst, 0.25, { round = 0.08, steps = 1, colour = PALE }), 0, 4.6, 0)
		local add = Bits.face(Shape, 1.6, { mood = "laugh", cheeks = false }):Move(0, 4.7, 0.2)
		return film(make, flag, add, { rim = 0.12 })
	end,

	-- A small cloud on a string. It follows whoever is happiest.
	["film/decor_cloud"] = function(make)
		-- The middle at the origin.
		local Shape = make.Shape
		local cloud = Shape.bunch(
			{ { 0, 0.3, 0, 1.6 }, { 1.8, 0, 0.1, 1.2 }, { -1.8, 0, 0.1, 1.25 }, { 0.6, 1, 0, 1.1 } },
			{ detail = 3, colour = LIGHT }
		)
		return film(make, cloud, nil, { face = { 0, 0.25, 1.62, 1 } })
	end,
	["film/decor_cloud_peg"] = function(make)
		local Shape = make.Shape
		local peg = Shape.lathe(
			{ { 0, 1.3 }, { 0.6, 1.2 }, { 0.5, 0.6 }, { 1.7, 0.4 }, { 1.8, 0 }, { 0, 0 } },
			{ sides = 12, colour = BLACK }
		)
		-- An umbrella, closed, just in case.
		peg:Add(
			Shape.lathe({ { 0, 4.2 }, { 0.2, 4 }, { 0.6, 1.4 }, { 0.1, 1 } }, { sides = 8, colour = DARK })
				:Turn(0, 0, -16),
			1.1,
			0.1,
			0.4
		)
		peg:Add(
			hose(Shape, { { 2.25, 4.1, 0.4 }, { 2.5, 4.9, 0.4 }, { 3, 4.8, 0.4 } }, 0.12, make.colours.accent)
		)
		return film(make, peg, nil, {})
	end,

	-- Clap! And nobody moves.
	["film/decor_clapper"] = function(make)
		local Shape = make.Shape
		local board = Shape.box(Vector3.new(7, 5, 0.8), { round = 0.25, steps = 1, colour = BLACK })
			:Move(0, 4.2, 0)
		for _, side in { -1, 1 } do
			board:Add(
				hose(Shape, { { side * 1.8, 2, 0 }, { side * 2.1, 1.2, 0.2 }, { side * 1.9, 0.5, 0 } }, 0.28)
			)
			board:Add(shoe(Shape, side, 2, 0.4))
		end
		local add = Shape.new()
		for i = 0, 5 do
			add:Add(
				Shape.slab(
					{ { -0.5, -0.5 }, { 0.2, -0.5 }, { 0.6, 0.5 }, { -0.1, 0.5 } },
					0.12,
					{ colour = 0xFFFFFF }
				),
				-2.9 + i * 1.15,
				6.15,
				0.44
			)
		end
		for _, side in { -1, 1 } do
			add:Add(make.Craft.Details.eye(1.4, { white = 0xFFFFFF }), side * 1.1, 4.4, 0.44)
		end
		add:Add(make.Craft.Details.smile(2), 0, 3.1, 0.44)
		return film(make, board, add, { unit = 6 })
	end,
	["film/decor_clapper_arm"] = function(make)
		-- Hinged at its left end.
		local Shape = make.Shape
		local arm = Shape.box(Vector3.new(7, 1.1, 0.8), { round = 0.2, steps = 1, colour = BLACK })
			:Move(3.5, 0.55, 0)
		local add = Shape.new()
		for i = 0, 5 do
			for _, z in { 0.44, -0.44 } do
				add:Add(
					Shape.slab(
						{ { -0.1, -0.5 }, { 0.6, -0.5 }, { 0.2, 0.5 }, { -0.5, 0.5 } },
						0.12,
						{ colour = 0xFFFFFF }
					),
					0.6 + i * 1.15,
					0.55,
					z
				)
			end
		end
		return film(make, arm, add, {})
	end,

	-- A gramophone that sings with its horn.
	["film/decor_gramophone"] = function(make)
		local Shape = make.Shape
		local box = Shape.box(Vector3.new(4.4, 2.2, 4.4), { round = 0.35, steps = 1, colour = DARK })
			:Move(0, 1.7, 0)
		for _, x in { -1.7, 1.7 } do
			for _, z in { -1.7, 1.7 } do
				box:Add(Shape.ball(Vector3.new(0.9, 1.1, 0.9), 1):Paint(BLACK), x, 0.45, z)
			end
		end
		box:Add(hose(Shape, { { 2.2, 1.7, 0 }, { 3, 1.7, 0 }, { 3, 2.5, 0.5 } }, 0.15, make.colours.accent))
		box:Add(hose(Shape, { { 0, 2.6, -1.8 }, { 0, 4.4, -2.1 }, { 0, 5.1, -1.2 } }, 0.32, MID))
		return film(make, box, nil, { face = { 0, 1.75, 2.26, 1.1 } })
	end,
	["film/decor_horn"] = function(make)
		-- Opens along +z from the origin.
		local Shape = make.Shape
		local horn = Shape.lathe({
			{ 0.35, 0 },
			{ 0.5, 1 },
			{ 1, 2.2 },
			{ 2.4, 3.2 },
			{ 2.7, 3.2 },
			{ 2.4, 3.05 },
			{ 0.8, 2 },
			{ 0, 1 },
		}, {
			sides = 16,
			smooth = 1,
			colour = make.colours.accent,
			wave = function(a, t)
				return 1 + 0.07 * math.sin(a * 8) * math.sin(math.min(1, t) * math.pi)
			end,
		}):Turn(90, 0, 0)
		return film(make, horn, nil, { shine = false })
	end,
	["film/decor_record"] = function(make)
		local Shape = make.Shape
		local record = Shape.lathe(
			{ { 0, 0.18 }, { 1.7, 0.16 }, { 1.8, 0.08 }, { 1.7, 0 }, { 0, 0 } },
			{ sides = 16, colour = BLACK }
		)
		local add = Bits.disc(Shape, 1.1, 1.1, PALE, 10):Turn(-90, 0, 0):Move(0, 0.2, 0)
		add:Add(Shape.ball(0.3, 1):Paint(BLACK), 0.32, 0.2, 0)
		return film(make, record, add, { rim = 0.08 })
	end,

	-- A lamp that looks for a star, and finds one every time.
	["film/decor_spot"] = function(make)
		local Shape = make.Shape
		local stand = Shape.lathe(
			{ { 0, 0.8 }, { 2, 0.6 }, { 2.3, 0 }, { 0, 0 } },
			{ sides = 14, colour = BLACK }
		)
		stand:Add(Bits.post(Shape, { 0, 0.5, 0 }, { 0, 6, 0 }, 0.3, DARK, 7))
		stand:Add(
			hose(
				Shape,
				{ { -1.6, 7.6, 0 }, { -1.6, 6.3, 0 }, { 0, 6, 0 }, { 1.6, 6.3, 0 }, { 1.6, 7.6, 0 } },
				0.24,
				DARK
			)
		)
		return film(make, stand, nil, {})
	end,
	["film/decor_spot_lamp"] = function(make)
		-- Turns around the origin, shines along +z.
		local Shape = make.Shape
		local can = Shape.lathe(
			{ { 0, -1.8 }, { 1, -1.6 }, { 1.4, -0.4 }, { 1.4, 1.4 }, { 1.7, 1.7 }, { 1.4, 1.8 }, { 0, 1.2 } },
			{ sides = 14, smooth = 1, colour = BLACK }
		):Turn(90, 0, 0)
		for i = -1, 1 do
			can:Add(
				Shape.box(Vector3.new(1.9, 0.18, 0.4), { round = 0.05, steps = 1, colour = LIGHT }),
				0,
				1.35,
				-0.4 + i * 0.6
			)
		end
		local pieces = film(make, can, nil, {})
		local glass = Shape.ball(Vector3.new(2.6, 2.6, 0.8), 2):Paint(0xD8C68A):Move(0, 0, 1.55)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(make.Craft.Details.eye(0.8, { white = 0xFFFFFF }), side * 0.5, 0.2, 1.98)
		end
		return make.Craft.pieces(
			pieces,
			{ make.Craft.piece(glass, "Neon", { light = true }), make.Craft.piece(face, "SmoothPlastic") }
		)
	end,

	-- Sit down, take the megaphone, and everybody has to act.
	["film/decor_director"] = function(make)
		local Shape = make.Shape
		local chair = Shape.new()
		for _, z in { -1.3, 1.3 } do
			chair:Add(hose(Shape, { { -1.7, 0.2, z }, { 1.7, 3, z } }, 0.2, MID))
			chair:Add(hose(Shape, { { 1.7, 0.2, z }, { -1.7, 3, z } }, 0.2, MID))
		end
		for _, side in { -1, 1 } do
			chair:Add(Shape.box(Vector3.new(0.5, 0.4, 3.2), { colour = MID }), side * 1.8, 4.4, 0)
			chair:Add(hose(Shape, { { side * 1.8, 2.8, -1.3 }, { side * 1.8, 6.8, -1.5 } }, 0.2, MID))
			chair:Add(hose(Shape, { { side * 1.8, 2.8, 1.3 }, { side * 1.8, 4.4, 1.3 } }, 0.2, MID))
		end
		chair:Add(
			Shape.box(Vector3.new(3.6, 0.35, 2.8), { round = 0.12, steps = 1, bulge = -0.1, colour = BLACK }),
			0,
			3,
			0
		)
		chair:Add(
			Shape.box(Vector3.new(3.8, 1.9, 0.35), { round = 0.12, steps = 1, colour = BLACK }),
			0,
			6,
			-1.5
		)
		local add = Shape.slab(Shape.Outline.star(5, 0.75, 0.35), 0.12, { colour = make.colours.accent })
			:Move(0, 6, -1.72)
		add:Add(Bits.face(Shape, 1.4, { mood = "smile", cheeks = false }), 0, 6, -1.26)
		return film(make, chair, add, { rim = 0.1, shine = false })
	end,
	["film/decor_megaphone"] = function(make)
		-- Opens along +z.
		local Shape = make.Shape
		local cone = Shape.lathe(
			{ { 0.35, -1.4 }, { 0.5, -1.2 }, { 1.1, 1.2 }, { 1.25, 1.3 }, { 1, 1.2 }, { 0, -0.6 } },
			{ sides = 12, colour = make.colours.accent }
		):Turn(90, 0, 0)
		return film(make, cone, nil, { rim = 0.1, shine = false })
	end,

	-- A lamp post who has waited all day for the night, to dance.
	["film/decor_lamp"] = function(make)
		local Shape = make.Shape
		local foot = Shape.lathe(
			{ { 0, 0.9 }, { 1.1, 0.7 }, { 1.7, 0.2 }, { 1.7, 0 }, { 0, 0 } },
			{ sides = 12, colour = BLACK }
		)
		return film(make, foot, nil, {})
	end,
	["film/decor_lamp_body"] = function(make)
		-- Sways around its foot, at the origin.
		local Shape = make.Shape
		local post = hose(Shape, { { 0, 0, 0 }, { 0.3, 3, 0 }, { -0.2, 6.4, 0 }, { 0, 7.6, 0 } }, 0.32)
		for _, side in { -1, 1 } do
			post:Add(hose(Shape, { { 0, 5, 0 }, { side * 1.6, 4.4, 0.4 }, { side * 2.2, 5.6, 0.8 } }, 0.2))
		end
		post:Add(hat(Shape, 1.15, BLACK, make.colours.accent):Turn(0, 0, -8), 0, 10.1, 0)
		local pieces = film(make, post, nil, { unit = 6 })
		local glow = Shape.ball(2.7, 3):Paint(0xD8C68A):Move(0, 8.9, 0)
		local add = gloves(make, { { 2.3, 5.9, 0.9, 1.2, false, -10 }, { -2.3, 5.9, 0.9, 1.2, true, 10 } })
		for _, side in { -1, 1 } do
			add:Add(make.Craft.Details.eye(0.8, { white = 0xFFFFFF }), side * 0.45, 9.1, 1.33)
		end
		add:Add(make.Craft.Details.smile(1.2), 0, 8.45, 1.32)
		return make.Craft.pieces(
			pieces,
			{ make.Craft.piece(glow, "Neon", { light = true }), make.Craft.piece(add, "SmoothPlastic") }
		)
	end,

	-- A steam engine for small passengers; it goes around its own station.
	["film/decor_station"] = function(make)
		local Shape = make.Shape
		local base = Shape.tube(
			Bits.ring(20, 5.3, true),
			0.16,
			{ closed = true, smooth = 1, sides = 4, colour = LIGHT }
		):Move(0, 0.4, 0)
		base:Add(
			Shape.tube(
				Bits.ring(20, 6.5, true),
				0.16,
				{ closed = true, smooth = 1, sides = 4, colour = LIGHT }
			),
			0,
			0.4,
			0
		)
		Bits.around(16, function(a)
			base:Add(
				Shape.box(Vector3.new(2.2, 0.25, 0.6), { colour = DARK }):Turn(0, -math.deg(a), 0),
				math.cos(a) * 5.9,
				0.15,
				math.sin(a) * 5.9
			)
		end)
		-- A clock on a post is all the station there is.
		base:Add(Shape.lathe({ { 0, 0.6 }, { 1.4, 0.5 }, { 1.6, 0 } }, { sides = 12, colour = BLACK }))
		base:Add(Bits.post(Shape, { 0, 0.4, 0 }, { 0, 5, 0 }, 0.24, BLACK, 6))
		base:Add(
			Shape.lathe(
				{ { 0, 0.4 }, { 1.3, 0.4 }, { 1.5, 0 }, { 1.3, -0.4 }, { 0, -0.4 } },
				{ sides = 14, colour = PALE }
			):Turn(90, 0, 0),
			0,
			6.2,
			0
		)
		return film(make, base, nil, { unit = 8, rim = 0.1, shine = false, face = { 0, 6.3, 0.44, 0.95 } })
	end,
	["film/decor_engine"] = function(make)
		-- Drives along +z, its wheels on y = 0.
		local Shape = make.Shape
		local engine = Shape.lathe(
			{ { 0, 1.5 }, { 0.9, 1.4 }, { 1, 1 }, { 1, -1.2 }, { 0, -1.2 } },
			{ sides = 12, colour = BLACK }
		)
			:Turn(90, 0, 0)
			:Move(0, 1.9, 0.7)
		engine:Add(
			Shape.box(Vector3.new(2.2, 2.4, 1.6), { round = 0.2, steps = 1, colour = DARK }),
			0,
			2.4,
			-1.2
		)
		engine:Add(
			Shape.box(Vector3.new(2.8, 0.35, 2.2), { round = 0.12, steps = 1, colour = BLACK }),
			0,
			3.75,
			-1.2
		)
		engine:Add(
			Shape.lathe(
				{ { 0, 1.3 }, { 0.6, 1.3 }, { 0.35, 0.6 }, { 0.35, 0 } },
				{ sides = 9, colour = make.colours.accent }
			),
			0,
			2.7,
			1.2
		)
		for _, side in { -1, 1 } do
			for _, z in { -1.2, 0.3, 1.5 } do
				engine:Add(
					Shape.lathe(
						{ { 0, 0.16 }, { 0.6, 0.14 }, { 0.65, 0 }, { 0.6, -0.14 }, { 0, -0.16 } },
						{ sides = 9, colour = MID }
					):Turn(0, 0, 90),
					side * 0.95,
					0.65,
					z
				)
			end
		end
		return film(make, engine, nil, { rim = 0.1, face = { 0, 2, 2.24, 0.62 } })
	end,
	["film/decor_wagon"] = function(make)
		local Shape = make.Shape
		local wagon = Shape.box(Vector3.new(2.2, 1, 2.6), { round = 0.2, steps = 1, colour = MID })
			:Move(0, 1.3, 0)
		wagon:Add(
			Shape.box(Vector3.new(1.7, 0.5, 2.1), { round = 0.1, steps = 1, colour = BLACK }),
			0,
			1.65,
			0
		)
		for _, side in { -1, 1 } do
			for _, z in { -0.8, 0.8 } do
				wagon:Add(
					Shape.lathe(
						{ { 0, 0.16 }, { 0.6, 0.14 }, { 0.65, 0 }, { 0.6, -0.14 }, { 0, -0.16 } },
						{ sides = 9, colour = DARK }
					):Turn(0, 0, 90),
					side * 0.95,
					0.65,
					z
				)
			end
		end
		return film(make, wagon, nil, { rim = 0.1 })
	end,

	-- A revolving door. Whoever goes in comes out as somebody else.
	["film/decor_door"] = function(make)
		local Shape = make.Shape
		local frame = Shape.new()
		for _, x in { -1, 1 } do
			local wall = Shape.sheet(1, 1, {
				cells = { 6, 1 },
				thick = 0.35,
				colour = DARK,
				at = function(u, v)
					local a = (u - 0.5) * 1.7 + (if x > 0 then 0 else math.pi)
					return math.cos(a) * 3.2, (1 - v) * 7, -math.sin(a) * 3.2
				end,
			})
			frame:Add(wall)
		end
		frame:Add(
			Shape.lathe(
				{ { 0, 1.4 }, { 2.6, 1.2 }, { 3.7, 0.4 }, { 3.7, 0 }, { 0, 0 } },
				{ sides = 18, colour = BLACK }
			),
			0,
			7,
			0
		)
		frame:Add(Shape.lathe({ { 0, 0.3 }, { 3.5, 0.25 }, { 3.7, 0 } }, { sides = 18, colour = MID }))
		frame:Add(hat(Shape, 1.2, BLACK, make.colours.accent), 0, 8.3, 0)
		local add = Shape.new()
		for _, side in { -1, 1 } do
			add:Add(make.Craft.Details.eye(1, { white = 0xFFFFFF }), side * 0.8, 7.55, 3.62)
		end
		return film(make, frame, add, { unit = 7, rim = 0.12, shine = false })
	end,
	["film/decor_door_wings"] = function(make)
		-- Turn around y.
		local Shape = make.Shape
		local wings = Bits.post(Shape, { 0, 0.2, 0 }, { 0, 7, 0 }, 0.22, make.colours.accent, 6)
		for i = 0, 3 do
			local a = i * 90
			local pane = Shape.new()
			pane:Add(Shape.box(Vector3.new(0.2, 6.2, 0.25), { colour = LIGHT }), 2.7, 3.5, 0)
			pane:Add(Shape.box(Vector3.new(2.7, 0.25, 0.2), { colour = LIGHT }), 1.4, 6.5, 0)
			pane:Add(Shape.box(Vector3.new(2.7, 1.6, 0.2), { colour = MID }), 1.4, 1.2, 0)
			wings:Add(pane:Turn(0, a, 0))
		end
		return film(make, wings, nil, { rim = 0.08, shine = false })
	end,
}
