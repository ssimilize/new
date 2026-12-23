-- Food, toys and hats of the Painted Forest: thick wet strokes. Built four units wide.
local Bits = require(script.Parent.Parent.Parent.Decor.Bits)

local INK, WHITE = Bits.INK, Bits.WHITE
local RED, ORANGE, GOLD, GREEN, BLUE, VIOLET = 0xEE5570, 0xF7933F, 0xFFBC2E, 0x62C46F, 0x3F86EA, 0x9468DE
local ROSE, WOOD, STEEL, CREAM = 0xF2689A, 0xCB8854, 0xCDD8EE, 0xFFF1D6
local ALL = { RED, ORANGE, GOLD, GREEN, BLUE, VIOLET }
local ODD = {
	[RED] = ORANGE,
	[ORANGE] = 0xFBCB4B,
	[GOLD] = ORANGE,
	[GREEN] = 0x2FA9A0,
	[BLUE] = 0x6B62E0,
	[VIOLET] = 0xE070C8,
	[WOOD] = 0xF3BE5A,
}
local V = Vector3.new
local FOOD, HAT, SIDES = 0.5, 0.25, { -1, 1 }
-- Those of make; the body a thing is laid on and what is added.
local Shape, Craft, skin, late

local function disc(...)
	return Bits.disc(Shape, ...)
end

local function put(thing, x, y, lift)
	Bits.on(skin, thing, x, y, late, lift)
end

-- Points from "0 3, 0.5 3.4"; side -1 mirrors.
local function P(text, side)
	local out = {}
	for point in string.gmatch(text, "[^,]+") do
		local at = {}
		for number in string.gmatch(point, "%S+") do
			table.insert(at, tonumber(number))
		end
		at[1] *= side or 1
		table.insert(out, at)
	end
	return out
end

local function line(text, thick, side)
	return Bits.line(Shape, P(text, side), thick)
end

-- Flat dots: "x y z width height colour, ..."
local function dots(into, text, side)
	for _, d in P(text, side) do
		into:Add(disc(d[4], d[5], d[6], 12), d[1], d[2], d[3])
	end
end

local function pot(text, colour, sides)
	return Bits.open(Shape, P(text), colour, sides, 1, { soft = 180 })
end

local function limb(text, radius, colour)
	local how = { sides = 6, smooth = 2, cap = "round", colour = colour, soft = 180 }
	return Shape.tube(P(text), radius, how)
end

local function ball(size, colour, detail)
	return Shape.ball(size, detail or 2):Soft(180):Paint(colour)
end

local function tiny(size, x, y, z, asleep)
	local out = disc(1.3, 1.5, INK, 10):Warp(function(a, b, c)
		return a, math.min(b, b * 0.2) - 0.75, c
	end)
	for _, side in SIDES do
		if asleep then
			out:Add(Bits.arc(Shape, 1.2, -0.55, 0.3), side, 0.2, 0)
		else
			out:Add(disc(1, 1.3, INK, 10), side, 0, 0)
			out:Add(disc(0.4, 0.4, WHITE, 6), side - 0.15, 0.3, 0.08)
		end
	end
	return out:Scale(size):Move(x, y, z)
end

local function wash(shape)
	local Colour = Shape.Colour
	return shape
		:Paint(function(_, _, _, nx, ny, nz, colour)
			local light = 0.6 * ny - 0.25 * nx + 0.2 * nz
			return if light > 0
				then Colour.light(colour, light * 0.42)
				else Colour.dark(colour, -light * 0.42, 0.4)
		end)
		:Calm(0.45)
end

-- Every triangle in one colour: fn(turn 0 to 1, height).
local function facets(shape, fn)
	local f, x, y, z = shape.f, shape.x, shape.y, shape.z
	for t = 1, #f, 3 do
		local a, b, c = f[t], f[t + 1], f[t + 2]
		local turn = math.atan2(z[a] + z[b] + z[c], x[a] + x[b] + x[c]) / math.pi / 2 % 1
		local tone = fn(turn, (y[a] + y[b] + y[c]) / 3)
		shape.c[t], shape.c[t + 1], shape.c[t + 2] = tone, tone, tone
	end
	return shape
end

-- The body with `count` strokes of a full brush, `long` each, where(x, y, z, nx, ny, nz).
local function paint(size, count, long, where)
	local Colour, random = Shape.Colour, Shape.stream(count)
	local shape, canvas = wash(skin:Clone()), skin
	for i, at in canvas:Spots(count, count, { where = where, apart = long * 0.4 }) do
		local own, ny = at[7], at[5]
		local tone = if i % 4 == 3
			then ODD[own] or own
			elseif i % 3 == 0 and ny > -0.4 then Colour.light(own, 0.36)
			elseif ny > 0.1 then Colour.light(own, 0.18)
			else Colour.dark(own, 0.12, 0.4)
		local l = long * (0.8 + 0.5 * random())
		local from = { at[1] + at[6] * l / 2, at[2] + l / 8, at[3] - at[4] * l / 2 }
		local how = { cells = { 2, 3 }, height = 0.035, lift = 0.03, ragged = 0.12, bristles = 0.07 }
		how.colour, how.turn, how.seed = tone, (random() - 0.5) * 0.6, i
		local stroke = canvas:Strip(from, { -at[6], -0.25, at[4] }, l, function(t)
			return long * 0.44 * (0.4 + 0.6 * math.sin((0.1 + 0.8 * t) * math.pi))
		end, how)
		shape:Add(stroke:Calm(0.4):Minor())
	end
	return { Craft.piece(shape:Add(late:Minor()):Scale(size), "SmoothPlastic", { reflectance = 0.03 }) }
end

local function petal(long, wide, colour)
	local out, Colour = Shape.new(), Shape.Colour
	local foot, tip = out:Vertex(0, 0, 0), out:Vertex(0, long, 0.02)
	local ridge = out:Vertex(0, long / 2, wide / 5)
	for _, x in SIDES do
		local low = out:Vertex(x * wide * 0.36, long * 0.26, 0)
		local high = out:Vertex(x * wide * 0.44, long * 0.66, 0)
		local tone = if x < 0 then Colour.light(colour, 0.14) else Colour.dark(colour, 0.09, 0.6)
		for _, t in { { foot, low }, { low, high }, { high, tip } } do
			local a, b = if x > 0 then t[1] else t[2], if x > 0 then t[2] else t[1]
			out:Triangle(a, b, ridge, tone, -1, 0)
		end
	end
	return out:Add(out:Clone():Turn(0, 180, 0)):Calm(0.6)
end

local Kit = {
	-- A group photo. One of them blinks every time.
	["painted/food_rainbow"] = function()
		skin = Shape.new()
		for i, at in P("-1.3 0.85 0.1, 0 0.92 0.5, 1.3 0.85 0.1, 0.72 2.15 0.1, -0.72 2.15 0.1, 0 3.3 -0.05") do
			local r = if i == 2 then 0.95 else 0.85
			local berry = pot("0 -1, 0.59 -0.81, 0.95 -0.31, 0.95 0.31, 0.59 0.81, 0 1", ALL[i], 16)
			skin:Add(berry:Scale(r), at[1], at[2], at[3])
			late:Add(tiny(r * 0.35, at[1], at[2] + 0.06, at[3] + r * 1.04, i == 5))
			local shine = disc(0.38, 0.22, WHITE, 8):Turn(-38, -26, 35)
			late:Add(shine, at[1] - r * 0.44, at[2] + r * 0.6, at[3] + r * 0.72)
		end
		Bits.trim(skin)
		local green = limb("0 3.9 0, 0.05 4.3 0, 0.4 4.75 0", 0.13, WOOD)
		Bits.around(5, function(a)
			green:Add(petal(1, 0.7, GREEN):Turn(64, 90 - math.deg(a), 0), 0, 4.05, 0)
		end, 0.3)
		late:Add(wash(green))
		return paint(0.49, 12, 0.8, function(_, _, _, _, ny, nz)
			return nz < 0.1 and ny > -0.5
		end)
	end,

	-- It has only just noticed that somebody took a bite.
	["painted/food_pop"] = function()
		local outline = P(
			"-1.35 1.5, -1.1 1.3, 1.1 1.3, 1.35 1.5, 1.35 2.7, 1.28 3.05, 1 3.08, 0.68 3.36, 0.42 3.5, 0.34 3.84, 0.16 4.14, 0.1 4.42, -0.4 4.45, -0.88 4.22, -1.22 3.75, -1.35 3.2"
		)
		local ice = Shape.slab(outline, 1.35, { round = 0.3, steps = 2, colour = ROSE, soft = 180 }):Fine(1)
		skin = ice
		ice:Split(function(x, y)
			return y - 3.35 - 0.16 * math.sin(x * 3.2)
		end, BLUE)
		ice:Split(function(x, y)
			return 2.05 + 0.18 * math.sin(x * 3.2 + 1) - y
		end, GOLD)
		ice:Split(function(x, y)
			return 1.26 - math.sqrt((x - 1.3) ^ 2 + (y - 4.2) ^ 2)
		end, 0xFFF3E0)
		late = pot("0 0, 0.3 0.05, 0.42 0.4, 0.34 0.95", WOOD, 10)
		late:Add(pot("0.36 0.9, 0.55 0.92, 0.47 1.1, 0.6 1.35", STEEL, 12))
		for i, at in P("-0.95 0.3 0.8, 0.85 0.2 1.05, 0.3 -0.45 0.6, 1.1 -0.2 0.6") do
			late:Add(Craft.Details.drip(at[3], 0.19, GOLD, i), at[1], 1.42, at[2])
		end
		wash(late)
		put(Bits.face(Shape, 1.95, { mood = "wow", look = { 0.9, 1 }, iris = 0x8A4BE0 }), -0.08, 2.3)
		return paint(FOOD, 10, 1, function(x, y, z)
			return z < 0.1 and (y < 2.7 or x < 0)
		end)
	end,

	-- One of its seeds has just moved.
	["painted/food_melon"] = function()
		local melon =
			"0 -1.75, 1 -1.55, 1.7 -1.05, 2.07 -0.4, 2.15 0.1, 1.96 0.49, 1.8 0.55, 1.7 0.58, 0 0.72"
		skin = facets(pot(melon, WHITE, 26), function(turn, y)
			return if y > 0.58
				then 0xFF5A6E
				elseif y > 0.47 then 0xF4FFD8
				elseif turn * 13 % 1 < 0.5 then GREEN
				else 0x35985A
		end)
		skin:Turn(90, 0, 0):Move(0, 2.1, 0)
		local mood = { mood = "smirk", look = { 0.9, 0.9 }, iris = 0x35B26A, cheeks = 0xFFA0A8 }
		put(Bits.face(Shape, 2.1, mood), 0, 2)
		for _, at in P("-0.95 3.15 20, -0.2 3.4 5, -1.4 2.55 55, -0.75 0.85 -25, 0.75 0.85 25, 1.42 1.35 50") do
			put(disc(0.17, 0.34, 0x4A2436, 9):Turn(0, 0, at[3]), at[1], at[2], 0.05)
		end

		local bug = ball(V(0.75, 0.85, 0.5), 0xE0243F, 2)
		bug:Add(ball(V(0.5, 0.4, 0.4), INK, 1), 0, 0.42, 0)
		wash(bug):Add(line("0 0.3 0.24, 0 0 0.29, 0 -0.36 0.2", 0.07))
		local spots =
			"0.12 0.5 0.22 0.17 0.2 0xFFFFFF, 0.2 0.06 0.26 0.18 0.2 0x1B1B2F, 0.15 -0.2 0.24 0.14 0.16 0x1B1B2F"
		for _, side in SIDES do
			dots(bug, spots, side)
		end
		late:Add(bug:Turn(0, 0, -42), 1.02, 3.22, 0.82)
		return paint(FOOD, 12, 1.3, function(_, _, z)
			return z < -0.3
		end)
	end,

	-- Holds its breath: when it lets go, everything is full of colour.
	["painted/toy_ball"] = function()
		skin =
			"0 -1.9, 0.65 -1.79, 1.22 -1.46, 1.65 -0.95, 1.87 -0.33, 1.87 0.33, 1.65 0.95, 1.22 1.46, 0.65 1.79, 0 1.9"
		skin = facets(pot(skin, WHITE, 24), function(turn)
			return ALL[turn * 6 // 1 + 1]
		end)
		skin:Twist(170):Turn(25, 0, 32)

		skin:Split(function(x, y, z)
			local turn, far = math.atan2(y + 0.1, x), math.sqrt(x * x + (y + 0.1) ^ 2)
			local edge = 1.42 + 0.1 * math.sin(turn * 5 + 1) + 0.11 * math.sin(turn * 8)
			return if z < 0.3 then -1 else edge - far
		end, CREAM)
		for _, side in SIDES do
			put(Bits.eye(Shape, 0.74, { look = { -side * 0.9, -0.2 }, iris = BLUE }), side * 0.45, 0.4)
			put(line("-0.3 0.12, 0 0.1, 0.3 -0.12", 0.13, side), side * 0.5, 1.02, 0.09)
			late:Add(wash(ball(V(0.95, 0.85, 0.6), 0xFF7F96, 3)), side * 0.8, -0.42, 1.53)
		end
		put(line("-0.3 0.03, -0.15 -0.05, 0 0.05, 0.15 -0.05, 0.3 0.03", 0.1), 0, -0.5, 0.09)
		return paint(0.47, 12, 1.2, function(_, _, z)
			return z < 0.3
		end)
	end,

	-- Finds that the head below it is a work of art, mostly thanks to the hat.
	["painted/hat_beret"] = function()
		skin = pot(
			"1.62 -0.75, 1.78 -0.6, 1.72 -0.1, 2.3 0.02, 2.6 0.5, 2.58 1.1, 2.2 1.7, 1.3 2.1, 0 2.2",
			BLUE,
			24
		)
		skin:Split(function(_, y)
			return -y
		end, ROSE)
		skin:Warp(function(x, y, z)
			local k = math.max(0, y)
			return x + 0.2 * k, y - 0.13 * x * math.min(k, 1), z
		end)
		late = wash(limb("0.3 2 0, 0.35 2.45 0, 0.62 2.75 0", 0.17, ROSE))
		local brush = pot("0 0, 0.55 0.02, 0.8 0.25, 0.95 0.45, 0.7 0.62", GOLD, 9)
		brush:Add(pot("0.7 0.62, 0.95 0.64, 0.8 0.69, 0.95 0.76", STEEL, 9))
		brush:Add(pot("0.85 0.75, 1.2 0.84, 0.85 0.93, 0 1.02", RED, 9))
		late:Add(wash(brush:Scale(0.3, 4.6, 0.3)):Turn(0, 0, -58), -1.7, 1.45, -0.75)
		for _, side in SIDES do
			put(Bits.eye(Shape, 0.78, { look = { 0.5, -0.6 }, iris = 0x8A4BE0 }), 0.1 + side * 0.5, 1.22)
			put(disc(0.5, 0.32, 0xFF9DBB, 12), 0.1 + side * 1.12, 0.68)
			put(line("0.02 0, 0.28 0.07, 0.5 -0.03, 0.62 0.16", 0.17, side), 0.1, 0.55, 0.1)
		end
		put(line("-0.38 -0.12, 0 0.1, 0.4 0", 0.16), 0.68, 1.95, 0.12)
		for i, at in P("-1.5 1.35, 1.75 1.35, -0.35 1.95, 1.95 0.5") do
			put(disc(0.52, 0.42, ({ GOLD, RED, GREEN, CREAM })[i], 12), at[1], at[2], 0.05)
		end
		return paint(HAT, 24, 1.3, function(_, y, z)
			return y > 0.4 and z < 0.7
		end)
	end,

	-- Two sing for breakfast. The third is not coming out for that.
	["painted/hat_nest"] = function()
		skin = pot("1.5 -0.7, 2.15 -0.5, 2.5 0.2, 2.45 0.8, 2.1 1.05, 1.75 0.75, 1.4 0.35, 0 0.3", WOOD, 20)
		for _, at in P("-2.2 0.5 0.8 -3 0.95 0.9, 2.2 0.3 0.7 2.95 0.1 1.2, 2 0.9 -0.6 2.85 1.5 -0.8") do
			late:Add(Bits.post(Shape, { at[1], at[2], at[3] }, { at[4], at[5], at[6] }, 0.11, 0xB06E40, 5))
		end
		for i, colour in { 0xA9633E, 0xE3A35F, 0xC27A45 } do
			local twig = Bits.ring(22, 2.06 + 0.14 * i, true, function(a)
				return -0.75 + 0.5 * i + 0.12 * math.sin(a * 4 + i * 2)
			end)
			late:Add(
				Shape.tube(twig, 0.24, { closed = true, sides = 5, smooth = 0, soft = 180, colour = colour })
			)
		end
		late:Add(petal(0.9, 0.6, GREEN):Turn(20, 30, 40), -2.85, 0.9, 0.9)
		wash(late)
		for i, side in SIDES do
			local tone = if i == 1 then GOLD else ROSE
			local head = ball(V(1.55, 1.75, 1.45), tone, 3)
			local chick = head:Clone()
			for k = -1, 1 do
				chick:Add(petal(0.7, 0.35, tone):Turn(0, 0, k * -30), k * 0.12, 0.78, 0)
			end
			chick:Add(petal(0.8, 0.7, tone):Turn(20, 0, -side * 118), side * 0.66, -0.05, 0.2)
			wash(chick)

			dots(
				chick,
				"0 -0.12 0.8 0.86 0.98 0xFF8A2B, 0 -0.12 0.85 0.62 0.72 0x9C2440, 0 -0.29 0.9 0.36 0.3 0xFF8FA0"
			)
			for _, x in SIDES do
				Bits.on(head, Bits.arc(Shape, 0.36, 0.2, 0.1), x * 0.38, 0.4, chick)
			end
			late:Add(chick:Turn(-16, side * 10, -side * 9), side * 0.95, 1.45, 0.45)
		end
		local egg = ball(V(1.5, 2, 1.5), 0xBFE8F2, 3)
		egg:Split(function(x, y, z)
			local turn = math.atan2(x, z)
			local gap = 0.3 + 0.12 * math.abs(turn * 5 % 2 - 1) - math.abs(y - 0.25)
			return if math.abs(turn) < 0.95 then gap else -1
		end, 0x35305C)
		wash(egg)
		for _, side in SIDES do
			dots(egg, "0.22 0.26 0.77 0.36 0.44 0xFFFFFF, 0.22 0.24 0.81 0.2 0.26 0x1B1B2F", side)
		end
		late:Add(egg:Turn(0, 0, 6), 0.05, 2, -0.75)
		return paint(HAT, 13, 1.35, function(_, y)
			return y > 0.7
		end)
	end,

	-- Loves the sun, but has learned something from the last summer.
	["painted/hat_sun"] = function()
		skin = pot("1.25 -0.35, 1.5 0, 1.42 0.4, 1.12 0.62, 0 0.72", 0x7A3F33, 24)
		skin:Split(function(x, y, z)
			return if y > 0 then 1.2 - math.sqrt(x * x + z * z) else -1
		end, 0x9A5638)
		skin:Turn(80, 0, 0)
		local mood = { mood = "cat", look = { 0, 0.9 }, lash = true, iris = 0x35A06A, cheeks = 0xFF6F61 }
		put(Bits.face(Shape, 1.75, mood), 0, -0.1)
		local flower = pot("1.5 -0.1, 0.9 -0.4, 0 -0.5", GREEN, 14):Turn(90, 0, 0)
		for row = 0, 1 do
			Bits.around(13, function(a, i)
				local tone = if (i + row) % 3 == 0 then ORANGE elseif i % 2 == 0 then GOLD else 0xFFCB45
				local leaf = petal(1.35 + 0.1 * (i % 3), 0.95, tone):Turn(row * -9 + 4, 0, 0)
				flower:Add(leaf:Move(0, 1.1, -row * 0.14):Turn(0, 0, math.deg(a)))
			end, row * 0.24)
		end
		late:Add(flower:Turn(-10, 0, 0))
		late:Move(0, 2.55, 0.1)
		skin:Move(0, 2.55, 0.1)

		local straw = pot(
			"0.85 0.1, 1.45 -0.05, 1.5 0.08, 0.85 0.22, 0.84 0.36, 0.83 0.5, 0.78 0.78, 0.55 0.98, 0 1.05",
			0xFFE08A,
			18
		)
		straw:Split(function(_, y)
			return 0.13 - math.abs(y - 0.36)
		end, RED)
		late:Add(wash(straw):Turn(6, 0, -15), 0.55, 3.95, 0.35)
		local green = limb("0 -0.3 0, 0.05 1.2 0", 0.3, 0x4DB062)
		Bits.around(7, function(a, i)
			local leaf = petal(2, 1.25, if i % 2 == 0 then GREEN else 0x4DB062)
			green:Add(leaf:Turn(97 + 6 * (i % 2), 90 - math.deg(a), 0), 0, 0.35, 0)
		end, 0.22)
		late:Add(wash(green))
		return paint(HAT, 0, 1)
	end,
}

for name, fn in Kit do
	Kit[name] = function(make)
		Shape, Craft, late = make.Shape, make.Craft, make.Shape.new()
		return fn()
	end
end
return Kit
