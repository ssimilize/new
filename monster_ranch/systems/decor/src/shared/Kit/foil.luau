-- Decor of Foil Fair: blown-up foil, lamps, a fairground that is always open. What each does: src/client/Acts/foil.luau.
local Bits = require(script.Parent.Parent.Bits)

local PINK, GOLD, SILVER, CYAN, GREEN, VIOLET = 0xFF4F9A, 0xFFC93C, 0xD9E2F2, 0x35D0FF, 0x39E39B, 0xA06BFF
local BULB = 0xFFE9A0

local function none()
	return 1
end

local function foil(make, shape, face, options)
	local o = options or {}
	local pieces = make.Craft.foil(shape, {
		unit = o.unit,
		seam = o.seam or none,
		wrinkles = o.wrinkles or 8,
		fine = o.fine or 0.42,
		gloss = o.gloss or 2,
		seed = o.seed,
	})
	if face then
		pieces[1].shape:Add(face)
	end
	if o.lamps then
		return make.Craft.pieces(
			pieces,
			{ make.Craft.piece(o.lamps, "Neon", { light = o.light, blink = o.blink }) }
		)
	end
	return pieces
end

local function balloon(Shape, outline, puff, colour, rings)
	return Shape.slab(outline, 0.1, { puff = puff, rings = rings or 3, colour = colour })
end

-- A sausage balloon from a to b.
local function sausage(Shape, a, b, r, colour)
	return Shape.tube({ a, b }, function(t)
		return r * (0.72 + 0.28 * math.sin(t * math.pi))
	end, { sides = 8, smooth = 2, cap = "round", colour = colour })
end

local function lamps(Shape, list, size, colour)
	local out = Shape.new()
	for _, at in list do
		out:Add(Shape.ball(size, 1):Paint(colour or BULB), at[1], at[2], at[3])
	end
	return out:Minor()
end

return {
	-- Nine tiles that light up under paws, and a ball of mirrors.
	["foil/decor_dance"] = function(make)
		local Shape = make.Shape
		local frame = Shape.box(Vector3.new(11.4, 0.6, 11.4), { round = 0.25, steps = 1, colour = VIOLET })
			:Move(0, 0.3, 0)
		frame:Add(
			Shape.tube(
				{ { -5, 0.4, -5 }, { -5, 8, -5 }, { -3.6, 10.6, -3.6 }, { -1.4, 11.2, -1.4 }, { 0, 11, 0 } },
				0.38,
				{ sides = 7, smooth = 2, cap = "round", colour = SILVER }
			)
		)
		local list = {}
		for i = -2, 2 do
			for _, side in { -1, 1 } do
				table.insert(list, { i * 2.6, 0.55, side * 5.55 })
				table.insert(list, { side * 5.55, 0.55, i * 2.6 })
			end
		end
		return foil(make, frame, nil, { lamps = lamps(Shape, list, 0.5), blink = 2 })
	end,
	["foil/decor_tile"] = function(make)
		return {
			make.Craft.piece(
				make.Shape.box(Vector3.new(3.3, 0.3, 3.3), { round = 0.12, steps = 1, colour = 0xFFFFFF }),
				"Neon"
			),
		}
	end,
	["foil/decor_mirrorball"] = function(make)
		-- Hangs from the origin.
		local Shape = make.Shape
		local ball = Shape.ball(2.6, 3):Paint(SILVER):Move(0, -2.2, 0)
		ball:Paint(function(x, y, z)
			local cell = (math.floor(x * 4) + math.floor(y * 4) * 3 + math.floor(z * 4) * 5) % 3
			return if cell == 0 then 0xFFFFFF elseif cell == 1 then 0xB9C9E8 else 0xE3C9F2
		end)
		ball:Add(Bits.post(Shape, { 0, 0, 0 }, { 0, -1, 0 }, 0.09, SILVER, 4))
		ball:Add(Bits.face(Shape, 1.3, { mood = "laugh", cheeks = false }), 0, -2.2, 1.36)
		return { make.Craft.piece(ball, "SmoothPlastic", { reflectance = 0.15 }) }
	end,

	-- A dog made of one long balloon. It comes along.
	["foil/decor_dog"] = function(make)
		local Shape = make.Shape
		local dog = Shape.new()
		dog:Add(sausage(Shape, { 0, 2.9, -1.6 }, { 0, 2.9, 1.2 }, 0.85, PINK))
		for _, side in { -1, 1 } do
			for _, z in { -1.7, 1.2 } do
				dog:Add(sausage(Shape, { side * 0.55, 2.5, z }, { side * 0.7, 0.55, z }, 0.62, PINK))
			end
			dog:Add(sausage(Shape, { side * 0.35, 5.6, 1.6 }, { side * 0.8, 7, 1 }, 0.5, PINK))
		end
		dog:Add(sausage(Shape, { 0, 3.3, 1.6 }, { 0, 4.8, 1.8 }, 0.6, PINK))
		dog:Add(sausage(Shape, { 0, 5.2, 1.7 }, { 0, 5, 3.8 }, 0.72, PINK))
		dog:Add(sausage(Shape, { 0, 3.3, -2.2 }, { 0, 4.8, -3 }, 0.42, PINK))
		dog:Add(Shape.ball(0.6, 1):Paint(PINK), 0, 5.2, -3.2)
		dog:Add(Shape.ball(0.6, 2):Paint(0x7A1F4F), 0, 5.1, 4.45)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(
				Bits.eye(Shape, 0.7, { look = { 0, 0 } }):Turn(-22, side * 34, 0),
				side * 0.5,
				5.75,
				2.75
			)
		end
		return foil(make, dog, face, { fine = 0.9, wrinkles = 0 })
	end,

	-- Pull the string: everything is a party.
	["foil/decor_popper"] = function(make)
		local Shape = make.Shape
		local popper = Shape.lathe(
			{ { 0, 0 }, { 0.9, 0.2 }, { 1.5, 2.4 }, { 2.7, 5.2 }, { 2.9, 5.4 }, { 2.5, 5.3 }, { 0, 4.6 } },
			{ sides = 16, smooth = 1, colour = PINK }
		)
		popper:Split(function(x, y, z)
			return math.sin(y * 1.9 + math.atan2(z, x) * 1)
		end, GOLD)
		popper:Turn(-20, 0, 0)
		local stand = Shape.new()
		for _, side in { -1, 1 } do
			stand:Add(sausage(Shape, { side * 0.8, 1.6, 0.5 }, { side * 2.4, 0.35, 1.2 }, 0.4, VIOLET))
		end
		stand:Add(sausage(Shape, { 0, 1.4, 0 }, { 0, 0.35, -2.4 }, 0.4, VIOLET))
		popper:Add(stand)
		local face = Bits.on(popper, Bits.face(Shape, 1.9, { mood = "wow" }), 0, 3.1, Shape.new(), 0.12)
		return foil(make, popper, face, { wrinkles = 6 })
	end,

	-- Hit the pillow; the heavier the hitter, the higher the star. A giant rings the bell off.
	["foil/decor_striker"] = function(make)
		local Shape = make.Shape
		local tower =
			Shape.box(Vector3.new(2.4, 13, 0.9), { round = 0.35, steps = 1, cells = 1, colour = CYAN })
				:Move(0, 7, -1.6)
		tower:Add(
			Shape.lathe(
				{ { 0, 1 }, { 1.7, 0.9 }, { 2.2, 0.4 }, { 2.3, 0 }, { 0, 0 } },
				{ sides = 14, smooth = 1, colour = PINK }
			),
			0,
			0,
			1.7
		)
		tower:Add(
			Shape.box(Vector3.new(4.4, 0.9, 2.4), { round = 0.35, steps = 1, colour = VIOLET }),
			0,
			0.45,
			-1.6
		)
		tower:Add(balloon(Shape, Shape.Outline.star(5, 1.9, 1), 0.7, GOLD), 0, 15.2, -1.6)
		local list = {}
		for i = 0, 8 do
			for _, side in { -1, 1 } do
				table.insert(list, { side * 1, 1.6 + i * 1.35, -1.1 })
			end
		end
		local face = Bits.face(Shape, 1.6, { mood = "grump" }):Move(0, 15.2, -0.95)
		-- The track.
		face:Add(Shape.box(Vector3.new(0.5, 11, 0.1), { round = 0 }):Paint(0x1F3F78), 0, 7.2, -1.12)
		return foil(make, tower, face, { unit = 8, lamps = lamps(Shape, list, 0.42), blink = 1 })
	end,
	["foil/decor_puck"] = function(make)
		local Shape = make.Shape
		local puck = balloon(Shape, Shape.Outline.heart(1.7, 14), 0.5, PINK)
		return foil(
			make,
			puck,
			Bits.face(Shape, 0.9, { mood = "wow", cheeks = false }):Move(0, 0.1, 0.56),
			{ wrinkles = 0, fine = 0.9, gloss = 1 }
		)
	end,
	["foil/decor_bell"] = function(make)
		-- Hangs from the origin.
		local Shape = make.Shape
		local bell = Shape.lathe(
			{ { 0, 0 }, { 0.6, -0.15 }, { 0.85, -0.9 }, { 1.4, -1.5 }, { 1.3, -1.65 }, { 0, -1.3 } },
			{ sides = 12, smooth = 1, colour = GOLD }
		)
		bell:Add(Shape.ball(0.5, 1):Paint(0xB97A14), 0, -1.6, 0)
		return foil(make, bell, nil, { wrinkles = 0, fine = 0.9, gloss = 1 })
	end,

	-- Get in, up it goes, look around, down it comes.
	["foil/decor_lift"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local envelope = Shape.lathe({
				{ 0, 14.6 },
				{ 2.6, 14 },
				{ 4.3, 11.8 },
				{ 4.1, 9.6 },
				{ 2.4, 7.2 },
				{ 1.4, 6.4 },
				{ 0, 6.6 },
			}, {
				sides = 24,
				smooth = 1,
				colour = PINK,
				wave = function(a)
					return 1 + 0.05 * math.abs(math.sin(a * 4))
				end,
			})
			envelope:Split(function(x, _, z)
				return math.sin(math.atan2(z, x) * 4)
			end, GOLD)
			local basket = Shape.lathe(
				{ { 0, 0 }, { 1.9, 0 }, { 2.3, 2.1 }, { 2.6, 2.4 }, { 2.2, 2.5 }, { 1.9, 0.5 }, { 0, 0.4 } },
				{ sides = 14, colour = 0xC98F4E }
			)
			envelope:Add(basket)
			Bits.around(4, function(a)
				envelope:Add(
					Bits.post(
						Shape,
						{ math.cos(a) * 2.2, 2.3, math.sin(a) * 2.2 },
						{ math.cos(a) * 1.9, 7, math.sin(a) * 1.9 },
						0.1,
						SILVER,
						4
					)
				)
			end, 0.78)
			local face = Bits.on(envelope, Bits.face(Shape, 3.3, { mood = "smile" }), 0, 11, Shape.new(), 0.2)
			return foil(make, envelope, face, { unit = 12, wrinkles = 10 })
		end,
	},

	-- A robot that says only nice things, and means them.
	["foil/decor_robot"] = function(make)
		local Shape = make.Shape
		local robot =
			Shape.box(Vector3.new(3.6, 3.4, 2.6), { round = 0.7, steps = 1, bulge = 0.2, colour = SILVER })
				:Move(0, 3, 0)
		robot:Add(
			Shape.box(Vector3.new(4, 2.8, 2.8), { round = 0.8, steps = 1, bulge = 0.2, colour = CYAN }),
			0,
			6.4,
			0
		)
		for _, side in { -1, 1 } do
			robot:Add(sausage(Shape, { side * 0.95, 1.6, 0 }, { side * 1, 0.45, 0.2 }, 0.65, VIOLET))
			robot:Add(
				Shape.tube(
					{ { side * 1.9, 3.8, 0 }, { side * 3, 3.2, 0.5 }, { side * 3.2, 4.4, 1.3 } },
					0.36,
					{ sides = 6, smooth = 1, cap = "round", colour = VIOLET }
				)
			)
			robot:Add(Shape.ball(1, 2):Paint(PINK), side * 3.2, 4.8, 1.5)
		end
		robot:Add(Bits.post(Shape, { 0, 7.7, 0 }, { 0, 9, 0 }, 0.13, SILVER, 5))
		local face = Bits.face(Shape, 2.4, { mood = "smile" }):Move(0, 6.4, 1.62)
		local glow =
			Shape.slab(Shape.Outline.heart(1.3, 14), 0.2, { round = 0.08, steps = 1, colour = 0xFF3F7F })
				:Move(0, 3.2, 1.45)
		glow:Add(Shape.ball(0.8, 1):Paint(0xFF3F7F), 0, 9.2, 0)
		return foil(make, robot, face, { wrinkles = 6, lamps = glow })
	end,

	-- Pop, pop, pop. The lid never fits.
	["foil/decor_popcorn"] = function(make)
		local Shape = make.Shape
		local cart = Shape.box(Vector3.new(4.6, 3, 3), { round = 0.4, steps = 1, colour = PINK })
			:Move(0, 2.7, 0)
		for _, side in { -1, 1 } do
			local wheel = Shape.lathe(
				{ { 0, 0.25 }, { 1.2, 0.22 }, { 1.45, 0 }, { 1.2, -0.22 }, { 0, -0.25 } },
				{ sides = 12, colour = GOLD }
			):Turn(0, 0, 90)
			cart:Add(wheel, side * 2.5, 1.4, 0)
			cart:Add(Bits.post(Shape, { side * 2, 4, -1.2 }, { side * 2, 8.4, -1.2 }, 0.16, GOLD, 5))
			cart:Add(Bits.post(Shape, { side * 2, 4, 1.2 }, { side * 2, 8.4, 1.2 }, 0.16, GOLD, 5))
		end
		local roof = Shape.lathe(
			{ { 0, 1.7 }, { 1.4, 1.2 }, { 3.6, 0 }, { 3.5, -0.3 }, { 0, 0 } },
			{ sides = 16, colour = PINK }
		):Scale(1, 1, 0.72)
		roof:Split(function(x, _, z)
			return math.sin(math.atan2(z, x) * 8)
		end, 0xFFFFFF)
		cart:Add(roof, 0, 8.4, 0)
		local heap = Shape.new()
		for i = 0, 15 do
			local a, r = i * 2.4, 0.42 * math.sqrt(i)
			heap:Add(
				Shape.ball(0.95 - 0.02 * i, 1):Paint(if i % 3 == 0 then 0xFFE9A0 else 0xFFFBEA),
				math.cos(a) * r,
				5.5 - r * 0.5,
				math.sin(a) * r * 0.65
			)
		end
		local face = Bits.face(Shape, 2.2, { mood = "tongue" }):Move(0, 2.8, 1.56)
		return foil(make, cart, face:Add(heap:Minor()), { wrinkles = 4, fine = 0.6 })
	end,
	["foil/decor_corn"] = function(make)
		local Shape = make.Shape
		local corn = Shape.new()
		for i, at in { { 0, 0, 0 }, { 0.3, 0.1, 0.1 }, { -0.25, 0.15, 0.1 }, { 0.05, 0.3, -0.1 } } do
			corn:Add(Shape.ball(0.5, 1):Paint(if i == 1 then 0xFFD98A else 0xFFFBEA), at[1], at[2], at[3])
		end
		return { make.Craft.piece(corn, "SmoothPlastic") }
	end,

	-- It shows you as you are after three cakes.
	["foil/decor_mirror"] = function(make)
		local Shape = make.Shape
		local frame = Shape.tube({
			{ 0, 0.8, 0 },
			{ 2.2, 1.4, 0 },
			{ 1.5, 4, 0 },
			{ 2.5, 6.8, 0 },
			{ 0, 8.6, 0 },
			{ -2.5, 6.8, 0 },
			{ -1.5, 4, 0 },
			{ -2.2, 1.4, 0 },
		}, 0.55, { closed = true, sides = 7, smooth = 2, colour = GOLD })
		for _, side in { -1, 1 } do
			frame:Add(sausage(Shape, { side * 1.2, 0.8, 0 }, { side * 1.9, 0.4, 1.4 }, 0.42, PINK))
			frame:Add(sausage(Shape, { side * 1.2, 0.8, 0 }, { side * 1.9, 0.4, -1.4 }, 0.42, PINK))
		end
		frame:Add(balloon(Shape, Shape.Outline.heart(1.8, 14), 0.5, PINK), 0, 9.4, 0)
		local face = Bits.face(Shape, 0.95, { mood = "laugh", cheeks = false }):Move(0, 9.5, 0.55)
		local glass = Shape.slab(
			Shape.Outline.smooth({
				{ 0, -3.7 },
				{ 2, -3.1 },
				{ 1.4, -0.4 },
				{ 2.3, 2.3 },
				{ 0, 3.9 },
				{ -2.3, 2.3 },
				{ -1.4, -0.4 },
				{ -2, -3.1 },
			}, 2),
			0.2,
			{ colour = 0xDDF3FF }
		):Move(0, 4.6, 0)
		local pieces = foil(make, frame, face, { wrinkles = 4 })
		return make.Craft.pieces(pieces, { make.Craft.piece(glass, "SmoothPlastic", { reflectance = 0.55 }) })
	end,

	-- Six gondolas, one of them always gets a better view.
	["foil/decor_ferris"] = function(make)
		local Shape = make.Shape
		local stand = Shape.new()
		for _, z in { -1.7, 1.7 } do
			for _, side in { -1, 1 } do
				stand:Add(sausage(Shape, { 0, 8, z }, { side * 3.6, 0.5, z * 1.25 }, 0.45, VIOLET))
			end
		end
		stand:Add(Shape.box(Vector3.new(9, 0.7, 5), { round = 0.3, steps = 1, colour = PINK }), 0, 0.35, 0)
		return foil(make, stand, nil, { wrinkles = 2 })
	end,
	["foil/decor_ferris_wheel"] = {
		landmark = true,
		make = function(make)
			-- Turns around z at the origin.
			local Shape = make.Shape
			local wheel = Shape.new()
			for _, z in { -1, 1 } do
				wheel:Add(
					Shape.tube(Bits.ring(18, 5.4), 0.26, { closed = true, sides = 5, colour = GOLD }),
					0,
					0,
					z
				)
			end
			local list = {}
			Bits.around(6, function(a)
				local x, y = math.cos(a), math.sin(a)
				for _, z in { -1, 1 } do
					wheel:Add(Bits.post(Shape, { 0, 0, z }, { x * 5.4, y * 5.4, z }, 0.17, SILVER, 5))
				end
				wheel:Add(
					Bits.post(Shape, { x * 5.4, y * 5.4, -1 }, { x * 5.4, y * 5.4, 1 }, 0.14, SILVER, 4)
				)
				for k = 1, 2 do
					local b = a + k * 0.35
					table.insert(list, { math.cos(b) * 5.4, math.sin(b) * 5.4, 1.3 })
				end
			end)
			wheel:Add(balloon(Shape, Shape.Outline.star(6, 1.9, 1.2), 0.7, PINK), 0, 0, 1.5)
			wheel:Add(Bits.post(Shape, { 0, 0, -2 }, { 0, 0, 2 }, 0.4, VIOLET, 7))
			local face = Bits.face(Shape, 1.7, { mood = "smile" }):Move(0, 0, 2.2)
			return foil(
				make,
				wheel,
				face,
				{ unit = 9, wrinkles = 0, lamps = lamps(Shape, list, 0.5), blink = 3 }
			)
		end,
	},
	["foil/decor_gondola"] = function(make)
		-- Hangs from the origin.
		local Shape = make.Shape
		local car = Shape.lathe(
			{ { 0, -2.6 }, { 1, -2.5 }, { 1.25, -1.5 }, { 1.1, -1.4 }, { 0.8, -2.2 }, { 0, -2.3 } },
			{ sides = 12, smooth = 1, colour = 0xFFFFFF }
		)
		car:Add(
			Shape.lathe(
				{ { 0, 0.3 }, { 1.4, -0.25 }, { 1.3, -0.4 }, { 0, -0.1 } },
				{ sides = 10, colour = 0xFFFFFF }
			)
		)
		for _, side in { -1, 1 } do
			car:Add(Bits.post(Shape, { side * 1, -1.6, 0 }, { side * 1, -0.2, 0 }, 0.09, SILVER, 4))
		end
		return foil(make, car, nil, { wrinkles = 0, fine = 0.9, gloss = 1 })
	end,

	-- Rockets in a crate. One of them is shy.
	["foil/decor_rockets"] = function(make)
		local Shape = make.Shape
		local crate = Shape.box(Vector3.new(6.6, 2.2, 3), { round = 0.35, steps = 1, colour = VIOLET })
			:Move(0, 1.1, 0)
		crate:Add(balloon(Shape, Shape.Outline.star(5, 1, 0.5), 0.35, GOLD, 2), 2.4, 1.2, 1.5)
		local face = Bits.face(Shape, 1.9, { mood = "laugh" }):Move(-0.4, 1.2, 1.56)
		return foil(make, crate, face, { wrinkles = 6 })
	end,
	["foil/decor_rocket"] = function(make)
		-- Stands on the origin.
		local Shape = make.Shape
		local rocket = Shape.lathe(
			{ { 0, 0.5 }, { 0.6, 0.4 }, { 0.7, 2.4 }, { 0.95, 2.5 }, { 0.5, 3.6 }, { 0, 4.3 } },
			{ sides = 10, smooth = 1, colour = 0xFFFFFF }
		)
		rocket:Add(Bits.post(Shape, { 0, -1, -0.5 }, { 0, 2, -0.6 }, 0.1, 0xC98F4E, 4))
		local face = Bits.face(Shape, 0.85, { mood = "wow", cheeks = false }):Move(0, 1.6, 0.7)
		return foil(make, rocket, face, { wrinkles = 0, fine = 0.9, gloss = 1 })
	end,

	-- A river that goes round, and ducks that do not mind.
	["foil/decor_river"] = function(make)
		local Shape = make.Shape
		local pool = Shape.tube(
			Bits.ring(18, 5.2, true),
			0.75,
			{ closed = true, sides = 7, smooth = 1, colour = CYAN }
		)
			:Move(0, 0.75, 0)
		pool:Split(function(x, _, z)
			return math.sin(math.atan2(z, x) * 7)
		end, 0xFFFFFF)
		-- An island with a palm balloon.
		pool:Add(
			Shape.lathe(
				{ { 0, 1.7 }, { 1.2, 1.5 }, { 2, 0.6 }, { 2.1, 0 }, { 0, 0 } },
				{ sides = 12, smooth = 1, colour = GOLD }
			)
		)
		pool:Add(sausage(Shape, { 0, 1.4, 0 }, { 0.5, 4.8, 0 }, 0.42, 0xE09A5A))
		Bits.around(5, function(a)
			pool:Add(
				sausage(
					Shape,
					{ 0.5, 5, 0 },
					{ 0.5 + math.cos(a) * 2.2, 4.6, math.sin(a) * 2.2 },
					0.42,
					GREEN
				)
			)
		end)
		local face = Bits.on(pool, Bits.face(Shape, 1.2, { mood = "smile" }), 0, 1, Shape.new())
		local water = Shape.lathe(
			{ { 0, 0.72 }, { 4.7, 0.72 }, { 4.7, 0.5 } },
			{ sides = 18, colour = 0x4FC8FF }
		)
		water:Split(function(x, _, z)
			return math.sin(math.sqrt(x * x + z * z) * 4 + math.sin(math.atan2(z, x) * 4)) - 0.7
		end, 0xE6FAFF)
		return make.Craft.pieces(
			foil(make, pool, face, { wrinkles = 4 }),
			{ make.Craft.piece(water, "SmoothPlastic", { transparency = 0.1 }) }
		)
	end,
	["foil/decor_duck"] = function(make)
		-- Swims with y = 0 at the water.
		local Shape = make.Shape
		local duck = Shape.ball(Vector3.new(1.7, 1.2, 2.1), 2):Paint(GOLD):Move(0, 0.3, 0)
		duck:Add(Shape.ball(1.3, 2):Paint(GOLD), 0, 1.4, 0.5)
		duck:Add(Shape.ball(Vector3.new(0.75, 0.28, 0.7), 1):Paint(0xFF8A2B), 0, 1.3, 1.2)
		duck:Add(Shape.ball(Vector3.new(0.5, 0.6, 0.8), 1):Paint(GOLD):Turn(30, 0, 0), 0, 0.75, -1.05)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Bits.eye(Shape, 0.4, {}):Turn(0, side * 24, 0), side * 0.3, 1.65, 1.08)
		end
		return foil(make, duck, face, { wrinkles = 0, fine = 0.9, gloss = 1 })
	end,

	-- A robot with eight things to hit.
	["foil/decor_drummer"] = function(make)
		local Shape = make.Shape
		local kit = Shape.lathe(
			{ { 0, 1.1 }, { 1.7, 1.1 }, { 1.8, 0.9 }, { 1.8, -0.9 }, { 1.7, -1.1 }, { 0, -1.1 } },
			{ sides = 14, colour = PINK }
		)
			:Turn(90, 0, 0)
			:Move(0, 1.8, 1.6)
		for _, side in { -1, 1 } do
			kit:Add(
				Shape.lathe(
					{ { 0, 0.5 }, { 1.1, 0.5 }, { 1.15, 0.4 }, { 1.1, -0.5 }, { 0, -0.5 } },
					{ sides = 12, colour = CYAN }
				):Turn(18, 0, 0),
				side * 1.5,
				4,
				1.4
			)
			kit:Add(Bits.post(Shape, { side * 3, 0, 1 }, { side * 3, 5.2, 1 }, 0.1, SILVER, 4))
			kit:Add(
				Shape.lathe(
					{ { 0, 0.25 }, { 0.4, 0.2 }, { 1.5, 0 }, { 0, -0.05 } },
					{ sides = 14, colour = GOLD }
				)
					:Turn(12, 0, side * -10),
				side * 3,
				5.2,
				1
			)
		end
		kit:Add(
			Shape.box(Vector3.new(2.6, 2.6, 1.9), { round = 0.5, steps = 1, colour = SILVER }),
			0,
			4.2,
			-1.6
		)
		kit:Add(sausage(Shape, { 0, 2.9, -1.6 }, { 0, 0.6, -1.6 }, 0.6, VIOLET))
		kit:Add(
			Shape.lathe({ { 0, 0.6 }, { 1.6, 0.4 }, { 1.8, 0 }, { 0, 0 } }, { sides = 12, colour = VIOLET }),
			0,
			0,
			-1.6
		)
		local face =
			Shape.slab(Shape.Outline.star(5, 1.2, 0.55), 0.1, { colour = GOLD }):Minor():Move(0, 1.8, 2.78)
		return foil(make, kit, face, { wrinkles = 0, fine = 0.7 })
	end,
	["foil/decor_drummer_head"] = function(make)
		local Shape = make.Shape
		local head =
			Shape.box(Vector3.new(3, 2.2, 2.2), { round = 0.6, steps = 2, bulge = 0.15, colour = CYAN })
				:Move(0, 1.2, 0)
		-- A quiff of foil.
		for i = -1, 1 do
			head:Add(sausage(Shape, { i * 0.6, 2.2, 0 }, { i * 0.9 + 0.3, 3.2, 0.7 }, 0.4, PINK))
		end
		return foil(
			make,
			head,
			Bits.face(Shape, 1.9, { mood = "laugh" }):Move(0, 1.25, 1.26),
			{ wrinkles = 0, gloss = 1 }
		)
	end,
	["foil/decor_drummer_arm"] = function(make)
		-- From the shoulder at the origin along +z, with its stick.
		local Shape = make.Shape
		local arm = Shape.tube(
			{ { 0, 0, 0 }, { 0, -0.6, 1 }, { 0, -0.2, 1.9 } },
			0.32,
			{ sides = 6, smooth = 1, cap = "round", colour = VIOLET }
		)
		arm:Add(Bits.post(Shape, { 0, -0.2, 1.7 }, { 0, 0.3, 3.6 }, 0.09, 0xFFF3DC, 5))
		arm:Add(Shape.ball(0.34, 1):Paint(0xFFF3DC), 0, 0.3, 3.6)
		return foil(make, arm, nil, { wrinkles = 0, fine = 0.9, gloss = 0 })
	end,
}
