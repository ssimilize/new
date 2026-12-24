-- Decor of Jelly Lagoon: clear, round, wet, with something to see inside. What each does: src/shared/Acts/jelly.luau.
-- A clear shell over a bright filling: a core of its own colour, or a hollow whose far wall shines (then things float in it).
local Bits = require(script.Parent.Parent.Bits)

local TEAL, PINK, LIME, LEMON, GRAPE = 0x25E0D0, 0xFF4FA0, 0x9CFF5E, 0xFFD84D, 0x9A6BFF
local CREAM, RED, ORANGE, SKY = 0xFFF3FA, 0xFF2E55, 0xFF9F2E, 0x4DB8FF
local CARAMEL, LEAF, WHITE, BISCUIT = 0xB85420, 0x3FBF62, 0xFFFFFF, 0xF0B878

local open = Bits.open

-- More than 2,500 triangles: the stars of the ranch.
local function star(make)
	return { landmark = true, make = make }
end

-- Light, shade and a shine at the foot for what is wet but not clear: small jellies, icing, sticks.
local function glaze(make, shape, glow)
	local Shape = make.Shape
	local Colour, light = Shape.Colour, Shape.LIGHT
	local _, low, _, _, high = shape:Bounds()
	shape:Paint(function(_, y, _, nx, ny, nz, colour)
		local lit = nx * light[1] + ny * light[2] + nz * light[3]
		local share = (y - low) / math.max(high - low, 0.01)
		local tone = Colour.dark(colour, 0.2 * math.clamp(0.25 - lit, 0, 1))
		tone = Colour.light(tone, 0.3 * math.clamp(lit - 0.55, 0, 1))
		return if glow then Colour.mix(tone, glow, 0.42 * (1 - share) ^ 1.6) else tone
	end)
	return shape:Calm(0.78):Minor()
end

--[[
	Jelly: shell, filling, and `solid`: what is on it or in it.
	  fill    the filling, a shape of its own (false: none). It shines by itself, so jelly stays bright in the shade
	  hollow  true: one looks into it, on the far wall of the filling: things float in it
	  lit     more that shines with it (a scene in a glass)
	  own     true: a small thing that shines itself, not clear
	  clear   how clear the shell is        glow   the colour that gathers at the foot
]]
local function jelly(make, shape, solid, options)
	local Shape = make.Shape
	local Colour, light = Shape.Colour, Shape.LIGHT
	local o = options or {}
	local _, low, _, _, high = shape:Bounds()
	local tall = math.max(high - low, 0.01)
	local glow = o.glow
	shape:Soft(o.soft or 100)
	local fill = o.fill
	local pieces = {}
	if fill then
		fill:Soft(180)
		fill:Paint(function(_, y, _, nx, ny, nz, colour)
			local share = math.clamp((y - low) / tall, 0, 1)
			local tone = Colour.mix(colour, glow or Colour.light(colour, 0.5), 0.8 * (1 - share) ^ 1.6)
			if o.hollow then
				return tone
			end
			local lit = nx * light[1] + ny * light[2] + nz * light[3]
			return Colour.light(
				Colour.dark(tone, 0.04 + 0.26 * math.clamp(0.3 - lit, 0, 1)),
				0.2 * math.max(0, lit)
			)
		end)
		fill:Minor()
		if o.hollow then
			fill:Flip()
			for t = 1, #fill.o do
				fill.o[t] = -1 -- inside out on purpose: the far wall is seen, the near one is not
			end
		end
	end
	shape:Paint(function(_, y, _, nx, ny, nz, colour)
		local share = math.clamp((y - low) / tall, 0, 1)
		local lit = nx * light[1] + ny * light[2] + nz * light[3]
		local tone = Colour.mix(Colour.light(glow or colour, 0.2), colour, math.min(1, 0.35 + share * 1.4))
		tone = Colour.dark(tone, 0.2 * math.clamp(0.1 - lit, 0, 1))
		return Colour.light(tone, 0.34 * math.clamp(lit - 0.5, 0, 1))
	end)
	if o.own then
		shape:Paint(function(_, _, _, nx, ny, nz, colour)
			local lit = nx * light[1] + ny * light[2] + nz * light[3]
			return Colour.dark(colour, 0.07 + 0.3 * math.clamp(0.45 - lit, 0, 1))
		end)
		table.insert(pieces, make.Craft.piece(shape, "Neon"))
		if solid then
			table.insert(pieces, make.Craft.piece(solid, "SmoothPlastic"))
		end
		return pieces
	end
	shape:Calm(0.7)
	table.insert(
		pieces,
		make.Craft.piece(shape, "SmoothPlastic", { transparency = o.clear or 0.4, reflectance = 0.04 })
	)
	if fill or o.lit then
		local shining = fill or Shape.new()
		if o.lit then
			shining:Add(o.lit)
		end
		table.insert(pieces, make.Craft.piece(shining, "Neon"))
	end
	if solid then
		table.insert(pieces, make.Craft.piece(solid, "SmoothPlastic"))
	end
	return pieces
end

-- For what shines itself: light is painted, so its shape stays readable.
local function tame(shape)
	return shape:Paint(function(_, _, _, _, ny, _, tone)
		return shape.Colour.dark(tone, 0.04 + 0.2 * math.clamp(0.7 - ny, 0, 1))
	end)
end

-- A white window light that follows the skin, with its small brother.
local function shine(Shape, body, into, x, y, size, turn)
	local a = math.rad(turn or 35)
	Bits.on(body, Bits.disc(Shape, size, size * 0.46, WHITE, 14):Turn(0, 0, turn or 35), x, y, into, 0.05)
	Bits.on(
		body,
		Bits.disc(Shape, size * 0.3, size * 0.26, WHITE, 9),
		x - math.cos(a) * size * 0.72,
		y - math.sin(a) * size * 0.72,
		into,
		0.05
	)
	return into
end

-- Icing that runs down a turned body: `line` = the body from the middle of its top outwards and down, { radius, height }.
-- fall(angle) = how far it runs along that line; wave(angle) = the flutes of the body under it.
local function coat(Shape, line, colour, o)
	local long = { 0 }
	for i = 2, #line do
		long[i] = long[i - 1]
			+ math.sqrt((line[i][1] - line[i - 1][1]) ^ 2 + (line[i][2] - line[i - 1][2]) ^ 2)
	end
	local function at(d)
		local i = 2
		while i < #line and long[i] < d do
			i += 1
		end
		local a, b, part = line[i - 1], line[i], long[i] - long[i - 1]
		local t = math.min((d - long[i - 1]) / part, 1)
		local dr, dh = (b[1] - a[1]) / part, (b[2] - a[2]) / part
		return a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, -dh, dr
	end
	local out = Shape.new()
	local sides, thick = o.sides or 40, o.thick or 0.2
	local rows =
		{ { 0.22, 1 }, { 0.45, 1 }, { 0.66, 1 }, { 0.82, 1.1 }, { 0.94, 1.15 }, { 0.995, 0.7 }, { 1, -0.4 } }
	local tint = Shape.Colour.of(colour)
	local middle = out:Vertex(0, line[1][2] + thick, 0)
	local before
	for _, row in rows do
		local ring = {}
		for s = 1, sides do
			local a = (s - 1) / sides * 2 * math.pi
			local far = o.fall(a)
			local r, h, nr, nh = at(far * row[1])
			local w = if o.wave then o.wave(a) else 1
			local push = thick * row[2]
			ring[s] = out:Vertex(
				math.cos(a) * (r * w + nr * push),
				h + nh * push,
				math.sin(a) * (r * w + nr * push)
			)
		end
		for s = 1, sides do
			local n = s % sides + 1
			if before then
				out:Quad(before[s], before[n], ring[n], ring[s], tint, Shape.SOFT, 0)
			else
				out:Triangle(middle, ring[n], ring[s], tint, Shape.SOFT, 0)
			end
		end
		before = ring
	end
	return out:Soft(180)
end

-- A fall for coat: `base` studs everywhere, and drips { degrees, how much longer, half its width in degrees }.
local function drips(base, list)
	return function(a)
		local more = 0
		for _, d in list do
			local off = math.abs((math.deg(a) - d[1] + 180) % 360 - 180) / (d[3] or 10)
			more = math.max(more, d[2] * math.exp(-off ^ 3))
		end
		return base + more
	end
end

-- Coarse sugar that catches the light. where: as in Shape.Spots.
local function sugar(Shape, body, into, count, size, seed, where, colour)
	local grain = Shape.lathe({ { 0, -0.5 }, { 0.5, 0 }, { 0, 0.5 } }, { sides = 4, soft = 0 })
	grain:Paint(function(_, y)
		return if y > 0 then colour or WHITE else Shape.Colour.dark(colour or WHITE, 0.1)
	end)
	grain:Calm(0.7):Minor()
	for i, at in body:Spots(count, seed or 1, { where = where }) do
		into:Add(
			grain:Clone():Scale(size * (0.7 + 0.5 * ((i * 0.618) % 1))):Turn(i * 47, i * 71, i * 23),
			at[1] + at[4] * size * 0.1,
			at[2] + at[5] * size * 0.1,
			at[3] + at[6] * size * 0.1
		)
	end
	return into
end

-- A dollop of whipped cream, twisted, standing on 0.
local function cream(Shape, size, colour)
	return open(
			Shape,
			{ { 0.5, 0 }, { 0.62, 0.22 }, { 0.5, 0.5 }, { 0.34, 0.62 }, { 0.2, 0.86 }, { 0, 1 } },
			colour or WHITE,
			12,
			0,
			{
				wave = function(a)
					return 1 + 0.13 * math.sin(a * 6 + 0.5)
				end,
			}
		)
		:Twist(75)
		:Soft(180)
		:Scale(size)
end

-- A flat puddle where jelly has stood for a while.
local function puddle(Shape, r, colour, seed)
	return open(Shape, { { r, 0.01 }, { r * 0.95, 0.09 }, { r * 0.7, 0.13 }, { 0, 0.14 } }, colour, 22, 0, {
		wave = function(a)
			return 1 + 0.09 * math.sin(a * 3 + (seed or 1)) + 0.05 * math.sin(a * 7 + (seed or 1) * 2)
		end,
	}):Soft(180)
end

-- Rosy cheeks where the skin still looks at the viewer; for heads too small for those of Bits.face.
local function cheeks(Shape, body, into, x, y, size, colour)
	for _, side in { -1, 1 } do
		Bits.on(body, Bits.disc(Shape, size, size * 0.64, colour or Bits.CHEEK, 10), side * x, y, into, 0.05)
	end
	return into
end

-- Puts a thing just under the skin of a body, where one sees it through the shell.
local function within(body, into, thing, x, y, deep)
	local z, nx, ny, nz = body:Front(x, y)
	if z then
		into:Add(thing, x - nx * deep, y - ny * deep, z - nz * deep)
	end
	return into
end

-- A small fish that looks along +z.
local function fish(Shape, long, colour, second)
	local out = Shape.ball(Vector3.new(0.5, 0.66, 1), 3):Paint(colour)
	out:Split(function(_, _, z)
		return 0.09 - math.abs(z - 0.08)
	end, second or WHITE)
	out:Add(
		Shape.slab({ { 0, 0.07 }, { -0.42, 0.36 }, { -0.34, 0 }, { -0.42, -0.36 }, { 0, -0.07 } }, 0.1, {
			round = 0.04,
			steps = 1,
			colour = colour,
		}):Turn(0, -90, 0),
		0,
		0,
		-0.42
	)
	out:Add(
		Shape.ball(Vector3.new(0.12, 0.42, 0.5), 2):Paint(second or WHITE):Turn(-24, 0, 0),
		0,
		0.33,
		-0.06
	)
	for _, side in { -1, 1 } do
		out:Add(
			Shape.ball(Vector3.new(0.3, 0.1, 0.24), 1):Paint(second or WHITE):Turn(0, side * 20, side * -30),
			side * 0.27,
			-0.1,
			0
		)
	end
	return out:Soft(180):Scale(long)
end

-- Candy stripes that wind round a stick.
local function stripes(shape, colour, turns, slope)
	return shape:Split(function(x, y, z)
		return math.sin(math.atan2(z, x) * turns + y * slope)
	end, colour)
end

-- A gummy bear pressed in a mould: one skin for body and head, a round belly, paws. sing(make, body, on) gives it its face.
local function bear(colour, belly, sing)
	return star(function(make)
		local Shape = make.Shape
		local form = { { 0, 1.45, 0, 1.28 }, { 0, 3.3, 0.05, 1.2 } }
		local body = Shape.puff(form, { detail = 5, blend = 0.25, centre = { 0, 2.3, 0 }, colour = colour })
		body:Split(function(x, y, z)
			return if z > 0 then 1 - (x / 0.68) ^ 2 - ((y - 1.4) / 0.72) ^ 2 else -1
		end, belly)
		local on = Shape.new()
		for _, side in { -1, 1 } do
			body:Add(
				Shape.ball(Vector3.new(0.95, 0.95, 0.62), 2):Soft(180):Paint(colour),
				side * 0.86,
				4.2,
				0
			)
			body:Add(
				Shape.ball(Vector3.new(0.85, 1.5, 0.85), 2):Soft(180):Paint(colour):Turn(-58, 0, side * 26),
				side * 1.12,
				2,
				0.8
			)
			body:Add(Shape.ball(Vector3.new(1.15, 1, 1.5), 3):Paint(colour), side * 0.72, 0.48, 0.8)
			on:Add(Bits.disc(Shape, 0.48, 0.44, belly, 10), side * 0.86, 4.22, 0.33)
			on:Add(Bits.disc(Shape, 0.62, 0.56, belly, 12), side * 0.72, 0.52, 1.6)
		end
		Bits.trim(body)
		sing(make, body, on)
		shine(Shape, body, on, -0.6, 4.12, 0.4, 35)
		local fill = Shape.puff(form, { detail = 4, blend = 0.25, centre = { 0, 2.3, 0 }, colour = colour })
			:Inflate(-0.17)
		for _, side in { -1, 1 } do
			fill:Add(
				Shape.ball(Vector3.new(0.62, 1.2, 0.62), 1):Paint(colour):Turn(-58, 0, side * 26),
				side * 1.12,
				2,
				0.8
			)
			fill:Add(Shape.ball(Vector3.new(0.9, 0.76, 1.2), 1):Paint(colour), side * 0.72, 0.48, 0.8)
		end
		return jelly(make, body, on, { fill = fill, clear = 0.36, glow = belly })
	end)
end

-- The ribs of a scallop, and every other one paler.
local function ribs(a, t)
	return 1 + 0.05 * math.sin(math.min(1, t * 1.6) * math.pi) * math.sin(a * 9)
end
local function shellBand(x, _, z)
	return math.sin(math.atan2(z, x) * 9) - 0.25
end

return {
	-- A pudding as big as a pony. It never quite stops wobbling, and it finds that very funny.
	["jelly/decor_pudding"] = star(function(make)
		local Shape = make.Shape
		local function flute(a)
			return 1 + 0.035 * math.sin(a * 10 + math.pi)
		end
		local line =
			{ { 0, 4.45 }, { 2.5, 4.42 }, { 3, 4.2 }, { 3.4, 3.6 }, { 4, 2.1 }, { 4.4, 0.8 }, { 4.15, 0.3 } }
		local pudding = open(Shape, line, 0xFFD23A, 40, 0, { wave = flute })
		local fill = Shape.lathe(
			{ { 0, 4.3 }, { 2.9, 4.1 }, { 3.9, 2.1 }, { 4.25, 0.8 }, { 3.9, 0.34 }, { 0, 0.34 } },
			{ sides = 24, colour = 0xF7A81C }
		)
		local solid = Shape.new()
		-- Fruit that was stirred in, and a raisin who lives there.
		for _, at in
			{
				{ -3, 1.05, RED },
				{ -1.5, 0.75, SKY },
				{ 1.7, 0.7, 0x7B4BFF },
				{ -2.9, 2.5, 0x7B4BFF },
				{ 2.6, 3, RED },
			}
		do
			local berry = Shape.ball(Vector3.new(1.05, 0.95, 0.7), 2):Soft(180):Paint(at[3])
			within(pudding, solid, glaze(make, berry), at[1], at[2], 0.12)
		end
		local face = Bits.on(pudding, Bits.face(Shape, 3.3, { mood = "laugh" }), 0, 2.15, Shape.new(), 0.1)
		local raisin = glaze(make, Shape.ball(Vector3.new(1, 0.85, 0.6), 2):Soft(180):Paint(0x6B2E5A))
		for _, side in { -1, 1 } do
			raisin:Add(Bits.eye(Shape, 0.36, { lid = false, look = { -1, 0.6 } }), side * 0.2, 0.08, 0.3)
		end
		Bits.on(pudding, raisin, 3, 0.95, face, -0.05, true)
		-- Caramel runs down, and a wreath of cream waits for the cherry.
		local caramel = coat(Shape, line, CARAMEL, {
			sides = 46,
			wave = flute,
			thick = 0.2,
			fall = drips(3.15, {
				{ 20, 1.7 },
				{ 58, 0.8 },
				{ 122, 0.9 },
				{ 158, 1.5 },
				{ 196, 0.7 },
				{ 232, 1.9 },
				{ 275, 1.1 },
				{ 318, 1.6 },
				{ 352, 0.6 },
			}),
		})
		shine(Shape, caramel, face, -1.6, 4.2, 0.9, 12)
		shine(Shape, pudding, face, -3.05, 1.9, 0.75, 70)
		face:Add(glaze(make, caramel))
		Bits.around(7, function(a, i)
			face:Add(
				glaze(make, cream(Shape, 0.82 + 0.1 * (i % 2)):Turn(0, i * 40, 0), 0xFFE3C4),
				math.cos(a) * 1.42,
				4.55,
				math.sin(a) * 1.42
			)
		end)
		-- A saucer with a rim of pink, and crumbs.
		local plate = open(
			Shape,
			{ { 3.4, 0.02 }, { 4.7, 0.2 }, { 5, 0.46 }, { 4.85, 0.52 }, { 4.2, 0.26 } },
			WHITE,
			36,
			0,
			{
				wave = function(a)
					return 1 + 0.025 * math.sin(a * 12)
				end,
			}
		)
		plate:Split(function(x, _, z)
			return math.sqrt(x * x + z * z) - 4.66
		end, PINK)
		face:Add(glaze(make, plate))
		solid:Add(face)
		return jelly(make, pudding, solid, { fill = fill, hollow = true, glow = 0xFFE27A, clear = 0.66 })
	end),
	["jelly/decor_cherry"] = function(make)
		local Shape = make.Shape
		local cherry = Bits.pot(
			Shape,
			{ { 0, 0 }, { 0.62, 0.08 }, { 1.02, 0.85 }, { 0.82, 1.52 }, { 0.3, 1.75 }, { 0, 1.58 } },
			RED,
			18,
			{ smooth = 2 }
		)
		local solid = Shape.tube(
			{ { 0, 1.5, 0 }, { 0.12, 2.3, 0 }, { 0.5, 3, 0 }, { 0.8, 3.3, 0 } },
			function(t)
				return 0.09 + 0.09 * t ^ 4
			end,
			{ sides = 6, smooth = 1, colour = LEAF }
		)
		solid:Add(
			Shape.slab(
				Shape.Outline.leaf(1.5, 0.85, 5),
				0.1,
				{ puff = 0.05, rings = 1, colour = LEAF, soft = 180 }
			)
				:Turn(-20, 30, -78),
			0.35,
			2.75,
			0
		)
		glaze(make, solid)
		Bits.on(
			cherry,
			Bits.face(Shape, 1.15, { mood = "tongue", look = { 0, -0.5 }, iris = 0x8A4A1E }),
			0,
			0.85,
			solid,
			0.05
		)
		shine(Shape, cherry, solid, -0.5, 1.4, 0.42, 30)
		return jelly(make, cherry, solid, { own = true, glow = 0xFF6A4A })
	end,

	-- A whale who breathes bubbles. A small fish lives in her and thinks she is the sea.
	["jelly/decor_whale"] = star(function(make)
		local Shape = make.Shape
		local body = Shape.puff(
			{ { 0, 2.65, 0.6, 2.85 }, { 0, 2.3, -2.4, 2 }, { 0, 2.6, -4, 1.1 } },
			{ detail = 6, blend = 0.3, centre = { 0, 2.5, -0.8 }, colour = TEAL }
		)
		local fill = Shape.puff(
			{ { 0, 2.65, 0.6, 2.75 }, { 0, 2.3, -2.4, 1.9 }, { 0, 2.6, -4, 1 } },
			{ detail = 4, blend = 0.3, centre = { 0, 2.5, -0.8 }, colour = 0x3FE3E0 }
		):Flat(0.14)
		body:Flat(0.08)
		-- A pale belly with folds in it.
		body:Split(function(x, y, z)
			return 1.55 + 0.16 * z - 0.05 * x * x - y
		end, 0xE9FFF9)
		local solid = Shape.new()
		for _, x in { -1.5, -0.75, 0, 0.75, 1.5 } do
			Bits.on(
				body,
				Bits.line(Shape, { { 0, -0.42 }, { 0, 0 }, { 0, 0.42 } }, 0.09, 0x8FE3DA),
				x,
				0.95 - 0.06 * x * x,
				solid,
				0.03
			)
		end
		local fins = Shape.new()
		for _, side in { -1, 1 } do
			fins:Add(
				Shape.ball(Vector3.new(2.7, 0.55, 1.5), 3)
					:Paint(0x17C4CC)
					:Bend(24, 0)
					:Turn(0, side * 24, side * -16),
				side * 3.2,
				1.45,
				0.7
			)
			-- Her tail stands up behind her like a heart.
			fins:Add(
				Shape.ball(Vector3.new(1.45, 2.5, 0.5), 3):Paint(0x17C4CC):Turn(-14, 0, side * -48),
				side * 1.05,
				5.35,
				-5.75
			)
			Bits.on(
				body,
				Bits.eye(Shape, 1.35, { look = { -side * 0.25, 0.7 }, iris = 0x2E6BE0, lash = side }),
				side * 1.42,
				3.05,
				solid,
				0.07
			)
			Bits.on(body, Bits.disc(Shape, 1, 0.62, Bits.CHEEK, 16), side * 2.05, 2.1, solid, 0.06)
		end
		fins:Add(Shape.tube({ { 0, 3.3, -5.15 }, { 0, 3.9, -5.6 }, { 0, 4.8, -5.7 } }, function(t)
			return 0.45 + 0.1 * math.sin(t * 3)
		end, { sides = 9, smooth = 1, cap = "round", colour = 0x1BD0CE }))
		solid:Add(glaze(make, fins, 0x9DFFF0))
		Bits.on(
			body,
			Bits.line(
				Shape,
				{ { -1.15, 0.24 }, { -0.6, -0.08 }, { 0, -0.18 }, { 0.6, -0.08 }, { 1.15, 0.24 } },
				0.17
			),
			0,
			1.98,
			solid,
			0.09
		)
		-- Lips of the blowhole, and what comes out of it.
		solid:Add(
			glaze(
				make,
				Shape.tube(
					Bits.ring(14, 0.52, true),
					0.2,
					{ closed = true, smooth = 0, sides = 6, colour = 0x9DFFF0 }
				)
			),
			0,
			5.5,
			0.4
		)
		for _, at in { { 0, 5.75, 0.5, 0.85 }, { 0.62, 6.05, 0.3, 0.5 }, { -0.5, 6.1, 0.4, 0.36 } } do
			local bubble = Shape.ball(at[4], 2):Soft(180):Paint(0xD9FBFF)
			body:Add(bubble, at[1], at[2], at[3])
			solid:Add(
				Bits.disc(Shape, at[4] * 0.3, at[4] * 0.2, WHITE, 8):Turn(-20, -20, 30),
				at[1] - at[4] * 0.2,
				at[2] + at[4] * 0.24,
				at[3] + at[4] * 0.42
			)
		end
		-- Barnacles that came along.
		for _, at in { { 2.05, 4.35, 0.5 }, { 1.6, 4.75, 0.36 }, { 2.4, 3.95, 0.3 } } do
			local ring = open(
				Shape,
				{ { 0.6, 0 }, { 0.34, 0.45 }, { 0.2, 0.45 }, { 0.14, 0.2 }, { 0, 0.2 } },
				CREAM,
				9,
				0
			):Scale(at[3]):Turn(90, 0, 0)
			Bits.on(body, glaze(make, ring), at[1], at[2], solid, 0, true)
		end
		local guest = within(
			body,
			Shape.new(),
			tame(fish(Shape, 1.7, 0xFF7A10, 0xFFC23A)):Turn(0, 84, 8),
			0,
			3.95,
			0.75
		)
		shine(Shape, body, solid, -1.5, 4.7, 1.1, 32)
		return jelly(
			make,
			body,
			solid,
			{ fill = fill, lit = guest, hollow = true, glow = 0xD8FFFF, clear = 0.58 }
		)
	end),

	-- A jellyfish who carries four little ones round and round.
	["jelly/decor_carousel"] = star(function(make)
		local Shape = make.Shape
		local base = open(
			Shape,
			{ { 5.35, 0 }, { 5.6, 0.32 }, { 5.45, 0.72 }, { 4.9, 0.88 }, { 2.6, 0.9 }, { 0, 0.92 } },
			GRAPE,
			40,
			0,
			{
				wave = function(a)
					return 1 + 0.02 * math.sin(a * 20)
				end,
			}
		)
		-- A flower on the floor.
		base:Split(function(x, y, z)
			local r, a = math.sqrt(x * x + z * z), math.atan2(z, x)
			return if y > 0.8 then 3.3 + 0.9 * math.cos(a * 8) - r else -1
		end, 0xD9C6FF)
		local solid = Shape.new()
		Bits.around(8, function(a, i)
			local colour = ({ LEMON, PINK, TEAL, LIME })[i % 4 + 1]
			local gum =
				open(Shape, { { 0.46, 0 }, { 0.48, 0.16 }, { 0.32, 0.58 }, { 0, 0.72 } }, colour, 10, 0):Soft(
					180
				)
			local on = glaze(make, gum:Clone(), 0xFFF3C0)
			sugar(Shape, gum, on, 3, 0.15, i, function(_, y)
				return y > 0.2
			end)
			solid:Add(on, math.cos(a) * 4.85, 0.84, math.sin(a) * 4.85)
		end)
		-- The pole is a stick of rock.
		local pole = Shape.tube(
			{ { 0, 0.7, 0 }, { 0, 4.6, 0 }, { 0, 8.6, 0 } },
			0.5,
			{ sides = 12, smooth = 7, colour = WHITE }
		)
		stripes(pole, PINK, 2, 1.9)
		solid:Add(glaze(make, pole))
		solid:Add(
			glaze(
				make,
				open(Shape, { { 1.5, 0.86 }, { 1.45, 1.2 }, { 0.9, 1.5 }, { 0.5, 1.9 } }, PINK, 20, 0, {
					wave = function(a)
						return 1 + 0.07 * math.sin(a * 5)
					end,
				}):Soft(180),
				0xFFC0DC
			)
		)
		return jelly(make, base, solid, { fill = false, clear = 0, glow = 0xD9C6FF })
	end),
	["jelly/decor_carousel_top"] = star(function(make)
		-- Its middle on the pole, at the origin; the seats hang from it.
		local Shape = make.Shape
		local function hem(a, t)
			return 1 + 0.045 * math.max(0, t - 0.3) * 2 * math.sin(a * 9)
		end
		local bell = Shape.lathe({
			{ 0, 3.2 },
			{ 1.8, 2.88 },
			{ 2.65, 2.5 },
			{ 3.75, 1.7 },
			{ 4.6, 0.7 },
			{ 5, -0.1 },
			{ 5.1, -0.4 },
			{ 4.75, -0.72 },
			{ 3.6, -0.15 },
			{ 0, 0.4 },
		}, {
			sides = 30,
			smooth = 0,
			colour = PINK,
			wave = hem,
		})
		bell:Split(function(x, y, z)
			local r = math.sqrt(x * x + z * z)
			return if y > 0 or r > 4.4 then 0.55 + 0.3 * math.sin(math.atan2(z, x) * 9) - y else -1
		end, 0xFFDDF1)
		local fill = open(Shape, { { 0, 2.95 }, { 2.6, 2.35 }, { 4.1, 1.05 }, { 4.75, -0.35 } }, PINK, 18, 0)
		local solid = Shape.new()
		for i, turn in { 0, 180 } do
			solid:Add(
				Bits.on(
					bell,
					Bits.face(
						Shape,
						3.5,
						{ mood = if i == 1 then "smile" else "laugh", lash = true, iris = 0x8A3BE0 }
					),
					0,
					1.2,
					Shape.new(),
					0.09
				):Turn(0, turn, 0)
			)
		end
		-- A star on top.
		solid:Add(glaze(make, Bits.badge(Shape, "star", 1.5, LEMON, 0.35)), 0, 3.75, 0)
		shine(Shape, bell, solid, -2.6, 2.3, 1.1, 38)
		-- Fat curly arms in the middle.
		local arms = Shape.new()
		Bits.around(3, function(a, i)
			local c, s = math.cos(a), math.sin(a)
			arms:Add(Shape.tube({
				{ c * 1.35, 0.2, s * 1.35 },
				{ c * 1.5, -0.9, s * 1.5 },
				{ c * 1.35, -1.8, s * 1.35 },
				{ c * 1.75, -2.35, s * 1.75 },
				{ c * 2.2, -1.95, s * 2.2 },
			}, function(t)
				return 0.46 - 0.2 * t
			end, {
				sides = 6,
				smooth = 1,
				cap = "point",
				colour = if i % 2 == 0 then 0xFFB3E0 else 0xFF7FBE,
				soft = 180,
			}))
		end, 0.3)
		solid:Add(glaze(make, arms))
		-- The little ones shine by themselves.
		local little = Shape.new()
		local function shade(one, foot)
			return glaze(make, one, foot):Paint(function(_, _, _, _, ny, _, tone)
				return Shape.Colour.dark(tone, 0.04 + 0.16 * math.clamp(0.3 - ny, 0, 1))
			end)
		end
		local moods = { "laugh", "wow", "tongue", "sleep" }
		for i, colour in { TEAL, LIME, LEMON, GRAPE } do
			local a = (i - 0.5) * math.pi / 2
			local x, z = math.cos(a) * 3.9, math.sin(a) * 3.9
			local small = open(
				Shape,
				{ { 1.1, -0.2 }, { 1.42, -0.05 }, { 1.4, 0.45 }, { 1.05, 1.1 }, { 0.5, 1.45 }, { 0, 1.5 } },
				colour,
				14,
				0,
				{
					wave = function(b, t)
						return 1 + 0.06 * t * math.sin(b * 6)
					end,
				}
			):Soft(180)
			local own = Shape.new()
			-- The last one is a little dizzy.
			Bits.on(
				small,
				Bits.face(Shape, 1.5, { mood = moods[i], look = if i == 4 then { 0, -0.8 } else nil }),
				0,
				0.5,
				own,
				0.06
			)
			shine(Shape, small, own, -0.6, 1.15, 0.4, 30)
			-- Three fat arms, each with a round curl at its end: a jellyfish, no insect.
			Bits.around(3, function(b, k)
				local c, s = math.cos(b), math.sin(b)
				local low = -1.15 - 0.12 * (k % 2)
				small:Add(Shape.tube({
					{ c * 0.62, 0.1, s * 0.62 },
					{ c * 0.7, low * 0.5, s * 0.7 },
					{ c * 0.82, low * 0.92, s * 0.82 },
					{ c * 1.12, low - 0.1, s * 1.12 },
					{ c * 1.48, low + 0.02, s * 1.48 },
					{ c * 1.58, low + 0.38, s * 1.58 },
				}, function(t)
					return 0.5 - 0.2 * t
				end, { sides = 6, smooth = 0, cap = "flat", colour = colour, soft = 180 }))
				small:Add(Shape.ball(0.62, 1):Soft(180):Paint(colour), c * 1.57, low + 0.36, s * 1.57)
			end, math.pi / 6)
			solid:Add(own:Turn(0, 90 - math.deg(a), 0), x, -5.6, z)
			little:Add(shade(small, 0xFFFBE8):Turn(0, 90 - math.deg(a), 0), x, -5.6, z)
			local rope = Shape.tube(
				{ { x, -4.2, z }, { x, -2, z }, { x, 0, z } },
				0.15,
				{ sides = 4, smooth = 2, colour = WHITE }
			)
			rope:Split(function(_, y)
				return math.sin(y * 6)
			end, colour)
			solid:Add(rope:Calm(0.4):Minor())
		end
		return jelly(make, bell, solid, { fill = fill, lit = little, clear = 0.42, glow = 0xFFC4E4 })
	end),

	-- Four gummy bears who sing in four parts.
	["jelly/decor_bear1"] = bear(0xFF3B5C, 0xFFB3C0, function(make, body, on)
		-- The tenor: eyes closed, bow tie, all heart.
		local Shape = make.Shape
		Bits.on(body, Bits.face(Shape, 1.75, { mood = "laugh", cheeks = false }), 0, 3.35, on, 0.06)
		cheeks(Shape, body, on, 0.86, 3.02, 0.36, 0xFFB3C0)
		on:Add(glaze(make, Bits.bow(Shape, 1.3, LEMON)), 0, 2.42, 1.12)
	end),
	["jelly/decor_bear2"] = bear(LEMON, 0xFFFBE0, function(make, body, on)
		-- The soprano, on her highest note.
		local Shape = make.Shape
		Bits.on(
			body,
			Bits.face(
				Shape,
				1.75,
				{ mood = "wow", look = { 0, 0.8 }, lash = true, iris = 0x8A5BFF, cheeks = false }
			),
			0,
			3.28,
			on,
			0.06
		)
		cheeks(Shape, body, on, 0.88, 2.98, 0.36, 0xFF9F5A)
		on:Add(Bits.flower(Shape, 1.1, PINK, WHITE):Turn(50, 0, -20), 0.75, 4.1, 0.6)
	end),
	["jelly/decor_bear3"] = bear(0x5BE04A, 0xE4FFD6, function(make, body, on)
		-- The bass has a moustache and takes it all very seriously.
		local Shape = make.Shape
		Bits.on(
			body,
			Bits.face(Shape, 1.55, { mood = "grump", iris = 0xB5703F, cheeks = false }),
			0,
			3.4,
			on,
			0.06
		)
		local beard = Shape.new()
		for _, side in { -1, 1 } do
			beard:Add(Shape.tube({
				{ side * 0.05, 0, 0 },
				{ side * 0.4, 0.03, 0.02 },
				{ side * 0.72, -0.12, -0.04 },
				{ side * 0.9, 0.1, -0.12 },
			}, function(t)
				return 0.17 - 0.12 * t
			end, { sides = 5, smooth = 1, cap = "round", colour = CREAM }))
		end
		Bits.on(body, glaze(make, beard), 0, 3.02, on, 0.12, true)
	end),
	["jelly/decor_bear4"] = bear(0x4D9BFF, 0xD6EAFF, function(make, body, on)
		-- The small one looks at the others, for he has lost his place.
		local Shape = make.Shape
		Bits.on(
			body,
			Bits.face(Shape, 1.75, { mood = "tongue", look = { -1, 0.2 }, cheeks = false }),
			0,
			3.35,
			on,
			0.06
		)
		cheeks(Shape, body, on, 0.88, 3, 0.36, 0xFF9FD0)
		local plaster = Shape.slab(Shape.Outline.rect(0.8, 0.28), 0.06, { colour = 0xFFD9B0 }):Turn(0, 0, 38)
		Bits.on(body, plaster:Minor(), 0.55, 4.02, on, 0.02)
	end),

	-- A glass of soda that gets the hiccups and goes up like a geyser.
	["jelly/decor_soda"] = star(function(make)
		local Shape = make.Shape
		local soda = open(
			Shape,
			{ { 2.05, 0.4 }, { 2.35, 0.85 }, { 2.55, 2.8 }, { 2.78, 5.2 }, { 0, 5.2 } },
			PINK,
			28,
			0
		)
		local fill = Shape.lathe(
			{ { 0, 5.1 }, { 2.62, 5.1 }, { 2.4, 2.8 }, { 2.2, 0.9 }, { 1.9, 0.5 }, { 0, 0.5 } },
			{ sides = 16, colour = PINK }
		)
		for _, one in { soda, fill } do
			one:Paint(function(_, y)
				return Shape.Colour.mix(0xFF4FA0, 0xFFA02E, math.clamp((y - 0.8) / 4, 0, 1))
			end)
		end
		local solid = Shape.new()
		-- A biscuit to stand on.
		local biscuit = open(
			Shape,
			{ { 3.15, 0 }, { 3.35, 0.2 }, { 3.2, 0.42 }, { 0, 0.44 } },
			BISCUIT,
			34,
			0,
			{
				wave = function(a)
					return 1 + 0.022 * math.sin(a * 17)
				end,
			}
		)
		Bits.around(9, function(a, i)
			biscuit:Add(
				Shape.ball(Vector3.new(0.4, 0.26, 0.4), 1):Soft(180):Paint(0x8A4A2A),
				math.cos(a) * 2.82,
				0.42,
				math.sin(a) * (2.7 + 0.1 * (i % 2))
			)
		end)
		solid:Add(glaze(make, biscuit))
		-- The rim of the glass, foam, and ice that would like to get out.
		solid:Add(
			glaze(
				make,
				Shape.tube(
					Bits.ring(28, 2.9, true, 6.15),
					0.13,
					{ closed = true, smooth = 0, sides = 4, colour = WHITE }
				)
			)
		)
		local foam = Shape.new()
		for i, at in
			{ { -1.5, 1.4, 1.1 }, { -0.5, 2, 0.8 }, { 1.9, -0.6, 1 }, { 0.5, -1.7, 1.2 }, { -1.9, -0.6, 1 } }
		do
			foam:Add(
				Shape.ball(at[3], 2):Soft(180):Paint(if i % 2 == 0 then WHITE else 0xFFE3F0),
				at[1],
				5.2,
				at[2]
			)
		end
		solid:Add(glaze(make, foam))
		local ice = Shape.box(Vector3.new(1.6, 1.6, 1.5), { round = 0.28, steps = 1, colour = 0xD6F4FF })
			:Soft(100)
		local cold = Bits.on(
			ice,
			Bits.face(Shape, 1.2, { mood = "sleep", cheeks = 0xFF9FD0 }),
			0,
			0.1,
			glaze(make, ice:Clone(), 0xA9DCFF),
			0.05
		)
		solid:Add(cold:Turn(-10, 18, 10), 0.75, 5.6, 1)
		solid:Add(glaze(make, ice:Clone(), 0xA9DCFF):Turn(20, 40, 30):Scale(0.8), -0.5, 5.3, -0.9)
		-- Strawberries and bubbles in it.
		for _, at in { { -1.75, 1.45, 14 }, { 1.7, 1.25, -30 } } do
			local berry = Bits.pot(
				Shape,
				{ { 0, -0.5 }, { 0.36, -0.2 }, { 0.46, 0.18 }, { 0.3, 0.42 }, { 0, 0.42 } },
				0xFF2040,
				12,
				{ smooth = 1 }
			):Soft(180)
			berry:Add(Bits.tuft(Shape, 0.34, LIME, 4, 2), 0, 0.4, 0)
			within(soda, solid, glaze(make, berry):Turn(0, 0, at[3]), at[1], at[2], 0.12)
		end
		for _, at in
			{
				{ -1.1, 4.4, 0.34 },
				{ 1.9, 4.3, 0.44 },
				{ 1.2, 1.9, 0.28 },
				{ -2, 2.6, 0.26 },
				{ 0.3, 1.1, 0.3 },
				{ 2, 2.6, 0.22 },
			}
		do
			within(
				soda,
				solid,
				Shape.ball(at[3], 2):Soft(180):Paint(WHITE):Calm(0.9):Minor(),
				at[1],
				at[2],
				0.35
			)
		end
		-- Half a lemon on the rim: both sides cut.
		local lemon = Shape.lathe(
			{ { 0, 0.17 }, { 1.36, 0.17 }, { 1.5, 0.06 }, { 1.5, -0.06 }, { 1.36, -0.17 }, { 0, -0.17 } },
			{ sides = 26, colour = LEMON }
		)
		glaze(make, lemon:Turn(90, 0, 0))
		for _, face in { 0, 180 } do
			local cut = Shape.new():Add(Bits.disc(Shape, 2.5, 2.5, 0xFFFBE0, 24))
			for k = 0, 7 do
				local wedge = Shape.new()
				local tip = wedge:Vertex(0.1, 0, 0.03)
				local rim = {}
				for step = 0, 4 do
					local a = math.rad(-18 + 9 * step)
					rim[step + 1] = wedge:Vertex(math.cos(a) * 1.1, math.sin(a) * 1.1, 0.03)
				end
				for step = 1, 4 do
					wedge:Triangle(
						tip,
						rim[step],
						rim[step + 1],
						if k % 2 == 0 then 0xFFE04A else 0xFFD52E,
						-1,
						0
					)
				end
				cut:Add(wedge:Calm(0.95):Turn(0, 0, k * 45 + 10))
			end
			lemon:Add(cut:Move(0, 0, 0.19):Turn(0, face, 0))
		end
		solid:Add(lemon:Minor():Turn(0, 14, 0), 2.75, 6.35, 0.65)
		local straw = Shape.tube({
			{ -0.4, 4.6, -0.4 },
			{ -0.85, 6.4, -0.52 },
			{ -1.15, 8.6, -0.6 },
			{ -1.5, 9.35, -0.58 },
			{ -2.2, 9.65, -0.5 },
			{ -3, 9.8, -0.4 },
		}, 0.33, { sides = 8, smooth = 4, cap = "flat", colour = WHITE })
		straw:Split(function(x, y)
			return math.sin(y * 3.4 - x * 2.6)
		end, PINK)
		solid:Add(glaze(make, straw))
		-- A paper umbrella.
		local shade = open(Shape, { { 1.35, 0 }, { 0.7, 0.42 }, { 0, 0.72 } }, TEAL, 16, 0, {
			wave = function(a)
				return 1 + 0.05 * math.cos(a * 8)
			end,
		}):Soft(20)
		shade:Split(function(x, _, z)
			return math.sin(math.atan2(z, x) * 4)
		end, LEMON)
		shade:Add(Shape.tube({ { 0, -2.4, 0 }, { 0, 0.9, 0 } }, 0.07, { sides = 5, colour = BISCUIT }))
		solid:Add(glaze(make, shade):Turn(14, 0, -24), 0.75, 7.2, -0.5)
		-- She feels the next one coming.
		Bits.on(
			soda,
			Bits.face(Shape, 2.9, { mood = "wow", look = { 0, 0.9 }, iris = 0x8A3BE0, cheeks = 0xFF6F90 }),
			0,
			3.15,
			solid,
			0.08
		)
		shine(Shape, soda, solid, -2.05, 4.2, 0.7, 80)
		local pieces = jelly(make, soda, solid, { fill = fill, hollow = true, glow = 0xFFA0D0, clear = 0.6 })
		local glass = open(Shape, { { 2.78, 5.2 }, { 2.95, 6.15 } }, 0xE6FBFF, 28, 0)
		table.insert(
			pieces,
			make.Craft.piece(glass:Minor(), "SmoothPlastic", { transparency = 0.6, reflectance = 0.1 })
		)
		return pieces
	end),

	-- Lollipops that ring, the small ones high. They grow on a gummy worm, who listens.
	["jelly/decor_xylo"] = star(function(make)
		local Shape = make.Shape
		local Colour = Shape.Colour
		local line = {}
		for i = 0, 12 do
			line[i + 1] = { -6 + i / 12 * 11.4, 0.62 + 0.08 * math.sin(i * 1.7), 0.22 * math.sin(i) }
		end
		local worm = Shape.tube(line, function(t)
			return (0.45 + 0.27 * math.min(1, t * 5)) * (1 + 0.1 * math.cos(t * 24 * math.pi))
		end, { sides = 10, smooth = 4, cap = "round", colour = TEAL })
		worm:Paint(function(x)
			return if x < 0
				then Colour.mix(0x9CE03A, 0x18B8B0, math.clamp((x + 5.5) / 5.5, 0, 1))
				else Colour.mix(0x18B8B0, 0x3A86E8, math.clamp(x / 5, 0, 1))
		end)
		local head = Shape.puff(
			{ { 5.5, 1.35, 0.35, 1.22 }, { 5.3, 0.9, 0.1, 0.9 } },
			{ detail = 5, blend = 0.3, colour = 0x3F90F0 }
		)
		worm:Add(head)
		worm:Flat(0.05)
		local solid = Shape.new()
		-- Drops of icing hold the sticks.
		for i, x in { -5, -2.8, -0.75, 1.1, 2.8, 4.4 } do
			solid:Add(
				glaze(
					make,
					open(
						Shape,
						{ { 0.72, -0.1 }, { 0.62, 0.2 }, { 0.32, 0.36 }, { 0.17, 0.5 } },
						if i % 2 == 0 then WHITE else 0xFFC9E2,
						15,
						0,
						{
							wave = function(a)
								return 1 + 0.13 * math.sin(a * 5 + i)
							end,
						}
					):Soft(180)
				):Scale(1.15 - 0.07 * i),
				x,
				1.08,
				0
			)
		end
		Bits.on(
			head,
			Bits.face(Shape, 1.8, { mood = "cat", look = { -1, 0.9 }, iris = 0x8A5BFF, cheeks = false }),
			5.5,
			1.5,
			solid,
			0.06
		)
		for _, side in { -1, 1 } do
			Bits.on(head, Bits.disc(Shape, 0.4, 0.27, Bits.CHEEK, 12), 5.5 + side * 0.86, 1.1, solid, 0.05)
			local feeler = Shape.tube(
				{ { side * 0.3, 0, 0 }, { side * 0.45, 0.5, 0 }, { side * 0.75, 0.75, 0.1 } },
				0.09,
				{ sides = 5, smooth = 1, colour = 0x3F90F0 }
			)
			feeler:Add(Shape.ball(0.42, 2):Soft(180):Paint(PINK), side * 0.78, 0.8, 0.1)
			solid:Add(glaze(make, feeler), 5.5, 2.45, 0.3)
		end
		-- Sugar on its rings.
		sugar(Shape, worm, solid, 20, 0.19, 4, function(x, y, _, _, ny)
			return x < 4.2 and y > 0.4 and ny > -0.1
		end)
		for _, x in { -4.2, -1.8, 0.2, 2.1 } do
			shine(Shape, worm, solid, x, 1, 0.36, 6)
		end
		return jelly(make, worm, solid, { own = true, glow = 0xA8F0A0 })
	end),
	["jelly/decor_lolly"] = function(make)
		-- Its stick's foot at the origin. White: the row of the piece brings the colour.
		local Shape = make.Shape
		local pop = Shape.lathe({
			{ 0, 0.42 },
			{ 0.6, 0.4 },
			{ 1.08, 0.29 },
			{ 1.36, 0.1 },
			{ 1.36, -0.1 },
			{ 1.08, -0.29 },
			{ 0.6, -0.4 },
			{ 0, -0.42 },
		}, { sides = 26, smooth = 1, colour = 0xFFFFFF, soft = 180 })
			:Turn(90, 0, 0)
			:Move(0, 4.4, 0)
		local solid = Shape.tube({ { 0, 0, 0 }, { 0, 3.2, 0 } }, 0.17, { sides = 7, colour = CREAM })
		solid:Add(Bits.bow(Shape, 1.25, 0xE9D3DC), 0, 2.85, 0.16)
		glaze(make, solid)
		for _, z in { 0, 180 } do
			-- A ribbon of syrup wound up in it.
			local on, ribbon = Shape.new(), Shape.new()
			local rows = {}
			for i = 0, 26 do
				local t = i / 26
				local a, r = t * 2.2 * 2 * math.pi, 0.12 + 0.93 * t
				local wide = 0.13 * math.min(1, t * 6 + 0.1, (1 - t) * 6 + 0.1)
				local row = {}
				for k, side in { -1, 1 } do
					local far = r + side * wide
					local deep = 0.42 - 0.1 * far ^ 2.4 + 0.055
					row[k] = ribbon:Vertex(math.cos(a) * far, math.sin(a) * far, deep)
				end
				if rows[1] then
					ribbon:Quad(rows[1], rows[2], row[2], row[1], 0xB98C9C, -1, 0)
				end
				rows = row
			end
			on:Add(ribbon:Calm(0.8):Minor(), 0, 4.4, 0)
			solid:Add(on:Turn(0, z, 0))
		end
		return jelly(make, pop, solid, { own = true, glow = 0xFFFFFF })
	end,

	-- Somebody left a bucket of slime on a gumdrop. It runs around once and out; the gumdrop is ticklish.
	["jelly/decor_slime"] = star(function(make)
		local Shape = make.Shape
		local line = {
			{ 0, 9.1 },
			{ 0.95, 8.95 },
			{ 2, 8.3 },
			{ 2.75, 7.1 },
			{ 3.2, 5.1 },
			{ 3.5, 2.6 },
			{ 3.5, 1 },
			{ 3.2, 0.25 },
			{ 2.7, 0 },
		}
		local drop = open(Shape, line, 0x3FA8FF, 26, 0)
		local fill = open(
			Shape,
			{ { 0, 8.85 }, { 1.7, 8.1 }, { 2.9, 5.1 }, { 3.2, 2.6 }, { 2.9, 0.3 } },
			0x3FA0FF,
			24,
			0
		)
		local solid = Shape.new()
		local function way(v)
			local a = 0.95 + v * 1.72 * math.pi
			return math.sin(a), 7.6 * (1 - v) ^ 1.15 + 0.45, math.cos(a)
		end
		-- The gutter: wide, soft, its outer edge rolled up. It starts at the ladder and ends in a puddle.
		local gutter = Shape.sheet(3, 20, {
			cells = { 5, 27 },
			thick = 0.45,
			colour = 0xFF6FC4,
			at = function(u, v)
				local x, y, z = way(v)
				local ends = math.clamp(math.min(1, v / 0.22, (1 - v) / 0.07), 0, 1)
				-- Its inner edge touches the gumdrop all the way.
				local near = 3.25 - 0.42 * math.max(0, y - 3) ^ 0.75
				local out = near + u * (4 + 1.45 * math.sqrt(ends) - near)
				local lip = 1.15 * math.max(0, 2 * u - 1) ^ 2 * (0.35 + 0.65 * ends) + 0.2 * (1 - u)
				return x * out, y + lip, z * out
			end,
		}):Soft(180)
		-- It hangs over the edge in fat drops.
		for i, v in { 0.36, 0.47, 0.58 } do
			local x, y, z = way(v)
			local long = 0.8 + 0.5 * (i * 0.618 % 1)
			gutter:Add(
				open(Shape, {
					{ 0.62, 0.5 },
					{ 0.46, 0 },
					{ 0.36, -long * 0.45 },
					{ 0.36, -long * 0.75 },
					{ 0.22, -long * 0.98 },
					{ 0, -long * 1.06 },
				}, 0xFF6FC4, 8, 0):Soft(180),
				x * 5.2,
				y + 0.2,
				z * 5.2
			)
		end
		solid:Add(glaze(make, gutter:Paint(0xFF85CE), 0xFFB8E8))
		local ex, _, ez = way(1)
		solid:Add(glaze(make, puddle(Shape, 1.9, 0xFF8FD2, 2)), ex * 4.1, 0, ez * 4.1 + 0.6)
		-- The bucket lies on its side up there, a tide of slime under it.
		local cap = coat(Shape, line, 0xFF6FC4, {
			sides = 40,
			thick = 0.22,
			fall = drips(1.9, {
				{ 38, 1.7, 26 },
				{ 82, 0.5, 12 },
				{ 112, 1.2, 12 },
				{ 150, 0.5, 12 },
				{ 190, 1.1, 13 },
				{ 250, 0.6, 13 },
				{ 300, 1, 13 },
			}),
		})
		shine(Shape, cap, solid, -0.95, 8.2, 0.75, 40)
		solid:Add(glaze(make, cap, 0xFFB8E8))
		local bucket = open(Shape, {
			{ 0.78, 0 },
			{ 1.1, 1.75 },
			{ 1.2, 1.8 },
			{ 1.2, 1.95 },
			{ 1.02, 1.95 },
			{ 0.8, 0.6 },
			{ 0, 0.6 },
		}, LEMON, 20, 0)
		bucket:Add(open(Shape, { { 0.78, 0 }, { 0, 0 } }, LEMON, 20, 0):Flip())
		bucket:Split(function(_, y)
			return 0.2 - math.abs(y - 1.05)
		end, WHITE)
		bucket:Add(open(Shape, { { 0.98, 1.6 }, { 0.5, 1.75 }, { 0, 1.8 } }, 0xFF6FC4, 14, 0):Soft(180))
		local handle = {}
		for i = 0, 8 do
			local a = i / 8 * math.pi
			handle[i + 1] = { math.cos(a) * 1.2, 1.85 + math.sin(a) * 0.35, math.sin(a) * 1.15 }
		end
		bucket:Add(Shape.tube(handle, 0.08, { sides = 5, smooth = 1, colour = CREAM }))
		solid:Add(glaze(make, bucket:Turn(72, 54, 0)), -0.55, 9.6, -0.35)
		-- Sugar where it is not wet.
		sugar(Shape, drop, solid, 32, 0.28, 3, function(x, y, _, _, _, nz)
			return y > 0.8 and y < 7 and not (nz > 0.5 and math.abs(x) < 2.3 and y > 2.6 and y < 6.4)
		end)
		Bits.on(drop, Bits.face(Shape, 3.3, { mood = "laugh", cheeks = 0xFF9FD0 }), 0, 4.9, solid, 0.08)
		-- Rungs of rock lead up behind.
		for _, side in { -1, 1 } do
			local rail = Shape.tube({
				{ 0.5 + side * 0.95, 0, -5 },
				{ 0.5 + side * 0.95, 4, -4.1 },
				{ 0.5 + side * 0.95, 8.2, -2.7 },
			}, 0.2, { sides = 5, smooth = 4, cap = "round", colour = WHITE })
			rail:Split(function(_, y)
				return math.sin(y * 4)
			end, PINK)
			solid:Add(glaze(make, rail))
		end
		for i = 0, 6 do
			solid:Add(glaze(
				make,
				Shape.tube({
					{ -0.45, 0.8 + i * 1.08, -4.83 + i * 0.27 },
					{ 1.45, 0.8 + i * 1.08, -4.83 + i * 0.27 },
				}, 0.17, { sides = 5, open = true, colour = CREAM })
			))
		end
		return jelly(make, drop, solid, { fill = fill, clear = 0.36, glow = 0x9DF5FF })
	end),

	-- A whole sea under a dome, on a doughnut.
	["jelly/decor_aqua"] = star(function(make)
		local Shape = make.Shape
		local line = { { 3.5, 1.42 }, { 4, 1.4 }, { 4.38, 1.12 }, { 4.5, 0.7 }, { 4.3, 0.2 }, { 3.9, 0 } }
		local ring = open(Shape, line, BISCUIT, 34, 0):Soft(180)
		local solid = glaze(make, ring)
		local icing = coat(
			Shape,
			{ { 3.4, 1.4 }, { 4, 1.4 }, { 4.38, 1.12 }, { 4.5, 0.7 }, { 4.3, 0.2 } },
			PINK,
			{
				sides = 40,
				thick = 0.13,
				fall = function(a)
					return 1.12 + 0.24 * math.sin(a * 7 + 1) + 0.1 * math.sin(a * 12)
				end,
			}
		)
		-- Hundreds and thousands.
		for i, at in
			icing:Spots(20, 6, {
				where = function(x, y, z, _, ny)
					return ny > 0.15
						and y > 0.9
						and math.sqrt(x * x + z * z) > 3.95
						and not (z > 3.4 and math.abs(x) < 2.1)
				end,
			})
		do
			solid:Add(
				Shape.box(
					Vector3.new(0.42, 0.13, 0.13),
					{ colour = ({ WHITE, LEMON, TEAL, LIME, SKY })[i % 5 + 1] }
				)
					:Turn(0, i * 67, 0)
					:Turn(at[6] * 60, 0, -at[4] * 60)
					:Calm(0.6)
					:Minor(),
				at[1] + at[4] * 0.04,
				at[2] + at[5] * 0.04,
				at[3] + at[6] * 0.04
			)
		end
		solid:Add(glaze(make, icing))
		Bits.on(
			ring,
			Bits.face(Shape, 2.2, { mood = "cat", look = { 0, 1 }, iris = 0x18A8A0 }),
			0,
			0.78,
			solid,
			0.2,
			true
		)
		local sea = Shape.new() -- it has its own light, like every tank
		-- Sand with a dune, a shell, a star.
		local floor = open(Shape, { { 3.75, 1.35 }, { 2.4, 1.72 }, { 0, 1.95 } }, 0xF2C878, 22, 0, {
			wave = function(a)
				return 1 + 0.03 * math.sin(a * 5)
			end,
		}):Soft(180)
		sea:Add(glaze(make, floor))
		sea:Add(
			glaze(make, Bits.badge(Shape, "star", 0.95, 0xFF7F4A, 0.2)):Turn(-62, 0, 20),
			0.75,
			1.95,
			2.55
		)
		-- Corals and weed.
		for i, at in { { 2.2, 0.7, 0xFF6F7F }, { -2.3, 0.9, 0xFF8AC4 }, { 1.4, -2, 0xFFB04D } } do
			for k = -1, 1 do
				sea:Add(
					glaze(
						make,
						Shape.tube({
							{ 0, 0, 0 },
							{ k * 0.32, 0.75, 0 },
							{ k * 0.62 + 0.1, 1.35 + 0.35 * (1 - k * k), 0.15 },
						}, function(t)
							return 0.24 - 0.06 * t
						end, { sides = 5, smooth = 1, cap = "round", colour = at[3] }),
						WHITE
					),
					at[1],
					1.6,
					at[2]
				)
			end
			for k = 0, 1 do
				local weed = Shape.tube(
					{ { 0, 0, 0 }, { 0.25, 0.9, 0 }, { -0.2, 1.8, 0 }, { 0.15, 2.7 + 0.4 * k, 0 } },
					function(t)
						return 0.24 - 0.2 * t
					end,
					{ sides = 4, smooth = 2, flat = 0.35, colour = if k == 0 then LEAF else 0x2FA58A }
				)
				sea:Add(
					glaze(make, weed),
					at[1] * 0.75 + 0.5 * k,
					1.6,
					at[2] - 0.9 - 0.3 * k + (if i == 3 then 0.6 else 0)
				)
			end
		end
		-- A castle with a gate, windows and a flag.
		local castle = Shape.box(Vector3.new(1.7, 1.5, 1.1), { round = 0.1, steps = 1, colour = 0xFFE27A })
			:Move(0, 0.7, 0)
		for _, side in { -1, 1 } do
			castle:Add(
				open(
					Shape,
					{ { 0.5, 0 }, { 0.46, 1.8 }, { 0.6, 1.95 }, { 0.6, 2.15 }, { 0, 2.15 } },
					0xFFD24D,
					12,
					0
				),
				side * 0.95,
				0,
				0.1
			)
			castle:Add(
				open(
					Shape,
					{ { 0.68, 2.1 }, { 0.3, 2.65 }, { 0, 3.05 } },
					if side < 0 then PINK else 0x8A5BFF,
					12,
					0
				),
				side * 0.95,
				0,
				0.1
			)
			castle:Add(Bits.disc(Shape, 0.26, 0.4, 0x7A4A1E, 8), side * 0.95, 1.3, 0.6)
		end
		castle:Add(Bits.arch(Shape, 0.7, 0.95, 0.1, 0x7A4A1E), 0, 0, 0.55)
		sea:Add(glaze(make, castle), -0.1, 1.72, 0.1)
		for i, at in
			{
				{ 2.4, 3.4, 1, 0.3 },
				{ 2.5, 4.1, 0.9, 0.22 },
				{ 2.2, 4.8, 0.8, 0.36 },
				{ -2.6, 3.9, 0.6, 0.26 },
				{ -2.4, 4.6, 0.6, 0.18 },
			}
		do
			sea:Add(
				Shape.ball(at[4], 2):Soft(180):Paint(if i % 2 == 0 then WHITE else 0xD6FBFF):Calm(0.6):Minor(),
				at[1],
				at[2],
				at[3]
			)
		end
		sea:Paint(function(_, _, _, _, ny, _, tone)
			return Shape.Colour.dark(tone, 0.1 + 0.14 * math.clamp(0.4 - ny, 0, 1))
		end)
		local dome = open(Shape, {
			{ 3.72, 1.35 },
			{ 4, 2.6 },
			{ 3.85, 3.9 },
			{ 3.15, 5.3 },
			{ 1.9, 6.35 },
			{ 0.8, 6.75 },
			{ 0, 6.85 },
		}, 0x8FEBFF, 26, 0)
		local fill = open(
			Shape,
			{ { 3.68, 1.4 }, { 3.9, 2.7 }, { 3.75, 3.9 }, { 3, 5.25 }, { 1.7, 6.3 }, { 0, 6.75 } },
			0x5AD2F5,
			16,
			0
		)
		shine(Shape, dome, solid, -2.1, 5.25, 1.2, 45)
		return jelly(
			make,
			dome,
			solid,
			{ hollow = true, fill = fill, lit = sea, glow = 0x8FE6EA, clear = 0.84 }
		)
	end),
	["jelly/decor_fish"] = function(make)
		local Shape = make.Shape
		local swimmer = fish(Shape, 1.45, ORANGE, WHITE)
		local face = glaze(make, swimmer:Clone(), 0xFFD84D)
		for _, side in { -1, 1 } do
			local own = Shape.new()
			local turned = swimmer:Clone():Turn(0, -side * 62, 0)
			Bits.on(turned, Bits.eye(Shape, 0.46, { look = { 0, 0 } }), 0, 0.14, own, 0.03)
			face:Add(own:Turn(0, side * 62, 0))
		end
		-- Fat lips: it kisses the glass.
		face:Add(
			glaze(
				make,
				Shape.tube(
					Bits.ring(8, 0.13),
					0.075,
					{ closed = true, smooth = 0, sides = 5, colour = 0xFF7F96 }
				)
			),
			0,
			-0.1,
			0.72
		)
		face:Add(Shape.ball(0.9, 1):Paint(ORANGE))
		return { make.Craft.piece(face, "Neon") } -- lit like the tank it swims in
	end,

	-- Turn the nose and somebody gets a gumball, or everybody. It comes out on the tongue.
	["jelly/decor_gumball"] = star(function(make)
		local Shape = make.Shape
		local body = open(Shape, {
			{ 2.75, 0 },
			{ 2.85, 0.35 },
			{ 2.55, 0.75 },
			{ 2.25, 1.4 },
			{ 2.25, 2.8 },
			{ 2.45, 3.4 },
			{ 2.75, 3.75 },
			{ 2.5, 4 },
			{ 0, 4 },
		}, RED, 26, 0)
		local solid = Shape.new()
		-- Bands of gold, feet of liquorice.
		for _, at in { { 2.88, 0.36 }, { 2.74, 3.78 } } do
			solid:Add(
				glaze(
					make,
					Shape.tube(
						Bits.ring(26, at[1], true, at[2]),
						0.15,
						{ closed = true, smooth = 0, sides = 5, colour = LEMON }
					)
				)
			)
		end
		Bits.on(
			body,
			Bits.face(Shape, 2.6, { mood = "laugh", open = true, iris = 0x18A8A0, cheeks = 0xFFA08A }),
			0,
			2.68,
			solid,
			0.06
		)
		-- The nose is the handle.
		local nose = Shape.ball(0.62, 3):Paint(LEMON)
		nose:Add(Bits.disc(Shape, 0.2, 0.15, WHITE, 8), -0.1, 0.13, 0.27)
		solid:Add(glaze(make, nose), 0, 2.82, 2.45)
		-- The tongue: a little slide for the gum.
		local tongue = Shape.sheet(1, 1, {
			cells = { 6, 7 },
			thick = 0.3,
			colour = 0xFF8FA8,
			at = function(u, v)
				local side = 2 * u - 1
				local far = math.max(0, v - 0.7) / 0.3
				return side * 0.62 * math.sqrt(1 - 0.75 * far * far),
					1.75 - 1.5 * v ^ 1.4 + 0.16 * side * side + 0.12 * far,
					2.15 + 1.55 * v
			end,
		}):Soft(180)
		solid:Add(glaze(make, tongue))
		-- A slot for the coin.
		local slot = Shape.slab(Shape.Outline.circle(0.4, 14), 0.1, { colour = LEMON })
		slot:Add(Shape.slab(Shape.Outline.rect(0.13, 0.46), 0.04, { colour = Bits.INK }), 0, 0, 0.06)
		Bits.on(body, glaze(make, slot), -1.35, 1.25, solid, 0.04, true)
		-- What is in it. Each ball stands in the light of the glass.
		local list = { TEAL, LEMON, PINK, LIME, GRAPE, ORANGE, SKY }
		local count = 0
		local lit = Shape.new()
		local function heap(many, r, y, from)
			Bits.around(many, function(a)
				count += 1
				local x, z = math.cos(a) * r, math.sin(a) * r
				local ball = Shape.ball(1.42, 2):Soft(180):Paint(list[count * 3 % 7 + 1])
				ball:Paint(function(_, _, _, _, ny, nz, tone)
					return Shape.Colour.mix(
						Shape.Colour.dark(tone, 0.32),
						Shape.Colour.light(tone, 0.08),
						0.5 + 0.4 * ny + 0.1 * nz
					)
				end)
				lit:Add(ball:Minor(), x, y, z)
				if z > 0.3 then
					solid:Add(
						Bits.disc(Shape, 0.3, 0.2, WHITE, 8):Turn(-32, -16, 20),
						x - 0.2,
						y + 0.38,
						z + 0.52
					)
				end
			end, from)
		end
		heap(8, 2.05, 4.75, 0.1)
		heap(8, 2.05, 5.85, 0.42)
		heap(4, 1.35, 6.85, 0.1)
		heap(1, 0, 7.4, 0)
		-- One of them has seen you.
		local eyes = Shape.new()
		for _, side in { -1, 1 } do
			eyes:Add(Bits.eye(Shape, 0.4, { look = { 0, -0.6 }, lid = false }), side * 0.22, 0, 0)
		end
		solid:Add(eyes:Turn(-6, 0, 0), -0.13, 6.98, 2.06)
		-- The lid is a cap of strawberry with a knob.
		local lid = open(
			Shape,
			{ { 1.55, 8.75 }, { 1.7, 8.95 }, { 1.5, 9.25 }, { 0.8, 9.6 }, { 0, 9.7 } },
			RED,
			24,
			0
		):Soft(180)
		lid:Add(Shape.ball(0.85, 2):Soft(180):Paint(LEMON), 0, 9.95, 0)
		solid:Add(glaze(make, lid))
		local globe = Shape.ball(Vector3.new(6, 5.7, 6), 4):Paint(0xD8FBFF):Move(0, 6.35, 0)
		globe:Soft(180)
		shine(Shape, globe, solid, -1.75, 7.7, 1.1, 42)
		local pieces = jelly(make, body, solid, { own = true, glow = 0xFF6A3A })
		table.insert(pieces, make.Craft.piece(lit, "Neon"))
		globe:Calm(0.5):Minor()
		table.insert(
			pieces,
			make.Craft.piece(globe, "SmoothPlastic", { transparency = 0.74, reflectance = 0.12 })
		)
		return pieces
	end),
	["jelly/decor_gum"] = function(make)
		local Shape = make.Shape
		local gum = Shape.ball(1.5, 3):Paint(0xFFFFFF)
		local solid = shine(Shape, gum, Shape.new(), -0.24, 0.4, 0.4, 32)
		return jelly(make, gum, solid, { own = true, glow = 0xFFFFFF })
	end,

	-- Whoever walks through comes out wobbling. A rainbow that stands on its own two feet, in new shoes.
	["jelly/decor_arch"] = star(function(make)
		local Shape = make.Shape
		local arch, solid, fill, lit = Shape.new(), Shape.new(), Shape.new(), Shape.new()
		for i, colour in { PINK, 0xFFE04A, TEAL } do
			local r = 5.4 - (i - 1) * 1.05
			local points = {}
			for k = 0, 20 do
				local a = k / 20 * math.pi
				local up = if i == 1 then 0.42 * math.exp(-((k / 20 - 0.5) / 0.13) ^ 2) else 0
				points[k + 1] = { math.cos(a) * r, math.sin(a) * (r + 1.5) + 0.4 + up, 0 }
			end
			arch:Add(Shape.tube(points, function(t)
				return if i == 1 then 0.6 + 0.62 * math.exp(-((t - 0.5) / 0.13) ^ 2) else 0.55
			end, { sides = 8, smooth = 1, open = true, colour = colour, up = Vector3.new(0, 0, 1) }))
			fill:Add(Shape.tube(points, function(t)
				return if i == 1 then 0.46 + 0.6 * math.exp(-((t - 0.5) / 0.13) ^ 2) else 0.42
			end, { sides = 5, smooth = 1, open = true, colour = colour, up = Vector3.new(0, 0, 1) }))
		end
		-- Sour sugar on its back.
		sugar(Shape, arch, solid, 30, 0.22, 5, function(x, y, _, _, ny)
			return ny > 0.1 and y > 1.4 and math.abs(x) > 1.9
		end)
		-- Shoes with laces.
		for _, side in { -1, 1 } do
			local shoe = Shape.ball(Vector3.new(3.4, 1.7, 2.9), 3, 2.5)
				:Paint(if side < 0 then 0xFF5A5F else 0x4DB8FF)
				:Move(0, 0.75, 0.35)
			shoe:Flat(0.3)
			local sole =
				open(Shape, { { 1, 0 }, { 1.06, 0.12 }, { 1.02, 0.4 }, { 0.9, 0.44 } }, 0xC4C2DA, 22, 0)
					:Scale(1.68, 1, 1.45)
					:Move(0, 0, 0.35)
			local lace = Shape.new()
			Bits.on(shoe, Bits.badge(Shape, "star", 0.8, LEMON, 0.1), 0, 0.92, lace, 0.03)
			shoe:Add(sole)
			shoe:Add(lace)
			lit:Add(tame(glaze(make, shoe)), side * 4.35, 0, 0)
		end
		Bits.on(
			arch,
			Bits.face(Shape, 2.35, { mood = "smile", iris = 0x8A5BFF, lash = true, cheeks = 0xFF2E7A }),
			0,
			7.42,
			solid,
			0.09
		)
		shine(Shape, arch, solid, -3.6, 6.2, 0.8, 52)
		shine(Shape, arch, solid, -2.6, 5.75, 0.55, 48)
		return jelly(make, arch, solid, { fill = fill, lit = lit, clear = 0.4, glow = 0xFFF0C0 })
	end),

	-- An octopus who hugs.
	["jelly/decor_octo"] = star(function(make)
		local Shape = make.Shape
		local coral = 0xFF6B4A
		local head = Shape.puff(
			{ { 0, 4.7, 0, 2.6 }, { 0, 2.5, 0, 1.75 }, { 0, 1.7, 0, 1.6 } },
			{ detail = 6, blend = 0.3, centre = { 0, 3.6, 0 }, colour = coral }
		)
		local fill = Shape.puff(
			{ { 0, 4.7, 0, 2.38 }, { 0, 2.5, 0, 1.55 }, { 0, 1.7, 0, 1.4 } },
			{ detail = 4, blend = 0.3, centre = { 0, 3.6, 0 }, colour = coral }
		)
		local solid = Shape.new()
		Bits.on(
			head,
			Bits.face(
				Shape,
				3.4,
				{ mood = "smile", look = { 0, 0.3 }, iris = 0x18A8A0, lash = true, cheeks = false }
			),
			0,
			4.35,
			solid,
			0.08
		)
		cheeks(Shape, head, solid, 1.6, 3.75, 0.8, 0xFF3F70)
		-- Spots like a strawberry's.
		for _, at in
			{
				{ -1.75, 5.7, 0.5 },
				{ -1.15, 6.35, 0.36 },
				{ 1.95, 5.75, 0.44 },
				{ 2.25, 5.1, 0.3 },
				{ -2.3, 5.1, 0.3 },
			}
		do
			Bits.on(head, Bits.disc(Shape, at[3], at[3], 0xFFC0A0, 12), at[1], at[2], solid, 0.04)
		end
		-- A sailor's hat, a little too small.
		local hat = open(
			Shape,
			{ { 1.35, 0 }, { 1.62, 0.28 }, { 1.66, 0.72 }, { 1.45, 0.78 }, { 1.3, 0.5 } },
			WHITE,
			24,
			0
		):Soft(60)
		hat:Add(
			open(Shape, { { 1.3, 0.45 }, { 1.25, 1 }, { 0.8, 1.3 }, { 0, 1.38 } }, WHITE, 24, 0):Soft(180)
		)
		hat:Split(function(x, y, z)
			return if math.sqrt(x * x + z * z) > 1.5 then 0.09 - math.abs(y - 0.45) else -1
		end, SKY)
		hat:Add(Bits.badge(Shape, "heart", 0.62, RED, 0.12), 0, 0.52, 1.66)
		solid:Add(glaze(make, hat):Turn(6, 0, -14), 0.55, 6.95, 0.1)
		solid:Add(glaze(make, Bits.bow(Shape, 1.9, SKY)), 0, 2.35, 1.9)
		-- Water she brought along.
		solid:Add(glaze(make, puddle(Shape, 3.1, 0x7FE6FF, 3)))
		shine(Shape, head, solid, -0.95, 6.75, 0.7, 28)
		return jelly(make, head, solid, { fill = fill, clear = 0.4, glow = 0xFF90A8 })
	end),
	["jelly/decor_octo_arm"] = function(make)
		-- Reaches along +z from the body and curls up at the tip.
		local Shape = make.Shape
		local line = {
			{ 0, 0, 0 },
			{ 0, -0.55, 1 },
			{ 0, -0.75, 2.2 },
			{ 0, -0.7, 3.5 },
			{ 0, -0.1, 4.5 },
			{ 0, 0.8, 4.75 },
			{ 0, 1.35, 4.25 },
			{ 0, 1.1, 3.75 },
		}
		local arm = Shape.tube(line, function(t)
			return 0.88 - 0.58 * t
		end, { sides = 10, smooth = 2, cap = "round", colour = 0xFF6B4A })
		local solid = Shape.new()
		-- Suckers along the inside of the curl.
		for i, at in { { 3.95, -0.05, 38 }, { 4.28, 0.45, 80 }, { 4.12, 0.88, 140 } } do
			solid:Add(
				glaze(
					make,
					Shape.lathe(
						{ { 0, 0.02 }, { 0.6, 0.12 }, { 1, 0 } },
						{ sides = 9, open = true, colour = 0xFFD0C0 }
					)
						:Scale(0.27 - 0.04 * i, 0.5, 0.27 - 0.04 * i)
				):Turn(-at[3], 0, 0),
				0,
				at[2],
				at[1]
			)
		end
		return jelly(make, arm, solid, { own = true, glow = 0xFF8A98 })
	end,

	-- A clam with the hiccups; the pearl has seen everything.
	["jelly/decor_clam"] = star(function(make)
		local Shape = make.Shape
		local shell = open(Shape, {
			{ 1.6, 0.05 },
			{ 3, 0.45 },
			{ 4, 1.25 },
			{ 4.35, 1.85 },
			{ 4.2, 2.02 },
			{ 3.7, 1.75 },
			{ 2.4, 1.15 },
			{ 0, 0.95 },
		}, GRAPE, 45, 0, { wave = ribs })
		shell:Split(shellBand, 0xC9A6FF)
		local solid = Shape.new()
		local lit = Shape.new()
		-- Her mantle: a frill of pink, and a soft bed in it.
		local frill = open(
			Shape,
			{ { 3.7, 1.7 }, { 3.5, 2.1 }, { 3, 1.95 }, { 2.4, 1.5 }, { 0, 1.35 } },
			0xFF9FC6,
			40,
			0,
			{
				wave = function(a)
					return 1 + 0.045 * math.sin(a * 10)
				end,
			}
		):Soft(180)
		frill:Warp(function(x, y, z)
			local r = math.sqrt(x * x + z * z)
			return x, y + 0.14 * math.max(0, r - 2.6) * math.sin(math.atan2(z, x) * 10), z
		end)
		lit:Add(tame(glaze(make, frill, 0xFFB0D4)))
		lit:Add(
			tame(glaze(make, Shape.ball(Vector3.new(3.4, 1.2, 2.6), 3):Soft(180):Paint(0xF0508C))),
			0,
			1.65,
			0.7
		)
		-- Sand, a starfish that is late, bubbles.
		solid:Add(glaze(make, puddle(Shape, 3.8, 0x8FE4FF, 4)))
		local starfish = Bits.badge(Shape, "star", 1.5, ORANGE, 0.3)
		local late = Bits.on(
			starfish,
			Bits.face(Shape, 0.7, { mood = "sleep", cheeks = false }),
			0,
			0.02,
			glaze(make, starfish:Clone()),
			0.04
		)
		solid:Add(late:Turn(-58, 0, 14), 3.1, 0.42, 3.1)
		shine(Shape, shell, solid, -2.5, 1.35, 0.7, -20)
		return jelly(make, shell, solid, { lit = lit, clear = 0.16, glow = 0xFFA6E8 })
	end),
	["jelly/decor_clam_lid"] = star(function(make)
		-- Hinged at its back edge.
		local Shape = make.Shape
		local lid = open(Shape, {
			{ 0, 2.1 },
			{ 1.4, 1.98 },
			{ 2.8, 1.4 },
			{ 4, 0.4 },
			{ 4.4, -0.08 },
			{ 4.15, -0.14 },
			{ 3.6, 0.15 },
			{ 2.2, 0.85 },
			{ 0, 1.2 },
		}, GRAPE, 45, 0, { wave = ribs })
		lid:Split(shellBand, 0xC9A6FF)
		lid:Move(0, 0, 4)
		local solid = Shape.new()
		-- The roof of her mouth is pink too.
		local lit = Shape.new()
		lit:Add(
			glaze(
				make,
				open(Shape, { { 0, 1.1 }, { 2.2, 0.75 }, { 3.7, 0.02 }, { 3.9, 0.05 } }, 0xFF8FC0, 30, 0)
					:Soft(180)
					:Flip(),
				0xFFB0D4
			),
			0,
			0,
			4
		)
		for _, side in { -1, 1 } do
			local stalk = Shape.puff(
				{ { side * 1.15, 1.5, 5.75, 0.62 }, { side * 1.15, 2.1, 6.05, 0.78 } },
				{ detail = 3, blend = 0.3, colour = 0xB48CFF }
			)
			Bits.on(
				stalk,
				Bits.eye(Shape, 1.3, { look = { -side * 0.3, -0.7 }, iris = 0xFF6FB0, lash = side }),
				side * 1.15,
				2.12,
				solid,
				0.05,
				true
			)
			solid:Add(glaze(make, stalk))
		end
		solid:Add(Bits.flower(Shape, 1.3, 0xFFD0E4):Turn(20, 0, -16), 2.4, 1.75, 4.9)
		return jelly(make, lid, solid, { lit = lit, clear = 0.16, glow = 0xFFA6E8 })
	end),
	["jelly/decor_pearl"] = function(make)
		local Shape = make.Shape
		local pearl = Shape.ball(1.9, 4):Paint(0xFFF6FF)
		local Colour = Shape.Colour
		-- The colours of the sea run over it.
		pearl:Paint(function(x, y, z)
			local a = math.sin(x * 2.4 + y * 1.8 + z)
			return Colour.dark(
				Colour.mix(0xF8F0FA, if a > 0 then 0xFFC4E4 else 0xB8E0FF, 0.7 * math.abs(a)),
				0.1 - 0.06 * y
			)
		end)
		pearl:Calm(0.85)
		local face = Bits.on(
			pearl,
			Bits.face(Shape, 1.3, { mood = "wow", look = { 0, 0.8 }, iris = 0x4A5BA8 }),
			0,
			0.05,
			Shape.new(),
			0.05
		)
		shine(Shape, pearl, face, -0.42, 0.7, 0.34, 32)
		return { make.Craft.piece(pearl, "Neon"), make.Craft.piece(face, "SmoothPlastic") } -- it shines, of course
	end,
}
