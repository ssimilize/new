-- Decor of Toon Meadows: ink, flat colour, a face wherever one fits. What each does: src/shared/Acts/toon.luau.
-- Triangles go where they are seen: round outlines and faces. Ink doubles a body, so what sits on one gets none (cel).
local Bits = require(script.Parent.Parent.Bits)

local GOLD, BARK, CREAM = Bits.GOLD, Bits.BARK, Bits.CREAM
local RED, BLUE, GREEN = 0xFF5A5F, 0x3FB4FF, 0x74DB4C
local GRASS, STONE, WHITE, PINK = 0x4FBF45, 0xB9C4D8, 0xFFFFFF, 0xFF9FD0

-- Light and shade with a hard edge, no ink: for the small things that sit on or beside an inked body.
local function cel(make, shape, shade)
	local Shape = make.Shape
	local LX, LY, LZ = Shape.LIGHT[1], Shape.LIGHT[2], Shape.LIGHT[3]
	shape:Paint(function(_, _, _, nx, ny, nz, colour)
		local light = nx * LX + ny * LY + nz * LZ
		return if light > 0.1 then colour else Shape.Colour.dark(colour, shade or 0.22)
	end)
	return shape:Calm(0.7):Minor()
end

-- Ink and two tones; what is drawn on comes after, so that it gets no line of its own.
local function toon(make, shape, face, options)
	local o = options or {}
	o.unit, o.strokes, o.shine = o.unit or 5, o.strokes or 0, o.shine or false
	o.line = o.line or 0.15
	if o.trim ~= false then
		Bits.trim(shape, o.floor)
	end
	local pieces = make.Craft.toon(shape, o)
	if face then
		pieces[1].shape:Add(face)
	end
	return pieces
end

-- Grass and a flower or two where a thing meets the ground: it has always stood there.
-- list = { { x, z, tall, colour of a flower or nil }, ... }
local function meadow(Shape, into, list)
	for i, at in list do
		into:Add(Bits.tuft(Shape, at[3], GRASS, 5, i * 1.3), at[1], 0, at[2])
		if at[4] then
			local stalk = at[3] * 0.95
			into:Add(
				Shape.tube({ { 0, 0, 0 }, { 0, stalk, 0.12 } }, 0.06, { sides = 3, colour = GRASS }),
				at[1],
				0,
				at[2] + 0.1
			)
			into:Add(Bits.flower(Shape, at[3] * 0.85, at[4]):Turn(38, 0, 0), at[1], stalk - 0.06, at[2] + 0.2)
		end
	end
	return into
end

local open = Bits.open

-- More than 2,500 triangles: the stars of the ranch.
local function star(make)
	return { landmark = true, make = make }
end

return {
	-- A mushroom that loves to be jumped on. Its cap is a thing of its own: it squashes.
	["toon/decor_bouncer"] = function(make)
		local Shape = make.Shape
		local stem =
			open(Shape, { { 2.35, 0 }, { 2.62, 0.45 }, { 2.2, 1.4 }, { 1.95, 2.1 }, { 2.2, 2.9 } }, CREAM, 20)
		-- The frill under the cap.
		local extra = cel(
			make,
			open(Shape, { { 2.75, 2.25 }, { 2.1, 3.1 } }, 0xFFE1B8, 20, 0, {
				wave = function(a)
					return 1 + 0.05 * math.sin(a * 10)
				end,
			})
		)
		local face = Bits.on(stem, Bits.face(Shape, 2.5, { mood = "laugh" }), 0, 1.25, extra)
		for i, at in { { 3.2, 0.7, 0xFFB52E }, { -3.1, 1, 0xB58CFF }, { 2.3, -2.4, 0xFF8FB8 } } do
			local small = open(Shape, { { 0.36, 0 }, { 0.28, 0.9 } }, CREAM, 8, 0)
			small:Add(open(Shape, { { 0.2, 0.85 }, { 0.84, 0.8 }, { 0.7, 1.25 }, { 0, 1.5 } }, at[3], 12))
			local size = 0.85 + 0.2 * i
			if i < 3 then
				local eyes = Shape.new()
				for _, side in { -1, 1 } do
					eyes:Add(Bits.disc(Shape, 0.15, 0.24, Bits.INK, 8), side * 0.12, 0.5, 0.36)
				end
				face:Add(eyes:Scale(size):Turn(0, 0, -at[1] * 3), at[1], 0, at[2])
			end
			stem:Add(small:Turn(0, 0, -at[1] * 3):Scale(size), at[1], 0, at[2])
		end
		meadow(Shape, face, {
			{ 1.9, 2.2, 0.9 },
			{ -2, 2.3, 1.1, WHITE },
			{ -3.8, -0.4, 0.9 },
			{ 3.9, -0.6, 1, PINK },
		})
		return toon(make, stem, face, { floor = 0.05 })
	end,
	["toon/decor_bouncer_cap"] = function(make)
		local Shape = make.Shape
		local cap = Bits.pot(Shape, {
			{ 0, 2 },
			{ 1.8, 1.8 },
			{ 3.6, 1.05 },
			{ 4.7, -0.1 },
			{ 4.5, -0.8 },
			{ 3, -0.45, true },
			{ 0, -0.2 },
		}, RED, 26, { smooth = 1 })
		cap:Split(function(_, y)
			return -y - 0.62
		end, 0xFFD9B8)
		-- Dots that stand out like buttons.
		local dots = Shape.new()
		local dot = open(Shape, { { 0, 0.2 }, { 0.62, 0.12 }, { 0.8, -0.14 } }, WHITE, 14)
		for _, at in
			{
				{ 0.4, 1.1, 0.95 },
				{ 2.5, 0.6, 1.15 },
				{ -2.2, 1.7, 1.05 },
				{ -1.1, 3.4, 0.7 },
				{ 1.3, 3.3, 0.85 },
				{ 3.7, 1.8, 0.7 },
				{ -3.7, -0.4, 0.8 },
				{ -1.5, -1.8, 1 },
				{ 1.4, -2.6, 0.9 },
				{ 3.4, -1.7, 0.6 },
			}
		do
			local y, nx, ny, nz = cap:Top(at[1], at[2])
			if y then
				dots:Add(
					dot:Clone():Scale(at[3]):Turn(math.deg(math.asin(nz)), 0, -math.deg(math.atan2(nx, ny))),
					at[1],
					y,
					at[2]
				)
			end
		end
		return toon(make, cap, cel(make, dots, 0.14), { shine = true, unit = 6 })
	end,

	-- A big soft monster that puts its tongue out: that is the slide. Steps go up its back.
	["toon/decor_slide"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local blue, deep = 0x8A6BFF, 0x6A4BE0
			local body = Shape.puff(
				{ { 0, 3.3, -3, 3.9 }, { 0, 7.3, -2.7, 3.2 } },
				{ detail = 5, blend = 0.35, centre = { 0, 5, -3 }, colour = blue }
			)
			body:Flat(0)
			body:Add(Shape.ball(Vector3.new(3.4, 3, 3.6), 2):Paint(blue), 0, 1.6, -6.4)
			local small = Shape.new()
			for _, side in { -1, 1 } do
				body:Add(
					Shape.ball(Vector3.new(1.8, 3.3, 1.2), 2)
						:Soft(180)
						:Paint(blue)
						:Turn(0, side * 12, -side * 24),
					side * 2.3,
					10.6,
					-2.8
				)
				small:Add(
					Shape.ball(Vector3.new(1, 2.1, 0.5), 1)
						:Soft(180)
						:Paint(PINK)
						:Turn(0, side * 12, -side * 24),
					side * 2.36,
					10.5,
					-2.3
				)
				-- Feet with three toes.
				body:Add(Shape.ball(Vector3.new(2.7, 1.5, 3.3), 3):Paint(deep), side * 3, 0.55, 0.5)
				for toe = -1, 1 do
					small:Add(
						Shape.ball(Vector3.new(0.85, 0.8, 0.8), 1):Soft(180):Paint(CREAM),
						side * 3 + toe * 0.78,
						0.42,
						1.95 - 0.22 * math.abs(toe)
					)
				end
				-- Arms that hold the tongue so that nobody falls off.
				body:Add(Shape.tube({
					{ side * 3, 5, -2.2 },
					{ side * 4.5, 3.9, -0.7 },
					{ side * 3.7, 2.75, 1 },
					{ side * 2.4, 2.9, 1.7 },
				}, function(t)
					return 0.72 + 0.12 * math.sin(t * math.pi) + 0.1 * t
				end, { sides = 8, smooth = 1, cap = "round", colour = blue }))
				-- Two teeth nobody is afraid of.
				small:Add(
					open(Shape, { { 0, -0.95 }, { 0.26, -0.55 }, { 0.38, 0 } }, WHITE, 8),
					side * 1.1,
					6.72,
					0.8
				)
			end
			-- The upper lip over the tongue.
			body:Add(Shape.tube({
				{ -2.3, 5.9, -0.5 },
				{ -1.6, 6.8, 0.25 },
				{ 0, 7.1, 0.55 },
				{ 1.6, 6.8, 0.25 },
				{ 2.3, 5.9, -0.5 },
			}, 0.45, { sides = 7, smooth = 1, cap = "round", colour = blue }))
			-- The tongue: a gutter of a slide with a crease down its middle, its end round.
			local tongue = Shape.sheet(3, 10.6, {
				cells = { 6, 9 },
				thick = 0.6,
				colour = 0xFF7F96,
				at = function(u, v)
					local far = math.max(0, v - 0.78) / 0.22
					local side = math.abs(2 * u - 1)
					local z = 0.2 + v * 9.8 - 1.3 * far * side ^ 2.6
					local y = 5.95 * (1 - v) ^ 1.7 + 0.45 + 1.5 * math.max(0, v - 0.8)
					return (u - 0.5) * (3.2 + 0.5 * v) * (1 - 0.1 * far ^ 2),
						y + 0.7 * side ^ 2.4 * (1 - 0.35 * far),
						z
				end,
			})
			tongue:Split(function(x, _, z)
				return math.min(0.13 - math.abs(x), 7.4 - z)
			end, 0xE0607C)
			body:Add(tongue)
			for step = 1, 4 do
				body:Add(
					Shape.box(Vector3.new(2.7, 0.75, 1.5), { round = 0.25, steps = 1, colour = GOLD }),
					0,
					step * 1.45 - 0.7,
					-8.4 + step * 0.62
				)
			end
			local face = cel(make, small, 0.16)
			for _, side in { -1, 1 } do
				Bits.on(
					body,
					Bits.eye(Shape, 1.8, { look = { -side * 0.3, -0.7 }, iris = 0x35C6A0 }),
					side * 1.25,
					8.7,
					face,
					0.12
				)
				Bits.on(body, Bits.disc(Shape, 1.15, 0.75, PINK, 16), side * 2.35, 7.3, face, 0.1)
			end
			face:Add(Bits.tuft(Shape, 1.6, deep, 5, 2), 0, 10.3, -2.4)
			return toon(make, body, face, { unit = 9, line = 0.2, floor = 0.1 })
		end,
	},

	-- Seven keys on the grass, wide enough for a paw. Each key is its own thing (it goes down).
	["toon/decor_piano"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local box = Shape.box(Vector3.new(11.8, 0.7, 5.7), { round = 0.3, steps = 1, colour = RED })
				:Move(0, 0.3, 0)
			-- The back board swings up like a wave, with a lip of gold.
			local wave, lip = {}, {}
			for i = 0, 14 do
				local u = i / 14 * 2 - 1
				wave[i + 1] = { -u * 5.7, 2.35 + 0.57 * math.cos(u * math.pi) }
			end
			table.insert(wave, { -5.9, 0.2 })
			table.insert(wave, { 5.9, 0.2 })
			for i = 0, 8 do
				local u = i / 8 * 2 - 1
				lip[i + 1] = { u * 5.55, 2.4 + 0.57 * math.cos(u * math.pi), -2.75 }
			end
			box:Add(Shape.slab(wave, 1.1, { round = 0.2, steps = 1, colour = RED }), 0, 0, -2.75)
			box:Add(Shape.tube(lip, 0.3, { sides = 6, smooth = 1, cap = "round", colour = GOLD }))
			for _, side in { -1, 1 } do
				box:Add(
					open(Shape, { { 0.66, 0 }, { 0.42, 0.7 }, { 0.62, 1.8 } }, GOLD, 10),
					side * 5.7,
					0.4,
					-2.75
				)
				box:Add(Shape.ball(1.5, 3):Paint(0xFFE98A), side * 5.7, 2.6, -2.75)
			end
			local face = Bits.face(Shape, 2.6, { mood = "laugh", open = true, iris = 0x8A5BFF })
				:Move(0, 1.9, -2.12)
			-- Notes that somebody painted on it.
			for i, side in { -1, 1 } do
				local note = Bits.disc(Shape, 0.62, 0.46, CREAM, 12):Turn(0, 0, 20)
				note:Add(Bits.line(Shape, { { 0.24, 0.1 }, { 0.26, 1.05 } }, 0.13, CREAM))
				note:Add(Bits.line(Shape, { { 0.26, 1.05 }, { 0.5, 0.92 }, { 0.62, 0.62 } }, 0.16, CREAM))
				face:Add(note:Turn(0, 0, side * 10), side * 3.1, 1.15 + 0.2 * i, -2.12)
			end
			return toon(make, box, face, { floor = 0.05 })
		end,
	},
	["toon/decor_piano_key"] = function(make)
		local Shape = make.Shape
		local key = Shape.box(Vector3.new(1.42, 0.55, 4), { round = 0.2, steps = 2, colour = WHITE })
		-- A paw print where the paw goes.
		local ink = Shape.new()
		ink:Add(Bits.disc(Shape, 0.72, 0.6, 0xFFB3C1, 14):Turn(-90, 0, 0), 0, 0.3, 1.05)
		for i, x in { -0.42, -0.15, 0.15, 0.42 } do
			ink:Add(
				Bits.disc(Shape, 0.23, 0.3, 0xFFB3C1, 9):Turn(-90, 0, 0),
				x,
				0.3,
				if i == 1 or i == 4 then 0.62 else 0.42
			)
		end
		return toon(make, key, ink, { line = 0.1, shade = 0.2 })
	end,

	-- A frog in a stone basin who spits a fountain. When a giant drinks it empty, she sulks.
	["toon/decor_fountain"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local basin = open(
				Shape,
				{ { 4.6, 0 }, { 5.05, 0.7 }, { 4.7, 1.5, true }, { 4.2, 1.5, true } },
				STONE,
				20,
				0
			)
			-- Stones set into the rim, no two alike.
			Bits.around(8, function(a, i)
				basin:Add(
					Shape.ball(Vector3.new(3.1, 1.1, 1.4 + 0.15 * math.sin(i * 2)), 2, 2.8)
						:Soft(180)
						:Paint(if i % 3 == 0 then 0xCDD6E6 elseif i % 3 == 1 then 0xA3AFC6 else STONE)
						:Turn(0, 90 - math.deg(a) + 6 * math.sin(i * 3), 0),
					math.cos(a) * 4.62,
					1.45 + 0.08 * math.sin(i * 1.7),
					math.sin(a) * 4.62
				)
			end)
			-- A lily pad to sit on.
			basin:Add(open(Shape, { { 0.9, 0.6 }, { 1.5, 2 } }, 0x3FA85A, 10, 0))
			basin:Add(open(Shape, { { 1, 1.95 }, { 2.7, 2 }, { 2.5, 2.24 }, { 0, 2.18 } }, 0x3FBF62, 18, 0))
			local skin, pale = 0x6BE07A, 0xEFFFC9
			local frog = Shape.puff({
				{ 0, 3.35, 0, 1.75 },
				{ 0, 4.35, 0.15, 1.5 },
				{ 0.95, 5.15, 0.4, 0.78 },
				{ -0.95, 5.15, 0.4, 0.78 },
			}, { detail = 5, blend = 0.3, centre = { 0, 4, 0 }, colour = skin })
			frog:Split(function(x, y, z)
				return math.min(1 - (x / 1.35) ^ 2 - ((y - 3) / 1.15) ^ 2, z)
			end, pale)
			local small = Shape.new()
			for _, side in { -1, 1 } do
				frog:Add(Shape.ball(Vector3.new(1.5, 1.7, 2.3), 2):Paint(0x57CC68), side * 1.6, 2.85, -0.1)
				frog:Add(Shape.tube({
					{ side * 1.15, 3.6, 1.1 },
					{ side * 1.35, 2.9, 1.65 },
					{ side * 1.05, 2.3, 1.85 },
				}, 0.32, { sides = 6, smooth = 1, cap = "round", colour = skin }))
				for toe = -1, 1 do
					small:Add(
						Shape.ball(0.46, 1):Soft(180):Paint(0xFFB52E),
						side * 1.05 + toe * 0.33,
						2.32,
						2.15 - 0.1 * math.abs(toe)
					)
				end
			end
			-- Lips made for spitting.
			frog:Add(
				Shape.tube(
					Bits.ring(9, 0.42),
					0.23,
					{ closed = true, sides = 4, soft = 180, colour = 0xFF8FA3 }
				)
					:Turn(-34, 0, 0),
				0,
				4.2,
				1.72
			)
			-- A crown, a little too small.
			Bits.around(6, function(a)
				local c, d = math.cos(a) * 0.52, math.sin(a) * 0.52
				small:Add(
					open(Shape, { { 0.34, 0 }, { 0.3, 0.5 }, { 0, 1.05 } }, GOLD, 6, 0),
					c,
					5.6,
					0.1 + d
				)
				small:Add(Shape.ball(0.24, 1):Paint(RED):Soft(180), c * 1.06, 6.68, 0.1 + d * 1.06)
			end)
			local face = cel(make, small)
			for _, side in { -1, 1 } do
				Bits.on(
					frog,
					Bits.eye(Shape, 1.12, { look = { 0, 0.7 }, iris = 0xFFA52E }),
					side * 0.95,
					5.25,
					face
				)
				Bits.on(frog, Bits.disc(Shape, 0.6, 0.4, Bits.CHEEK, 14), side * 1.18, 4.1, face)
			end
			basin:Add(frog)
			meadow(Shape, face, {
				{ 4.6, 2.9, 1.1, PINK },
				{ -4.4, 3.2, 1 },
				{ -5.4, 1, 0.9, WHITE },
				{ 5.5, 0.4, 0.8 },
			})
			return toon(make, basin, face, { floor = 0.02 })
		end,
	},
	["toon/decor_water"] = function(make)
		local Shape = make.Shape
		local water =
			open(Shape, { { 4.1, 0.2 }, { 2.7, 0.22 }, { 1.3, 0.24 }, { 0, 0.26 } }, 0x63CDFF, 24, 0)
		water:Split(function(x, _, z)
			return math.sin(math.sqrt(x * x + z * z) * 3.4 + 0.6 * math.sin(math.atan2(z, x) * 3)) - 0.72
		end, 0xE6FAFF)
		for i, at in { { 2.9, 1.3 }, { -2.7, 1.9 }, { -2.9, -1.6 } } do
			local pad = open(Shape, { { 0.72, 0.24 }, { 0.7, 0.36 }, { 0, 0.32 } }, 0x3FBF62, 12, 0):Minor()
			if i < 3 then
				pad:Add(Bits.flower(Shape, 0.8, if i == 1 then 0xFFB3D4 else WHITE), 0.1, 0.32, 0)
			end
			water:Add(pad, at[1], 0, at[2])
		end
		return { make.Craft.piece(water, "SmoothPlastic", { transparency = 0.08 }) }
	end,

	-- A swing that hangs from a cloud. The cloud holds the ropes in its fists and hums.
	["toon/decor_swing"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local cloud = Shape.bunch({
				{ 0, 0.5, 0, 2.3 },
				{ 2.5, 0, 0.2, 1.75 },
				{ -2.5, 0, 0.2, 1.85 },
				{ 4.2, -0.4, 0, 1.15 },
				{ -4.2, -0.4, 0, 1.15 },
				{ 1.2, 1.75, -0.2, 1.5 },
				{ -1.1, 1.6, -0.3, 1.35 },
			}, { detail = 4, colour = 0xFFFDF5 })
			local small = Shape.new()
			for _, side in { -1, 1 } do
				-- Fists that hold a rope each.
				cloud:Add(Shape.ball(Vector3.new(1.3, 1.1, 1.2), 2):Paint(WHITE), side * 2.2, -1.55, 0.6)
				for finger = -1, 1 do
					small:Add(
						Shape.ball(Vector3.new(0.42, 0.62, 0.5), 1):Soft(180):Paint(0xFFF6E4),
						side * 2.2 + finger * 0.38,
						-1.6,
						1.16
					)
				end
			end
			-- A night cap that has slipped.
			local cap = Shape.tube(
				{ { 0.2, 2.6, 0 }, { 0.7, 3.8, 0 }, { 1.9, 4.2, 0.2 }, { 2.9, 3.3, 0.4 } },
				function(t)
					return 1.35 * (1 - t) + 0.16
				end,
				{ sides = 10, smooth = 1, cap = "round", colour = BLUE }
			)
			cap:Split(function(x, y)
				return math.sin((x * 0.8 + y) * 3.4) - 0.1
			end, 0xBFE6FF)
			small:Add(
				Shape.tube(
					Bits.ring(12, 1.35, true),
					0.34,
					{ closed = true, sides = 6, smooth = 0, colour = WHITE }
				)
					:Turn(0, 0, -14),
				0.2,
				2.65,
				0
			)
			small:Add(Shape.ball(0.85, 2):Soft(180):Paint(WHITE), 3, 3.05, 0.45)
			local face = cel(make, small, 0.12)
			face:Add(cel(make, cap, 0.2))
			Bits.on(cloud, Bits.face(Shape, 2.8, { mood = "sleep" }), 0, 0.45, face, 0.1)
			return toon(make, cloud, face, { shade = 0.17, level = -0.05 })
		end,
	},
	["toon/decor_swing_seat"] = function(make)
		-- Hangs from the origin: ropes with flowers wound round them, and a padded seat.
		local Shape = make.Shape
		local seat = Shape.sheet(4.2, 2.6, {
			cells = { 7, 2 },
			thick = 0.45,
			colour = RED,
			height = function(u)
				return 0.8 * (2 * u - 1) ^ 2
			end,
		}):Move(0, -8, 0)
		seat:Split(function(x)
			return math.sin(x * 4.5) - 0.2
		end, 0xFFE3E0)
		local ropes = Shape.new()
		for _, side in { -1, 1 } do
			for strand = 0, 1 do
				local line = {}
				for i = 0, 8 do
					local a = i * 1.9 + strand * math.pi
					line[i + 1] = {
						side * (2.2 - 0.045 * i) + math.cos(a) * 0.09,
						-i * 0.92,
						math.sin(a) * 0.09,
					}
				end
				ropes:Add(Shape.tube(line, 0.13, {
					sides = 3,
					smooth = 0,
					colour = if strand == 0 then 0xE8B56B else 0xB9803F,
				}))
			end
			for i = 1, 3 do
				ropes:Add(
					Bits.flower(Shape, 0.72, if i == 2 then WHITE else PINK):Turn(78, 0, side * 14 * i),
					side * (2.2 - 0.1 * i),
					-1.7 * i - 0.3,
					0.16
				)
				ropes:Add(
					Shape.slab(Shape.Outline.leaf(0.7, 0.34, 1), 0.08, { colour = GRASS })
						:Turn(0, 20, 60 * side),
					side * (2.45 - 0.1 * i),
					-1.7 * i,
					0.1
				)
			end
			seat:Add(Shape.ball(0.62, 3):Paint(GOLD), side * 1.8, -7.35, 0)
		end
		return toon(make, seat, cel(make, ropes, 0.14), { line = 0.12 })
	end,

	-- A present that is far too quiet.
	["toon/decor_box"] = star(function(make)
		local Shape = make.Shape
		local box = Shape.box(
			Vector3.new(4.6, 4, 4.6),
			{ round = 0.45, steps = 1, bulge = 0.2, cells = 2, colour = BLUE }
		)
			:Taper(1.08, 0.95)
			:Move(0, 2, 0)
		-- Stars on the paper, a ribbon round the middle.
		box:Split(function(x, _, z)
			return 0.42 - math.min(math.abs(x), math.abs(z))
		end, GOLD)
		local extra = Shape.new()
		for _, at in
			{
				{ 1.5, 3.05, 14 },
				{ -1.45, 0.8, -10 },
				{ 1.55, 0.85, 30 },
				{ -1.55, 3.1, 40 },
			}
		do
			Bits.on(
				box,
				Bits.badge(Shape, "star", 0.85, 0xBFE6FF, 0.06):Turn(0, 0, at[3]):Minor(),
				at[1],
				at[2],
				extra,
				0.02
			)
		end
		local face = Bits.on(
			box,
			Bits.face(Shape, 2.7, { look = { 0.7, 0.4 }, mood = "smirk", iris = 0x8A5BFF }),
			0,
			1.95,
			extra,
			0.1
		)
		meadow(Shape, face, { { 2.5, 2, 0.9 }, { -2.7, 1.7, 0.9, PINK } })
		return toon(make, box, face, { floor = 0.1 })
	end),
	["toon/decor_box_lid"] = star(function(make)
		-- Hinged at its back edge.
		local Shape = make.Shape
		local lid = Shape.box(Vector3.new(5.2, 0.95, 5.2), { round = 0.35, steps = 2, colour = RED })
			:Move(0, 0.45, 2.5)
		lid:Split(function(x, _, z)
			return 0.42 - math.min(math.abs(x), math.abs(z - 2.5))
		end, GOLD)
		lid:Add(Bits.bow(Shape, 3.9, GOLD), 0, 1.75, 2.5)
		return toon(make, lid, nil, { line = 0.13 })
	end),
	["toon/decor_box_duck"] = {
		landmark = true,
		make = function(make)
			-- On a spring; its foot at the origin.
			local Shape = make.Shape
			local coil = {}
			for i = 0, 30 do
				local a = i / 30 * 5 * 2 * math.pi
				coil[i + 1] = { math.cos(a) * 0.95, i / 30 * 4, math.sin(a) * 0.95 }
			end
			local spring =
				cel(make, Shape.tube(coil, 0.2, { sides = 4, smooth = 0, colour = 0xCBD5E8 }), 0.34)
			local duck = Shape.puff(
				{ { 0, 5.35, 0, 1.75 }, { 0, 6.15, 0.1, 1.45 } },
				{ detail = 4, blend = 0.6, colour = GOLD }
			)
			-- A bill that quacks.
			local bill = Shape.ball(Vector3.new(2, 0.62, 1.7), 3, 2.4):Paint(0xFF9F2E):Turn(-8, 0, 0)
			duck:Add(bill, 0, 5.45, 1.75)
			duck:Add(
				Shape.ball(Vector3.new(1.5, 0.45, 1.2), 2, 2.4):Paint(0xE07A1A):Turn(16, 0, 0),
				0,
				5,
				1.55
			)
			for i, x in { -0.32, 0, 0.32 } do
				duck:Add(Shape.tube({
					{ x * 0.4, 7.4, 0 },
					{ x, 8, -0.1 },
					{ x * 2.6, 8.3 + (if i == 2 then 0.3 else 0), 0.1 },
				}, function(t)
					return 0.2 - 0.1 * t
				end, { sides = 6, smooth = 1, cap = "round", colour = GOLD }))
			end
			for _, side in { -1, 1 } do
				duck:Add(
					Shape.ball(Vector3.new(0.7, 1.9, 1.5), 2):Paint(0xFFB52E):Turn(0, 0, side * 46),
					side * 2,
					5.35,
					0
				)
			end
			local face = spring
			for _, side in { -1, 1 } do
				Bits.on(
					duck,
					Bits.eye(Shape, 1.05, { look = { side * 0.8, side * 0.5 }, iris = 0x7A4A1E }),
					side * 0.66,
					6.45,
					face
				)
				Bits.on(duck, Bits.disc(Shape, 0.6, 0.4, 0xFF9A7A, 12), side * 1.32, 5.7, face)
				Bits.on(bill, Bits.disc(Shape, 0.14, 0.2, 0xB85A10, 8), side * 0.22, 0.2, face)
			end
			face:Add(cel(make, Bits.bow(Shape, 1.9, RED)), 0, 4.05, 1.35)
			return toon(make, duck, face)
		end,
	},

	-- A bowl that fills itself: berries come up from below for as long as somebody is hungry.
	["toon/decor_bowl"] = function(make)
		local Shape = make.Shape
		local bowl = open(Shape, {
			{ 2.5, 0 },
			{ 2.9, 0.2 },
			{ 3.55, 1.1 },
			{ 3.95, 2.15 },
			{ 3.85, 2.5 },
			{ 3.45, 2.3 },
			{ 3, 1.5 },
		}, 0xFF9F2E, 22)
		bowl:Split(function(_, y)
			return 0.2 - math.abs(y - 2.02)
		end, CREAM)
		-- Bones and hearts painted round it.
		local face = Bits.on(
			bowl,
			Bits.face(Shape, 2.1, { mood = "tongue", cheeks = 0xFF6F61, iris = 0x8A4A1E }),
			0,
			1.3,
			Shape.new()
		)
		for i, x in { -2.5, 2.5 } do
			Bits.on(
				bowl,
				Bits.badge(Shape, if i == 1 then "heart" else "star", 0.8, CREAM, 0.08):Minor(),
				x,
				1.2,
				face,
				0.02
			)
		end
		meadow(Shape, face, { { 2.6, 2, 0.8 }, { -2.8, 1.7, 0.9, WHITE }, { 3.6, -1, 0.8 } })
		return toon(make, bowl, face)
	end,
	["toon/decor_berries"] = star(function(make)
		-- The heap in the bowl, its middle at the origin.
		local Shape = make.Shape
		local heap, extra = Shape.new(), Shape.new()
		local list = { { 0, 1.05, 0, 1.75 } }
		Bits.around(5, function(a, i)
			table.insert(list, { math.cos(a) * 1.4, 0.65, math.sin(a) * 1.4, 1.5 + 0.1 * (i % 3) })
		end)
		Bits.around(6, function(a, i)
			table.insert(list, { math.cos(a) * 2.5, 0, math.sin(a) * 2.5, 1.35 + 0.1 * (i % 2) })
		end, 0.3)
		for i, b in list do
			heap:Add(
				Shape.ball(b[4], if i == 1 then 3 else 2)
					:Soft(180)
					:Paint(if i % 3 == 0 then 0x9A5BFF elseif i % 3 == 1 then RED else 0xFF7FA8),
				b[1],
				b[2],
				b[3]
			)
			-- A light on each, and on every third its little star of leaves.
			extra:Add(
				Bits.disc(Shape, b[4] * 0.24, b[4] * 0.17, WHITE, 8):Turn(-48, 18, 0),
				b[1] + b[4] * 0.12,
				b[2] + b[4] * 0.4,
				b[3] + b[4] * 0.33
			)
			if i % 3 == 1 then
				extra:Add(Bits.tuft(Shape, b[4] * 0.42, GREEN, 5, i), b[1], b[2] + b[4] * 0.42, b[3])
			end
		end
		return toon(make, heap, extra, { line = 0.1, unit = 2.4, floor = -0.1 })
	end),

	-- A cannon that shoots hats. They land on whoever stands around.
	["toon/decor_cannon"] = function(make)
		local Shape = make.Shape
		local cart = Shape.box(Vector3.new(2.5, 0.8, 4.9), { round = 0.25, steps = 1, colour = BARK })
			:Move(0, 1.5, -0.4)
		for _, side in { -1, 1 } do
			-- The cheeks of the cart rise around the barrel.
			cart:Add(
				Shape.slab({
					{ -2.6, 0 },
					{ 1.7, 0 },
					{ 1.7, 1.2 },
					{ 0.6, 1.9 },
					{ -0.7, 1.8 },
					{ -1.4, 0.9 },
					{ -2.6, 0.8 },
				}, 0.42, { round = 0.12, steps = 1, colour = 0xC98148 }):Turn(0, -90, 0),
				side * 1.22,
				1.3,
				0
			)
			local wheel = Shape.lathe({
				{ 1.25, 0.26 },
				{ 1.78, 0.28 },
				{ 1.86, 0 },
				{ 1.78, -0.28 },
				{ 1.25, -0.26 },
				{ 1.2, 0 },
				{ 1.25, 0.26 },
			}, { sides = 15, smooth = 0, colour = RED })
			for spoke = 0, 3 do
				wheel:Add(
					Shape.box(Vector3.new(2.5, 0.22, 0.32), { colour = 0xFFB52E }):Turn(0, spoke * 45, 0)
				)
			end
			wheel:Add(Shape.ball(Vector3.new(0.9, 0.75, 0.9), 1):Soft(180):Paint(GOLD))
			cart:Add(wheel:Turn(0, 0, -90), side * 1.85, 1.82, 0.4)
		end
		-- The next hats wait on the back of the cart.
		local extra = Shape.new()
		extra:Add(
			cel(
				make,
				open(
					Shape,
					{ { 1, 0 }, { 1, 0.1 }, { 0.62, 0.14, true }, { 0.66, 1 }, { 0, 1.02 } },
					0x4B4468,
					14,
					0
				)
			),
			0,
			1.92,
			-2.1
		)
		extra:Add(
			cel(make, open(Shape, { { 0.65, 0.2 }, { 0.65, 0.42 } }, RED, 14, 0)):Scale(1.02, 1, 1.02),
			0,
			1.92,
			-2.1
		)
		meadow(Shape, extra, { { 2.7, 1.8, 0.9, WHITE }, { -2.7, -1.3, 0.9 } })
		return toon(make, cart, extra, { line = 0.13 })
	end,
	["toon/decor_cannon_barrel"] = {
		landmark = true,
		make = function(make)
			-- Turns around the origin; looks along +z.
			local Shape = make.Shape
			local blue = 0x5B73D6
			local barrel = Bits.pot(Shape, {
				{ 0, -2.5 },
				{ 0.95, -2.3 },
				{ 1.7, -1.4 },
				{ 1.62, 0.4 },
				{ 1.36, 2.2 },
				{ 1.3, 3.2, true },
				{ 1.1, 3.3, true },
				{ 1.05, 2.4 },
				{ 0, 2.2 },
			}, blue, 18, { smooth = 1 })
			barrel:Split(function(_, y)
				return math.max(0.24 - math.abs(y - 0.9), 0.24 - math.abs(y + 1))
			end, GOLD)
			barrel:Split(function(x, y, z)
				return math.min(y - 2.25, 1.2 - math.sqrt(x * x + z * z))
			end, 0x2A1E4A)
			barrel:Turn(90, 0, 0)
			-- Lips.
			barrel:Add(
				Shape.tube(Bits.ring(14, 1.42), 0.42, { closed = true, smooth = 0, sides = 6, colour = RED }),
				0,
				0,
				3.2
			)
			-- The fuse, and its spark.
			barrel:Add(Shape.ball(0.8, 2):Paint(GOLD), 0, 0, -2.6)
			local small = Shape.tube(
				{ { 0, 1.5, -1.6 }, { 0.2, 2.2, -1.9 }, { -0.1, 2.6, -2.4 } },
				0.12,
				{ sides = 4, smooth = 1, colour = CREAM }
			)
			small:Add(Shape.ball(0.5, 1):Paint(0xFFE98A):Soft(180), -0.1, 2.7, -2.5)
			local face = cel(make, small)
			-- The muzzle is the mouth; the eyes stand above it like a frog's.
			for _, side in { -1, 1 } do
				barrel:Add(Shape.ball(1.75, 3):Paint(blue), side * 0.98, 1.95, 2.1)
				Bits.on(
					barrel,
					Bits.eye(Shape, 1.35, { look = { -side * 0.3, 0.2 }, iris = 0x35C6A0 }),
					side * 0.98,
					2.1,
					face,
					0.06,
					true
				)
			end
			-- Her tongue hangs out: she is always a little out of breath.
			face:Add(
				cel(make, Shape.ball(Vector3.new(1.1, 0.35, 1.5), 3):Paint(0xFF8FA3):Turn(30, 0, 0)),
				0,
				-1.05,
				3.3
			)
			return toon(make, barrel, face)
		end,
	},

	-- Arrows that spin, slow down, and point at somebody: today's star.
	["toon/decor_sign"] = star(function(make)
		local Shape = make.Shape
		local post = Shape.tube(
			{ { 0, 0, 0 }, { 0.25, 2.6, 0 }, { -0.1, 5.2, 0 }, { 0, 6.8, 0 } },
			function(t)
				return 0.66 - 0.2 * t + 0.25 * math.max(0, 0.15 - t) * 5
			end,
			{ sides = 9, smooth = 1, cap = "round", colour = BARK }
		)
		post:Split(function(x, y, z)
			return 0.1 - math.abs(math.sin(math.atan2(z, x) * 2 + 0.25 * math.sin(y * 2.2))) * 0.6
		end, 0x935627)
		-- A bird's house on top, somebody is at home.
		post:Add(Shape.ball(Vector3.new(1.5, 1.4, 1.5), 3, 2.6):Paint(0xBFE6FF), 0, 7.3, 0)
		post:Add(
			Bits.pot(Shape, { { 0, 1.15 }, { 0.5, 0.6 }, { 1.15, 0 }, { 0, 0.1 } }, RED, 14, { smooth = 0 }),
			0,
			7.75,
			0
		)
		local extra = Shape.new()
		extra:Add(Bits.disc(Shape, 0.78, 0.78, 0x2A1E4A, 12), 0, 7.25, 0.76)
		extra:Add(Bits.eye(Shape, 0.27, { lid = false }), -0.16, 7.28, 0.79)
		extra:Add(Bits.eye(Shape, 0.27, { lid = false }), 0.16, 7.28, 0.79)
		extra:Add(
			cel(make, open(Shape, { { 0.13, 0 }, { 0, 0.3 } }, GOLD, 5, 0)):Turn(90, 0, 0),
			0,
			7.08,
			0.78
		)
		for i = 1, 4 do
			local a = i / 4 * 2 * math.pi
			post:Add(
				Bits.pebble(Shape, 1.3 + 0.2 * (i % 2), if i % 2 == 0 then STONE else 0x97A3BA, i),
				math.cos(a) * 1.05,
				0,
				math.sin(a) * 1.05
			)
		end
		meadow(Shape, extra, { { 1.3, 1, 1, 0xFFB52E }, { -1.5, 0.8, 1 }, { 0.2, -1.6, 0.9, PINK } })
		return toon(make, post, extra, { floor = 0.05 })
	end),
	["toon/decor_sign_arrow"] = function(make)
		-- Points along +z, turns around the origin; it hangs in front of the post.
		local Shape = make.Shape
		local arrow = Shape.slab({
			{ -2.6, -0.85 },
			{ 0, -0.98 },
			{ 1.4, -0.92 },
			{ 1.4, -1.32 },
			{ 2.6, -0.85 },
			{ 3.6, 0 },
			{ 2.6, 0.85 },
			{ 1.4, 1.32 },
			{ 1.4, 0.92 },
			{ 0, 0.98 },
			{ -2.6, 0.85 },
			{ -2.1, 0 },
		}, 0.5, { round = 0.16, steps = 1, colour = GOLD }):Move(0, 0, 0.95)
		-- Grain of the wood, two nails.
		local face = Bits.face(Shape, 2, { mood = "wow", cheeks = false, iris = 0x35C6A0 })
			:Move(0.6, 0.1, 1.23)
		for _, at in { { -2, 0.5, 0.7 }, { -1.9, -0.45, 0.9 }, { 2.2, -0.6, 0.5 }, { 2.3, 0.5, 0.6 } } do
			face:Add(
				Bits.line(Shape, { { -at[3] / 2, 0 }, { 0, 0.07 }, { at[3] / 2, 0 } }, 0.08, 0xD99B1C),
				at[1],
				at[2],
				1.22
			)
		end
		for _, y in { -0.62, 0.62 } do
			face:Add(Bits.disc(Shape, 0.24, 0.24, 0x7C8AA8, 9), -0.75, y, 1.23)
		end
		local back =
			Bits.face(Shape, 1.9, { mood = "laugh", cheeks = false }):Turn(0, 180, 0):Move(1.7, 0.1, 0.67)
		local pieces = toon(make, arrow, face:Add(back), { shade = 0.15, line = 0.13 })
		pieces[1].shape:Turn(0, -90, 0)
		return pieces
	end,

	-- An apple tree with a cold.
	["toon/decor_tree"] = star(function(make)
		local Shape = make.Shape
		local tree = Shape.tube(
			{ { 0, 0, 0 }, { -0.25, 1.5, 0 }, { -0.2, 3.2, 0 }, { 0.2, 5, 0 } },
			function(t)
				return 1.62 - 0.55 * t + 3.2 * math.max(0, 0.24 - t)
			end,
			{ sides = 12, smooth = 1, colour = BARK }
		)
		-- Roots, a branch stump.
		for i = 1, 5 do
			local a = i / 5 * 2 * math.pi + 0.5
			tree:Add(Shape.tube({
				{ math.cos(a) * 1.3, 0.75, math.sin(a) * 1.3 },
				{ math.cos(a) * 2.3, 0.28, math.sin(a) * 2.3 },
				{ math.cos(a + 0.2) * 3.1, -0.05, math.sin(a + 0.2) * 3.1 },
			}, function(t)
				return 0.55 - 0.42 * t
			end, { sides = 5, smooth = 0, colour = BARK }))
		end
		local face = Bits.on(
			tree,
			Bits.face(Shape, 1.95, { mood = "wow", look = { 0, 0.7 }, iris = 0x55A83E, brows = true }),
			0,
			2.85,
			Shape.new(),
			0.1
		)
		-- The red nose of the cold, and a scarf.
		face:Add(cel(make, Shape.ball(Vector3.new(0.85, 0.72, 0.85), 3):Paint(RED)), 0, 2.72, 1.5)
		face:Add(Bits.disc(Shape, 0.24, 0.17, WHITE, 9):Turn(-20, -20, 0), -0.14, 2.92, 1.9)
		local scarf = Shape.tube(
			Bits.ring(12, 1.55, true, 1.42),
			0.36,
			{ closed = true, sides = 6, smooth = 0, colour = BLUE }
		)
		scarf:Add(
			Shape.box(Vector3.new(0.75, 1.5, 0.28), { round = 0.1, steps = 1, colour = BLUE }):Turn(-8, 0, 12),
			0.95,
			0.75,
			1.72
		)
		scarf:Split(function(x, y, z)
			return math.sin(math.atan2(z, x) * 9 + y * 2.5) - 0.25
		end, 0xE6F6FF)
		tree:Add(scarf)
		meadow(Shape, face, { { 2.3, 2, 1, WHITE }, { -2.5, 1.6, 1 }, { -1.2, -2.6, 0.9, PINK } })
		return toon(make, tree, face, { floor = 0.1 })
	end),
	["toon/decor_tree_crown"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local crown = Shape.bunch({
				{ 0, 0, 0, 3 },
				{ 2.5, -0.7, 0.5, 2.1 },
				{ -2.6, -0.5, 0.2, 2.2 },
				{ -0.5, 2, 0, 2.3 },
				{ 1.4, 1.2, 1, 1.8 },
			}, { detail = 5, colour = GREEN })
			local extra = Shape.new()
			-- Leaves drawn on the crown.
			for i, at in
				crown:Spots(6, 3, {
					apart = 1.2,
					where = function(_, _, _, _, ny)
						return ny > -0.5
					end,
				})
			do
				local leaf =
					Shape.Colour.of(if i % 3 == 0 then 0x4FBF45 elseif i % 3 == 1 then 0xA8F07A else 0x5FCB48)
				extra:Add(crown:Strip(at, { 0.5, -0.8, 0.2 }, 0.75, function(t)
					return 0.42 * math.sin(math.min(1, t * 0.94 + 0.04) * math.pi) ^ 0.8
				end, {
					cells = { 2, 4 },
					height = 0.05,
					lift = 0.03,
					colour = leaf,
					turn = (i % 5 - 2) * 0.35,
				}))
			end
			for _, at in
				{
					{ 2.4, -0.9, 2.3 },
					{ -2.3, -1.2, 2 },
					{ -0.6, 1.5, 2.5 },
					{ 0.3, -1.6, 2.8 },
					{ 3.4, 0.4, 0.8 },
				}
			do
				local apple = Shape.ball(Vector3.new(1.3, 1.15, 1.3), 2):Paint(RED)
				extra:Add(cel(make, apple, 0.3), at[1], at[2], at[3])
				extra:Add(
					Bits.disc(Shape, 0.34, 0.24, WHITE, 9):Turn(-30, -18, 0),
					at[1] - 0.18,
					at[2] + 0.34,
					at[3] + 0.55
				)
				extra:Add(Bits.tuft(Shape, 0.55, GREEN, 3, at[1]), at[1], at[2] + 0.5, at[3])
			end
			return toon(make, crown, extra, { shine = true })
		end,
	},
	["toon/decor_apple"] = function(make)
		local Shape = make.Shape
		local apple = Bits.pot(
			Shape,
			{ { 0, 0.08 }, { 0.38, 0 }, { 0.74, 0.55 }, { 0.6, 1.02 }, { 0.2, 1.1 }, { 0, 0.92 } },
			RED,
			14,
			{ smooth = 1 }
		)
		local extra = Shape.tube(
			{ { 0, 0.9, 0 }, { 0.05, 1.3, 0 }, { 0.16, 1.45, 0 } },
			0.07,
			{ sides = 4, smooth = 1, colour = BARK }
		):Minor()
		extra:Add(
			Shape.slab(Shape.Outline.leaf(0.75, 0.4, 3), 0.1, { colour = GREEN }):Turn(-50, 0, 0):Minor(),
			0.3,
			1.25,
			0
		)
		extra:Add(Bits.disc(Shape, 0.2, 0.28, WHITE, 9):Turn(-20, -20, 0), -0.26, 0.78, 0.6)
		return toon(make, apple, extra, { line = 0.09, unit = 1.2 })
	end,

	-- A hole. Two of them. Where one ends the other begins.
	["toon/decor_hole"] = star(function(make)
		local Shape = make.Shape
		local rim = Shape.tube(
			Bits.ring(18, function(a)
				return 2.6 + 0.12 * math.sin(a * 5 + 1)
			end, true, 0.34),
			0.52,
			{ closed = true, sides = 6, smooth = 0, colour = 0x6A4BE0 }
		)
		rim:Split(function(x, _, z)
			return math.sin(math.atan2(z, x) * 12) - 0.1
		end, 0xFFD23F)
		-- It goes down in rings, each darker.
		local hole = Shape.new()
		for i, ring in { { 5.1, 0x3A2A78 }, { 4, 0x2A1C5C }, { 2.9, 0x1B1142 }, { 1.7, 0x0D0824 } } do
			hole:Add(
				Bits.disc(Shape, ring[1], ring[1], ring[2], 20):Turn(-90, 0, 0),
				0.06 * i,
				0.05 + 0.02 * i,
				-0.09 * i
			)
		end
		-- Stars that fell in. The rim itself looks out for the next guest.
		for i, at in { { 1.5, 0.9 }, { -1.6, 0.6 }, { 0.9, -1.6 }, { -1, -1.4 }, { 0.2, 1.8 } } do
			hole:Add(
				Bits.disc(Shape, 0.16 + 0.07 * (i % 3), 0.16 + 0.07 * (i % 3), 0xBFB2FF, 6):Turn(-90, 0, 0),
				at[1],
				0.16,
				at[2]
			)
		end
		local eyes = Shape.new()
		local front = Shape.new()
		Bits.on(rim, Bits.mouth(Shape, 1.25, 0.5), 0, 0.5, front, 0.08)
		for _, side in { -1, 1 } do
			rim:Add(Shape.ball(1.35, 2):Paint(0x6A4BE0), side * 0.72, 1.15, 2.5)
			eyes:Add(
				Bits.eye(Shape, 1.2, { look = { -side * 0.2, 0.1 }, iris = 0x35C6A0, lid = false }),
				side * 0.72,
				1.2,
				3.14
			)
			Bits.on(rim, Bits.disc(Shape, 0.6, 0.36, Bits.CHEEK, 12), side * 1.25, 0.42, front, 0.08)
		end
		eyes:Add(front)
		local pieces = toon(make, rim, nil, { line = 0.1 })
		pieces[1].shape:Add(hole:Calm(1)):Add(eyes)
		return pieces
	end),

	-- The Meadow Express: a snail with a saddle, always on her round.
	["toon/decor_snail"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local skin = 0xFFD9A0
			local snail = Shape.tube({
				{ 0, 0.5, -4.8 },
				{ 0, 0.8, -3 },
				{ 0, 0.95, 0 },
				{ 0, 1.05, 2.2 },
				{ 0, 2.1, 3.7 },
				{ 0, 3.3, 4.2 },
			}, function(t)
				return 0.2 + 1.2 * math.sin(math.min(1, t * 1.3 + 0.03) * math.pi * 0.62) + 0.12 * t
			end, { sides = 10, smooth = 1, cap = "round", colour = skin })
			snail:Flat(0.05)
			-- Her skirt: a wavy hem that she walks on.
			snail:Add(
				Bits.pot(Shape, { { 0, 0.5 }, { 1, 0.42 }, { 1.25, 0.05 } }, 0xFFB98A, 22, {
					smooth = 0,
					open = true,
					wave = function(a)
						return 1.3 + 0.06 * math.sin(a * 11)
					end,
				}):Scale(1.05, 1, 3.1),
				0,
				0,
				-0.6
			)
			local shell = Shape.lathe({
				{ 0, 1.55 },
				{ 1.4, 1.35 },
				{ 2.55, 0.65 },
				{ 2.8, 0 },
				{ 2.55, -0.65 },
				{ 1.4, -1.35 },
				{ 0, -1.55 },
			}, { sides = 16, smooth = 1, colour = 0xFF6F9F })
			local extra = Shape.new()
			local swirls = Shape.new()
			for _, side in { -1, 1 } do
				local swirl = {}
				for i = 0, 18 do
					local a = i / 18 * 4 * math.pi
					local r = 0.2 + i / 18 * 2
					swirl[i + 1] = { math.cos(a) * r, side * (1.58 - 0.17 * r * r), math.sin(a) * r }
				end
				swirls:Add(
					Shape.tube(swirl, 0.22, { sides = 4, smooth = 0, cap = "round", colour = 0xFFE3EE })
				)
			end
			extra:Add(cel(make, swirls:Turn(0, 0, -90), 0.14), 0, 3.2, -1)
			snail:Add(shell:Turn(0, 0, -90), 0, 3.2, -1)
			-- The saddle with a back and a fringe.
			snail:Add(
				Shape.box(Vector3.new(2.3, 0.6, 2.5), { round = 0.2, steps = 1, colour = BLUE }),
				0,
				6.05,
				-1
			)
			snail:Add(
				Shape.box(Vector3.new(2.3, 1.7, 0.55), { round = 0.2, steps = 1, colour = BLUE }),
				0,
				6.85,
				-2.15
			)
			for i = -2, 2 do
				for _, side in { -1, 1 } do
					extra:Add(
						Shape.ball(0.34, 1):Paint(GOLD):Soft(180):Minor(),
						side * 1.18,
						5.75,
						-1 + i * 0.5
					)
				end
			end
			extra:Add(Bits.badge(Shape, "star", 0.95, GOLD, 0.16):Minor(), 0, 6.95, -1.84)
			for _, side in { -1, 1 } do
				snail:Add(
					Shape.tube(
						{ { side * 0.4, 3.6, 4.2 }, { side * 0.75, 4.6, 4.25 }, { side * 0.95, 5.5, 4.4 } },
						0.21,
						{ sides = 6, smooth = 1, colour = skin }
					)
				)
				snail:Add(Shape.ball(1.15, 3):Paint(skin), side * 0.95, 5.8, 4.35)
				extra:Add(
					Bits.eye(Shape, 1.05, { look = { -side * 0.3, -0.1 }, iris = 0x8A5BFF, lash = side }),
					side * 0.95,
					5.85,
					4.92
				)
				Bits.on(snail, Bits.disc(Shape, 0.62, 0.42, Bits.CHEEK, 14), side * 0.95, 3.4, extra)
			end
			Bits.on(snail, Bits.mouth(Shape, 0.95, 0.6), 0, 3.55, extra)
			-- A bell and a little cap: she is on duty.
			extra:Add(cel(make, Shape.ball(0.62, 2):Paint(GOLD)), 0, 2.35, 5.05)
			local cap =
				open(Shape, { { 0.95, 0 }, { 0.95, 0.35 }, { 1.12, 0.65 }, { 0, 0.85 } }, 0x3F7BE0, 14, 0)
			cap:Add(Shape.ball(Vector3.new(1.5, 0.14, 0.9), 2):Paint(0x2A3A78), 0, 0.05, 0.85)
			extra:Add(cel(make, cap), 0, 4.45, 4.05)
			return toon(make, snail, extra)
		end,
	},

	-- A gong of a sun: whoever hits it wakes the whole ranch up.
	["toon/decor_gong"] = star(function(make)
		local Shape = make.Shape
		local frame, extra = Shape.new(), Shape.new()
		for _, side in { -1, 1 } do
			frame:Add(
				Shape.tube(
					{ { side * 3.4, 0, 0 }, { side * 3.2, 3.6, 0 }, { side * 3.6, 7.6, 0 } },
					function(t)
						return 0.5 - 0.1 * math.sin(t * math.pi)
					end,
					{ sides = 7, smooth = 1, cap = "round", colour = RED }
				)
			)
			frame:Add(Bits.pebble(Shape, 2.4, STONE, 2 + side), side * 3.4, 0, 0)
			frame:Add(Bits.pebble(Shape, 1.3, 0x97A3BA, 1), side * 4.4, 0, 0.7)
			frame:Add(Shape.ball(1.2, 3):Paint(GOLD), side * 3.6, 7.95, 0)
			-- Bands of gold round the posts.
			for _, y in { 1.6, 5.6 } do
				extra:Add(
					cel(make, open(Shape, { { 0.56, -0.2 }, { 0.6, 0 }, { 0.56, 0.2 } }, GOLD, 12, 0)),
					side * (3.23 + 0.03 * y),
					y,
					0
				)
			end
		end
		-- The beam bends up at its ends like a roof.
		frame:Add(
			Shape.tube(
				{ { -5, 7.9, 0 }, { -3.4, 7.1, 0 }, { 0, 6.95, 0 }, { 3.4, 7.1, 0 }, { 5, 7.9, 0 } },
				function(t)
					return 0.52 - 0.3 * math.abs(2 * t - 1) ^ 4
				end,
				{ sides = 7, smooth = 1, cap = "round", colour = RED }
			)
		)
		meadow(
			Shape,
			extra,
			{ { 2.4, 0.9, 1, 0xFFB52E }, { -2.5, 0.8, 1 }, { -4.6, 1, 0.9, WHITE }, { 4.9, -0.4, 0.9 } }
		)
		return toon(make, frame, extra, { floor = 0.05 })
	end),
	["toon/decor_gong_sun"] = function(make)
		-- Hangs from the origin.
		local Shape = make.Shape
		local rays = {}
		for i = 0, 47 do
			local a = i / 48 * 2 * math.pi
			local r = 2.62 + 0.5 * math.cos(a * 12) * (if (i // 4) % 2 == 0 then 1 else 0.75)
			rays[i + 1] = { math.cos(a) * r, math.sin(a) * r }
		end
		local sun = Shape.slab(rays, 0.6, { round = 0.18, steps = 1, colour = 0xFF9F2E }):Move(0, -3, 0)
		sun:Add(
			Shape.lathe(
				{ { 0, 0.72 }, { 1.2, 0.62 }, { 2.05, 0.2 }, { 2.1, 0 } },
				{ sides = 24, smooth = 1, open = true, colour = GOLD }
			):Turn(90, 0, 0),
			0,
			-3,
			0.2
		)
		local ropes = Shape.new()
		for _, side in { -1, 1 } do
			ropes:Add(
				Shape.tube(
					{ { side * 1.3, 0, 0 }, { side * 1.1, -1.1, 0 } },
					0.13,
					{ sides = 5, colour = CREAM }
				)
			)
		end
		local face = cel(make, ropes)
		Bits.on(
			sun,
			Bits.face(Shape, 2.6, { mood = "laugh", open = true, iris = 0xE0702E, cheeks = 0xFF7A5A }),
			0,
			-2.9,
			face,
			0.08
		)
		return toon(make, sun, face)
	end,
}
