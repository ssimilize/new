-- The twelve workplaces and what lies in front of them. Each place has a face, one part that moves (its name goes on: _sails, _stamp)
-- and is about 8 studs high, so that a horse works beside it, a kitten on it and a house behind it. Who moves what: Shared Places.luau.
-- How good it has to look: systems/decor/LOOK.md.
local Bits = require(game:GetService("ReplicatedStorage").Systems.Decor.Bits)

local V = Vector3.new
local GOLD, BARK, CREAM, INK = Bits.GOLD, Bits.BARK, Bits.CREAM, Bits.INK
local RED, BLUE, GREEN, PURPLE = 0xFF5A5F, 0x3FB4FF, 0x74DB4C, 0x9A6BFF
local GRASS, STONE, WHITE, PINK, ORANGE = 0x4FBF45, 0xB9C4D8, 0xFFFFFF, 0xFF9FD0, 0xFFA23A

local open = Bits.open

local function toon(make, shape, extra, options)
	local o = options or {}
	o.unit, o.strokes, o.shine, o.line = o.unit or 5, 0, o.shine or false, o.line or 0.15
	if o.trim ~= false then
		Bits.trim(shape, o.floor)
	end
	local pieces = make.Craft.toon(shape, o)
	if extra then
		pieces[1].shape:Add(extra)
	end
	return pieces
end

local function meadow(Shape, into, list)
	for i, at in list do
		into:Add(Bits.tuft(Shape, at[3], GRASS, 5, i * 1.3), at[1], 0, at[2])
		if at[4] then
			into:Add(Bits.flower(Shape, at[3] * 0.9, at[4]):Turn(24, 0, 0), at[1], at[3] * 0.8, at[2] + 0.2)
		end
	end
	return into
end

local function plank(Shape, x, y, z, colour)
	return Shape.box(V(x, y, z), { round = math.min(x, y, z) * 0.35, steps = 1, colour = colour or BARK })
end

-- A crescent like a banana, asleep, two studs high.
local function moon(Shape, colour)
	local line = {}
	for i = 0, 8 do
		local a = math.rad(60 + i * 30)
		line[i + 1] = { 0.75 * math.cos(a), 0.95 * math.sin(a), 0 }
	end
	return Shape.tube(line, function(t)
		return 0.08 + 0.42 * math.sin(math.pi * t)
	end, { sides = 8, smooth = 1, cap = "round", colour = colour })
end

local function ball(Shape, x, y, z, colour, detail)
	return Shape.ball(V(x, y, z), detail or 3):Soft(180):Paint(colour)
end

-- A carrot looking out of the earth with its leaves.
local function carrot(Shape, size)
	local out =
		open(Shape, { { 0, -0.7 }, { 0.42, 0.1 }, { 0.5, 0.5 }, { 0.22, 0.75 }, { 0, 0.78 } }, ORANGE, 9)
	out:Add(Bits.tuft(Shape, 1.1, GRASS, 5, 2), 0, 0.7, 0)
	return out:Scale(size)
end

local function landmark(make)
	return { landmark = true, make = make }
end

return {
	-- ─── Garden: a planter that laughs; what grows in it pops up ──
	["toon/work_garden"] = landmark(function(make)
		local Shape = make.Shape
		local box = Shape.box(V(9.4, 2.7, 6), { round = 0.8, steps = 2, colour = 0xE79A55 }):Move(0, 1.4, 0)
		box:Split(function(_, y)
			return y - 2.15
		end, 0xF7BE7C)
		box:Add(Shape.box(V(8.2, 0.6, 4.8), { round = 0.25, steps = 1, colour = 0x7A4B33 }):Move(0, 2.62, 0))
		for _, side in { -1, 1 } do -- corner posts with round heads
			for _, front in { -1, 1 } do
				box:Add(
					open(Shape, { { 0.62, 0 }, { 0.55, 3 }, { 0.72, 3.2 }, { 0, 3.7 } }, BARK, 10),
					side * 4.4,
					0,
					front * 2.7
				)
			end
		end
		-- A watering can hangs at the back on a hook.
		local can = open(Shape, { { 0.9, 0 }, { 0.72, 1.4 }, { 0.8, 1.5 } }, BLUE, 12)
		can:Add(
			Shape.tube(
				{ { 0.7, 0.5, 0 }, { 1.5, 1.1, 0 }, { 1.8, 1.7, 0 } },
				0.2,
				{ sides = 6, smooth = 1, colour = BLUE }
			)
		)
		box:Add(can, 5.9, 0, 0.6)
		local face =
			Bits.on(box, Bits.face(Shape, 2.6, { mood = "laugh", iris = GREEN }), 0, 1.75, Shape.new())
		meadow(
			Shape,
			face,
			{ { 5, 3, 1, PINK }, { -5.2, 2.6, 1.2, WHITE }, { -5.2, -2.4, 1 }, { 3, 3.7, 0.8 } }
		)
		return toon(make, box, face, { unit = 7, floor = 0.05 })
	end),
	["toon/work_garden_plants"] = function(make)
		local Shape = make.Shape
		local plants = Shape.new()
		for index, at in
			{ { -3, -1.2 }, { -1, -1.4 }, { 1, -1.2 }, { 3, -1.3 }, { -2, 0.9 }, { 0, 1 }, { 2, 0.9 } }
		do
			plants:Add(
				carrot(Shape, 1 + 0.2 * math.sin(index * 2.1)):Turn(0, index * 50, 8 * math.sin(index * 3)),
				at[1],
				0.1,
				at[2]
			)
		end
		return toon(make, plants, nil, { line = 0.08, trim = false })
	end,

	-- ─── Mill: a round fellow in a red hat ──
	["toon/work_mill"] = landmark(function(make)
		local Shape = make.Shape
		local body =
			open(Shape, { { 3.4, 0 }, { 3.5, 0.6 }, { 2.9, 2.6 }, { 2.35, 5.2 }, { 2.5, 5.9 } }, CREAM, 22)
		body:Split(function(_, y)
			return 0.9 - y
		end, STONE)
		body:Add(
			Bits.pot(
				Shape,
				{ { 0, 9 }, { 0.5, 8.6 }, { 1.7, 7.1 }, { 3.2, 5.7 }, { 2.9, 5.35 }, { 0, 5.6 } },
				RED,
				22,
				{ smooth = 1 }
			)
		)
		body:Add(ball(Shape, 0.9, 0.9, 0.9, GOLD), 0, 9.1, 0)
		local small = Shape.new()
		Bits.on(body, Bits.disc(Shape, 1.9, 2.6, BARK, 18), 0, 1.5, small, 0.06) -- the door
		Bits.on(body, Bits.disc(Shape, 0.3, 0.3, GOLD, 8), 0.55, 1.5, small, 0.16)
		Bits.on(body, Bits.face(Shape, 2.2, { mood = "smile", iris = BLUE }), 0, 3.9, small)
		meadow(
			Shape,
			small,
			{ { 3.4, 1.6, 1, GOLD }, { -3.5, 1.2, 1.1 }, { -2.6, 2.7, 0.8, PINK }, { 2.4, 2.9, 0.8 } }
		)
		return toon(make, body, small, { unit = 6, floor = 0.05 })
	end),
	["toon/work_mill_sails"] = function(make)
		local Shape = make.Shape
		local cross = Shape.ball(V(1.1, 1.1, 0.8), 2):Paint(GOLD)
		local cloth = Shape.new()
		Bits.around(4, function(a, i)
			local turn = math.deg(a)
			cross:Add(plank(Shape, 0.34, 3.7, 0.3):Move(0, 1.85, 0):Turn(0, 0, turn))
			cloth:Add(
				Shape.box(
					V(1.5, 2.3, 0.2),
					{ round = 0.09, steps = 1, colour = if i % 2 == 0 then WHITE else PINK }
				)
					:Move(0.72, 2.4, 0.05)
					:Turn(0, 0, turn)
			)
		end)
		return toon(make, cross:Add(cloth), nil, { line = 0.1, trim = false })
	end,

	-- ─── Fetching post: a saddled cart and a rope that catches ──
	["toon/work_fetch"] = landmark(function(make)
		local Shape = make.Shape
		local post = Shape.tube(
			{ { -3, 0, -1 }, { -3.1, 3, -1 }, { -2.8, 6, -1 }, { -1.4, 7.6, -1 }, { 0.2, 7, -1 } },
			0.55,
			{ sides = 9, smooth = 2, cap = "round", colour = BARK }
		)
		post:Add(ball(Shape, 1.9, 1.7, 1.7, GOLD), -3, 0.5, -1)
		-- The cart, half full of wool.
		post:Add(Shape.box(V(5, 1.5, 3.4), { round = 0.4, steps = 1, colour = BLUE }), 1.6, 1.9, 0.3)
		post:Add(
			Shape.puff(
				{ { 0.3, 2.8, 0.2, 1.2 }, { 1.9, 3, 0.5, 1.35 }, { 3.1, 2.7, 0, 1.05 } },
				{ detail = 3, blend = 0.3, colour = CREAM }
			)
		)
		for _, x in { 0.1, 3.1 } do
			post:Add(
				Shape.tube(
					{ { 0, 0, -0.2 }, { 0, 0, 0.25 } },
					1.1,
					{ sides = 16, cap = "flat", colour = RED }
				),
				x,
				1.1,
				2.15
			)
			post:Add(ball(Shape, 0.7, 0.7, 0.5, GOLD, 2), x, 1.1, 2.5)
		end
		local small = Shape.new()
		Bits.on(post, Bits.face(Shape, 1.5, { mood = "grin" }), 1.6, 2.2, small)
		meadow(Shape, small, { { -4, 0.2, 1.2, GOLD }, { -2, 0.4, 0.8 }, { 4.6, -0.6, 1 } })
		return toon(make, post, small, { unit = 6, floor = 0.05 })
	end),
	["toon/work_fetch_rope"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 15 do
			local a = i / 16 * 2 * math.pi
			points[i + 1] = { math.cos(a) * 1.6, -2.4 + math.sin(a) * 1.6, 0.12 * math.sin(a * 2) }
		end
		local rope = Shape.tube(points, 0.24, { sides = 6, closed = true, colour = GOLD })
		rope:Add(Shape.tube({ { 0, 0, 0 }, { 0.1, -0.8, 0 } }, 0.2, { sides = 6, colour = GOLD }))
		rope:Add(ball(Shape, 0.7, 0.6, 0.6, RED, 2), 0, -0.8, 0)
		return toon(make, rope, nil, { line = 0.09, trim = false })
	end,

	-- ─── Collector: a plant with a mouth like a trumpet that swallows stardust ──
	["toon/work_collector"] = landmark(function(make)
		local Shape = make.Shape
		local pot = Bits.pot(
			Shape,
			{ { 2, 0 }, { 2.9, 1.2 }, { 2.7, 2.3 }, { 3, 2.7 }, { 2.6, 3 }, { 0, 2.8 } },
			PURPLE,
			20,
			{ smooth = 1 }
		)
		pot:Split(function(_, y)
			return y - 2.35
		end, GOLD)
		pot:Add(
			Shape.tube({ { 0, 2.6, 0 }, { -0.5, 3.8, -0.8 }, { 0, 5, -0.7 }, { 0, 5.9, 0.2 } }, function(t)
				return 0.8 + 0.25 * t
			end, { sides = 10, smooth = 2, colour = GREEN })
		)
		local horn = open(Shape, {
			{ 0.95, -0.3 },
			{ 1.3, 0.8 },
			{ 2.3, 1.8 },
			{ 3.3, 2.3 },
			{ 3.25, 2.55 },
			{ 2.1, 2.1 },
			{ 0.6, 0.6 },
			{ 0, 0.5 },
		}, PINK, 22)
		pot:Add(horn:Turn(48, 0, 0), 0, 5.6, 0.1)
		for _, side in { -1, 1 } do -- leaves like arms
			pot:Add(ball(Shape, 2.6, 0.5, 1.2, GREEN):Turn(0, 0, side * 28), side * 1.7, 4.1, -0.5)
		end
		local small = Shape.new()
		Bits.on(pot, Bits.face(Shape, 2.1, { mood = "wow", iris = PURPLE }), 0, 1.45, small)
		meadow(Shape, small, { { 2.9, 1.4, 1 }, { -2.9, 1.2, 0.9, WHITE } })
		return toon(make, pot, small, { unit = 6, floor = 0.05 })
	end),
	["toon/work_collector_swirl"] = function(make)
		local Shape = make.Shape
		local arms = Shape.new()
		Bits.around(3, function(a, i)
			local points = {}
			for k = 0, 6 do
				local b, r = a + k * 0.42, 0.25 + k * 0.3
				points[k + 1] = { math.cos(b) * r, math.sin(b) * r, 0.05 * k }
			end
			arms:Add(Shape.tube(points, function(t)
				return 0.28 * (1 - 0.6 * t)
			end, { sides = 6, smooth = 1, cap = "round", colour = if i % 2 == 0 then GOLD else 0xFFF1A8 }))
		end)
		return { make.Craft.lamp(arms, { depth = 0.25 }) }
	end,

	-- ─── Post: a letter box that wants to fly ──
	["toon/work_post"] = landmark(function(make)
		local Shape = make.Shape
		local box = Shape.tube(
			{ { 0, 0, 0 }, { 0.15, 1.4, 0 }, { 0, 2.9, 0 } },
			0.55,
			{ sides = 9, smooth = 1, colour = BARK }
		)
		local arch = {}
		for i = 0, 12 do
			local a = math.pi * i / 12
			arch[i + 1] = { math.cos(a) * 2.2, 1.5 + math.sin(a) * 1.7 }
		end
		table.insert(arch, { -2.2, -0.6 })
		table.insert(arch, { 2.2, -0.6 })
		box:Add(Shape.slab(arch, 4.4, { round = 0.35, steps = 1, colour = RED }), 0, 3.4, 0)
		box:Add(plank(Shape, 3.2, 0.5, 0.5, GOLD), 0, 4.1, 2.25)
		local small = Shape.new()
		for _, side in { -1, 1 } do -- small wings of paper
			for i = 0, 2 do
				box:Add(
					ball(Shape, 2.1 - 0.35 * i, 0.4, 0.95, WHITE):Turn(0, 0, side * (30 - 24 * i)),
					side * (3 - 0.12 * i),
					5.1 - 0.55 * i,
					-0.4
				)
			end
		end
		Bits.on(box, Bits.face(Shape, 2.3, { mood = "smile", iris = 0x35C6A0 }), 0, 5.35, small)
		meadow(Shape, small, { { 0.9, 0.5, 1, GOLD }, { -0.9, 0.3, 1.1 }, { 0.2, -0.9, 0.9 } })
		return toon(make, box, small, { unit = 5, floor = 0.05 })
	end),
	["toon/work_post_parcel"] = function(make)
		local Shape = make.Shape
		local parcel = Shape.box(V(1.9, 1.5, 1.6), { round = 0.25, steps = 1, colour = 0xE7B27A })
		parcel:Add(Shape.box(V(0.4, 1.58, 1.68), { round = 0.05, steps = 1, colour = RED }))
		local air = open(Shape, { { 0, 0 }, { 0.3, 0.2 }, { 1.25, 1.5 }, { 1.2, 2.5 }, { 0, 3.2 } }, BLUE, 16)
		parcel:Add(air, 0, 2.2, 0)
		parcel:Add(
			Shape.tube({ { 0, 0.7, 0 }, { 0.12, 1.5, 0 }, { 0, 2.3, 0 } }, 0.1, { sides = 4, colour = INK })
		)
		return toon(make, parcel, nil, { line = 0.1, shine = true, trim = false })
	end,

	-- ─── Oven: opens its mouth wide ──
	["toon/work_oven"] = landmark(function(make)
		local Shape = make.Shape
		local dome = Bits.pot(
			Shape,
			{ { 0, 6 }, { 2, 5.6 }, { 3.6, 4 }, { 4.1, 2 }, { 4, 0.9 }, { 4.4, 0.7 }, { 4.4, 0 } },
			0xFF9A5C,
			24,
			{ smooth = 1 }
		)
		dome:Split(function(_, y)
			return 0.82 - y
		end, STONE)
		dome:Add(
			open(
				Shape,
				{ { 0.75, 4.6 }, { 0.65, 7.1 }, { 0.95, 7.2 }, { 0.95, 7.8 }, { 0.6, 7.8 } },
				STONE,
				12
			),
			1.7,
			0,
			-1.4
		)
		-- The lips: an arch of stones around the mouth.
		local small = Shape.new()
		for i = 0, 6 do
			local a = math.pi * i / 6
			local x, y = math.cos(a) * 2, 1.2 + math.sin(a) * 1.75
			local z = dome:Front(x, y) or 3.6
			dome:Add(ball(Shape, 1.05, 1, 0.9, if i % 2 == 0 then CREAM else STONE, 2), x, y, z)
		end
		Bits.on(dome, Bits.disc(Shape, 3.5, 3.1, 0x4A2430, 22), 0, 1.75, small, 0.08)
		for _, side in { -1, 1 } do
			Bits.on(
				dome,
				Bits.eye(Shape, 1.35, { look = { 0, -0.6 }, iris = 0xC2453A }),
				side * 1.05,
				4.25,
				small,
				0.1
			)
			Bits.on(dome, Bits.disc(Shape, 0.9, 0.55, Bits.CHEEK, 12), side * 2.45, 3.35, small, 0.09)
		end
		meadow(Shape, small, { { 4.2, 1.8, 1 }, { -4.2, 1.6, 1.1, WHITE } })
		return toon(make, dome, small, { unit = 7, floor = 0.05 })
	end),
	["toon/work_oven_fire"] = function(make)
		local Shape = make.Shape
		local fire = Shape.new()
		for i, at in { { -0.8, 1.1, ORANGE }, { 0, 1.7, GOLD }, { 0.8, 1.2, ORANGE } } do
			fire:Add(
				open(
					Shape,
					{ { 0.35, 0 }, { 0.55, at[2] * 0.35 }, { 0.3, at[2] * 0.7 }, { 0, at[2] } },
					at[3],
					8
				):Bend(18 * (i - 2), 90),
				at[1],
				0,
				0
			)
		end
		return { make.Craft.lamp(fire, { depth = 0.35 }) }
	end,

	-- ─── Press: a sleepy weight between two posts; it wakes when it falls ──
	["toon/work_press"] = landmark(function(make)
		local Shape = make.Shape
		local frame = Shape.box(V(8, 1.5, 5), { round = 0.45, steps = 1, colour = STONE }):Move(0, 0.75, 0)
		frame:Add(Shape.box(V(4.4, 0.7, 3.8), { round = 0.2, steps = 1, colour = 0x7F8DA8 }), 0, 1.7, 0)
		for _, side in { -1, 1 } do
			frame:Add(
				open(Shape, { { 0.8, 1.2 }, { 0.55, 2.2 }, { 0.55, 7.2 }, { 0.8, 7.6 } }, BLUE, 12),
				side * 3.1,
				0,
				0
			)
			frame:Add(ball(Shape, 1.6, 1.4, 1.6, GOLD), side * 3.1, 8.5, 0)
		end
		frame:Add(plank(Shape, 7.6, 1.1, 1.6, BLUE), 0, 7.6, 0)
		local small = meadow(Shape, Shape.new(), { { 4.2, 2, 1 }, { -4.2, 2.1, 1.1, PINK } })
		for _, x in { -2.8, -1.4, 0, 1.4, 2.8 } do -- a painted warning: stripes
			small:Add(
				Shape.slab(
					{ { -0.5, -0.4 }, { 0.1, -0.4 }, { 0.5, 0.4 }, { -0.1, 0.4 } },
					0.06,
					{ colour = GOLD }
				),
				x,
				0.8,
				2.53
			)
		end
		return toon(make, frame, small, { unit = 6, floor = 0.05 })
	end),
	["toon/work_press_stamp"] = function(make)
		local Shape = make.Shape
		local stamp = Shape.box(V(4, 2.5, 3.4), { round = 0.7, steps = 2, colour = RED }):Move(0, 1.3, 0)
		stamp:Split(function(_, y)
			return 0.55 - y
		end, 0xB93A45)
		stamp:Add(plank(Shape, 0.9, 3, 0.9, STONE), 0, 3.6, 0)
		local face = Bits.on(stamp, Bits.face(Shape, 2.2, { mood = "grump" }), 0, 1.6, Shape.new())
		return toon(make, stamp, face, { unit = 4, trim = false })
	end,

	-- ─── Dye tub ──
	["toon/work_dye"] = landmark(function(make)
		local Shape = make.Shape
		local tub = Bits.pot(Shape, {
			{ 0, 0.9 },
			{ 3, 0.9 },
			{ 3.6, 1.3 },
			{ 4, 3.9 },
			{ 4.35, 4.2 },
			{ 3.7, 4.3, true },
			{ 3.5, 3.5 },
			{ 0, 3.3 },
		}, 0xF3B071, 24, { smooth = 1 })
		tub:Split(function(_, y)
			return math.max(0.18 - math.abs(y - 1.9), 0.18 - math.abs(y - 3.4))
		end, 0x7F8DA8)
		Bits.around(3, function(a)
			tub:Add(ball(Shape, 1.4, 1.5, 1.4, BARK), math.cos(a) * 2.5, 0.5, math.sin(a) * 2.5)
		end, 0.5)
		local small =
			Bits.on(tub, Bits.face(Shape, 2.4, { mood = "tongue", iris = PURPLE }), 0, 2.65, Shape.new())
		-- What ran over the rim, in three colours.
		for i, at in { { -2.4, PURPLE }, { 2.3, PINK }, { 3.2, BLUE } } do
			Bits.on(tub, Bits.disc(Shape, 0.7, 1.2 + 0.3 * i, at[2], 12), at[1], 3.6, small, 0.08)
		end
		meadow(Shape, small, { { 3.6, 1.8, 1 }, { -3.8, 1.4, 1, GOLD } })
		return toon(make, tub, small, { unit = 6, floor = 0.05, trim = false })
	end),
	["toon/work_dye_soup"] = function(make)
		local Shape = make.Shape
		local soup = open(Shape, { { 3.45, 0 }, { 3.3, 0.35 }, { 2, 0.45 }, { 0, 0.4 } }, WHITE, 20)
		for i, at in { { -1.4, 0.8, 1.1 }, { 1.5, 0.5, 0.8 }, { 0.2, -1.4, 1.3 }, { -0.4, 1.9, 0.6 } } do
			soup:Add(
				ball(Shape, at[3], at[3], at[3], if i % 2 == 0 then 0xF2F2FF else WHITE, 2),
				at[1],
				0.5,
				at[2]
			)
		end
		return toon(make, soup, nil, { line = 0.06, shine = true, trim = false })
	end,
	["toon/work_dye_paddle"] = function(make)
		local Shape = make.Shape
		local stick = Shape.tube(
			{ { 0, -0.6, 0 }, { 0.05, 2.5, 0 }, { 0, 5, 0 } },
			0.24,
			{ sides = 7, smooth = 1, cap = "round", colour = BARK }
		)
		stick:Add(ball(Shape, 0.8, 0.7, 0.8, RED, 2), 0, 5.1, 0)
		return toon(make, stick, nil, { line = 0.09, trim = false })
	end,

	-- ─── Rain: a cloud on a leash ──
	["toon/work_rain"] = landmark(function(make)
		local Shape = make.Shape
		local base = open(
			Shape,
			{ { 2.2, 0 }, { 2.4, 0.6 }, { 2.05, 2.6 }, { 2.3, 2.9 }, { 1.9, 2.9 }, { 1.8, 2.4 }, { 0, 2.3 } },
			BARK,
			18
		)
		base:Split(function(_, y)
			return math.max(0.16 - math.abs(y - 0.8), 0.16 - math.abs(y - 2.2))
		end, GOLD)
		base:Add(open(Shape, { { 1.85, 2.3 }, { 0, 2.55 } }, BLUE, 16)) -- it is full of water
		base:Add(
			Shape.tube(
				{ { -2.9, 0, -0.6 }, { -3.2, 3, -0.7 }, { -2.6, 5.6, -0.6 }, { -1.2, 6.2, -0.3 } },
				0.35,
				{ sides = 8, smooth = 2, cap = "round", colour = GREEN }
			)
		)
		local small = Bits.on(base, Bits.face(Shape, 1.8, { mood = "smile" }), 0, 1.5, Shape.new())
		meadow(Shape, small, { { -3.1, 0.2, 1.2, WHITE }, { 2.3, 1.2, 1, BLUE }, { 1.2, 2.3, 0.8 } })
		return toon(make, base, small, { unit = 5, floor = 0.05, trim = false })
	end),
	["toon/work_rain_cloud"] = landmark(function(make)
		local Shape = make.Shape
		local cloud = Shape.puff({
			{ 0, 0.3, 0, 1.8 },
			{ -1.9, -0.1, 0, 1.3 },
			{ 1.9, -0.1, 0, 1.35 },
			{ 0.9, 1.2, -0.3, 1.2 },
			{ -0.8, 1, -0.2, 1.1 },
		}, { detail = 4, blend = 0.3, colour = 0xEAF4FF })
		cloud:Split(function(_, y)
			return -y - 0.75
		end, 0xA9D3FF)
		local face = Bits.on(cloud, Bits.face(Shape, 2, { mood = "sleep" }), 0, 0.3, Shape.new())
		return toon(make, cloud, face, { unit = 5, trim = false })
	end),

	-- ─── Dynamo: a wheel to run in, and a lamp that shows who runs ──
	["toon/work_dynamo"] = landmark(function(make)
		local Shape = make.Shape
		local stand = Shape.box(V(8, 1, 3.6), { round = 0.4, steps = 1, colour = 0x7F8DA8 }):Move(0, 0.5, 0)
		for _, front in { -1, 1 } do
			for _, side in { -1, 1 } do
				stand:Add(
					Shape.tube(
						{ { side * 2.6, 0.6, front * 1.5 }, { 0, 4.1, front * 1.5 } },
						0.32,
						{ sides = 8, cap = "round", colour = RED }
					)
				)
			end
			if front < 0 then
				stand:Add(ball(Shape, 1.2, 1.2, 0.7, GOLD), 0, 4.1, -1.6)
			end
		end
		-- The lamp stands beside the wheel on a coil.
		stand:Add(open(Shape, { { 0.8, 0.8 }, { 0.7, 3.9 }, { 0.95, 4.2 } }, STONE, 12), 4.6, 0, 0)
		for i = 0, 2 do
			stand:Add(
				open(Shape, { { 0.8, 0 }, { 1.05, 0.28 }, { 0.8, 0.56 } }, ORANGE, 12),
				4.6,
				1.3 + i * 0.8,
				0
			)
		end
		-- The hub in front stands still and looks out of the wheel.
		stand:Add(ball(Shape, 3, 2.8, 1.1, GOLD), 0, 4.1, 1.7)
		local small = Bits.on(stand, Bits.face(Shape, 2, { mood = "grin" }), 0, 4.2, Shape.new())
		meadow(Shape, small, { { -4.2, 1.2, 1, GOLD }, { 5.4, 1, 0.9 } })
		return toon(make, stand, small, { unit = 5, floor = 0.05, trim = false })
	end),
	["toon/work_dynamo_wheel"] = landmark(function(make)
		local Shape = make.Shape
		local wheel = Shape.new()
		for _, front in { -1, 1 } do
			local ring = {}
			for i = 0, 15 do
				local a = i / 16 * 2 * math.pi
				ring[i + 1] = { math.cos(a) * 3, math.sin(a) * 3, front }
			end
			wheel:Add(
				Shape.tube(
					ring,
					0.28,
					{ sides = 6, closed = true, colour = if front > 0 then GOLD else ORANGE }
				)
			)
		end
		Bits.around(12, function(a, i)
			wheel:Add(
				Shape.box(V(0.3, 0.55, 2.2), { colour = if i % 2 == 0 then CREAM else PINK })
					:Turn(0, 0, math.deg(a)),
				math.cos(a) * 3,
				math.sin(a) * 3,
				0
			)
		end)
		for i = 0, 2 do -- spokes at the back only, so that one sees who runs
			wheel:Add(plank(Shape, 5.8, 0.28, 0.28, ORANGE):Turn(0, 0, i * 60), 0, 0, -1)
		end
		return toon(make, wheel, nil, { line = 0.1, trim = false })
	end),
	["toon/work_dynamo_bulb"] = function(make)
		local Shape = make.Shape
		local bulb = Bits.pot(
			Shape,
			{ { 0.6, 0 }, { 0.75, 0.6 }, { 1.4, 1.6 }, { 1.25, 2.6 }, { 0, 3.2 } },
			0xFFE27A,
			18,
			{ smooth = 1 }
		)
		return { make.Craft.lamp(bulb, { depth = 0.3, spot = 0.7 }) }
	end,

	-- ─── Copier: what goes in on the left comes out twice on the right ──
	["toon/work_copier"] = landmark(function(make)
		local Shape = make.Shape
		local box = Shape.box(V(5.4, 4.2, 4), { round = 0.9, steps = 2, colour = 0x35C6A0 }):Move(0, 2.7, 0)
		box:Split(function(_, y)
			return 1.5 - y
		end, 0x23967A)
		box:Add(
			open(Shape, { { 0.7, 0 }, { 0.6, 0.9 }, { 1.6, 2 }, { 1.45, 2.1 }, { 0.5, 1 } }, GOLD, 16):Turn(
				0,
				0,
				38
			),
			-2.4,
			3.7,
			0
		) -- the funnel
		for i = 0, 1 do -- two mouths with a slide on the right
			box:Add(Shape.sheet(1.5, 2.6, {
				cells = { 4, 3 },
				thick = 0.3,
				colour = GOLD,
				at = function(u, v)
					return 2.4 + v * 2.2,
						2.5 - 1.7 * v ^ 1.4 + 0.5 * (2 * u - 1) ^ 2,
						(u - 0.5) * 1.5 - 0.95 + i * 1.9
				end,
			}))
		end
		for i, side in { -1, 1 } do -- twin aerials
			box:Add(
				Shape.tube(
					{ { side * 0.9, 4.6, 0 }, { side * 1.1, 5.8, 0 }, { side * 1.7, 6.7, 0 } },
					0.2,
					{ sides = 6, smooth = 1, colour = INK }
				)
			)
			box:Add(ball(Shape, 0.9, 0.9, 0.9, if i == 1 then PINK else BLUE), side * 1.8, 6.9, 0)
		end
		for _, x in { -1.8, 1.8 } do
			box:Add(ball(Shape, 1.3, 1.2, 2.6, INK, 2), x, 0.5, 0)
		end
		local small = Bits.on(box, Bits.face(Shape, 2.4, { mood = "cat", iris = PINK }), 0, 3.1, Shape.new())
		meadow(Shape, small, { { -3.2, 1.6, 1, PINK }, { -2.7, 1.9, 1, PINK }, { 3.4, -1.6, 0.9 } })
		return toon(make, box, small, { unit = 5, floor = 0.05 })
	end),
	["toon/work_copier_light"] = function(make)
		local Shape = make.Shape
		local lamp = Bits.pot(
			Shape,
			{ { 1.1, 0 }, { 1.2, 0.5 }, { 0.8, 1.2 }, { 0, 1.5 } },
			PINK,
			16,
			{ smooth = 1 }
		)
		return { make.Craft.lamp(lamp, { depth = 0.3 }) }
	end,

	-- ─── Call tower: a horn one hears in all the land ──
	["toon/work_tower"] = landmark(function(make)
		local Shape = make.Shape
		local tower = Shape.new()
		for _, x in { -1, 1 } do
			for _, z in { -1, 1 } do
				tower:Add(
					Shape.tube(
						{ { x * 2.5, 0, z * 2.5 }, { x * 1.7, 6, z * 1.7 } },
						0.38,
						{ sides = 8, cap = "round", colour = BARK }
					)
				)
			end
		end
		tower:Add(Shape.box(V(4.8, 0.6, 4.8), { round = 0.25, steps = 1, colour = GOLD }), 0, 5.9, 0)
		tower:Add(plank(Shape, 5, 0.45, 0.4), 0, 3, 2.25)
		for i = 1, 5 do -- the ladder
			tower:Add(plank(Shape, 1.6, 0.3, 0.35, CREAM), 0, i * 1.05, 2.9 - i * 0.15)
		end
		local board = Shape.box(V(3.4, 2, 0.5), { round = 0.24, steps = 1, colour = RED }):Move(0, 4.4, 2.35)
		tower:Add(board)
		local small = Bits.face(Shape, 1.7, { mood = "laugh", iris = BLUE }):Move(0, 4.45, 2.72)
		meadow(Shape, small, { { 2.7, 2.6, 1, GOLD }, { -2.7, 2.7, 1.1 }, { -2.7, -2.4, 0.9 } })
		return toon(make, tower, small, { unit = 6, floor = 0.05 })
	end),
	["toon/work_tower_horn"] = function(make)
		local Shape = make.Shape
		local horn = open(Shape, {
			{ 0, -1.7 },
			{ 0.42, -1.6 },
			{ 0.5, 0 },
			{ 0.9, 1.3 },
			{ 2.1, 2.5 },
			{ 2.05, 2.7 },
			{ 0.8, 1.6 },
			{ 0, 1 },
		}, GOLD, 20)
		horn:Turn(78, 0, 0)
		horn:Add(open(Shape, { { 0.8, -1.5 }, { 0.4, -0.9 }, { 0.4, 0 } }, BARK, 10))
		return toon(make, horn, nil, { line = 0.12, shine = true, trim = false })
	end,

	-- ─── What lies in front: one of it is one heap ──
	["toon/good_fruit"] = function(make)
		local Shape = make.Shape
		local crate = Shape.box(V(2.2, 1.2, 1.7), { round = 0.2, steps = 1, colour = 0xE79A55 })
			:Move(0, 0.6, 0)
		for i, x in { -0.65, 0, 0.65 } do
			crate:Add(carrot(Shape, 0.75):Turn(0, i * 70, (i - 2) * 14), x, 1.1, 0.1 * (i % 2))
		end
		return toon(make, crate, nil, { line = 0.08, floor = 0.02 })
	end,
	["toon/good_flour"] = function(make)
		local Shape = make.Shape
		local sack = Bits.pot(
			Shape,
			{ { 0.8, 0 }, { 1.05, 0.6 }, { 0.85, 1.5 }, { 0.4, 1.85 }, { 0.7, 2.3 }, { 0, 2.1 } },
			CREAM,
			14,
			{ smooth = 1 }
		)
		sack:Add(
			Shape.tube(
				{ { -0.45, 1.85, 0 }, { 0, 1.85, 0.45 }, { 0.45, 1.85, 0 }, { 0, 1.85, -0.45 } },
				0.12,
				{ sides = 5, closed = true, smooth = 1, colour = RED }
			)
		)
		local mark = Bits.on(sack, Bits.badge(Shape, "heart", 0.8, RED, 0.08), 0, 0.95, Shape.new())
		return toon(make, sack, mark, { line = 0.08, floor = 0.02 })
	end,
	["toon/good_bale"] = function(make)
		local Shape = make.Shape
		local bale = Shape.puff(
			{ { -0.5, 0.75, 0, 0.75 }, { 0.5, 0.75, 0, 0.75 }, { 0, 1.1, 0.1, 0.7 } },
			{ detail = 3, blend = 0.3, colour = WHITE }
		)
		for _, x in { -0.45, 0.45 } do
			bale:Add(Shape.box(V(0.22, 1.7, 1.62), { round = 0.1, steps = 1, colour = BLUE }), x, 0.8, 0)
		end
		return toon(make, bale:Flat(0), nil, { line = 0.08 })
	end,
	["toon/good_star"] = function(make)
		local Shape = make.Shape
		local jar = open(
			Shape,
			{ { 0.8, 0 }, { 0.95, 0.4 }, { 0.9, 1.3 }, { 0.6, 1.6 }, { 0.75, 1.75 }, { 0.7, 2 }, { 0, 2.05 } },
			0xCDEBFF,
			14
		)
		jar:Split(function(_, y)
			return y - 1.62
		end, BARK)
		local stars = Shape.new()
		for i, at in { { -0.35, 0.5 }, { 0.32, 0.6 }, { 0, 1.1 } } do
			Bits.on(jar, Bits.badge(Shape, "star", 0.62, GOLD, 0.1):Turn(0, 0, i * 25), at[1], at[2], stars)
		end
		return toon(make, jar, stars, { line = 0.08, shine = true })
	end,
	["toon/good_stone"] = function(make)
		local Shape = make.Shape
		local pile = Shape.new()
		for i, at in { { -0.62, 0.55, 0.1, RED }, { 0.62, 0.55, -0.1, GOLD }, { 0, 1.65, 0, GREEN } } do
			pile:Add(
				Shape.box(V(1.1, 1.1, 1.1), { round = 0.18, steps = 1, colour = at[4] }):Turn(0, i * 17, 0),
				at[1],
				at[2],
				at[3]
			)
		end
		return toon(make, pile, nil, { line = 0.08 })
	end,

	-- What somebody at work has in mind: a cloud, flat like a picture, two puffs below it. Front +z; what floats before it is a real work.
	["toon/work_thought"] = function(make)
		local Shape = make.Shape
		local cloud = Shape.new()
		for _, puff in
			{
				{ 0, 0, 3.1 },
				{ -2.2, -0.3, 2.2 },
				{ 2.2, -0.3, 2.2 },
				{ -1.1, 1.5, 2.1 },
				{ 1.3, 1.4, 2 },
				{ 0.5, -3.7, 0.75 },
				{ -0.1, -5, 0.45 },
			}
		do
			cloud:Add(
				Shape.ball(Vector3.new(2 * puff[3], 2 * puff[3], 0.7), 2):Paint(0xFFFDF4),
				puff[1],
				puff[2],
				0
			)
		end
		return { make.Craft.piece(cloud, "SmoothPlastic") }
	end,

	-- The washing line at the gate: two crooked posts and the string between them, as shared Client Line.luau has its curve.
	["toon/work_line"] = function(make)
		local Shape = make.Shape
		local posts, string = Shape.new(), {}
		for _, side in { -1, 1 } do
			posts:Add(Shape.tube({
				{ side * 8.9, 0, 0 },
				{ side * 9.1, 3.4, 0.1 },
				{ side * 8.7, 6.9, 0 },
			}, function(t)
				return 0.36 - 0.1 * t
			end, { sides = 8, smooth = 1, cap = "round", colour = BARK }))
			posts:Add(ball(Shape, 0.8, 0.8, 0.8, if side < 0 then RED else BLUE, 2), side * 8.7, 7.1, 0)
			posts:Add(Bits.pebble(Shape, 1.3, STONE, side + 3), side * 9.3, 0, 0.5)
		end
		for i = 0, 8 do
			local x = -8.6 + i * 2.15
			string[i + 1] = { x, 6.4 - 1.3 * (1 - (x / 8.6) ^ 2), 0 }
		end
		posts:Add(Shape.tube(string, 0.07, { sides = 5, smooth = 1, colour = CREAM }))
		return toon(
			make,
			posts,
			meadow(Shape, Shape.new(), { { -9.6, 0.8, 1.2, PINK }, { 9.5, 0.9, 1.1, GOLD } }),
			{ line = 0.08 }
		)
	end,
	["toon/work_peg"] = function(make)
		local Shape = make.Shape
		local peg = plank(Shape, 0.2, 0.75, 0.3, GOLD):Move(0, -0.12, 0)
		return { make.Craft.piece(peg:Add(ball(Shape, 0.3, 0.3, 0.36, RED, 1), 0, 0.08, 0), "SmoothPlastic") }
	end,

	-- The lantern that says good night: a shepherd's crook, a moon hangs from it. The moon is a piece of its own, dull or lit.
	["toon/work_lantern"] = function(make)
		local Shape = make.Shape
		local crook = Shape.tube({
			{ 0, 0, 0 },
			{ -0.15, 3.2, 0 },
			{ 0, 6.6, 0 },
			{ 0.55, 7.8, 0 },
			{ 1.4, 7.7, 0 },
			{ 1.55, 6.9, 0 },
		}, function(t)
			return 0.3 - 0.13 * t
		end, { sides = 8, smooth = 2, cap = "round", colour = BARK })
		crook:Add(Bits.pebble(Shape, 1.5, STONE, 5), 0.2, 0, 0.3)
		return toon(
			make,
			crook,
			meadow(Shape, Shape.new(), { { -0.7, 0.5, 1.1, WHITE }, { 0.9, 0.7, 0.9 } }),
			{ line = 0.08 }
		)
	end,
	["toon/work_moon"] = function(make)
		return { make.Craft.piece(moon(make.Shape, 0xC9C4D8), "SmoothPlastic") }
	end,
	["toon/work_moon_lit"] = function(make)
		return { make.Craft.lamp(moon(make.Shape, 0xFFE27A), { depth = 0.25 }) }
	end,
}
