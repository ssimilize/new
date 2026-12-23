-- Food, toys and hats of the Moon, made four units wide.
local Bits = require(script.Parent.Parent.Parent.Decor.Bits)

local INK, GOLD, SNOW = Bits.INK, 0xFFC23A, 0xFFFFFF
local PALE, VIOLET, MINT, STEEL, CORAL = 0xF1F3FF, 0x8E6BFF, 0x5FE8C6, 0xC3CBE8, 0xFF6F86
local V = Vector3.new
local SIDES = { -1, 1 }
-- Of make; the skin under a face; what is added.
local Shape, Craft, skin, late

local function disc(width, height, colour, points)
	return Bits.disc(Shape, width, height, colour, points or 14)
end

-- "0 3, 0.5 3.4"; side -1 mirrors.
local function P(text, side)
	local out = {}
	for x, y, z in string.gmatch(text, "([^%s,]+) ([^%s,]+) ?([^,]*)") do
		table.insert(out, { tonumber(x) * (side or 1), tonumber(y), tonumber(z) })
	end
	return out
end

-- A flat stroke, thinner at its ends.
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

local function bow(width, rise, thick, colour)
	local points = {}
	for i = 0, 10 do
		local a = math.pi * i / 10
		points[i + 1] = { -math.cos(a) * width / 2, math.sin(a) * rise }
	end
	return stroke(points, thick, colour)
end

local function pot(text, colour, sides)
	return Bits.open(Shape, P(text), colour, sides or 20, 1, { soft = 180 })
end

local function limb(text, radius, colour, sides, smooth)
	local how = { sides = sides or 5, smooth = smooth or 1, colour = colour, cap = "round", soft = 180 }
	return Shape.tube(P(text), radius, how)
end

local function ball(size, colour, detail)
	return Shape.ball(size, detail or 2):Soft(180):Paint(colour)
end

local function put(thing, x, y, lift)
	Bits.on(skin, thing, x, y, late, lift or 0.08)
end

local function eye(size, x, y, colour, look)
	put(Bits.eye(Shape, size, { iris = colour, look = look, lid = false }), x, y)
end

local function add(shape, x, y, z)
	late:Add(shape:Shade({ top = 0.06, bottom = 0.1, edge = 0.1 }), x or 0, y or 0, z or 0)
end

local function cheeks(colour, x, y, size)
	for _, side in SIDES do
		put(disc(size, size * 0.64, colour), side * x, y)
	end
end

-- The face of somebody very small.
local function tiny(size, x, y, z, happy)
	local face = bow(1.1, if happy then -0.5 else 0.4, 0.36):Move(0, -1.05, 0)
	for _, side in SIDES do
		face:Add(disc(1, 1.35, INK, 10), side * 0.8, 0, 0)
		face:Add(disc(0.4, 0.42, SNOW, 6), side * 0.8 - 0.14, 0.3, 0.15)
	end
	late:Add(face:Scale(size), x, y, z)
end

local function crater(size, x, y, rim, deep)
	local out = pot("1.05 -0.2, 0.95 0.24, 0.68 0.12", rim, 12):Add(pot("0.7 0.13, 0 0.13", deep, 12))
	put(out:Scale(size):Turn(90, 0, 0), x, y, 0.02)
end

local function slab(points, thick, colour, round, puff)
	local how = { round = thick * round, steps = 1, puff = puff, colour = colour }
	return Shape.slab(points, thick, how):Soft(180)
end

local function star(size, thick, colour)
	local outline = {}
	for i = 0, 19 do
		local a = i * math.pi / 10
		local r = size * (0.82 + 0.2 * math.cos(a * 5))
		outline[i + 1] = { math.sin(a) * r, math.cos(a) * r }
	end
	return slab(outline, thick, colour, 0.35, thick * 0.3)
end

local function glass(shape)
	return Craft.piece(shape:Minor(), "SmoothPlastic", { transparency = 0.86, reflectance = 0.1 })
end

local function done(size, body, ...)
	body:Shade({ top = 0.06, bottom = 0.1, hollow = 0.3, contact = 0.2, edge = 0.1, fall = 0.04 })
	local pieces = { Craft.piece(body:Add(late:Minor()), "SmoothPlastic", { reflectance = 0.05 }), ... }
	for _, piece in pieces do
		piece.shape:Scale(size)
	end
	return pieces
end

local Kit = {
	-- Very ticklish, and somebody has just landed on it.
	["moon/food_cheese"] = function()
		local wedge = P("-2 0.65, -1.8 0.95, -1.3 1.1, 1.3 1.1, 1.8 0.95, 2 0.65, 0.3 -1.9, -0.3 -1.9")
		wedge = slab(wedge, 2.3, 0xFFB931, 0.12):Turn(-90, 0, 0):Move(0, 1.15, 0.2)
		wedge:Paint(function(_, _, _, _, ny)
			return if ny > 0.5 then 0xFFC93F else 0xFF9A1F
		end)
		skin = wedge:Clone()
		for _, side in SIDES do
			put(stroke(P("-0.36 0.26, 0.34 0, -0.36 -0.26", -side), 0.19), side * 0.66, 1.62)
			put(stroke(P("-0.2 -0.1, 0.05 0.04, 0.28 0.04", -side), 0.14), side * 0.7, 2.02, 0.12)
		end
		cheeks(0xFF7F5B, 1.12, 1.12, 0.46)
		put(Bits.mouth(Shape, 0.9, 0.66), 0, 1.1, 0.14)
		for _, at in P("-1.5 0.45 0.24, 1.42 0.42 0.3, 0.95 0.28 0.14") do
			crater(at[3], at[1], at[2], 0xFFE08A, 0xE89A2C)
		end
		skin:Turn(90, 0, 0)
		late:Turn(90, 0, 0)
		for _, at in P("-1.15 -0.7 0.4, 0.95 -0.95 0.3, 0.1 1 0.34, -0.8 0.4 0.2") do
			crater(at[3], at[1], at[2], 0xFFE08A, 0xE89A2C)
		end
		late:Turn(-90, 0, 0)
		-- First mouse on it.
		add(ball(V(0.75, 0.8, 0.65), PALE), -0.15, 2.65, 0.1)
		add(ball(V(1.05, 0.95, 0.95), 0xC9CDEA), -0.15, 3.35, 0.1)
		for _, side in SIDES do
			add(ball(V(0.6, 0.6, 0.18), 0xB9BEDD), side * 0.55 - 0.15, 3.85, 0)
			late:Add(disc(0.34, 0.34, 0xFFA9C6, 10), side * 0.55 - 0.15, 3.85, 0.1)
			add(ball(V(0.4, 0.26, 0.5), CORAL, 1), side * 0.24 - 0.15, 2.36, 0.25)
		end
		tiny(0.17, -0.15, 3.42, 0.58, true)
		late:Add(ball(0.16, CORAL, 1), -0.15, 3.3, 0.62)
		add(limb("0.05 2.8 0.3, 0.45 2.85 0.4, 0.75 3 0.35", 0.11, PALE))
		add(limb("0.8 2.2 0.35, 0.8 4.4 0.35", 0.06, STEEL, 6))
		local flag = P("0 0, 0.55 0.08, 1.1 -0.05, 1.05 0.65, 0.55 0.78, 0 0.7")
		add(slab(flag, 0.09, CORAL, 0.3), 0.84, 3.65, 0.35)
		return done(0.5, wedge)
	end,

	-- Its wish is not to be eaten.
	["moon/food_star"] = function()
		local dough = star(2.25, 0.85, 0xE8A45C):Move(0, 1.9, 0)
		local ice = star(1.9, 0.5, VIOLET):Move(0, 1.9, 0.3)
		skin = ice:Clone()
		dough:Add(ice)
		for _, side in SIDES do
			put(bow(0.6, -0.3, 0.14, SNOW), side * 0.48, 2.12)
			put(stroke(P("-0.2 0, 0.2 0.12", -side), 0.12, SNOW), side * 0.52, 2.58)
		end
		cheeks(0xFF9FD6, 0.9, 1.72, 0.42)
		put(disc(0.26, 0.32, SNOW, 12), 0, 1.62)
		for i, at in P("-1.35 2.4 30, 1.35 2.35 -40, 0.2 3 80, -0.85 0.95 60, 0.8 0.85 -20, 0.3 1.2 120") do
			local crumb = limb("0 -0.15 0, 0 0.15 0", 0.08, ({ GOLD, MINT, CORAL, SNOW })[i % 4 + 1])
			put(crumb:Turn(0, 0, at[3]), at[1], at[2])
		end

		local wax = pot("0.24 0, 0.24 0.85, 0.18 0.92, 0 0.94", SNOW, 12)
		wax:Split(function(x, y, z)
			return math.sin(math.atan2(z, x) + y * 7)
		end, CORAL)
		add(wax, 0, 3.85, 0)
		add(pot("0.05 0.9, 0.05 1.12, 0 1.13", INK, 5), 0, 3.85, 0)
		local flame = pot("0 0, 0.17 0.14, 0.2 0.3, 0.1 0.56, 0 0.78", 0xFFC23A, 10):Move(0, 4.86, 0)
		return done(0.42, dough, Craft.lamp(flame, { depth = 0.5 }))
	end,

	-- Eats itself. Finds itself delicious.
	["moon/food_noodles"] = function()
		local bowl =
			pot("0.85 0, 1 0.08, 0.98 0.25, 1.65 0.6, 2.02 1.3, 2.12 2.15, 2 2.2, 1.9 1.85", VIOLET, 20)
		bowl:Split(function(_, y)
			return y - 1.95
		end, GOLD)
		skin = bowl:Clone()
		bowl:Add(pot("1.95 1.85, 0 2", 0xE8792E, 20))
		for _, side in SIDES do
			eye(0.78, side * 0.55, 1.35, 0x25A98C, { 0, -0.6 })
			put(stroke(P("-0.3 -0.06, 0 0.06, 0.3 0", -side), 0.13), side * 0.6, 1.86, 0.1)
		end
		cheeks(0xFF9FD6, 1.15, 0.92, 0.44)
		put(disc(0.36, 0.34, INK), 0, 0.84)
		-- The noodle between its bowl and its mouth.
		local own = "0 0.86 1.6, 0.1 0.72 2.1, 0.8 0.65 2.2, 1.6 1.3 1.9, 1.5 2.4 1.35, 0.8 2.1 0.8"
		add(limb(own, 0.13, 0xFFE9A8, 5, 2))
		for i = 0, 3 do
			local noodle = limb("1.7 1.95 0, 1.2 2.55 0.5, 0.4 2.5 0.9, -0.6 1.95 0.6", 0.16, 0xFFE9A8, 5, 2)
			add(noodle:Turn(0, -50 - i * 86, 0))
		end
		add(ball(1.15, CORAL), -0.6, 2.85, -0.1)
		add(pot("0.7 -0.03, 1 0, 0.7 0.05", GOLD, 14):Turn(18, 0, -22), -0.6, 2.85, -0.1)
		tiny(0.15, -0.55, 2.98, 0.45, true)
		add(ball(V(1.05, 1.25, 0.4), SNOW):Turn(-14, -10, -16), 0.75, 2.6, -0.35)
		late:Add(ball(V(0.56, 0.56, 0.3), GOLD, 1):Turn(-14, -10, -16), 0.76, 2.62, -0.2)
		for _, side in SIDES do
			add(limb("0.9 1.8 -0.9, 1.9 4.1 -1.5", 0.1, CORAL):Turn(0, side * 5, 0))
		end
		return done(0.48, bowl)
	end,

	-- One side is always awake.
	["moon/toy_ball"] = function()
		local moon = ball(3.8, PALE, 6)
		moon:Split(function(x, _, z)
			return -z - 0.2 + x * 0.25
		end, 0x4A4F96)
		skin = moon:Clone()
		for _, side in SIDES do
			eye(0.94, side * 0.58, 0.32, 0x8E6BFF, { 0.4, 0.5 })
			put(stroke(P("-0.3 -0.08, 0 0.08, 0.3 0.04", -side), 0.15, 0x7B82B4), side * 0.66, 1.05, 0.06)
		end
		cheeks(0xFFB0CF, 1.15, -0.28, 0.5)
		put(Bits.mouth(Shape, 0.72, 0.5), 0, -0.5)
		for _, at in P("-0.95 1.3 0.26, 0.15 1.62 0.18, 1.25 0.95 0.16, -0.75 -1.2 0.3, 0.85 -1.2 0.2") do
			crater(at[3], at[1], at[2], SNOW, 0xBAC0E4)
		end
		-- The dark side sleeps, in a night cap of stars.
		skin:Turn(0, 180, 0)
		late:Turn(0, 180, 0)
		for _, side in SIDES do
			put(bow(0.72, -0.32, 0.15, PALE), side * 0.56, 0.2)
		end
		cheeks(0x8D7BE8, 1, -0.2, 0.42)
		put(disc(0.28, 0.32, PALE, 12), 0, -0.42)
		for i, at in P("-1 0.95 0.24, 0.55 1.25 0.3, -0.2 1.55 0.16, 1.2 0.6 0.15, 0.6 -1.15 0.24") do
			local a = at[3]
			put(disc(a * 0.7, a * 2, GOLD, 4):Turn(0, 0, i * 9), at[1], at[2])
			put(disc(a * 2, a * 0.7, GOLD, 4):Turn(0, 0, i * 9), at[1], at[2])
		end
		late:Turn(0, 180, 0)
		return done(0.475, moon)
	end,

	-- The fish drives.
	["moon/hat_helmet"] = function()
		local ring = pot("1.55 -0.7, 2.05 -0.65, 2.15 -0.35, 2.05 -0.05, 1.7 0.1, 1.2 0.16, 0 0.2", CORAL, 24)
		for i = 0, 7 do
			local a = (i + 0.5) * math.pi / 4
			ring:Add(ball(0.32, GOLD, 1), math.cos(a) * 2.08, -0.35, math.sin(a) * 2.08)
		end
		add(pot("1.6 0.1, 1.68 0.2, 1.6 0.32, 1.45 0.3", GOLD, 24))

		local rest = late
		late = Shape.new()
		local fish = ball(V(1.75, 1.55, 1.7), 0xFF9330, 4):Move(0, 1.65, 0.1)

		fish:Split(function(_, y, z)
			return y - 1.95 + 0.28 * z
		end, 0x8A5236)
		skin = fish:Clone()
		for _, side in SIDES do
			eye(0.6, side * 0.36, 1.6, 0x3F6BE8, { 0, 0.2 })
			put(stroke(P("-0.26 0.1, 0 0.06, 0.26 -0.08", -side), 0.13), side * 0.36, 2, 0.1)
			put(disc(0.42, 0.34, GOLD, 14), side * 0.3, 2.22, 0.09)
			put(disc(0.28, 0.21, 0xBFF0FF, 10), side * 0.3, 2.22, 0.14)
			add(ball(V(0.7, 0.26, 0.4), 0xFFB347):Turn(0, side * 35, side * 28), side * 0.82, 1.1, 0.75)
		end
		put(bow(0.34, -0.1, 0.1), 0, 1.22)
		local tail = P("0 0.1, 0.55 0.75, 1 0.6, 0.8 0, 1 -0.55, 0.5 -0.6, 0 -0.1")
		add(slab(tail, 0.16, 0xFFB347, 0.35):Turn(0, 65, 0), 0.05, 1.7, -0.65)
		add(pot("0.36 0, 0.42 -0.07, 0.5 0, 0.42 0.07, 0.36 0", 0x2A2D5E, 12):Turn(52, 0, 0), 0, 0.88, 1.2)
		add(limb("0 0.1 0.9, 0 0.88 1.2", 0.08, STEEL))
		rest:Add(fish:Add(late):Scale(1.25), 0, -0.45, -0.1)
		late = rest
		for _, at in P("-1.05 2.4 0.2, -0.85 2.85 0") do
			add(ball(0.26, 0xD9F6FF, 1), at[1], at[2], at[3])
		end

		local bowl = pot("1.6 0.2, 2 0.75, 2.2 1.55, 2.05 2.4, 1.55 3.05, 1.2 3.25", 0xBFEFFF, 24)
		add(pot("1.12 3.2, 1.25 3.12, 1.38 3.25, 1.25 3.38, 1.12 3.3", 0xE4FAFF, 24))
		return done(0.25, ring, glass(bowl))
	end,

	-- They have come far. One of them holds the map upside down.
	["moon/hat_ufo"] = function()
		local hull = pot("0.9 0.1, 1.6 0.4, 2.45 0.85, 2.6 1.05, 2.45 1.22, 1.5 1.5, 0 1.4", STEEL, 24)
		hull:Split(function(_, y)
			return y - 1.12
		end, VIOLET)
		hull:Add(pot("1.5 1.45, 1.56 1.6, 1.42 1.66", GOLD, 24))
		hull:Turn(5, 0, -7)
		local lamps = Shape.new()
		for i = 0, 8 do
			local a = i * math.pi / 4.5
			local lamp = ball(0.36, ({ GOLD, MINT, CORAL })[i % 3 + 1])
			lamps:Add(lamp, math.cos(a) * 2.3, 0.78, math.sin(a) * 2.3)
		end
		lamps:Turn(5, 0, -7)
		for i = 0, 2 do
			local foot = pot("0.36 -0.12, 0.38 0, 0.16 0.16, 0 0.18", CORAL, 12):Turn(0, 0, -40)
			local leg = limb("0.9 0.4 0, 1.35 -0.3 0", 0.12, GOLD, 6):Add(foot, 1.4, -0.42, 0)
			add(leg:Turn(0, i * 120 - 30, 0))
		end
		for i, side in SIDES do
			local x, colour = side * 0.62, if i == 1 then MINT else 0xC9F06A
			local head = ball(V(1, 1.05, 0.9), colour, 3)
			head:Taper(0.75, 1.1)
			add(head, x, 2.15, 0.15)
			add(limb(`{x} 2.5 0.1, {x + side * 0.12} 2.95 0.1`, 0.06, colour))
			add(ball(0.24, GOLD, 1), x + side * 0.12, 3, 0.1)
			if i == 1 then
				late:Add(Bits.eye(Shape, 0.6, { iris = VIOLET, lid = false }), x, 2.25, 0.62)
				late:Add(bow(0.34, -0.14, 0.09), x, 1.88, 0.58)
				add(limb("-1 1.7 0.4, -1.3 2.1 0.5, -1.2 2.5 0.5", 0.1, colour))
			else
				tiny(0.24, x, 2.28, 0.6)
			end
		end
		local map = Shape.box(V(0.95, 0.55, 0.05), { colour = 0xFFF3DC })
		map:Add(stroke(P("-0.35 0.12, -0.1 -0.08, 0.1 0.1, 0.32 -0.1"), 0.08, CORAL), 0, 0, 0.04)
		add(map:Turn(-25, 0, 8), 0.72, 1.62, 0.85)

		local dome = pot("1.45 1.55, 1.52 2.2, 1.3 2.85, 0.8 3.28, 0 3.42", 0xBFEFFF, 22):Turn(5, 0, -7)
		return done(0.25, hull, glass(dome), Craft.lamp(lamps, { depth = 0.5 }))
	end,

	-- They talk about you.
	["moon/hat_antenna"] = function()
		local band =
			"-1.95 -0.8 0, -1.6 -0.15 0, -0.85 0.28 0, 0 0.42 0, 0.85 0.28 0, 1.6 -0.15 0, 1.95 -0.8 0"
		band = limb(band, 0.24, VIOLET, 6, 2):Scale(1, 1, 1.5)
		for i, side in SIDES do
			local socket = pot("0.42 -0.15, 0.4 0.12, 0.2 0.25, 0 0.26", GOLD, 14)
			band:Add(socket:Turn(0, 0, side * -18), side * 0.85, 0.5, 0)

			local coil = {}
			for k = 0, 17 do
				local a, t = k * math.pi / 2.7, k / 17
				local x = side * (0.9 + 0.55 * t * t) + math.cos(a) * 0.24
				coil[k + 1] = { x, 0.65 + t * 1.75, math.sin(a) * 0.24 }
			end
			band:Add(Shape.tube(coil, 0.075, { sides = 4, colour = STEEL, soft = 180 }))
			local top = star(1.12, 0.62, if i == 1 then GOLD else 0xFF9FD6)
			skin = top:Clone()
			late = Shape.new()
			cheeks(if i == 1 then 0xFF8A3A else 0xE85AA8, 0.5, -0.16, 0.24)
			if i == 1 then
				put(disc(0.17, 0.2, INK, 10), 0.1, -0.24)
			else
				put(Bits.mouth(Shape, 0.4, 0.3), -0.06, -0.16)
			end
			for _, k in SIDES do
				local eye = if i == 1 then disc(0.26, 0.38, INK) else bow(0.36, 0.2, 0.11)
				put(eye, k * 0.27 - side * 0.08, 0.1)
			end
			band:Add(top:Add(late:Minor()):Turn(0, side * -14, side * -12), side * 1.5, 3.3, 0)
		end
		late = Shape.new()
		return done(0.25, band)
	end,
}

for name, fn in Kit do
	Kit[name] = function(make)
		Shape, Craft, late = make.Shape, make.Craft, make.Shape.new()
		return fn()
	end
end
return Kit
