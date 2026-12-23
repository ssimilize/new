-- Food, toys and hats of Jelly Lagoon: a clear shell over a bright filling. Built four units wide, made small at the end.
local Bits = require(script.Parent.Parent.Parent.Decor.Bits)

local INK, WHITE = Bits.INK, Bits.WHITE
local PINK, LEMON, SKY, RED, LEAF = 0xFF4FA0, 0xFFD84D, 0x3FBDFF, 0xFF3355, 0x3FBF62
local on, V = Bits.on, Vector3.new
local FOOD, HAT, SIDES = 0.5, 0.25, { -1, 1 }
local Shape, Craft -- those of make: the same for all

local function disc(...)
	return Bits.disc(Shape, ...)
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

local function limb(text, radius, colour, side, sides, flat, up)
	return Shape.tube(
		P(text, side),
		radius,
		{ sides = sides or 7, smooth = 2, cap = "round", colour = colour, soft = 180, flat = flat, up = up }
	)
end

local function ball(size, colour, detail, square)
	return Shape.ball(size, detail or 2, square):Soft(180):Paint(colour)
end

-- Two dots and a smile for those who only live there.
local function tiny(size, x, y, z)
	local out = disc(1.3, 1.5, INK, 10):Warp(function(a, b, c)
		return a, math.min(b, b * 0.2) - 0.75, c
	end)
	for _, side in SIDES do
		out:Add(disc(1, 1.3, INK, 9), side, 0, 0)
		out:Add(disc(0.4, 0.4, WHITE, 6), side - 0.15, 0.3, 0.08)
	end
	return out:Scale(size):Move(x, y, z)
end

local function lit(nx, ny, nz)
	local L = Shape.LIGHT
	return nx * L[1] + ny * L[2] + nz * L[3]
end

-- Light and shade for what is wet, but not clear.
local function glaze(shape, glow)
	local Colour = Shape.Colour
	local _, low, _, _, high = shape:Bounds()
	shape:Paint(function(_, y, _, nx, ny, nz, colour)
		local l = lit(nx, ny, nz)
		local tone = Colour.dark(colour, 0.24 * math.clamp(0.3 - l, 0, 1))
		tone = Colour.light(tone, 0.35 * math.clamp(l - 0.55, 0, 1))
		return if glow then Colour.mix(tone, glow, 0.5 * (1 - (y - low) / (high - low)) ^ 1.6) else tone
	end)
	return shape:Calm(0.75)
end

-- A white window light that follows the skin, with its small brother.
local function shine(body, into, x, y, size, turn)
	local a = math.rad(turn or 40)
	on(body, disc(size, size * 0.46, WHITE, 12):Turn(0, 0, turn or 40), x, y, into, 0.05)
	x, y = x - math.cos(a) * size * 0.75, y - math.sin(a) * size * 0.75
	return on(body, disc(size * 0.3, size * 0.27, WHITE, 8), x, y, into, 0.05)
end

--[[
	shell: what is clear; fill: a smaller body that shines in it (hollow = true: only its far wall, so that things can
	float before it); solid: what is on it or in it.
]]
local function jelly(size, shell, fill, solid, o)
	local Colour = Shape.Colour
	local _, low, _, _, high = shell:Bounds()
	fill:Soft(180):Paint(function(_, y, _, nx, ny, nz, colour)
		local share = math.clamp((y - low) / (high - low), 0, 1)
		local tone = Colour.mix(colour, o.glow or Colour.light(colour, 0.5), 0.8 * (1 - share) ^ 1.6)
		return if o.hollow
			then tone
			else Colour.dark(tone, 0.04 + 0.26 * math.clamp(0.3 - lit(nx, ny, nz), 0, 1))
	end)
	fill:Minor()
	if o.hollow then
		fill:Flip()
		for t = 1, #fill.o do
			fill.o[t] = -1 -- inside out on purpose
		end
	end
	glaze(shell, o.glow)
	return {
		Craft.piece(
			shell:Scale(size),
			"SmoothPlastic",
			{ transparency = o.clear or 0.3, reflectance = 0.04 }
		),
		Craft.piece(fill:Scale(size), "Neon"),
		Craft.piece(solid:Scale(size), "SmoothPlastic"),
	}
end

-- Wet, but one cannot look into it.
local function wet(size, shape, face)
	return { Craft.piece(glaze(shape):Add(face):Scale(size), "SmoothPlastic", { reflectance = 0.04 }) }
end

-- Bubbles that hang in it, { x, y, z, size }.
local function bubbles(into, text)
	for _, at in P(text) do
		into:Add(ball(at[4], WHITE, 1):Calm(0.9):Minor(), at[1], at[2], at[3])
	end
	return into
end

-- A strawberry that lives where it is wet.
local function strawberry(size)
	local out = pot("0 0.5, 0.42 0.42, 0.56 0.12, 0.4 -0.35, 0 -0.62", RED, 10)
	out:Add(ball(V(0.95, 0.24, 0.95), 0xC4FF6A, 1), 0, 0.47, 0)
	return glaze(out):Minor():Add(tiny(0.13, 0, 0.05, 0.57)):Scale(size)
end

local Kit = {
	-- Thinks that it is a snake.
	["jelly/food_worm"] = function()
		local path = P(
			"-1.95 1.05 1, -1.45 0.6 1.25, -0.2 0.55 1.5, 1.15 0.55 1, 1.45 0.55 -0.3, 0.3 0.65 -1.15, -0.8 0.95 -0.7, -0.6 1.6 0, 0 2.6 0.1"
		)
		local function body(r, sides, smooth)
			local count = 8 * smooth
			local tube = Shape.tube(path, function(t)
				return r * (0.62 + 0.45 * math.min(1, t * 5) + 0.05 * math.sin(t * 75))
			end, { sides = sides, smooth = smooth, soft = 180 })
			-- Three colours, one running into the next.
			for i, n in tube.f do
				-- Behind the last ring come the two round ends.
				local ring = (n - 1) // sides
				local t = if ring > count then (if tube.y[n] < 1.8 then 0 else 2) else ring / count * 2
				local mix = Shape.Colour.mix
				tube.c[i] = if t < 1 then mix(0x2FDCC4, LEMON, t) else mix(LEMON, 0xFF4F86, t - 1)
			end
			return tube
		end
		local shell, fill, face = body(0.55, 9, 3), body(0.48, 5, 2), Shape.new()
		local head = ball(V(2.7, 2.4, 2.3), 0xFF4F86, 4):Move(0, 3.2, 0.3)
		shell:Add(head)
		fill:Add(ball(V(2.4, 2.1, 2), 0xFF4F86, 2), 0, 3.2, 0.3)
		local mood = { mood = "smirk", look = { -0.6, -0.2 }, iris = 0x8A4BE0, cheeks = false }
		smile(head, face, 1.9, 0, 3.15, mood)
		for _, side in SIDES do
			on(head, disc(0.5, 0.32, 0xFFB0C4, 12), side * 0.88, 2.72, face)
		end
		shine(head, face, -0.55, 4.05, 0.5)
		return jelly(FOOD, shell, fill, face, { clear = 0.3 })
	end,

	-- Laughs so much that the strawberry in it gets seasick.
	["jelly/food_cube"] = function()
		local function cube(s, steps)
			return Shape.box(
				s,
				{ round = s * 0.24, steps = steps, bulge = 0.18, colour = 0xFF5FAE, soft = 180 }
			)
				:Move(0, 1.75, 0)
				:Twist(14)
				:Bend(7, 0)
				:Flat(0.04)
		end
		local shell, face = cube(3.4, 2), Shape.new()
		smile(shell, face, 2.2, 0, 1.45, { mood = "laugh", open = true, iris = 0xC23BE0, cheeks = 0xFF4F8A })
		shine(shell, face, -1.05, 3.05, 0.7, 20)
		face:Add(strawberry(1.05):Turn(0, 0, -24), 0.75, 2.75, 0.7)
		bubbles(face, "-0.2 2.75 0.8 0.28, -0.65 2.5 0.9 0.18, 1.2 1.2 1 0.24, -1.2 1 0.9 0.3")
		return jelly(FOOD, shell, cube(3.3, 1), face, { hollow = true, glow = 0xFFC2E8, clear = 0.55 })
	end,

	-- One pearl has found the way out.
	["jelly/food_tea"] = function()
		local shell = pot("0 0.02, 1.15 0, 1.3 0.12, 1.75 3.05, 1.8 3.2", 0xCDA8FF, 16)
		local fill = pot("0 0.1, 1.15 0.12, 1.62 2.75, 0 2.8", 0xB88CFF, 12)
		local face = pot("1.78 3.3, 1.95 3.2, 1.95 3.02, 1.76 3", PINK, 20)
		face:Add(pot("1.8 3.2, 1.6 3.65, 1.05 4, 0.3 4.15", 0xFFF0FA, 12))
		face:Add(limb("0.3 3.6 -0.1, 0.62 4.8 -0.2", 0.27, PINK, 1, 9))
		face:Add(pot("0.29 0.62, 0.29 0.4", WHITE, 9):Turn(0, 0, -15), 0.4, 3.95, -0.18)
		glaze(face)
		local wall = pot("1.28 0, 1.77 3.2", WHITE, 20)
		smile(wall, face, 2, 0, 1.75, { mood = "cat", look = { 0, 0.4 }, iris = 0x8A4BE0 })
		shine(wall, face, -1.15, 2.6, 0.45, 60)
		for i, at in P("-0.95 0.45 0.68, -0.3 0.38 1.02, 0.4 0.45 0.98, 0.98 0.55 0.72, 0.65 4.95 -0.2") do
			face:Add(glaze(ball(0.62, 0x5A3460, 2)):Minor(), at[1], at[2], at[3])
			if i > 1 then
				face:Add(tiny(0.11, at[1], at[2] + 0.07, at[3] + 0.32))
			end
		end
		return jelly(0.46, shell, fill, face, { glow = 0xFFC6A0, clear = 0.35 })
	end,

	-- Jumps so high that everything turns.
	["jelly/toy_ball"] = function()
		local shell, face = ball(3.72, 0x6FE03A, 5), Shape.new()
		for _, side in SIDES do
			local eye, curl = disc(1.15, 1.3, INK, 18), {}
			eye:Add(disc(0.98, 1.13, WHITE, 18), 0, 0, 0.03)
			for i = 0, 14 do
				local a, r = i * 0.85 * side, 0.03 + 0.4 * i / 14
				curl[i + 1] = { math.cos(a) * r, math.sin(a) * r * 1.15, 0.07 }
			end
			eye:Add(Bits.line(Shape, curl, 0.07))
			on(shell, eye, side * 0.68, 0.42, face)
			on(shell, disc(0.55, 0.36, 0xFF8FB0, 12), side * 1.28, -0.4, face)
		end
		on(
			shell,
			Bits.line(Shape, P("-0.6 0.05, -0.36 -0.12, -0.12 0.06, 0.12 -0.12, 0.36 0.06, 0.6 -0.08"), 0.12),
			0,
			-0.62,
			face
		)
		shine(shell, face, -1, 1.35, 0.6)
		bubbles(face, "0.9 1.2 0 0.35, 0.3 1.5 -0.4 0.22, -1 -0.8 -0.5 0.4, 0.8 -1.1 0.3 0.28")
		return jelly(
			0.485,
			shell,
			ball(3.6, 0x6FE03A, 5),
			face,
			{ hollow = true, glow = 0xE6FF9A, clear = 0.5 }
		)
	end,

	-- Swims on heads. Its own passenger is even smaller.
	["jelly/hat_duck"] = function()
		local yellow = 0xFFD028
		-- Foam, and a little water in the middle.
		local pool = pot(
			"1.6 -0.6, 2.05 -0.75, 2.35 -0.35, 2.15 0.1, 1.7 0.25, 1.4 0.05",
			WHITE,
			40,
			function(a)
				return 1 + 0.1 * math.abs(math.sin(a * 5))
			end
		)
		pool:Add(pot("1.65 0.05, 0 0.1", SKY, 16))
		local duck = Shape.puff(
			P("0 0.95 -0.1 1.3, 0 1.45 -1.35 0.6, 0 1.05 0.5 1"),
			{ detail = 5, blend = 0.3, colour = yellow }
		)
		local head = ball(V(2.3, 2.1, 2.1), yellow, 4):Move(0, 2.7, 0.45)
		duck:Add(head)
		local face = Shape.new()
		for _, side in SIDES do
			duck:Add(ball(V(0.5, 0.95, 1.5), 0xFFB81C, 2):Turn(-18, 0, side * 14), side * 1.28, 1.15, -0.15)
			on(head, Bits.eye(Shape, 0.76, { look = { 0, 0.8 }, iris = 0x2E9BE0 }), side * 0.5, 2.95, face)
			on(head, disc(0.42, 0.28, 0xFF9A7A, 12), side * 0.85, 2.4, face)
		end
		face:Add(glaze(ball(V(1, 0.32, 0.8), 0xFF7A1F, 2)), 0, 2.42, 1.55)
		local small = ball(V(0.85, 0.65, 0.95), 0xFFE36A, 2)
		small:Add(ball(0.62, 0xFFE36A, 2), 0, 0.5, 0.15)
		small:Add(ball(V(0.26, 0.12, 0.26), 0xFF7A1F, 1), 0, 0.45, 0.48)
		face:Add(glaze(small):Minor():Add(tiny(0.1, 0, 0.6, 0.45)):Turn(0, 0, 8), 0, 3.95, 0.35)
		return wet(HAT, pool:Add(duck), face)
	end,

	-- Bites the head it sits on, and is very happy about it.
	["jelly/hat_shark"] = function()
		local blue, deep = 0x3FA9F5, 0x2382E0
		local body = Shape.puff(
			P("0 0.7 0 2.15, 0 1 1.3 1.45, 0 1.4 -1.6 1.3"),
			{ detail = 6, blend = 0.3, colour = blue, centre = { 0, 0.8, 0 } }
		):Flat(-0.3)
		body:Split(function(_, y, z)
			return 0.12 + 0.16 * z - y
		end, 0xE8F6FF)
		-- Fins: a tail that wags high behind, one on the back, two at the sides.
		body:Add(limb("0 1.8 -1.9, 0 3 -2.35", 0.5, blue))
		for _, side in SIDES do
			body:Add(limb("0 2.8 -2.35, 0.75 3.5 -2.4, 1.3 4.1 -2.45", 0.5, deep, side, 7, 0.45, V(0, 0, 1)))
			body:Add(limb("1.8 0.5 -0.3, 2.5 0.1 -0.5, 2.9 -0.4 -0.8", 0.5, deep, side, 7, 0.4))
		end
		body:Add(ball(V(0.5, 1.9, 1.7), deep, 3, 1.5):Turn(-20, 0, 0), 0, 3, -0.3)
		local face = Shape.new()
		-- The gum and its teeth.
		local gum, teeth = {}, Shape.new()
		for i = 0, 10 do
			local a = math.rad(200 - 22 * i)
			local x, z = math.cos(a) * 1.95, 0.35 + math.sin(a) * 1.95
			gum[i + 1] = { x, -0.3, z }
			if i > 0 and i < 10 then
				teeth:Add(pot("0 -0.72, 0.18 -0.35, 0.3 0", WHITE, 7), x, -0.38, z)
			end
		end
		face:Add(Shape.tube(gum, 0.24, { sides = 6, smooth = 1, colour = 0xFF6F8C, soft = 180 }))
		glaze(face:Add(teeth)):Minor()
		for _, side in SIDES do
			on(
				body,
				Bits.eye(Shape, 0.95, { look = { -side * 0.3, -0.6 }, iris = 0x2B6BD6 }),
				side * 0.72,
				1.6,
				face
			)
			on(body, disc(0.6, 0.4, 0xFF9FB8, 14), side * 1.3, 0.85, face)
			on(body, disc(0.13, 0.2, INK, 8), side * 0.2, 1.05, face)
		end
		return wet(HAT, body, face)
	end,

	-- Must not laugh now, or the cherry falls.
	["jelly/hat_pudding"] = function()
		local body = pot("1.9 -0.55, 2.2 -0.7, 2.15 -0.2, 1.75 1.3, 1.55 1.9", 0xFFD98A, 40, function(a)
			return 1 + 0.03 * math.cos(a * 10)
		end)
		local face = Shape.new()
		smile(
			pot("2.24 -0.7, 1.6 1.9", WHITE, 24),
			face,
			1.9,
			0,
			0.35,
			{ mood = "wow", look = { 0, 1 }, iris = 0xB0602A }
		)
		-- Caramel that runs down, further here than there.
		local sauce = pot("1.95 1, 1.95 1.2, 1.88 1.6, 1.6 2.1, 1 2.25, 0 2.3", 0xCF5F1A, 36)
		sauce:Warp(function(x, y, z)
			local a = math.atan2(z, x)
			local run = math.max(0, math.sin(a * 5 + 0.6)) * (0.75 + 0.5 * math.sin(a * 2 + 0.9))
			return x, if y < 1.5 then y + 0.25 - run else y, z
		end)
		body:Add(sauce)
		shine(sauce, face, -0.9, 1.95, 0.6, 15)
		local cream = pot("1.05 2.1, 1.1 2.4, 0.8 2.75, 0.55 2.95, 0.2 3.1", WHITE, 14, function(a)
			return 1 + 0.12 * math.cos(a * 7)
		end)
		body:Add(cream)
		local cherry = ball(1.05, RED, 3)
		cherry:Add(limb("0 0.4 0, 0.1 0.8 0, 0.45 1.1 0", 0.06, LEAF, 1, 5))
		face:Add(glaze(cherry):Minor():Add(tiny(0.15, 0, 0.05, 0.53)):Turn(0, 0, -14), 0.15, 3.4, 0.1)
		return wet(HAT, body, face)
	end,
}

for name, fn in Kit do
	Kit[name] = function(make)
		Shape, Craft = make.Shape, make.Craft
		return fn()
	end
end
return Kit
