-- Decor of the Moon: soft grey stone with real craters, enamelled machines, light. What each does: src/client/Acts/moon.luau.
local Bits = require(script.Parent.Parent.Bits)

local GREY, PALE, NIGHT, VIOLET, MINT, GOLD, STEEL =
	0xA7ADD0, 0xF1F3FF, 0x2A2D5E, 0x8E6BFF, 0x5FE8C6, 0xFFCB4D, 0xC3CBE8
local CORAL, WHITE, PLUM, SKY = 0xFF6F86, 0xFFFFFF, 0x6A5BB8, 0x66C6FF

-- Enamel and stone: baked light, then what is drawn on, then what shines by itself.
local function made(make, shape, extra, glow, options)
	local o = options or {}
	if o.floor then
		Bits.trim(shape, o.floor)
	end
	shape:Shade({ top = 0.06, bottom = 0.1, hollow = 0.3, contact = 0.2, edge = 0.1, fall = 0.04 })
	if extra then
		shape:Add(extra)
	end
	local pieces = { make.Craft.piece(shape, "SmoothPlastic", { reflectance = o.shine or 0.05 }) }
	if glow then
		return make.Craft.pieces(
			pieces,
			{ make.Craft.piece(glow, "Neon", { light = true, blink = o.blink }) }
		)
	end
	return pieces
end

-- A round crater lying on y = 0: a pale rim, a dark bowl.
local function crater(Shape, r)
	local out = Bits.open(Shape, {
		{ r * 1.35, -0.08 * r },
		{ r * 1.06, 0.2 * r },
		{ r * 0.88, 0.17 * r },
		{ r * 0.5, 0.05 * r },
		{ 0, 0.03 * r },
	}, PALE, 14, 0)
	return out:Paint(function(x, _, z)
		local far = math.sqrt(x * x + z * z) / r
		return if far > 1.2 then GREY elseif far > 0.8 then PALE elseif far > 0.4 then 0x8289B4 else 0x6F76A4
	end)
end

--[[
	A flat piece of moon standing on 0: pale dust on top, violet towards its foot, craters.
	  craters = { { x, z, radius }, ... }      dome  how much its middle rises      sides
]]
local function rock(Shape, radius, height, options)
	local o = options or {}
	local s = o.seed or 1
	local dome = o.dome or 0.1
	local out = Bits.open(
		Shape,
		{
			{ radius, 0 },
			{ radius * 1.02, height * 0.3 },
			{ radius * 0.95, height * 0.72 },
			{ radius * 0.8, height * 0.97 },
			{ radius * 0.45, height * (1 + dome * 0.7) },
			{ 0, height * (1 + dome) },
		},
		GREY,
		o.sides or 24,
		1,
		{
			wave = function(a, share)
				return 1 + (0.045 * math.sin(a * 3 + s) + 0.03 * math.sin(a * 7 + s * 2)) * (1 - 0.6 * share)
			end,
		}
	)
	out:Paint(function(_, y, _, _, ny)
		local tone = Shape.Colour.mix(0x7E7DB8, GREY, math.clamp(y / height * 1.3, 0, 1))
		return if ny > 0.75 then 0xCDD2EA else tone
	end)
	for _, at in o.craters or {} do
		local y, nx, ny, nz = out:Top(at[1], at[2])
		if y then
			local hole = crater(Shape, at[3])
			hole:Turn(math.deg(math.asin(nz)), 0, -math.deg(math.asin(nx)))
			out:Add(hole, at[1] + nx * 0.02, y + ny * 0.02, at[2] + nz * 0.02)
		end
	end
	return out
end

-- Dust and small stones where a thing stands. list = { { x, z, size, crystal? }, ... }
local function dust(Shape, into, list)
	for i, at in list do
		local s = at[3]
		local heap = Shape.ball(Vector3.new(s, s * 0.32, s * 0.8), 2, 2.3):Paint(0xC5CAE6)
		into:Add(Bits.trim(heap:Turn(0, i * 50, 0):Move(at[1], s * 0.02, at[2]), 0):Shade():Minor())
		into:Add(
			Shape.ball(s * 0.32, 1, 2.6):Soft(180):Paint(GREY):Turn(20 * i, 30 * i, 0):Minor(),
			at[1] + s * 0.45,
			s * 0.1,
			at[2] + s * 0.25
		)
		if at[4] then
			for k = 0, 2 do
				into:Add(
					Shape.lathe(
						{ { 0, 0.9 - 0.2 * k }, { 0.16, 0.6 - 0.16 * k }, { 0.12, 0 }, { 0, 0 } },
						{ sides = 5, smooth = 0, colour = at[4] }
					)
						:Turn(0, k * 40, (k - 1) * 28)
						:Calm(0.4)
						:Minor(),
					at[1] + (1 - k) * 0.2,
					0.02,
					at[2] + 0.1 * k
				)
			end
		end
	end
	return into
end

local function dot(Shape, size, colour)
	return Shape.ball(size, 1):Soft(180):Paint(colour)
end

-- A hoop lying flat around the y axis.
local function hoop(Shape, radius, thick, colour, points)
	return Shape.tube(
		Bits.ring(points or 16, radius, true),
		thick,
		{ closed = true, sides = 6, smooth = 0, colour = colour }
	)
end

--[[
	Somebody from here: one soft skin, feet at the origin, 3.4 tall. Three fingers on each hand.
	  eyes 1, 2 or 3      mood      more(into, body): what else this one has
]]
local function alien(Shape, colour, eyes, mood, more)
	local Colour = Shape.Colour
	local body = Shape.puff(
		{ { 0, 1, 0, 0.95 }, { 0, 2.35, 0.05, 1.2 } },
		{ detail = 5, blend = 0.45, centre = { 0, 1.8, 0 }, colour = colour }
	)
	local light = Colour.light(Colour.of(colour), 0.45)
	body:Split(function(x, y, z)
		return if z > 0 then 1 - (x / 0.6) ^ 2 - ((y - 0.95) / 0.62) ^ 2 else -1
	end, light)
	for _, side in { -1, 1 } do
		body:Add(Shape.tube({
			{ side * 0.7, 1.35, 0 },
			{ side * 1.35, 1.3, 0.25 },
			{ side * 1.65, 2, 0.4 },
		}, 0.2, { sides = 7, smooth = 2, cap = "round", colour = colour }))
		for k = -1, 1 do
			body:Add(dot(Shape, 0.3, light), side * 1.68 + k * 0.17, 2.28 - 0.06 * k * k, 0.42)
		end
	end
	local extra = Shape.new()
	if eyes == 1 then
		Bits.on(body, Bits.eye(Shape, 1.25, { iris = 0x8E5BE8 }), 0, 2.65, extra, 0.06)
		Bits.on(body, Bits.mouth(Shape, 0.7, 0.4), 0, 1.86, extra, 0.05)
	elseif eyes == 3 then
		for i = -1, 1 do
			Bits.on(
				body,
				Bits.eye(Shape, 0.6, { iris = 0x2FA7C9, look = { -i * 0.4, 0 } }),
				i * 0.62,
				2.55 + 0.3 * (1 - math.abs(i)),
				extra,
				0.06
			)
		end
		Bits.on(body, Bits.arc(Shape, 0.7, -0.28, 0.09), 0, 2.02, extra, 0.06)
	else
		Bits.on(body, Bits.face(Shape, 1.6, { mood = mood, iris = 0xE8683B }), 0, 2.4, extra, 0.06)
	end
	for _, side in { -1, 1 } do
		if eyes ~= 2 then
			Bits.on(body, Bits.disc(Shape, 0.4, 0.26, Bits.CHEEK, 12), side * 0.78, 2, extra, 0.05)
		end
	end
	if more then
		more(body, extra)
	end
	return body, extra
end

local function feeler(Shape, colour, x, tip)
	local out = Shape.tube(
		{ { 0, 0, 0 }, { x * 0.3, 0.5, 0 }, { x, 0.95, 0.1 } },
		0.085,
		{ sides = 5, smooth = 2, colour = colour }
	)
	return out:Add(Shape.ball(0.42, 2):Paint(tip), x, 1.05, 0.1)
end

local function star(make)
	return { landmark = true, make = make }
end

return {
	-- Here the ground does not hold on to you.
	["moon/decor_float"] = star(function(make)
		local Shape = make.Shape
		local pad = rock(
			Shape,
			4.8,
			0.95,
			{ seed = 2, dome = 0, craters = { { -3.7, 1.2, 0.42 }, { 3.8, -1, 0.5 }, { -2.6, -2.9, 0.4 } } }
		)
		-- The plate: enamel with a gold rim.
		pad:Add(Bits.open(Shape, { { 3.35, 0.7 }, { 3.35, 1.02 }, { 3.05, 1.1 }, { 0, 1.1 } }, VIOLET, 24, 0))
		pad:Add(hoop(Shape, 3.3, 0.17, GOLD, 24), 0, 1.02, 0)
		local extra = Shape.new()
		Bits.around(8, function(a)
			extra:Add(dot(Shape, 0.3, PALE), math.cos(a) * 2.9, 1.12, math.sin(a) * 2.9)
		end, 0.4)
		local glow = hoop(Shape, 2.45, 0.09, MINT, 24):Move(0, 1.1, 0)
		for i = 0, 2 do
			glow:Add(
				Shape.slab(
					{ { -0.85 + i * 0.14, -0.32 }, { 0, 0.42 }, { 0.85 - i * 0.14, -0.32 }, { 0, 0.06 } },
					0.1,
					{ colour = MINT }
				):Turn(-90, 0, 0),
				0,
				1.13,
				1.15 - i * 0.95
			)
		end
		-- Stones that have forgotten to fall. One is having the time of its life.
		for i, at in
			{
				{ -4.9, 2.6, 1.6, 1.15 },
				{ 4.7, 3.5, -0.8, 1.35 },
				{ 4.2, 1.9, 2.4, 0.7 },
				{ -4.2, 4.4, -1.6, 0.75 },
			}
		do
			local stone = Shape.ball(at[4], if at[4] > 1 then 3 else 2, 2.5):Lumps(0.09, 0.6, i):Paint(GREY)
			if at[4] > 1 then
				local face = Shape.new()
				Bits.on(
					stone,
					Bits.face(
						Shape,
						at[4] * 0.8,
						{ mood = if i == 1 then "laugh" else "wow", cheeks = false }
					),
					0,
					0,
					face,
					0.03
				)
				stone:Shade():Add(face)
			end
			extra:Add(stone:Turn(0, 0, 14 - 9 * i), at[1], at[2], at[3])
			glow:Add(
				Bits.disc(Shape, at[4] * 0.55, at[4] * 0.3, MINT, 10):Turn(90, 0, 0),
				at[1],
				at[2] - at[4] * 0.72,
				at[3]
			)
		end
		Bits.on(
			pad,
			Bits.face(Shape, 1.05, { mood = "wow", iris = 0x35B99A, lid = false }),
			0,
			0.5,
			extra,
			0.05
		)
		dust(Shape, extra, { { -4.4, 2.8, 1.2 }, { 3.7, 3.4, 1.3, MINT }, { -4.9, -1.8, 1.1 } })
		return made(make, pad, extra, glow)
	end),

	-- A rocket with a coin slot, and no idea where the real ones go.
	["moon/decor_rocket"] = star(function(make)
		local Shape = make.Shape
		local rocket = Bits.open(Shape, {
			{ 1, 0.35 },
			{ 1.55, 0.9 },
			{ 2.02, 2.5 },
			{ 1.95, 4.1 },
			{ 1.5, 5.5, true },
			{ 0.95, 6.5 },
			{ 0.42, 7.05 },
			{ 0, 7.15 },
		}, PALE, 24, 2)
		rocket:Paint(function(_, y, _, _, _, _, colour)
			return if y > 5.45 then CORAL elseif y < 0.95 then PLUM else colour
		end)
		rocket:Add(hoop(Shape, 1.53, 0.15, GOLD, 20), 0, 5.48, 0)
		rocket:Add(hoop(Shape, 1.6, 0.13, GOLD, 20), 0, 0.98, 0)
		rocket:Add(Shape.ball(0.6, 3):Paint(GOLD), 0, 7.3, 0)
		-- The nozzle.
		rocket:Add(
			Bits.open(Shape, { { 1.15, -0.35 }, { 0.75, 0.5 }, { 0.6, 0.45 }, { 0.9, -0.3 } }, STEEL, 16, 0)
		)
		local extra = Shape.new()
		for i = 0, 3 do
			local fin = Shape.slab({
				{ 1.3, 0.7 },
				{ 2.2, -0.5 },
				{ 2.75, -0.95 },
				{ 3.05, -0.7 },
				{ 2.95, 0.8 },
				{ 2.4, 2.1 },
				{ 1.8, 2.9 },
			}, 0.4, { round = 0.14, steps = 1, colour = CORAL })
			fin:Add(
				Shape.slab(
					{ { 2.2, 0.1 }, { 2.65, -0.35 }, { 2.62, 0.75 }, { 2.2, 1.7 } },
					0.46,
					{ round = 0.05, steps = 1, colour = 0xFFB3BF }
				)
			)
			rocket:Add(fin:Turn(0, i * 90 + 45, 0))
		end
		-- The saddle of whoever dares.
		rocket:Add(
			Shape.box(Vector3.new(1.7, 0.45, 1.6), { round = 0.2, steps = 2, colour = VIOLET }),
			0,
			2.6,
			-2.15
		)
		rocket:Add(
			Shape.box(Vector3.new(1.7, 1.2, 0.4), { round = 0.18, steps = 1, colour = VIOLET }),
			0,
			3.1,
			-2.85
		)
		Bits.on(
			rocket,
			Bits.face(Shape, 2.5, { mood = "laugh", open = true, iris = 0x3F8CF0 }),
			0,
			3.75,
			extra,
			0.07
		)
		-- A row of rivets, a star, the slot and the coin that got stuck.
		Bits.around(14, function(a)
			extra:Add(dot(Shape, 0.17, STEEL), math.cos(a) * 1.7, 4.98, math.sin(a) * 1.7)
		end)
		Bits.on(rocket, Bits.badge(Shape, "star", 0.75, GOLD, 0.16), 1.45, 2.15, extra, 0.02, true)
		local slot = Shape.box(Vector3.new(0.95, 0.75, 0.3), { round = 0.12, steps = 1, colour = PLUM })
		slot:Add(Shape.box(Vector3.new(0.13, 0.5, 0.1), { colour = NIGHT }), 0, 0, 0.13)
		slot:Add(
			Shape.lathe(
				{ { 0, 0.05 }, { 0.26, 0.05 }, { 0.26, -0.05 }, { 0, -0.05 } },
				{ sides = 12, colour = GOLD }
			)
				:Turn(0, 0, 90),
			0,
			0.02,
			0.24
		)
		Bits.on(rocket, slot, 0, 1.72, extra, 0.06, true)
		return made(make, rocket, extra, nil, { shine = 0.08 })
	end),
	["moon/decor_spring"] = function(make)
		local Shape = make.Shape
		local coil = {}
		for i = 0, 40 do
			local a = i / 40 * 4 * 2 * math.pi
			coil[i + 1] = { math.cos(a) * 1.05, 0.55 + i / 40 * 2, math.sin(a) * 1.05 }
		end
		local base = Bits.open(
			Shape,
			{ { 2.5, 0 }, { 2.55, 0.35 }, { 2.25, 0.55 }, { 1.5, 0.62 }, { 0, 0.66 } },
			VIOLET,
			24,
			0
		)
		base:Add(hoop(Shape, 2.5, 0.13, GOLD, 24), 0, 0.12, 0)
		base:Add(Shape.tube(coil, 0.18, { sides = 7, smooth = 0, colour = STEEL }))
		local extra, glow = Shape.new(), Shape.new()
		Bits.around(10, function(a, i)
			glow:Add(
				dot(Shape, 0.3, if i % 2 == 0 then GOLD else MINT),
				math.cos(a) * 2.3,
				0.55,
				math.sin(a) * 2.3
			)
		end)
		dust(Shape, extra, { { -2.5, 1, 1.3 }, { 2.4, 1.4, 1.1, SKY }, { 1.7, -2.2, 1.2 } })
		return made(make, base, extra, glow, { shine = 0.08 })
	end,

	-- Looks at whatever is most worth looking at. Often that is you.
	["moon/decor_scope"] = function(make)
		local Shape = make.Shape
		local legs, extra = Shape.new(), Shape.new()
		Bits.around(3, function(a)
			local c, s = math.cos(a), math.sin(a)
			legs:Add(
				Shape.tube(
					{ { c * 0.3, 4, s * 0.3 }, { c * 1.3, 2.2, s * 1.3 } },
					0.3,
					{ sides = 9, cap = "flat", colour = VIOLET }
				)
			)
			legs:Add(
				Shape.tube(
					{ { c * 1.2, 2.4, s * 1.2 }, { c * 2.35, 0.3, s * 2.35 } },
					0.2,
					{ sides = 8, cap = "flat", colour = STEEL }
				)
			)
			legs:Add(Shape.ball(0.75, 2):Paint(GOLD), c * 1.3, 2.25, s * 1.3)
			-- Slippers, so that nobody hears it follow you.
			legs:Add(Shape.ball(Vector3.new(1, 0.55, 1), 3):Paint(CORAL), c * 2.45, 0.24, s * 2.45)
			legs:Add(dot(Shape, 0.36, WHITE), c * 2.7, 0.55, s * 2.7)
		end, 0.52)
		legs:Add(Shape.ball(1.3, 3):Paint(GOLD), 0, 4.05, 0)
		legs:Add(hoop(Shape, 0.66, 0.12, PLUM, 14), 0, 4.05, 0)
		-- Its notebook hangs on a string: everything is written down.
		legs:Add(
			Shape.box(Vector3.new(1, 1.25, 0.28), { round = 0.08, steps = 1, colour = MINT }):Turn(0, 0, 7),
			0.1,
			2.35,
			0.25
		)
		extra:Add(Shape.tube({ { 0, 3.5, 0.2 }, { 0.05, 3, 0.25 } }, 0.05, { sides = 4, colour = PLUM }))
		extra:Add(Bits.eye(Shape, 0.42, { iris = VIOLET }):Turn(0, 0, 7), 0.08, 2.45, 0.42)
		for k = 0, 1 do
			extra:Add(
				Bits.line(Shape, { { -0.28, 0 }, { 0.28, 0.03 } }, 0.05, NIGHT),
				0.12,
				2.08 - 0.16 * k,
				0.42
			)
		end
		dust(Shape, extra, { { -1.6, 1.8, 1.3 }, { 2.6, 0.2, 1.1, VIOLET } })
		return made(make, legs, extra)
	end,
	["moon/decor_scope_tube"] = star(function(make)
		-- Turns around the origin, looks along +z.
		local Shape = make.Shape
		local tube = Bits.open(Shape, {
			{ 0, -3.2 },
			{ 0.62, -3.15 },
			{ 0.7, -2.6, true },
			{ 0.48, -2.5, true },
			{ 0.52, -1.3, true },
			{ 0.85, -1.2 },
			{ 0.95, 1, true },
			{ 1.12, 1.15 },
			{ 1.42, 3.05 },
			{ 1.36, 3.3 },
			{ 1.18, 3.3 },
			{ 1.1, 2.9 },
			{ 0, 2.85 },
		}, PALE, 22, 1):Turn(90, 0, 0)
		tube:Paint(function(_, _, z, _, _, _, colour)
			return if z < -2.52 then NIGHT elseif z < -1.25 then STEEL elseif z > 1.05 then VIOLET else colour
		end)
		for _, at in { { -1.2, 0.86, 0.12 }, { 1.05, 1.02, 0.14 }, { 3.18, 1.36, 0.17 } } do
			tube:Add(hoop(Shape, at[2], at[3], GOLD, 20):Turn(90, 0, 0), 0, 0, at[1])
		end
		-- The small one on its back sees the big things.
		tube:Add(
			Bits.open(
				Shape,
				{ { 0, -1.1 }, { 0.26, -1.1 }, { 0.24, 0.6 }, { 0.38, 0.8 }, { 0.38, 1.2 }, { 0, 1.15 } },
				CORAL,
				12,
				0
			):Turn(90, 0, 0),
			0,
			1.35,
			0
		)
		for _, z in { -0.4, 0.5 } do
			tube:Add(Bits.post(Shape, { 0, 0.8, z }, { 0, 1.25, z }, 0.1, GOLD, 5))
		end
		local extra = Bits.eye(Shape, 1.85, { iris = 0x2FB8A8, look = { 0, 0 }, lid = false })
			:Move(0, 0, 3.02)
		-- A sleepy lid with lashes: it has been up all night.
		local lid = Shape.new()
		for i = 0, 10 do
			local a = math.rad(18 + 144 * i / 10)
			local x, y = math.cos(a) * 1.16, math.sin(a) * 1.16
			lid:Vertex(x, y, 3.24)
			lid:Vertex(x * 0.94, 0.62 + 0.2 * math.sin(a), 3.3)
		end
		for i = 0, 9 do
			lid:Quad(i * 2 + 1, i * 2 + 3, i * 2 + 4, i * 2 + 2, CORAL, -1, 0)
		end
		extra:Add(lid:Calm(0.6):Minor())
		extra:Add(
			Bits.line(
				Shape,
				{ { -1.06, 0.68 }, { -0.5, 0.78 }, { 0, 0.82 }, { 0.5, 0.78 }, { 1.06, 0.68 } },
				0.08
			),
			0,
			0,
			3.33
		)
		for _, side in { -1, 1 } do
			for k = 0, 1 do
				extra:Add(
					Bits.line(
						Shape,
						{ { side * (0.98 - 0.25 * k), 0.72 }, { side * (1.42 - 0.3 * k), 1.02 + 0.2 * k } },
						0.1
					),
					0,
					0,
					3.36
				)
			end
		end
		return made(make, tube, extra, nil, { shine = 0.08 })
	end),

	-- Holes with somebody in them. They only want to say hello.
	["moon/decor_craters"] = star(function(make)
		local Shape = make.Shape
		local ground = rock(Shape, 5.7, 0.85, {
			seed = 3,
			sides = 28,
			dome = 0.12,
			craters = { { -4.2, -1.6, 0.5 }, { 3.9, -1.9, 0.6 }, { 0.2, 3.8, 0.45 }, { -0.4, 1, 0.38 } },
		})
		local extra = Shape.new()
		for _, at in { { -2.6, 1.3 }, { 2.5, 1.5 }, { 0, -2.4 } } do
			ground:Add(
				Bits.open(
					Shape,
					{
						{ 2.05, 0.7 },
						{ 1.75, 1.15 },
						{ 1.45, 1.35 },
						{ 1.25, 1.25 },
						{ 1.2, 0.98 },
					},
					PALE,
					20,
					1,
					{
						wave = function(a)
							return 1 + 0.03 * math.sin(a * 5 + at[1])
						end,
					}
				),
				at[1],
				0,
				at[2]
			)
			extra:Add(Bits.disc(Shape, 2.5, 2.5, 0x3A3870, 18):Turn(-90, 0, 0), at[1], 1.04, at[2])
			extra:Add(Bits.disc(Shape, 2, 2, 0x1B1B40, 16):Turn(-90, 0, 0), at[1], 1.08, at[2])
		end
		-- A letter box: they are waiting for post from us.
		ground:Add(Bits.post(Shape, { 4.6, 0.3, 0.2 }, { 4.7, 2.4, 0.2 }, 0.13, PLUM, 7))
		local box = Shape.box(Vector3.new(0.95, 0.85, 1.35), { round = 0.24, steps = 2, colour = CORAL })
		box:Add(Shape.box(Vector3.new(0.6, 0.1, 0.1), { colour = NIGHT }), 0, 0.12, 0.66)
		box:Add(Shape.box(Vector3.new(0.12, 0.8, 0.12), { colour = GOLD }), 0.52, 0.45, -0.2)
		box:Add(Shape.box(Vector3.new(0.12, 0.3, 0.42), { colour = GOLD }), 0.52, 0.76, -0.02)
		ground:Add(box:Turn(0, -14, 0), 4.7, 2.7, 0.3)
		extra:Add(Bits.badge(Shape, "heart", 0.42, WHITE, 0.08), 4.86, 2.5, 1)
		dust(Shape, extra, { { -5.3, 2.4, 1.6, MINT }, { 5, 3.1, 1.4 }, { -2, 5.2, 1.2 } })
		return made(make, ground, extra, nil, { floor = 0.02, shine = 0 })
	end),
	["moon/decor_alien1"] = function(make)
		local Shape = make.Shape
		local body, face = alien(Shape, MINT, 2, "smile", function(body)
			for _, side in { -1, 1 } do
				body:Add(feeler(Shape, MINT, side * 0.55, GOLD), side * 0.4, 3.25, 0)
			end
		end)
		return made(make, body, face, nil, { floor = 0.1, shine = 0 })
	end,
	["moon/decor_alien2"] = function(make)
		local Shape = make.Shape
		local body, face = alien(Shape, 0xFF9BCB, 3, "smile", function(body)
			body:Add(Bits.bow(Shape, 1.3, VIOLET):Turn(-18, 0, -16), 0.55, 3.5, 0.35)
		end)
		return made(make, body, face, nil, { floor = 0.1, shine = 0 })
	end,
	["moon/decor_alien3"] = function(make)
		local Shape = make.Shape
		-- Big headphones: it was listening to us all the time.
		local body, face = alien(Shape, 0xFFB648, 1, "laugh", function(body)
			local band = {}
			for i = 0, 10 do
				local a = math.pi * i / 10
				band[i + 1] = { math.cos(a) * 1.3, 2.5 + math.sin(a) * 1.32, 0 }
			end
			body:Add(Shape.tube(band, 0.13, { sides = 6, smooth = 0, colour = NIGHT }))
			for _, side in { -1, 1 } do
				body:Add(Shape.ball(Vector3.new(0.5, 0.95, 0.95), 3):Paint(CORAL), side * 1.24, 2.45, 0)
			end
		end)
		return made(make, body, face, nil, { floor = 0.1, shine = 0 })
	end,

	-- Four crystals who play you a tune and want to hear it back.
	["moon/decor_echo"] = star(function(make)
		local Shape = make.Shape
		local base = rock(Shape, 4.9, 0.72, {
			seed = 5,
			dome = 0.12,
			craters = { { -0.1, -0.5, 0.45 }, { 2, 1.9, 0.5 }, { -3.8, 1.2, 0.42 } },
		})
		local extra = Shape.new()
		-- Sockets of gold, and lines of light that lead to the drum.
		local glow = Shape.new()
		for i, at in { { -2.9, -0.4 }, { -1.1, -1.7 }, { 1.1, -1.7 }, { 2.9, -0.4 } } do
			base:Add(hoop(Shape, 0.95, 0.24, GOLD, 14), at[1], 0.86, at[2])
			glow:Add(Shape.tube({
				{ at[1] * 0.95, 0.83, at[2] + 0.95 },
				{ at[1] * 0.75, 0.86, 0.9 + 0.1 * i },
				{ at[1] * 0.3, 0.86, 1.5 },
			}, 0.07, { sides = 4, smooth = 2, colour = ({ CORAL, GOLD, MINT, VIOLET })[i] }))
		end
		-- The conductor: a stone with a baton and a bow tie.
		local boss = Shape.ball(Vector3.new(1.9, 1.7, 1.5), 4, 2.4)
			:Lumps(0.08, 0.8, 4)
			:Paint(0xBFC5E4)
			:Move(0, 1.4, 2.2)
		Bits.on(
			boss,
			Bits.face(Shape, 1.35, { mood = "smile", iris = 0xE0693F, lid = false }),
			0,
			1.62,
			extra,
			0.05
		)
		boss:Add(Bits.bow(Shape, 1, CORAL), 0, 0.85, 2.95)
		for _, side in { -1, 1 } do
			boss:Add(
				Shape.tube(
					{ { side * 0.8, 1.2, 2.3 }, { side * 1.3, 1.35, 2.6 }, { side * 1.45, 1.95, 2.8 } },
					0.15,
					{ sides = 6, smooth = 2, cap = "round", colour = 0xBFC5E4 }
				)
			)
		end
		boss:Add(
			Shape.tube(
				{ { 1.35, 1.9, 2.8 }, { 2.1, 2.9, 2.9 } },
				0.06,
				{ sides = 5, cap = "round", colour = WHITE }
			)
		)
		extra:Add(Bits.trim(boss):Shade())
		dust(Shape, extra, { { -4.4, 2.2, 1.5, MINT }, { 4.3, 2.4, 1.3 }, { 4.2, -2.6, 1.5, VIOLET } })
		return made(make, base, extra, glow, { floor = 0.02, shine = 0 })
	end),
	["moon/decor_crystal"] = function(make)
		-- Stands on the origin; tinted. Eyes closed, mouth open: it holds a very long note.
		local Shape = make.Shape
		local shell = Shape.new()
		local function stone(long, wide, x, y, z, rx, rz)
			local gem = Shape.lathe({
				{ 0, long },
				{ wide * 0.5, long * 0.86, true },
				{ wide * 0.86, long * 0.66, true },
				{ wide, long * 0.12, true },
				{ wide * 0.7, -0.3, true },
				{ 0, -0.3 },
			}, { sides = 6, smooth = 0, colour = WHITE, soft = 8 })
			-- Every facet has a light of its own.
			gem:Paint(function(_, _, _, nx, ny, nz)
				local light = 0.5 + 0.5 * (nx * -0.55 + ny * 0.45 + nz * 0.35)
				return Shape.Colour.mix(0x9C9CB4, WHITE, math.clamp(light * 1.25, 0, 1))
			end)
			shell:Add(gem:Turn(rx, 30, rz), x, y, z)
		end
		stone(4, 0.98, 0, 0, 0, 0, 0)
		stone(1.9, 0.5, -0.85, 0, 0.25, 6, 20)
		stone(1.4, 0.42, 0.8, 0, 0.35, 10, -24)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Bits.arc(Shape, 0.42, -0.17, 0.085, 0x2A2550), side * 0.33, 2.02, 0)
			face:Add(Bits.disc(Shape, 0.26, 0.15, 0xF0A0B8, 10), side * 0.52, 1.72, -0.02)
		end
		face:Add(Bits.disc(Shape, 0.36, 0.44, 0x2A2550, 14), 0, 1.6, 0)
		face:Add(Bits.disc(Shape, 0.22, 0.16, 0xE0708C, 10), 0, 1.49, 0.02)
		face:Move(0, 0, 0.93)
		local core = Shape.lathe(
			{ { 0, 3.3 }, { 0.42, 2.5 }, { 0.5, 0.4 }, { 0, 0 } },
			{ sides = 6, smooth = 0, colour = WHITE }
		)
		return {
			make.Craft.piece(shell, "SmoothPlastic", { transparency = 0.22, reflectance = 0.12 }),
			make.Craft.piece(core, "Neon", { light = true }),
			make.Craft.piece(face, "SmoothPlastic"),
		}
	end,

	-- It has come a long way to pick somebody up, turn them round, and put them down again.
	["moon/decor_ufo"] = star(function(make)
		local Shape = make.Shape
		local ship = Bits.open(Shape, {
			{ 1.5, -1.5 },
			{ 1.7, -1.35, true },
			{ 3.2, -0.95 },
			{ 5, -0.42 },
			{ 5.35, -0.1 },
			{ 5.1, 0.22 },
			{ 3.8, 0.72 },
			{ 2.6, 1.1, true },
			{ 2.45, 1.35 },
			{ 0, 1.3 },
		}, STEEL, 32, 1)
		-- Panels: every second one violet, a coral belly.
		ship:Paint(function(x, y, z)
			local far = math.sqrt(x * x + z * z)
			if y < -0.2 then
				return if far > 3.3 then 0xFF8FA0 else CORAL
			elseif far < 3.9 then
				return PLUM
			end
			return PALE
		end)
		ship:Split(function(x, _, z)
			local far = math.sqrt(x * x + z * z)
			return if far > 3.7 and far < 5.2 then math.sin(math.atan2(z, x) * 8) else -1
		end, VIOLET)
		ship:Add(hoop(Shape, 5.28, 0.2, GOLD, 32), 0, -0.1, 0)
		ship:Add(hoop(Shape, 2.52, 0.2, GOLD, 22), 0, 1.25, 0)
		local glow = Bits.open(Shape, { { 1.45, -1.45 }, { 1.4, -1.66 }, { 0, -1.7 } }, MINT, 18, 0)
		Bits.around(14, function(a, i)
			glow:Add(
				Shape.ball(0.6, 2):Paint(if i % 2 == 0 then CORAL else GOLD),
				math.cos(a) * 4.55,
				0.42,
				math.sin(a) * 4.55
			)
		end, 0.2)
		-- The driver, and a wheel that is far too big.
		local body, extra = alien(Shape, MINT, 2, "laugh", function(body)
			for _, side in { -1, 1 } do
				body:Add(feeler(Shape, MINT, side * 0.5, CORAL), side * 0.4, 3.2, 0)
			end
		end)
		body:Add(
			Shape.tube(Bits.ring(14, 0.72), 0.12, { closed = true, sides = 6, smooth = 0, colour = NIGHT })
				:Turn(-24, 0, 0),
			0,
			1.35,
			1.3
		)
		Bits.trim(body)
		ship:Add(body, 0, 0.85, 0)
		extra:Move(0, 0.85, 0)
		-- A plaster over the last landing, and a sticker.
		extra:Add(
			Shape.box(Vector3.new(1.3, 0.12, 0.5), { round = 0.05, steps = 1, colour = 0xFFD9B8 })
				:Turn(20, 0, 8),
			1.7,
			0.72,
			4.05
		)
		extra:Add(
			Shape.box(Vector3.new(0.45, 0.12, 0.4), { colour = 0xF2B892 }):Turn(20, 0, 8),
			1.7,
			0.74,
			4.05
		)
		extra:Add(Bits.badge(Shape, "heart", 0.75, CORAL, 0.12):Turn(-66, 0, 0), -1.7, 0.78, 4)
		local dome = Bits.open(
			Shape,
			{ { 2.4, 1.2 }, { 2.55, 2.7 }, { 2.2, 4.2 }, { 1.3, 5.3 }, { 0, 5.65 } },
			0xD8FAFF,
			24,
			1
		)
		local tip = Shape.ball(0.5, 2):Paint(CORAL):Move(0, 6.2, 0)
		ship:Add(Bits.post(Shape, { 0, 5.55, 0 }, { 0, 6.1, 0 }, 0.09, GOLD, 6))
		glow:Add(tip)
		-- Light on the glass.
		extra:Add(
			Bits.line(Shape, { { -1.95, 2.6, 1.7 }, { -1.95, 3.6, 1.55 }, { -1.5, 4.5, 1.35 } }, 0.16, WHITE)
		)
		return make.Craft.pieces(
			made(make, ship, extra, glow, { shine = 0.1, blink = 1 }),
			{ make.Craft.piece(dome, "SmoothPlastic", { transparency = 0.76, reflectance = 0.1 }) }
		)
	end),
	["moon/decor_beam"] = function(make)
		-- From the origin down.
		local Shape = make.Shape
		local cone = Bits.open(Shape, { { 1.3, 0 }, { 2.1, -4 }, { 3, -8 } }, MINT, 24, 0)
		local rings = Shape.new()
		for i = 1, 4 do
			local y = i * 1.9
			rings:Add(hoop(Shape, 1.3 + y * 0.21, 0.07, 0xC9FFF0, 22), 0, -y, 0)
		end
		return {
			make.Craft.piece(cone, "Neon", { transparency = 0.8 }),
			make.Craft.piece(rings, "Neon", { transparency = 0.4 }),
		}
	end,
	["moon/decor_ufo_pad"] = function(make)
		local Shape = make.Shape
		local pad = rock(
			Shape,
			3.7,
			0.42,
			{ seed = 7, dome = 0, craters = { { -3, 0.6, 0.35 }, { 2.7, -1.4, 0.4 } } }
		)
		pad:Add(Bits.open(Shape, { { 2.7, 0.3 }, { 2.65, 0.52 }, { 0, 0.52 } }, PLUM, 24, 0))
		local extra = Shape.new()
		extra:Add(Bits.disc(Shape, 3.6, 3.6, PALE, 24):Turn(-90, 0, 0), 0, 0.545, 0)
		extra:Add(Bits.disc(Shape, 2.5, 2.5, CORAL, 20):Turn(-90, 0, 0), 0, 0.56, 0)
		extra:Add(Bits.badge(Shape, "heart", 1.6, WHITE, 0.08):Turn(-90, 0, 0), 0, 0.57, 0)
		local glow = Shape.new()
		Bits.around(10, function(a, i)
			glow:Add(
				dot(Shape, 0.36, if i % 2 == 0 then MINT else GOLD),
				math.cos(a) * 2.65,
				0.55,
				math.sin(a) * 2.65
			)
		end)
		-- Somebody left a shoe. Somebody was in a hurry.
		extra:Add(Shape.ball(Vector3.new(0.6, 0.5, 1.15), 2, 2.4):Paint(SKY):Turn(0, 30, 0), 2.9, 0.62, 1.9)
		extra:Add(Shape.ball(Vector3.new(0.56, 0.75, 0.56), 2, 2.4):Paint(SKY), 2.72, 0.85, 1.6)
		dust(Shape, extra, { { -2.9, 2.2, 1.3, SKY }, { 3.2, -2, 1.3 } })
		return made(make, pad, extra, glow, { floor = 0.02, shine = 0 })
	end,

	-- Drives round, collects stones, gives them names.
	["moon/decor_rover"] = star(function(make)
		local Shape = make.Shape
		local rover = Shape.box(Vector3.new(3.3, 1.25, 4.7), { round = 0.5, steps = 2, colour = PALE })
			:Move(0, 1.95, 0)
		rover:Add(
			Shape.box(Vector3.new(3.38, 0.4, 4.78), { round = 0.18, steps = 1, colour = CORAL }),
			0,
			1.75,
			0
		)
		local extra = Shape.new()
		for _, side in { -1, 1 } do
			for _, z in { -1.75, 0, 1.75 } do
				-- Balloon tyres with lugs, gold caps.
				local wheel = Bits.open(
					Shape,
					{ { 0, 0.42 }, { 0.62, 0.45 }, { 0.98, 0.22 }, { 0.98, -0.22 }, { 0.62, -0.45 } },
					NIGHT,
					16,
					1
				)
				Bits.around(8, function(a)
					wheel:Add(
						Shape.box(Vector3.new(0.2, 0.72, 0.24), { colour = 0x43478A })
							:Turn(0, -math.deg(a), 0),
						math.cos(a) * 0.98,
						0,
						math.sin(a) * 0.98
					)
				end)
				wheel:Add(Shape.ball(Vector3.new(0.8, 0.3, 0.8), 2):Paint(GOLD), 0, 0.45, 0)
				rover:Add(wheel:Turn(0, 0, -side * 90), side * 2.05, 1, z)
			end
			-- Solar wings, cell by cell.
			local wing = Shape.box(Vector3.new(2.7, 0.18, 2.3), { round = 0.08, steps = 1, colour = GOLD })
			for i = -1, 1 do
				for k = 0, 1 do
					wing:Add(
						Shape.box(
							Vector3.new(0.74, 0.06, 0.92),
							{ colour = if (i + k) % 2 == 0 then 0x3F63D8 else 0x5680F0 }
						),
						i * 0.82,
						0.1,
						k * 1.02 - 0.51
					)
				end
			end
			rover:Add(wing:Turn(0, 0, side * 14), side * 2.95, 3.15, -1)
			rover:Add(Bits.post(Shape, { side * 1.2, 2.4, -1 }, { side * 1.9, 2.9, -1 }, 0.13, STEEL, 6))
			-- Arms.
			rover:Add(
				Shape.tube(
					{ { side * 1.3, 2.2, 2 }, { side * 1.55, 1.9, 2.9 }, { side * 0.72, 2.2, 3.35 } },
					0.15,
					{ sides = 7, smooth = 2, cap = "round", colour = STEEL }
				)
			)
			rover:Add(Shape.ball(Vector3.new(0.3, 0.55, 0.5), 2):Paint(CORAL), side * 0.6, 2.22, 3.38)
		end
		-- Bob.
		local bob = Shape.ball(Vector3.new(1.05, 0.95, 0.95), 3, 2.5):Lumps(0.07, 0.5, 2):Paint(GREY)
		local smile = Shape.new()
		Bits.on(bob, Bits.face(Shape, 0.78, { mood = "smile", cheeks = false }), 0, 0.05, smile, 0.03)
		bob:Add(smile)
		extra:Add(bob, 0, 2.35, 3.42)
		-- The head: a screen that smiles, with ears that listen.
		rover:Add(
			Shape.tube(
				{ { 0, 2.4, 1.1 }, { 0, 3.4, 0.9 }, { 0, 4.4, 1.3 } },
				0.24,
				{ sides = 8, smooth = 2, colour = STEEL }
			)
		)
		for i = 0, 2 do
			rover:Add(hoop(Shape, 0.29, 0.07, PLUM, 10), 0, 2.85 + i * 0.4, 0.98)
		end
		rover:Add(
			Shape.box(Vector3.new(2.9, 1.9, 1.5), { round = 0.55, steps = 2, colour = CORAL }),
			0,
			5.15,
			1.45
		)
		rover:Add(
			Shape.box(Vector3.new(2.45, 1.5, 0.3), { round = 0.14, steps = 1, colour = NIGHT }),
			0,
			5.15,
			2.12
		)
		extra:Add(
			Bits.face(Shape, 1.9, { mood = "laugh", open = true, iris = 0x2FC9A9, ink = 0x14163A }),
			0,
			5.22,
			2.3
		)
		for _, side in { -1, 1 } do
			rover:Add(Shape.ball(Vector3.new(0.5, 0.9, 0.9), 2):Paint(GOLD), side * 1.52, 5.15, 1.4)
		end
		rover:Add(Bits.post(Shape, { 0.6, 6, 1.4 }, { 0.75, 6.8, 1.4 }, 0.07, STEEL, 5))
		local glow = Shape.ball(0.42, 2):Paint(MINT):Move(0.77, 6.9, 1.4)
		-- The collection.
		rover:Add(
			Bits.open(Shape, { { 0.95, 2.5 }, { 1.2, 3.25 }, { 1.05, 3.25 }, { 0.9, 2.7 } }, VIOLET, 14, 0),
			0,
			0,
			-1.2
		)
		for i, at in
			{
				{ -0.4, 3.2, -1.5, 0.9, GREY },
				{ 0.45, 3.2, -1.3, 0.8, 0xC9A7E8 },
				{ 0, 3.35, -0.75, 0.7, MINT },
			}
		do
			extra:Add(Shape.ball(at[4], 2, 2.6):Paint(at[5]):Turn(20 * i, 40 * i, 0), at[1], at[2], at[3])
		end
		return made(make, rover, extra, glow, { shine = 0.06 })
	end),

	-- The proof. Take a piece; it grows back.
	["moon/decor_cheese"] = star(function(make)
		local Shape = make.Shape
		local Colour = Shape.Colour
		local body = 0xFFDC62
		local wedge = Shape.slab(
			{ { -3.6, -2.4 }, { 3.6, -2.4 }, { 3.2, -1.3 }, { 0.5, 3.7 }, { -0.5, 3.7 }, { -3.2, -1.3 } },
			2.7,
			{ round = 0.45, steps = 3, colour = body }
		)
			:Turn(-90, 0, 0)
			:Move(0, 1.6, 0)
		wedge:Paint(function(_, y, _, _, ny)
			return if ny > 0.75
				then 0xFFE58A
				else Colour.mix(0xFFBE45, body, math.clamp((y - 0.2) / 1.6, 0, 1))
		end)
		-- A plate of moon stone under it.
		wedge:Add(
			Bits.open(
				Shape,
				{ { 4.1, 0 }, { 4.7, 0.3 }, { 4.55, 0.4 }, { 3.9, 0.26 }, { 0, 0.26 } },
				PALE,
				28,
				0
			)
		)
		wedge:Add(hoop(Shape, 4.65, 0.09, VIOLET, 28), 0, 0.36, 0)
		-- Holes: dark above where the rim throws its shadow, light below.
		local extra = Shape.new()
		local function hole(size, x, y, z, up)
			local out = Bits.disc(Shape, size * 1.14, size * 1.1, 0xFFEFAE, 18)
			out:Add(Bits.disc(Shape, size, size * 0.96, 0xC97F1D, 18, 0xF0AF3E), 0, size * 0.03, 0.015)
			out:Add(Bits.disc(Shape, size * 0.72, size * 0.52, 0xA8641A, 14, 0xC97F1D), 0, size * 0.17, 0.03)
			if up then
				out:Turn(-90, 0, 0)
			end
			extra:Add(out, x, y, z)
		end
		for _, at in
			{
				{ -2.35, 1, 1.25 },
				{ 2.4, 1.95, 0.95 },
				{ 2.6, 0.85, 0.62 },
				{ -2.7, 2.25, 0.55 },
				{ 1.45, 0.72, 0.4 },
			}
		do
			hole(at[3], at[1], at[2], 2.43)
		end
		for _, at in
			{
				{ -1.4, 0.4, 1.7 },
				{ 1.5, 0.9, 1 },
				{ 0.2, -1.7, 0.9 },
				{ -1.6, 1.7, 0.45 },
				{ 0.6, 1.6, 0.5 },
			}
		do
			hole(at[3], at[1], 2.98, at[2], true)
		end
		-- It is melting a little: warm feelings.
		for _, at in { { -3.3, 0.5 }, { -1.6, 0.35 }, { 3.2, 0.7 }, { 1.45, 0.3 } } do
			wedge:Add(
				Shape.tube(
					{ { at[1], 2.72, 2.2 }, { at[1], 2.65, 2.5 }, { at[1], 2.5 - at[2], 2.52 } },
					function(t)
						return 0.16 + 0.07 * t
					end,
					{ sides = 6, smooth = 2, cap = "round", colour = 0xFFD23C }
				)
			)
		end
		extra:Add(
			Bits.face(Shape, 2.1, { mood = "smile", iris = 0xD0562F, cheeks = 0xFF9A6B, lash = true }),
			0.1,
			1.5,
			2.5
		)
		-- A flag: first cheese on the Moon.
		wedge:Add(Bits.post(Shape, { 0.1, 2.9, -1.9 }, { 0.1, 5.2, -1.9 }, 0.08, STEEL, 6))
		local cloth = Shape.sheet(1, 1, {
			cells = { 5, 1 },
			thick = 0.08,
			colour = VIOLET,
			at = function(u, v)
				return 0.14 + u * 1.7, 5.15 - v * 1.05, -1.9 + 0.13 * math.sin(u * 6)
			end,
		})
		wedge:Add(cloth)
		extra:Add(Bits.badge(Shape, "star", 0.7, GOLD, 0.1), 0.95, 4.62, -1.8)
		-- Crumbs, and a knife that has given up.
		for i, at in { { -3.9, 1.9, 0.4 }, { -4.2, 1.2, 0.28 }, { 3.9, 1.5, 0.36 } } do
			extra:Add(Shape.ball(at[3], 1, 2.8):Paint(body):Turn(i * 20, i * 50, 0), at[1], 0.45, at[2])
		end
		dust(Shape, extra, { { -4.2, -2.6, 1.5 }, { 4.4, -2.2, 1.3, VIOLET } })
		return made(make, wedge, extra, nil, { shine = 0.02 })
	end),
	["moon/decor_mouse"] = function(make)
		-- Looks out of the cheese; feet on the origin.
		local Shape = make.Shape
		local fur = 0xC9C6EC
		local mouse = Shape.puff(
			{ { 0, 0.35, 0, 0.6 }, { 0, 1.15, 0.05, 0.72 }, { 0, 1, 0.55, 0.38 } },
			{ detail = 5, blend = 0.35, centre = { 0, 0.85, 0.1 }, colour = fur }
		)
		local extra = Shape.new()
		for _, side in { -1, 1 } do
			mouse:Add(
				Shape.ball(Vector3.new(1, 1, 0.26), 3):Paint(fur):Turn(0, side * -14, 0),
				side * 0.72,
				1.95,
				-0.05
			)
			mouse:Add(
				Shape.ball(Vector3.new(0.7, 0.7, 0.2), 2):Paint(0xFFA9C2):Turn(0, side * -14, 0),
				side * 0.7,
				1.93,
				0.06
			)
			Bits.on(
				mouse,
				Bits.eye(Shape, 0.5, { look = { -side * 0.3, 0 }, iris = 0x5B55C8 }),
				side * 0.32,
				1.38,
				extra,
				0.04
			)
			for k = 0, 1 do
				extra:Add(
					Bits.line(Shape, { { side * 0.25, 0.98 }, { side * 0.85, 1.04 - 0.2 * k } }, 0.035, NIGHT),
					0,
					0,
					0.85
				)
			end
			-- Paws on the edge.
			mouse:Add(dot(Shape, 0.34, 0xFFA9C2), side * 0.45, 0.42, 0.62)
		end
		mouse:Add(Shape.ball(0.27, 2):Paint(CORAL), 0, 1.06, 0.93)
		extra:Add(Bits.disc(Shape, 0.17, 0.2, WHITE, 6), 0, 0.72, 0.86)
		-- The collar of a space suit.
		mouse:Add(hoop(Shape, 0.62, 0.13, GOLD, 14), 0, 0.5, 0)
		mouse:Add(Bits.open(Shape, { { 0.72, -0.2 }, { 0.64, 0.45 } }, PALE, 14, 0))
		return made(make, mouse, extra, nil, { shine = 0 })
	end,

	-- A net on a pole for shooting stars. What it catches shines all night.
	["moon/decor_catcher"] = star(function(make)
		local Shape = make.Shape
		local base = Shape.puff(
			{ { 0, 0.4, 0, 1.9 }, { -1.1, 0.2, 0.4, 1.3 }, { 1.1, 0.2, 0.2, 1.4 } },
			{ detail = 5, blend = 0.4, centre = { 0, 0.4, 0 }, colour = GREY }
		)
		base:Flat(0)
		base:Paint(function(_, y, _, _, ny)
			return if ny > 0.8 then 0xCDD2EA else Shape.Colour.mix(0x7E7DB8, GREY, math.clamp(y / 1.4, 0, 1))
		end)
		for _, at in { { -1.6, 0.9, 0.38 }, { 1.7, -0.5, 0.45 } } do
			local y, nx, ny, nz = base:Top(at[1], at[2])
			base:Add(
				crater(Shape, at[3]):Turn(math.deg(math.asin(nz)), 0, -math.deg(math.asin(nx))),
				at[1] + nx * 0.03,
				y + ny * 0.03,
				at[2] + nz * 0.03
			)
		end
		local extra, glow = Shape.new(), Shape.new()
		Bits.on(
			base,
			Bits.face(Shape, 1.9, { mood = "wow", look = { 0, 0.9 }, iris = 0x8E5BE8 }),
			0,
			1.15,
			extra,
			0.06
		)
		-- A striped pole.
		local pole = Shape.tube(
			{ { 0, 1.8, 0 }, { 0, 4.4, 0 }, { 0, 7, 0 } },
			0.27,
			{ sides = 10, smooth = 8, colour = PALE }
		)
		pole:Split(function(x, y, z)
			return math.sin(math.atan2(z, x) + y * 3.2)
		end, VIOLET)
		base:Add(pole)
		base:Add(
			Bits.open(Shape, { { 0.3, 6.7 }, { 0.62, 7.05 }, { 0.62, 7.3 }, { 0.3, 7.45 } }, GOLD, 14, 0)
		)
		base:Add(hoop(Shape, 2.05, 0.22, GOLD, 24), 0, 9.25, 0)
		-- The net: two sets of cords that cross.
		Bits.around(9, function(a)
			for _, way in { -1, 1 } do
				local cord = {}
				for i = 0, 5 do
					local t = i / 5
					local b, r = a + way * t * 0.75, 2.03 * math.cos(t * 1.45) ^ 0.75
					cord[i + 1] = { math.cos(b) * r, 9.2 - 1.85 * t, math.sin(b) * r }
				end
				extra:Add(Shape.tube(cord, 0.045, { sides = 3, smooth = 0, colour = WHITE }):Minor())
			end
		end)
		-- Yesterday's catch in a jar.
		local jar =
			Bits.open(Shape, { { 0.8, 0 }, { 0.86, 0.9 }, { 0.6, 1.25 }, { 0.6, 1.4 } }, 0xD8FAFF, 16, 1)
				:Move(2.7, 0.05, 1.4)
		base:Add(
			Bits.open(Shape, { { 0.68, 1.35 }, { 0.68, 1.62 }, { 0, 1.66 } }, CORAL, 14, 0),
			2.7,
			0.05,
			1.4
		)
		for i, at in { { 2.5, 0.38, 1.55 }, { 2.95, 0.55, 1.3 }, { 2.65, 0.92, 1.35 } } do
			glow:Add(
				Bits.badge(Shape, "star", 0.55, ({ GOLD, MINT, 0xFF9FC0 })[i], 0.18):Turn(0, i * 40, i * 25),
				at[1],
				at[2],
				at[3]
			)
		end
		dust(Shape, extra, { { -2.4, 1.6, 1.3, SKY }, { 2.2, -1.8, 1.2 } })
		return make.Craft.pieces(
			made(make, base, extra, glow, { shine = 0.04 }),
			{ make.Craft.piece(jar, "SmoothPlastic", { transparency = 0.65, reflectance = 0.1 }) }
		)
	end),
	["moon/decor_star"] = function(make)
		local Shape = make.Shape
		local outline = {}
		for i = 0, 29 do
			local a = i / 30 * 2 * math.pi + math.pi / 2
			local r = 1.02 + 0.32 * math.cos(5 * (a - math.pi / 2))
			outline[i + 1] = { math.cos(a) * r, math.sin(a) * r }
		end
		local body =
			Shape.slab(outline, 0.4, { round = 0.12, steps = 1, puff = 0.34, rings = 3, colour = 0xFFC02E })
		local face = Shape.new()
		Bits.on(
			body,
			Bits.face(Shape, 1.15, { mood = "laugh", cheeks = 0xFF8A5C }),
			0,
			0.06,
			face,
			0.07,
			true
		)
		-- One plaster: the last landing was hard.
		face:Add(
			Shape.box(Vector3.new(0.5, 0.18, 0.06), { round = 0.024, steps = 1, colour = 0xFFE3C8 })
				:Turn(0, 20, 38),
			0.62,
			0.52,
			0.36
		)
		-- Solid, so that it stays a star in any light; only its edge shines.
		local rim = {}
		for i, p in outline do
			rim[i] = { p[1] * 1.1, p[2] * 1.1 }
		end
		body:Shade():Add(face)
		return {
			make.Craft.piece(body, "SmoothPlastic", { reflectance = 0.05 }),
			make.Craft.piece(Shape.slab(rim, 0.16, { colour = 0xFFE27A }), "Neon", { light = true }),
		}
	end,

	-- Three seats on their way round a small sun.
	["moon/decor_orbit"] = star(function(make)
		local Shape = make.Shape
		local base = rock(Shape, 3, 1, {
			seed = 4,
			dome = 0.2,
			craters = { { -1.7, 1.2, 0.42 }, { 1.6, 1.5, 0.35 }, { 1.4, -1.7, 0.45 } },
		})
		-- The post, turned like a chess piece.
		base:Add(Bits.open(Shape, {
			{ 1.15, 1 },
			{ 1.05, 1.35 },
			{ 0.55, 1.7 },
			{ 0.42, 3 },
			{ 0.62, 3.3 },
			{ 0.42, 3.6 },
			{ 0.38, 6.2 },
			{ 0.7, 6.5 },
			{ 0.45, 7.6 },
			{ 0.4, 8 },
		}, VIOLET, 16, 1))
		for _, at in { { 1.12, 1.2 }, { 0.62, 3.3 }, { 0.68, 6.5 } } do
			base:Add(hoop(Shape, at[1], 0.12, GOLD, 16), 0, at[2], 0)
		end
		-- A sun on holiday.
		local sun = Shape.new()
		base:Add(Shape.ball(2.7, 5):Paint(0xFFC23A), 0, 9.25, 0)
		local extra = Shape.new()
		Bits.around(12, function(a, i)
			local long = if i % 2 == 0 then 0.95 else 0.65
			sun:Add(
				Shape.lathe(
					{ { 0, long }, { 0.3, 0 }, { 0, -0.05 } },
					{ sides = 6, smooth = 0, colour = if i % 2 == 0 then 0xFFD94F else 0xFF9A3C }
				):Turn(0, 0, math.deg(a) - 90),
				math.cos(a) * 1.4,
				9.25 + math.sin(a) * 1.4,
				0
			)
		end)
		for _, side in { -1, 1 } do
			extra:Add(
				Shape.ball(Vector3.new(0.98, 0.78, 0.3), 3, 2.5):Paint(NIGHT):Turn(0, side * 20, 0),
				side * 0.54,
				9.5,
				1.28
			)
			extra:Add(
				Bits.line(Shape, { { -0.2, 0.1 }, { 0.06, 0.22 } }, 0.07, WHITE):Turn(0, side * 20, 0),
				side * 0.56,
				9.5,
				1.46
			)
			extra:Add(
				Bits.line(Shape, { { 0, 0, 0 }, { side * 0.4, 0.06, -0.8 } }, 0.09, NIGHT),
				side * 0.98,
				9.55,
				1.1
			)
			extra:Add(Bits.disc(Shape, 0.4, 0.26, 0xFF7A52, 12):Turn(0, side * 34, 0), side * 0.82, 9, 1.13)
		end
		extra:Add(Shape.box(Vector3.new(0.3, 0.12, 0.12), { colour = NIGHT }), 0, 9.58, 1.4)
		extra:Add(Bits.mouth(Shape, 0.75, 0.45):Turn(12, 0, 0), 0, 8.96, 1.37)
		dust(Shape, extra, { { -2.8, 1.4, 1.4, CORAL }, { 2.9, 0.9, 1.2 }, { 0.6, 3, 1.1 } })
		return made(make, base, extra, sun, { floor = 0.02 })
	end),
	["moon/decor_orbit_arms"] = star(function(make)
		-- Turns around y at the origin; the seats hang four studs out.
		local Shape = make.Shape
		local arms = Bits.pot(
			Shape,
			{ { 0, 0.5 }, { 0.75, 0.4 }, { 1.05, 0 }, { 0.75, -0.4 }, { 0, -0.45 } },
			GOLD,
			16,
			{ smooth = 1 }
		)
		local extra = Shape.new()
		for i, colour in { MINT, CORAL, VIOLET } do
			local a = i / 3 * 2 * math.pi
			local c, s = math.cos(a), math.sin(a)
			local x, z = c * 4.4, s * 4.4
			arms:Add(
				Shape.tube(
					{ { c * 0.6, 0, s * 0.6 }, { c * 2.6, 0.85, s * 2.6 }, { x, 0.45, z } },
					function(t)
						return 0.26 - 0.08 * t
					end,
					{ sides = 8, smooth = 3, cap = "round", colour = STEEL }
				)
			)
			arms:Add(Shape.ball(0.62, 2):Paint(GOLD), x, 0.42, z)
			extra:Add(
				Bits.badge(Shape, "star", 0.8, 0xFFE28A, 0.2):Turn(0, 90 - math.deg(a), 0),
				c * 2.6,
				0.25,
				s * 2.6
			)
			-- Two ropes to a planet with its top cut off.
			for _, side in { -1, 1 } do
				arms:Add(
					Shape.tube(
						{ { x, 0.3, z }, { x - s * side * 1.15, -3.35, z + c * side * 1.15 } },
						0.07,
						{ sides = 5, colour = PALE }
					)
				)
			end
			local seat = Bits.open(Shape, {
				{ 0, -1.1 },
				{ 0.75, -0.95 },
				{ 1.25, -0.35 },
				{ 1.38, 0.5 },
				{ 1.28, 0.62 },
				{ 1.12, 0.5 },
				{ 0.9, 0 },
				{ 0, -0.1 },
			}, colour, 20, 1)
			seat:Paint(function(px, y, pz)
				local far = math.sqrt(px * px + pz * pz)
				if far < 1.2 and y > -0.2 then
					return 0xFFF0D8
				end
				return if math.sin(y * 9 + math.sin(math.atan2(pz, px) * 3) * 0.7) > 0.3
					then Shape.Colour.light(colour, 0.4)
					else colour
			end)
			-- Its ring, like Saturn's: two colours.
			local ring = Bits.open(
				Shape,
				{ { 1.42, -0.04 }, { 1.72, 0.04 }, { 2.05, 0 }, { 1.72, -0.08 }, { 1.42, -0.1 } },
				GOLD,
				22,
				0
			)
			ring:Paint(function(px, _, pz)
				return if px * px + pz * pz > 3 then GOLD else 0xFFE9B0
			end)
			seat:Add(ring:Turn(9, 0, 7), 0, -0.1, 0)
			arms:Add(seat, x, -3.9, z)
		end
		return made(make, arms, extra, nil, { shine = 0.05 })
	end),

	-- Say something into it. It says it back, but bigger.
	["moon/decor_dish"] = star(function(make)
		local Shape = make.Shape
		local base = rock(
			Shape,
			2.9,
			0.75,
			{ seed = 9, dome = 0.1, craters = { { -1.9, 0.9, 0.4 }, { 1.9, -1.1, 0.45 } } }
		)
		base:Add(
			Bits.open(
				Shape,
				{ { 1.35, 0.7 }, { 1.3, 1.1 }, { 0.75, 1.5 }, { 0.6, 3.4 }, { 0.85, 3.8 }, { 0, 4.1 } },
				PLUM,
				18,
				1
			)
		)
		base:Add(hoop(Shape, 1.33, 0.14, GOLD, 18), 0, 0.95, 0)
		base:Add(hoop(Shape, 0.8, 0.12, GOLD, 16), 0, 3.72, 0)
		-- The desk: knobs, a needle, and the button that says do not.
		local desk = Shape.box(Vector3.new(2, 1.5, 0.9), { round = 0.22, steps = 2, colour = PALE })
		desk:Add(
			Shape.box(Vector3.new(1.55, 0.62, 0.1), { round = 0.04, steps = 1, colour = NIGHT }),
			0,
			0.28,
			0.44
		)
		local wave = {}
		for i = 0, 10 do
			wave[i + 1] =
				{ -0.65 + i * 0.13, 0.28 + 0.2 * math.sin(i * 1.9) * math.sin(i / 10 * math.pi), 0.52 }
		end
		local glow = Shape.tube(wave, 0.035, { sides = 3, smooth = 0, colour = MINT })
		for i, colour in { CORAL, GOLD, SKY } do
			desk:Add(
				Shape.ball(Vector3.new(0.38, 0.38, 0.26), 2):Paint(colour),
				-1.05 + i * 0.52,
				-0.36,
				0.46
			)
		end
		local extra = Shape.new()
		base:Add(desk:Turn(-14, 0, 0):Turn(0, 24, 0), 3.5, 0.72, 1.9)
		glow:Turn(-14, 0, 0):Turn(0, 24, 0):Move(3.5, 0.72, 1.9)
		-- A cable to a small box with a big ear.
		base:Add(
			Shape.tube(
				{ { 0.9, 0.9, 1.4 }, { 2, 0.4, 2 }, { 3, 0.3, 1.7 } },
				0.09,
				{ sides = 5, smooth = 3, colour = NIGHT }
			)
		)
		dust(Shape, extra, { { -2.6, 1.7, 1.3, MINT }, { -1.9, -2.2, 1.2 } })
		return made(make, base, extra, glow, { floor = 0.02 })
	end),
	["moon/decor_dish_head"] = star(function(make)
		-- Turns around the origin, listens along +z.
		local Shape = make.Shape
		local dish = Bits.open(Shape, {
			{ 0, -0.6 },
			{ 1.8, -0.25 },
			{ 3.55, 1.25 },
			{ 3.95, 1.8 },
			{ 3.8, 1.92 },
			{ 3.4, 1.5 },
			{ 1.8, 0.28 },
			{ 0, 0 },
		}, PALE, 32, 1)
		dish:Paint(function(x, _, z, _, ny)
			local r = math.sqrt(x * x + z * z)
			if ny < 0 then
				return VIOLET
			elseif r > 3.1 then
				return 0xFFD9DF
			end
			return if r > 2.7 then GOLD else PALE
		end)
		-- Petals along the rim.
		dish:Split(function(x, y, z)
			return if x * x + z * z > 8.5 and y > 0.4 then math.sin(math.atan2(z, x) * 8) else -1
		end, CORAL)
		dish:Turn(90, 0, 0)
		dish:Add(hoop(Shape, 3.9, 0.17, GOLD, 32):Turn(90, 0, 0), 0, 0, 1.85)
		-- Three struts carry its red nose.
		for i = 0, 2 do
			local a = math.rad(90 + i * 120)
			dish:Add(
				Shape.tube(
					{ { math.cos(a) * 3.7, math.sin(a) * 3.7, 1.7 }, { 0, 0, 2.75 } },
					0.09,
					{ sides = 6, colour = STEEL }
				)
			)
		end
		dish:Add(
			Bits.open(Shape, { { 0.42, -0.35 }, { 0.5, 0.1 }, { 0, 0.15 } }, PLUM, 12, 0):Turn(90, 0, 0),
			0,
			0,
			2.6
		)
		local extra = Shape.new()
		for _, side in { -1, 1 } do
			extra:Add(
				Bits.eye(Shape, 1.35, { iris = 0x3F8CF0, look = { -side * 0.25, 0.1 } })
					:Turn(0, -side * 14, 0),
				side * 1.12,
				0.85,
				0.78
			)
			extra:Add(
				Bits.disc(Shape, 0.85, 0.55, Bits.CHEEK, 16):Turn(0, -side * 24, 0),
				side * 1.85,
				-0.35,
				0.86
			)
		end
		extra:Add(Bits.mouth(Shape, 1.35, 0.95):Turn(-14, 0, 0), 0, -0.7, 0.62)
		local nose = Shape.ball(0.85, 3):Paint(CORAL):Move(0, 0, 3)
		return made(make, dish, extra, nose, { shine = 0.06 })
	end),

	-- Helmets for everyone who is going up. Or only as far as the pond.
	["moon/decor_helmets"] = star(function(make)
		local Shape = make.Shape
		local rack = Shape.box(Vector3.new(7, 0.95, 2.6), { round = 0.4, steps = 3, colour = VIOLET })
			:Move(0, 0.55, 0)
		rack:Add(
			Shape.box(Vector3.new(7.1, 0.22, 2.7), { round = 0.1, steps = 1, colour = GOLD }),
			0,
			0.24,
			0
		)
		local extra = Shape.new()
		for i = -1, 1 do
			local top = 2.35 + 0.5 * (1 - math.abs(i))
			rack:Add(
				Shape.tube({ { i * 2.2, 0.9, 0 }, { i * 2.2, top, 0 } }, 0.24, { sides = 9, colour = STEEL })
			)
			rack:Add(hoop(Shape, 0.36, 0.14, GOLD, 12), i * 2.2, 1.08, 0)
			rack:Add(Shape.ball(Vector3.new(1.3, 0.5, 1.3), 2):Paint(PLUM), i * 2.2, top, 0)
			-- Name plates: heart, star, and one for you.
			if i ~= 0 then
				extra:Add(
					Bits.badge(
						Shape,
						if i < 0 then "heart" else "star",
						0.72,
						if i < 0 then CORAL else GOLD,
						0.14
					),
					i * 2.35,
					0.62,
					1.32
				)
			end
		end
		extra:Add(Bits.face(Shape, 1.5, { mood = "smile", iris = 0xFF8A3A }), 0, 0.62, 1.34)
		-- The flag nobody else may put up. It waves; there is no wind here.
		rack:Add(Bits.post(Shape, { 3.9, 0, 0 }, { 3.9, 6.6, 0 }, 0.13, STEEL, 8))
		rack:Add(Shape.ball(0.5, 2):Paint(GOLD), 3.9, 6.7, 0)
		local flag = Shape.sheet(1, 1, {
			cells = { 9, 3 },
			thick = 0.1,
			colour = CORAL,
			at = function(u, v)
				return 3.95 + u * 2.9, 6.35 - v * 1.95 - 0.12 * u, 0.26 * u * math.sin(u * 7)
			end,
		})
		flag:Paint(function(_, _, _, _, _, _, colour)
			return colour
		end)
		rack:Add(flag)
		extra:Add(Bits.disc(Shape, 1.15, 1.15, 0xFFF0C2, 18):Turn(0, 16, 0), 5.2, 5.3, 0.19)
		extra:Add(Bits.disc(Shape, 0.3, 0.3, 0xE8CF94, 10):Turn(0, 16, 0), 5.05, 5.45, 0.27)
		extra:Add(Bits.disc(Shape, 0.2, 0.2, 0xE8CF94, 9):Turn(0, 16, 0), 5.4, 5.12, 0.18)
		-- Boots, waiting.
		for _, x in { -3.75, -3 } do
			extra:Add(Shape.ball(Vector3.new(0.6, 0.5, 1), 2, 2.4):Paint(PALE), x - 0.5, 0.25, 1.95)
			extra:Add(Shape.ball(Vector3.new(0.58, 0.9, 0.6), 2, 2.4):Paint(PALE), x - 0.5, 0.6, 1.72)
			extra:Add(hoop(Shape, 0.27, 0.09, CORAL, 10), x - 0.5, 0.95, 1.72)
		end
		dust(Shape, extra, { { 3.9, 0.6, 1.5, MINT }, { -3.8, -1.2, 1.3 }, { 2.4, 1.9, 1 } })
		return made(make, rack, extra, nil, { shine = 0.06 })
	end),
	["moon/decor_helmet"] = function(make)
		-- Sits on a head whose top is at the origin plus one.
		local Shape = make.Shape
		local shell = Shape.ball(2.55, 5):Paint(WHITE)
		-- A stripe over the top.
		shell:Split(function(x, y, z)
			return if y > -0.2 or z < 0 then 0.2 - math.abs(x) else -1
		end, 0xFFB9C4)
		shell:Add(
			Bits.open(
				Shape,
				{ { 0.85, -0.95 }, { 1.08, -1.02 }, { 1.12, -1.3 }, { 0.85, -1.34 } },
				0xB9C0DE,
				20,
				0
			)
		)
		-- The frame of the window.
		local frame = {}
		for i = 0, 19 do
			local a = i / 20 * 2 * math.pi
			local x, y = math.cos(a) * 0.92, 0.12 + math.sin(a) * 0.68
			frame[i + 1] = { x, y, math.sqrt(math.max(0, 1.31 ^ 2 - x * x - y * y)) }
		end
		shell:Add(Shape.tube(frame, 0.12, { closed = true, sides = 6, smooth = 0, colour = 0xFFD98A }))
		for _, side in { -1, 1 } do
			shell:Add(
				Shape.lathe(
					{ { 0, 0.32 }, { 0.34, 0.3 }, { 0.46, 0.14 }, { 0.5, 0 }, { 0, 0 } },
					{ sides = 12, smooth = 0, colour = 0xFF9AA8 }
				):Turn(0, 0, -side * 90),
				side * 1.18,
				0,
				0
			)
		end
		shell:Add(Bits.post(Shape, { 1.42, 0.1, 0 }, { 1.62, 1.2, 0 }, 0.05, 0xB9C0DE, 5))
		shell:Add(Shape.ball(0.3, 2):Paint(0xFF7A8A), 1.64, 1.28, 0)
		-- A curved pane that fills the frame exactly.
		local visor = Shape.new()
		visor:Vertex(0, 0.12, 1.42)
		for ring = 1, 4 do
			local t = ring / 4
			for i = 0, 19 do
				local a = i / 20 * 2 * math.pi
				local x, y = math.cos(a) * 0.92 * t, 0.12 + math.sin(a) * 0.68 * t
				visor:Vertex(x, y, math.sqrt(math.max(0, 1.31 ^ 2 - x * x - y * y)) + 0.11 * (1 - t * t))
			end
		end
		local dark, smooth = Shape.Colour.of(0x34387A), 1
		for i = 0, 19 do
			local n = (i + 1) % 20
			visor:Triangle(1, 2 + i, 2 + n, dark, smooth, 0)
			for ring = 0, 2 do
				local b = 2 + ring * 20
				visor:Quad(b + i, b + 20 + i, b + 20 + n, b + n, dark, smooth, 0)
			end
		end
		local shine = Shape.new()
		Bits.on(
			visor,
			Bits.line(Shape, { { -0.3, -0.12 }, { -0.12, 0.16 }, { 0.2, 0.28 } }, 0.1, WHITE),
			-0.38,
			0.42,
			shine,
			0.03
		)
		Bits.on(visor, Bits.disc(Shape, 0.15, 0.18, WHITE, 9), -0.62, 0.08, shine, 0.04)
		shell:Shade():Add(shine)
		return {
			make.Craft.piece(shell, "SmoothPlastic", { reflectance = 0.04 }),
			make.Craft.piece(visor, "SmoothPlastic", { reflectance = 0.28 }),
		}
	end,
}
