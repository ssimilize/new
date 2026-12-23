-- Decor of Fluff Peaks: fur, snow, wool, breath in the air. What each does: src/client/Acts/fluff.luau.
local Bits = require(script.Parent.Parent.Bits)

local SNOW, ICE, SKY, LILAC, ROSE, DUSK = 0xF7FBFF, 0xBFE6FF, 0x86C5F4, 0xC7B4F2, 0xFFB3CC, 0x5B6FA8
local WOOD, RED = 0x9A6B4F, 0xF0566A

local function fluff(make, shape, face, options)
	local o = options or {}
	local pieces = make.Craft.fluff(shape, {
		unit = o.unit,
		seed = o.seed,
		locks = 3 * (o.locks or 46),
		length = o.length,
		width = o.width,
		puffs = o.puffs,
		comb = o.comb,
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

-- What has no fur: ice, wood, wool, pottery.
local function smooth(make, shape, face, options)
	shape:Shade()
	if face then
		shape:Add(face)
	end
	return { make.Craft.piece(shape, "SmoothPlastic", options) }
end

local function mug(Shape, colour)
	return Bits.pot(Shape, { { 0, 0 }, { 0.8, 0 }, { 0.9, 1.4 }, { 0.75, 1.4 }, { 0, 1 } }, colour, 9)
end

local function free(x0, y0, r)
	-- No fur where the face is.
	return function(x, y, z)
		return not (z > 0 and (x - x0) ^ 2 + (y - y0) ^ 2 < r * r)
	end
end

return {
	-- A snow globe, and inside it: this ranch, with this snow globe, and inside it ...
	["fluff/decor_globe"] = function(make)
		local Shape = make.Shape
		local foot = Shape.lathe(
			{ { 0, 0 }, { 3.6, 0 }, { 3.8, 0.6 }, { 3, 1.5 }, { 3.1, 1.9 }, { 0, 2 } },
			{ sides = 16, smooth = 1, colour = WOOD }
		)
		foot:Add(
			Shape.lathe({ { 0, 0.9 }, { 1.8, 0.6 }, { 2.9, 0 } }, { sides = 14, smooth = 1, colour = SNOW }),
			0,
			1.95,
			0
		)
		-- The ranch: seesaw, hill, fence, and a globe.
		local home =
			Shape.box(Vector3.new(2.6, 0.2, 0.5), { colour = 0xE8A33D }):Turn(0, 20, 14):Move(-0.4, 0.8, 0.8)
		home:Add(Shape.lathe({ { 0, 0.6 }, { 0.45, 0 } }, { sides = 6, colour = RED }), -0.4, 0.1, 0.8)
		home:Add(Shape.ball(Vector3.new(2, 1.5, 1.6), 1):Paint(0x7FCF7A), 1, 0.2, -0.7)
		home:Add(
			Bits.pot(Shape, { { 0, 0 }, { 0.42, 0 }, { 0.3, 0.3 }, { 0.45, 0.8 }, { 0, 1.1 } }, 0x6FB8F0, 8),
			1.4,
			0.1,
			0.8
		)
		for i = -2, 2 do
			home:Add(Shape.box(Vector3.new(0.16, 0.7, 0.1), { colour = WOOD }), i * 0.55 - 0.4, 0.5, -1.5)
		end
		foot:Add(home:Scale(1.35), 0, 2.75, 0)
		local face = Bits.on(foot, Bits.face(Shape, 1.6, { mood = "smile" }), 0, 0.85, Shape.new(), 0.1)
		foot:Shade()
		foot:Add(face)
		local glass = Shape.ball(6.6, 3):Paint(0xF2FAFF):Move(0, 4.7, 0)
		return make.Craft.pieces(
			{ make.Craft.piece(foot, "SmoothPlastic") },
			{ make.Craft.piece(glass, "SmoothPlastic", { transparency = 0.8, reflectance = 0.06 }) }
		)
	end,

	-- A cloud that somebody has caught in a basket. Jump in: gone. Then: out again.
	["fluff/decor_pit"] = function(make)
		local Shape = make.Shape
		local tub = Shape.lathe(
			{ { 4.6, 0 }, { 5.2, 0.4 }, { 5.3, 1.9 }, { 4.8, 2.1 }, { 4.5, 1.6 }, { 4.3, 0.4 }, { 0, 0.3 } },
			{ sides = 18, colour = 0xD9A97A }
		)
		tub:Split(function(x, y, z)
			return math.sin(math.atan2(z, x) * 14 + math.floor(y * 1.6) * math.pi)
		end, 0xC08F60)
		local face = Bits.on(tub, Bits.face(Shape, 1.9, { mood = "laugh" }), 0, 1.1, Shape.new(), 0.12)
		return smooth(make, tub, face)
	end,
	["fluff/decor_pit_cloud"] = function(make)
		local Shape = make.Shape
		local list = { { 0, 0.3, 0, 2.6 } }
		Bits.around(6, function(a, i)
			table.insert(list, { math.cos(a) * 2.9, 0.1 + 0.25 * (i % 2), math.sin(a) * 2.9, 1.8 })
		end)
		local cloud = Shape.bunch(list, { detail = 3, colour = SNOW }):Flat(-1)
		return fluff(make, cloud, nil, { unit = 8, locks = 40, seed = 2 })
	end,

	-- A walrus with a hair dryer for a nose. Pets come out twice their size.
	["fluff/decor_dryer"] = function(make)
		local Shape = make.Shape
		local walrus = Shape.bunch(
			{ { 0, 2.4, -0.6, 2.7 }, { 0, 4.6, 0, 2 }, { 0, 1, -2.8, 1.4 } },
			{ detail = 3, colour = DUSK }
		)
		walrus:Flat(0)
		for _, side in { -1, 1 } do
			walrus:Add(
				Shape.ball(Vector3.new(2.4, 0.7, 1.4), 2):Paint(DUSK):Turn(0, side * -30, side * -12),
				side * 2.8,
				0.7,
				0.6
			)
		end
		local solid = Shape.new()
		for _, side in { -1, 1 } do
			solid:Add(Shape.ball(Vector3.new(1.3, 1.1, 1), 2):Paint(0xD9E2F5), side * 0.62, 4, 1.7)
			solid:Add(
				Shape.lathe(
					{ { 0, 0 }, { 0.3, 0 }, { 0.22, -1.1 }, { 0, -1.7 } },
					{ sides = 6, smooth = 1, colour = 0xFFF8E6 }
				),
				side * 0.6,
				3.6,
				1.9
			)
			solid:Add(Bits.eye(Shape, 0.8, { look = { -side * 0.3, 0 } }), side * 0.75, 5.3, 1.75)
		end
		-- The dryer.
		solid:Add(
			Shape.lathe(
				{ { 0.75, 2.1 }, { 0.95, 2.1 }, { 0.8, 1 }, { 0.6, 0 }, { 0, 0 } },
				{ sides = 10, colour = RED }
			)
				:Turn(80, 0, 0),
			0,
			4.35,
			1.9
		)
		solid:Add(
			Shape.lathe({ { 0, 0.4 }, { 0.65, 0.3 }, { 0.65, 0 } }, { sides = 8, colour = 0xFFFFFF }),
			0,
			6.5,
			0
		)
		return fluff(make, walrus, solid, { unit = 6, locks = 34, length = 0.16, where = free(0, 4.6, 1.9) })
	end,

	-- A yeti who has been waiting for somebody to throw snowballs at.
	["fluff/decor_yeti"] = function(make)
		local Shape = make.Shape
		local yeti = Shape.bunch({ { 0, 3, 0, 2.9 }, { 0, 5.9, 0.2, 2.2 } }, { detail = 3, colour = SNOW })
		for _, side in { -1, 1 } do
			yeti:Add(Shape.ball(Vector3.new(1.9, 1.3, 2.6), 2):Paint(SKY), side * 1.4, 0.6, 1)
		end
		local solid = Shape.ball(Vector3.new(3, 2.3, 1.2), 2):Paint(SKY):Move(0, 5.8, 1.85)
		solid:Add(Bits.face(Shape, 2, { mood = "laugh" }), 0, 5.9, 2.5)
		for _, side in { -1, 1 } do
			solid:Add(
				Shape.lathe(
					{ { 0, 1.4 }, { 0.35, 0.6 }, { 0.5, 0 } },
					{ sides = 7, smooth = 1, colour = 0xE9D8B4 }
				)
					:Turn(0, 0, -side * 42),
				side * 1.6,
				7.3,
				0.2
			)
		end
		-- His heap of snowballs.
		for i, at in { { 3.6, 0.6, 1.6 }, { 4.7, 0.6, 1.2 }, { 4.2, 0.6, 2.4 }, { 4.15, 1.45, 1.75 } } do
			solid:Add(Shape.ball(1.2 + 0.05 * i, 1):Paint(0xFFFFFF), at[1], at[2], at[3])
		end
		return fluff(make, yeti, solid, { unit = 7, locks = 44, where = free(0, 5.9, 2) })
	end,
	["fluff/decor_yeti_arm"] = function(make)
		-- From the shoulder at the origin along +z.
		local Shape = make.Shape
		local arm = Shape.tube(
			{ { 0, 0, 0 }, { 0, -0.6, 1.4 }, { 0, -0.2, 3 } },
			0.8,
			{ sides = 8, smooth = 1, cap = "round", colour = SNOW }
		)
		local hand = Shape.ball(Vector3.new(1.3, 1, 1.3), 2):Paint(SKY):Move(0, -0.1, 3.5)
		return fluff(make, arm, hand, { locks = 14 })
	end,
	["fluff/decor_snowball"] = function(make)
		return smooth(make, make.Shape.ball(1.2, 2):Paint(0xFFFFFF))
	end,

	-- A hot spring of cocoa. The marshmallows are the good seats.
	["fluff/decor_cocoa"] = function(make)
		local Shape = make.Shape
		local cup = Shape.lathe(
			{ { 0, 0 }, { 3.8, 0 }, { 4.7, 1.1 }, { 5, 2.8 }, { 4.7, 3 }, { 4.4, 2.4 }, { 0, 2.2 } },
			{ sides = 20, smooth = 1, colour = RED }
		)
		cup:Split(function(x, y, z)
			return 0.3 - math.abs(y - 1.6 - 0.35 * math.sin(math.atan2(z, x) * 8))
		end, 0xFFFFFF)
		cup:Add(
			Shape.tube(
				{ { 4.6, 2.5, 0 }, { 6.4, 2.4, 0 }, { 6.3, 0.9, 0 }, { 4.4, 0.8, 0 } },
				0.42,
				{ sides = 7, smooth = 2, colour = RED }
			)
		)
		cup:Add(Shape.lathe({ { 0, 2.62 }, { 4.5, 2.58 }, { 4.5, 2.3 } }, { sides = 16, colour = 0x8A5236 }))
		local face = Bits.on(cup, Bits.face(Shape, 2.3, { mood = "sleep" }), 0, 1.35, Shape.new(), 0.14)
		return smooth(make, cup, face)
	end,
	["fluff/decor_mallow"] = function(make)
		-- Swims with y = 0 at the cocoa.
		local Shape = make.Shape
		local mallow = Shape.lathe(
			{ { 0, 0.75 }, { 0.8, 0.7 }, { 1, 0.45 }, { 1, -0.4 }, { 0.8, -0.6 }, { 0, -0.6 } },
			{ sides = 12, smooth = 1, colour = 0xFFFFFF }
		)
		return smooth(
			make,
			mallow,
			Bits.face(Shape, 0.95, { mood = "smile" }):Turn(-90, 0, 0):Move(0, 0.8, 0)
		)
	end,

	-- An igloo. Small from outside.
	["fluff/decor_igloo"] = function(make)
		local Shape = make.Shape
		local dome = Shape.lathe(
			{ { 0, 5.2 }, { 2.4, 4.8 }, { 4.2, 3.2 }, { 4.9, 1.2 }, { 4.9, 0 }, { 0, 0 } },
			{ sides = 16, smooth = 1, colour = ICE }
		)
		dome:Paint(function(x, y, z)
			local row = math.floor(y / 1.1)
			local cell = math.floor(math.atan2(z, x) / math.pi * 8 + 0.5 * (row % 2))
			return if (row + cell) % 2 == 0 then 0xDDF2FF else 0xB4DDF8
		end)
		local tunnel = Shape.tube(Bits.ring(12, 1.75), 0.55, { closed = true, sides = 6, colour = SNOW })
			:Move(0, 1.35, 5.2)
		dome:Add(tunnel)
		dome:Add(Bits.disc(Shape, 3.2, 3.2, 0x2E3F7A, 12), 0, 1.35, 5.1)
		dome:Flat(0)
		-- Chimney with a bobble hat.
		dome:Add(
			Shape.lathe(
				{ { 0, 1.4 }, { 0.8, 1 }, { 1.1, 0.1 }, { 1.2, -0.3 }, { 0, -0.3 } },
				{ sides = 10, smooth = 1, colour = RED }
			),
			0,
			5.2,
			0
		)
		dome:Add(Shape.ball(0.9, 2):Paint(0xFFFFFF), 0, 6.8, 0)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(
				Bits.eye(Shape, 1, { look = { -side * 0.2, -0.4 } }):Turn(-28, side * 12, 0),
				side * 0.9,
				3.95,
				3.75
			)
		end
		return smooth(make, dome, face, { reflectance = 0.04 })
	end,

	-- Sheep jump over the gate. Nobody has ever counted to the end.
	["fluff/decor_gate"] = function(make)
		local Shape = make.Shape
		local gate = Shape.new()
		for _, side in { -1, 1 } do
			gate:Add(Bits.post(Shape, { side * 2.6, 0, 0 }, { side * 2.6, 3.4, 0 }, 0.35, WOOD, 6))
			gate:Add(Shape.ball(Vector3.new(1, 0.6, 1), 1):Paint(SNOW), side * 2.6, 3.7, 0)
		end
		for i = 0, 2 do
			gate:Add(Bits.post(Shape, { -2.7, 0, 0 }, { 2.7, 0, 0 }, 0.2, 0xC79A72, 5), 0, 0.8 + i * 0.9, 0)
		end
		-- The board that counts.
		gate:Add(Bits.post(Shape, { 4.6, 0, 0 }, { 4.6, 4.8, 0 }, 0.28, WOOD, 6))
		gate:Add(
			Shape.box(Vector3.new(3, 2.2, 0.4), { round = 0.14, steps = 1, colour = 0x3D4F7E }),
			4.6,
			5.2,
			0.1
		)
		return smooth(make, gate)
	end,
	["fluff/decor_sheep"] = function(make)
		-- Feet on the origin.
		local Shape = make.Shape
		local wool = Shape.bunch(
			{ { 0, 1.7, 0, 1.15 }, { 0, 1.7, -0.9, 0.95 }, { 0, 2, 0.6, 0.8 } },
			{ detail = 2, colour = SNOW }
		)
		local solid = Shape.ball(Vector3.new(1, 1.15, 1), 2):Paint(0x4A4460):Move(0, 2.1, 1.4)
		for _, side in { -1, 1 } do
			solid:Add(
				Shape.ball(Vector3.new(0.7, 0.3, 0.4), 1):Paint(0x4A4460):Turn(0, 0, side * -20),
				side * 0.7,
				2.4,
				1.3
			)
			for _, z in { -0.9, 0.5 } do
				solid:Add(
					Bits.post(Shape, { side * 0.45, 0.12, z }, { side * 0.45, 1.2, z }, 0.2, 0x4A4460, 5)
				)
			end
			solid:Add(Bits.eye(Shape, 0.36, {}), side * 0.24, 2.25, 1.9)
		end
		return fluff(make, wool, solid, { unit = 3, locks = 22 })
	end,

	-- A dandelion taller than you. Blow!
	["fluff/decor_dandelion"] = function(make)
		local Shape = make.Shape
		local stem = Shape.tube(
			{ { 0, 0, 0 }, { 0.5, 3.4, 0 }, { 0, 7.6, 0 } },
			0.26,
			{ sides = 6, smooth = 2, colour = 0x7DBB6E }
		)
		for i = 0, 4 do
			stem:Add(
				Shape.slab(
					Shape.Outline.leaf(3.4, 1.1, 3),
					0.2,
					{ round = 0.07, steps = 1, colour = 0x6FAE62 }
				)
					:Turn(-68, i * 72, 0),
				math.sin(math.rad(i * 72)) * 1.4,
				0.6,
				math.cos(math.rad(i * 72)) * 1.4
			)
		end
		local head = Shape.ball(1.3, 2):Paint(0xD8C39A):Move(0, 8, 0)
		stem:Add(head)
		return smooth(make, stem, Bits.face(Shape, 0.9, { mood = "wow" }):Move(0, 8, 0.7))
	end,
	["fluff/decor_seed"] = function(make)
		-- Its foot at the origin, its star of hair above.
		local Shape = make.Shape
		local seed = Bits.post(Shape, { 0, 0, 0 }, { 0, 1.6, 0 }, 0.05, 0xE8DCC0, 3)
		for i = 0, 6 do
			local a = i / 7 * 2 * math.pi
			seed:Add(
				Shape.tube(
					{ { 0, 1.55, 0 }, { math.cos(a) * 0.62, 2, math.sin(a) * 0.62 } },
					0.05,
					{ sides = 3, colour = 0xFFFFFF }
				)
			)
			seed:Add(Shape.ball(0.2, 1):Paint(0xFFFFFF), math.cos(a) * 0.62, 2, math.sin(a) * 0.62)
		end
		return { make.Craft.piece(seed, "SmoothPlastic") }
	end,

	-- The northern lights on strings.
	["fluff/decor_aurora"] = function(make)
		local Shape = make.Shape
		local frame = Shape.new()
		for _, side in { -1, 1 } do
			frame:Add(Shape.tube({
				{ side * 5, 0, 0 },
				{ side * 5.3, 4, 0 },
				{ side * 4.6, 8.4, 0 },
				{ side * 3.6, 9.4, 0 },
			}, function(t)
				return 0.8 - 0.4 * t
			end, { sides = 7, smooth = 1, cap = "round", colour = ICE }))
			frame:Add(Shape.ball(Vector3.new(3, 1.6, 2.6), 2):Paint(SNOW), side * 5, 0.4, 0)
		end
		frame:Add(
			Shape.tube(
				{ { -4.4, 8.7, 0 }, { 0, 10, 0 }, { 4.4, 8.7, 0 } },
				0.42,
				{ sides = 7, smooth = 2, cap = "round", colour = ICE }
			)
		)
		return smooth(
			make,
			frame,
			Bits.face(Shape, 1.8, { mood = "sleep" }):Move(0, 9.75, 0.62),
			{ reflectance = 0.06 }
		)
	end,
	["fluff/decor_ray"] = function(make)
		-- One ribbon of light, hanging from the origin; tinted.
		local Shape = make.Shape
		local ray = Shape.sheet(1, 1, {
			cells = { 2, 8 },
			thick = 0.12,
			colour = 0xFFFFFF,
			at = function(u, v)
				return (u - 0.5) * 1.35, -v * 7.2, 0.35 * math.sin(v * 6 + u * 1.5)
			end,
		})
		return { make.Craft.piece(ray, "Neon", { transparency = 0.35 }) }
	end,

	-- Ten pins, all of them penguins, all of them volunteers.
	["fluff/decor_lane"] = function(make)
		local Shape = make.Shape
		local lane = Shape.box(Vector3.new(6.4, 0.5, 13), { round = 0.2, steps = 1, colour = ICE })
			:Move(0, 0.25, 0)
		for _, side in { -1, 1 } do
			lane:Add(
				Shape.tube(
					{ { side * 3.4, 0.5, -6.3 }, { side * 3.5, 0.6, 0 }, { side * 3.4, 0.5, 6.3 } },
					0.6,
					{ sides = 7, smooth = 1, cap = "round", colour = SNOW }
				)
			)
		end
		lane:Add(
			Shape.box(Vector3.new(7.4, 3, 0.8), { round = 0.35, steps = 1, colour = SNOW }),
			0,
			1.6,
			-6.4
		)
		for i = -1, 1 do
			lane:Add(
				Shape.slab({ { -0.35, -0.5 }, { 0.35, -0.5 }, { 0, 0.5 } }, 0.05, { colour = SKY })
					:Turn(-90, 0, 0)
					:Minor(),
				i * 1.4,
				0.55,
				2.6
			)
		end
		return smooth(
			make,
			lane,
			Bits.face(Shape, 1.9, { mood = "laugh" }):Move(0, 2, -5.96),
			{ reflectance = 0.08 }
		)
	end,
	["fluff/decor_penguin"] = function(make)
		-- Feet on the origin.
		local Shape = make.Shape
		local bird = Shape.lathe(
			{ { 0, 2.6 }, { 0.6, 2.4 }, { 0.72, 1.7 }, { 0.95, 0.8 }, { 0.6, 0.1 }, { 0, 0.1 } },
			{ sides = 10, smooth = 1, colour = 0x3D4F7E }
		)
		bird:Add(Shape.ball(Vector3.new(1.3, 1.7, 0.9), 2):Paint(SNOW), 0, 0.95, 0.42)
		bird:Add(Shape.ball(Vector3.new(0.4, 0.22, 0.5), 1):Paint(0xFFB347), 0, 1.95, 0.75)
		for _, side in { -1, 1 } do
			bird:Add(
				Shape.ball(Vector3.new(0.3, 1.3, 0.6), 1):Paint(0x3D4F7E):Turn(0, 0, side * 24),
				side * 0.95,
				1.2,
				0
			)
			bird:Add(Shape.ball(Vector3.new(0.6, 0.24, 0.8), 1):Paint(0xFFB347), side * 0.4, 0.12, 0.4)
		end
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Bits.eye(Shape, 0.42, {}):Turn(0, side * 16, 0), side * 0.26, 2.15, 0.64)
		end
		return smooth(make, bird, face)
	end,

	-- A snowman who falls apart when hugged, and puts himself together again. Not always in order.
	["fluff/decor_snowman1"] = function(make)
		local Shape = make.Shape
		local ball = Shape.ball(Vector3.new(4.6, 3.9, 4.4), 3):Paint(0xFFFFFF):Move(0, 1.8, 0):Flat(0)
		for i = 0, 1 do
			ball:Add(Shape.ball(0.45, 1):Paint(0x3A3F55), 0, 1.8 + i * 0.95, 2.12 - 0.25 * i)
		end
		return smooth(make, ball)
	end,
	["fluff/decor_snowman2"] = function(make)
		local Shape = make.Shape
		local ball = Shape.ball(Vector3.new(3.4, 2.9, 3.2), 3):Paint(0xFFFFFF)
		ball:Add(Shape.ball(0.42, 1):Paint(0x3A3F55), 0, 0, 1.6)
		for _, side in { -1, 1 } do
			ball:Add(
				Shape.tube(
					{ { side * 1.4, 0.3, 0 }, { side * 2.8, 0.9, 0.3 }, { side * 3.6, 1.7, 0.4 } },
					0.13,
					{ sides = 4, smooth = 1, colour = WOOD }
				)
			)
			ball:Add(
				Shape.tube(
					{ { side * 2.9, 1, 0.3 }, { side * 3.6, 0.9, 0.6 } },
					0.1,
					{ sides = 4, colour = WOOD }
				)
			)
		end
		ball:Add(
			Shape.tube(
				Bits.ring(10, 1.05, true),
				0.36,
				{ closed = true, sides = 6, smooth = 1, colour = RED }
			),
			0,
			1.35,
			0
		)
		ball:Add(
			Shape.box(Vector3.new(0.7, 1.7, 0.3), { round = 0.12, steps = 1, colour = RED }):Turn(8, 0, 12),
			0.8,
			0.7,
			1.4
		)
		return smooth(make, ball)
	end,
	["fluff/decor_snowman3"] = function(make)
		local Shape = make.Shape
		local head = Shape.ball(Vector3.new(2.6, 2.4, 2.5), 3):Paint(0xFFFFFF)
		head:Add(
			Shape.lathe({ { 0, 1.5 }, { 0.28, 0 }, { 0, -0.1 } }, { sides = 6, colour = 0xFF8A3A })
				:Turn(90, 0, 0),
			0,
			0.05,
			1.15
		)
		-- A flowerpot for a hat.
		head:Add(
			Shape.lathe(
				{ { 0, 1.7 }, { 0.75, 1.7 }, { 1, 0.6 }, { 1.2, 0.6 }, { 1.2, 0.1 }, { 0, 0 } },
				{ sides = 11, colour = 0xD9694A }
			):Turn(0, 0, -10),
			0.15,
			0.95,
			0
		)
		head:Add(Shape.ball(0.7, 1):Paint(ROSE), 0.5, 3, 0)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(
				Bits.eye(Shape, 0.62, { look = { 0, 0.2 } }):Turn(0, side * 16, 0),
				side * 0.45,
				0.45,
				1.2
			)
			face:Add(Bits.disc(Shape, 0.5, 0.32, 0xFFB3CC, 8):Turn(0, side * 26, 0), side * 0.78, -0.15, 1.08)
		end
		face:Add(
			Bits.line(
				Shape,
				{ { -0.5, 0.15, -0.1 }, { 0, -0.12, 0.05 }, { 0.5, 0.15, -0.1 } },
				0.09,
				0x3A3F55
			),
			0,
			-0.45,
			1.22
		)
		return smooth(make, head, face)
	end,

	-- A small mammoth with a big trunk: everybody gets a shower of snow.
	["fluff/decor_mammoth"] = function(make)
		local Shape = make.Shape
		local fur = 0xB98463
		local body = Shape.bunch({ { 0, 3.4, -1, 2.5 }, { 0, 4.8, 1.2, 2 } }, { detail = 3, colour = fur })
		body:Add(Shape.ball(Vector3.new(2, 1.4, 2), 2):Paint(0xCF9A76), 0, 6.8, 1)
		for _, side in { -1, 1 } do
			for _, z in { -2, 0.6 } do
				body:Add(Bits.post(Shape, { side * 1.3, 0.5, z }, { side * 1.3, 2.4, z }, 0.75, fur, 7))
			end
		end
		local solid = Shape.new()
		for _, side in { -1, 1 } do
			solid:Add(
				Shape.ball(Vector3.new(0.5, 2.2, 1.8), 2):Paint(0xCF9A76):Turn(0, side * 20, side * 14),
				side * 2.1,
				5,
				0.8
			)
			solid:Add(
				Shape.tube(
					{ { side * 0.8, 3.8, 2.8 }, { side * 1.6, 2.8, 4 }, { side * 1.4, 3.4, 5.1 } },
					function(t)
						return 0.32 - 0.22 * t
					end,
					{ sides = 6, smooth = 2, colour = 0xFFF8E6 }
				)
			)
			solid:Add(Bits.eye(Shape, 0.8, { look = { -side * 0.3, 0 } }), side * 0.75, 5.4, 3.05)
			for _, z in { -2, 0.6 } do
				solid:Add(Shape.ball(Vector3.new(1.7, 0.7, 1.7), 1):Paint(0x8A5F48), side * 1.3, 0.35, z)
			end
		end
		return fluff(make, body, solid, { unit = 7, locks = 40, where = free(0, 5, 1.7) })
	end,
	["fluff/decor_trunk"] = function(make)
		-- From the forehead at the origin: down, forward and up.
		local Shape = make.Shape
		local trunk = Shape.tube(
			{ { 0, 0, 0 }, { 0, -1.4, 1.2 }, { 0, -1.6, 2.6 }, { 0, -0.2, 3.5 }, { 0, 1.2, 3.4 } },
			function(t)
				return 0.72 - 0.3 * t
			end,
			{ sides = 8, smooth = 2, cap = "round", colour = 0xB98463 }
		)
		return smooth(make, trunk)
	end,
}
