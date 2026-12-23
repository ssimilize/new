-- Food, toys and hats of Fluff Peaks: snow, wool, warm things. Everything is built four units wide and made small at the end.
local Bits = require(script.Parent.Parent.Parent.Decor.Bits)

local INK, GOLD, SNOW = Bits.INK, Bits.GOLD, 0xFFFFFF
local SHADE, SKY, RED, ROSE, CREAM = 0xB4C6FA, 0x6DB9F7, 0xF0506A, 0xFFA9C6, 0xFFF3DC
local V = Vector3.new
local SIDES = { -1, 1 }
-- Those of make; the skin a face is laid on, and what is added to its body.
local Shape, Craft, skin, late

local function disc(width, height, colour, points)
	return Bits.disc(Shape, width, height, colour, points or 14)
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

-- A flat stroke through points, thinner at its ends.
local function stroke(points, thick, colour)
	local out, n, before = Shape.new(), #points, nil
	for i, p in points do
		local a, b = points[math.max(i - 1, 1)], points[math.min(i + 1, n)]
		local dx, dy = b[1] - a[1], b[2] - a[2]
		local w = thick
			* (0.45 + 0.55 * math.sin((i - 1) / (n - 1) * math.pi))
			/ 2
			/ math.sqrt(dx * dx + dy * dy)
		local now = out:Vertex(p[1] - dy * w, p[2] + dx * w, 0)
		out:Vertex(p[1] + dy * w, p[2] - dx * w, 0)
		if before then
			out:Quad(before, before + 1, now + 1, now, colour or INK, -1, 0)
		end
		before = now
	end
	return out:Calm(0.95)
end

-- A round bow; its middle `rise` above its ends.
local function bow(width, rise, thick, colour)
	local points = {}
	for i = 0, 10 do
		local a = math.pi * i / 10
		points[i + 1] = { -math.cos(a) * width / 2, math.sin(a) * rise }
	end
	return stroke(points, thick, colour)
end

-- Turned on a lathe.
local function pot(text, colour, sides, wave)
	return Bits.open(Shape, P(text), colour, sides or 20, 1, { soft = 180, wave = wave })
end

local function limb(text, radius, colour, side, sides, smooth, more)
	local options = more or {}
	options.sides, options.smooth, options.colour = sides or 6, smooth or 2, colour
	options.cap, options.soft = "round", 180
	return Shape.tube(P(text, side), radius, options)
end

local function ball(size, colour, detail)
	return Shape.ball(size, detail or 2):Soft(180):Paint(colour)
end

-- Lays something on the skin.
local function put(thing, x, y, lift)
	Bits.on(skin, thing, x, y, late, lift or 0.08)
end

local function eye(size, x, y, colour, look)
	put(Bits.eye(Shape, size, { iris = colour, look = look, lid = false }), x, y)
end

-- Snow is never grey: what looks down turns blue.
local function frost(shape, share)
	local mix = Shape.Colour.mix
	return shape
		:Paint(function(_, _, _, nx, ny, _, colour)
			return mix(
				mix(colour, SHADE, share or 0.5),
				colour,
				math.clamp(0.72 + ny * 0.62 - nx * 0.15, 0, 1)
			)
		end)
		:Calm(0.35)
end

local function add(shape, x, y, z)
	late:Add(frost(shape, 0.3), x or 0, y or 0, z or 0)
end

local function cheeks(colour, x, y, size)
	for _, side in SIDES do
		put(disc(size, size * 0.64, colour), side * x, y)
	end
end

local function done(size, body, share)
	frost(body, share)
	return { Craft.piece(body:Add(late:Minor()):Scale(size), "SmoothPlastic") }
end

local Kit = {
	-- So cold that it hugs itself.
	["fluff/food_cone"] = function()
		local cup = pot("0 0, 0.85 0, 1 0.1, 1.55 1.9", SNOW, 24)
		cup:Split(function(x, _, z)
			return math.sin(math.atan2(z, x) * 6)
		end, SKY)
		skin = Shape.ball(V(3.8, 3.5, 3.6), 5):Soft(180):Lumps(0.09, 0.8, 4):Move(0, 3.05, 0)
		skin:Split(function(x, y, z)
			local turn = math.atan2(z, x)
			return y - 3.75 - 0.32 * math.sin(turn * 4 + 0.6) - 0.16 * math.sin(turn * 7)
		end, 0xFF5E9C)
		for _, side in SIDES do
			eye(0.78, side * 0.55, 3.15, 0x3F9BE8, { 0, -0.3 })
			put(stroke(P("-0.34 -0.1, -0.1 0.06, 0.12 0.1, 0.34 0.08", -side), 0.16), side * 0.6, 3.82, 0.12)
			-- Arms from the snow around the cup, in mittens.
			add(limb("1.5 2.2 0.4, 2 1.5 0.9, 1.35 1.05 1.5, 0.75 1.15 1.75", 0.24, SNOW, side))
			add(ball(V(0.8, 0.62, 0.6), RED), side * 0.62, 1.12 + side * 0.18, 1.72 + side * 0.14)
		end
		cheeks(0x8FC4FF, 1.12, 2.55, 0.5)
		-- Its teeth rattle.
		put(disc(1, 0.52, INK, 18), 0, 2.4, 0.06)
		put(disc(0.86, 0.38, SNOW, 18), 0, 2.4, 0.1)
		put(
			stroke(P("-0.42 0, -0.28 0.09, -0.14 -0.09, 0 0.09, 0.14 -0.09, 0.28 0.09, 0.42 0"), 0.09),
			0,
			2.4,
			0.14
		)
		add(ball(V(0.42, 0.36, 0.36), 0x5AA8FF), 0, 2.78, 1.84)
		add(pot("0.12 0, 0 -0.42", 0xC8ECFF, 6), 0, 2.64, 1.92)
		return done(0.5, cup:Add(skin))
	end,

	-- Fell asleep between the biscuits. It is so warm in here.
	["fluff/food_mallow"] = function()
		skin = pot("1.35 0.6, 1.72 0.85, 1.85 1.4, 1.78 2.3, 1.5 2.72, 0 2.85", SNOW, 24)
		skin:Split(function(x, y, z)
			return y - 2.25 - 0.16 * math.sin(math.atan2(z, x) * 5)
		end, 0xF0BE82)
		local body = skin:Clone()
		for i = 0, 1 do
			local biscuit = Shape.box(
				V(4 - 0.5 * i, 0.44, 3.7 - 0.5 * i),
				{ round = 0.2, steps = 2, colour = 0xD9914E, soft = 180 }
			)
			for k = 0, 8 do
				biscuit:Add(
					disc(0.2, 0.2, 0x9A5A30, 8):Turn(-90, 0, 0),
					(k % 3 - 1) * 1.05,
					0.24,
					(k // 3 - 1) * 0.95
				)
			end
			body:Add(biscuit:Turn(i * 5, i * 24, i * -9), i * 0.15, 0.22 + 2.72 * i, 0)
		end
		-- Chocolate that has run over the edge.
		local sauce = pot("1.95 0.55, 2.1 0.7, 1.7 0.88, 0 0.9", 0x7A4226, 30, function(a)
			return 1 + 0.07 * math.sin(a * 5)
		end)
		add(sauce:Warp(function(x, y, z)
			local run = math.max(0, math.sin(math.atan2(z, x) * 5 + 0.4))
			return x * (1 + 0.05 * run), if y < 0.6 then y - 0.5 * run else y, z * (1 + 0.05 * run)
		end))
		for _, side in SIDES do
			put(bow(0.72, -0.34, 0.15), side * 0.62, 1.95)
			put(stroke(P("0.05 0, 0.2 -0.16", side), 0.12), side * 0.9, 1.7)
		end
		cheeks(0xFF9DB5, 1.08, 1.42, 0.5)
		put(disc(0.34, 0.26, INK), 0, 1.3)
		-- It blows a bubble.
		add(ball(0.56, 0xBFE6FF, 3), 0.2, 1.05, 2.12)
		late:Add(disc(0.14, 0.2, SNOW, 8):Turn(0, 0, -30), 0.12, 1.15, 2.4)
		return done(0.5, body, 0.3)
	end,

	-- Somebody thinks that it is a bath tub.
	["fluff/food_milk"] = function()
		local cup = pot(
			"1.35 0, 1.55 0.12, 1.62 0.5, 1.7 2.6, 1.72 2.85, 1.55 2.95, 1.46 2.75, 1.42 2.5, 0 2.5",
			CREAM,
			20
		)
		-- Its pullover.
		skin = pot("1.7 0.3, 1.84 0.42, 1.9 1.3, 1.9 2.1, 1.76 2.24", RED, 24)
		skin:Split(function(x, y, z)
			return y - 1.86 - 0.2 * math.cos(math.atan2(z, x) * 12)
		end, CREAM)
		cup:Add(skin)
		cup:Add(limb("1.6 2.1 0, 2.5 2.2 0, 2.75 1.4 0, 2.4 0.75 0, 1.6 0.8 0", 0.27, SKY, 1, 6))
		for _, side in SIDES do
			eye(0.74, side * 0.52, 1.4, 0x7A4BC8, { 0, 1 })
			-- Bears: ears and paws on the rim.
			add(ball(V(0.42, 0.42, 0.26), SNOW), side * 0.55, 4.05, -0.1)
			late:Add(disc(0.22, 0.22, ROSE, 8), side * 0.55, 4.05, 0.06)
			add(ball(V(0.6, 0.42, 0.62), SNOW, 1), side * 0.95, 2.98, 1.2)
			late:Add(bow(0.32, 0.18, 0.1), side * 0.3, 3.55, 0.66)
			late:Add(disc(0.26, 0.17, ROSE, 10), side * 0.55, 3.3, 0.62)
		end
		cheeks(0xFFB0BC, 1.08, 0.98, 0.46)
		put(bow(0.62, -0.26, 0.14), 0, 1)
		put(stroke(P("-0.3 -0.06, 0 0.1, 0.32 0.04"), 0.15), 0.6, 2.02, 0.12)
		add(ball(V(1.55, 1.4, 1.35), SNOW, 3), 0, 3.45, 0)
		add(ball(V(0.62, 0.46, 0.36), CREAM), 0, 3.25, 0.68)
		late:Add(disc(0.24, 0.17, INK, 10), 0, 3.36, 0.87)
		-- Foam on its head.
		add(ball(V(0.75, 0.42, 0.7), 0xE4F2FF), 0.05, 4.14, 0.1)
		return done(0.5, cup, 0.3)
	end,

	-- Thinks it is a snowman. Nobody has told it.
	["fluff/toy_ball"] = function()
		local body = ball(3.4, SNOW, 6):Lumps(0.06, 0.7, 2):Move(0, -0.26, 0)
		-- The mitten that made it.
		body:Split(function(x, y, z)
			local palm = 1 - ((x - 0.1) / 0.62) ^ 2 - ((y - 0.05) / 0.85) ^ 2
			local thumb = 1 - ((x + 0.65) / 0.55) ^ 2 - ((y - 0.05 + 0.6 * (x + 0.65)) / 0.27) ^ 2
			return if z < 0 then math.max(palm, thumb) else -1
		end, 0x9FBCF8)
		skin = body:Clone()
		for _, side in SIDES do
			put(disc(0.6, 0.76, 0x24243A, 16), side * 0.55, 0.22)
			put(disc(0.2, 0.24, SNOW, 9), side * 0.55 - 0.1, 0.4, 0.12)
			put(stroke(P("-0.42 0.12, 0 0.14, 0.42 -0.06", -side), 0.2, 0x7C5138), side * 0.6, 0.86, 0.1)
		end
		cheeks(0xFFB3C8, 1.04, -0.4, 0.48)
		add(
			pot("0.95 0.8, 1.02 1.02, 0.95 1.2, 0.72 1.95, 0 1.98", 0x3F8BE8, 16):Turn(4, 0, -9),
			0.05,
			0.02,
			0
		)
		add(pot("0.99 1.14, 1.02 1.2, 0.93 1.45, 0.88 1.46", GOLD, 16):Turn(4, 0, -9), 0.05, 0.02, 0)
		for i = -2, 2 do
			put(disc(0.23, 0.23, 0x24243A, 9), i * 0.28, -1 + 0.07 * i * i)
		end
		add(pot("0 0.52, 0.15 0.25, 0.24 -0.1, 0.2 -0.3", 0xFF8A2B, 9):Turn(90, 0, 0), 0, -0.2, 1.48)
		return done(0.47, body, 0.6)
	end,

	-- The bobble is a sheep. It likes it up there.
	["fluff/hat_bobble"] = function()
		local hat = pot("2.05 -0.4, 2.12 0.1, 1.95 0.9, 1.5 1.65, 0.8 2.1, 0 2.25", SKY, 28)
		for i, colour in { SNOW, SKY } do
			hat:Split(function(x, y, z)
				return y - 0.12 - 0.45 * i - 0.2 * math.cos(math.atan2(z, x) * 14)
			end, colour)
		end
		hat:Split(function(_, y)
			return y - 1.55
		end, RED)
		-- The rolled brim, ribbed.
		add(pot("1.95 -0.75, 2.2 -0.8, 2.36 -0.5, 2.28 -0.18, 2 -0.1", RED, 48, function(a)
			return 1 + 0.02 * math.cos(a * 24)
		end))
		local core = ball(V(2.3, 2.1, 2.1), SNOW, 3):Move(0, 3.05, 0)
		skin = core:Clone()
		for _, at in
			core:Spots(34, 5, {
				apart = 0.62,
				where = function(_, y, z)
					return z < 0.75 or y > 3.75
				end,
			})
		do
			Craft.Details.stand(late, Craft.Details.puff(1, 0xD9E4FA, SNOW), at, 0.95, 1, 0, 0.3, -0.12)
		end
		hat:Add(core)
		local head = ball(V(1.35, 1.25, 0.9), 0xFFE0CC, 3)
		add(head, 0, 2.95, 0.95)
		skin = head:Clone():Move(0, 2.95, 0.95)
		for _, side in SIDES do
			add(ball(V(0.75, 0.36, 0.3), 0xFFE0CC):Turn(0, 0, side * -24), side * 0.95, 3.02, 0.95)
			put(disc(0.26, 0.34, INK, 12), side * 0.32, 3.08)
			put(disc(0.09, 0.1, SNOW, 6), side * 0.32 - 0.05, 3.16, 0.11)
		end
		cheeks(ROSE, 0.42, 2.8, 0.26)
		put(disc(0.2, 0.13, 0xE86A8A, 9), 0, 2.87)
		put(bow(0.3, -0.12, 0.08), 0, 2.72)
		return done(0.25, hat, 0.35)
	end,

	-- They hold on to the same scarf, and one of them finds it too hot.
	["fluff/hat_earmuffs"] = function()
		local body = limb(
			"-2.05 -0.35 0, -1.65 0.15 0, -0.9 0.5 0, 0 0.64 0, 0.9 0.5 0, 1.65 0.15 0, 2.05 -0.35 0",
			0.42,
			RED,
			1,
			8
		)
		body:Split(function(x)
			return math.sin(x * 4.6)
		end, CREAM)
		-- A bobble on top, bigger than any reason for it.
		body:Add(Shape.ball(1.25, 3):Soft(180):Lumps(0.1, 0.5, 7):Paint(CREAM), 0, 1.35, 0)
		for i, side in SIDES do
			local bird = Shape.ball(V(2.1, 2.3, 2), 4):Soft(180):Paint(0x41559E):Move(side * 2.1, 0.05, 0)
			bird:Split(function(x, y, z)
				return if z > 0 then 1 - ((x - side * 2.1) / 0.84) ^ 2 - ((y + 0.08) / 0.92) ^ 2 else -1
			end, SNOW)
			skin = bird:Clone()
			body:Add(bird)
			for _, k in SIDES do
				local x = side * 2.1 + k * 0.38
				if i == 1 then
					put(disc(0.42, 0.54, INK, 14), x, 0.34)
					put(disc(0.15, 0.18, SNOW, 8), x - 0.07, 0.46, 0.11)
				else
					put(bow(0.46, 0.26, 0.15), x, 0.3)
				end
				put(disc(0.34, 0.22, ROSE, 10), side * 2.1 + k * 0.62, -0.04)
				add(ball(V(0.56, 0.24, 0.66), GOLD), side * 2.1 + k * 0.4, -1.02, 0.4)
				-- Three feathers that never lie down.
				add(ball(V(0.2, 0.62, 0.2), 0x41559E, 1):Turn(0, 0, -k * 28), side * 2.1 + k * 0.16, 1.32, 0)
			end
			add(ball(V(0.56, 0.36, 0.54), 0xFF9A2E), side * 2.1, 0.04, 1.02)
			-- One wing on the scarf, one in the air.
			add(
				ball(V(0.36, 1.25, 0.8), 0x33458A):Turn(0, 0, side * (if i == 1 then 52 else 24)),
				side * 3.1,
				if i == 1 then 0.5 else -0.15,
				0
			)
			add(ball(V(0.36, 1.05, 0.7), 0x33458A):Turn(0, 0, side * 40), side * 1.35, 0.55, 0.35)
		end
		return done(0.25, body, 0.3)
	end,

	-- It is so sorry. It has brought an umbrella.
	["fluff/hat_cloud"] = function()
		local shade = pot("2 -0.7, 1.85 -0.05, 1.35 0.55, 0.7 0.92, 0 1.05", RED, 24)
		shade:Split(function(x, _, z)
			return math.sin(math.atan2(z, x) * 4)
		end, CREAM)
		shade:Warp(function(x, y, z)
			local out = math.clamp(-y / 0.7, 0, 1)
			return x, y + 0.32 * out * (1 - math.abs(math.sin(math.atan2(z, x) * 4))), z
		end)
		add(pot("0.14 0.95, 0.12 2.2", GOLD, 8))
		skin = Shape.puff(
			P(
				"0 3 0 1.25, -1.3 2.7 0.1 0.9, 1.35 2.75 0 0.95, -0.6 3.6 -0.1 0.85, 0.65 3.5 -0.1 0.95, 0 2.8 -0.7 0.95"
			),
			{ detail = 6, blend = 0.2, centre = { 0, 2.95, 0 }, colour = SNOW }
		)
		for _, side in SIDES do
			eye(0.76, side * 0.52, 3.05, 0x4A7BE0, { 0, -0.9 })
			put(
				stroke(P("-0.36 -0.16, -0.1 0.04, 0.14 0.1, 0.34 0.08", -side), 0.17),
				side * 0.58,
				3.74,
				0.12
			)
		end
		cheeks(0xA9C2FF, 1.12, 2.55, 0.46)
		put(bow(0.5, 0.18, 0.13), 0, 2.32)
		-- Rain, and one tear that is meant.
		for i, at in
			P(
				"-1.5 1.45 0.3 0.9, 1.45 1.3 0.5 1, 0.75 1.55 0.95 0.75, -0.6 1.4 1 0.85, 0.2 1.4 -1 1, -1.1 1.5 -0.9 0.8, 0.92 2.75 1.3 0.6"
			)
		do
			local drop = pot(
				"0 0.42, 0.13 0.12, 0.2 -0.08, 0.13 -0.24, 0 -0.3",
				if i > 6 then 0xA6DCFF else 0x4FA8F5,
				7
			)
			add(drop:Scale(at[4]), at[1], at[2], at[3])
		end
		return done(0.25, shade:Add(skin), 0.75)
	end,
}

for name, fn in Kit do
	Kit[name] = function(make)
		Shape, Craft, late = make.Shape, make.Craft, make.Shape.new()
		return fn()
	end
end
return Kit
