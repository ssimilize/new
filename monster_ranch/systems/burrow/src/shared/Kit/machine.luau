-- The machine that stands still (tasks, kind machine): a fat kettle with a face and a trumpet on its head, asleep and awake; its cog, the
-- cobweb, the small hoop a kitten runs in, and three kinds of plates. All stand on y = 0 and look to +z; the cog and the hoop turn round z
-- and have their middle in the origin.
local Ink = require(game:GetService("ReplicatedStorage").Systems.WorldToon.Ink)

local V = Vector3.new
local COAT, BELLY, BAND, BRASS, WOOD = 0xFF8A5C, 0xFFE3B3, 0x3E4C8C, 0xFFC93C, 0xB5703F
local TEAL, PINK, WHITE = 0x38C4B4, 0xFF7FA6, 0xFFFFFF

local function kettle(awake: boolean): any
	return function(make)
		local Shape = make.Shape
		local body = Shape.lathe({
			{ 0, -2 },
			{ 8.6, -2 },
			{ 9.6, 0.6 },
			{ 10.6, 5 },
			{ 10.4, 9.5 },
			{ 8.6, 14.4 },
			{ 5.4, 17.2 },
			{ 0, 18.2 },
		}, { sides = 24, smooth = 1, colour = COAT })
		body:Split(function(x, y, z)
			return 1 - (x / 7.4) ^ 2 - ((y - 5.6) / 5) ^ 2 - (if z > 0 then 0 else 9)
		end, BELLY)
		body:Split(function(_, y)
			return 0.75 - math.abs(y - 14.2)
		end, BAND)
		-- a hoop of brass round its foot, with rivets, and two arms it folds over its belly
		body:Add(Shape.lathe({ { 9.4, 0.2 }, { 10.4, 0.5 }, { 10.5, 1.7 }, { 9.8, 2 } }, {
			sides = 24,
			smooth = 0,
			colour = BRASS,
		}))
		for n = 0, 9 do
			local a = math.rad(n * 36 + 18)
			body:Add(
				Shape.ball(V(0.9, 0.9, 0.9), 1):Paint(BAND):Minor(),
				math.sin(a) * 8.9,
				14.2,
				math.cos(a) * 8.9
			)
		end
		for _, side in { -1, 1 } do
			local up = if awake then 5.4 else -1.6
			body:Add(Shape.tube({
				{ side * 9.6, 9.6, 1 },
				{ side * 12.4, 9.2 + up * 0.5, 3 },
				{ side * (if awake then 13 else 8.6), 8 + up, 7.6 },
			}, 0.95, { sides = 7, smooth = 2, colour = BAND }))
			body:Add(
				Shape.ball(V(3, 3, 3), 2):Paint(WHITE),
				side * (if awake then 13 else 8.4),
				8 + up,
				if awake then 8 else 8.4
			)
			-- the two horns between which it sparks
			body:Add(
				Shape.tube(
					{ { side * 4.6, 16.4, 0 }, { side * 6.4, 19, 0 }, { side * 5.4, 21.6, 0 } },
					0.55,
					{
						sides = 6,
						smooth = 2,
						colour = BRASS,
					}
				)
			)
			body:Add(Shape.ball(V(2, 2, 2), 2):Paint(TEAL), side * 5.4, 22, 0)
		end
		-- the trumpet
		body:Add(Shape.lathe({
			{ 1.7, 17 },
			{ 1.5, 20 },
			{ 1.7, 22.4 },
			{ 3.4, 25 },
			{ 3.7, 25.4 },
			{ 3.1, 25.5 },
			{ 1.1, 22.6 },
			{ 0, 22.4 },
		}, { sides = 14, smooth = 1, colour = BRASS }))
		local pieces = make.Craft.toon(body, { unit = 10, line = 0.24, strokes = 0, shade = 0.2 })
		local face = Shape.new()
		for _, side in { -1, 1 } do
			if awake then
				face:Add(Ink.disc(Shape, 1.6, 2.2, Ink.INK, 12), side * 2.9, 0, 0)
				face:Add(Ink.disc(Shape, 0.6, 0.6, WHITE, 8), side * 2.9 + 0.35, 0.55, 0.12)
			else
				for i = -2, 2 do
					face:Add(
						Ink.disc(Shape, 0.55, 0.4, Ink.INK, 8),
						side * 2.9 + i * 0.5,
						-0.4 + 0.13 * i * i,
						0
					)
				end
			end
			face:Add(Ink.disc(Shape, 1.8, 1.1, Ink.CHEEK, 10):Turn(0, side * 24, 0), side * 4.9, -1.3, -0.75)
		end
		if awake then
			face:Add(Ink.mouth(Shape, 2.6, 1.5), 0, -0.9, 0.1)
		else
			face:Add(Ink.disc(Shape, 0.9, 1, 0x8C2F45, 10), 0, -1.5, 0.05)
		end
		pieces[1].shape:Add(face:Turn(-19, 0, 0), 0, 11.9, 9.95)
		return pieces
	end
end

local function cog(make)
	local Shape = make.Shape
	local rim = {}
	for n = 0, 9 do
		local a = n * math.pi / 5
		for _, at in { { -0.27, 4.3 }, { -0.17, 5.8 }, { 0.17, 5.8 }, { 0.27, 4.3 } } do
			table.insert(rim, { math.cos(a + at[1]) * at[2], math.sin(a + at[1]) * at[2] })
		end
	end
	local wheel = Shape.slab(rim, 1.6, { colour = TEAL })
	wheel:Split(function(x, y, z)
		return if math.abs(z) > 0.7 then 3 - math.sqrt(x * x + y * y) else -1
	end, 0x9CEBDD)
	for n = 0, 4 do
		local a = n * math.pi * 2 / 5
		wheel:Add(Shape.ball(V(1.3, 1.3, 0.7), 2):Paint(BAND), math.cos(a) * 2.1, math.sin(a) * 2.1, 0.8)
	end
	wheel:Add(Shape.ball(V(2.2, 2.2, 1.8), 2):Paint(BRASS), 0, 0, 0.7)
	return make.Craft.toon(wheel, { unit = 5, line = 0.2, strokes = 0, shade = 0.2 })
end

-- Threads from corner to corner, and somebody tiny who lives in it. 9 wide, its middle in the origin.
local function web(make)
	local Shape = make.Shape
	local net = Shape.new()
	local far = { 5.2, 4.2, 5, 4, 4.8, 4.4, 5.3 }
	local ends = {}
	for n, r in far do
		local a = (n - 1) / #far * math.pi * 2 + 0.3
		ends[n] = { math.cos(a), math.sin(a), r }
		net:Add(
			Shape.tube(
				{ { 0, 0, 0 }, { math.cos(a) * r, math.sin(a) * r, 0 } },
				0.11,
				{ sides = 4, colour = WHITE }
			)
		)
	end
	for _, share in { 0.32, 0.58, 0.84 } do
		for n, from in ends do
			local to = ends[n % #ends + 1]
			local x0, y0 = from[1] * from[3] * share, from[2] * from[3] * share
			local x1, y1 = to[1] * to[3] * share, to[2] * to[3] * share
			net:Add(Shape.tube({
				{ x0, y0, 0 },
				{ (x0 + x1) * 0.44, (y0 + y1) * 0.44, 0 },
				{ x1, y1, 0 },
			}, 0.09, { sides = 3, colour = WHITE }))
		end
	end
	local pieces = { make.Craft.piece(net, "SmoothPlastic", { transparency = 0.15 }) }
	local one = Shape.ball(V(1.5, 1.3, 1.2), 2):Paint(BAND):Move(1.2, -1, 0.4)
	for _, side in { -1, 1 } do
		one:Add(Ink.disc(Shape, 0.42, 0.5, WHITE, 8), 1.2 + side * 0.28, -0.9, 1.02)
		one:Add(Ink.disc(Shape, 0.2, 0.26, Ink.INK, 8), 1.2 + side * 0.28, -0.92, 1.06)
	end
	table.insert(pieces, make.Craft.piece(one, "SmoothPlastic"))
	return pieces
end

-- The hoop a kitten runs in: 8 across, 4 deep. It turns, its stand does not.
local function hoop(make)
	local Shape = make.Shape
	local ring = Shape.new()
	for _, z in { -1.9, 1.9 } do
		local line = {}
		for n = 0, 15 do
			local a = n * math.pi / 8
			line[n + 1] = { math.cos(a) * 4, math.sin(a) * 4, z }
		end
		ring:Add(Shape.tube(line, 0.32, { closed = true, sides = 5, smooth = 0, colour = PINK }))
	end
	for n = 0, 11 do
		local a = n * 30
		ring:Add(
			Shape.box(V(0.5, 1.3, 3.8), { colour = if n % 2 == 0 then BELLY else BRASS })
				:Move(4, 0, 0)
				:Turn(0, 0, a)
		)
	end
	return make.Craft.toon(ring, { unit = 4, line = 0.13, strokes = 0, shade = 0.18 })
end

local function stand(make)
	local Shape = make.Shape
	local feet = Shape.new()
	for _, side in { -1, 1 } do
		feet:Add(Shape.tube({ { side * 5.6, -0.6, -2.6 }, { side * 2, 2.8, -2.6 }, { 0, 4.4, -2.6 } }, 0.5, {
			sides = 6,
			smooth = 2,
			colour = WOOD,
		}))
	end
	feet:Add(Shape.ball(V(1.8, 1.8, 1.4), 2):Paint(BRASS), 0, 4.4, -2.6)
	return make.Craft.toon(feet, { unit = 4, line = 0.14, strokes = 0, shade = 0.2 })
end

-- What a plate lies in, 15 wide, and its pipe to the kettle behind it.
local function base(Shape: any, colour: any): any
	local foot = Shape.box(V(15, 2, 15), { round = 0.7, steps = 2, colour = colour }):Move(0, -0.75, 0)
	foot:Add(Shape.tube({ { 0, 0.3, -7 }, { 0, 0.9, -9.5 }, { 0, 0.3, -13 } }, 0.8, {
		sides = 7,
		smooth = 2,
		colour = BRASS,
	}))
	return foot
end

local function belt(make)
	local Shape = make.Shape
	local foot = base(Shape, BAND)
	for _, z in { -5.6, 5.6 } do
		foot:Add(Shape.tube({ { -6.6, 0.35, z }, { 6.6, 0.35, z } }, 0.7, { sides = 8, colour = BRASS }))
	end
	for _, side in { -1, 1 } do
		foot:Add(
			Shape.tube({ { side * 6.9, 0.3, -6 }, { side * 6.9, 1.3, 0 }, { side * 6.9, 0.3, 6 } }, 0.4, {
				sides = 6,
				smooth = 2,
				colour = PINK,
			})
		)
	end
	return make.Craft.toon(foot, { unit = 6, line = 0.2, strokes = 0, shade = 0.2 })
end

local function slat(make)
	local Shape = make.Shape
	local one = Shape.box(V(12.4, 0.5, 2), { round = 0.2, colour = BELLY })
	one:Split(function(x)
		return 1.4 - math.abs(x)
	end, COAT)
	return make.Craft.toon(one, { unit = 4, line = 0.12, strokes = 0, shade = 0.15 })
end

local function spring(make)
	local Shape = make.Shape
	local foot = base(Shape, WOOD)
	local coil = {}
	for n = 0, 14 do
		local a = n * math.pi / 3
		coil[n + 1] = { math.cos(a) * 4, 0.2 + n * 0.1, math.sin(a) * 4 }
	end
	foot:Add(Shape.tube(coil, 0.3, { sides = 4, colour = 0xB9C6DC }))
	return make.Craft.toon(foot, { unit = 6, line = 0.2, strokes = 0, shade = 0.2 })
end

local function cushion(make)
	local Shape = make.Shape
	local top = Shape.lathe(
		{ { 0, -0.5 }, { 5.8, -0.5 }, { 6.5, 0.1 }, { 6, 0.7 }, { 0, 0.9 } },
		{ sides = 20, smooth = 1, colour = PINK }
	)
	top:Split(function(x, y, z)
		local r = math.sqrt(x * x + z * z)
		return if y > 0.4 then 0.5 - math.abs(r - 4.2) else -1
	end, WHITE)
	return make.Craft.toon(top, { unit = 6, line = 0.18, strokes = 0, shade = 0.16 })
end

local function saucer(make)
	local Shape = make.Shape
	return make.Craft.toon(base(Shape, TEAL), { unit = 6, line = 0.2, strokes = 0, shade = 0.2 })
end

local function swirl(make)
	local Shape = make.Shape
	local top = Shape.lathe({ { 0, -0.3 }, { 6.3, -0.3 }, { 6.5, 0.1 }, { 6.2, 0.45 }, { 0, 0.6 } }, {
		sides = 24,
		smooth = 0,
		colour = BELLY,
	})
	top:Split(function(x, y, z)
		return if y > 0.35 then math.sin(math.atan2(z, x) * 4 + math.sqrt(x * x + z * z) * 0.55) - 0.1 else -1
	end, BRASS)
	return make.Craft.toon(top, { unit = 6, line = 0.18, strokes = 0, shade = 0.16 })
end

return {
	["toon/task_machine"] = { landmark = true, make = kettle(false) },
	["toon/task_machine_awake"] = { landmark = true, make = kettle(true) },
	["toon/task_machine_cog"] = cog,
	["toon/task_machine_web"] = web,
	["toon/task_machine_hoop"] = hoop,
	["toon/task_machine_stand"] = stand,
	["toon/task_machine_belt"] = belt,
	["toon/task_machine_slat"] = slat,
	["toon/task_machine_press"] = spring,
	["toon/task_machine_cushion"] = cushion,
	["toon/task_machine_disc"] = saucer,
	["toon/task_machine_swirl"] = swirl,
}
