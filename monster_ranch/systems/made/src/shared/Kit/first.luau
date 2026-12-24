-- What garden, mill and oven make (content/Works): four each. Things for the hand are drawn 2 to 3 studs high, great ones 8: whoever
-- puts them somewhere gives them their size. All look to +z and stand on 0.
local Bits = require(game:GetService("ReplicatedStorage").Systems.Decor.Bits)

local V = Vector3.new
local GOLD, BARK, CREAM, INK = Bits.GOLD, Bits.BARK, Bits.CREAM, Bits.INK
local RED, BLUE, GREEN, PURPLE = 0xFF5A5F, 0x3FB4FF, 0x74DB4C, 0x9A6BFF
local LEAF, WHITE, PINK, ORANGE = 0x4FBF45, 0xFFFFFF, 0xFF9FD0, 0xFFA23A
local CRUST, ICING = 0xE8A555, 0xFFE3F0

local function toon(make, shape, extra, unit, line)
	local pieces = make.Craft.toon(
		Bits.trim(shape),
		{ unit = unit or 3, strokes = 0, shine = false, line = line or 0.1 }
	)
	if extra then
		pieces[1].shape:Add(extra)
	end
	return pieces
end

local function ball(Shape, x, y, z, colour, detail)
	return Shape.ball(V(x, y, z), detail or 2):Soft(180):Paint(colour)
end

-- Icing that runs down over an edge: a round slab with drops of different length at height y.
-- Icing that runs down over an edge at height y: one skirt whose hem hangs in drops.
local function icing(Shape, into, radius, y, colour, drops)
	local hem = Shape.lathe({
		{ 0, 0.26 },
		{ radius * 0.9, 0.26 },
		{ radius * 1.06, 0 },
		{ radius * 1.07, -0.3 },
		{ radius * 1.0, -0.42 },
	}, {
		sides = drops * 2,
		colour = colour,
	})
	hem:Warp(function(x, h, z)
		if h < -0.2 then
			local a = math.atan2(z, x) * drops
			h -= math.max(0, math.cos(a)) * (0.45 + 0.35 * math.sin(math.floor(a / 6.283 + 0.5) * 2.4))
		end
		return x, h, z
	end)
	into:Add(hem, 0, y, 0)
end

local function window(Shape, size)
	local out = Bits.disc(Shape, size * 1.3, size * 1.3, WHITE, 12)
	out:Add(Bits.disc(Shape, size, size, 0xFFD968, 12), 0, 0, 0.05)
	out:Add(Shape.box(V(size, size * 0.12, 0.05), { colour = WHITE }), 0, 0, 0.09)
	out:Add(Shape.box(V(size * 0.12, size, 0.05), { colour = WHITE }), 0, 0, 0.09)
	return out
end

local function great(make)
	return { landmark = true, make = make }
end

return {
	-- ─── Garden ──
	["toon/made_flower"] = function(make)
		local Shape = make.Shape
		local flower = Shape.tube(
			{ { -0.5, 0, 0 }, { 0, 0.5, 0 }, { 0.15, 1.1, 0 }, { 0, 1.7, 0 } },
			0.13,
			{ sides = 6, smooth = 2, cap = "round", colour = LEAF }
		)
		flower:Add(ball(Shape, 1, 0.16, 0.45, GREEN, 1):Turn(0, 0, 28), 0.55, 0.95, 0)
		Bits.around(6, function(a, i)
			flower:Add(
				ball(Shape, 1.05, 0.72, 0.26, if i % 2 == 0 then PINK else 0xFFC4E4, 1):Turn(
					0,
					0,
					math.deg(a)
				),
				math.cos(a) * 0.72,
				2.3 + math.sin(a) * 0.72,
				0
			)
		end)
		flower:Add(ball(Shape, 1.05, 1.05, 0.6, GOLD), 0, 2.3, 0.12)
		local small = Bits.on(flower, Bits.face(Shape, 0.72, { mood = "smile" }), 0, 2.3, Shape.new())
		return toon(make, flower, small, 2, 0.07)
	end,

	["toon/made_fruit"] = function(make)
		local Shape = make.Shape
		local basket = Bits.open(
			Shape,
			{ { 0.8, 0 }, { 1.05, 0.3 }, { 1.3, 1.1 }, { 1.42, 1.2 }, { 1.2, 1.3 }, { 0, 1.1 } },
			0xD99A55,
			16
		)
		basket:Split(function(x, y, z)
			return math.sin(math.atan2(z, x) * 8 + math.floor(y * 3.2) * math.pi) - 0.1
		end, 0xB9773C)
		local arch = {}
		for i = 0, 8 do
			local a = math.pi * i / 8
			arch[i + 1] = { math.cos(a) * 1.25, 1.1 + math.sin(a) * 1.6, 0 }
		end
		basket:Add(Shape.tube(arch, 0.12, { sides = 5, colour = 0xB9773C }))
		basket:Add(ball(Shape, 1.1, 1.05, 1.1, RED), -0.5, 1.5, 0.3)
		basket:Add(ball(Shape, 1, 0.95, 1, ORANGE), 0.55, 1.45, 0.35)
		basket:Add(ball(Shape, 1.05, 1, 1.05, PURPLE), 0.1, 1.5, -0.5)
		basket:Add(ball(Shape, 0.55, 0.12, 0.3, GREEN, 1):Turn(0, 30, 24), -0.3, 2.1, 0.3)
		local small = Bits.on(basket, Bits.face(Shape, 0.7, { mood = "laugh" }), -0.5, 1.55, Shape.new())
		return toon(make, basket, small, 2, 0.08)
	end,

	-- Coiled up like a sleeping snake, its head a leaf bud with closed eyes.
	["toon/made_beanstalk"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 18 do
			local a, up = i / 18 * 2.1 * 2 * math.pi, i / 18
			local r = 2.7 * (1 - 0.62 * up)
			points[i + 1] = { math.cos(a) * r, 0.75 + up * 4.4, math.sin(a) * r }
		end
		table.insert(points, { 0.2, 6.2, 0.7 })
		table.insert(points, { 0, 6.9, 1.2 })
		local stalk = Shape.tube(points, function(t)
			return 0.78 - 0.26 * t
		end, { sides = 6, smooth = 1, cap = "round", colour = GREEN })
		stalk:Split(function(x, y, z)
			return math.sin(math.atan2(z, x) * 5 + y * 1.4) - 0.8
		end, LEAF)
		for i, at in { { 2.9, 1.4, 0.6 }, { -2.5, 2.4, 1.2 }, { 1.6, 3.7, 1.6 }, { -1.5, 4.6, 0.2 } } do
			stalk:Add(
				ball(Shape, 2.1, 0.3, 1.2, if i % 2 == 0 then LEAF else 0x97EE6B, 1):Turn(
					0,
					-math.deg(math.atan2(at[3], at[1])),
					26
				),
				at[1] * 1.18,
				at[2] + 0.35,
				at[3] * 1.18
			)
		end
		stalk:Add(ball(Shape, 2.3, 1.9, 1.8, 0x97EE6B, 2), 0, 7.1, 1.5)
		stalk:Add(ball(Shape, 0.3, 1.3, 0.7, LEAF, 1):Turn(0, 0, 26), -0.5, 8.2, 1.2)
		stalk:Add(ball(Shape, 0.3, 1.3, 0.7, LEAF, 1):Turn(0, 0, -26), 0.5, 8.2, 1.2)
		local small = Bits.on(stalk, Bits.face(Shape, 1.5, { mood = "sleep" }), 0, 7.1, Shape.new())
		return toon(make, stalk, small, 5, 0.14)
	end,

	["toon/made_pumpkin"] = great(function(make)
		local Shape = make.Shape
		local pumpkin = ball(Shape, 6.4, 6.6, 6.4, 0xF07F22, 3):Move(0, 3.4, 0)
		Bits.around(8, function(a)
			pumpkin:Add(
				Shape.ball(V(4, 6.9, 3.5), 3, 2.3):Soft(180):Paint(ORANGE):Turn(0, -math.deg(a), 0),
				math.cos(a) * 2.35,
				3.4,
				math.sin(a) * 2.35
			)
		end, math.pi / 8)
		pumpkin:Add(
			Shape.tube({ { 0, 6.3, 0 }, { 0.15, 7.4, 0 }, { 0.9, 8.3, 0.1 }, { 1.7, 8.2, 0.1 } }, function(t)
				return 0.75 - 0.3 * t
			end, { sides = 8, smooth = 2, cap = "round", colour = 0x5FA83E })
		)
		pumpkin:Add(ball(Shape, 3, 0.35, 1.9, GREEN):Turn(0, 30, -14), -1.5, 7, 0.6)
		pumpkin:Flat(0)
		local small = Shape.new()
		-- The door between two ribs, two lit windows above it like eyes, a stoop
		small:Add(Bits.arch(Shape, 2.3, 3, 0.3, BARK), 0, 0, 3.95)
		small:Add(Bits.arch(Shape, 1.8, 2.6, 0.3, 0xC98A4B), 0, 0, 4.08)
		small:Add(ball(Shape, 0.3, 0.3, 0.3, GOLD, 1), 0.55, 1.3, 4.3)
		small:Add(ball(Shape, 2.9, 0.5, 1.5, 0xD9C7A8), 0, 0.1, 4.4)
		for _, side in { -1, 1 } do
			small:Add(window(Shape, 1.35):Turn(-10, side * 20, 0), side * 1.65, 4.45, 3.75)
			small:Add(
				Bits.disc(Shape, 0.7, 0.45, Bits.CHEEK, 10):Turn(0, side * 34, 0),
				side * 2.5,
				2.9,
				3.62
			)
			small:Add(Bits.tuft(Shape, 1.1, LEAF, 5, side + 2), side * 3.2, 0, 3)
		end
		return toon(make, pumpkin, small, 6, 0.16)
	end),

	-- ─── Mill ──
	["toon/made_pinwheel"] = function(make)
		local Shape = make.Shape
		local stick = Shape.tube(
			{ { 0, 0, 0 }, { 0, 2, 0 } },
			0.1,
			{ sides = 6, cap = "round", colour = BARK }
		)
		return toon(make, stick:Add(ball(Shape, 0.3, 0.3, 0.3, GOLD, 1), 0, 2, 0), nil, 2, 0.06)
	end,
	-- Turns about z; its middle is the origin, on the stick at { 0, 2, 0.2 }.
	["toon/made_pinwheel_top"] = function(make)
		local Shape = make.Shape
		local top = ball(Shape, 0.42, 0.42, 0.3, GOLD):Move(0, 0, 0.12)
		for i, colour in { RED, GOLD, BLUE, GREEN } do
			local sail = Shape.slab({ { 0, 0 }, { 1.05, 0.1 }, { 1.05, 0.62 }, { 0.52, 0.95 } }, 0.1, {
				colour = colour,
			})
			sail:Add(
				Shape.slab({ { 0.05, 0.02 }, { 1.05, 0.62 }, { 0.52, 0.95 } }, 0.08, { colour = WHITE }),
				0,
				0,
				0.08
			)
			top:Add(sail:Turn(0, 0, i * 90))
		end
		return toon(make, top, nil, 2, 0.06)
	end,

	["toon/made_leaves"] = function(make)
		local Shape = make.Shape
		local leaf = Shape.new()
		for side = -1, 1, 2 do
			leaf:Add(
				Shape.ball(V(1.5, 0.22, 3), 2, 2)
					:Soft(180)
					:Paint(if side < 0 then GREEN else 0x97EE6B)
					:Turn(0, 0, side * 16),
				side * 0.62,
				1.1,
				0
			)
		end
		leaf:Add(
			Shape.tube(
				{ { 0, 0.95, -2 }, { 0, 1, 0 }, { 0, 1.15, 1.5 } },
				0.11,
				{ sides = 5, smooth = 2, cap = "round", colour = LEAF }
			)
		)
		-- the handle one hangs on
		leaf:Add(
			Shape.tube(
				{ { -0.8, 0.9, 0.1 }, { -0.5, 0.1, 0.1 }, { 0.5, 0.1, 0.1 }, { 0.8, 0.9, 0.1 } },
				0.09,
				{ sides = 5, smooth = 1, colour = BARK }
			)
		)
		return toon(make, leaf, nil, 2, 0.07)
	end,

	-- Two boards with a laughing belly between them; it blows out of its nose.
	["toon/made_bellows"] = function(make)
		local Shape = make.Shape
		local folds = {}
		for i = 0, 5 do
			table.insert(folds, { if i % 2 == 0 then 2.75 else 3.15, 0.7 + i * 0.75 })
		end
		local body = Shape.lathe(folds, { sides = 16, colour = 0xFF8B7A })
		body:Split(function(_, y)
			return math.sin((y - 0.7) / 0.75 * math.pi) - 0.35
		end, 0xE9665F)
		for _, y in { 0.35, 4.8 } do
			body:Add(
				Shape.lathe({ { 0, 0.4 }, { 3.1, 0.4 }, { 3.35, 0 }, { 3.1, -0.35 }, { 0, -0.35 } }, {
					sides = 16,
					colour = 0xC98A4B,
				}),
				0,
				y,
				0
			)
			body:Add(
				Shape.tube({ { 0, 0, -2.8 }, { 0, 0.1, -5.6 } }, 0.42, {
					sides = 8,
					cap = "round",
					colour = BARK,
				}),
				0,
				y,
				0
			)
			body:Add(ball(Shape, 1.1, 1.1, 1.1, GOLD, 1), 0, y + 0.1, -5.7)
		end
		-- the cushion one jumps on
		body:Add(ball(Shape, 4.6, 1.3, 4.6, BLUE, 2), 0, 5.5, 0)
		body:Add(ball(Shape, 0.7, 0.5, 0.7, GOLD, 1), 0, 6.15, 0)
		body:Add(
			Shape.tube({ { 0, 0, 0 }, { 0, 0.1, 1.2 }, { 0, 0.3, 2.3 } }, function(t)
				return 0.95 - 0.35 * t
			end, { sides = 9, smooth = 1, colour = GOLD }),
			0,
			2.1,
			2.8
		)
		body:Add(ball(Shape, 0.95, 0.95, 0.2, INK, 1), 0, 2.4, 5.05)
		local small = Shape.new()
		for _, side in { -1, 1 } do
			small:Add(
				Bits.eye(Shape, 1.25, { look = { 0, 0.2 } }):Turn(0, side * 24, 0),
				side * 1.25,
				3.6,
				2.95
			)
			small:Add(Bits.disc(Shape, 1, 0.65, Bits.CHEEK, 10):Turn(0, side * 40, 0), side * 2.1, 2.4, 2.5)
		end
		return toon(make, body, small, 6, 0.15)
	end,

	["toon/made_balloon"] = great(function(make)
		local Shape = make.Shape
		local air = Shape.lathe({
			{ 0.7, 2.7 },
			{ 1.5, 3.7 },
			{ 2.5, 5 },
			{ 2.9, 6.4 },
			{ 2.45, 7.9 },
			{ 1.3, 8.8 },
			{ 0, 9 },
		}, { sides = 24, smooth = 1, colour = RED })
		air:Split(function(x, _, z)
			return math.sin(math.atan2(z, x) * 6)
		end, CREAM)
		air:Add(Shape.lathe({ { 0.85, 2.9 }, { 0.95, 2.6 }, { 0.8, 2.4 } }, { sides = 14, colour = GOLD }))
		air:Add(ball(Shape, 0.7, 0.6, 0.7, GOLD, 1), 0, 9.05, 0)
		local basket = Bits.open(
			Shape,
			{ { 0.9, 0 }, { 1.1, 0.4 }, { 1.2, 1.25 }, { 1.35, 1.35 }, { 1.1, 1.5 }, { 0, 1.1 } },
			0xD99A55,
			16
		)
		basket:Split(function(x, y, z)
			return math.sin(math.atan2(z, x) * 8 + math.floor(y * 3.4) * math.pi) - 0.1
		end, 0xB9773C)
		air:Add(basket)
		Bits.around(4, function(a)
			local c, d = math.cos(a), math.sin(a)
			air:Add(
				Shape.tube(
					{ { c * 1.2, 1.3, d * 1.2 }, { c * 0.95, 3, d * 0.95 } },
					0.07,
					{ sides = 4, colour = BARK }
				)
			)
			air:Add(ball(Shape, 0.55, 0.75, 0.55, BLUE, 1), c * 1.5, 0.8, d * 1.5) -- sand bags
		end, math.pi / 4)
		local small =
			Bits.on(air, Bits.face(Shape, 2.3, { mood = "smile", iris = BLUE }), 0, 6.2, Shape.new())
		return toon(make, air, small, 6, 0.13)
	end),

	-- ─── Oven ──
	["toon/made_biscuit"] = function(make)
		local Shape = make.Shape
		local lace = Shape.tube(Bits.ring(12, 1.15), 0.17, { sides = 3, closed = true, colour = CRUST })

		local dots = Shape.new()
		Bits.around(6, function(a)
			local c, d = math.cos(a), math.sin(a)
			lace:Add(Shape.tube({ { c * 0.42, d * 0.42, 0 }, { c * 1.1, d * 1.1, 0 } }, 0.1, {
				sides = 4,
				colour = 0xF5C376,
			}))
			lace:Add(ball(Shape, 0.6, 0.6, 0.3, 0xF5C376, 1), c * 1.4, d * 1.4, 0)
			dots:Add(Bits.disc(Shape, 0.26, 0.26, WHITE, 6), c * 1.4, d * 1.4, 0.17)
		end)
		lace:Add(Bits.badge(Shape, "heart", 0.62, PINK, 0.24))
		return toon(make, lace:Move(0, 1.7, 0), dots:Move(0, 1.7, 0), 2, 0.06)
	end,

	["toon/made_buns"] = function(make)
		local Shape = make.Shape
		local tray = Shape.box(V(4.2, 0.3, 2.4), { colour = 0x9FB2D6 }):Move(0, 0.25, 0)
		local small, moods = Shape.new(), { "sleep", "laugh", "sleep" }
		for i = -1, 1 do
			local bun = Shape.ball(V(1.5, 1.25, 1.6), 2, 2.2):Soft(180):Paint(CRUST)
			bun:Split(function(_, y)
				return y - 0.18
			end, 0xC9742F)
			tray:Add(bun, i * 1.32, 0.92, 0.1)
			Bits.on(tray, Bits.face(Shape, 0.85, { mood = moods[i + 2] }), i * 1.32, 0.85, small)
		end
		return toon(make, tray, small, 2.4, 0.08)
	end,

	-- Five layers, candles, and a lid under which somebody waits.
	["toon/made_party"] = great(function(make)
		local Shape = make.Shape
		local cake, y = Shape.new(), 0.3
		cake:Add(
			Shape.lathe(
				{ { 0, 0.3 }, { 4.1, 0.3 }, { 4.3, 0.1 }, { 3.8, -0.3 } },
				{ sides = 24, colour = WHITE }
			),
			0,
			0.3,
			0
		)
		local layers =
			{ { 3.4, 0xFF9FC6 }, { 2.75, CREAM }, { 2.15, 0x9BE3FF }, { 1.55, 0xFFE27A }, { 1, 0xC7A6FF } }
		for i, layer in layers do
			local r, high = layer[1], 1.5
			cake:Add(
				Shape.lathe({ { r, 0 }, { r, high }, { r * 0.9, high + 0.08 }, { 0, high + 0.08 } }, {
					sides = 16,
					colour = layer[2],
				}),
				0,
				y + 0.3,
				0
			)
			icing(Shape, cake, r, y + high + 0.32, if i % 2 == 0 then 0xFF8FB8 else WHITE, 4 + (6 - i) * 2)
			y += high
		end
		Bits.around(6, function(a, i)
			local c, d = math.cos(a) * 3, math.sin(a) * 3
			cake:Add(Shape.tube({ { c, 2, d }, { c, 3, d } }, 0.13, {
				sides = 5,
				colour = if i % 2 == 0 then BLUE else RED,
			}))
			cake:Add(ball(Shape, 0.34, 0.6, 0.34, GOLD, 1), c, 3.35, d)
		end, math.pi / 6)
		cake:Add(ball(Shape, 1.1, 1.1, 1.1, RED), 0, y + 0.9, 0)
		cake:Add(Shape.tube({ { 0, y + 1.3, 0 }, { 0.3, y + 2, 0 } }, 0.09, { sides = 4, colour = LEAF }))
		local small = Bits.on(cake, Bits.face(Shape, 2, { mood = "laugh" }), 0, 1.35, Shape.new())
		return toon(make, cake, small, 6, 0.13)
	end),

	-- A house: sponge walls, icing for a roof, a cherry that shines at night, and a door.
	["toon/made_cake"] = great(function(make)
		local Shape = make.Shape
		local house = Shape.new()
		local floors = { { 4, 0, 3.1 }, { 2.95, 3.1, 2.4 }, { 1.8, 5.5, 1.8 } } -- radius, from, high
		for _, f in floors do
			local r, from, high = f[1], f[2], f[3]
			local sponge = Shape.lathe({ { r * 1.02, 0 }, { r, high * 0.5 }, { r, high }, { 0, high } }, {
				sides = 20,
				colour = 0xF6C983,
			})
			sponge:Split(function(_, h) -- a layer of jam in the middle of every floor
				return 0.24 - math.abs(h - high * 0.5)
			end, 0xE8557A)
			house:Add(sponge, 0, from, 0)
			icing(Shape, house, r, from + high, ICING, math.floor(r * 3.2))
		end
		-- the cherry on top, with its stalk
		house:Add(ball(Shape, 1.7, 1.6, 1.7, 0xFF3B52, 2), 0, 8.2, 0)
		house:Add(
			Shape.tube(
				{ { 0, 8.8, 0 }, { 0.15, 9.5, 0 }, { 0.6, 10, 0 } },
				0.11,
				{ sides = 5, smooth = 1, colour = LEAF }
			)
		)
		-- a staircase of wafers round the side
		for i = 0, 6 do
			local a = math.rad(52 - i * 15)
			house:Add(
				Shape.box(V(1.5, 0.3, 0.75), { round = 0.08, steps = 1, colour = CRUST })
					:Turn(0, -math.deg(a), 0),
				math.cos(a) * 4.5,
				0.35 + i * 0.46,
				math.sin(a) * 4.5
			)
		end
		local small = Shape.new()
		small:Add(Bits.arch(Shape, 2.2, 2.7, 0.3, 0x8A5230), 0, 0, 4.02) -- a door of chocolate
		for _, at in { { -0.38, 0.75 }, { 0.38, 0.75 }, { -0.38, 1.5 }, { 0.38, 1.5 } } do
			small:Add(
				Shape.box(V(0.56, 0.56, 0.16), { round = 0.06, steps = 1, colour = 0xA5683F }),
				at[1],
				at[2],
				4.2
			)
		end
		small:Add(ball(Shape, 0.3, 0.3, 0.3, GOLD, 1), 0.8, 1.15, 4.3)
		for _, side in { -1, 1 } do
			small:Add(window(Shape, 1.05):Turn(0, side * 34, 0), side * 2.3, 1.75, 3.42)
			small:Add(window(Shape, 0.95):Turn(0, side * 24, 0), side * 1.2, 4.35, 2.78)
			small:Add(
				Bits.disc(Shape, 0.7, 0.45, Bits.CHEEK, 10):Turn(0, side * 40, 0),
				side * 1.95,
				3.8,
				2.3
			)
			-- sugar canes beside the door
			small:Add(
				Shape.tube(
					{ { side * 1.5, 0, 4.5 }, { side * 1.5, 1.9, 4.5 }, { side * 1.2, 2.3, 4.5 } },
					0.17,
					{ sides = 6, smooth = 1, cap = "round", colour = RED }
				)
			)
		end
		small:Add(window(Shape, 0.9), 0, 6.45, 1.85)
		return toon(make, house, small, 6, 0.14)
	end),
}
