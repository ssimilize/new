-- Hats and the ball of Sneezy Spring: everything wakes up and sprouts. Four units = a head.
local Bits = require(script.Parent.Parent.Parent.Decor.Bits)

local GOLD, INK, WHITE = Bits.GOLD, Bits.INK, Bits.WHITE
local GREEN, LEAF, PINK, ROSE, BUTTER = 0x7ED957, 0x3FA65A, 0xFFA9C9, 0xFF6F9F, 0xFFE27A
local SKY, SOIL, RED, CREAM, ORANGE = 0x8FD8FF, 0x9A6A48, 0xFF4F5A, 0xFFF6E0, 0xFF9A3C
local VIOLET = 0x8A5FD0
local on, V, SIDES, HAT = Bits.on, Vector3.new, { -1, 1 }, 0.25
local cos, sin = math.cos, math.sin
local Shape, Craft, Colour, light -- set by make: the same for all
local face -- what is drawn on the hat, without ink

local function disc(...)
	return Bits.disc(Shape, ...)
end
-- "0 3, 0.5 3.4" -> { { 0, 3 }, { 0.5, 3.4 } }; mirrored in x with side = -1.
local function P(text, side)
	local out = {}
	if type(text) == "table" then
		return text
	end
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

local function pot(path, colour, sides)
	return Bits.open(Shape, P(path), colour, sides or 20, 1, { soft = 180 })
end
local function limb(path, radius, colour, side, sides, smooth, closed)
	return Shape.tube(P(path, side), radius, {
		sides = sides or 6,
		smooth = smooth or 1,
		closed = closed,
		cap = "round",
		colour = colour,
		soft = 180,
	})
end
local function ball(size, colour, detail)
	return Shape.ball(size, detail or 2):Soft(180):Paint(colour)
end
local function skin(balls, centre, detail, colour)
	return Shape.puff(balls, { detail = detail, blend = 0.12, centre = centre, colour = colour, soft = 180 })
end

-- Discs: width, height, colour, x, y.
local function nest(list)
	local out = Shape.new()
	for i, d in list do
		out:Add(disc(d[1], d[2], d[3], if d[1] > 1.02 then 18 else 12), d[4] or 0, d[5] or 0, i * 0.025)
	end
	return out
end
-- Lays a drawing on a body, or on its back.
local function lay(body, thing, x, y, back, into)
	local turn = if back then 180 else 0
	into = into or face
	on(body, thing, x, y, into:Turn(0, turn, 0), 0.06)
	into:Turn(0, turn, 0)
end
-- Flat spots: "x y width height, ..."; how: 2 = also mirrored, 3 = on the far side.
local function spots(body, colour, text, how, into)
	for _, at in P(text) do
		for side = if how == 2 then -1 else 1, 1, 2 do
			lay(body, disc(at[3], at[4], colour, 12), at[1] * side, at[2], how == 3, into)
		end
	end
end

-- Two tones without ink: what sits on an inked body.
local function cel(shape, shade)
	shape:Paint(function(x, y, z, nx, ny, nz, colour)
		return if light(x, y, z, nx, ny, nz) > 0.07 then colour else Colour.dark(colour, shade or 0.2)
	end)
	return shape:Calm(0.7):Minor()
end
local function add(thing, x, y, z)
	face:Add(cel(thing), x, y, z)
end

-- Paints triangles: fn(middle x, y, z, first vertex) -> colour or nil.
local function tint(shape, fn)
	local f, x, y, z = shape.f, shape.x, shape.y, shape.z
	for t = 1, #f, 3 do
		local a, b, c = f[t], f[t + 1], f[t + 2]
		local tone = fn((x[a] + x[b] + x[c]) / 3, (y[a] + y[b] + y[c]) / 3, (z[a] + z[b] + z[c]) / 3, a)
		if tone then
			shape.c[t], shape.c[t + 1], shape.c[t + 2] = tone, tone, tone
		end
	end
	return shape
end

-- Ink and two tones, then what is drawn on.
local function toon(shape, size)
	local plain = shape:Clone()
	shape:Split(light, nil, function(_, _, _, _, _, _, colour)
		local r, _, b = Colour.split(colour)
		local amount = 0.34 * (1.2 - 0.55 * Colour.bright(colour))
		return Colour.dark(colour, amount, math.clamp((r - b) / 170, 0, 0.9))
	end)
	shape:Calm(0.8)
	shape:Hull(0.13, INK, { of = Bits.trim(plain), uneven = 0.3, below = 0.45 })
	return { Craft.piece(shape:Add(face):Scale(HAT * (size or 1)), "SmoothPlastic") }
end

-- A leaf or petal, its broad side to `up`.
local function leaf(path, wide, colour, side, up, flat)
	return Shape.tube(P(path, side), function(t)
		return wide * (0.2 + 0.8 * sin(math.min(1, t * 0.85 + 0.12) * math.pi))
	end, {
		sides = 5,
		smooth = 2,
		flat = flat or 0.3,
		cap = "point",
		colour = colour,
		soft = 180,
		up = up or V(0, 0.3, 1),
	})
end
-- A flat drawing from an outline around the middle.
local function flat(outline, colour)
	local out = Shape.new()
	local middle, count = out:Vertex(0, 0, 0), #outline
	for _, p in outline do
		out:Vertex(p[1], p[2], 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, colour, -1, 0)
	end
	return out:Calm(0.95):Minor()
end
-- Moves the points of an edge.
local function hem(shape, y, fn)
	for i, v in shape.y do
		if math.abs(v - y) < 0.01 then
			shape.y[i] += fn(i)
		end
	end
	return shape
end
local function box(w, h, d, colour)
	return Shape.box(V(w, h, d), { colour = colour })
end
-- A round window with a light on.
local function window(size)
	local out, inner = nest({ { size, size, SOIL }, { size * 0.76, size * 0.76, 0xFFF3A0 } }), size * 0.78
	out:Add(box(inner, size * 0.08, 0.04, SOIL), 0, 0, 0.08)
		:Add(box(size * 0.08, inner, 0.04, SOIL), 0, 0, 0.08)
	return out:Minor()
end
-- Gritted teeth.
local function grit(wide, tall)
	local out = nest({ { wide, tall, INK }, { wide * 0.86, tall * 0.76, WHITE } })
	for i = -1, 1 do
		out:Add(box(wide * 0.05, tall * 0.74, 0.02, INK), i * wide * 0.21, 0, 0.07)
	end
	return out:Add(box(wide * 0.84, tall * 0.1, 0.02, INK), 0, 0, 0.07):Calm(0.95):Minor()
end
local function eye(size, x, y, iris)
	return Bits.eye(Shape, size, { look = { x, y }, iris = iris, lid = false })
end
local function drop(size, turn, x, y, z)
	local out = pot("0 0.5, 0.17 0.1, 0.21 -0.1, 0 -0.28", 0x5CB8FF, 6):Scale(size)
	add(out:Turn(0, 0, turn), x, y, z)
end
local function look(size, mood, x, y, more)
	local o = more or {}
	o.mood, o.look, o.lid = mood, { x, y }, false
	return Bits.face(Shape, size, o)
end

local Kit = {
	-- All the work is done below. All the pride is above.
	["spring/hat_sprout"] = function()
		local balls =
			"0 0.9 0 1.6, 0.95 0.5 0.3 1.1, -1 0.55 0.2 1.05, 0 0.5 0.7 1.2, 0 0.6 -0.8 1.1, 0.55 1.6 0 0.95, -0.5 1.65 0 0.9"
		local clod = skin(P(balls), { 0, 0.9, 0 }, 4, SOIL)
		clod:Add(limb("0 2 0, -0.08 2.8 0, 0 3.2 0", 0.3, GREEN, 1, 7))
		for _, side in SIDES do
			local arm = "0.15 3 0, 0.75 3.65 0.1, 1.45 4.3 0.15, 2.2 4.55 0.2"
			clod:Add(leaf(arm, 1.02, GREEN, side, V(-side * 0.5, 0.4, 1)))
			local rib = "0.65 3.5 0.4, 1.4 4.2 0.5, 2.2 4.55 0.48"
			add(limb(rib, 0.07, 0xD8FFA8, side, 4))
			local shut = { { side * 0.42, 0.34 }, { -side * 0.34, 0 }, { side * 0.42, -0.34 } }
			lay(clod, Bits.line(Shape, shut, 0.24), side * 0.72, 1.35)
			drop(1.1, -50 * side, side * 1.95, 2.2, 0.7)
		end
		clod:Add(ball(1.05, GREEN), 0, 3.4, 0.1)
		face:Add(look(0.86, "smirk", 0, -0.8, { bead = true, cheeks = PINK }), 0, 3.42, 0.72)
		spots(clod, ROSE, "1.3 0.75 0.66 0.44", 2)
		lay(clod, grit(1.3, 0.72), 0, 0.55)
		spots(clod, 0xC49A70, "-1.5 1.6 0.4 0.3, 0.75 0 0.36 0.26")
		spots(clod, 0xC49A70, "-1.1 1.4 0.5 0.36, 0.6 0.6 0.4 0.3", 3)
		return toon(clod)
	end,

	-- It has grown its own flower and is very careful with it.
	["spring/hat_can"] = function()
		local wall =
			"1.45 -0.8, 1.66 -0.6, 1.76 0.4, 1.68 1.6, 1.54 2.36, 1.72 2.55, 1.68 2.85, 1.4 2.85, 0 2.4"
		local can = pot(wall, SKY, 17)
		tint(can, function(x, y, z)
			if y > 2.38 then
				return if x * x + z * z < 1.3 then 0x4FA8F0 else BUTTER
			end
			return y < -0.55 and BUTTER
		end)
		for _, side in SIDES do
			local ear = P("0 1.9, 0.6 2.6, 1.45 2.35, 1.5 1.1, 0.7 0.4, 0 0.9", side)
			local e = Shape.slab(Shape.Outline.smooth(ear, 2), 0.3, { colour = SKY })
			e:Add(disc(0.9, 1.3, PINK, 14), side * 0.75, 1.5, 0.18)
			can:Add(e:Turn(0, side * 14, 0), side * 1.4, 0, 0)
			lay(can, eye(0.72, 0.8, 0.9), side * 0.62, 1.55)
		end
		spots(can, ROSE, "1.08 0.95 0.5 0.32", 2)
		local trunk = "0 0.95 1.5, 0.05 0.3 2.35, 0.95 -0.05 2.75, 1.95 0.5 2.55, 2.4 2.1 1.9, 1.85 3.85 1"
		can:Add(limb(trunk, { 0.52, 0.48, 0.42, 0.38, 0.34, 0.3 }, SKY, 1, 8, 2))
		can:Add(pot("0.28 -0.3, 0.55 0.2, 0 0.28", BUTTER, 10):Turn(0, 0, 62), 1.6, 4, 0.85)
		can:Add(limb("0 2.2 -1.4, 0 2.7 -2.3, 0 1.5 -2.7, 0 0.2 -1.6", 0.24, BUTTER, 1, 5, 2))
		can:Add(limb("-0.55 2.5 0.9, -0.5 3.1 1, -0.35 3.5 1", 0.12, LEAF, 1, 5))
		add(leaf("-0.5 2.95 1, -0.95 3.2 1.1, -1.3 3.2 1.1", 0.2, GREEN))
		local round, daisy = {}, Shape.new()
		for i = 1, 36 do
			local a = i / 18 * math.pi
			local far = 0.5 + 0.5 * math.abs(sin(a * 4.5)) ^ 0.6
			round[i] = { cos(a) * far, sin(a) * far }
		end
		daisy:Add(flat(round, WHITE)):Add(flat(round, 0xE3E6F5):Turn(0, 180, 0), 0, 0, -0.06)
		daisy:Add(cel(ball(V(0.86, 0.86, 0.36), GOLD)), 0, 0, 0.04)
		daisy:Add(look(0.62, "laugh", 0, 0, { cheeks = false }), 0, 0, 0.25)
		face:Add(daisy:Turn(-12, 12, 0), -0.35, 3.75, 1.1)
		for _, at in P("0.95 3.95 0.95, 0.7 3.4 1.1") do
			drop(0.6, 0, at[1], at[2], at[3])
		end
		return toon(can, 0.9)
	end,

	-- Wipe your feet.
	["spring/hat_beehive"] = function()
		local coils =
			"1.75 -0.75, 2 -0.5, 1.78 0.06, 2.02 0.3, 1.8 0.86, 1.84 1.1, 1.64 1.66, 1.5 1.9, 1.33 2.46, 0.98 2.7, 0.8 3.3, 0 3.5"
		local hive = pot(coils, 0xF2BC4E, 17)
		tint(hive, function(_, y)
			return (y + 0.78) // 0.8 % 2 == 1 and 0xFFD57A
		end)
		hive:Add(Bits.arch(Shape, 1.7, 2.05, 0.3, SOIL), 0, -0.72, 1.95)
		face:Add(Bits.arch(Shape, 1.36, 1.8, 0.1, 0xE08A2E):Calm(0.9):Minor(), 0, -0.68, 2.1)
		hive:Add(Shape.box(V(2.5, 0.24, 1.3), { round = 0.1, colour = SOIL }), 0, -0.82, 2.3)
		local mat = box(1.75, 0.12, 0.8, ROSE)
		mat:Add(box(1.75, 0.13, 0.16, WHITE), 0, 0, 0.12)
		add(mat:Turn(0, 6, 0), 0, -0.66, 2.5)
		-- She leans out, arms on her hips.
		local bee = skin(P("0 0 0 0.74, 0 -0.75 -0.35 0.55"), { 0, -0.2, 0 }, 3, GOLD)
		tint(bee, function(_, y)
			return y < -0.62 and y > -0.95 and INK
		end)
		for _, side in SIDES do
			bee:Add(limb("0.25 0.6 0.1, 0.45 1 0.15, 0.7 1.1 0.3", 0.07, INK, side, 4))
			bee:Add(limb("0.4 -0.55 0, 0.95 -0.7 0.2, 0.5 -1 0.3", 0.12, INK, side, 5))
			bee:Add(ball(V(0.6, 0.95, 0.14), 0xDDF3FF, 1):Turn(0, 0, side * -48), side * 0.95, 0.1, -0.3)
		end
		cel(bee, 0.16):Add(look(1.18, "grump", 0, 0, { iris = 0x8A4A1C }), 0, 0.02, 0.72)
		face:Add(bee:Turn(8, 0, -9), 0.12, 0.82, 2.55)
		-- Upstairs somebody has the light on.
		on(hive, window(1), -0.95, 2.2, face, 0.16, true)
		local honey = hem(pot("0 3.85, 0.6 3.72, 1.05 3.3, 1.38 2.75", ORANGE, 16), 2.75, function(i)
			return 0.4 * sin(i * 1.9) - 0.1
		end)
		hive:Add(honey)
		face:Add(Bits.flower(Shape, 1.4, PINK):Turn(48, 0, -8), 0.25, 3.5, 0.75)
		return toon(hive)
	end,

	-- Frog: "And the first of next month, please."
	["spring/hat_frog"] = function()
		local balls =
			"0 0.5 0 1.65, 0 1.5 0.2 1.42, 0.72 2.5 0.35 0.66, -0.72 2.5 0.35 0.66, 1.2 -0.1 0.5 0.8, -1.2 -0.1 0.5 0.8"
		local frog = skin(P(balls), { 0, 1, 0.2 }, 4, GREEN)
		frog:Split(function(x, y, z)
			return if z < 0 then -1 else 1 - math.sqrt((x / 1.05) ^ 2 + ((y - 0.15) / 0.95) ^ 2)
		end, 0xF4FFC0)
		frog:Move(-0.3, 0, 0)
		for _, side in SIDES do
			on(frog, eye(0.86, 0.9, -0.5, 0xE08A1E), side * 0.72 - 0.3, 2.55, face, 0.08, true)
		end
		lay(frog, Bits.arc(Shape, 1.9, -0.45, 0.17), -0.3, 1.65)
		spots(frog, PINK, "-1.35 1.45 0.5 0.32, 0.75 1.45 0.5 0.32")
		spots(frog, LEAF, "0.1 1.9 0.7 0.5, 0.9 1.1 0.6 0.5, -0.6 0.9 0.8 0.6", 3)
		-- The umbrella.
		frog:Add(limb("-1.4 1.2 0.7, -2.05 1.15 1.1, -2.05 1.75 1.2", { 0.34, 0.3, 0.28 }, GREEN))
		frog:Add(limb("-2.1 0.9 1.2, -1.9 2.6 1, -1.2 3.8 0.5, -0.2 4.4 0", 0.13, LEAF, 1, 5, 2))
		local roof = pot("0 0.6, 1.1 0.52, 2 0.2, 2.5 -0.25, 2.4 -0.4, 0 0.3", LEAF, 16)
		roof:Warp(function(x, y, z)
			local a = math.atan2(z, x)
			local k = 1 - 0.3 * math.exp(-(((a - 0.5) / 0.25) ^ 2))
			return x * k, y + 0.12 * sin(a * 3), z * k
		end)
		tint(roof, function(x, _, z)
			return math.floor(math.atan2(z, x) / math.pi * 8) % 2 == 0 and 0x57BD5C
		end)
		frog:Add(roof:Turn(9, 0, 6), 0.1, 4.25, 0.25)
		frog:Add(ball(V(0.95, 0.34, 0.9), LEAF, 1), -1.4, -0.78, 1.25)
		-- The lodger, on a pad of its own.
		frog:Add(pot("0 -0.3, 0.7 -0.2, 1.05 0.08, 0 0", LEAF, 12):Turn(4, 0, -6), 1.55, -0.42, 1.3)
		local slug = "0.9 -0.42 0, 0.2 -0.48 0, -0.5 -0.3 0, -0.65 0.3 0"
		local snail = limb(slug, { 0.12, 0.26, 0.26, 0.3 }, 0xFFDDA8, 1, 7)
		local shell = pot("0 -0.32, 0.45 -0.26, 0.62 0, 0.45 0.26, 0 0.32", ROSE, 12)
		snail:Add(shell:Turn(90, 0, 0), 0.32, 0.18, 0)
		for _, side in SIDES do
			snail:Add(limb("0 0.4 0, 0.02 0.75 0.1", 0.07, 0xFFDDA8, 1, 4), -0.65, 0, side * 0.16)
		end
		cel(snail, 0.16)
		local curl =
			"0.42 -0.05 0, 0.24 0.32 0, -0.18 0.32 0, -0.32 -0.04 0, -0.08 -0.25 0, 0.16 -0.08 0, 0.03 0.09 0"
		snail:Add(limb(curl, 0.05, WHITE, 1, 3):Calm(0.9), 0.32, 0.18, 0.36)
		local glad = look(0.55, "smile", -0.8, 0.8, { bead = true, cheeks = false })
		snail:Add(glad:Turn(0, -40, 0), -0.78, 0.3, 0.28)
		face:Add(snail:Turn(0, -12, -3), 1.65, 0.32, 1.4)
		local coin = pot("0 -0.1, 0.42 -0.09, 0.42 0.09, 0 0.1", GOLD, 12):Turn(90, 0, 0)
		cel(coin):Add(disc(0.56, 0.56, 0xFFE98A, 12), 0, 0, 0.12)
		face:Add(coin:Turn(0, -10, 0), 0.32, 0.72, 1.95)
		return toon(frog, 0.94)
	end,

	-- It will not come out. That petal does not count.
	["spring/hat_tulip"] = function()
		local bud = pot("0.5 0, 1.35 0.45, 1.85 1.4, 1.84 2.4, 1.5 3.4, 0.95 4.1, 0 4.4", PINK, 17)
		for i = 0, 2 do
			local tip = limb("0 3.5 0.5, 0 4.4 0.42, 0 5 0.2", { 0.66, 0.42, 0.06 }, PINK, 1, 6, 0)
			bud:Add(tip:Turn(0, i * 120, 0))
		end
		for _, side in SIDES do
			local seam = P("0.15 3.95, 0.75 3.3, 1.35 2.3, 1.55 1.3", side)
			for _, at in seam do
				at[3] = (bud:Front(at[1], at[2]) or 0) + 0.02
			end
			face:Add(Shape.tube(seam, 0.09, { sides = 3, smooth = 1, colour = ROSE }):Calm(0.9):Minor())
			local arm = if side == 1
				then "1.75 1.3 0.2, 1.75 0.75 1.4, 0.4 0.75 2.2, -0.75 1.15 2.05"
				else "1.75 1.3 0.2, 1.7 0.7 1.4, 0.4 0.62 2.42, -0.8 1.05 2.3"
			bud:Add(leaf(arm, 0.4, LEAF, side, V(0, 1, 0.3), 0.6))
			bud:Add(leaf("0.6 -0.3 0.8, 1.4 -0.5 1.3, 2.1 -0.35 1.4", 0.5, GREEN, side, V(0, 1, 0)))
		end
		-- The one that is open already.
		local petal, up = "1 0.5 0.9, 2.1 1.3 1, 2.65 2.4 0.8, 2.85 3.3 0.55", V(-0.55, 0.3, 1)
		bud:Add(leaf(petal, 1.02, ROSE, 1, up, 0.2))
		add(leaf("1.75 1.1 1.25, 2.4 1.95 1.22, 2.7 2.8 0.98", 0.6, BUTTER, 1, up, 0.16))
		bud:Add(pot("1.5 -0.6, 1.6 -0.35, 1.35 0.1, 0.7 0.5", LEAF, 14))
		lay(bud, look(2, "grump", -0.5, 0, { iris = 0x8A3FB0 }), 0, 2.35)
		return toon(bud, 0.94)
	end,

	-- Many spots, three, two. One spot, and what a spot.
	["spring/hat_ladybird"] = function()
		local bent = "-1.3 -0.36 0.7, -0.8 -0.2 0.7, 0 -0.1 0.7, 0.8 -0.2 0.7, 1.7 -0.5 0.7"
		local all = leaf(bent, 2.1, LEAF, 1, V(0, 1, 0), 0.1)
		local seats = "0 0.05 -0.5 1 0, -1.4 -0.35 1.35 0.42 0, 0 -0.2 1.7 0.42 0, 1.4 -0.3 1.35 0.48 0.7"
		for i, at in P(seats) do
			local bug, small = Shape.new(), Shape.new()
			local sides = if i == 1 then 16 else 9
			local shell = pot("1.4 0.1, 1.64 0.45, 1.55 1.3, 1.1 2.05, 0.55 2.45, 0 2.55", RED, sides)
			bug:Add(shell)
			local head = pot("0 -0.8, 0.6 -0.66, 0.92 -0.1, 0.8 0.42, 0 0.7", 0x3A3654, sides)
			bug:Add(head:Turn(90, 0, 0), 0, 0.92, 1.3)
			for _, side in SIDES do
				local feeler = "0.4 1.6 1.4, 0.7 2.1 1.7, 1 2.2 1.9"
				bug:Add(limb(feeler, { 0.08, 0.08, 0.16 }, 0x3A3654, side, 4, 0))
			end
			local mood = ({ "smile", "wow", "wow", "laugh" })[i]
			small:Add(look(1.4, mood, 0, -at[5], { cheeks = ROSE, bead = i > 1 }), 0, 0.98, 2.04)
			local dots = ({
				"-1.15 1.4 0.6 0.6, 1.15 1.4 0.6 0.6, -0.6 2.15 0.6 0.5, 0.6 2.15 0.6 0.5",
				"-0.75 2 0.6 0.5, 0.75 2 0.6 0.5, 0 2.3 0.6 0.5",
				"-0.55 2.1 0.7 0.6, 0.55 2.1 0.7 0.6",
				"0 2.05 1.3 1.1",
			})[i]
			spots(shell, INK, dots, 1, small)
			if i == 1 then
				spots(shell, INK, dots, 3, small)
				all:Add(bug, at[1], at[2], at[3])
			else
				add(bug:Scale(at[4]), at[1], at[2], at[3])
			end
			face:Add(small:Scale(at[4]), at[1], at[2], at[3])
		end
		return toon(all)
	end,

	-- Two rooms, heating, no neighbours.
	["spring/hat_worm"] = function()
		local peel = "0 2.9, 0.5 3.25, 1.15 3.45, 1.75 3.25, 2.15 2.65, 2.2 1.8, 1.9 0.7, 1.4 -0.1, 0.9 -0.6"
		local apple = pot(peel, RED, 17)
		apple:Add(limb("0.1 2.8 -0.2, 0.15 3.6 -0.2, 0.45 4.1 -0.2", 0.17, SOIL, 1, 5))
		apple:Add(leaf("0.25 3.6 -0.2, 0.9 4.2 0, 1.75 4.15 0.1", 0.45, GREEN, 1, V(0, 1, 0.6)))
		-- The flat.
		on(apple, window(1.5), -0.72, 1.7, face, 0.1, true)
		apple:Add(box(1.7, 0.45, 0.5, 0x5AA9F0):Turn(0, -20, 0), -0.72, 0.72, 2.1)
		for i = -1, 1 do
			local flower = Bits.flower(Shape, 0.72, ({ BUTTER, PINK, WHITE })[i + 2])
			add(flower:Turn(50, -20, 0), i * 0.5 - 0.72, 1.02, 2.2 + i * 0.16)
		end
		local chimney = box(0.75, 1.2, 0.75, 0xD9785A)
		chimney:Add(box(0.95, 0.28, 0.95, CREAM), 0, 0.6, 0)
		apple:Add(chimney:Turn(0, 20, 6), -1.15, 3.55, -0.2)
		local puffs = P("0 0 0 0.4, 0.35 0.45 0 0.48, 0.2 0.15 0.2 0.4, 0.75 0.6 0 0.4")
		add(skin(puffs, { 0.3, 0.3, 0 }, 2, 0xF4F1FF), -1.25, 4.55, -0.2)
		-- The owner.
		spots(apple, 0x7A2030, "1.05 1.85 1.2 1.15")
		apple:Add(limb("0.9 1.8 1.3, 1.2 1.85 2.2, 1.85 2 2.65, 2 2.7 2.6", 0.42, GREEN, 1, 8, 2))
		apple:Add(ball(V(1.35, 1.3, 1.2), GREEN, 3), 2, 3.1, 2.6)
		face:Add(look(1.05, "laugh", 0, 0, { open = true, iris = 0x3B7BEA, cheeks = PINK }), 1.98, 3.12, 3.24)
		return toon(apple, 0.94)
	end,

	-- "One moment."
	["spring/hat_egg"] = function()
		local low = pot("0.9 -0.75, 1.5 -0.4, 1.86 0.4, 1.88 1.2, 1.78 1.75", CREAM, 20)
		local high = pot("1.66 2.75, 1.42 3.5, 1 4.15, 0.5 4.55, 0 4.65", CREAM, 20)
		for _, part in { low, high } do
			hem(part, if part == low then 1.75 else 2.75, function(i)
				return if i % 2 == 0 then 0.2 else -0.2
			end)
		end
		spots(low, PINK, "-1.2 1 0.6 0.55, 0.3 0.5 0.8 0.7, 1.45 0.5 0.4 0.5")
		spots(low, SKY, "-0.6 0.1 0.45 0.4, 1.05 1.3 0.4 0.36")
		spots(low, PINK, "-1 0.6 0.8 0.7, 0.7 1.1 0.6 0.5, 0.5 0.1 0.5 0.4", 3)
		spots(high, SKY, "-0.6 3.6 0.55 0.5, 0.45 4 0.4 0.34")
		high:Turn(0, 0, 7):Move(0.3, 0.05, 0)
		local dark = pot("1.6 1.2, 1.6 3.2", 0x4A2438, 16)
		for _, side in SIDES do
			on(dark, eye(0.8, 0.2, 0), side * 0.66, 2.3, face, 0.16, true)
			low:Add(limb("0.65 -0.5 1.2, 0.72 -0.72 1.75", 0.2, ORANGE, side, 6, 0))
			local foot = "0 -0.3, 0.58 0.5, 0.36 0.6, 0.16 0.38, 0 0.75, -0.16 0.38, -0.36 0.6, -0.58 0.5"
			low:Add(Shape.slab(P(foot), 0.22, { colour = ORANGE }):Turn(100, 0, 0), side * 0.75, -0.82, 1.75)
			-- The beak, half open.
			local beak = pot("0.42 0, 0.32 0.4, 0 0.85", ORANGE, 10):Turn(90, 0, 0):Scale(1, 0.55, 1)
			low:Add(beak:Turn(side * 9, 0, 0), 0, 1.95 - side * 0.15, 1.65)
		end
		face:Add(dark:Calm(0.9):Minor())
		-- One wing out, one finger up.
		low:Add(limb("1.3 2.2 0.8, 2 2.1 1.3, 2.3 2.6 1.4", { 0.36, 0.42, 0.4 }, BUTTER, 1, 7))
		low:Add(limb("2.35 2.8 1.4, 2.45 3.7 1.4", { 0.2, 0.17 }, BUTTER, 1, 6))
		return toon(low:Add(high))
	end,

	-- One gust more and it is the bow of somebody else.
	["spring/hat_butterfly"] = function()
		local body = "0 2.8 0.8, 0 2.3 0.8, 0 1.7 0.65, 0 1.3 0.72, 0 0.9 0.78, 0 0.5 0.8, 0 0 0.85"
		local bow = limb(body, { 0.68, 0.76, 0.44, 0.48, 0.47, 0.4, 0.24 }, VIOLET, 1, 11)
		tint(bow, function(_, y, _, n)
			return y < 1.7 and (n - 1) // 11 % 2 == 0 and BUTTER
		end)
		local wings = {
			{ "0.1 1.5, 1.1 3.3, 2.4 3.7, 2.7 2.2, 1.3 1.05", PINK, ROSE, "1.85 2.6 1.1 1.3" },
			{ "0.1 1.6, 1.6 1.35, 2.1 -0.05, 1.1 -0.5", SKY, BUTTER, "1.4 0.5 0.7 0.8" },
		}
		for _, side in SIDES do
			for i, w in wings do
				local wing = Shape.slab(Shape.Outline.smooth(P(w[1], side), 2), 0.24, { colour = w[2] })
				local at = P(w[4])[1]
				for _, back in SIDES do
					local spot = nest({ { at[3], at[4], w[3] }, { at[3] * 0.55, at[4] * 0.55, WHITE } })
					wing:Add(spot:Turn(0, 90 - 90 * back, 0), side * at[1], at[2], back * 0.13)
				end
				bow:Add(wing:Turn(0, -side * 12, 0), 0, 0, 0.02 * i)
			end
			local x = side * 0.3
			local feeler = { { x, 3, 0.7 }, { x + 0.5, 3.75, 0.6 }, { x + 1.3, 4 - x, 0.5 } }
			bow:Add(limb(feeler, { 0.09, 0.09, 0.2 }, VIOLET, 1, 5))
			-- Arms: height of the shoulder, then the hand.
			for _, at in P("1.35 0.72 -0.22 1.42, 0.95 1.28 -0.3 0.75") do
				local x2, y, z = side * at[2], at[3], at[4]
				add(
					limb(
						{ { x, at[1], 0.9 }, { x2 * 1.12, 0.62, z + 0.12 }, { x2, y, z } },
						0.14,
						VIOLET,
						1,
						5
					)
				)
				add(ball(V(0.55, 0.42, 0.55), WHITE, 1), x2, y, z)
			end
			drop(0.8, -70, side * 0.5 + 1.1, 3.2 + side * 0.3, 1)
		end
		face:Add(look(1.35, "wow", 0, 0, { open = true, brows = true, iris = 0x5B3FA0 }), 0, 2.5, 1.62)
		face:Add(grit(0.66, 0.42), 0, 2.1, 1.66)
		return toon(bow, 0.96)
	end,

	-- Please land softly.
	["spring/toy_ball"] = function()
		local core = pot("0 -1.2, 0.55 -1.06, 1 -0.65, 1.2 0, 1 0.65, 0.55 1.06, 0 1.2", 0xFFF3C8, 18)
		core:Turn(90, 0, 0)
		local straw = { sides = 3, open = true, colour = 0xC9B08A }
		for i = 0, 49 do
			-- Seeds in a spiral around the ball, none before the face.
			local z = 0.55 - 1.53 * i / 49
			local a, wide = i * 2.39996, math.sqrt(1 - z * z)
			local seed = Shape.tube(P("0 1.1 0, 0 1.6 0"), 0.045, straw)
			local tone = if i % 2 == 0 then 0xDAE4FF else WHITE
			local top, under, rim = seed:Vertex(0, 1.86, 0), seed:Vertex(0, 1.6, 0), nil
			for k = 0, 10 do
				local b, far = k / 5 * math.pi, if k % 2 == 0 then 0.62 else 0.27
				local tip = seed:Vertex(cos(b) * far, 1.98 - far * 0.2, sin(b) * far)
				if rim then
					seed:Triangle(top, tip, rim, tone, -1, 0)
					seed:Triangle(under, rim, tip, tone, -1, 0)
				end
				rim = tip
			end
			local x, y = cos(a) * wide, sin(a) * wide
			seed:Turn(math.deg(math.acos(y)), math.deg(math.atan2(x, z)), 0)
			face:Add(seed:Calm(0.9):Minor())
		end
		face:Add(look(1.5, "wow", 0, -1, { brows = true, iris = 0x6FA84A }), 0, 0.15, 1.22)
		-- Its farthest point lies one stud from the middle.
		return toon(core, 2.0439)
	end,
}

for name, fn: any in Kit do
	local function make(m)
		Shape, Craft, Colour = m.Shape, m.Craft, m.Shape.Colour
		local L = Shape.LIGHT
		function light(_, _, _, nx, ny, nz)
			return nx * L[1] + ny * L[2] + nz * L[3] - 0.03
		end
		face = Shape.new()
		return fn()
	end
	local big = string.find("can frog beehive ladybird tulip", string.sub(name, 12))
	Kit[name] = if big then { landmark = true, make = make } else make :: any
end
return Kit
