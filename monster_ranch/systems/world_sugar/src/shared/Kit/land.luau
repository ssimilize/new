--[[
	The land: a storey of cake for the king to stand on, ice-cream cones, lollipops, macaroons, a pudding hill, a castle of waffle, a
	slice of cake with a fall of chocolate, the biscuits of the floor, a piece of the rainbow the guard marches over, chocolate that
	falls, and a boat of waffle. Everything stands on y = 0 with its front to +z, but floor, rainbow and fall: they hang about their middle.
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Sweet = require(script.Parent.Parent.Sweet)

local TAU = 2 * math.pi

local TIER = { { 0, 22 }, { 27.6, 22 }, { 29.6, 21.2 }, { 30, 19.6 }, { 30.4, 1 }, { 30, 0 }, { 0, 0 } }

-- 60 wide, 22 high.
local function tier(make)
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 30.2, 0 }, { 30.2, 20.4, true }, { 28, 22 } },
		{ sides = 32, colour = Sweet.CHOC, open = true }
	):Outward()
	for _, y in { 5.4, 12.4 } do
		out:Split(function(_, at)
			return 1.2 - math.abs(at - y)
		end, function()
			return Sweet.CREAM
		end)
	end
	Sweet.lit(out, { deep = 0.45, calm = 0.8 })
	local cap = Sweet.icing(
		Shape,
		TIER,
		{ low = 32, long = 11, drips = 10, thick = 1.4, colour = Sweet.CREAM, rows = 4, seed = 5 }
	)
	Sweet.lit(cap, { deep = 0.55, calm = 0.85 })
	local more = Shape.new()
	for i = 0, 11 do
		local a = i / 12 * TAU
		if i % 2 == 0 then
			more:Add(
				Sweet.lit(
					Sweet.cream(Shape, 4, 5, { sides = 10, folds = 5, colour = 0xFFB7CC }),
					{ deep = 0.5 }
				),
				math.sin(a) * 25.4,
				22.8,
				math.cos(a) * 25.4
			)
		else
			more:Add(
				Sweet.lit(Shape.ball(4, 3):Paint(Sweet.CHERRY), { deep = 0.4 }),
				math.sin(a) * 25.4,
				24.6,
				math.cos(a) * 25.4
			)
		end
	end
	return Sweet.with(make, out:Add(cap), more)
end

-- ─── Near ───────────────────────────────────────────────────────────────────────────

-- Two scoops in a cone, 26 wide, 62 high, its tip at 0. The upper scoop has a face and dreams of winter.
local function cone(make)
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 0 }, { 1.4, 0.6 }, { 1.7, 2 }, { 0, 2 } },
		{ sides = 14, smooth = 1, colour = 0xB9722E }
	)
	out:Add(
		Shape.lathe(
			{ { 11, 29.4 }, { 12.8, 30, true }, { 13, 33.4, true }, { 0, 33.6 } },
			{ sides = 26, colour = Sweet.WAFFLE, open = true }
		):Outward()
	)
	out:Add(Sweet.waffle(Shape, function(u)
		return 11.7 - 10 * u, 30 - 28.4 * u
	end, 10, 6))
	Sweet.lit(out, { deep = 0.45, calm = 0.75 })
	local function scoop(size: number, colour: any, seed: number): any
		local ball = Shape.ball(size, 5):Paint(colour)
		ball:Lumps(size * 0.03, size * 0.3, seed)
		-- The frill where the scoop was pressed on.
		local frill = {}
		for i = 0, 13 do
			local a = i / 14 * TAU
			local r = size * (0.5 + 0.035 * math.sin(a * 5 + seed) + 0.02 * math.sin(a * 11))
			frill[i + 1] = { math.cos(a) * r, -size * 0.24 + math.sin(a * 7 + seed) * 0.5, math.sin(a) * r }
		end
		ball:Add(Shape.tube(frill, size * 0.075, { sides = 5, closed = true, smooth = 1, colour = colour }))
		return Sweet.lit(ball, { deep = 0.5, calm = 0.8 })
	end
	local more = Shape.new()
	more:Add(scoop(25, 0xA4E6CC, 1), 0, 39, 0)
	for i, p in { { -7, 4, 9 }, { 4, 6, 10 }, { 9, -1, 8 }, { -2, -1.4, 12.2 }, { -10.6, -2, 5 } } do
		more:Add(
			Shape.ball(Vector3.new(2.6, 2, 1.8), 2):Paint(Sweet.CHOC):Turn(0, 0, i * 40),
			p[1],
			39 + p[2],
			p[3]
		)
	end
	local top = scoop(21, 0xFFB4C8, 4):Move(0, 53, 0)
	Sweet.face(Shape, top, more, {
		size = 4.4,
		apart = 4,
		y = 54,
		eyes = "shut",
		mouth = "cat",
		wide = 3,
		low = 3.6,
		points = 24,
		cheek = 0xFF7C98,
		lift = 0.2,
	})
	local cap = Sweet.icing(
		Shape,
		{ { 0, 63.6 }, { 5, 62.6 }, { 8.6, 59.4 }, { 10.4, 55 }, { 10.4, 51 } },
		{ low = 7.4, long = 5, drips = 7, thick = 0.8, colour = Sweet.CHOC, rows = 3, seed = 2 }
	)
	more:Add(Sweet.lit(cap, { deep = 0.45, calm = 0.85 }))
	local wafer = Shape.box(Vector3.new(4.4, 15, 1.6), { round = 0.4, colour = Sweet.WAFFLE })
	more:Add(Sweet.lit(wafer, { deep = 0.4 }):Turn(0, 0, -26), 7.4, 65, -3)
	return Sweet.with(make, out:Add(top), more)
end

-- Three lollipops on a clod of cream, 46 high.
local function pops(make)
	local Shape = make.Shape
	local out = Sweet.lit(
		Shape.puff(
			{ { 0, 2, 0, 7 }, { -7, 1, 1, 5 }, { 7, 1, 0, 5.4 }, { 1, 1, 5, 4.6 } },
			{ detail = 5, blend = 0.18, colour = 0xFFF3EA }
		),
		{ deep = 0.55 }
	)
	local more = Shape.new()
	for i, p in
		{ { -9, 26, 0, 8.4, Sweet.ROSE }, { 2, 36, -2, 10, Sweet.MINT }, { 11.4, 20, 2, 6.6, Sweet.GOLD } }
	do
		out:Add(
			Shape.tube(
				{ { p[1] * 0.5, 2, p[3] }, { p[1], p[2], p[3] } },
				0.75,
				{ sides = 7, colour = 0xFFFFFF }
			)
		)
		local pop = Sweet.swirl(Shape, p[4], 3.4, p[5], 0xFFFFFF, if i == 2 then 5 else 4, 0.42)
		Sweet.lit(pop, { deep = 0.35, calm = 0.8 })
		if i == 2 then
			Sweet.face(Shape, pop, more, {
				size = 3.8,
				apart = 3.4,
				y = 1,
				iris = 0xF06A3A,
				mouth = "sing",
				wide = 3.2,
				low = 2.6,
				points = 16,
				lift = 0.15,
			})
			more:Move(p[1], p[2], p[3])
		end
		out:Add(pop, p[1], p[2], p[3])
	end
	return Sweet.with(make, out, more)
end

-- Four macaroons on top of each other, 30 wide, 46 high; the one in the middle feels the weight.
local function macaroons(make)
	local Shape = make.Shape
	local out = Shape.new()
	local more = Shape.new()
	for i, p in
		{ { 0, 0, Sweet.ROSE }, { 1.6, 11.4, Sweet.MINT }, { -1.4, 22.8, 0xFFD98A }, { 0.8, 34.2, 0xC9A6F2 } }
	do
		local size = 15 - i * 0.9
		local one = Shape.lathe({
			{ 0, 0 },
			{ size * 0.86, 0.4 },
			{ size, 2.6 },
			{ size * 0.97, 4.1, true },
			{ size * 0.86, 4.5 },
			{ size * 0.86, 6.5 },
			{ size * 0.97, 6.9, true },
			{ size, 8.4 },
			{ size * 0.84, 10.8 },
			{ 0, 11.4 },
		}, { sides = 24, smooth = 1, colour = p[3] })
		one:Paint(function(x, y, z, _, _, _, old)
			return if y > 4.2 and y < 6.8 and x * x + z * z < (size * 0.93) ^ 2 then Sweet.CREAM else old
		end)
		Sweet.lit(one, { deep = 0.45, calm = 0.8 })
		one:Move(p[1], p[2], 0)
		if i == 2 then
			Sweet.face(Shape, one, more, {
				size = 2.8,
				apart = 4.4,
				y = p[2] + 8.6,
				eyes = "happy",
				mouth = false,
				cheeks = false,
				points = 16,
				lift = 0.2,
			})
			for side = -1, 1, 2 do
				Sweet.on(
					one,
					Sweet.disc(Shape, 3, 1.8, Sweet.CHEEK, 12),
					p[1] + side * 7.4,
					p[2] + 8,
					more,
					0.2
				)
			end
		end
		out:Add(one)
	end
	return Sweet.with(make, out, more)
end

-- ─── Far ────────────────────────────────────────────────────────────────────────────

-- A hill of a pudding, 80 wide, 58 high, with cream on its head: asleep like every hill.
local function hill(make)
	local Shape = make.Shape
	local line =
		{ { 0, 50 }, { 18, 50 }, { 23, 48 }, { 26, 43 }, { 37, 6 }, { 38.6, 2 }, { 37, 0 }, { 0, 0 } }
	local out = Shape.lathe(
		{ { 0, 50 }, { 18, 50 }, { 23, 48 }, { 26, 43 }, { 37, 6 }, { 38.6, 2 }, { 37, 0 }, { 0, 0 } },
		{
			sides = 34,
			smooth = 1,
			colour = Sweet.CUSTARD,
		}
	)
	out:Paint(function(_, y)
		return Shape.Colour.mix(0xFFB942, 0xFFE08A, math.clamp(y / 44, 0, 1))
	end)
	Sweet.lit(out, { deep = 0.5, calm = 0.8 })
	local cap = Sweet.icing(
		Shape,
		line,
		{ low = 25, long = 20, drips = 9, thick = 1.8, colour = 0xB0581E, rows = 4, seed = 11 }
	)
	Sweet.lit(cap, { deep = 0.5, calm = 0.85 })
	local more = Shape.new()
	more:Add(Sweet.lit(Sweet.cream(Shape, 14, 14, { sides = 20 }), { deep = 0.5 }), 0, 50.6, 0)
	Sweet.face(Shape, out:Clone(), more, {
		size = 6,
		apart = 9,
		y = 21,
		eyes = "shut",
		mouth = "oh",
		wide = 4,
		low = 5,
		points = 16,
		cheek = 0xFF9A6E,
		lift = 0.3,
	})
	return Sweet.with(make, out:Add(cap), more)
end

-- The royal castle: walls of waffle, towers of biscuit, cones upside down for roofs, icing on every edge. 96 wide, 100 high.
local function castle(make)
	local Shape = make.Shape
	local out = Shape.new()
	local more = Shape.new()
	local function tower(x: number, z: number, r: number, high: number, roof: any, seed: number)
		local wall = Shape.lathe({
			{ r, 0 },
			{ r, high, true },
			{ r * 1.22, high + r * 0.5 },
			{ r * 1.22, high + r * 0.9, true },
			{ 0, high + r * 0.9 },
		}, { sides = 18, colour = 0xE8A860, open = true }):Outward()
		out:Add(Sweet.lit(wall, { deep = 0.5 }), x, 0, z)
		local top = high + r * 0.9
		local line = { { 0, r * 2.7 }, { r * 1.42, 0 }, { r * 1.42, -0.4 }, { r * 1.24, -r * 1.2 } }
		local cap = Sweet.waffle(Shape, function(u)
			return r * (0.04 + 1.36 * u), r * 2.7 * (0.97 - 0.97 * u)
		end, 7, 4)
		cap:Add(
			Shape.lathe({ { r * 1.4, 0 }, { 0, -0.1 } }, { sides = 16, colour = 0xB9722E, open = true })
				:Outward()
		)
		out:Add(Sweet.lit(cap, { deep = 0.5 }), x, top, z)
		local ice = Sweet.icing(Shape, line, {
			low = r * 1.5,
			long = r * 1.7,
			drips = 5,
			thick = r * 0.09,
			colour = roof,
			rows = 3,
			seed = seed,
		})
		more:Add(Sweet.lit(ice, { deep = 0.45 }), x, top, z)
		more:Add(Sweet.lit(Shape.ball(r * 0.62, 2):Paint(Sweet.CHERRY), { deep = 0.35 }), x, top + r * 2.9, z)
		-- Lit windows.
		for k = 0, 1 do
			local window = Sweet.round({
				{ -r * 0.2, 0 },
				{ r * 0.2, 0 },
				{ r * 0.2, r * 0.5 },
				{ 0, r * 0.74 },
				{ -r * 0.2, r * 0.5 },
			}, r * 0.1, 2)
			more:Add(
				Sweet.fill(Shape, Sweet.offset(window, r * 0.09), Sweet.CHOC),
				x,
				high * (0.5 + 0.32 * k),
				z + r + 0.1
			)
			more:Add(Sweet.fill(Shape, window, 0xFFE27A), x, high * (0.5 + 0.32 * k), z + r + 0.35)
		end
	end
	tower(0, -6, 14, 56, Sweet.ROSE, 1)
	tower(-31, 0, 10, 40, Sweet.MINT, 2)
	tower(31, 0, 10, 46, Sweet.CREAM, 3)
	tower(-15, 13, 7, 24, Sweet.CREAM, 4)
	tower(15, 13, 7, 24, Sweet.ROSE, 5)
	-- Walls, their tops of icing, a gate with a heart over it.
	local wall = Shape.box(Vector3.new(62, 22, 14), { round = 1, colour = Sweet.WAFFLE })
	out:Add(Sweet.lit(wall, { deep = 0.5 }), 0, 11, 2)
	more:Add(
		Sweet.lit(
			Shape.tube(
				{ { -30, 22.4, 8 }, { -10, 21.4, 9.4 }, { 10, 21.4, 9.4 }, { 30, 22.4, 8 } },
				2.2,
				{ sides = 7, smooth = 2, colour = Sweet.CREAM }
			),
			{ deep = 0.5 }
		)
	)
	local gate = Sweet.round({ { -6, 0 }, { 6, 0 }, { 6, 9 }, { 0, 14 }, { -6, 9 } }, 2.4, 3)
	more:Add(Sweet.fill(Shape, Sweet.offset(gate, 1.4), Sweet.CREAM), 0, 0.6, 9.2)
	more:Add(Sweet.fill(Shape, gate, Sweet.CHOC), 0, 0.6, 9.6)
	more:Add(Sweet.fill(Shape, Shape.Outline.heart(5, 16), Sweet.CHERRY), 0, 19.4, 11.4)
	-- It stands on a sponge.
	local ground = Shape.lathe(
		{ { 0, -14 }, { 40, -14, true }, { 50, -3 }, { 50, 0 }, { 0, 0 } },
		{ sides = 30, smooth = 1, colour = Sweet.SPONGE }
	)
	out:Add(Sweet.lit(ground, { deep = 0.5 }))
	local rim = Sweet.icing(
		Shape,
		{ { 0, 0.4 }, { 50, 0 }, { 50, -3 }, { 40, -14 } },
		{ low = 51, long = 9, drips = 10, thick = 1.6, colour = 0xFFA8C2, rows = 2, seed = 7 }
	)
	out:Add(Sweet.lit(rim, { deep = 0.5 }))
	return Sweet.with(make, out, more)
end

-- A slice of cake as large as a cliff, seen from its cut side, 84 wide, 64 high; chocolate runs down it, one drip is a waterfall.
local function cliff(make)
	local Shape = make.Shape
	local wedge = Sweet.round({ { -40, 14 }, { 38, 16 }, { 40, -26 }, { 30, -30 } }, 7, 3)
	local out = Shape.new()
	for i, p in
		{
			{ 0, 14, Sweet.SPONGE },
			{ 14, 3.6, Sweet.CREAM },
			{ 17.6, 14, 0xFFC98A },
			{ 31.6, 4, 0xF25A6A },
			{ 35.6, 14, Sweet.SPONGE },
		}
	do
		local layer = Shape.slab(
			if i % 2 == 0 then Sweet.offset(wedge, 0.7) else wedge,
			p[2],
			{ colour = p[3], round = 0.5, steps = 1 }
		)
		out:Add(layer:Turn(-90, 0, 0):Scale(1, 1, -1):Move(0, p[1] + p[2] / 2, 0))
	end
	out:Add(
		Shape.slab(Sweet.offset(wedge, 1.8), 6, { round = 1.6, steps = 2, colour = Sweet.MILK })
			:Turn(-90, 0, 0)
			:Scale(1, 1, -1)
			:Move(0, 52, 0)
	)
	-- Its back is a crust of rose icing.
	out:Add(
		Shape.tube(
			{ { 40, 4, 12 }, { 41, 26, -4 }, { 40, 50, 12 } },
			3,
			{ sides = 7, smooth = 2, colour = 0xFFA8C2 }
		)
	)
	Sweet.lit(out, { deep = 0.5, calm = 0.75 })
	local more = Shape.new()
	-- Drips over the edge, no two alike; the fifth never stops.
	for i, p in
		{
			{ -31, 5, 10 },
			{ -22, 4, 22 },
			{ -13, 5.4, 13 },
			{ -5, 3.6, 7 },
			{ 8, 11, 104 },
			{ 20, 4, 17 },
			{ 28, 5, 28 },
			{ 35, 3.4, 10 },
		}
	do
		local w, long = p[2], p[3]
		local line = {
			{ -w * 0.62, 2 },
			{ w * 0.62, 2 },
			{ w * 0.5, -long * 0.3 },
			{ w * 0.44, -long * 0.7 },
			{ w * 0.56, -long },
			{ 0, -long - w * 0.5 },
			{ -w * 0.56, -long },
			{ -w * 0.44, -long * 0.7 },
			{ -w * 0.5, -long * 0.3 },
		}
		local drip =
			Shape.slab(Shape.Outline.smooth(line, 2), 2.4, { puff = 1.4, rings = 2, colour = Sweet.MILK })
		-- A shine along its left side.
		drip:Paint(function(x, _, z, _, _, _, old)
			return if z > 0
				then Shape.Colour.mix(old, 0xE0A878, math.clamp(1 - math.abs(x / w + 0.2) * 5, 0, 1) * 0.8)
				else old
		end)
		more:Add(Sweet.lit(drip, { deep = 0.4, calm = 0.85 }), p[1], 52, 17 + (if i == 5 then 1 else 0))
	end
	for i, p in { { -22, 7 }, { 0, 8 }, { 24, 9 } } do
		more:Add(
			Sweet.lit(Sweet.cream(Shape, p[2], p[2] * 1.3, { sides = 15, folds = 5 }), { deep = 0.5 }),
			p[1],
			54,
			-4 - i * 2
		)
	end
	more:Add(Sweet.lit(Shape.ball(Vector3.new(9, 11, 9), 4):Paint(Sweet.CHERRY), { deep = 0.4 }), 0, 68, -6)
	return Sweet.with(make, out, more)
end

-- ─── The floor ──────────────────────────────────────────────────────────────────────

-- A biscuit with chips of chocolate, 44 across, faces up and down.
local function cookie(make)
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, -4.6 }, { 18, -4.2 }, { 21.6, -1.6 }, { 22, 0.4 }, { 20.4, 3 }, { 0, 4.8 } },
		{
			sides = 32,
			smooth = 1,
			colour = 0xE8A860,
			wave = function(angle)
				return 1 + 0.014 * math.sin(angle * 5) + 0.01 * math.sin(angle * 9 + 1)
			end,
		}
	)
	out:Paint(function(x, _, z)
		return Shape.Colour.mix(
			0xF2BC74,
			0xC4783A,
			math.clamp(math.sqrt(x * x + z * z) / 22 * 1.6 - 0.85, 0, 1)
		)
	end)
	Sweet.lit(out, { deep = 0.35, calm = 0.75 })
	local more = Shape.new()
	for i = 0, 10 do
		local a, r = i * 2.4, 6 + 12 * ((i * 0.618) % 1)
		if r > 9 or i % 2 == 0 then
			for side = -1, 1, 2 do
				more:Add(
					Shape.ball(Vector3.new(4.4, 2.6, 3.8), 2):Paint(Sweet.CHOC):Turn(0, i * 50, 0),
					math.cos(a) * r,
					side * 4 - math.sign(side) * r * 0.03,
					math.sin(a) * r
				)
			end
		end
	end
	Sweet.lit(more, { deep = 0.4 })
	-- From below a face, happy to see somebody.
	for side = 0, 180, 180 do
		local mask = Shape.new()
		for s = -1, 1, 2 do
			mask:Add(Sweet.eye(Shape, 6.4, { iris = 0x8A4A24, points = 20 }), s * 5.6, 2.6, 0)
			mask:Add(Sweet.disc(Shape, 4.8, 2.8, Sweet.CHEEK, 14), s * 10, -2.4, 0)
		end
		local mouth = Sweet.bowl(Shape, 7, 5, Sweet.MOUTH, 16)
		mouth:Add(Sweet.disc(Shape, 4, 2.4, Sweet.TONGUE, 10), 0, -3.2, 0.15)
		mask:Add(mouth, 0, -1.6, 0)
		more:Add(mask:Turn(-90 + side, 0, 0):Move(0, if side == 0 then 5.4 else -5.4, 0))
	end
	return Sweet.with(make, out, more)
end

-- A doughnut with icing and sprinkles, 44 across.
local function doughnut(make)
	local Shape = make.Shape
	local ring = {}
	for i = 0, 25 do
		local a = i / 26 * TAU
		ring[i + 1] = { math.cos(a) * 14, 0, math.sin(a) * 14 }
	end
	local out = Shape.tube(ring, 7.6, { sides = 10, closed = true, smooth = 1, colour = 0xE9A65C })
	-- Icing above and below, its edge like a wave.
	for side = -1, 1, 2 do
		out:Split(function(x, y, z)
			local a = math.atan2(z, x)
			local far = math.sqrt(x * x + z * z)
			return side * y
				- 1.6
				- (if far > 14 then 1.3 * math.sin(a * 7 + side) + 0.7 * math.sin(a * 12) else 0)
		end, function()
			return if side < 0 then Sweet.ROSE else Sweet.CHOC
		end)
	end
	Sweet.lit(out, { deep = 0.4, calm = 0.75 })
	local more = Shape.new()
	for i = 0, 15 do
		local a, r = i * 2.4, 14 + 3.6 * math.sin(i * 1.7)
		for side = -1, 1, 2 do
			local y = 7.6 * math.sqrt(math.max(0, 1 - ((r - 14) / 7.6) ^ 2)) + 0.1
			more:Add(
				Sweet.sprinkle(
					Shape,
					3,
					0.95,
					({ Sweet.GOLD, Sweet.MINT, 0xFFFFFF, Sweet.BLUE, Sweet.CHERRY })[i % 5 + 1]
				)
					:Turn(0, i * 77, 0),
				math.cos(a) * r,
				side * y,
				math.sin(a) * r
			)
		end
	end
	return Sweet.with(make, out, more)
end

-- What is left of a biscuit when somebody flew through: its rim, with marks of teeth all along the inside.
local function cookie_open(make)
	local Shape = make.Shape
	local out = Shape.new()
	local outer, inner = {}, {}
	for i = 0, 47 do
		local a = i / 48 * TAU
		local r = 22 * (1 + 0.014 * math.sin(a * 5) + 0.01 * math.sin(a * 9 + 1))
		local bite = 16.4 + 1.9 * math.abs(math.sin(a * 5.5))
		outer[i + 1] = { math.cos(a) * r, math.sin(a) * r }
		inner[i + 1] = { math.cos(a) * bite, math.sin(a) * bite }
	end
	local tint, crumb = Shape.Colour.of(0xE0A05A), Shape.Colour.of(0xFFDCA0)
	local rows = {}
	for k, p in
		{ { outer, 0.94, -4 }, { outer, 1, 0 }, { outer, 0.94, 4 }, { inner, 1, 4.4 }, { inner, 1, -4.4 } }
	do
		rows[k] = {}
		for i, q in p[1] do
			rows[k][i] = out:Vertex(q[1] * p[2], p[3], q[2] * p[2])
		end
	end
	for k = 1, 5 do
		local low, high = rows[k], rows[k % 5 + 1]
		for i = 1, 48 do
			local n = i % 48 + 1
			out:Quad(low[i], high[i], high[n], low[n], if k == 4 then crumb else tint, 0.5, 0)
		end
	end
	Sweet.lit(out, { deep = 0.35, calm = 0.6 })
	local more = Shape.new()
	for i = 0, 8 do
		local a = i / 9 * TAU + 0.2
		for side = -1, 1, 2 do
			more:Add(
				Shape.ball(Vector3.new(3.4, 2.2, 3), 2):Paint(Sweet.CHOC):Turn(0, i * 50, 0),
				math.cos(a) * 19.4,
				side * 4.1,
				math.sin(a) * 19.4
			)
		end
	end
	return Sweet.with(make, out, Sweet.lit(more, { deep = 0.4 }))
end

-- ─── What the moments build with ────────────────────────────────────────────────────

-- A piece of the rainbow, 20 long (z), 26 wide, one marches on y = 0: wafer below, then three kinds of icing.
local function rainbow(make)
	local Shape = make.Shape
	local out = Shape.new()
	for i, colour in { Sweet.ROSE, Sweet.CREAM, 0x8FE0C0, Sweet.GOLD } do
		out:Add(
			Shape.box(Vector3.new(26 - (i - 1) * 0.8, 4.4, 20.6), { colour = colour }),
			0,
			-2.2 - (i - 1) * 4.2,
			0
		)
	end
	return Sweet.with(make, Sweet.lit(out, { deep = 0.3 }))
end

-- Chocolate that falls: a piece 104 long (y), 34 wide, the front (+z) three broad folds with a shine on each. Its ends fit on each other.
local function fall(make)
	local Shape = make.Shape
	local out = Shape.new()
	local rows, count, many = {}, 16, 6
	local function skin(u: number, y: number): (number, number)
		local w = y / 104 * TAU
		local a = math.pi * u
		return -math.cos(a) * 17 * (1 + 0.05 * math.sin(w)),
			math.sin(a) * 5 + 1.7 * math.sin(a) * math.cos(u * TAU * 3 + 0.5 * math.sin(w))
	end
	for row = 0, many do
		local y = -52 + 104 * row / many
		rows[row] = {}
		for i = 0, count do
			local x, z = skin(i / count, y)
			rows[row][i] = out:Vertex(x, y, z)
		end
	end
	-- Streams of lighter and darker milk chocolate, a back that nobody praises.
	local tint, light, back = Shape.Colour.of(0xB4683C), Shape.Colour.of(0xD08A58), Shape.Colour.of(0x7A3F22)
	for row = 1, many do
		for i = 1, count do
			local stream = (i + (row % 2)) % 5 == 2
			out:Quad(
				rows[row - 1][i - 1],
				rows[row - 1][i],
				rows[row][i],
				rows[row][i - 1],
				if stream then light else tint,
				0.6,
				0
			)
		end
		-- Its back is flat.
		out:Quad(rows[row - 1][count], rows[row - 1][0], rows[row][0], rows[row][count], back, 0.8, 0)
	end
	Sweet.lit(out, { deep = 0.35, calm = 0.8 })
	-- Banks of whipped cream.
	for side = -1, 1, 2 do
		local line = {}
		for row = 0, many do
			local y = -52 + 104 * row / many
			line[row + 1] = { side * (17.4 + 1.1 * math.cos(row * math.pi)), y, 1.4 }
		end
		out:Add(
			Sweet.lit(
				Shape.tube(line, 3.1, { sides = 6, smooth = 1, colour = Sweet.CREAM }),
				{ deep = 0.35, calm = 0.8 }
			)
		)
	end
	return Sweet.with(make, out:Plain("box"))
end

-- A boat: half a waffle, a biscuit for a sail. 26 long, its bow +z, one sits on y = 0.
local function boat(make)
	local Shape = make.Shape
	local out = Shape.new()
	local rows, sides = {}, 20
	for k, p in
		{
			{ 0.02, -7 },
			{ 0.55, -6.2 },
			{ 0.88, -3 },
			{ 1, 1.6 },
			{ 0.86, 1.8 },
			{ 0.74, -1.6 },
			{ 0.02, -2.4 },
		}
	do
		rows[k] = {}
		for i = 0, sides - 1 do
			local a = i / sides * TAU
			local z = math.cos(a)
			-- Pointed in front, round behind.
			local wide = math.sin(a) * 8 * (if z > 0 then 1 - 0.34 * z ^ 3 else 1)
			rows[k][i + 1] = out:Vertex(
				wide * p[1],
				p[2] + (if z > 0 then 2.6 * z ^ 3 * p[1] else 0.8 * z * z * p[1]),
				z * 13.4 * p[1]
			)
		end
	end
	for k = 2, #rows do
		for i = 1, sides do
			local n = i % sides + 1
			out:Quad(
				rows[k - 1][i],
				rows[k - 1][n],
				rows[k][n],
				rows[k][i],
				Shape.Colour.of(if k > 4 then 0xD08A48 else Sweet.WAFFLE),
				0.7,
				0
			)
		end
	end
	out:Paint(function(x, y, z, _, _, _, old)
		local u, v = (x + z) / 3.4 % 1, (x - z + y) / 3.4 % 1
		return if math.min(u, v) < 0.3 then Shape.Colour.mix(old, 0xA8601E, 0.6) else old
	end)
	Sweet.lit(out, { deep = 0.45 })
	-- Cream over the bow. No sail: whoever dives past sees the captain, not a square of cloth before him.
	local more = Shape.puff(
		{ { 0, 1.2, 9.4, 2.6 }, { -2.2, 0.8, 8, 1.9 }, { 2.2, 0.8, 8, 1.9 }, { 0, 3.4, 9, 1.4 } },
		{
			detail = 3,
			blend = 0.14,
			colour = Sweet.CREAM,
		}
	)
	Sweet.lit(more, { deep = 0.4 })
	return Sweet.with(make, out, more)
end

-- A blob of whipped cream in the air. 10 across.
local function dollop(make)
	local Shape = make.Shape
	local out = Shape.puff({
		{ 0, 0, 0, 3.8 },
		{ -3, 1.4, 0, 2 },
		{ 2.8, 2, 0.6, 1.8 },
		{ 1.6, -2.8, 0, 2 },
		{ -1.6, -2.4, 1, 1.7 },
	}, { detail = 4, blend = 0.14, colour = 0xFFFAF2 })
	return Sweet.with(make, Sweet.lit(out, { deep = 0.55, calm = 0.85 }))
end

return Far.Recipes({
	["sugar/tier"] = { landmark = true, make = tier },
	["sugar/cone"] = { landmark = true, make = cone },
	["sugar/pops"] = pops,
	["sugar/macaroons"] = macaroons,
	["sugar/hill"] = { landmark = true, make = hill },
	["sugar/castle"] = { landmark = true, make = castle },
	["sugar/cliff"] = { landmark = true, make = cliff },
	["sugar/cookie"] = { landmark = true, make = cookie },
	["sugar/doughnut"] = { landmark = true, make = doughnut },
	["sugar/cookie_open"] = { landmark = true, make = cookie_open },
	["sugar/rainbow"] = rainbow,
	["sugar/fall"] = fall,
	["sugar/boat"] = boat,
	["sugar/dollop"] = dollop,
}, {
	{ "sugar/cone", 0.02 },
	"sugar/pops",
	"sugar/macaroons",
	"sugar/hill",
	"sugar/cookie",
	{ "sugar/doughnut", 0.02 },
	"sugar/dollop",
}, {
	["sugar/tier"] = 0.004,
	["sugar/castle"] = 0.004,
	["sugar/cliff"] = 0.004,
	["sugar/cone"] = 0.003,
	["sugar/doughnut"] = 0.003,
	["sugar/pops"] = 0.003,
	["sugar/cookie"] = 0.003,
})
