--[[
	Toys: what the crew pets bring along for their trick shows (src/client/Tricks). Each is about 4 studs high, stands around
	the origin, faces +z and reads as one clear form: it is seen for a second. Act:Toy sizes it by the pet who holds it.
]]

local CREAM, INK, RED, GOLD, WOOD, STEEL = 0xFFF7E2, 0x2B2440, 0xFF4D54, 0xFFCF38, 0xC98B49, 0xB9C4D8

local function circle(radius: number, count: number, from: number?, to: number?): { { number } }
	local points, a0, a1 = {}, from or 0, to or 2 * math.pi
	for index = 0, count - 1 do
		local a = a0 + (a1 - a0) * index / (if from then count - 1 else count)
		points[index + 1] = { math.cos(a) * radius, math.sin(a) * radius, 0 }
	end
	return points
end

local function toon(make, shape, options: any?)
	local given = options or {}
	given.unit = given.unit or 4
	given.strokes = given.strokes or 0
	return make.Craft.toon(shape, given)
end

local function glass(make, shape, colour: number?, clear: number?)
	return make.Craft.piece(
		if colour then shape:Paint(colour) else shape,
		"SmoothPlastic",
		{ transparency = clear or 0.6, reflectance = 0.08 }
	)
end

local function neon(make, shape, clear: number?)
	return make.Craft.piece(shape, "Neon", { light = true, transparency = clear or 0 })
end

-- Two eyes and a smile on the front of a round thing.
local function face(make, shape, z: number, size: number, up: number?, look: string?)
	local Shape, y = make.Shape, up or 0.2
	for _, side in { -1, 1 } do
		shape:Add(
			Shape.slab(Shape.Outline.circle(0.24 * size, 8), 0.14 * size, { colour = INK })
				:Scale(1, 1.4, 1)
				:Minor(),
			side * 0.55 * size,
			y,
			z
		)
		shape:Add(
			Shape.slab(Shape.Outline.circle(0.09 * size, 5), 0.08 * size, { colour = 0xFFFFFF }):Minor(),
			side * 0.55 * size + 0.08 * size,
			y + 0.14 * size,
			z + 0.07 * size
		)
	end
	local open = if look == "sad"
		then { 0.25 * math.pi, 0.75 * math.pi }
		else { 1.2 * math.pi, 1.8 * math.pi }
	local mouth =
		Shape.tube(circle(0.42 * size, 5, open[1], open[2]), 0.07 * size, { sides = 4, colour = INK }):Minor()
	shape:Add(mouth, 0, y - (if look == "sad" then 1 else 0.3) * size, z + 0.04 * size)
	return shape
end

return {
	-- ─── Toon Meadows ────────────────────────────────────────────────────────────────
	["flight/balloon"] = function(make)
		local Shape = make.Shape
		local ball = Shape.lathe({
			{ 0, 2 },
			{ 1.2, 1.7 },
			{ 1.65, 0.6 },
			{ 1.3, -0.7 },
			{ 0.35, -1.7 },
			{ 0.12, -1.85 },
			{ 0.35, -2.1 },
			{ 0, -2.05 },
		}, { sides = 14, smooth = 2, colour = 0xFF6B8E })
		ball:Add(
			Shape.ball(Vector3.new(0.5, 0.8, 0.2), 2):Paint(0xFFE3EA):Turn(0, 0, 24):Minor(),
			-0.75,
			0.9,
			1.18
		)
		return toon(make, ball)
	end,
	["flight/dandelion"] = function(make)
		local Shape = make.Shape
		local stem = Shape.tube(
			{ { 0, -2.4, 0 }, { 0.2, -1.2, 0 }, { 0, 0.4, 0 } },
			0.14,
			{ sides = 6, smooth = 1, colour = 0x5FB84A }
		)
		local heart = Shape.ball(0.7, 2):Paint(0xB98A4A)
		heart:Scatter(
			Shape.lathe(
				{ { 0.03, 0 }, { 0.03, 0.8 }, { 0.42, 1.05 }, { 0, 0.92 } },
				{ sides = 3, colour = 0xFFFFFF }
			),
			30,
			5,
			{ apart = 0.1, size = { 0.9, 1.15 } }
		)
		stem:Add(heart, 0, 0.7, 0)
		return toon(make, stem, { line = 0.03 })
	end,
	["flight/seed"] = function(make)
		local Shape = make.Shape
		local seed = Shape.lathe(
			{ { 0, -1.9 }, { 0.22, -1.5 }, { 0.06, -1 }, { 0.06, 0.6 } },
			{ sides = 6, colour = 0xB98A4A }
		)
		for index = 0, 7 do
			local a = index / 8 * 2 * math.pi
			seed:Add(Shape.tube(
				{
					{ 0, 0.5, 0 },
					{ math.cos(a) * 0.9, 1.3, math.sin(a) * 0.9 },
					{ math.cos(a) * 1.7, 1.5, math.sin(a) * 1.7 },
				},
				0.09,
				{
					sides = 3,
					colour = 0xFFFFFF,
				}
			))
		end
		return toon(make, seed, { line = 0.05 })
	end,
	-- A nose, glasses, eyebrows and a moustache: nobody will know her.
	["flight/disguise"] = function(make)
		local Shape = make.Shape
		local all = Shape.new()
		for _, side in { -1, 1 } do
			all:Add(
				Shape.tube(circle(0.85, 9), 0.16, { closed = true, sides = 3, colour = INK }),
				side * 1.05,
				0.7,
				0
			)
			all:Add(
				Shape.slab(Shape.Outline.leaf(1.9, 0.7), 0.35, { colour = 0x6B3F22 }):Turn(0, 0, side * -78),
				side * 0.95,
				-1.15,
				0.35
			)
			all:Add(
				Shape.box(Vector3.new(1.4, 0.36, 0.4), { colour = 0x6B3F22 }):Turn(0, 0, side * 14),
				side * 1.05,
				1.95,
				0.1
			)
		end
		all:Add(Shape.ball(Vector3.new(1, 1.5, 1.2), 2):Paint(0xFF9E80), 0, -0.1, 0.5)
		return toon(make, all)
	end,
	["flight/frame"] = function(make)
		local Shape = make.Shape
		local wood = Shape.tube(
			{ { -2, -2, 0 }, { 2, -2, 0 }, { 2, 2, 0 }, { -2, 2, 0 } },
			0.36,
			{ closed = true, sides = 5, colour = GOLD }
		)
		wood:Add(Shape.box(Vector3.new(4, 4, 0.1), { colour = 0xBFF3FF }), 0, 0, -0.2)
		-- The child from behind, painted by a kraken: not bad.
		wood:Add(Shape.box(Vector3.new(1.1, 1.2, 0.12), { round = 0.05, colour = 0x3A6BFF }), 0, -0.3, -0.06)
		wood:Add(Shape.slab(Shape.Outline.circle(0.45, 10), 0.2, { colour = 0x7A4A2A }), 0, 0.75, 0)
		wood:Add(
			Shape.box(Vector3.new(2.7, 0.4, 0.12), { round = 0.05, colour = 0x3A6BFF }):Turn(0, 0, 12),
			0,
			0,
			-0.03
		)
		wood:Add(Shape.box(Vector3.new(0.4, 1.7, 0.1), { colour = RED }):Turn(0, 0, 40), 1, -0.7, 0.01)
		return toon(make, wood)
	end,

	-- ─── Jelly Lagoon ────────────────────────────────────────────────────────────────
	["flight/thundercloud"] = function(make)
		local Shape = make.Shape
		local cloud = Shape.bunch({
			{ -1.7, 0, 0, 1.1, 0x5B6BA8 },
			{ -0.5, 0.7, 0, 1.4, 0x6E7FC0 },
			{ 0.9, 0.5, 0, 1.25, 0x6577B6 },
			{ 1.9, -0.1, 0, 0.95, 0x5B6BA8 },
			{ 0.1, -0.3, 0.3, 1.3, 0x7B8CCB },
		}, { detail = 2 })
		face(make, cloud, 1.55, 0.9, 0.1, "sad")
		return toon(make, cloud)
	end,
	-- The cord of a lamp; whoever pulls it gets thunder.
	["flight/cord"] = function(make)
		local Shape = make.Shape
		local cord = Shape.tube(
			{ { 0, 2, 0 }, { 0.06, 0, 0 }, { 0, -1.2, 0 } },
			0.08,
			{ sides = 5, colour = CREAM }
		)
		cord:Add(
			Shape.lathe(
				{ { 0, 0.5 }, { 0.3, 0.3 }, { 0.55, -0.5 }, { 0.4, -0.7 }, { 0, -0.7 } },
				{ sides = 10, smooth = 1, colour = RED }
			),
			0,
			-1.5,
			0
		)
		return toon(make, cord)
	end,
	["flight/bubble"] = function(make)
		local Shape = make.Shape
		return {
			glass(make, Shape.ball(4, 4), 0xE6FBFF, 0.72),
			neon(
				make,
				Shape.tube(circle(1.55, 6, 2.1, 2.7), 0.08, { sides = 5, cap = "round", colour = 0xFFFFFF })
					:Move(0, 0, 1.1),
				0.45
			),
		}
	end,
	["flight/bucket"] = function(make)
		local Shape = make.Shape
		local bucket = Shape.lathe({
			{ 0, -1.5 },
			{ 1.15, -1.5, true },
			{ 1.6, 1.2 },
			{ 1.8, 1.2, true },
			{ 1.8, 1.5, true },
			{ 1.45, 1.5, true },
			{ 1.05, -1.1 },
			{ 0, -1.1 },
		}, { sides = 16, colour = 0xFF5D5D })
		bucket:Split(function(_, y)
			return 0.35 - math.abs(y + 0.1)
		end, GOLD)
		bucket:Add(Shape.tube(circle(1.7, 10, 0, math.pi), 0.11, { sides = 5, colour = CREAM }), 0, 1.4, 0)
		return toon(make, bucket)
	end,
	-- One tower of a sand castle, with a flag.
	["flight/sandtower"] = function(make)
		local Shape = make.Shape
		local tower = Shape.lathe(
			{ { 0, -2 }, { 1.3, -2, true }, { 1, 0.4, true }, { 1.3, 0.5, true }, { 1.3, 1, true }, { 0, 1 } },
			{ sides = 12, colour = 0xF0D08E }
		)
		for index = 0, 4 do
			local a = index / 5 * 2 * math.pi
			tower:Add(
				Shape.box(Vector3.new(0.6, 0.5, 0.5), { colour = 0xE6BF74 }):Turn(0, -math.deg(a) + 90, 0),
				math.cos(a) * 1.02,
				1.21,
				math.sin(a) * 1.02
			)
		end
		tower:Add(Shape.box(Vector3.new(0.7, 1, 0.2), { round = 0.08, colour = 0x8A5B33 }), 0, -1.2, 1.12)
		tower:Add(Shape.tube({ { 0, 0.8, 0 }, { 0, 2.4, 0 } }, 0.07, { sides = 4, colour = CREAM }))
		tower:Add(Shape.slab({ { 0, 0.4 }, { 0, -0.4 }, { 1.1, 0 } }, 0.1, { colour = 0x2FC9BE }), 0.05, 2, 0)
		return toon(make, tower)
	end,
	["flight/pump"] = function(make)
		local Shape = make.Shape
		local pump = Shape.lathe({
			{ 0, -2 },
			{ 0.9, -2, true },
			{ 0.9, -1.7, true },
			{ 0.55, -1.6 },
			{ 0.55, 0.8, true },
			{ 0, 0.8 },
		}, { sides = 12, colour = 0x4FA3FF })
		pump:Add(Shape.box(Vector3.new(2.6, 0.24, 0.9), { round = 0.1, colour = GOLD }), 0, -1.9, 0)
		pump:Add(
			Shape.tube(
				{ { 0.5, -1.4, 0 }, { 1.5, -1.6, 0.4 }, { 2, -0.6, 0.6 }, { 1.7, 0.4, 0.6 } },
				0.12,
				{ sides = 5, smooth = 1, colour = INK }
			)
		)
		return toon(make, pump)
	end,
	["flight/pumphandle"] = function(make)
		local Shape = make.Shape
		local rod = Shape.tube({ { 0, -1, 0 }, { 0, 1, 0 } }, 0.16, { sides = 6, colour = STEEL })
		rod:Add(
			Shape.tube({ { -1.1, 1.1, 0 }, { 1.1, 1.1, 0 } }, 0.3, { sides = 7, cap = "round", colour = RED })
		)
		return toon(make, rod)
	end,
	-- A black hole that came with teeth.
	["flight/maw"] = function(make)
		local Shape = make.Shape
		local lip = Shape.tube(circle(1.75, 14), 0.34, { closed = true, sides = 5, colour = 0x3A3F96 })
		for index = 0, 7 do
			local a = (index + 0.5) / 8 * 2 * math.pi
			lip:Add(
				Shape.lathe({ { 0.3, 0 }, { 0.2, 0.5 }, { 0, 0.95 } }, { sides = 4, colour = 0xFFFFFF })
					:Turn(0, 0, math.deg(a) + 90),
				math.cos(a) * 1.6,
				math.sin(a) * 1.6,
				0.1
			)
		end
		local list = toon(make, lip)
		table.insert(
			list,
			make.Craft.piece(
				Shape.slab(Shape.Outline.circle(1.65, 18), 0.4, { colour = 0x0B0620 }):Move(0, 0, -0.2),
				"SmoothPlastic"
			)
		)
		return list
	end,
	["flight/fork"] = function(make)
		local Shape = make.Shape
		local fork = Shape.tube(
			{ { 0, -2, 0 }, { 0, 0.4, 0 } },
			0.2,
			{ sides = 6, cap = "round", colour = STEEL }
		)
		fork:Add(Shape.box(Vector3.new(1.3, 0.4, 0.3), { round = 0.12, colour = STEEL }), 0, 0.5, 0)
		for x = -1, 1 do
			fork:Add(
				Shape.tube(
					{ { x * 0.5, 0.5, 0 }, { x * 0.5, 2, 0 } },
					0.15,
					{ sides = 5, cap = "round", colour = STEEL }
				)
			)
		end
		return toon(make, fork)
	end,

	-- ─── Clay Canyon ─────────────────────────────────────────────────────────────────
	["flight/pin"] = function(make)
		local pin = make.Shape.lathe({
			{ 0, -2 },
			{ 0.6, -2, true },
			{ 0.95, -0.9 },
			{ 0.8, 0.1 },
			{ 0.38, 0.9 },
			{ 0.6, 1.5 },
			{ 0.4, 1.95 },
			{ 0, 2 },
		}, { sides = 12, smooth = 1, colour = 0xFFFFFF })
		pin:Split(function(_, y)
			return 0.16 - math.abs(math.abs(y - 0.78) - 0.24)
		end, RED)
		return toon(make, pin)
	end,
	["flight/boulder"] = function(make)
		local rock = make.Shape.ball(4, 4):Paint(0xA08A74):Lumps(0.35, 1.6, 5):Dents(6, 0.7, 0.2, 2)
		rock:Split(function(_, y, z)
			return y + 0.4 * z - 1.1
		end, 0x9CCB5A)
		return toon(make, rock)
	end,
	["flight/rod"] = function(make)
		local Shape = make.Shape
		local rod = Shape.tube({ { -1.8, -1.6, 0 }, { 0, 0.4, 0 }, { 1.9, 1.8, 0 } }, function(u)
			return 0.18 - 0.1 * u
		end, { sides = 6, smooth = 1, colour = WOOD })
		rod:Add(
			Shape.lathe(
				{ { 0, -0.3 }, { 0.5, -0.3, true }, { 0.5, 0.3, true }, { 0, 0.3 } },
				{ sides = 10, colour = RED }
			):Turn(90, 0, 0),
			-1,
			-0.9,
			0.2
		)
		return toon(make, rod)
	end,
	-- There is always one.
	["flight/boot"] = function(make)
		local Shape = make.Shape
		local boot = Shape.tube(
			{ { -0.3, 1.8, 0 }, { -0.3, -0.6, 0 }, { 0.1, -1.1, 0 }, { 1.3, -1.2, 0 } },
			function(u)
				return if u < 0.5 then 0.85 else 0.75
			end,
			{ sides = 8, smooth = 1, cap = "round", colour = 0x7A5236 }
		)
		boot:Add(Shape.box(Vector3.new(2.7, 0.35, 1.5), { colour = INK }), 0.4, -1.9, 0)
		boot:Add(
			Shape.tube(circle(0.86, 9), 0.16, { closed = true, sides = 4, colour = 0x9B6B48 }):Turn(90, 0, 0),
			-0.3,
			1.9,
			0
		)
		face(make, boot, 0.95, 0.5, 0.3, "sad")
		return toon(make, boot)
	end,
	-- The sun as a ball to roll: that is a scarab's work.
	["flight/sunball"] = function(make)
		local Shape = make.Shape
		local sun = face(make, Shape.ball(3, 3):Paint(0xFFC23D), 1.42, 0.9, 0.15)
		for index = 0, 9 do
			local a = index / 10 * 2 * math.pi
			sun:Add(
				Shape.slab({ { -0.42, 0 }, { 0.42, 0 }, { 0, 0.85 } }, 0.4, { colour = 0xFF8A2E })
					:Turn(0, 0, math.deg(a) - 90),
				math.cos(a) * 1.45,
				math.sin(a) * 1.45,
				0
			)
		end
		return toon(make, sun)
	end,

	-- ─── Plush Hills ─────────────────────────────────────────────────────────────────
	["flight/pillow"] = function(make)
		local Shape = make.Shape
		local pillow = Shape.box(
			Vector3.new(4.6, 1.7, 3),
			{ round = 0.6, steps = 1, cells = 3, bulge = 0.35, colour = 0xFFF1F4 }
		)
		pillow:Split(function(x, _, z)
			return math.sin(x * 2.2) * math.sin(z * 2.4) - 0.55
		end, 0xFFB3C7)
		return toon(make, pillow)
	end,
	["flight/fan"] = function(make)
		local Shape = make.Shape
		local fan = Shape.tube(circle(1.7, 16), 0.16, { closed = true, sides = 4, colour = 0x4FA3FF })
		fan:Add(
			Shape.lathe(
				{ { 0, -0.2 }, { 1.1, -0.2, true }, { 0.7, 0.2 }, { 0.2, 0.4 }, { 0.2, 1 } },
				{ sides = 12, colour = 0x4FA3FF }
			),
			0,
			-2.6,
			0
		)
		for index = 0, 5 do
			local a = index / 6 * math.pi
			local x, y = math.cos(a) * 1.7, math.sin(a) * 1.7
			fan:Add(
				Shape.tube({ { -x, -y, 0.3 }, { x, y, 0.3 } }, 0.05, { sides = 3, colour = CREAM }):Minor()
			)
		end
		return toon(make, fan)
	end,
	["flight/blades"] = function(make)
		local Shape = make.Shape
		local all = Shape.ball(0.8, 2):Paint(GOLD)
		for index = 0, 2 do
			all:Add(
				Shape.slab(Shape.Outline.leaf(1.9, 1.3), 0.14, { colour = 0xDDF7FF })
					:Move(0.95, 0, 0)
					:Turn(24, 0, index * 120)
			)
		end
		return toon(make, all)
	end,
	["flight/can"] = function(make)
		local Shape = make.Shape
		local can = Shape.lathe(
			{ { 0, -1.4 }, { 1.2, -1.4, true }, { 1.05, 1, true }, { 0.75, 1.2 }, { 0, 1.2 } },
			{ sides = 11, colour = 0x6FB7FF }
		)
		can:Add(
			Shape.tube(
				{ { 1, -0.8, 0 }, { 1.9, 0.3, 0 }, { 2.6, 1.2, 0 } },
				0.2,
				{ sides = 5, smooth = 1, colour = 0x6FB7FF }
			)
		)
		can:Add(
			Shape.lathe({ { 0, 0 }, { 0.65, 0, true }, { 0.2, -0.6 } }, { sides = 8, colour = GOLD })
				:Turn(0, 0, -45),
			2.75,
			1.35,
			0
		)
		can:Add(
			Shape.tube(circle(1, 9, 0.6, 1.5 * math.pi), 0.16, { sides = 4, colour = GOLD }),
			-1.1,
			0.4,
			0
		)
		face(make, can, 1.12, 0.8, 0)
		return toon(make, can)
	end,
	["flight/giftbox"] = function(make)
		local box = make.Shape.box(Vector3.new(3.4, 2.8, 3.4), { round = 0.12, colour = RED })
		for _, turn in { 0, 90 } do
			box:Add(make.Shape.box(Vector3.new(0.75, 3.05, 3.75), { colour = GOLD }):Turn(0, turn, 0))
		end
		return toon(make, box)
	end,
	["flight/giftlid"] = function(make)
		local Shape = make.Shape
		local lid = Shape.box(Vector3.new(3.8, 0.7, 3.8), { colour = RED })
		for _, turn in { 0, 90 } do
			lid:Add(Shape.box(Vector3.new(0.8, 0.9, 4.15), { colour = GOLD }):Turn(0, turn, 0))
		end
		for _, side in { -1, 1 } do
			lid:Add(
				Shape.tube(circle(0.6, 8), 0.22, { closed = true, sides = 4, colour = GOLD })
					:Scale(1.3, 0.8, 1)
					:Turn(0, 0, side * 24),
				side * 0.8,
				0.85,
				0
			)
		end
		return toon(make, lid)
	end,

	-- ─── Foil Fair ───────────────────────────────────────────────────────────────────
	-- If I fits, I sits. It is a little bigger on the inside.
	["flight/box"] = function(make)
		local Shape = make.Shape
		local box = Shape.new()
		for index, side in { { 0, 1.5 }, { 0, -1.5 }, { 1.5, 0 }, { -1.5, 0 } } do
			local flat = index <= 2
			box:Add(
				Shape.box(
					if flat then Vector3.new(3.2, 2, 0.2) else Vector3.new(0.2, 2, 3.2),
					{ colour = 0xD9A566 }
				),
				side[1],
				-0.6,
				side[2]
			)
			local flap = Shape.box(
				if flat then Vector3.new(3, 0.14, 1.1) else Vector3.new(1.1, 0.14, 3),
				{ colour = 0xEBC088 }
			)
			box:Add(flap:Turn(side[2] * 22, 0, side[1] * -22), side[1] * 1.32, 0.35, side[2] * 1.32)
		end
		local list = toon(make, box)
		table.insert(
			list,
			make.Craft.piece(
				Shape.box(Vector3.new(2.9, 0.3, 2.9), { colour = 0x140A2E }):Move(0, 0.05, 0),
				"SmoothPlastic"
			)
		)
		table.insert(
			list,
			neon(
				make,
				Shape.tube(circle(1.15, 14), 0.12, { closed = true, sides = 5, colour = 0xB36BFF })
					:Turn(90, 0, 0)
					:Move(0, 0.24, 0)
			)
		)
		return list
	end,
	["flight/magnet"] = function(make)
		local Shape = make.Shape
		local points = circle(1.2, 8, math.pi, 2 * math.pi)
		table.insert(points, 1, { -1.2, 1.7, 0 })
		table.insert(points, { 1.2, 1.7, 0 })
		local magnet = Shape.tube(points, 0.52, { sides = 6, cap = "flat", colour = RED })
		magnet:Split(function(_, y)
			return y - 0.95
		end, 0xEFF3FA)
		return toon(make, magnet)
	end,
	["flight/pan"] = function(make)
		local Shape = make.Shape
		local pan = Shape.lathe({
			{ 0, -0.3 },
			{ 1.3, -0.3, true },
			{ 1.6, 0.35, true },
			{ 1.4, 0.35, true },
			{ 1.15, -0.05 },
			{ 0, -0.05 },
		}, { sides = 16, colour = 0x55607A })
		pan:Add(
			Shape.tube({ { 1.4, 0.2, 0 }, { 3.4, 0.6, 0 } }, 0.2, { sides = 6, cap = "round", colour = WOOD })
		)
		return toon(make, pan)
	end,
	["flight/watch"] = function(make)
		local Shape = make.Shape
		local watch = Shape.lathe(
			{ { 0, -0.4 }, { 1.7, -0.4, true }, { 2, 0 }, { 1.85, 0.35 }, { 1.6, 0.3, true }, { 0, 0.3 } },
			{ sides = 24, smooth = 1, colour = 0xE0A13F }
		):Turn(90, 0, 0)
		watch:Split(function(x, y, z)
			return if z > 0.15 then 1.55 - math.sqrt(x * x + y * y) else -1
		end, CREAM)
		for index = 0, 11 do
			local a = index / 12 * 2 * math.pi
			local long = if index % 3 == 0 then 0.36 else 0.2
			watch:Add(
				Shape.box(Vector3.new(0.16, long, 0.1), { colour = INK }):Turn(0, 0, math.deg(a) - 90):Minor(),
				math.cos(a) * 1.25,
				math.sin(a) * 1.25,
				0.34
			)
		end
		watch:Add(
			Shape.lathe(
				{ { 0, 0 }, { 0.3, 0, true }, { 0.36, 0.4 }, { 0, 0.55 } },
				{ sides = 10, colour = 0xE0A13F }
			),
			0,
			1.95,
			0
		)
		return toon(make, watch)
	end,
	-- Turns around the origin, points up.
	["flight/hand"] = function(make)
		local Shape = make.Shape
		local hand = Shape.slab({
			{ -0.12, -0.4 },
			{ 0.12, -0.4 },
			{ 0.1, 0.9 },
			{ 0.32, 0.9 },
			{ 0, 1.45 },
			{ -0.32, 0.9 },
			{ -0.1, 0.9 },
		}, 0.16, { colour = RED })
		hand:Add(Shape.ball(0.44, 2):Paint(INK))
		return toon(make, hand, { line = 0.04 })
	end,
	["flight/chilli"] = function(make)
		local Shape = make.Shape
		local pepper = Shape.tube(
			{ { -0.4, 1.3, 0 }, { 0, 0.4, 0 }, { 0.1, -0.7, 0 }, { -0.7, -1.9, 0 } },
			function(u)
				return 0.75 * (1 - u) ^ 0.6 + 0.04
			end,
			{ sides = 10, smooth = 1, cap = "round", colour = 0xFF3B30 }
		)
		pepper:Add(
			Shape.lathe(
				{ { 0.7, -0.1 }, { 0.5, 0.25 }, { 0.12, 0.4 }, { 0.1, 1 }, { 0, 1 } },
				{ sides = 8, colour = 0x4CAF50 }
			):Turn(0, 0, 20),
			-0.55,
			1.5,
			0
		)
		return toon(make, pepper)
	end,
	["flight/skylantern"] = function(make)
		local lamp = make.Shape.lathe(
			{ { 0, 2 }, { 1.1, 1.7 }, { 1.5, 0.6 }, { 1.05, -1.5, true }, { 0.9, -1.5, true }, { 0, -1.2 } },
			{ sides = 10, smooth = 1, colour = 0xFF9A3D }
		)
		lamp:Split(function(_, y)
			return -0.7 - y
		end, 0xFFE08A)
		return { neon(make, lamp, 0.08) }
	end,

	-- ─── Painted Forest ──────────────────────────────────────────────────────────────
	["flight/flower"] = function(make)
		local Shape = make.Shape
		local flower = Shape.ball(Vector3.new(1.7, 1.7, 0.9), 2):Paint(GOLD)
		local petals = Shape.new()
		for index = 0, 7 do
			local petal = Shape.slab(
				Shape.Outline.leaf(1.9, 1.2),
				0.24,
				{ colour = if index % 2 == 0 then 0xFFB8D6 else 0xFFD9E8 }
			)
			petals:Add(petal:Move(1.18, 0, 0):Turn(0, -14, index * 45))
		end
		-- The petals shine: in the shade under a big pet they would be grey.
		local list = toon(make, face(make, flower, 0.46, 0.55, 0.1), { line = 0.07 })
		table.insert(list, neon(make, petals, 0.35))
		return list
	end,
	["flight/pot"] = function(make)
		return toon(
			make,
			make.Shape.lathe({
				{ 0, -1.6 },
				{ 1.1, -1.6, true },
				{ 1.5, 0.8, true },
				{ 1.85, 0.8, true },
				{ 1.85, 1.5, true },
				{ 1.5, 1.5, true },
				{ 1.4, 0.9 },
				{ 0, 0.9 },
			}, { sides = 14, colour = 0xD9774A })
		)
	end,
	["flight/prism"] = function(make)
		local Shape = make.Shape
		local body = Shape.slab({ { -2, -1.6 }, { 2, -1.6 }, { 0, 1.9 } }, 1.6, { round = 0.12 })
		local rim = Shape.tube(
			{ { -2, -1.6, 0.8 }, { 2, -1.6, 0.8 }, { 0, 1.9, 0.8 } },
			0.1,
			{ closed = true, sides = 5, colour = 0xFFFFFF }
		)
		return { glass(make, body, 0xBFEFFF, 0.45), neon(make, rim) }
	end,
	["flight/copier"] = function(make)
		local Shape = make.Shape
		local machine = Shape.box(Vector3.new(3.8, 2.4, 2.6), { round = 0.25, colour = 0xE9E4FF })
		machine:Add(
			Shape.box(Vector3.new(3.9, 0.35, 2.7), { round = 0.12, colour = 0x7A5FD0 }):Turn(-26, 0, 0),
			0,
			1.75,
			-0.5
		)
		machine:Add(
			Shape.box(Vector3.new(2.6, 0.24, 1.2), { round = 0.08, colour = CREAM }):Turn(16, 0, 0),
			0,
			-0.4,
			1.6
		)
		for index = 0, 2 do
			machine:Add(
				Shape.ball(0.36, 2):Paint(({ RED, GOLD, 0x5BD06A })[index + 1]):Minor(),
				0.8 + index * 0.45,
				0.75,
				1.3
			)
		end
		local list = toon(make, machine)
		table.insert(
			list,
			neon(make, Shape.box(Vector3.new(3.2, 0.1, 2.2), { colour = 0xB695FF }):Move(0, 1.26, 0))
		)
		return list
	end,
	["flight/copy"] = function(make)
		local Shape = make.Shape
		local sheet = Shape.box(Vector3.new(2.8, 3.8, 0.1), { colour = 0xFFFFFF })
		sheet:Add(Shape.box(Vector3.new(0.8, 1, 0.1), { round = 0.04, colour = 0x7A5FD0 }), 0, -0.2, 0.06)
		sheet:Add(Shape.ball(Vector3.new(0.8, 0.8, 0.14), 2):Paint(0x7A5FD0), 0, 0.75, 0.06)
		sheet:Add(
			Shape.box(Vector3.new(2, 0.3, 0.1), { round = 0.04, colour = 0x7A5FD0 }):Turn(0, 0, 14),
			0,
			0.1,
			0.06
		)
		return toon(make, sheet)
	end,

	-- ─── Film City ───────────────────────────────────────────────────────────────────
	["flight/megaphone"] = function(make)
		local Shape = make.Shape
		local horn = Shape.lathe({
			{ 0, -1.7 },
			{ 0.5, -1.7, true },
			{ 0.55, -0.4 },
			{ 1.8, 1.6, true },
			{ 1.55, 1.6, true },
			{ 0.3, -0.2 },
			{ 0, -0.2 },
		}, { sides = 16, smooth = 1, colour = RED }):Turn(90, 0, 0)
		horn:Split(function(_, _, z)
			return z - 1.05
		end, CREAM)
		horn:Add(
			Shape.tube(
				{ { 0, -0.4, -0.9 }, { 0, -1.4, -0.7 } },
				0.24,
				{ sides = 6, cap = "round", colour = INK }
			)
		)
		return toon(make, horn)
	end,
	-- A sheet with two holes, one size for everybody.
	["flight/sheet"] = function(make)
		local Shape = make.Shape
		local ghost = Shape.lathe(
			{ { 0, 2 }, { 1.3, 1.6 }, { 1.75, 0.3 }, { 1.95, -1.9, true }, { 0, -1.5 } },
			{
				sides = 24,
				smooth = 2,
				wave = function(angle, share)
					return 1 + (if share > 0.6 then 0.1 else 0) * math.cos(angle * 6)
				end,
			}
		)
		local eyes = Shape.new()
		for _, side in { -1, 1 } do
			eyes:Add(Shape.ball(Vector3.new(0.6, 0.9, 0.3), 2):Paint(INK), side * 0.62, 0.6, 1.55)
		end
		eyes:Add(Shape.ball(Vector3.new(0.6, 0.75, 0.3), 2):Paint(INK), 0, -0.5, 1.75)
		return { glass(make, ghost, 0xE8FFF8, 0.55), make.Craft.piece(eyes, "SmoothPlastic") }
	end,
	["flight/anvil"] = function(make)
		local Shape = make.Shape
		local anvil = Shape.box(Vector3.new(3, 1.1, 1.6), { round = 0.15, colour = 0x4A5068 }):Move(0, 1, 0)
		anvil:Add(
			Shape.lathe(
				{ { 0.75, 0 }, { 0.5, 0.9 }, { 0, 1.7 } },
				{ sides = 10, smooth = 1, colour = 0x4A5068 }
			)
				:Turn(0, 0, 90),
			-1.4,
			1.05,
			0
		)
		anvil:Add(Shape.box(Vector3.new(1.4, 1.3, 1.2), { round = 0.1, colour = 0x3B4056 }), 0, -0.2, 0)
		anvil:Add(Shape.box(Vector3.new(2.6, 0.8, 1.9), { round = 0.15, colour = 0x4A5068 }), 0, -1.2, 0)
		return toon(make, anvil)
	end,
	["flight/shades"] = function(make)
		local Shape = make.Shape
		local shades = Shape.new()
		for _, side in { -1, 1 } do
			shades:Add(
				Shape.slab(Shape.Outline.rect(1.8, 1.15, 0.4, 3), 0.3, { colour = INK }),
				side * 1.05,
				0,
				0
			)
			shades:Add(
				Shape.box(Vector3.new(0.9, 0.16, 0.1), { colour = 0xFFFFFF }):Turn(0, 0, 40):Minor(),
				side * 1.05 - 0.2,
				0.1,
				0.18
			)
		end
		shades:Add(Shape.box(Vector3.new(4, 0.3, 0.32), { round = 0.08, colour = GOLD }), 0, 0.5, 0)
		return toon(make, shades)
	end,
	["flight/eclipse"] = function(make)
		local Shape = make.Shape
		return {
			make.Craft.piece(Shape.ball(Vector3.new(3.7, 3.7, 0.6), 3):Paint(0x17132B), "SmoothPlastic"),
			neon(make, Shape.tube(circle(1.95, 22), 0.16, { closed = true, sides = 4, colour = 0xFFC94D })),
		}
	end,

	-- ─── Fluff Peaks ─────────────────────────────────────────────────────────────────
	["flight/snowball"] = function(make)
		return toon(make, make.Shape.ball(4, 4):Paint(0xF6FBFF):Lumps(0.22, 1.1, 7):Dents(7, 0.6, 0.14, 4))
	end,
	["flight/airballoon"] = function(make)
		local Shape = make.Shape
		local skin = Shape.lathe(
			{ { 0, 2.2 }, { 1.4, 1.8 }, { 1.85, 0.6 }, { 1.2, -0.8 }, { 0.5, -1.3, true }, { 0, -1.2 } },
			{ sides = 18, smooth = 1, colour = 0xFF7A3D }
		)
		skin:Split(function(x, _, z)
			return math.sin(math.atan2(z, x) * 4)
		end, 0xFFD566)
		face(make, skin, 1.78, 0.9, 0.6)
		skin:Add(
			Shape.lathe(
				{ { 0, -0.4 }, { 0.45, -0.4, true }, { 0.55, 0.3, true }, { 0, 0.25 } },
				{ sides = 8, colour = WOOD }
			),
			0,
			-2.1,
			0
		)
		for _, side in { -1, 1 } do
			skin:Add(
				Shape.tube(
					{ { side * 0.45, -1.3, 0 }, { side * 0.5, -1.9, 0 } },
					0.05,
					{ sides = 4, colour = INK }
				)
					:Minor()
			)
		end
		return toon(make, skin)
	end,
	["flight/icecube"] = function(make)
		local Shape = make.Shape
		return {
			glass(make, Shape.box(Vector3.new(4, 4, 4), { round = 0.4, steps = 2 }), 0xBFEAFF, 0.5),
			neon(
				make,
				Shape.box(Vector3.new(0.3, 1.8, 0.1), { round = 0.04, colour = 0xFFFFFF })
					:Turn(0, 0, -32)
					:Move(-1.1, 0.9, 2),
				0.15
			),
		}
	end,
	["flight/flake"] = function(make)
		local Shape = make.Shape
		local flake = Shape.ball(0.7, 2):Paint(0xFFFFFF)
		for index = 0, 5 do
			local arm = Shape.tube(
				{ { 0, 0, 0 }, { 0, 1.95, 0 } },
				0.17,
				{ sides = 5, cap = "round", colour = 0xEAF9FF }
			)
			for _, side in { -1, 1 } do
				arm:Add(
					Shape.tube(
						{ { 0, 1.05, 0 }, { side * 0.6, 1.6, 0 } },
						0.13,
						{ sides = 4, cap = "round", colour = 0xEAF9FF }
					)
				)
			end
			flake:Add(arm:Turn(0, 0, index * 60))
		end
		return { make.Craft.piece(flake, "SmoothPlastic") }
	end,
	-- What is behind it looks bigger. In front of a leviathan that is quite something.
	["flight/lens"] = function(make)
		local Shape = make.Shape
		local ring = Shape.tube(circle(1.4, 16), 0.2, { closed = true, sides = 5, colour = 0x6FB8E8 })
			:Move(0, 0.6, 0)
		ring:Add(
			Shape.tube({ { 0, -0.9, 0 }, { 0, -2, 0 } }, 0.26, { sides = 7, cap = "round", colour = WOOD })
		)
		local list = toon(make, ring)
		table.insert(
			list,
			glass(make, Shape.slab(Shape.Outline.circle(1.36, 18), 0.25):Move(0, 0.6, 0), 0xD6FFFB, 0.68)
		)
		return list
	end,

	["flight/eye"] = function(make)
		local Shape = make.Shape
		local eye = Shape.ball(Vector3.new(3.6, 3.6, 1.2), 3):Paint(0xFFFFFF)
		eye:Add(Shape.slab(Shape.Outline.circle(0.95, 16), 0.2, { colour = 0x2FA8D8 }), 0, 0, 0.55)
		eye:Add(Shape.slab(Shape.Outline.circle(0.6, 14), 0.2, { colour = INK }), 0, 0, 0.64)
		eye:Add(Shape.slab(Shape.Outline.circle(0.22, 8), 0.2, { colour = 0xFFFFFF }), 0.3, 0.32, 0.72)
		return toon(make, eye)
	end,

	-- ─── Finales of two (Tricks/Duets.luau) ──────────────────────────────────────────
	["flight/duck"] = function(make)
		local Shape = make.Shape
		local duck = Shape.ball(Vector3.new(3, 2.1, 3.7), 3):Paint(0xFFD83D):Move(0, -0.8, 0)
		duck:Add(Shape.ball(2, 2):Paint(0xFFD83D), 0, 0.95, 0.75)
		duck:Add(
			Shape.lathe({ { 0.55, 0 }, { 0.3, 0.8 }, { 0, 1 } }, { sides = 6, colour = 0xFFD83D })
				:Turn(-35, 0, 0),
			0,
			-0.4,
			-1.6
		)
		duck:Add(Shape.ball(Vector3.new(1.05, 0.36, 0.9), 2):Paint(0xFF8A2E), 0, 0.75, 1.75)
		for _, side in { -1, 1 } do
			duck:Add(Shape.ball(Vector3.new(0.26, 0.42, 0.2), 1):Paint(INK):Minor(), side * 0.48, 1.25, 1.6)
			duck:Add(
				Shape.ball(Vector3.new(0.4, 0.95, 1.7), 1):Paint(0xFFC21F):Minor(),
				side * 1.45,
				-0.6,
				-0.1
			)
		end
		return toon(make, duck)
	end,
	["flight/popcorn"] = function(make)
		return toon(
			make,
			make.Shape.bunch({
				{ 0, 0.5, 0, 1.2, 0xFFFBEA },
				{ -0.95, -0.2, 0.2, 1, 0xFFF3C4 },
				{ 0.95, -0.1, 0, 1.05, 0xFFFBEA },
				{ 0.1, -0.6, 0.6, 0.8, 0xF2B544 },
			}, { detail = 1 }),
			{ line = 0.14 }
		)
	end,
	["flight/candyfloss"] = function(make)
		local Shape = make.Shape
		local stick = Shape.lathe(
			{ { 0, -2.4 }, { 0.16, -2.2 }, { 0.5, 0, true }, { 0, 0 } },
			{ sides = 8, colour = CREAM }
		)
		stick:Add(Shape.bunch({
			{ 0, 0.3, 0, 1, 0xFF9CCB },
			{ -0.75, 0.9, 0.2, 1.05, 0xFFB3D9 },
			{ 0.8, 0.95, 0, 1.05, 0xFF9CCB },
			{ 0, 1.7, 0.1, 1, 0xFFC9E6 },
		}, { detail = 2 }))
		return toon(make, stick)
	end,
	["flight/bowlingball"] = function(make)
		local Shape = make.Shape
		local ball = Shape.ball(4, 3):Paint(0x5A3FD6)
		ball:Split(function(x, y, z)
			return 0.35 - math.abs(x * 0.5 + y * 0.8 + math.sin(z * 1.4) * 0.6)
		end, 0x8E7BFF)
		for index, place in { { -0.4, 0.5 }, { 0.4, 0.5 }, { 0, -0.2 } } do
			ball:Add(
				Shape.ball(Vector3.new(0.5, 0.5, 0.3), 1):Paint(INK):Minor(),
				place[1],
				place[2],
				if index == 3 then 1.95 else 1.88
			)
		end
		return toon(make, ball)
	end,
	["flight/discoball"] = function(make)
		local Shape = make.Shape
		local ball = Shape.lathe({
			{ 0, -1.9 },
			{ 0.95, -1.65, true },
			{ 1.65, -0.95, true },
			{ 1.9, 0, true },
			{ 1.65, 0.95, true },
			{ 0.95, 1.65, true },
			{ 0, 1.9 },
		}, { sides = 14, colour = 0xC7D3EE })
		ball:Split(function(x, y, z)
			return math.sin(math.atan2(z, x) * 7) * math.sin(y * 3.4)
		end, 0xF7FBFF)
		return toon(make, ball)
	end,

	-- ─── The Moon ────────────────────────────────────────────────────────────────────
	["flight/shaker"] = function(make)
		local Shape = make.Shape
		local jar = Shape.lathe(
			{ { 0, -2 }, { 1.15, -2, true }, { 0.95, 0.7, true }, { 0, 0.7 } },
			{ sides = 12, colour = 0xFFF7E2 }
		)
		jar:Add(
			Shape.lathe(
				{ { 0, 0.6 }, { 1.05, 0.6, true }, { 0.95, 1.3 }, { 0.5, 1.8 }, { 0, 1.85 } },
				{ sides = 12, smooth = 1, colour = STEEL }
			)
		)
		jar:Add(Shape.slab(Shape.Outline.star(5, 0.7, 0.36, 0.4), 0.2, { colour = GOLD }), 0, -0.6, 1.05)
		return toon(make, jar)
	end,
	["flight/hula"] = function(make)
		local Shape = make.Shape
		local ring = Shape.tube(circle(1.85, 18), 0.2, { closed = true, sides = 5, colour = 0x7FE3FF })
		ring:Split(function(x, y)
			return math.sin(math.atan2(y, x) * 6)
		end, 0xFFFFFF)
		return toon(make, ring)
	end,
	-- Children cut out of one folded sheet, hand in hand.
	["flight/paperchild"] = function(make)
		local Shape = make.Shape
		local child = Shape.box(Vector3.new(1.1, 1.3, 0.12), { round = 0.05 })
		child:Add(Shape.ball(Vector3.new(1.1, 1.1, 0.14), 2), 0, 1.2, 0)
		child:Add(Shape.box(Vector3.new(3.4, 0.36, 0.12), { round = 0.05 }), 0, 0.4, 0)
		for _, side in { -1, 1 } do
			child:Add(
				Shape.box(Vector3.new(0.4, 1.3, 0.12), { round = 0.05 }):Turn(0, 0, side * 14),
				side * 0.42,
				-1.2,
				0
			)
		end
		return { neon(make, child:Paint(0xFFF6CC), 0.2) }
	end,

	-- ─── What stars and hoops wear while a rule is on ────────────────────────────────
	["flight/halo"] = function(make)
		local Shape = make.Shape
		local all = Shape.new()
		for index = 0, 5 do
			all:Add(
				Shape.slab(Shape.Outline.leaf(1.5, 1), 0.14, { colour = 0xFFFFFF })
					:Move(2.1, 0, -0.3)
					:Turn(0, 0, index * 60)
			)
		end
		return { neon(make, all, 0.12) }
	end,
}
