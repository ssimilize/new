-- Decor of the Painted Forest: thick strokes, drips, things that paint back. What each does: src/client/Acts/painted.luau.
local Bits = require(script.Parent.Parent.Bits)

local BLUE, ROSE, GOLD, GREEN, NIGHT, CREAM = 0x3E6FC4, 0xD9577E, 0xF2C14E, 0x5E9E6E, 0x2E3F7A, 0xF6EEDC
local WOOD = 0x9C6B45

-- calm = parts whose faces must stay free of strokes: function(x, y, z, nx, ny, nz) -> boolean.
local function painted(make, shape, face, options)
	local o = options or {}
	local pieces = make.Craft.painted(shape, {
		unit = o.unit,
		seed = o.seed or 3,
		strokes = o.strokes or 26,
		size = o.size or 0.24,
		drips = o.drips or 3,
		accents = o.accents or { GOLD, ROSE, 0x8FB4F0 },
		flow = o.flow,
		where = o.where,
	})
	if face then
		pieces[1].shape:Add(face)
	end
	if o.more then
		return make.Craft.pieces(pieces, { o.more })
	end
	return pieces
end

local function brush(Shape, from, to, r, handle, hair)
	-- A big brush from its handle's end to its tip.
	local function at(t)
		return {
			from[1] + (to[1] - from[1]) * t,
			from[2] + (to[2] - from[2]) * t,
			from[3] + (to[3] - from[3]) * t,
		}
	end
	local out = Shape.tube({ at(0), at(0.35), at(0.68) }, function(t)
		return r * (0.45 + 0.35 * math.sin(t * math.pi) + 0.15 * t)
	end, { sides = 7, smooth = 1, cap = "round", colour = handle })
	out:Add(Bits.post(Shape, at(0.66), at(0.78), r * 0.85, 0xC9CED8, 8))
	out:Add(Shape.tube({ at(0.77), at(0.88), at(1) }, function(t)
		return r * math.max(0.06, 0.8 + 0.5 * math.sin(t * 2.6) - 0.95 * t)
	end, { sides = 8, smooth = 1, cap = "point", colour = hair }))
	return out
end

local function blob(Shape, r, h, colour, seed)
	return Shape.lathe({ { 0, h }, { r * 0.7, h * 0.9 }, { r, h * 0.25 }, { r * 0.98, 0 } }, {
		sides = 14,
		smooth = 1,
		colour = colour,
		wave = function(a)
			return 1 + 0.1 * math.sin(a * 3 + seed) + 0.07 * math.sin(a * 5 + seed * 2)
		end,
	})
end

return {
	-- An easel that walks around you, thinks, and paints you.
	["painted/decor_easel"] = function(make)
		local Shape = make.Shape
		local easel = Shape.new()
		for _, side in { -1, 1 } do
			easel:Add(
				Shape.tube(
					{ { side * 2.4, 0.2, 0.6 }, { side * 1.5, 4, 0.1 }, { side * 0.5, 9.2, -0.5 } },
					0.36,
					{ sides = 6, smooth = 1, cap = "round", colour = WOOD }
				)
			)
			easel:Add(Shape.ball(Vector3.new(1.2, 0.7, 1.8), 1):Paint(NIGHT), side * 2.45, 0.35, 1)
		end
		easel:Add(
			Shape.tube(
				{ { 0, 0.2, -3 }, { 0, 5, -1.4 }, { 0, 8.8, -0.6 } },
				0.34,
				{ sides = 6, smooth = 1, cap = "round", colour = WOOD }
			)
		)
		easel:Add(
			Shape.box(Vector3.new(5.4, 0.5, 1.2), { round = 0.2, steps = 1, colour = WOOD }),
			0,
			2.7,
			0.7
		)
		-- A beret.
		easel:Add(
			Shape.lathe(
				{ { 0, 1 }, { 1.3, 0.8 }, { 1.7, 0.3 }, { 1, 0 }, { 0, 0 } },
				{ sides = 12, smooth = 1, colour = ROSE }
			):Turn(0, 0, 14),
			0.2,
			9.4,
			-0.4
		)
		easel:Add(Shape.ball(0.4, 1):Paint(ROSE), 0, 10.5, -0.4)
		-- An arm with a brush.
		easel:Add(
			Shape.tube(
				{ { 1.3, 5, 0.2 }, { 3, 4.4, 0.8 }, { 3.6, 5.6, 1.6 } },
				0.2,
				{ sides = 5, smooth = 1, colour = WOOD }
			)
		)
		easel:Add(brush(Shape, { 4, 4.4, 1.5 }, { 3.2, 7.6, 1.9 }, 0.36, BLUE, GOLD))
		return painted(make, easel, nil, { unit = 6, strokes = 14 })
	end,
	["painted/decor_canvas"] = function(make)
		-- Its foot at the origin, a little tilted by the easel.
		local Shape = make.Shape
		local canvas = Shape.box(Vector3.new(4.8, 4.8, 0.4), { round = 0.1, steps = 1, colour = 0xFFFAEC })
			:Move(0, 2.4, 0)
		local face = Bits.face(Shape, 2.1, { mood = "smile" }):Move(0, 2.9, 0.26)
		return painted(make, canvas, face, {
			strokes = 10,
			drips = 0,
			accents = { 0xBFD9F6, 0xF6D3DC },
			where = function(_, y, _, _, _, nz)
				return nz > 0.5 and y < 1.4
			end,
		})
	end,

	-- Three puddles. Hop in, and see where you have been.
	["painted/decor_puddles"] = function(make)
		local Shape = make.Shape
		local p = blob(Shape, 2.5, 0.3, 0xE8556F, 1):Move(-3, 0, 0.8)
		p:Add(blob(Shape, 2.1, 0.32, 0xF2C14E, 2), 1.6, 0, 2.3)
		p:Add(blob(Shape, 2.4, 0.34, 0x3E8FE0, 4), 1.8, 0, -2.2)
		p:Add(blob(Shape, 0.6, 0.2, 0xE8556F, 3), -0.6, 0, -1.4)
			:Add(blob(Shape, 0.5, 0.2, 0x3E8FE0, 5), 4.4, 0, 0.6)
		local face = Shape.new()
		for i, at in { { -3, 0.8 }, { 1.6, 2.3 }, { 1.8, -2.2 } } do
			face:Add(
				Bits.face(Shape, 1.7, { mood = ({ "smile", "laugh", "wow" })[i], cheeks = false })
					:Turn(-90, 0, 0),
				at[1],
				0.42,
				at[2]
			)
		end
		local pieces = painted(make, p, face, { unit = 7, strokes = 16, drips = 0 })
		pieces[1].reflectance = 0.1
		return pieces
	end,

	-- Paint falls over a cliff, all colours at once, and none of them mixes.
	["painted/decor_falls"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local rock = Shape.bunch({
				{ -3.6, 4, -1, 2.5 },
				{ 3.6, 4.4, -1, 2.6 },
				{ -3.4, 1.2, -0.6, 2.6 },
				{ 3.5, 1.2, -0.6, 2.7 },
				{ 0, 7.4, -1.6, 2.7 },
				{ -2, 6.6, -1.4, 2.2 },
				{ 2.1, 6.9, -1.4, 2.2 },
			}, { detail = 2, colour = 0x6E7FB4 })
			rock:Flat(0)
			rock:Add(
				Shape.lathe(
					{ { 4.4, 0.1 }, { 5, 0.5 }, { 4.8, 1 }, { 4.2, 0.9 } },
					{ sides = 16, colour = 0x6E7FB4 }
				)
					:Scale(1, 1, 0.62),
				0,
				0,
				2.4
			)
			local face = Shape.new()
			for _, side in { -1, 1 } do
				face:Add(Bits.eye(Shape, 1.2, { look = { 0, -0.8 } }), side * 0.85, 8.1, 0.95)
			end
			local paint = Shape.new()
			for i, colour in { 0xE8556F, 0xF28C3A, 0xF2C14E, 0x5FBF6E, 0x3E8FE0, 0x8A5FD0 } do
				local x = (i - 3.5) * 0.78
				paint:Add(Shape.sheet(0.78, 8, {
					cells = { 1, 9 },
					thick = 0.25,
					colour = colour,
					at = function(u, v)
						local drop = math.max(0, v - 0.22) / 0.78
						return x + (u - 0.5) * 0.8 * (1 + 0.5 * drop),
							7.1 - 6.4 * drop ^ 1.3,
							0.2 + 1.3 * math.min(1, v * 3) + 0.4 * drop + 0.16 * math.sin(i * 2 + v * 5)
					end,
				}))
			end
			local pool = Shape.lathe(
				{ { 0, 1.02 }, { 4.5, 1.02 }, { 4.6, 0.7 } },
				{ sides = 16, colour = 0x3E8FE0 }
			)
				:Scale(1, 1, 0.62)
				:Move(0, 0, 2.4)
			pool:Fine(1.6):Paint(function(x)
				local n = math.clamp(math.floor((x + 4.6) / 9.2 * 6) + 1, 1, 6)
				return ({ 0xE8556F, 0xF28C3A, 0xF2C14E, 0x5FBF6E, 0x3E8FE0, 0x8A5FD0 })[n]
			end)
			paint:Add(pool)
			return painted(make, rock, face, {
				unit = 9,
				strokes = 40,
				drips = 0,
				more = make.Craft.piece(paint, "SmoothPlastic", { reflectance = 0.12 }),
			})
		end,
	},

	-- Two brushes lean on each other; between them hangs a swing.
	["painted/decor_swing"] = function(make)
		local Shape = make.Shape
		local frame = brush(Shape, { -5, 0, 0 }, { 0.9, 12.4, 0 }, 0.85, BLUE, ROSE)
		frame:Add(brush(Shape, { 5, 0, 0 }, { -0.9, 12.4, 0 }, 0.85, GREEN, GOLD))
		frame:Add(blob(Shape, 1.5, 0.5, ROSE, 1), -5, 0, 0):Add(blob(Shape, 1.5, 0.5, GOLD, 3), 5, 0, 0)
		return painted(make, frame, nil, { unit = 8, strokes = 20, drips = 4 })
	end,
	["painted/decor_swing_seat"] = function(make)
		-- Hangs from the origin; the seat is a palette with a face.
		local Shape = make.Shape
		local seat = Shape.slab(
			Shape.Outline.cloud(3.8, 2.6, 6, 2),
			0.45,
			{ round = 0.15, steps = 1, colour = 0xD9A566 }
		)
			:Turn(-90, 0, 0)
			:Move(0, -6.6, 0)
		for _, side in { -1, 1 } do
			seat:Add(Bits.post(Shape, { side * 0.5, 0, 0 }, { side * 1.4, -6.5, 0 }, 0.12, CREAM, 4))
		end
		for i, colour in { 0xE8556F, GOLD, 0x3E8FE0, GREEN } do
			seat:Add(blob(Shape, 0.36, 0.3, colour, i):Minor(), -1.2 + i * 0.5, -6.35, -0.7)
		end
		return painted(make, seat, nil, { unit = 4, strokes = 6, drips = 2 })
	end,

	-- A palette to hop on: every colour is a note, and leaves its colour on the paws.
	["painted/decor_palette"] = function(make)
		local Shape = make.Shape
		local outline = {}
		for i = 0, 21 do
			local a = i / 22 * 2 * math.pi
			local r = 5.4 + 0.5 * math.sin(a * 2) - 1.9 * math.exp(-((a - 5.2) ^ 2) * 5)
			outline[i + 1] = { math.cos(a) * r * 1.12, math.sin(a) * r * 0.86 }
		end
		local palette = Shape.slab(outline, 0.6, { colour = 0xD9A566 }):Turn(-90, 0, 0):Move(0, 0.35, 0)
		palette:Add(Bits.disc(Shape, 1.9, 1.5, NIGHT, 12):Turn(-90, 0, 0), -2.2, 0.68, 2.1)
		local face = Bits.face(Shape, 2.2, { mood = "smile" }):Turn(-90, 0, 0):Move(0.6, 0.72, 0.4)
		return painted(make, palette, face, { unit = 8, strokes = 18, drips = 3 })
	end,
	["painted/decor_dab"] = function(make)
		-- One dab of colour to jump on; tinted.
		local Shape = make.Shape
		local dab = blob(Shape, 1.25, 0.75, 0xFFFFFF, 2)
		dab:Add(
			Shape.lathe(
				{ { 0, 0.6 }, { 0.35, 0.1 }, { 0.4, 0 } },
				{ sides = 7, smooth = 1, colour = 0xFFFFFF }
			)
				:Bend(30, 40),
			0,
			0.65,
			0
		)
		return { make.Craft.piece(dab, "SmoothPlastic", { reflectance = 0.12 }) }
	end,

	-- A watering can. What comes out is a rainbow.
	["painted/decor_can"] = function(make)
		local Shape = make.Shape
		local can = Shape.lathe(
			{ { 0, 0 }, { 2, 0 }, { 2.2, 0.5 }, { 1.9, 3 }, { 1.6, 3.3 }, { 1.4, 3 }, { 0, 2.7 } },
			{ sides = 14, smooth = 1, colour = BLUE }
		)
		can:Add(Shape.tube({ { 1.6, 1, 0 }, { 3, 2.4, 0 }, { 3.9, 4.2, 0 } }, function(t)
			return 0.6 - 0.25 * t
		end, { sides = 7, smooth = 1, colour = BLUE }))
		can:Add(
			Shape.lathe(
				{ { 0, 0.4 }, { 0.95, 0.35 }, { 0.4, -0.4 }, { 0, -0.4 } },
				{ sides = 10, colour = GOLD }
			)
				:Turn(0, 0, -30),
			4.1,
			4.5,
			0
		)
		can:Add(
			Shape.tube(
				{ { -1.6, 3, 0 }, { -3.1, 3.2, 0 }, { -3.2, 1.6, 0 }, { -2, 0.8, 0 } },
				0.3,
				{ sides = 6, smooth = 2, colour = GOLD }
			)
		)
		local face = Bits.on(can, Bits.face(Shape, 1.9, { mood = "smile" }), 0, 1.8, Shape.new(), 0.14)
		return painted(make, can, face, {
			strokes = 20,
			where = function(x, y, z)
				return not (z > 1 and math.abs(x) < 1.5)
			end,
		})
	end,
	["painted/decor_rainbow"] = function(make)
		-- Springs from the origin towards +x and comes down there.
		local Shape = make.Shape
		local bow = Shape.new()
		for i, colour in { 0xE8556F, 0xF28C3A, 0xF2C14E, 0x5FBF6E, 0x3E8FE0, 0x8A5FD0 } do
			local r = 4.6 - i * 0.36
			local points = {}
			for k = 0, 9 do
				local a = math.pi - k / 9 * math.pi
				points[k + 1] = { 3.4 + math.cos(a) * r, math.sin(a) * r * 1.15, 0 }
			end
			bow:Add(Shape.tube(points, 0.2, { sides = 5, smooth = 1, cap = "round", colour = colour }))
		end
		return { make.Craft.piece(bow, "Neon", { transparency = 0.15 }) }
	end,

	-- A wall that wants to be thrown at.
	["painted/decor_wall"] = function(make)
		local Shape = make.Shape
		local wall = Shape.box(Vector3.new(9, 6.6, 0.8), { round = 0.2, steps = 1, colour = CREAM })
			:Move(0, 4, 0)
		for _, side in { -1, 1 } do
			wall:Add(Bits.post(Shape, { side * 4.7, 0, 0 }, { side * 4.7, 8.2, 0 }, 0.5, WOOD, 7))
			wall:Add(Shape.ball(1.3, 2):Paint(ROSE), side * 4.7, 8.4, 0)
			wall:Add(
				Bits.pot(
					Shape,
					{ { 0, 0 }, { 0.8, 0 }, { 0.9, 1.4 }, { 0, 1.3 } },
					if side < 0 then BLUE else GOLD,
					10
				),
				side * 3.2,
				0,
				1.6
			)
		end
		-- A target who enjoys his job.
		local face = Shape.new()
		face:Add(Bits.disc(Shape, 4.4, 4.4, ROSE, 18), 0, 4.2, 0.46)
		face:Add(Bits.disc(Shape, 3.2, 3.2, CREAM, 16), 0, 4.2, 0.5)
		face:Add(Bits.face(Shape, 1.9, { mood = "tongue" }), 0, 4.4, 0.55)
		return painted(make, wall, face, {
			unit = 8,
			strokes = 12,
			where = function(x, _, z)
				return math.abs(x) > 4 or z < 0
			end,
		})
	end,
	["painted/decor_splat"] = function(make)
		-- A splat, flat, facing +z; tinted.
		local Shape = make.Shape
		local outline = {}
		for i = 0, 19 do
			local a = i / 20 * 2 * math.pi
			local r = if i % 2 == 0 then 0.95 + 0.35 * math.sin(i * 2.4) else 0.55
			outline[i + 1] = { math.cos(a) * r, math.sin(a) * r }
		end
		local splat = Shape.slab(outline, 0.12, { round = 0.05, steps = 1, colour = 0xFFFFFF })
		splat:Add(Bits.post(Shape, { -0.2, -0.5, 0 }, { -0.2, -1.6, 0 }, 0.13, 0xFFFFFF, 5))
		return { make.Craft.piece(splat, "SmoothPlastic", { reflectance = 0.1 }) }
	end,

	-- A piece of the night that turns, and lifts whatever steps into it.
	["painted/decor_swirl"] = function(make)
		local Shape = make.Shape
		local stand = blob(Shape, 4.2, 0.7, NIGHT, 2)
		for i = 0, 6 do
			local a = i * 0.9
			stand:Add(
				Shape.slab(Shape.Outline.star(5, 0.6, 0.28), 0.25, { round = 0.08, steps = 1, colour = GOLD })
					:Turn(-70, i * 50, 0),
				math.cos(a) * 3.3,
				0.7,
				math.sin(a) * 3.3
			)
		end
		return painted(make, stand, nil, { unit = 8, strokes = 22, accents = { 0x8FB4F0, GOLD, CREAM } })
	end,
	["painted/decor_swirl_arm"] = function(make)
		-- Turns around y at the origin: a galaxy with arms, seen from above and from the side.
		local Shape = make.Shape
		local sky = Shape.new()
		for k = 0, 3 do
			local points = {}
			for i = 0, 8 do
				local t = i / 8
				local a = k * math.pi / 2 + t * 3.4
				local r = 0.5 + 3.1 * (1 - t * 0.6)
				points[i + 1] = { math.cos(a) * r, t * 6.4, math.sin(a) * r }
			end
			sky:Add(Shape.tube(points, function(t)
				return 0.12 + 0.34 * math.sin(t * math.pi)
			end, {
				sides = 5,
				smooth = 1,
				cap = "round",
				colour = ({ 0x8FB4F0, GOLD, 0x5F7FD8, CREAM })[k + 1],
			}))
		end
		return { make.Craft.piece(sky, "SmoothPlastic", { transparency = 0.1 }) }
	end,

	-- A golden frame. Stand behind it and you are a masterpiece.
	["painted/decor_frame"] = function(make)
		local Shape = make.Shape
		local frame = Shape.new()
		for _, side in { -1, 1 } do
			frame:Add(
				Shape.box(Vector3.new(1.2, 8, 1), { round = 0.3, steps = 1, colour = GOLD }),
				side * 3.7,
				4.6,
				0
			)
			frame
				:Add(Shape.ball(1.7, 2):Paint(GOLD), side * 3.7, 8.4, 0.1)
				:Add(Shape.ball(1.7, 2):Paint(GOLD), side * 3.7, 0.95, 0.1)
			frame:Add(
				Shape.tube(
					{ { side * 1.1, 8.6, 0.1 }, { side * 2, 9.4, 0.1 }, { side * 2.8, 8.8, 0.1 } },
					0.3,
					{ sides = 5, smooth = 1, cap = "round", colour = 0xE0A030 }
				)
			)
		end
		frame:Add(Shape.box(Vector3.new(7.4, 1.2, 1), { round = 0.3, steps = 1, colour = GOLD }), 0, 8.4, 0)
		frame:Add(Shape.box(Vector3.new(7.4, 1.2, 1), { round = 0.3, steps = 1, colour = GOLD }), 0, 0.9, 0)
		frame:Add(Shape.ball(Vector3.new(2.4, 1.8, 1.2), 2):Paint(GOLD), 0, 9.1, 0.1)
		local face = Bits.face(Shape, 1.4, { mood = "smile" }):Move(0, 9.15, 0.78)
		return painted(
			make,
			frame,
			face,
			{ unit = 8, strokes = 22, size = 0.18, drips = 3, accents = { 0xFFE08A, 0xC98A2A } }
		)
	end,

	-- A tube of paint. Sit on it, and it does what tubes do.
	["painted/decor_tube"] = function(make)
		local Shape = make.Shape
		-- Lies on its cap end up: nozzle down, tail up.
		local tube = Shape.sheet(1, 1, {
			cells = { 10, 5 },
			thick = 0.2,
			colour = 0xD7DDE8,
			at = function(u, v)
				local a = u * 2 * math.pi
				local flat = v ^ 1.6
				return math.cos(a) * (1.9 + 0.5 * flat), 1.8 + v * 5.6, math.sin(a) * 1.9 * (1 - 0.94 * flat)
			end,
		})
		tube:Split(function(_, y)
			return 1.3 - math.abs(y - 4.2)
		end, ROSE)
		tube:Add(
			Shape.lathe(
				{ { 0, 1.9 }, { 1.9, 1.85 }, { 0.9, 1.1 }, { 0.8, 0.5 }, { 0, 0.5 } },
				{ sides = 12, colour = 0xB9C2D2 }
			)
		)
		tube:Add(
			Shape.box(Vector3.new(5, 0.7, 0.6), { round = 0.2, steps = 1, colour = 0xB9C2D2 }),
			0,
			7.5,
			0
		)
		local face = Bits.on(tube, Bits.face(Shape, 2, { mood = "wow" }), 0, 4, Shape.new(), 0.16)
		return painted(make, tube, face, {
			strokes = 8,
			drips = 0,
			unit = 6,
			where = function(_, y, z)
				return z < 0 or y > 6
			end,
		})
	end,
	["painted/decor_tube_foot"] = function(make)
		return painted(make, blob(make.Shape, 3, 0.9, ROSE, 3), nil, { strokes = 14, drips = 0 })
	end,

	-- A chameleon who wants to look like you.
	["painted/decor_chameleon"] = function(make)
		-- White where he takes the colour of others.
		local Shape = make.Shape
		local body = Shape.bunch(
			{ { 0, 2.6, -0.4, 1.8 }, { 0, 3, 1.6, 1.45 }, { 0, 2.4, -2, 1.3 } },
			{ detail = 2, colour = 0xFFFFFF }
		)
		local tail = {}
		for i = 0, 10 do
			local a = -0.6 + i / 10 * 7.6
			local r = 1.5 * (1 - i / 13)
			tail[i + 1] = { 0, 2.3 - math.cos(a) * r + 0.9, -3.6 - math.sin(a) * r }
		end
		body:Add(Shape.tube(tail, function(t)
			return 0.55 - 0.3 * t
		end, { sides = 6, smooth = 1, cap = "round", colour = 0xFFFFFF }))
		body:Add(
			Shape.lathe({ { 0, 1.3 }, { 0.5, 0.6 }, { 0.8, 0 } }, { sides = 7, colour = 0xFFFFFF })
				:Turn(-40, 0, 0),
			0,
			4,
			0.8
		)
		for _, side in { -1, 1 } do
			for _, z in { -1.6, 1 } do
				body:Add(
					Shape.tube(
						{ { side * 0.9, 2.2, z }, { side * 1.7, 1.7, z + 0.2 }, { side * 1.4, 0.3, z + 0.3 } },
						0.32,
						{ sides = 5, smooth = 1, cap = "round", colour = 0xFFFFFF }
					)
				)
			end
		end
		return painted(
			make,
			body,
			nil,
			{ unit = 7, strokes = 30, drips = 0, size = 0.16, accents = { 0xE8E8E8, 0xD0D0D0 } }
		)
	end,
	["painted/decor_chameleon_face"] = function(make)
		-- The parts that keep their colour: turrets of eyes, a grin, the branch.
		local Shape = make.Shape
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(
				Shape.lathe({ { 0, 0.7 }, { 0.45, 0.55 }, { 0.85, 0 } }, { sides = 10, colour = GOLD })
					:Turn(0, 0, -side * 72),
				side * 1.1,
				3.5,
				2
			)
			face:Add(
				Bits.eye(Shape, 0.8, { look = { side * 0.4, 0.2 } }):Turn(0, side * 62, 0),
				side * 1.78,
				3.7,
				2.15
			)
		end
		face:Add(
			Bits.line(Shape, { { -1, 0.3, -0.5 }, { 0, -0.1, 0.1 }, { 1, 0.3, -0.5 } }, 0.13),
			0,
			2.6,
			3.08
		)
		face:Add(
			Shape.tube(
				{ { 0.2, 0.2, -4 }, { 0, 0.35, 0 }, { -0.2, 0.25, 4 } },
				0.42,
				{ sides = 7, smooth = 1, cap = "round", colour = WOOD }
			)
		)
		face:Add(
			Shape.slab(Shape.Outline.leaf(1.6, 0.8, 3), 0.15, { colour = GREEN }):Turn(-60, 40, 0),
			0.6,
			0.9,
			3.4
		)
		return painted(make, face, nil, { strokes = 0, drips = 0 })
	end,

	-- Three sunflowers who know one song.
	["painted/decor_sunpot"] = function(make)
		local Shape = make.Shape
		local pot = Bits.pot(
			Shape,
			{ { 0, 0 }, { 2.4, 0 }, { 3, 1.8 }, { 3.3, 2.1 }, { 3.1, 2.4 }, { 0, 2.1 } },
			BLUE,
			14
		)
		for i, at in { { -1.3, 5.4 }, { 0.1, 7.6 }, { 1.5, 4.6 } } do
			pot:Add(
				Shape.tube(
					{ { at[1] * 0.5, 2, 0 }, { at[1] * 1.3, at[2] * 0.6, 0 }, { at[1] * 1.6, at[2], 0 } },
					0.24,
					{ sides = 6, smooth = 1, colour = GREEN }
				)
			)
			pot:Add(
				Shape.slab(Shape.Outline.leaf(2, 0.9, 3), 0.2, { colour = GREEN }):Turn(-20, 0, i * 50 - 100),
				at[1] * 1.2,
				at[2] * 0.62,
				0.2
			)
		end
		local face = Bits.on(pot, Bits.face(Shape, 1.8, { mood = "sleep" }), 0, 1.2, Shape.new(), 0.14)
		return painted(make, pot, face, {
			unit = 7,
			strokes = 18,
			where = function(_, y, z)
				return y > 2.6 or z < 1
			end,
		})
	end,
	["painted/decor_sunflower"] = function(make)
		-- The head, looking along +z.
		local Shape = make.Shape
		local head = Shape.new()
		Bits.around(12, function(a, i)
			head:Add(
				Shape.slab(
					Shape.Outline.leaf(2.4, 1.25, 2),
					0.18,
					{ round = 0.06, steps = 1, colour = if i % 2 == 0 then GOLD else 0xF2A23A }
				):Turn(0, 0, math.deg(a) - 90),
				math.cos(a) * 1.55,
				math.sin(a) * 1.55,
				-0.1 - 0.12 * (i % 2)
			)
		end)
		head:Add(
			Shape.lathe(
				{ { 0, 0.5 }, { 0.9, 0.35 }, { 1.2, -0.1 }, { 0, -0.2 } },
				{ sides = 12, colour = 0x8A5530 }
			)
				:Turn(90, 0, 0)
		)
		return painted(make, head, Bits.face(Shape, 1.35, { mood = "laugh" }):Move(0, 0.05, 0.56), {
			strokes = 6,
			drips = 1,
			where = function(_, _, _, _, _, nz)
				return nz < 0
			end,
		})
	end,
}
