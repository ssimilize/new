-- Food, toys and hats of Plush Hills: felt, yarn, a thread that shows. Built four units wide, made small at the end.
local Bits = require(script.Parent.Parent.Parent.Decor.Bits)

local INK, WHITE = 0x33233F, 0xFFFFFF
local RED, ROSE, LEAF, CREAM, GOLD = 0xFF4F63, 0xFF9DC4, 0x5CC46E, 0xFFF1D6, 0xFFC95A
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
local function pot(text, colour, sides, folds, deep)
	local wave = folds and function(a)
		return 1 + deep * math.cos(a * folds)
	end
	return Bits.open(Shape, P(text), colour, sides or 20, 1, { soft = 180, wave = wave })
end

local function tube(points, radius, colour, sides, smooth, flat)
	local more = { sides = sides, smooth = smooth, cap = "round", colour = colour, soft = 180, flat = flat }
	return Shape.tube(points, radius, more)
end

local function limb(text, radius, colour, side, sides, flat)
	return tube(P(text, side), radius, colour, sides or 8, 2, flat)
end

local function ball(size, colour, detail, square)
	return Shape.ball(size, detail or 2, square):Soft(180):Paint(colour)
end

-- Soft light and shade. body: what the thing is made of, else a small part of it.
local function shade(shape, body)
	local Colour, L = Shape.Colour, Shape.LIGHT
	shape:Paint(function(_, _, _, nx, ny, nz, colour)
		local lit = nx * L[1] + ny * L[2] + nz * L[3]
		colour = Colour.dark(colour, 0.22 * math.clamp(0.25 - lit, 0, 1))
		return Colour.light(colour, 0.22 * math.clamp(lit - 0.4, 0, 1))
	end)
	shape:Calm(0.67)
	return if body then shape else shape:Minor()
end

-- Two loops and a knot, facing +z.
local function bow(width, colour, knot)
	local out = ball(0.24, knot or colour, 2):Move(0, 0, 0.08)
	for _, side in SIDES do
		out:Add(ball(V(0.52, 0.4, 0.2), colour, 2, 2.6):Turn(0, 0, side * 16), side * 0.29, 0.03, 0)
	end
	return shade(out:Scale(width))
end

-- A star of felt.
local function star(size)
	return disc(size, size, GOLD, 20):Warp(function(x, y, z)
		local far = 0.72 + 0.28 * math.sin(5 * math.atan2(y, x))
		return x * far, y * far, z
	end)
end

-- A bobble of cut wool.
local function bobble(size, colour)
	return shade(ball(size, colour, 3):Lumps(size * 0.16, size * 0.28, 2))
end

-- Stitches along the line where a field on the skin is 0.
local function sew(body, into, field, colour, gap)
	local more = { spacing = gap or 0.42, length = 0.3, width = 0.09, colour = colour or CREAM }
	return into:Add(Craft.Details.stitches(body, field, more):Calm(0.8))
end

local function thread(text, thick, colour, side)
	return limb(text, thick, colour or INK, side, 4):Calm(0.8):Minor()
end

-- A face of felt laid on a body.
local function smile(body, into, size, x, y, options)
	return on(body, Bits.face(Shape, size, options), x, y, into)
end

-- Two beads and a smile for those who only live there.
local function tiny(size, x, y, z)
	local out = Bits.arc(Shape, 1.3, -0.5, 0.26):Move(0, -0.8, 0)
	for _, side in SIDES do
		out:Add(disc(1, 1.2, INK, 9), side, 0, 0)
		out:Add(disc(0.4, 0.4, WHITE, 6), side - 0.15, 0.3, 0.08)
	end
	return out:Scale(size):Move(x, y, z)
end

local function plush(size, body, face)
	return { Craft.piece(shade(body, true):Add(face):Scale(size), "SmoothPlastic") }
end

local Kit = {
	-- Blushes when it is looked at. That is why it is red.
	["plush/food_berry"] = function()
		local body = pot("0 0, 0.75 0.12, 1.5 0.95, 1.95 1.95, 1.75 2.75, 1 3.1, 0 3", RED, 20)
		local face = Shape.new()
		-- Seeds are single stitches.
		for _, at in P("-1.25 2.35, 1.25 2.35, 0 2.65, -0.65 0.65, 0.62 0.6, 0 0.35") do
			on(body, ball(V(0.13, 0.3, 0.1), 0xFFE9A0, 1):Minor(), at[1], at[2], face, 0.02, true)
		end
		face:Add(face:Clone():Turn(0, 180, 0))
		on(body, ball(V(0.13, 0.3, 0.1), 0xFFE9A0, 1):Minor(), 0, 1.6, face, 0.02, true)
		smile(
			body,
			face,
			2.1,
			0,
			1.6,
			{ lash = true, look = { 0.9, -0.7 }, iris = 0x3E9A4E, cheeks = 0xFFA0B8, lid = false }
		)
		local cap = pot("2 2.62, 1.2 3.2, 0 3.35", LEAF, 25, 5, 0.2)
		cap:Add(limb("0 3.2 0, 0.1 3.7 0, 0.5 3.95 0", 0.2, 0x3FA558, 1, 7))
		sew(cap, face, function(x, _, z)
			return math.sqrt(x * x + z * z) - 1.15
		end, 0xC9F5C0, 0.5)
		return plush(FOOD, body:Add(cap), face)
	end,

	-- Not quite finished: the needle still hangs from its smile.
	["plush/food_button"] = function()
		local body =
			pot("0 0.4, 1.4 0.4, 1.55 0.62, 1.85 0.58, 2 0.2, 1.9 -0.3, 1.5 -0.42, 0 -0.42", 0xEDB068, 24)
		body:Turn(90, 0, 0):Move(0, 1.98, 0)
		local face = Shape.new()
		for _, at in
			P("-0.85 3.05 0.36, 0.2 3.2 0.34, 1 2.85 0.38, -1.15 1.35 0.34, 0.75 0.85 0.36, -0.35 0.8 0.3")
		do
			local chip = shade(ball(V(at[3], at[3], 0.26), 0x7A4326, 2))
			face:Add(chip, at[1], at[2], 0.42)
		end
		sew(body, face, function(x, y, z)
			return if z > 0 then math.sqrt(x * x + (y - 1.98) ^ 2) - 1.72 else 1
		end, WHITE, 0.75)
		for _, side in SIDES do
			-- Eyes: buttons on a button.
			local eye = pot("0 0.1, 0.36 0.1, 0.44 0.2, 0.52 0", if side == 1 then 0x4FA8F5 else 0xFF6F91, 14)
			shade(eye:Turn(90, 0, 0))
			for _, turn in { 45, -45 } do
				eye:Add(Shape.box(V(0.44, 0.1, 0.08), { colour = INK }):Turn(0, 0, turn):Minor(), 0, 0, 0.14)
			end
			face:Add(eye, side * 0.62, 2.3, 0.42)
			face:Add(disc(0.5, 0.3, 0xFF9A8A, 14), side * 1.08, 1.75, 0.45)
		end
		face:Add(thread("-0.5 1.75 0.46, -0.25 1.5 0.48, 0.1 1.45 0.48, 0.45 1.75 0.46", 0.08, RED))
		face:Add(thread("0.45 1.75 0.46, 0.75 1.6 0.7, 0.8 1.1 0.8, 0.95 0.75 0.75", 0.045, RED))
		local needle = pot("0.09 0, 0.09 0.6, 0 0.95", 0xDCE6F5, 6)
		face:Add(shade(needle:Turn(0, 0, 160)), 0.92, 1, 0.76)
		return plush(FOOD, body, face)
	end,

	-- The meatball was here first and eats faster.
	["plush/food_spaghetti"] = function()
		local bowl = pot("0 0, 0.85 0, 0.95 0.3, 1.7 0.75, 2.12 1.5, 1.95 1.65, 1.8 1.5", 0x6FB2FF, 16)
		local heap = ball(V(3.6, 1.7, 3.6), 0xF5AE38, 2):Move(0, 1.35, 0)
		-- One long noodle, wound up like wool.
		for i, at in P("1.45 1.9 2, 1 2.35 1.25") do
			local points, last = {}, 12 * at[3]
			for k = 0, last do
				local a = k * math.pi / 6 + i * 2
				local r = at[1] + 0.2 * math.sin(a * 1.7) + 0.1 * k / 12
				points[k + 1] = { math.cos(a) * r, at[2] + 0.2 * math.sin(a * 2.6), math.sin(a) * r }
			end
			heap:Add(tube(points, 0.2, if i == 1 then 0xFFD25E else 0xFFE28C, 4, 0))
		end
		local face = Shape.new()
		sew(bowl, face, function(_, y)
			return y - 1.1
		end, WHITE, 0.95)
		local meat = ball(V(2.3, 2.1, 2.1), 0xB5623E, 3):Move(0, 3, 0.15)
		local skin = ball(V(2.36, 2.16, 2.16), RED, 5):Move(0, 3, 0.15)
		smile(skin, face, 1.6, 0, 3.1, { mood = "wow", cheeks = false, iris = 0x7A4A2A, look = { 0, -0.9 } })
		local slurp =
			limb("0 2.7 1.1, 0.02 2.55 1.6, 0.42 2.1 1.75, 0.3 1.7 2, 0.6 1.2 2.12", 0.13, 0xFFE28C, 1, 5)
		return plush(FOOD, bowl:Add(heap):Add(meat), face:Add(shade(slurp)))
	end,

	-- A cat that swallowed itself while playing.
	["plush/toy_ball"] = function()
		local body = ball(3.6, 0x7E5EDC, 3)
		local turns = P("20 75 -0.5, 20 75 0, 20 75 0.5, 12 -15 1.1, 12 -15 0.65, -15 20 -0.7, -15 20 -1.15")
		for i, at in turns do
			local points, r = {}, math.sqrt(1.78 ^ 2 - at[3] ^ 2)
			for k = 0, 17 do
				local a = k / 9 * math.pi
				points[k + 1] = { math.cos(a) * r, at[3], math.sin(a) * r }
			end
			local tone = if i % 3 == 0 then 0xC2A8FF else 0xA484FA
			local more = { closed = true, sides = 3, smooth = 0, colour = tone, soft = 180 }
			body:Add(Shape.tube(points, 0.21, more):Turn(at[1], 0, at[2]))
		end
		local face = Shape.new()
		smile(ball(3.8, WHITE, 4), face, 2.3, 0, 0.1, { mood = "cat", iris = 0x3FBF7A, cheeks = false })
		return plush(0.475, body, face)
	end,

	-- Sleeps. Its bobble does not: somebody has to keep watch.
	["plush/hat_nightcap"] = function()
		local path = "0 0 0, 0 1.1 0, 0.1 2.2 -0.1, 0.8 3.3 -0.2, 1.9 3.5 -0.1, 2.6 2.7 0.1"
		local cap = limb(path, function(t)
			return 2.1 * (1 - t) ^ 0.8 + 0.2
		end, 0x5566E8, 1, 18):Flat(-0.7)
		local face = Shape.new()
		smile(cap, face, 1.9, 0, 1.05, { mood = "sleep", cheeks = 0xFF8FC0, ink = 0x1E1B52 })
		for i, at in
			P("-0.7 2.1 0.66, 0.75 2.45 0.55, 0 2.95 0.45, -1.45 1.5 0.5, 1.45 1.55 0.5, 1.5 3.4 0.4")
		do
			local back = Shape.new()
			on(cap, star(at[3]):Turn(0, 0, i * 25), at[1], at[2], face, 0.05)
			on(cap:Clone():Turn(0, 180, 0), star(at[3]):Turn(0, 0, i * 25), -at[1], at[2] - 0.2, back, 0.05)
			face:Add(back:Turn(0, 180, 0))
		end
		-- A thick rim of wool.
		local rim = {}
		for i = 0, 23 do
			local a = i / 12 * math.pi
			rim[i + 1] = { math.cos(a) * 2.05, -0.35, math.sin(a) * 2.05 }
		end
		local wool =
			Shape.tube(rim, 0.42, { closed = true, sides = 7, smooth = 0, colour = 0xFFF6EE, soft = 180 })
		face:Add(shade(wool:Lumps(0.2, 0.5, 2)))
		face:Add(bobble(1.35, 0xFFF6EE), 2.65, 2.3, 0.15)
		return plush(HAT, cap, face:Add(tiny(0.22, 2.65, 2.3, 0.9)))
	end,

	-- Keeps the tea warm, or the head. It is not sure which.
	["plush/hat_teapot"] = function()
		local body = pot(
			"1.75 -0.85, 2.2 -0.8, 2.3 -0.4, 2.4 0.4, 2.2 1.3, 1.6 2, 0.8 2.3, 0 2.35",
			0xFF8FB4,
			32,
			16,
			0.018
		)
		body:Split(function(_, y)
			return -0.45 - y
		end, 0x7ED6C0)
		-- A lid knitted in zigzag.
		body:Split(function(x, y, z)
			return y - 1.62 - 0.13 * math.sin(math.atan2(z, x) * 11)
		end, CREAM)
		body:Split(function(_, y)
			return y - 1.98
		end, 0xFF8FB4)
		body:Add(limb("2.1 0.3 0, 2.9 0.5 0, 3.1 1.3 0, 3.6 1.6 0", function(t)
			return 0.52 - 0.24 * t
		end, 0x7ED6C0, 1, 9))
		body:Add(limb("-2 1.3 0, -2.9 1.45 0, -3.2 0.6 0, -2.8 -0.1 0, -2.1 0 0", 0.24, 0x7ED6C0, 1, 8))
		local face = Shape.new()
		smile(
			pot("2.36 -0.4, 2.44 0.4, 2.24 1.3", WHITE, 24),
			face,
			2,
			0,
			0.6,
			{ iris = 0x7A4BD0, mood = "cat" }
		)
		face:Add(bobble(1.25, CREAM), 0, 2.65, 0)
		-- The tea bag looks out.
		face:Add(thread("0.5 2.3 0.6, 1.3 2.05 1.2, 1.55 1.3 1.75", 0.05, WHITE))
		local tag = Shape.box(V(0.75, 0.8, 0.12), { round = 0.05, colour = GOLD })
			:Add(tiny(0.17, 0, 0.05, 0.08))
		face:Add(tag:Turn(-8, 36, -8):Minor(), 1.6, 0.95, 1.95)
		return plush(HAT, body, face)
	end,

	-- One ear listens. The other has the day off.
	["plush/hat_bunny"] = function()
		local fur = 0xFFF4EA
		local cap = pot("1.75 -0.9, 2.15 -0.8, 2.3 -0.1, 2.1 1, 1.4 1.75, 0.6 2.05, 0 2.1", fur, 18)
		local face = Shape.new()
		local function ear(text, wide, colour, side, flat)
			return limb(text, function(t)
				return wide * (0.55 + 0.45 * math.sin(math.pi * (0.1 + 0.8 * t)))
			end, colour, side, 8, flat)
		end
		cap:Add(ear("0.95 1.4 0, 1.15 2.8 -0.1, 1.2 4 -0.05, 1.1 4.9 0.1", 0.72, fur, -1, 0.45))
		face:Add(shade(ear("1 1.9 0.25, 1.15 2.8 0.2, 1.2 4 0.24, 1.12 4.6 0.36", 0.42, ROSE, -1, 0.3)))
		cap:Add(ear("0.95 1.4 0, 1.2 2.7 0, 1.9 3.5 0.3, 2.8 3.1 0.7", 0.72, fur, 1, 0.45))
		face:Add(shade(ear("1 1.9 0.3, 1.2 2.7 0.32, 1.85 3.3 0.62, 2.6 3 0.98", 0.42, ROSE, 1, 0.3)))
		smile(cap, face, 2, 0, 0.65, { iris = 0xE0568F, mood = "cat", cheeks = 0xFFA6C4 })
		on(cap, ball(V(0.42, 0.28, 0.2), 0xFF6F9A, 2):Minor(), 0, 0.5, face, 0.04, true)
		for _, side in SIDES do
			-- Two teeth, two paws.
			local tooth = Shape.box(V(0.26, 0.4, 0.12), { round = 0.05, colour = WHITE }):Minor()
			on(cap, tooth, side * 0.14, 0.02, face, 0.04, true)
			cap:Add(ball(V(0.95, 0.75, 0.8), fur, 2), side * 1.25, -0.6, 1.85)
			for _, x in { -0.14, 0.14 } do
				face:Add(thread("0 -0.4 2.27, 0 -0.68 2.27", 0.05, ROSE), side * 1.25 + x, 0, 0)
			end
		end
		face:Add(bow(1.6, 0x7ED6C0):Turn(-10, -10, 12), -1, 1.85, 0.85)
		face:Add(bobble(1.2, fur), 0, -0.1, -2.35)
		return plush(HAT, cap, face)
	end,

	-- Ticklish. A bad job for a feather.
	["plush/toy_feather"] = function()
		local body = tube(P("0 -1.7 0, 0.2 -3 0, 0.1 -4 0, -0.4 -4.8 0"), function(t)
			return 0.8 * math.sin(math.pi * (0.1 + 0.87 * t)) ^ 0.7
		end, 0x4FC4F0, 7, 2, 0.3)
		body:Paint(function(_, y)
			return if y < -4 then 0xFFD75E elseif y < -3.5 then ROSE else 0x4FC4F0
		end)
		for _, side in SIDES do
			body:Add(limb("0.5 -3.5 0, 0.95 -4 0.02", 0.24, ROSE, side, 5, 0.4))
		end
		local face = thread("0 0 0, 0.14 -0.5 0, -0.1 -1 0, 0 -1.6 0", 0.07, CREAM)
		face:Add(bow(1.7, RED, GOLD), 0, -1.6, 0.15)
		smile(body, face, 1.25, 0.12, -2.8, { mood = "laugh", cheeks = false })
		return plush(FOOD, body, face)
	end,
}

for name, fn in Kit do
	Kit[name] = function(make)
		Shape, Craft = make.Shape, make.Craft
		return fn()
	end
end
return Kit
