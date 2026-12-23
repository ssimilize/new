-- Food, toys and hats of Clay Canyon. Built four units wide, shrunk at the end.
local Bits = require(script.Parent.Parent.Parent.Decor.Bits)

local INK, WHITE = 0x2B2233, 0xFFFFFF
local BROWN, LEAF = 0x7A4326, 0x59B84C
local GOLD = 0xFFC83A
local on, V = Bits.on, Vector3.new
local FOOD, HAT, SIDES = 0.5, 0.25, { -1, 1 }
local Shape, Craft -- those of make: the same for all

-- "0 3, 0.5 3.4" -> { { 0, 3 }, { 0.5, 3.4 } }; side = -1: mirrored.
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

-- Turned on a lathe; folds, deep: how many, how deep.
local function pot(text, colour, sides, folds, deep)
	local wave = folds and function(a)
		return 1 + deep * math.cos(a * folds)
	end
	local rough = if #text > 24 then 1 else 0
	return Bits.open(Shape, P(text), colour, sides or 20, rough, { soft = 180, wave = wave })
end

local function tube(points, radius, colour, sides, smooth, flat)
	local more = { sides = sides, smooth = smooth, cap = "round", colour = colour, soft = 180, flat = flat }
	return Shape.tube(points, radius, more)
end

local function limb(text, radius, colour, side, sides, flat)
	return tube(P(text, side), radius, colour, sides or 7, 2, flat)
end

local function ball(size, colour, detail, square)
	return Shape.ball(size, detail or 2, square):Soft(180):Paint(colour)
end

-- Light and shade. body = false: only a small part.
local function shade(shape, body)
	local Colour, L = Shape.Colour, Shape.LIGHT
	shape:Paint(function(_, _, _, nx, ny, nz, colour)
		local lit = nx * L[1] + ny * L[2] + nz * L[3]
		colour = Colour.dark(colour, 0.24 * math.clamp(0.25 - lit, 0, 1))
		return Colour.light(colour, 0.2 * math.clamp(lit - 0.5, 0, 1))
	end)
	shape:Calm(0.65)
	return if body then shape else shape:Minor()
end

-- Leaves around a place, each through "out up" points.
local function leaves(into, count, from, x, y, z, text, wide, flat)
	for i = 1, count do
		local a, path = i / count * 2 * math.pi + from, { { x, y, z } }
		for _, at in P(text) do
			table.insert(path, { x + math.cos(a) * at[1], y + at[2], z + math.sin(a) * at[1] })
		end
		local one = tube(path, function(t)
			return wide * (0.25 + 0.75 * math.sin(math.pi * (0.15 + 0.8 * t)))
		end, if i % 2 == 0 then 0x7CCB4E else LEAF, 6, 2, flat)
		into:Add(shade(one))
	end
end

-- A ball pressed flat onto a wall, facing +z.
local function dome(width, height, deep, colour, sides)
	local out = pot("0 1, 0.72 0.72, 1 0", colour, sides or 12):Turn(90, 0, 0)
	return out:Scale(width / 2, height / 2, deep):Calm(0.75):Minor()
end

local function line(text, thick, colour, side)
	return limb(text, thick, colour or INK, side, 5):Calm(0.8):Minor()
end

-- A bow; rise < 0: a smile.
local function arc(width, rise, thick)
	local points = {}
	for i = 0, 4 do
		local a = math.pi * i / 4
		points[i + 1] = { -math.cos(a) * width / 2, math.sin(a) * rise, 0 }
	end
	return tube(points, thick, INK, 5, 2):Calm(0.8):Minor()
end

-- A white ball, a coloured one, a black one, a crumb of light.
local function eye(size, x, y, iris)
	local out = dome(1, 1.14, 0.36, WHITE, 15)
	x, y = x * 0.15, y * 0.17
	out:Add(dome(0.66, 0.74, 0.12, iris, 13), x, y, 0.3):Add(dome(0.46, 0.54, 0.1, INK, 12), x, y, 0.36)
	out:Add(dome(0.2, 0.2, 0.06, WHITE, 7), x - 0.1, y + 0.15, 0.42)
	return out:Scale(size)
end

-- A mouth with two teeth.
local function mouth(body, into, width, tall, x, y)
	local out = Bits.mouth(Shape, width, tall, { teeth = false, ink = BROWN })
	for _, side in SIDES do
		local tooth = dome(width * 0.24, tall * 0.4, width * 0.07, WHITE, 8)
		out:Add(tooth, side * width * 0.13, -tall * 0.12, 0.02)
	end
	on(body, out, x, y, into, 0.03, true)
end

-- Eyes and cheeks; up = where they look, apart in eyes; iris = false: asleep.
local function eyes(body, into, size, x, y, iris, up, apart, cheeks)
	for _, side in SIDES do
		local at = x + side * size * (apart or 0.6)
		local one = if iris then eye(size, -side * 0.35, up, iris) else arc(size * 0.9, size * -0.34, 0.08)
		on(body, one, at, y, into, -0.03, true)
		one = dome(size * 0.62, size * 0.44, size * 0.1, cheeks or 0xFF7A66)
		on(body, one, at + side * size * 0.42, y - size * 0.8, into, 0, true)
	end
end

local function tiny(size, x, y, z)
	local out = arc(1.5, -0.6, 0.16):Move(0, -0.6, 0)
	for _, side in SIDES do
		out:Add(dome(0.95, 1.2, 0.4, INK, 8), side, 0.1, 0)
		out:Add(dome(0.4, 0.4, 0.15, WHITE, 6), side - 0.15, 0.4, 0.3)
	end
	return out:Scale(size):Move(x, y, z)
end

local function flower(size, colour)
	local out = ball(V(0.36, 0.42, 0.36), GOLD, 1)
	for i = 1, 6 do
		local a = i * math.pi / 3
		out:Add(ball(V(0.42, 0.16, 0.42), colour, 1), math.cos(a) * 0.33, 0, math.sin(a) * 0.33)
	end
	return shade(out):Scale(size)
end

-- The body with thumbprints at "x y size" on its front; then what lies on it.
local function clay(size, shape, face, prints)
	local places = {}
	shape:Soft(180):Lumps(0.045, 1, 3)
	for i, at in P(prints or "") do
		local z = shape:Front(at[1], at[2]) or 0
		places[i] = { at[1], at[2], z, 1 }
		shape:Fine(at[3] * 0.7, function(x, y, c)
			return (x - at[1]) ^ 2 + (y - at[2]) ^ 2 + (c - z) ^ 2 < (at[3] * 1.4) ^ 2
		end)
	end
	if #places > 0 then
		shape:Dents(places, 0.5, 0.2, 1, 0.55)
	end
	return { Craft.piece(shade(shape, true):Add(face):Scale(size), "SmoothPlastic") }
end

local Kit = {
	-- The cook was four years old. Best pie ever.
	["clay/food_mudpie"] = function()
		local pie = pot("0 0, 1.45 0, 1.95 1.4, 2.2 1.6, 2 1.85, 1.6 1.75", 0xFFC066, 20, 5, 0.04)
		local mud = Shape.puff(
			P("0 1.5 0 1.72, 0.5 1.8 0.1 1.3, -0.75 2 -0.2 0.8, 0.45 2.75 -0.1 0.65"),
			{ detail = 4, blend = 0.3, colour = 0x9A5230 }
		):Flat(1.5)
		local face, wall = Shape.new(), pot("1.5 0, 2.08 1.6", GOLD, 24)
		eyes(wall, face, 0.9, 0, 1, 0x35A05A, 0.3)
		mouth(wall, face, 0.85, 0.5, 0, 0.62)
		local worm = limb("-0.85 2.4 0.2, -1 3.1 0.25, -0.75 3.6 0.35", 0.24, 0xFF7FA0, 1, 8)
		worm:Add(ball(0.8, 0xFF7FA0, 2), -0.75, 3.65, 0.35)
		face:Add(shade(worm):Add(tiny(0.15, -0.75, 3.7, 0.7)))
		face:Add(flower(1.5, WHITE):Turn(40, 0, -12), 0.5, 3.45, 0.35)
		return clay(FOOD, pie:Add(mud), face, "-0.55 2.1 0.5")
	end,

	-- Roasted on every side and very pleased with its tan.
	["clay/food_corn"] = function()
		local around, profile = 9, { { 0, 0.3 } }
		for i = 0, 16 do
			local t = i / 16
			local r = 1.2 * math.sin(math.pi * (0.24 + 0.62 * t)) ^ 0.6
			profile[i + 2] = { r * (if i % 2 == 1 then 1.05 else 0.93), 0.4 + 3.1 * t }
		end
		table.insert(profile, { 0, 3.55 })
		local cob = Shape.lathe(profile, {
			sides = around * 2,
			colour = 0xFFD23C,
			soft = 180,
			wave = function(a)
				return 1 + 0.07 * math.cos(a * around)
			end,
		})
		cob:Paint(function(x, y, z)
			local turn, row = math.atan2(z, x) / 2 / math.pi * around, (y - 0.4) / 3.1 * 8
			local cell = math.floor(turn + 0.5) * 7 + math.floor(row) * 5
			local deep = math.abs(row % 1 - 0.5) > 0.3 or math.abs(turn - math.floor(turn + 0.5)) > 0.3
			return if deep then 0xFFAE2A elseif cell % 11 == 3 then 0xF0953A else 0xFFE358
		end)
		local face = Shape.new()
		leaves(face, 5, 0.31, 0, 0.25, 0, "0.95 0.1, 1.4 0.7, 2 1.35", 0.6, 0.25)
		local butter = Shape.box(V(1.05, 0.42, 0.9), { round = 0.12, colour = 0xFFF2A0, soft = 180 })
		shade(face:Add(butter:Turn(4, 24, -9), 0.1, 3.65, 0.1))
		local wall = pot("1.12 0.4, 1.32 1.5, 1.25 2.6, 1 3.5", GOLD, 20)
		for _, side in SIDES do
			local glass = dome(1.02, 0.8, 0.2, 0x33264A, 14)
			glass:Add(dome(0.34, 0.16, 0.05, 0x9C8CFF, 8):Turn(0, 0, 30), -0.16, 0.14, 0.17)
			on(wall, glass, side * 0.56, 2.45, face, 0.05, true)
		end
		on(wall, line("-0.25 0 0, 0 0.1 0, 0.25 0 0", 0.08, 0x33264A), 0, 2.52, face, 0.12)
		on(wall, line("-0.4 -0.05 0, 0 -0.16 0, 0.35 0.02 0, 0.46 0.18 0", 0.075), 0.05, 1.75, face, 0.06)
		return { Craft.piece(shade(cob, true):Add(face):Scale(FOOD), "SmoothPlastic") }
	end,

	-- Do not wake it. It bites back.
	["clay/food_dumpling"] = function()
		local bun = Shape.lathe(
			P("0 0.15, 1.5 0.15, 1.95 0.7, 1.95 1.3, 1.5 2, 0.8 2.45, 0.4 2.65, 0.6 3, 0.3 3.2, 0 3.1"),
			{ sides = 32, smooth = 1, colour = 0xFFE9C4, soft = 180 }
		)
		bun:Warp(function(x, y, z)
			local up = math.clamp(y - 1.5, 0, 1)
			local r = 1 + 0.16 * up * math.cos(math.atan2(z, x) * 8 + up * 1.8)
			return x * r, y, z * r
		end)
		local face, wall = Shape.new(), ball(V(3.96, 3.4, 3.96), WHITE, 3):Move(0, 1.05, 0)
		eyes(wall, face, 0.95, 0, 1.2, false, 0, 0.75)
		on(wall, dome(0.3, 0.26, 0.1, 0xB04A4A), 0, 0.72, face, 0.02, true)
		leaves(face, 5, 0.31, 0, 0.1, 0, "1.6 0.04, 2.35 0.25", 0.8, 0.16)
		local out = clay(FOOD, bun, face)
		local bubble = ball(0.85, 0xBFEBFF, 3):Add(ball(0.2, WHITE, 1), -0.18, 0.22, 0.34)
		bubble:Move(0.27, 0.72, 2.25)
		out[2] = Craft.piece(bubble:Scale(FOOD), "SmoothPlastic", { transparency = 0.35 })
		return out
	end,

	-- Somebody mixed all the colours. It has not forgiven them.
	["clay/toy_ball"] = function()
		local body = ball(3.72, 0xFF8A3C, 5)
		body:Split(function(x, y, z)
			return math.sin(y * 1.5 + x * 0.8 + 0.9 * math.sin(x * 1.3 + z)) - 0.35
		end, 0x35C4B0)
		body:Split(function(x, y, z)
			return math.sin(x * 1.5 - y * 1.1 + math.sin(z * 1.4 + y)) - 0.62
		end, 0xFF6F9A)
		local face = Shape.new()
		on(body, eye(1.2, 0.3, -0.2, 0x8A5BE0), -0.62, 0.35, face, -0.32, true)
		on(body, eye(0.85, -0.4, -0.2, 0x8A5BE0), 0.66, 0.42, face, -0.2, true)
		on(body, line("-0.55 0.2 0, 0 0 0, 0.5 -0.22 0", 0.14), -0.62, 1.05, face, 0)
		on(body, line("-0.42 -0.2 0, 0 0 0, 0.45 0.26 0", 0.14), 0.66, 0.92, face, 0)
		on(body, line("-0.5 -0.18 0, -0.2 0.06 0, 0.2 0 0, 0.5 -0.22 0", 0.1), 0.05, -0.72, face, -0.02)
		return clay(0.475, body, face, "-1.2 -0.6 0.5, 1.25 -0.45 0.5")
	end,

	-- Wants a hug. Nobody ever stays long.
	["clay/hat_pot"] = function()
		local body =
			pot("1.7 -0.85, 1.75 -0.3, 1.95 0.9, 2.3 0.95, 2.4 1.5, 2.05 1.55, 1.9 1.2, 0 1.25", 0xF08A52, 24)
		body:Paint(function(x, y, z, _, _, _, colour)
			return if x * x + z * z < 3.7 and y > 1.15 then 0x8A4A2E else colour
		end)
		local face, wall = Shape.new(), pot("1.72 -0.8, 1.98 1", GOLD, 24)
		eyes(wall, face, 0.75, 0, 0.35, 0x6B4A2E, 0.8, 0.7, 0xFF5F52)
		on(wall, arc(0.55, -0.24, 0.07), 0, -0.1, face, 0.04)
		local green = 0x4DBB5A
		local cactus = pot("0.95 1.1, 1.08 1.9, 1.05 2.8, 0.7 3.5, 0 3.75", green, 24, 8, 0.06)
		for _, side in SIDES do
			cactus:Add(limb("0.8 2.1 0, 1.7 2.1 0.15, 1.95 2.6 0.25, 1.95 3.15 0.3", 0.36, green, side, 9))
		end
		for _, at in
			P(
				"-0.7 1.75 0.8, 0.7 1.75 0.8, 2 2.6 0.55, 1.9 3.05 0.63, -1.9 2.6 0.55, -2 3.05 0.63, 0 1.75 1.05"
			)
		do
			face:Add(ball(0.17, 0xFFF6C8, 1), at[1], at[2], at[3])
		end
		local skin = pot("1.08 1, 1.1 2.8, 0.75 3.5", WHITE, 20)
		eyes(skin, face, 0.62, 0, 2.75, 0x2F8F4A, 0.5, 0.6, 0xFF8FA0)
		mouth(skin, face, 0.55, 0.36, 0, 2.4)
		face:Add(flower(1.6, 0xFF6FA8):Turn(24, 0, -28), 0.45, 3.68, 0.15)
		return clay(HAT, body:Add(cactus), face, "-1.35 0.1 0.5")
	end,

	-- Very small arms. Very big plans.
	["clay/hat_dino"] = function()
		local face, green = Shape.new(), 0x6CCB52
		local hood = pot("1.75 -0.95, 2.15 -0.9, 2.35 -0.2, 2.2 0.9, 1.6 1.8, 0.8 2.2, 0 2.3", green, 24)
		hood:Warp(function(x, y, z)
			return x, if y < 0 then y + 0.14 * math.max(z, 0) else y, z
		end)
		local snout = ball(V(2.9, 1.5, 1.7), green, 4, 2.4):Move(0, 0.6, 1.95)
		hood:Add(snout)
		for i = 0, 3 do
			local spike, big = pot("0.55 0, 0.4 0.45, 0 1.1", 0xFF9A3C, 8), 1.2 - 0.13 * i
			local a = math.rad(8 - 34 * i)
			face:Add(
				spike:Scale(0.55, big, big):Turn(math.deg(a), 0, 0),
				0,
				math.cos(a) * 2.2 - 0.1,
				math.sin(a) * 2.15
			)
		end
		for _, side in SIDES do
			hood:Add(ball(1.3, green, 3), side * 0.85, 1.75, 1)
			hood:Add(limb("2.1 0.1 0.9, 2.65 -0.1 1.35, 2.6 -0.15 1.8", 0.24, green, side, 7))
			face:Add(pot("0 -0.42, 0.14 -0.2, 0.2 0", WHITE, 8), side * 0.75, 0.05, 2.45)
			face:Add(ball(0.14, WHITE, 1), side * 2.72, -0.15, 1.98)
			face:Add(ball(0.14, WHITE, 1), side * 2.5, -0.15, 2.02)
		end
		shade(face)
		for _, side in SIDES do
			on(hood, dome(0.18, 0.24, 0.05, 0x2E6B2E, 8), side * 0.32, 0.98, face, 0, true)
			on(hood, dome(0.6, 0.4, 0.1, 0xFFA05A), side * 1.12, 0.55, face, 0, true)
			on(hood, eye(1.05, -side * 0.5, -0.2, 0xE08A1E), side * 0.85, 1.8, face, -0.22, true)
		end
		on(snout, arc(1.7, -0.3, 0.08), 0, 0.35, face, 0.03)
		return clay(HAT, hood, face, "-1.7 0.7 0.5")
	end,

	-- It must sneeze. It must not sneeze.
	["clay/hat_volcano"] = function()
		local hill = pot(
			"1.7 -0.75, 2.5 -0.75, 2.5 -0.4, 1.95 0.9, 1.35 2.1, 1.1 2.7, 0.8 2.7",
			0xD07A52,
			24,
			5,
			0.035
		)
		local face, wall = Shape.new(), pot("2.5 -0.4, 1.97 0.9, 1.35 2.1, 1.1 2.7", WHITE, 24)
		local hot = pot("1.35 2, 1.4 2.15, 1.3 2.65, 0.95 2.85, 0 2.95", 0xFF7A1E, 30)
		hot:Warp(function(x, y, z)
			if y > 2.4 then
				return x, y, z
			end
			local a = math.atan2(z, x)
			local down = y + 0.2 - math.max(0, math.sin(a * 5 + 2.2)) * (0.75 + 0.45 * math.sin(a * 2 + 1))
			local far = 2.03 + 0.48 * (0.9 - down)
			return math.cos(a) * far, down, math.sin(a) * far
		end)
		face:Add(shade(hot))
		for _, at in P("0.1 3.35 0 0.95, 0.65 3.75 -0.1 0.7, -0.4 3.8 0.1 0.8, 0.15 4.35 0 0.65") do
			face:Add(shade(ball(at[4], 0xFFF6EA, 2)), at[1], at[2], at[3])
		end
		for _, side in SIDES do
			local lid = line("0.32 0.28 0, -0.25 0 0, 0.32 -0.24 0", 0.11, INK, side)
			on(wall, lid, side * 0.62, 1.15, face, 0.05)
			on(wall, dome(1.15, 1, 0.5, 0xFF6A5A, 14), side * 1.1, 0.2, face, -0.05, true)
			local brow = line("-0.36 0.12 0, 0 0.1 0, 0.36 -0.1 0", 0.1, 0x6B3424, side)
			on(wall, brow, side * 0.66, 1.62, face, 0.05)
		end
		on(wall, line("-0.28 0 0, -0.14 0.1 0, 0 -0.04 0, 0.14 0.1 0, 0.28 0 0", 0.075), 0, 0.12, face, 0.05)
		-- The only one who still goes on holiday here.
		face:Add(shade(limb("2.05 0.3 0.5, 2.35 1.1 0.55, 2.3 1.75 0.6", 0.11, BROWN, 1, 6)))
		leaves(face, 5, 0.4, 2.3, 1.75, 0.6, "0.45 0.25, 0.85 -0.1", 0.24, 0.35)
		return clay(HAT, hill, face, "-1.6 -0.35 0.4")
	end,
}

for name, fn in Kit do
	Kit[name] = function(make)
		Shape, Craft = make.Shape, make.Craft
		return fn()
	end
end
return Kit
