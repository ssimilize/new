-- Food, toys and hats of Film City: a cartoon of 1930 and one gold thing. Four units wide, made small at the end.
local Bits = require(script.Parent.Parent.Parent.Decor.Bits)

local INK, COAL, DARK, MID, LIGHT, PALE, PAPER, GOLD =
	0x131316, 0x2B2B31, 0x505058, 0x8E8B86, 0xBFBAB0, 0xE4DFD3, 0xFFFBF0, 0xFFB92E
local V = Vector3.new
local SIDES = { -1, 1 }
-- Those of make; the skin a face lies on, and what is added to the body.
local Shape, Craft, skin, late

local function disc(width, height, colour, points)
	return Bits.disc(Shape, width, height, colour, points or 14)
end

-- Points from "0 3, 0.5 3.4"; side = -1 mirrors them.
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

local function stroke(points, thick, colour)
	local out = Shape.new()
	for i, p in points do
		local a, b = points[i - 1] or p, points[i + 1] or p
		local dx, dy = b[1] - a[1], b[2] - a[2]
		local w = 0.23 + 0.27 * math.sin((i - 1) / (#points - 1) * math.pi)
		w *= thick / math.sqrt(dx * dx + dy * dy)
		local now = out:Vertex(p[1] - dy * w, p[2] + dx * w, 0)
		out:Vertex(p[1] + dy * w, p[2] - dx * w, 0)
		if i > 1 then
			out:Quad(now - 2, now - 1, now + 1, now, colour or INK, -1, 0)
		end
	end
	return out:Calm(0.95)
end

local function line(text, thick, colour, side)
	return stroke(P(text, side), thick, colour)
end

-- A round bow; its middle `rise` above its ends.
local function bow(width, rise, thick)
	local points = {}
	for i = 0, 10 do
		local a = math.pi * i / 10
		points[i + 1] = { -math.cos(a) * width / 2, math.sin(a) * rise }
	end
	return stroke(points, thick)
end

local function pot(text, colour, sides, soft, wave)
	return Bits.open(Shape, P(text), colour, sides or 20, 1, { soft = soft or 60, wave = wave })
end

-- A bendy limb of rubber. open = its ends are inside other things.
local function hose(text, radius, colour, side, smooth, open)
	local points = P(text, side)
	for _, at in points do
		at[3] = at[3] or 0
	end
	local how = { sides = 5, smooth = smooth or 2, cap = "round", colour = colour, soft = 180, open = open }
	return Shape.tube(points, radius, how)
end

local function ball(size, colour, detail)
	return Shape.ball(size, detail or 2):Soft(180):Paint(colour)
end

local function plate(text, thick, colour)
	return Shape.slab(P(text), thick, { colour = colour })
end

-- Draws one body: light melted in, and with `rim` a line around it: ink, or cream around what is black.
local function draw(shape, rim, colour)
	local mix, plain = Shape.Colour.mix, shape:Clone()
	shape:Paint(function(_, _, _, nx, ny, nz, own)
		local light, gold = 0.62 * ny - 0.4 * nx + 0.3 * nz, own == GOLD
		if light > 0.25 then
			return mix(own, if gold then 0xFFF3C0 else PAPER, 0.4 * (light - 0.25))
		end
		return mix(own, if gold then 0xB5601A else INK, 0.5 * math.clamp(0.1 - light, 0, 0.8))
	end)
	shape:Calm(0.85)
	return if rim
		then shape:Hull(rim, colour or INK, { of = plain, uneven = 0.12, below = 0.1 })
		else shape:Minor()
end

local function add(shape, rim, x, y, z)
	late:Add(draw(shape, rim), x or 0, y or 0, z or 0)
end

-- The same, and from now on it is the skin.
local function face(shape, rim, colour)
	skin = shape:Clone()
	return draw(shape, rim, colour)
end

local function put(thing, x, y, lift)
	Bits.on(skin, thing, x, y, late, lift or 0.08)
end

local function done(size, body, glow)
	local pieces = { Craft.piece(body:Add(late:Minor()):Scale(size), "SmoothPlastic") }
	if glow then
		glow.shape:Scale(size)
		table.insert(pieces, glow)
	end
	return pieces
end

local function eye(size, look)
	return Craft.Details.eye(size, { look = look, ink = INK, white = 0xFFFFFF })
end

-- A pair of pie-cut eyes, the slice at `look` degrees. shut = 1: the second one winks, 2: both.
local function eyes(size, look, shut)
	local out = Shape.new()
	for i, side in SIDES do
		if i > 2 - (shut or 0) then
			out:Add(bow(size * 0.8, size * 0.42, size * 0.19), side * size * 0.5, -size * 0.12, 0)
		else
			out:Add(eye(size, look), side * size * 0.46, 0, side * 0.004)
		end
	end
	return out
end

-- A pale oval for a black face, with a ring of points inside to follow a round skin.
local function mask(wide, tall, x, y)
	local out = pot("0.5 0, 0.27 0.001, 0 0.002", PALE, 18):Turn(90, 0, 0)
	put(out:Scale(wide, tall, 1):Calm(0.9), x, y, 0.06)
end

local function grin(wide, tall)
	return Bits.mouth(Shape, wide, tall):Paint(function(_, _, _, _, _, _, c)
		return Shape.Colour.grey(c)
	end)
end

local function glove(size, point)
	local out = ball(V(0.68, 0.64, 0.42), PAPER):Move(0, 0.42, 0)
	for i = -1, 2 do
		local long = if i == -1 and point then 0.9 elseif i == 2 then 0.5 elseif point then 0.35 else 0.68
		local finger = pot(`0 {long}, 0.1 {long - 0.05}, 0.14 {long - 0.17}, 0.1 0`, PAPER, 6, 180)
		finger:Turn(0, 0, if i == 2 then -52 else -15 * i)
		out:Add(finger, if i == 2 then 0.15 else i * 0.18, if i == 2 then 0.3 else 0.5, 0)
	end
	draw(out, 0.06):Add(draw(ball(V(0.62, 0.24, 0.5), PAPER, 1)), 0, 0.08, 0)
	return out:Scale(size)
end

local function shine(x, y, size)
	put(disc(size * 0.26, size, PAPER, 10):Turn(0, 0, -35), x, y)
end

local Kit = {
	-- In love with its mustard.
	["film/food_hotdog"] = function()
		local bun = Shape.new()
		for _, side in SIDES do
			local half = pot("0 3.95, 0.6 3.8, 0.98 3.2, 1.08 2, 0.98 0.75, 0.6 0.15, 0 0", PALE, 12, 180)
			bun:Add(half:Scale(1, 1, 1.15):Turn(0, 0, side * -5), side, 0.1, -0.1)
		end
		local dog = pot("0 4.8, 0.5 4.65, 0.82 4.2, 0.88 3.5, 0.88 0.9, 0.7 0.3, 0 0.1", 0x77716C, 14, 180)
		late:Add(face(dog:Move(0, 0, 0.62), 0.09))
		put(line("-0.6 0, -0.4 0.2, -0.2 -0.1, 0 0.2, 0.2 -0.1, 0.4 0.2, 0.6 0", 0.24, GOLD), 0, 4.2)
		put(eyes(0.8, 0, 2), 0, 3.5)
		put(bow(0.55, -0.24, 0.16), 0, 3)
		for _, side in SIDES do
			put(disc(0.32, 0.22, PALE, 12), side * 0.6, 3.05)
			add(hose("0.8 2.4 0.9, 1.5 1.9 1.5, 1.2 1.1 1.95, 0.7 0.9 2.1", 0.13, INK, side, 2, true))
			add(ball(V(0.6, 0.5, 0.45), PAPER), nil, side * 0.6, 0.9, 2.35)
		end
		local tube = pot("0 1.6, 0.12 1.55, 0.2 1.15, 0.52 0.95, 0.58 0.25, 0.5 0", GOLD, 12)
		local heart = "0 -0.36, 0.4 0.1, 0.35 0.3, 0.18 0.36, 0 0.2, -0.18 0.36, -0.35 0.3, -0.4 0.1"
		tube:Add(plate(heart, 0.22, GOLD), 0, 1.85, 0)
		add(tube:Turn(0, 0, 8), 0.06, 0, 0.3, 1.95)
		late:Add(eyes(0.36, 90), -0.05, 1, 2.57)
		late:Add(bow(0.24, -0.1, 0.08), -0.07, 0.72, 2.57)
		return done(0.48, draw(bun, 0.09))
	end,

	-- Knows very well in whose face it will land.
	["film/food_pie"] = function()
		local crust = "1.3 0, 1.8 0.95, 2.12 1, 2.2 1.28, 1.95 1.5, 1.7 1.5"
		crust = pot(crust, LIGHT, 27, 60, function(a, t)
			return 1 + 0.03 * math.sin(a * 9) * (if t > 0.5 then 2 else 1)
		end)
		local cream = pot("1.9 1.3, 2 1.75, 1.88 2.3, 1.5 2.75, 0.95 3.05, 0.6 3.3, 0 3.45", PAPER, 22, 180)
		late:Add(face(cream, 0.09))
		add(Craft.Details.drip(1.1, 0.25, PAPER), nil, -1.05, 1.62, 1.86)
		put(eyes(0.95, 200, 1), 0, 2.4)
		put(line("-0.5 0.1, -0.3 -0.08, -0.05 -0.15, 0.2 -0.12, 0.45 0.02, 0.62 0.25", 0.2), 0, 1.75)
		put(line("-0.32 -0.1, -0.12 0.06, 0.1 0.08, 0.32 0", 0.17), -0.5, 3)
		local cherry = ball(0.95, GOLD)
		draw(cherry:Add(hose("0 0.4, 0.1 0.8, 0.5 1.05", 0.06, INK)), 0.06)
		late:Add(cherry, 0, 3.8, 0)
		late:Add(disc(0.16, 0.3, PAPER, 8):Turn(-20, -15, -35), -0.18, 3.95, 0.47)
		return done(0.48, draw(crust, 0.09))
	end,

	-- Too many bubbles: hic.
	["film/food_soda"] = function()
		local glass =
			face(pot("1.2 0, 1.3 0.18, 0.95 0.45, 1 0.8, 1.5 3, 1.55 3.4", COAL, 16, 180), 0.09, PAPER)
		local foam = pot("1.75 3, 2.05 3.4, 1.8 3.95, 1.1 4.45, 0 4.75", PAPER, 28, 180)
		foam:Warp(function(x, y, z)
			local run = 0.35 + 0.45 * math.sin(math.atan2(z, x) * 4 + 2.6)
			return x, y - math.max(0, 3.8 - y) * run, z
		end)
		add(foam, 0.09)
		add(hose("0.45 3.6 -0.2, 0.75 5 -0.35, 0.95 5.25 -0.35, 1.65 5.45 -0.3", 0.18, GOLD, 1, 1), 0.06)
		add(ball(0.8, PAPER), nil, 2.15, 5.55, -0.3)
		late:Add(eyes(0.3, 200), 2.12, 5.63, 0.1)
		late:Add(disc(0.12, 0.14, INK, 8), 2.12, 5.32, 0.09)
		mask(2, 1.65, 0, 1.75)
		put(eyes(0.8, 100), 0, 2, 0.12)
		put(disc(0.34, 0.42, INK, 14), 0, 1.25, 0.12)
		add(hose("1.2 1.6 0.3, 2.2 1.5 0.8, 2.1 0.75 1.5, 1.2 0.7 1.65", 0.13, INK, 1, 2, true))
		late:Add(glove(0.85):Turn(0, 0, 62), 1.15, 0.72, 1.65)
		shine(-1.05, 2.75, 0.4)
		return done(0.4, glass)
	end,

	-- Puts everybody in the light and would die if anyone looked at it.
	["film/toy_spot"] = function()
		local can =
			face(pot("0 1.35, 0.6 1.32, 1 1.1, 1.12 0.7, 1.12 -0.4, 1.4 -0.95", COAL, 16, 180), 0.08, PAPER)
		add(pot("1.38 -0.85, 1.6 -0.92, 1.58 -1.17, 1.3 -1.1", GOLD, 18), 0.05)
		add(pot("0.66 1.28, 0.64 1.48, 0.4 1.5, 0.38 1.66, 0 1.66", MID, 12))
		local handle = "-1.1 0.35, -1.6 0.95, -1.1 1.85, 0 2.1, 1.1 1.85, 1.6 0.95, 1.1 0.35"
		add(hose(handle, 0.13, LIGHT, 1, 2, true), 0.05)
		mask(1.7, 1.35, 0, 0.32)
		put(eyes(0.66, -90), 0, 0.5, 0.12)
		put(bow(0.34, -0.14, 0.12), 0, -0.02, 0.12)
		for _, side in SIDES do
			add(ball(V(0.3, 0.55, 0.55), GOLD, 1), nil, side * 1.2, 0.35, 0)
			put(disc(0.34, 0.2, LIGHT, 12), side * 0.6, 0.06, 0.1)
			put(line("-0.2 -0.09, -0.04 0.03, 0.2 0.05", 0.12, INK, -side), side * 0.32, 0.93, 0.12)
		end
		shine(-0.72, 1, 0.3)
		local lens = pot("1.36 -1.1, 0.95 -1.32, 0.5 -1.44, 0 -1.48", 0xFFE9A8, 20, 180):Minor()
		return done(0.45, can, Craft.piece(lens, "Neon", { light = true }))
	end,

	-- Has just seen what is burning up there.
	["film/toy_ball"] = function()
		local bomb = face(ball(3.36, INK, 5):Move(0, -0.2, 0), 0.07, PAPER)
		add(pot("0.62 1.2, 0.62 1.58, 0 1.62", MID, 12), 0.05)
		add(hose("0 1.5 0, 0.05 1.75 0.05, 0.3 1.8 0.2", 0.09, PALE, 1, 1))
		local spark =
			plate("0.4 0, 0.13 0.13, 0 0.4, -0.13 0.13, -0.4 0, -0.13 -0.13, 0 -0.4, 0.13 -0.13", 0.2, GOLD)
		late:Add(draw(spark, 0.05):Turn(0, 0, 14), 0.46, 1.72, 0.34)
		for _, side in SIDES do
			put(eye(1.05, 85), side * 0.5, 0.42)
			local brow = line("-0.34 -0.14, -0.12 0.05, 0.12 0.12, 0.34 0.12", 0.18, PAPER, -side)
			put(brow, side * 0.62, 1.1, 0.12)
		end

		for k = 0, 9 do
			local x, y = (k % 5 - 2) * 0.24, -0.5 - k // 5 * 0.25
			put(disc(0.3, 0.32, PAPER, 4):Turn(0, 0, 45):Scale(1, 1.05, 1), x, y)
		end
		shine(-1.05, 0.95, 0.42)
		return done(0.45, bomb)
	end,

	-- The rabbit has been in there since Tuesday.
	["film/hat_top"] = function()
		local hat =
			"1.5 -0.62, 2.2 -0.62, 2.32 -0.45, 2.2 -0.3, 1.5 -0.2, 1.42 0.6, 1.62 2, 1.7 2.12, 1.45 2.05, 0 1.7"
		hat = pot(hat, INK, 18)
		add(pot("1.5 -0.2, 1.52 0.32, 1.44 0.36", GOLD, 18))
		local rabbit = Shape.puff(
			P("0 2.95 0 1.05, -0.5 2.55 0.35 0.62, 0.5 2.55 0.35 0.62"),
			{ detail = 4, blend = 0.2, colour = PAPER, centre = { 0, 2.8, 0 } }
		)
		skin = rabbit:Clone()
		rabbit:Add(pot("0.75 1.4, 0.85 2.5", PAPER, 12))
		for i, side in SIDES do
			local bend = ({
				"-0.45 3.6 0, -0.6 4.6 0, -0.72 5.2 0",
				"0.45 3.6 0, 0.6 4.55 0, 1.1 4.9 0.15, 1.7 4.4 0.3",
			})[i]
			rabbit:Add(hose(bend, 0.32, PAPER):Scale(1, 1, 0.55))
			rabbit:Add(ball(V(0.75, 0.55, 0.6), PAPER), side * 0.95, 2.05 + 0.15 * i, 1.35)
			for k = -1, 1, 2 do
				late:Add(line("0 0.16, 0 0, 0 -0.14", 0.1), side * 0.95 + k * 0.13, 2 + 0.15 * i, 1.67)
			end

			local lid = disc(0.62, 0.86, LIGHT, 16):Warp(function(a, b)
				return a, if a == 0 and b == 0 then 0.3 else math.max(b, side * a * 0.5 + 0.06), 0
			end)
			lid:Add(line("-0.36 -0.12, 0 0.06, 0.36 0.24", 0.16, INK, side), 0, 0, 0.02)
			put(lid, side * 0.34, 3.26, 0.17)
		end
		add(rabbit, 0.09)
		put(eyes(0.74, -90), 0, 3.25)
		put(disc(0.36, 0.24, INK, 12), 0, 2.76, 0.12)
		put(bow(0.5, 0.2, 0.15), 0, 2.36)
		local carrot = draw(pot("0 -0.75, 0.2 -0.1, 0.27 0.3, 0.15 0.45, 0 0.45", GOLD, 9))
		for k = -1, 1, 2 do
			carrot:Add(draw(hose(`0 0.4, {k * 0.25} 0.85`, 0.08, LIGHT, 1, 1)))
		end
		late:Add(carrot:Turn(0, 0, -20), 1, 0.35, 1.25)
		return done(0.25, draw(hat, 0.09, PAPER))
	end,

	-- "Cut!" It has never let a scene get to its end.
	["film/hat_director"] = function()
		local cap = pot("1.93 -0.35, 2.35 -0.05, 2.5 0.4, 2.3 0.9, 1.6 1.25, 0 1.4", DARK, 24, 180)
		cap:Split(function(x, _, z)
			return math.sin(math.atan2(z, x) * 6)
		end, MID)
		cap:Add(pot("1.75 -0.75, 1.92 -0.7, 1.95 -0.3", INK, 24))
		cap:Add(ball(V(2.9, 0.3, 1.9), INK, 3):Turn(14, 0, 0), 0, -0.38, 1.9)
		local board = draw(plate("1.5 -0.95, 1.5 0.95, -1.5 0.95, -1.5 -0.95", 0.42, COAL), 0.08, PAPER)
		for i = 0, 1 do
			local bar, lean =
				plate("3.05 -0.23, 3.05 0.23, -0.1 0.23, -0.1 -0.23", 0.46, PAPER), 0.36 - 0.72 * i
			draw(bar, 0.07)
			for k = 0.25, 2.25 do
				local stripe = `{k + 0.5} -0.235, {k + 0.5 + lean} 0.235, {k + lean} 0.235, {k} -0.235`
				bar:Add(plate(stripe, 0.48, INK))
			end
			board:Add(bar:Turn(0, 0, i * 24), -1.45, 1.18 + 0.42 * i, 0)
		end
		board:Add(draw(ball(V(0.4, 0.4, 0.62), GOLD)), -1.42, 1.4, 0)
		board:Add(eyes(0.9, 20), 0, 0.4, 0.25)
		board:Add(grin(1, 0.55), 0, -0.18, 0.25)
		late:Add(board:Turn(-6, 0, -7), 0.05, 2.35, 0.1)
		return done(0.25, draw(cap, 0.09, PAPER))
	end,

	-- It has one. Listen!
	["film/hat_light"] = function()
		local foot =
			pot("1.35 -0.6, 1.6 -0.55, 1.62 -0.25, 1.15 0.05, 1 0.5, 1.08 0.75, 0.9 0.85, 0 0.85", INK, 20)
		add(pot("0.8 0.8, 0.92 0.95, 0.78 1.08, 0.92 1.22, 0.78 1.35, 0.95 1.55, 0.8 1.7", LIGHT, 14), 0.05)
		skin = "0 5, 0.6 4.92, 1.15 4.6, 1.55 4.05, 1.65 3.4, 1.45 2.7, 1.05 2.05, 0.82 1.6"
		skin = pot(skin, 0xFFD257, 24, 180)
		for _, side in SIDES do
			put(eye(1, 80), side * 0.45, 3.75)
			put(line("-0.32 -0.06, -0.12 0.08, 0.12 0.08, 0.32 -0.04", 0.18), side * 0.5, 4.5, 0.12)
		end
		put(grin(0.95, 0.65), 0, 3.05)
		-- Rays that hover around it, as an idea has them.
		for i = -2, 2 do
			late:Add(draw(hose("0 1.9, 0 2.25", 0.14, GOLD, 1, 1), 0.05):Turn(0, 0, i * -42), 0, 3.4, 0)
		end
		add(hose("1 0.4 0, 2 0.4 0.1, 2.25 1 0.2, 2 1.6 0.35", 0.13, INK, 1, 2, true))
		late:Add(glove(1.1, true):Turn(0, 0, 4), 2, 1.5, 0.36)
		return done(0.24, draw(foot, 0.09, PAPER), Craft.lamp(skin:Minor(), { depth = 0.4 }))
	end,
}

for name, fn in Kit do
	Kit[name] = function(make)
		Shape, Craft, late = make.Shape, make.Craft, make.Shape.new()
		return fn()
	end
end
return Kit
