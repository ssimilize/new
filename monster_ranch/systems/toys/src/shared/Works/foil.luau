-- Food, toys and hats of Foil Fair: blown up, shiny, a clean horizon in the skin. Four units wide, made small at the end.
local Bits = require(script.Parent.Parent.Parent.Decor.Bits)

local INK, WHITE = Bits.INK, Bits.WHITE
local PINK, GOLD, CYAN, VIOLET, RED, SILVER = 0xFF6AB0, 0xFFC638, 0x3FD2FF, 0xA874FF, 0xFF4A62, 0xE6EDFA
local CORN = 0xFFF1C2
-- What a colour turns to under the horizon: its own deep tone, never grey.
local DEEP = {
	[PINK] = 0xE83A9A,
	[GOLD] = 0xFF9E22,
	[CYAN] = 0x1779E6,
	[VIOLET] = 0x5A2FD6,
	[RED] = 0xC41650,
	[SILVER] = 0x8F9FD6,
	[WHITE] = 0xB4BCEB,
	[CORN] = 0xF0B85A,
}
local on, V = Bits.on, Vector3.new
local FOOD, HAT, SIDES = 0.5, 0.25, { -1, 1 }
local Shape, Craft -- those of make: the same for all

local function disc(...)
	return Bits.disc(Shape, ...)
end

-- "0 3, 0.5 3.4" -> { { 0, 3 }, { 0.5, 3.4 } }; mirrored in x with side = -1.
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

-- Turned on a lathe; folds = how many, deep = how deep they are.
local function pot(text, colour, sides, folds, deep, smooth)
	local wave = folds and function(a)
		return 1 + deep * math.cos(a * folds)
	end
	return Bits.open(Shape, P(text), colour, sides or 20, smooth or 1, { soft = 180, wave = wave })
end

local function limb(text, radius, colour, side, sides, flat)
	local more = { sides = sides or 7, smooth = 2, cap = "round", colour = colour, soft = 180, flat = flat }
	return Shape.tube(P(text, side), radius, more)
end

local function ball(size, colour, detail, square)
	return Shape.ball(size, detail or 2, square):Soft(180):Paint(colour)
end

-- Light on foil: bright above, its deep tone below a clean line. line = "small": only a soft run of light.
local function skin(shape, line)
	local Colour = Shape.Colour
	local function deep(colour)
		return DEEP[colour] or Colour.dark(colour, 0.3, 0.4)
	end
	local function above(_, _, _, nx, ny, nz, colour)
		local far = 0.3 * math.clamp(0.55 * nx - 0.45 * nz - 0.2 * ny, 0, 1)
		return Colour.mix(Colour.mix(colour, deep(colour), far), WHITE, 0.5 * math.clamp(ny, 0, 1) ^ 1.3)
	end
	line = line or -0.24
	if line == "small" then
		return shape
			:Paint(function(x, y, z, nx, ny, nz, colour)
				return if ny > 0
					then above(x, y, z, nx, ny, nz, colour)
					else Colour.mix(colour, deep(colour), math.min(0.7, -ny))
			end)
			:Minor()
	end
	return shape:Split(
		function(_, _, _, _, ny)
			return ny - line
		end,
		above,
		function(_, _, _, _, ny, _, colour)
			return Colour.mix(deep(colour), colour, 0.6 * math.clamp((line - ny) / 0.7, 0, 1))
		end
	)
end

-- Paints a turned body by its sides: every second one of `count` in another colour.
local function stripes(shape, count, colour, low, high)
	local x, y, z, f = shape.x, shape.y, shape.z, shape.f
	for t = 1, #f, 3 do
		local a, b, c = f[t], f[t + 1], f[t + 2]
		local turn = math.atan2(z[a] + z[b] + z[c], x[a] + x[b] + x[c]) / math.pi / 2 + 0.5
		local up = (y[a] + y[b] + y[c]) / 3
		if math.floor(turn * count) % 2 == 0 and up > (low or -9) and up < (high or 9) then
			for k = t, t + 2 do
				shape.c[k] = Shape.Colour.of(colour)
			end
		end
	end
	return shape
end

-- A star of five points to stick on.
local function star(size, colour)
	return disc(size, size, colour or GOLD, 20):Warp(function(x, y, z)
		local far = 0.72 + 0.28 * math.sin(5 * math.atan2(y, x))
		return x * far, y * far, z
	end)
end

-- A window of light: an oval and a dot.
local function shine(body, into, x, y, size)
	on(body, disc(size * 0.5, size, WHITE, 12):Turn(0, 0, -40), x, y, into, 0.04)
	return on(body, disc(size * 0.26, size * 0.28, WHITE, 7), x - size * 0.5, y - size * 0.55, into, 0.04)
end

local function smile(body, into, size, x, y, options)
	return on(body, Bits.face(Shape, size, options), x, y, into)
end

-- Two dots and a smile for those who only live there.
local function tiny(size, x, y, z)
	local out = disc(1.3, 1.5, INK, 10):Warp(function(a, b, c)
		return a, math.min(b, b * 0.2) - 0.75, c
	end)
	for _, side in SIDES do
		out:Add(disc(1, 1.2, INK, 9), side, 0, 0)
		out:Add(disc(0.4, 0.4, WHITE, 6), side - 0.15, 0.3, 0.08)
	end
	return out:Scale(size):Move(x, y, z)
end

-- What ran down over the shoulder of a body: `fn` says how far at each angle.
local function drips(text, colour, low, fn)
	return pot(text, colour, 25):Warp(function(x, y, z)
		return x, if y < low then y - math.max(0, fn(math.atan2(z, x))) else y, z
	end)
end

-- Popped corn: { x, y, z, size } each a few puffs.
local function popcorn(text, seed)
	local out = Shape.new()
	for i, at in P(text) do
		local one = Shape.new()
		for k = 0, 3 do
			local a = k * 1.6 + i + (seed or 0)
			local share = 0.62 - 0.05 * k
			one:Add(
				ball(share, if k == 3 then 0xFFD873 else CORN, 1),
				math.cos(a) * 0.24,
				0.14 * (k % 2),
				math.sin(a) * 0.24
			)
		end
		out:Add(one:Scale(at[4]), at[1], at[2], at[3])
	end
	return skin(out, "small")
end

local function foil(size, body, face, line)
	return { Craft.piece(skin(body, line):Add(face):Scale(size), "SmoothPlastic", { reflectance = 0.1 }) }
end

local Kit = {
	-- One of them has just popped and cannot believe it.
	["foil/food_popcorn"] = function()
		local bag = pot("0 0, 1.2 0, 1.3 0.1, 1.72 2.2, 1.8 2.6, 1.6 2.3", WHITE, 24)
		stripes(bag, 12, RED)
		bag:Warp(function(x, y, z)
			return x, if y > 2.45 then y + 0.2 * math.sin(math.atan2(z, x) * 12) else y, z
		end)
		local face, wall = Shape.new(), pot("1.27 0, 1.8 2.5", WHITE, 32)
		on(wall, disc(2.5, 1.75, WHITE, 16), 0, 1.3, face, 0.09)
		smile(
			pot("1.32 0, 1.85 2.5", WHITE, 32),
			face,
			1.75,
			0,
			1.42,
			{ mood = "laugh", open = true, iris = 0xE0483C, cheeks = 0xFF9AB4 }
		)
		face:Add(
			popcorn(
				"-1.05 2.55 0.6 1.1, 0 2.5 1.1 1.1, 1.05 2.55 0.6 1.1, -0.9 2.6 -0.75 1.3, 0.9 2.6 -0.75 1.3"
			)
		)
		face:Add(popcorn("-0.65 3.1 0 1.2"))
		face:Add(pot("1.65 2.3, 0 2.6", CORN, 10, nil, nil, 0):Minor())
		local hero = ball(1.25, CORN, 2):Move(0.45, 3.45, 0.55)
		face:Add(popcorn("0.45 3.4 0.05 2.1", 1)):Add(skin(hero, "small"))
		smile(
			ball(1.27, WHITE, 5):Move(0.45, 3.45, 0.55),
			face,
			0.92,
			0.45,
			3.45,
			{ mood = "wow", cheeks = false, bead = true }
		)
		return foil(FOOD, bag, face, -0.7)
	end,

	-- The most beautiful apple of the whole fair. Ask it.
	["foil/food_candy"] = function()
		local apple = pot("0 0, 1.1 0.02, 1.8 0.6, 2.05 1.5, 1.85 2.5, 1.1 3, 0.4 2.9, 0 2.8", RED, 20)
		local face = Shape.new()
		on(apple, Bits.eye(Shape, 0.84, { iris = 0x8A4BE0, lash = -1, look = { 0.5, 0.1 } }), -0.6, 1.4, face)
		on(apple, Bits.arc(Shape, 0.85, -0.3, 0.13), 0.66, 1.38, face)
		on(apple, Bits.line(Shape, P("0.98 1.35, 1.2 1.2"), 0.09), 0, 0.12, face)
		on(apple, Bits.arc(Shape, 0.75, -0.3, 0.13), 0.05, 0.98, face)
		on(apple, disc(0.12, 0.12, INK, 8), 0.62, 0.95, face)
		for _, side in SIDES do
			on(apple, disc(0.55, 0.34, 0xFF9AB8, 12), side * 1.15, 1, face)
		end
		-- Caramel, sprinkles, a stick with a bow.
		local sauce = drips("2.03 2, 2.08 2.1, 1.95 2.6, 1.25 3.1, 0.5 3.05, 0 2.95", GOLD, 2.3, function(a)
			return math.sin(a * 5 + 0.3) * (0.42 + 0.3 * math.sin(a * 2 + 2))
		end)
		for i, at in P("-1 2.75, -0.35 2.85, 0.5 2.7, 1.15 2.65, 0.05 2.45, -1.45 2.4") do
			local crumb = ball(V(0.34, 0.11, 0.11), ({ PINK, CYAN, WHITE })[i % 3 + 1], 1):Turn(0, 0, i * 50)
			on(sauce, crumb, at[1], at[2], face, 0.05)
		end
		apple:Add(sauce)
		face:Add(skin(limb("0 2.7 0, 0.12 4.5 0", 0.17, 0xFFE9C4, 1, 6), "small"))
		for _, side in SIDES do
			local loop = ball(V(0.75, 0.52, 0.3), PINK, 2, 2.6):Turn(0, 0, side * 16)
			face:Add(skin(loop, "small"), 0.05 + side * 0.4, 3.45, 0.2)
		end
		face:Add(skin(ball(0.32, GOLD, 2), "small"), 0.05, 3.42, 0.3)
		return foil(FOOD, apple, face, -0.5)
	end,

	-- Dreams that it is a cloud. It is nearly right.
	["foil/food_cotton"] = function()
		local cloud = Shape.puff(
			P("0 2.65 0 1.4, -1 2.45 0.1 1, 1 2.5 0.1 1, 0.1 3.55 0 1.1, 0.4 4.25 0 0.55"),
			{ detail = 5, blend = 0.2, colour = 0xFFA6DA }
		)
		-- Wound up in two colours.
		cloud:Split(function(x, y, z)
			return math.sin(y * 3.3 + math.atan2(z, x + 0.01) + 0.6) - 0.35
		end, 0x9FDcFF)
		local face = Shape.new()
		smile(cloud, face, 2.1, 0, 2.65, { mood = "sleep", cheeks = 0xFF5FA8 })
		for i, at in P("-1.2 3.1 0.5, 0.85 3.65 0.42, 1.5 2.9 0.4") do
			on(cloud, star(at[3]):Turn(0, 0, i * 20), at[1], at[2], face, 0.06)
		end
		local cone = pot("0 0, 0.2 0.04, 1.15 1.75, 1.25 1.95, 0 1.95", WHITE, 16)
		face:Add(skin(stripes(cone, 8, RED), "small"))
		return foil(FOOD, cloud, face, -0.35)
	end,

	-- Holds its breath. Has been for a week.
	["foil/toy_ball"] = function()
		local body = ball(3.72, CYAN, 4)
		body:Split(function(_, _, z)
			return z
		end, CYAN, PINK)
		-- The welded edge of its two halves.
		body:Add(pot("1.75 0.05, 2 0.01, 2 -0.01, 1.75 -0.05", WHITE, 40, 20, 0.02, 0):Turn(90, 0, 0))
		local face, wall = Shape.new(), ball(3.76, CYAN, 4)
		for _, side in SIDES do
			on(
				wall,
				Bits.eye(Shape, 0.85, { look = { side * 0.2, 0.9 }, iris = 0x5A3FE0 }),
				side * 0.6,
				0.45,
				face
			)
			on(
				wall,
				Bits.line(Shape, P("-0.38 -0.12, 0 0.08, 0.38 0.16", side), 0.15),
				side * 0.62,
				1.2,
				face
			)
			on(wall, disc(0.95, 0.85, 0xFF7FB4, 16), side * 0.95, -0.52, face)
			on(wall, disc(0.24, 0.2, WHITE, 8), side * 0.95 - 0.18, -0.32, face, 0.1)
		end
		on(wall, disc(0.34, 0.26, INK, 12), 0, -0.55, face)
		for _, x in { -0.16, 0, 0.16 } do
			on(wall, Bits.line(Shape, { { x, 0.16 }, { x * 1.9, 0.34 } }, 0.05), 0, -0.55, face)
		end
		shine(wall, face, -0.95, 1.35, 0.42)
		return foil(0.48, body, face)
	end,

	-- Has seen every film. Laughs before the joke.
	["foil/hat_popcorn"] = function()
		local bucket = pot(
			"1.75 -0.85, 1.87 -0.8, 1.92 -0.5, 2.17 1.4, 2.2 1.6, 2.4 1.65, 2.4 1.95, 2.1 1.95, 2 1.5",
			WHITE,
			32
		)
		stripes(bucket, 16, RED, -9, 1.62)
		bucket:Add(pot("2.05 1.7, 0 2.2", CORN, 14, nil, nil, 0):Minor())
		local face, wall = Shape.new(), pot("1.9 -0.85, 2.27 1.7", WHITE, 32)
		on(wall, Bits.mouth(Shape, 1.15, 0.72), 0, 0, face, 0.06)
		for _, side in SIDES do
			-- Two colours, three dimensions.
			on(wall, disc(1.3, 0.92, WHITE, 20), side * 0.68, 0.72, face, 0.08)
			on(
				wall,
				disc(1.02, 0.66, if side == 1 then 0x2FC4FF else 0xFF3F55, 18),
				side * 0.68,
				0.72,
				face,
				0.14
			)
			on(wall, disc(0.3, 0.14, WHITE, 8):Turn(0, 0, 25), side * 0.68 - 0.2, 0.86, face, 0.19)
			on(wall, disc(0.6, 0.38, 0xFF9AB4, 12), side * 1.15, -0.1, face, 0.06)
		end
		face:Add(
			popcorn(
				"-1.35 2.1 0.9 1.5, -0.2 2.1 1.5 1.5, 1.1 2.1 1.1 1.5, 1.6 2.1 -0.4 1.5, 0.4 2.1 -1.5 1.5, -1.3 2.1 -0.8 1.5"
			)
		)
		face:Add(popcorn("-0.55 2.7 0 1.7, 0.65 2.75 0 1.7, 0 3.3 0 1.5, 1.75 -0.95 1.15 0.9", 1))
		return foil(HAT, bucket, face, -0.7)
	end,

	-- Has forgotten the spell, but not that it was a good one.
	["foil/hat_wizard"] = function()
		local hat = pot(
			"1.85 -0.55, 3.1 -0.75, 3.15 -0.6, 2 -0.2, 1.65 1.1, 1.1 2.4, 0.6 3.7, 0.25 4.6, 0 4.75",
			VIOLET,
			24
		)
		hat:Warp(function(x, y, z)
			local up = math.max(0, y - 1.8)
			local rim = math.max(0, math.sqrt(x * x + z * z) - 2)
			return x + 0.2 * up * up, y - 0.05 * up ^ 2.4 + 0.22 * rim * math.sin(math.atan2(z, x) * 4), z
		end)
		local face = Shape.new()
		for _, side in SIDES do
			on(hat, Bits.eye(Shape, 0.72, { iris = 0x2FA8E0, look = { 0, 0.8 } }), side * 0.55, 0.98, face)
			on(hat, disc(0.5, 0.32, 0xFF9AD0, 12), side * 1.05, 0.45, face)
			-- Brows and a beard of clouds.
			face:Add(skin(limb("0.2 1.55 1.6, 0.6 1.72 1.6, 1.15 1.45 1.4", 0.19, WHITE, side, 7), "small"))
			face:Add(skin(
				limb("0 0.42 1.95, 0.5 0.3 2.05, 0.95 0.05 1.95, 1.35 0.25 1.75", function(t)
					return 0.3 - 0.2 * t
				end, WHITE, side, 7),
				"small"
			))
		end
		face:Add(skin(ball(0.42, 0xFF8FC0, 2), "small"), 0, 0.68, 1.95)
		for i, at in
			P("-0.45 2.35 0.6, 0.55 2.85 0.45, 0.6 2.05 0.35, -1.2 1.6 0.32, 1.35 1.7 0.3, 1.05 3.4 0.32")
		do
			on(hat, star(at[3]):Turn(0, 0, i * 22), at[1], at[2], face, 0.05)
			local back = on(hat:Clone():Turn(0, 180, 0), star(at[3]), -at[1], at[2] - 0.5, Shape.new(), 0.05)
			face:Add(back:Turn(0, 180, 0))
		end
		return foil(HAT, hat, face, -0.4)
	end,

	-- Goes round all day and is still not sick. The others are.
	["foil/hat_ferris"] = function()
		local tent = pot("1.8 -0.85, 2.25 -0.75, 2.2 -0.3, 1.4 0.4, 0 0.8", WHITE, 24, nil, nil, 0)
		stripes(tent, 12, PINK)
		local face, high, far = Shape.new(), 3.2, 1.8
		local wheel = {}
		for i = 0, 19 do
			local a = i / 10 * math.pi
			wheel[i + 1] = { math.cos(a) * far, high + math.sin(a) * far, 0 }
		end
		local more = { closed = true, sides = 5, smooth = 0, colour = VIOLET, soft = 180 }
		tent:Add(Shape.tube(wheel, 0.17, more))
		for _, side in SIDES do
			face:Add(skin(limb("1.5 0.1 -0.6, 0 3.2 -0.4", 0.17, SILVER, side, 5), "small"))
		end
		local hub = pot("0 0.3, 0.7 0.28, 0.85 0.1, 0.85 -0.3, 0 -0.35", GOLD, 15, nil, nil, 0)
			:Turn(90, 0, 0)
			:Move(0, high, 0)
		tent:Add(hub)
		smile(hub, face, 1.2, 0, high, { mood = "tongue", iris = 0xE0568F })
		for i = 0, 5 do
			local a = math.rad(30 + 60 * i)
			local x, y = math.cos(a), math.sin(a)
			local spoke = string.format("%f %f 0, %f %f 0", x * 0.7, high + y * 0.7, x * far, high + y * far)
			face:Add(skin(limb(spoke, 0.09, SILVER, 1, 4), "small"))
			-- A cabin and who sits in it.
			local cabin = pot(
				"0 -0.62, 0.3 -0.6, 0.45 -0.15, 0.36 -0.15",
				({ RED, CYAN, PINK })[i % 3 + 1],
				10,
				nil,
				nil,
				0
			)
			cabin:Add(ball(0.6, ({ 0x8FE66A, CORN })[i % 2 + 1], 1), 0, 0, 0)
			face:Add(
				skin(cabin, "small"):Add(tiny(0.12, 0, 0.04, 0.29)),
				x * far,
				high + y * far - 0.05,
				0.28
			)
			x, y = math.cos(a + 0.52), math.sin(a + 0.52)
			face:Add(ball(0.26, 0xFFE873, 1):Minor(), x * far, high + y * far, 0.14)
		end
		return foil(HAT, tent, face, -0.5)
	end,
}

for name, fn in Kit do
	Kit[name] = function(make)
		Shape, Craft = make.Shape, make.Craft
		return fn()
	end
end
return Kit
