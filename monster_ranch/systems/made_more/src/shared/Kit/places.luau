-- The five workplaces that are not open yet: collector, rain cloud, dynamo, copier and call tower, each with its moving parts. They
-- belong to systems/work (names, sizes and who moves what: its Shared Places.luau) and are drawn here because one system may
-- have 60,000 triangles a world.
local Bits = require(game:GetService("ReplicatedStorage").Systems.Decor.Bits)

local V = Vector3.new
local GOLD, BARK, CREAM, INK = Bits.GOLD, Bits.BARK, Bits.CREAM, Bits.INK
local BLUE, GREEN, PURPLE = 0x3FB4FF, 0x74DB4C, 0x9A6BFF
local GRASS, STONE, WHITE, PINK, ORANGE = 0x4FBF45, 0xB9C4D8, 0xFFFFFF, 0xFF9FD0, 0xFFA23A
local RED = 0xFF5A5F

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

local function ball(Shape, x, y, z, colour, detail)
	return Shape.ball(V(x, y, z), detail or 3):Soft(180):Paint(colour)
end

local function landmark(make)
	return { landmark = true, make = make }
end

return {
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
}
