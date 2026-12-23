-- Food, toys and hats of Toon Meadows. Everything is built four units wide and made small at the end (see toon).
local Bits = require(script.Parent.Parent.Parent.Decor.Bits)

local GOLD, INK, WHITE = Bits.GOLD, Bits.INK, Bits.WHITE
local RED, BLUE, GREEN, PINK, ORANGE = 0xFF4F5A, 0x3FB4FF, 0x5FCB48, 0xFF9FD0, 0xFF8A2B
local on, V = Bits.on, Vector3.new
local FOOD, HAT, SIDES = 0.5, 0.25, { -1, 1 }
local Shape, Craft -- those of make: the same for all

local function disc(...)
	return Bits.disc(Shape, ...)
end
local function line(...)
	return Bits.line(Shape, ...)
end
-- A face laid on a body at x, y.
local function smile(body, into, size, x, y, options)
	return on(body, Bits.face(Shape, size, options), x, y, into)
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

-- Turned on a lathe.
local function pot(text, colour, sides, wave)
	return Bits.open(Shape, P(text), colour, sides or 22, 1, { soft = 180, wave = wave })
end

local function limb(text, radius, colour, side, sides)
	return Shape.tube(
		P(text, side),
		radius,
		{ sides = sides or 6, smooth = 2, cap = "round", colour = colour, soft = 180 }
	)
end

-- Thick in its middle.
local function leaf(text, wide, colour, side)
	return Shape.tube(P(text, side), function(t)
		return wide * (0.25 + 0.75 * math.sin(math.min(1, t * 0.86 + 0.12) * math.pi))
	end, { sides = 6, smooth = 2, flat = 0.6, cap = "point", colour = colour, soft = 180 })
end

local function ball(size, colour, detail)
	return Shape.ball(size, detail or 2):Soft(180):Paint(colour)
end

-- Two tones without ink: what sits on an inked body.
local function cel(shape, shade)
	local L = Shape.LIGHT
	shape:Paint(function(_, _, _, nx, ny, nz, colour)
		local light = nx * L[1] + ny * L[2] + nz * L[3]
		return if light > 0.1 then colour else Shape.Colour.dark(colour, shade or 0.2)
	end)
	return shape:Calm(0.7):Minor()
end

-- Ink and two tones, then what is drawn on. No strokes, no creases: dirt on small things.
local function toon(size, shape, face, options)
	local o, L, Colour = options or {}, Shape.LIGHT, Shape.Colour
	if o.trim ~= false then
		Bits.trim(shape, o.floor)
	end
	local plain = shape:Clone()
	shape:Split(
		function(_, _, _, nx, ny, nz)
			return nx * L[1] + ny * L[2] + nz * L[3] - 0.03
		end,
		nil,
		function(_, _, _, _, _, _, colour)
			local r, _, b = Colour.split(colour)
			local amount = (o.shade or 0.34) * (1.2 - 0.55 * Colour.bright(colour))
			return Colour.dark(colour, amount, math.clamp((r - b) / 170, 0, 0.9))
		end
	)
	shape:Calm(0.8):Hull(o.line or 0.13, INK, { of = plain, uneven = 0.3, below = 0.45 })
	return { Craft.piece(shape:Add(face):Scale(size), "SmoothPlastic") }
end

-- Two dots and a smile for those who only live there. glass: a lens for sunglasses.
local function tiny(size, x, y, z, glass)
	local out = disc(1.3, 1.5, INK, 10):Warp(function(a, b, c)
		return a, math.min(b, b * 0.2) - 0.75, c
	end)
	for _, side in SIDES do
		out:Add(disc(1, 1.3, INK, 9), side, 0, 0)
		if glass then
			out:Add(disc(2.3, 1.7, INK, 10), side * 1.1, 0.2, 0.04)
		end
		out:Add(disc(0.4, 0.4, WHITE, 6), side - 0.15, 0.3, 0.08)
	end
	return out:Scale(size):Move(x, y, z)
end

-- Paints a turned body by its sides: fn(degrees, height) -> colour or nil.
local function wedges(shape, fn)
	local f, x, y, z = shape.f, shape.x, shape.y, shape.z
	for t = 1, #f, 3 do
		local a, b, c = f[t], f[t + 1], f[t + 2]
		local turn = math.deg(math.atan2(z[a] + z[b] + z[c], x[a] + x[b] + x[c])) % 360
		local tone = fn(turn, (y[a] + y[b] + y[c]) / 3)
		if tone then
			shape.c[t], shape.c[t + 1], shape.c[t + 2] = tone, tone, tone
		end
	end
	return shape
end

local Kit = {
	-- So proud of its shine that the worm inside needs sunglasses.
	["toon/food_apple"] = function()
		local apple =
			pot("0 3, 0.55 3.4, 1.15 3.6, 1.72 3.42, 2.1 2.9, 2.2 2.2, 1.95 1.2, 1.45 0.4, 0.8 0", RED)
		local small = limb("0 2.9 0, 0.05 3.7 0, -0.25 4.4 0", 0.2, 0x9A5A35)
		small:Add(leaf("0.05 3.6 0, 0.8 4.4 0.2, 1.7 4.3 0.4", 0.5, GREEN))
		small:Add(limb("1.3 2.7 0.7, 1.95 3.1 1.1, 2.05 3.75 1.3", 0.34, 0xB6E85A))
		local face = cel(small)
		smile(apple, face, 2.4, 0, 1.65, { mood = "smirk", look = { 0, 0.9 }, iris = 0x35B26A, lid = false })
		on(apple, disc(0.4, 0.9, 0xFFE3DC, 12):Turn(0, 0, -34), -1.6, 2.5, face, 0.04)

		local spark = disc(1.3, 1.3, WHITE, 8):Warp(function(x, y, z)
			local k = if math.abs(x * y) > 0.02 then 0.36 else 1
			return x * k, y * k, z
		end)
		on(apple, spark, -1.15, 3.1, face, 0.2, true)
		face:Add(tiny(0.2, 2.05, 3.6, 1.7, true))
		return toon(FOOD, apple, face)
	end,

	-- It has just heard what carrots are for.
	["toon/food_carrot"] = function()
		local carrot =
			pot("0 3.75, 0.75 3.68, 1.25 3.4, 1.42 2.95, 1.12 1.7, 0.72 0.5, 0.36 0.02", ORANGE, 18)
		local green, face = Shape.new(), Shape.new()
		for _, side in SIDES do
			carrot:Add(limb("0.95 1.7 0, 1.65 1.15 0.4, 0.8 1.65 1.15", 0.19, ORANGE, side, 5))
			-- Its hair stands on end.
			green:Add(leaf("0.3 3.5 0, 0.7 4.2 0, 1.45 4.45 0.1", 0.27, GREEN, side))
			green:Add(leaf("0.15 3.5 0, 0.35 4.2 0, 0.78 4.93 0.1", 0.27, 0x43AE49, side))
			local eye = disc(1, 1.2, INK, 16)
			eye:Add(disc(0.84, 1.04, WHITE, 16), 0, 0, 0.03)
			eye:Add(disc(0.3, 0.36, INK, 10), -side * 0.08, 0.08, 0.06)
			on(carrot, eye, side * 0.51, 2.65, face)
			on(carrot, line({ { -side * 0.28, 0.14 }, { side * 0.28, -0.14 } }, 0.14), side * 0.6, 3.42, face)
			local drop = pot("0 0.5, 0.15 0.1, 0.2 -0.1, 0 -0.26", 0x8FDCFF, 8)
			face:Add(cel(drop):Turn(0, 0, -42 * side), side * 1.78, 3.35, 0.5)
		end
		green:Add(leaf("0 3.5 0, 0 4.3 -0.1, 0.05 5.1 0", 0.27, GREEN))
		face:Add(cel(green))
		local mouth = disc(0.66, 0.9, INK, 14)
		mouth:Add(disc(0.42, 0.38, 0xFF7F96, 12), 0, -0.2, 0.03)
		on(carrot, mouth, 0, 1.6, face)
		for _, at in P("-1.05 3.05 0.5, 0.3 0.85 0.55, -0.25 0.45 0.4") do
			on(carrot, disc(at[3], 0.13, 0xD9571C, 10), at[1], at[2], face, 0.03)
		end
		return toon(FOOD, carrot, face)
	end,

	-- A cell so full of honey that it licks its own lips, and a bee that had some too.
	["toon/food_honey"] = function()
		local wax, face = Shape.new(), Shape.new()
		for i, at in P("0 2.1 2.1 1.6, 2.1 0.85 0.85 1.2, -2.1 3.1 0.7 1.2") do
			local cell = Shape.slab(Bits.ring(6, at[3]), at[4], { round = at[3] * 0.17, colour = 0xFFC93C })
				:Turn(0, 0, 30)
			wax:Add(if i == 1 then cell else cell:Minor(), at[1], at[2], 0)
			local pool = disc(at[3] * 1.55, at[3] * 1.55, 0xF58E1E, 6, 0xFFC63F):Turn(0, 0, 30)
			face:Add(pool, at[1], at[2], at[4] / 2 + 0.03)
		end
		-- Honey runs over the edge.
		local run = P("1.95 3.15, 0 4.4, -1.95 3.15")
		for i = 0, 20 do
			local u = i / 10 - 1
			local fall = 0.3 + (0.55 - 0.35 * u) * (1 + math.sin(u * 7.9 + 0.9)) / 1.6
			table.insert(run, { u * 1.95, 3.95 - 1.05 * math.abs(u) - fall })
		end
		wax:Add(Shape.slab(run, 2.5, { colour = 0xFF8F1C }):Minor())
		local lick =
			Bits.face(Shape, 2.1, { mood = "tongue", iris = 0xC2601A, look = { 0, -0.5 }, lid = false })
		face:Add(lick, 0, 1.7, 0.9)
		face:Add(disc(0.7, 0.2, 0xFFE2A0, 10):Turn(0, 0, 32), -0.9, 3.5, 1.28)
		local bee, small = ball(V(1.35, 1.1, 1), GOLD, 3), Shape.new()
		for _, side in SIDES do
			small:Add(ball(V(0.5, 0.85, 0.14), 0xD8F1FF, 1):Turn(0, 0, side * -28), side * 0.32, 0.8, -0.15)
		end
		bee:Split(function(x)
			return 0.13 - math.abs(math.abs(x + 0.02) - 0.42)
		end, INK)
		cel(bee:Add(small)):Add(tiny(0.18, -0.02, 0.05, 0.53))
		face:Add(bee:Turn(0, 0, -12), 1.2, 4.45, 0.1)
		return toon(FOOD, wax, face, { floor = 0 })
	end,

	-- Laughs whatever happens to it. Behind: a plaster from the last pet that had it in its teeth.
	["toon/toy_ball"] = function()
		local ring =
			"0 1.87, 0.82 1.68, 1.47 1.15, 1.72 0.73, 1.84 0.33, 1.84 -0.33, 1.72 -0.73, 1.47 -1.15, 0.82 -1.68, 0 -1.87"
		local skin = wedges(pot(ring, GOLD, 24), function(turn, y)
			return math.abs(y) < 1.18 and (if turn % 120 < 60 then WHITE else BLUE)
		end)
		skin:Turn(90, 0, 0)
		local face = Shape.new()
		for _, turn in { 40, -40 } do
			local strip = Shape.box(V(1.7, 0.5, 0.18), { round = 0.07, colour = 0xFFE1BF })
			face:Add(strip:Turn(0, 0, turn), 0, 0, 1.8)
		end
		face:Calm(0.9):Turn(0, 180, 0)
		smile(skin, face, 2.3, 0, 0.1, { mood = "laugh" })
		return toon(FOOD, skin, face, { trim = false })
	end,

	-- A pan that wants to be a flying saucer. Its pilot is an egg.
	["toon/toy_disc"] = function()
		local pan = pot("1.4 -0.36, 1.9 -0.05, 2.12 0.24, 1.85 0.24, 1.6 -0.08, 0 -0.1", 0x6B7FE8, 18)
		for _, side in SIDES do
			pan:Add(
				Shape.tube(
					P("1.95 0.05 0.75, 2.4 0.1 0.45, 2.4 0.1 -0.45, 1.95 0.05 -0.75", side),
					0.15,
					{ sides = 4, smooth = 1, colour = RED, open = true, soft = 180 }
				)
			)
		end
		local egg = pot("0 0.12, 1.2 0.1, 1.45 -0.06", WHITE, 16, function(a)
			return 0.95 + 0.1 * math.sin(a * 3 + 1) + 0.05 * math.sin(a * 5)
		end)
		egg:Add(pot("0 0.44, 0.65 0.38, 0.98 0.1", 0xFFB92E, 12))
		cel(egg, 0.1)
		local face = tiny(0.34, 0, 0.12, 0)
		face:Add(Bits.mouth(Shape, 0.7, 0.45, { teeth = false }), 0, -0.12, 0.05)
		egg:Add(face:Turn(-90, 0, 0), 0, 0.47, 0)
		Bits.around(6, function(a, i)
			local lamp = ball(0.36, if i % 2 == 0 then GOLD else 0x7CF0C0, 1)
			egg:Add(lamp:Calm(0.9), math.cos(a) * 1.93, 0.26, math.sin(a) * 1.93)
		end, math.pi / 6)
		return toon(FOOD, pan, egg, { trim = false, line = 0.1 })
	end,

	-- Blows its own horn.
	["toon/hat_party"] = function()
		local hat = pot("1.85 -0.5, 1.58 0.5, 1.31 1.5, 1.03 2.5, 0.72 3.4, 0.42 4.1, 0.12 4.7", PINK, 20)
		hat:Split(function(x, y, z)
			return math.sin(y * 1.9 + 2 * math.atan2(z, x) + 0.9)
		end, 0xFF5FA8, 0x58CFFF)
		hat:Add(pot("1.7 -0.75, 2.15 -0.8, 2.25 -0.4, 1.6 -0.1", GOLD, 22, function(a)
			return 1 + 0.05 * math.sin(a * 11)
		end))
		local curl = P(
			"0.75 0.25 2.1, 1.65 0.24 2.75, 2.05 0.36 2.75, 2.28 0.7 2.75, 2.2 1.08 2.75, 1.88 1.27 2.75, 1.55 1.17 2.75, 1.45 0.88 2.75, 1.62 0.68 2.75"
		)
		local horn =
			Shape.tube(curl, 0.24, { sides = 6, smooth = 1, flat = 0.45, colour = 0xFFF07A, soft = 180 })
		horn:Add(Shape.tube(P("0.05 0.4 1.5, 0.8 0.25 2.15"), { 0.12, 0.3 }, { sides = 8, colour = RED }))
		local face = cel(horn)
		smile(hat, face, 1.8, 0, 1, { mood = "sleep", cheeks = 0xFF4F7A })
		for _, at in P("0 5 0 1.1, 0.5 4.85 0 0.8, -0.45 4.8 0 0.8, 0.05 4.75 0.4 0.8") do
			face:Add(cel(ball(at[4], GOLD), 0.14), at[1], at[2], at[3])
		end
		return toon(HAT, hat, face)
	end,

	-- A chef with a moustache, very sure of his soup.
	["toon/hat_chef"] = function()
		local hat = pot("1.6 -0.6, 1.76 -0.65, 1.7 0, 1.68 1.2, 1.45 2", WHITE, 20)
		local puffs = { { 0, 3.4, 0, 1.6 } }
		Bits.around(7, function(a)
			table.insert(puffs, { math.cos(a) * 1.4, 2.85, math.sin(a) * 1.4, 1.05 })
		end, math.pi / 2)
		hat:Add(Shape.puff(puffs, { detail = 5, blend = 0.1, centre = { 0, 2.9, 0 } }):Flat(2.1))
		local face = limb("1.75 0.2 0.2, 2.15 2 0.3", 0.13, 0xD99A55)
		face:Add(ball(V(0.8, 1.05, 0.4), 0xD99A55):Turn(0, 0, -12), 2.3, 2.5, 0.35)
		for _, side in SIDES do
			face:Add(leaf("0.02 0.6 1.85, 0.6 0.38 1.8, 1.2 0.5 1.55, 1.35 0.93 1.35", 0.33, 0x6B3A2A, side))
		end
		cel(face)
		smile(hat, face, 1.8, 0, 0.95, { mood = "wow", look = { 0.5, 0.2 }, iris = 0x9A6A3A })
		on(hat, line(P("-0.4 -0.1, 0 0.12, 0.42 0.02"), 0.17), 0.62, 1.77, face, 0.12)
		return toon(HAT, hat, face, { shade = 0.2, trim = false })
	end,

	-- Paper, but nobody may laugh.
	["toon/hat_crown"] = function()
		local crown = pot("1.75 -0.6, 1.75 0, 1.75 2, 1.6 2, 1.6 0, 1.6 -0.6", GOLD, 32)
		crown:Soft(50):Warp(function(x, y, z)
			local peak = math.abs(math.atan2(z, x) / math.pi * 4 % 1 - 0.5)
			return x * (1 + 0.05 * y), if y > 1 then 3.3 - 3 * peak else y, z * (1 + 0.05 * y)
		end)
		wedges(crown, function(_, y)
			return y < 0 and 0xFF6A7C
		end)
		local face = Shape.new()
		Bits.around(8, function(a, i)
			local jewel = ball(0.55, if i % 2 == 0 then RED else BLUE)
			face:Add(cel(jewel), math.cos(a) * 2, 3.45, math.sin(a) * 2)
		end, math.pi / 8)
		local wall = pot("1.7 -0.6, 2.01 3", GOLD, 32)
		smile(wall, face, 2.1, 0, 0.95, { mood = "grump", iris = 0x7A5BE0 })
		-- A monocle on a thread.
		local glass =
			Shape.tube(Bits.ring(14, 0.6), 0.07, { closed = true, smooth = 0, sides = 4, colour = 0xB86A10 })
		on(wall, glass:Calm(0.8):Minor(), 0.65, 1.25, face, 0.13, true)
		face:Add(line(P("1.15 0.85 1.7, 1.55 0.2 1.35, 1.75 0.7 0.9"), 0.08, 0xB86A10))
		return toon(HAT, crown, face, { trim = false })
	end,

	-- Looks up at its propeller and hopes.
	["toon/hat_propeller"] = function()
		local cap = pot("1.9 -0.7, 2.1 -0.75, 2.14 0, 1.95 0.8, 1.45 1.55, 0.75 1.98, 0 2.1", RED, 24)
		wedges(cap, function(turn)
			return ({ RED, GOLD, BLUE, WHITE })[(turn + 45) % 360 // 90 % 4 + 1]
		end)
		local visor = Shape.ball(V(3, 0.3, 2.2), 3):Soft(180):Paint(BLUE)
		cap:Add(visor:Turn(12, 0, 0), 0, -0.5, 2)
		cap:Add(limb("0 1.9 0, 0 2.7 0", 0.16, GOLD))
		for _, side in SIDES do
			local blade =
				Shape.ball(V(1.9, 0.75, 0.2), 2):Soft(180):Paint(if side == 1 then GREEN else ORANGE)
			cap:Add(blade:Turn(side * 60, 0, 0), side * 1.05, 2.75, 0)
		end
		local face = cel(ball(0.55, RED)):Move(0, 2.85, 0)
		smile(cap, face, 2, 0, 0.62, { look = { 0, 1 }, cheeks = 0xFF7A8C })
		return toon(HAT, cap, face)
	end,

	-- Shy, and glad to have a stem at last. The little one grew in the night.
	["toon/hat_mushroom"] = function()
		local cap = pot("1.6 -0.35, 2.4 -0.4, 2.55 0.1, 2.3 1.1, 1.6 1.9, 0.8 2.3, 0 2.4", RED, 24)
		local small = pot("0.3 1.6, 0.26 2.7", 0xFFF3DC, 10)
		small:Add(pot("0.3 2.5, 0.75 2.6, 0.7 2.95, 0.4 3.25, 0 3.35", 0xFFB52E, 14))
		cap:Add(small:Turn(0, 0, -14), 0.5, 0.15, 0)
		local face = Shape.new()
		for _, at in P("-1.75 0.9 0.8, 1.85 1 0.7, -0.75 1.95 0.75, 0.55 1.85 0.5") do
			on(cap, disc(at[3], at[3] * 0.94, 0xFFF6EA, 14), at[1], at[2], face, 0.05)
		end
		face:Add(face:Clone():Turn(0, 180, 0))
		smile(cap, face, 2, 0, 0.55, { mood = "cat", look = { 0.5, 0.5 }, cheeks = 0xFFA0B4 })
		face:Add(tiny(0.17, 1.2, 2.98, 0.76))
		return toon(HAT, cap, face)
	end,
}

for name, fn in Kit do
	Kit[name] = function(make)
		Shape, Craft = make.Shape, make.Craft
		return fn()
	end
end
return Kit
