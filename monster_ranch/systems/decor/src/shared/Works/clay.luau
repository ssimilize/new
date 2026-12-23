-- Decor of Clay Canyon: pressed, rolled, kneaded from two colours, with thumb prints. What each does: src/client/Acts/clay.luau.
-- Bodies go through the craft (prints, marbling); faces and small things are put on afterwards, so that no thumb goes over them.
local Bits = require(script.Parent.Parent.Bits)

local RED, OCHRE, CREAM, TEAL = 0xF0714A, 0xFFB93F, 0xFFEBCB, 0x2FB9AA
local PINK, GREEN, BROWN, INK, WHITE = 0xFF8FA0, 0x86C94F, 0xB4583C, 0x3A1A14, 0xFFFFFF
local NIGHT = 0x3F5FB8

local open, around, ring = Bits.open, Bits.around, Bits.ring

-- More than 2,500 triangles: the stars of the ranch.
local function star(make)
	return { landmark = true, make = make }
end

-- Without the triangles that lie deep inside another body.
local function lean(make)
	return function(kitchen)
		local pieces = make(kitchen)
		for _, piece in pieces do
			Bits.trim(piece.shape)
		end
		return pieces
	end
end

-- Light and shade for what is put on after the craft.
local function shade(make, shape)
	local Colour, light = make.Shape.Colour, make.Shape.LIGHT
	shape:Paint(function(_, _, _, nx, ny, nz, colour)
		local lit = nx * light[1] + ny * light[2] + nz * light[3]
		return Colour.light(
			Colour.dark(colour, 0.24 * math.clamp(0.25 - lit, 0, 1)),
			0.2 * math.clamp(lit - 0.5, 0, 1)
		)
	end)
	return shape:Calm(0.65):Minor()
end

--[[
	The body, kneaded and pressed; then `on`: the face and all that lies on top.
	  second   the other colour in the clay      streaks  how much of it      marks  thumbprints, 0 = none
	  unit     size the prints are measured by    fine, seed  as in Craft.clay
]]
local function clay(make, shape, on, options)
	local o = options or {}
	local pieces = make.Craft.clay(shape, {
		unit = o.unit,
		dents = o.marks or 3,
		print = o.print or 0.12,
		lumps = o.lumps or 0.008,
		streaks = o.streaks or 0.3,
		second = o.second,
		fine = o.fine or 0.5,
		seed = o.seed,
	})
	local body = pieces[1].shape
	body:Calm(o.calm or 0.55)
	if on then
		body:Add(on)
	end
	return pieces
end

local function roll(Shape, points, radius, colour, sides, smooth)
	return Shape.tube(
		points,
		radius,
		{ sides = sides or 7, smooth = smooth or 1, cap = "round", colour = colour, soft = 180 }
	)
end

-- A ball pressed flat onto a wall, facing +z.
local function dome(Shape, width, height, deep, colour, sides)
	return Shape.lathe(
		{ { 0, 1 }, { 0.72, 0.72 }, { 1, 0 } },
		{ sides = sides or 13, colour = colour, open = true, soft = 180 }
	)
		:Turn(90, 0, 0)
		:Scale(width / 2, height / 2, deep)
		:Calm(0.75)
		:Minor()
end

-- An eye: a white ball, a coloured one, a black one, a crumb of light. look; sleep, happy = a roll instead;
-- lid = colour of the lid, a roll over it; heavy = how far the lid hangs, 0 to 1; swirl = dizzy.
local function eye(Shape, size, options)
	local o = options or {}
	if o.sleep or o.happy then
		local up = if o.happy then 1 else -1
		local points = {}
		for i = 0, 6 do
			local a = i / 6 * math.pi
			points[i + 1] =
				{ -math.cos(a) * size * 0.5, up * math.sin(a) * size * 0.34, math.sin(a) * size * 0.1 }
		end
		return roll(Shape, points, size * 0.095, INK, 5, 1)
			:Move(0, -up * size * 0.1, size * 0.05)
			:Minor()
			:Calm(0.8)
	end
	local look = o.look or { 0, 0 }
	local out = dome(Shape, size, size * 1.14, size * 0.42, WHITE, 15)
	if o.swirl then
		local points = {}
		for i = 0, 20 do
			local t = i / 20
			local a, r = t * 2.4 * 2 * math.pi, size * 0.4 * t
			points[i + 1] = { math.cos(a) * r, math.sin(a) * r, size * (0.44 - 0.16 * t * t) }
		end
		return out:Add(roll(Shape, points, size * 0.05, INK, 4, 0):Minor():Calm(0.7))
	end
	local x, y = look[1] * size * 0.16, look[2] * size * 0.18
	local far = 1 - 1.6 * ((x / size) ^ 2 + (y / size) ^ 2)
	out:Add(
		dome(Shape, size * 0.64, size * 0.7, size * 0.12, o.iris or 0x6B4A2E, 14),
		x,
		y,
		size * 0.36 * far
	)
	out:Add(dome(Shape, size * 0.44, size * 0.5, size * 0.1, INK, 12), x * 1.05, y * 1.05, size * 0.42 * far)
	out:Add(
		dome(Shape, size * 0.17, size * 0.17, size * 0.06, WHITE, 6),
		x - size * 0.1,
		y + size * 0.14,
		size * 0.49 * far
	)
	if o.lid then
		local points, heavy = {}, o.heavy or 0
		for i = 0, 7 do
			local a = math.rad(8 + 164 * i / 7)
			points[i + 1] = {
				math.cos(a) * size * 0.52,
				math.sin(a) * size * (0.6 - 0.5 * heavy) + size * 0.08 * heavy,
				size * (0.12 + 0.34 * heavy * math.sin(a)),
			}
		end
		out:Add(roll(Shape, points, size * (0.09 + 0.1 * heavy), o.lid, 5, 0):Minor():Calm(0.7))
	end
	return out
end

-- An open mouth facing +z, its upper lip at y = 0: a hole made with the thumb, a rolled rim, a tongue, teeth.
local function mouth(Shape, width, tall, options)
	local o = options or {}
	local points, count = {}, 17
	local out = Shape.new()
	local middle = out:Vertex(0, if o.round then 0 else -tall * 0.4, 0)
	for i = 0, count - 1 do
		local a = i / count * 2 * math.pi
		local c, s = math.cos(a), math.sin(a)
		local y = if o.round then s * tall / 2 elseif s > 0 then s * tall * 0.1 else s * tall
		local x = math.sign(c) * math.abs(c) ^ (if o.round then 1 else 0.8) * width / 2
		points[i + 1] = { x, y, 0 }
		out:Vertex(x, y, 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, Shape.Colour.of(o.deep or 0x7A1F26), -1, 0)
	end
	out:Calm(0.9)
	if o.tongue ~= false then
		out:Add(dome(Shape, width * 0.52, tall * 0.5, width * 0.08, 0xFF7F8C, 12), 0, -tall * 0.68, 0.01)
	end
	for _, x in o.teeth or {} do
		out:Add(dome(Shape, width * 0.21, tall * 0.42, width * 0.07, WHITE, 8), x * width, -tall * 0.13, 0.01)
	end
	out:Add(
		Shape.tube(
			points,
			width * 0.05,
			{ closed = true, sides = 4, smooth = 0, colour = o.lip or BROWN, soft = 180 }
		)
			:Calm(0.7)
	)
	return out:Minor()
end

-- A line made with a fingernail through { x, y } points.
local function line(Shape, points, thick, colour)
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], p[3] or 0 }
	end
	return roll(Shape, list, thick, colour or INK, 4, if #points > 4 then 1 else 2):Minor():Calm(0.8)
end

--[[
	A whole face on the front of a body. size = one eye.
	  look, sleep, happy, lid, heavy, swirl, iris   as in eye; one = the same for the eye on the right (+x) alone
	  mood   smile, laugh, grin, o, grump, wave, smirk, tongue        wide, drop: of the mouth in eyes; lip, teeth
	  brow   degrees, positive = angry; hair = its colour             cheeks  colour or false     apart  in eyes
]]
local function face(Shape, body, into, x, y, size, options)
	local o = options or {}
	local apart = size * (o.apart or 0.62)
	for _, side in { -1, 1 } do
		local how = if side == 1 and o.one then o.one else o
		local look = how.look or { 0, 0 }
		local big = size * (how.size or 1)
		Bits.on(
			body,
			eye(Shape, big, {
				look = { look[1] - side * 0.22, look[2] },
				sleep = how.sleep,
				happy = how.happy,
				lid = how.lid,
				heavy = how.heavy,
				swirl = how.swirl,
				iris = how.iris,
			}),
			x + side * apart,
			y,
			into,
			size * -0.03,
			true
		)
		if o.brow then
			Bits.on(
				body,
				roll(Shape, {
						{ -size * 0.5, -size * 0.05, 0 },
						{ 0, size * 0.06, 0 },
						{ size * 0.5, -size * 0.05, 0 },
					}, function(t)
						return size * (0.09 + 0.06 * math.sin(t * math.pi))
					end, o.hair or INK, 5, 1)
					:Turn(0, 0, side * o.brow)
					:Minor()
					:Calm(0.75),
				x + side * apart,
				y + size * 0.86,
				into,
				size * 0.12,
				true
			)
		end
		if o.cheeks ~= false then
			Bits.on(
				body,
				dome(Shape, size * 0.6, size * 0.42, size * 0.1, o.cheeks or PINK, 12),
				x + side * (apart + size * 0.5),
				y - size * 0.74,
				into,
				0,
				true
			)
		end
	end
	local mood, w = o.mood or "smile", size * (o.wide or 0.9)
	local my = y - size * (o.drop or 0.72)
	local thing
	if mood == "laugh" then
		thing = mouth(Shape, w * 1.2, w * 0.85, { teeth = o.teeth or { -0.13, 0.13 }, lip = o.lip })
	elseif mood == "grin" then
		thing = mouth(
			Shape,
			w * 1.3,
			w * 0.55,
			{ teeth = o.teeth or { -0.32, -0.11, 0.11, 0.32 }, lip = o.lip, tongue = false }
		)
	elseif mood == "o" then
		thing = mouth(Shape, w * 0.62, w * 0.72, { round = true, lip = o.lip, tongue = false }):Move(
			0,
			-w * 0.2,
			0
		)
	elseif mood == "grump" then
		thing = line(Shape, {
			{ -w * 0.55, -w * 0.26 },
			{ -w * 0.3, -w * 0.04 },
			{ w * 0.3, -w * 0.04 },
			{ w * 0.55, -w * 0.26 },
		}, size * 0.085)
	elseif mood == "wave" then
		thing = line(Shape, {
			{ -w * 0.6, 0 },
			{ -w * 0.3, w * 0.13 },
			{ 0, -w * 0.06 },
			{ w * 0.3, w * 0.13 },
			{ w * 0.6, 0 },
		}, size * 0.08)
	elseif mood == "smirk" then
		thing = line(
			Shape,
			{ { -w * 0.45, -w * 0.12 }, { 0, -w * 0.2 }, { w * 0.4, -w * 0.02 }, { w * 0.55, w * 0.14 } },
			size * 0.08
		)
	else
		thing = line(Shape, {
			{ -w * 0.55, w * 0.02 },
			{ -w * 0.3, -w * 0.2 },
			{ 0, -w * 0.27 },
			{ w * 0.3, -w * 0.2 },
			{ w * 0.55, w * 0.02 },
		}, size * 0.08)
		if mood == "tongue" then
			thing:Add(dome(Shape, w * 0.36, w * 0.5, w * 0.1, 0xFF7F8C, 14), w * 0.16, -w * 0.42, 0)
		end
	end
	-- A hole stays flat, a line follows the skin.
	local hole = mood == "laugh" or mood == "grin" or mood == "o"
	Bits.on(body, thing, x, my, into, size * (if hole then 0.06 else 0.04), hole)
	return into
end

-- A roll wound up in the plane z = 0, thick at the outside.
local function coil(Shape, radius, turns, thick, colour, sides)
	local points, count = {}, math.ceil(turns * 12)
	for i = 0, count do
		local t = i / count
		local a = t * turns * 2 * math.pi
		local r = (radius - thick) * (1 - t) ^ 0.85
		points[i + 1] = { math.cos(a) * r, math.sin(a) * r, 0 }
	end
	return Shape.tube(points, function(t)
		return thick * (1 - 0.35 * t)
	end, { sides = sides or 6, smooth = 0, cap = "round", colour = colour, soft = 180 })
end

-- A rolled ring around a turned body.
local function band(Shape, radius, y, thick, colour, sides)
	return Shape.tube(
		ring(sides or 22, radius, true, y),
		thick,
		{ closed = true, smooth = 0, sides = 4, colour = colour, soft = 180 }
	)
end

-- Pressed drops on a turned body: count balls on a ring.
local function beads(Shape, into, count, radius, y, size, colours, from)
	around(count, function(a, i)
		into:Add(
			Shape.ball(size, 1):Soft(180):Paint(colours[i % #colours + 1]),
			math.cos(a) * radius,
			y,
			math.sin(a) * radius
		)
	end, from)
	return into
end

-- Clay (or lava) that runs down a turned body: `points` = the body from the middle of its top outwards and down, { radius, height }.
-- fall(angle) = how far it runs along that line.
local function coat(Shape, points, colour, o)
	local long = { 0 }
	for i = 2, #points do
		long[i] = long[i - 1]
			+ math.sqrt((points[i][1] - points[i - 1][1]) ^ 2 + (points[i][2] - points[i - 1][2]) ^ 2)
	end
	local function at(d)
		local i = 2
		while i < #points and long[i] < d do
			i += 1
		end
		local a, b, part = points[i - 1], points[i], long[i] - long[i - 1]
		local t = math.min((d - long[i - 1]) / part, 1)
		local dr, dh = (b[1] - a[1]) / part, (b[2] - a[2]) / part
		return a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, -dh, dr
	end
	local out = Shape.new()
	local sides, thick = o.sides or 40, o.thick or 0.2
	local tint = Shape.Colour.of(colour)
	local middle = out:Vertex(0, points[1][2] + thick, 0)
	local before
	for _, row in { { 0.25, 1 }, { 0.5, 1 }, { 0.75, 1 }, { 0.92, 1.15 }, { 0.99, 0.75 }, { 1, -0.4 } } do
		local own = {}
		for s = 1, sides do
			local a = (s - 1) / sides * 2 * math.pi
			local r, h, nr, nh = at(o.fall(a) * row[1])
			local push = thick * row[2]
			own[s] = out:Vertex(math.cos(a) * (r + nr * push), h + nh * push, math.sin(a) * (r + nr * push))
		end
		for s = 1, sides do
			local n = s % sides + 1
			if before then
				out:Quad(before[s], before[n], own[n], own[s], tint, Shape.SOFT, 0)
			else
				out:Triangle(middle, own[n], own[s], tint, Shape.SOFT, 0)
			end
		end
		before = own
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

-- Crumbs that fell off while it was made.
local function crumbs(Shape, into, list, colours)
	for i, at in list do
		into:Add(Bits.pebble(Shape, at[3], colours[i % #colours + 1], i), at[1], 0, at[2])
	end
	return into
end

return {
	-- A potter's wheel that turns whoever sits on it into a very dizzy pot. It is no better off itself.
	["clay/decor_wheel"] = star(function(make)
		local Shape = make.Shape
		local foot = open(
			Shape,
			{ { 3.7, 0 }, { 4.25, 0.4 }, { 4.4, 1 }, { 4.1, 1.6 }, { 3, 1.95 }, { 0, 2 } },
			RED,
			32,
			0
		)
		local on = Shape.new()
		face(
			Shape,
			foot,
			on,
			0,
			1.22,
			1.35,
			{ swirl = true, mood = "tongue", apart = 0.72, drop = 0.3, wide = 0.7, cheeks = OCHRE }
		)
		-- Beads all round, and four short legs.
		for _, a in { 20, 45, 135, 160, 200, 240, 270, 300, 340 } do
			local r = math.rad(a)
			on:Add(
				dome(Shape, 0.62, 0.62, 0.2, if a % 2 == 0 then OCHRE else CREAM, 12):Turn(-14, 90 - a, 0),
				math.cos(r) * 4.32,
				1.05,
				math.sin(r) * 4.32
			)
		end
		for _, a in { 50, 130, 230, 310 } do
			local r = math.rad(a)
			on:Add(
				Shape.ball(Vector3.new(1.5, 0.75, 1.7), 2):Soft(180):Paint(BROWN):Turn(0, 90 - a, 0),
				math.cos(r) * 4,
				0.3,
				math.sin(r) * 4
			)
		end
		crumbs(Shape, on, { { 4.6, 1.2, 0.5 }, { -4.4, 2, 0.4 }, { 1.7, 4.5, 0.35 } }, { OCHRE, CREAM })
		return clay(make, foot, shade(make, on), { second = 0xFFA76B, unit = 5, seed = 4 })
	end),
	["clay/decor_wheel_top"] = function(make)
		local Shape = make.Shape
		local top = Shape.lathe(
			{ { 0, 0.55 }, { 3.7, 0.55 }, { 4.1, 0.45 }, { 4.2, 0.25 }, { 3.9, 0 }, { 0, 0 } },
			{ sides = 32, smooth = 0, colour = OCHRE }
		)
		local on = Shape.new()
		-- Two colours wound into each other.
		for i, colour in { CREAM, 0xFF9A5A } do
			on:Add(coil(Shape, 3.5, 2.6, 0.27, colour, 4):Turn(0, 0, i * 180):Turn(-90, 0, 0), 0, 0.58, 0)
		end
		-- Somebody left a hand in it.
		local hand = Shape.new()
		hand:Add(Bits.disc(Shape, 0.62, 0.6, 0xC97A1E, 12))
		for k = 0, 3 do
			hand:Add(
				Bits.disc(Shape, 0.17, 0.42, 0xC97A1E, 8):Turn(0, 0, 28 - k * 19),
				-0.3 + k * 0.2,
				0.44 - 0.05 * math.abs(k - 1.5),
				0
			)
		end
		hand:Add(Bits.disc(Shape, 0.18, 0.36, 0xC97A1E, 8):Turn(0, 0, -62), 0.4, 0.05, 0)
		on:Add(hand:Turn(-90, 0, 0):Turn(0, 28, 0), 1.75, 0.6, 3.3)
		return clay(make, top, shade(make, on), { second = 0xFFD98A, unit = 4, marks = 2, seed = 2 })
	end,

	-- Pots with a skin over them: each its own drum, each its own voice.
	["clay/decor_drum"] = star(function(make)
		local Shape = make.Shape
		local pot = open(Shape, {
			{ 0.9, 0.12 },
			{ 1.45, 0.5 },
			{ 1.88, 1.3 },
			{ 1.85, 2.1 },
			{ 1.55, 2.8 },
			{ 1.5, 3.1 },
			{ 1.7, 3.42 },
			{ 0, 3.45 },
		}, RED, 24, 0)
		pot:Split(function(_, y)
			return 0.24 - math.abs(y - 2.62)
		end, TEAL)
		local on = Shape.new()
		-- The skin, held by a rolled ring, laced to a second one.
		on:Add(open(Shape, { { 0, 3.72 }, { 1.45, 3.66 }, { 1.78, 3.5 }, { 1.84, 3.26 } }, CREAM, 24, 0))
		on:Add(band(Shape, 1.82, 3.22, 0.13, OCHRE, 22))
		on:Add(band(Shape, 1.72, 2.36, 0.09, OCHRE, 22))
		local lace = {}
		for i = 0, 17 do
			local a = i / 18 * 2 * math.pi
			lace[i + 1] = {
				math.cos(a) * (if i % 2 == 0 then 1.83 else 1.73),
				if i % 2 == 0 then 3.15 else 2.42,
				math.sin(a) * (if i % 2 == 0 then 1.83 else 1.73),
			}
		end
		on:Add(Shape.tube(lace, 0.06, { closed = true, smooth = 0, sides = 3, colour = CREAM }))
		face(
			Shape,
			pot,
			on,
			0,
			1.75,
			0.95,
			{ look = { 0, 0.8 }, mood = "o", drop = 0.68, wide = 1.05, lid = 0xD0522F, iris = 0x2F9C8F }
		)
		-- Feet, and hands on its belly.
		for _, side in { -1, 1 } do
			on:Add(Shape.ball(Vector3.new(0.95, 0.5, 1.25), 2):Soft(180):Paint(TEAL), side * 0.72, 0.22, 0.65)
			on:Add(
				roll(
					Shape,
					{ { side * 1.75, 1.75, 0.2 }, { side * 2.1, 1.25, 0.65 }, { side * 1.6, 0.85, 1.2 } },
					0.2,
					RED,
					6,
					1
				)
			)
			on:Add(Shape.ball(0.52, 2):Soft(180):Paint(OCHRE), side * 1.52, 0.84, 1.28)
		end
		-- A plaster on the skin: somebody hit too hard.
		for _, turn in { 40, -50 } do
			on:Add(
				Shape.box(Vector3.new(1.1, 0.07, 0.32), { round = 0.03, steps = 1, colour = 0xFFB48A })
					:Turn(0, turn, 0),
				0.5,
				3.75,
				0.5
			)
		end
		return clay(make, pot, shade(make, on), { second = 0xFFA76B, marks = 2, seed = 5, unit = 3 })
	end),

	-- The sculptor's thumb. It presses whoever stands under it into a pancake; they pop back.
	["clay/decor_thumb"] = star(function(make)
		local Shape = make.Shape
		-- A sleeve, turned up, with a button; the arm comes out of it.
		local cuff = open(
			Shape,
			{ { 3.5, 0 }, { 3.75, 0.55 }, { 3.65, 1.15 }, { 3.2, 1.35 }, { 2.7, 1 }, { 0, 0.9 } },
			NIGHT,
			36,
			0
		)
		cuff:Split(function(x, _, z)
			return math.sin(math.atan2(z, x) * 12) - 0.2
		end, 0x86AEFF)
		cuff:Add(Shape.tube({
			{ 0, 0.5, -2.2 },
			{ 0, 3, -3.2 },
			{ 0, 5.4, -3.7 },
			{ 0, 7.8, -3.1 },
			{ 0, 9.3, -1.6 },
			{ 0, 9.7, -0.2 },
		}, function(t)
			return 1.35 - 0.25 * math.sin(t * math.pi) + 0.1 * t
		end, { sides = 12, smooth = 1, cap = "round", colour = 0x3CC7B4 }))
		local on = Shape.new()
		-- A bracelet of beads, and folds where it bends.
		for i = 0, 7 do
			local a = (i + 0.5) / 8 * 2 * math.pi
			on:Add(
				Shape.ball(0.8, 2):Soft(180):Paint(({ RED, OCHRE, CREAM, PINK })[i % 4 + 1]),
				math.cos(a) * 1.32,
				3.35 + math.sin(a) * 0.32,
				-3.32 + math.sin(a) * 1.28
			)
		end
		for i = 0, 1 do
			on:Add(roll(Shape, {
				{ -0.85, 6.6 + i * 0.7, -2.78 + i * 0.1 },
				{ 0, 6.45 + i * 0.7, -2.42 + i * 0.12 },
				{ 0.85, 6.6 + i * 0.7, -2.78 + i * 0.1 },
			}, 0.09, 0x1F9C8D, 5, 2))
		end
		-- The last one who stood here.
		local flat =
			Shape.slab(Shape.Outline.circle(1.25, 22), 0.24, { round = 0.09, steps = 1, colour = GREEN })
				:Scale(1, 0.86, 1)
		for _, side in { -1, 1 } do
			flat:Add(dome(Shape, 0.5, 0.62, 0.1, GREEN, 10), side * 0.95, 0.9, 0)
			flat:Add(eye(Shape, 0.62, { swirl = true }), side * 0.42, 0.22, 0.1)
			flat:Add(dome(Shape, 0.34, 0.22, 0.05, PINK, 10), side * 0.78, -0.22, 0.12)
		end
		flat:Add(
			line(Shape, { { -0.4, -0.4 }, { -0.15, -0.28 }, { 0.1, -0.44 }, { 0.4, -0.3 } }, 0.05),
			0,
			0,
			0.14
		)
		on:Add(flat:Turn(-68, 0, 0), 0, 1.35, 1.5)
		local button = Shape.lathe(
			{ { 0, 0.12 }, { 0.36, 0.14 }, { 0.5, 0.18 }, { 0.55, 0 } },
			{ sides = 16, smooth = 1, colour = OCHRE }
		):Turn(90, 0, 0)
		for _, at in { { -0.12, 0.12 }, { 0.12, 0.12 }, { -0.12, -0.12 }, { 0.12, -0.12 } } do
			button:Add(Bits.disc(Shape, 0.13, 0.13, INK, 7), at[1], at[2], 0.15)
		end
		on:Add(button:Turn(0, 38, 0), 2.32, 0.62, 2.92)
		return clay(
			make,
			cuff,
			shade(make, on),
			{ second = 0x9BEBDD, unit = 6, streaks = 0, marks = 0, lumps = 0.004 }
		)
	end),
	["clay/decor_thumb_tip"] = star(function(make)
		-- Points down; its top at the origin.
		local Shape = make.Shape
		local thumb = Shape.lathe({
			{ 0, 0.75 },
			{ 0.8, 0.62 },
			{ 1.35, 0.2 },
			{ 1.55, -0.5 },
			{ 1.58, -1.5 },
			{ 1.75, -2.3 },
			{ 1.92, -3 },
			{ 1.86, -3.7 },
			{ 1.55, -4.3 },
			{ 0.9, -4.68 },
			{ 0, -4.78 },
		}, { sides = 24, smooth = 0, colour = 0x3CC7B4 }):Scale(1, 1, 0.92)
		local on = Shape.new()
		face(Shape, thumb, on, 0, -0.75, 1.2, {
			look = { 0, -0.7 },
			lid = 0x1F9C8D,
			heavy = 0.35,
			mood = "smirk",
			drop = 0.78,
			wide = 0.95,
			brow = -8,
			hair = BROWN,
			iris = 0x5B7FD0,
		})
		-- The nail: painted, and one corner is off.
		local nail = Shape.slab(
			Shape.Outline.circle(1, 24),
			0.22,
			{ round = 0.1, steps = 1, puff = 0.12, rings = 2, colour = 0xFF4F78 }
		):Scale(1.02, 1.12, 1)
		nail:Split(function(x, y)
			return 0.42 - math.sqrt((x + 0.75) ^ 2 + (y + 0.95) ^ 2) + 0.05 * math.sin(x * 22)
		end, 0xC9F5EC)
		Bits.on(thumb, nail:Soft(100), 0, -3.35, on, 0.02, true)
		Bits.on(thumb, Bits.disc(Shape, 0.62, 0.24, WHITE, 14):Turn(0, 0, 40), -0.36, -2.9, on, 0.34, true)
		-- What a thumb is known for: its print, on the pad below.
		for i = 1, 3 do
			local points = {}
			for k = 0, 11 do
				local a = k / 12 * 2 * math.pi
				points[k + 1] =
					{ math.cos(a) * 0.34 * i, -4.76 + 0.07 * i * i * 0.75, math.sin(a) * 0.4 * i * 0.9 }
			end
			on:Add(Shape.tube(points, 0.05, { closed = true, smooth = 0, sides = 4, colour = 0xE58F62 }))
		end
		-- Folds of the joint on its sides.
		for _, side in { -1, 1 } do
			for k = 0, 1 do
				Bits.on(
					thumb,
					line(Shape, { { -0.25, 0.04 }, { 0, -0.04 }, { 0.25, 0.04 } }, 0.05, 0xE58F62),
					side * 1.15,
					-1.95 - k * 0.24,
					on,
					0.02
				)
			end
		end
		return clay(make, thumb, shade(make, on), { second = 0x9BEBDD, marks = 0, streaks = 0.25, unit = 4 })
	end),

	-- A kiln that bakes cookies in the shape of your pets, more or less. A cook with a fire in his mouth.
	["clay/decor_kiln"] = star(function(make)
		local Shape = make.Shape
		local kiln = open(Shape, {
			{ 3.8, 0 },
			{ 4.1, 0.8 },
			{ 4.05, 2 },
			{ 3.6, 3.7 },
			{ 2.7, 5 },
			{ 1.5, 5.9 },
			{ 1, 6.5 },
			{ 0.95, 7.3 },
			{ 1.35, 7.75 },
			{ 1.2, 8 },
			{ 0.8, 7.8 },
			{ 0, 7.6 },
		}, RED, 32, 0)
		kiln:Split(function(_, y)
			return if y > 6.9 then 1 else 0.6 - y
		end, BROWN)
		local on = Shape.new()
		for i, at in { { 4.18, 0.62, 0.2 }, { 3.6, 3.85, 0.2 }, { 1.28, 6.2, 0.2 } } do
			on:Add(band(Shape, at[1], at[2], at[3], if i == 2 then TEAL else OCHRE, 24))
		end
		-- The mouth: an arch of stones, embers in it.
		local gate = Bits.arch(Shape, 2.9, 2.3, 0.3, 0x3A140C)
		on:Add(gate, 0, 0.35, 3.72)
		for i = 0, 7 do
			local a = i / 7 * math.pi
			on:Add(
				Shape.box(
					Vector3.new(0.68, 0.6, 0.75),
					{ round = 0.16, steps = 1, colour = if i % 2 == 0 then CREAM else OCHRE }
				):Turn(0, 0, math.deg(a) - 90),
				math.cos(a) * 1.62,
				1.25 + math.sin(a) * 1.55,
				3.86
			)
		end
		for _, side in { -1, 1 } do
			on:Add(
				Shape.box(Vector3.new(0.62, 0.8, 0.78), { round = 0.16, steps = 1, colour = CREAM }),
				side * 1.64,
				0.62,
				3.92
			)
			on:Add(dome(Shape, 0.55, 0.5, 0.12, WHITE, 10), side * 0.36, 2.32, 3.92)
		end
		on:Add(Shape.box(Vector3.new(4, 0.42, 1.1), { round = 0.18, steps = 1, colour = BROWN }), 0, 0.22, 4)
		face(Shape, kiln, on, 0, 4.5, 1.25, {
			look = { 0, -0.6 },
			happy = false,
			mood = "smile",
			cheeks = false,
			brow = -12,
			hair = BROWN,
			lid = 0xD0522F,
			iris = 0x3E8E5A,
			drop = -9,
		})
		for _, side in { -1, 1 } do
			Bits.on(kiln, dome(Shape, 0.95, 0.66, 0.14, PINK, 16), side * 2.05, 3.3, on, 0, true)
			-- Oven gloves on his hips.
			on:Add(
				roll(
					Shape,
					{ { side * 3.5, 3.2, 0.3 }, { side * 4.35, 2.6, 0.9 }, { side * 3.9, 1.7, 1.6 } },
					0.32,
					RED,
					7,
					1
				)
			)
			local glove = Shape.ball(Vector3.new(1.35, 1.45, 1), 2):Soft(180):Paint(TEAL)
			glove:Add(
				Shape.ball(Vector3.new(0.5, 0.8, 0.5), 1):Soft(180):Paint(TEAL):Turn(0, 0, side * 40),
				side * -0.5,
				0.45,
				0.1
			)
			glove:Add(dome(Shape, 0.42, 0.42, 0.1, OCHRE, 10), 0, -0.05, 0.44)
			glove:Add(band(Shape, 0.36, 0.66, 0.17, CREAM, 10))
			on:Add(glove:Turn(0, side * 40, side * -24), side * 3.85, 1.55, 1.8)
		end
		local pieces = clay(
			make,
			kiln,
			shade(make, on),
			{ second = 0xFF9A5A, unit = 7, marks = 2, fine = 0.8, seed = 6 }
		)
		local fire = Shape.new()
		for i, at in
			{
				{ -0.75, 1.25, 0xFF7A1E },
				{ 0.72, 1.4, 0xFF7A1E },
				{ 0, 1.75, 0xFF9A2B },
				{ -0.3, 1.05, 0xFFD23F },
				{ 0.38, 0.95, 0xFFD23F },
			}
		do
			fire:Add(
				Shape.slab(Shape.Outline.leaf(at[2], at[2] * 0.62, 5), 0.12, { colour = at[3] })
					:Turn(0, 0, if i % 2 == 0 then 8 else -8),
				at[1],
				0.45,
				3.96 + 0.05 * i
			)
		end
		table.insert(pieces, make.Craft.piece(fire:Minor(), "Neon", { light = true }))
		return pieces
	end),
	["clay/decor_cookie"] = function(make)
		-- Lies on its back; a pet with ears, one of them tried already.
		local Shape = make.Shape
		local dough = 0xE8A05A
		local cookie =
			Shape.slab(Shape.Outline.circle(0.95, 18), 0.3, { round = 0.12, steps = 1, colour = dough })
		cookie:Add(
			Shape.slab(Shape.Outline.circle(0.42, 14), 0.28, { round = 0.1, steps = 1, colour = dough }),
			-0.68,
			0.76,
			0
		)
		cookie:Add(
			Shape.slab({
				{ 0.42, 0 },
				{ 0.3, 0.05 },
				{ 0.26, 0.2 },
				{ 0.12, 0.17 },
				{ 0.02, 0.28 },
				{ -0.2, 0.26 },
				{ -0.38, 0.1 },
				{ -0.4, -0.15 },
				{ -0.2, -0.36 },
				{ 0.2, -0.36 },
			}, 0.28, { round = 0.05, steps = 1, colour = dough }),
			0.68,
			0.76,
			0
		)
		local on = Shape.new()
		-- Icing, wavy at its edge.
		local icing = {}
		for i = 0, 20 do
			local a = i / 21 * 2 * math.pi
			local r = 0.76 + 0.05 * math.sin(a * 7)
			icing[i + 1] = { math.cos(a) * r, math.sin(a) * r }
		end
		on:Add(Shape.slab(icing, 0.12, { round = 0.05, steps = 1, colour = 0xFFF1DC }), 0, 0, 0.15)
		on:Add(Bits.disc(Shape, 0.4, 0.4, PINK, 12), -0.68, 0.78, 0.16)
		for _, side in { -1, 1 } do
			on:Add(dome(Shape, 0.24, 0.3, 0.1, INK, 10), side * 0.3, 0.12, 0.2)
			on:Add(Bits.disc(Shape, 0.08, 0.09, WHITE, 6), side * 0.3 - 0.04, 0.19, 0.31)
			on:Add(dome(Shape, 0.26, 0.18, 0.05, PINK, 10), side * 0.5, -0.12, 0.2)
		end
		on:Add(dome(Shape, 0.16, 0.12, 0.08, 0xE0526E, 8), 0, 0, 0.2)
		on:Add(
			line(
				Shape,
				{ { -0.2, -0.16 }, { -0.1, -0.23 }, { 0, -0.14 }, { 0.1, -0.23 }, { 0.2, -0.16 } },
				0.035
			),
			0,
			0,
			0.23
		)
		for i, at in { { 0.02, 0.5 }, { -0.3, 0.46 }, { 0.34, 0.45 }, { -0.12, -0.48 }, { 0.26, -0.42 } } do
			on:Add(
				Shape.box(Vector3.new(0.18, 0.06, 0.06), { colour = ({ TEAL, RED, GREEN, OCHRE, PINK })[i] })
					:Turn(0, 0, i * 67),
				at[1],
				at[2],
				0.24
			)
		end
		local pieces = clay(make, cookie, shade(make, on), { marks = 0, streaks = 0, fine = 0.8 })
		pieces[1].shape:Turn(-90, 0, 0):Move(0, 0.16, 0)
		return pieces
	end,

	-- A volcano the size of a hen house. It is proud of its smoke rings and has its lips ready for the next one.
	["clay/decor_volcano"] = star(function(make)
		local Shape = make.Shape
		local slope = {
			{ 1.15, 5.3 },
			{ 1.75, 5.85 },
			{ 2.1, 5.75 },
			{ 2.35, 5.1 },
			{ 2.75, 3.9 },
			{ 3.4, 2.5 },
			{ 4.3, 1.2 },
			{ 5, 0.45 },
			{ 5.2, 0 },
		}
		local hill = open(Shape, slope, 0xE07A4E, 34, 1, {
			wave = function(a, t)
				return 1 + 0.05 * math.sin(a * 5 + 0.6) * t
			end,
		})
		-- Three layers of clay, one lighter than the other; grass has found the foot.
		hill:Split(function(x, y, z)
			return y - 3.6 - 0.25 * math.sin(math.atan2(z, x) * 4)
		end, 0xFFAA6E)
		hill:Split(function(x, y, z)
			return 0.75 + 0.28 * math.sin(math.atan2(z, x) * 9) - y
		end, GREEN)
		local on = Shape.new()
		face(Shape, hill, on, 0, 3.15, 1.5, {
			lid = 0xA94A30,
			heavy = 0.45,
			look = { 0, -0.2 },
			mood = "none",
			drop = -9,
			brow = -10,
			hair = 0x7A2E1E,
			cheeks = false,
			apart = 0.66,
			iris = 0xC8451E,
		})
		-- Cheeks full of smoke, lips like a ring.
		for _, side in { -1, 1 } do
			Bits.on(hill, dome(Shape, 1.5, 1.25, 0.42, 0xFFB08A, 16), side * 1.75, 1.95, on, -0.05, true)
		end
		local lips = Shape.tube(
			ring(16, 0.42),
			0.21,
			{ closed = true, smooth = 0, sides = 7, colour = 0xFF7A6A, soft = 180 }
		)
		lips:Add(Bits.disc(Shape, 0.7, 0.7, 0x4A1510, 14))
		Bits.on(hill, lips, 0, 1.72, on, 0.12, true)
		-- Somebody could not wait for the fire to be lit: a marshmallow on a stick.
		local stick = roll(Shape, { { 0, 0, 0 }, { 0, 2.1, 0 } }, 0.08, BROWN, 5, 0)
		local sweet = Shape.lathe(
			{ { 0, 0.35 }, { 0.34, 0.35 }, { 0.42, 0.22 }, { 0.42, -0.22 }, { 0.34, -0.35 }, { 0, -0.35 } },
			{ sides = 14, colour = 0xFFF6EA, soft = 60 }
		)
		sweet:Split(function(_, y)
			return -0.12 - y
		end, 0xC98A4E)
		for _, side in { -1, 1 } do
			sweet:Add(dome(Shape, 0.11, 0.15, 0.05, INK, 7), side * 0.13, 0.08, 0.4)
		end
		sweet:Add(line(Shape, { { -0.07, 0 }, { 0, -0.05 }, { 0.07, 0 } }, 0.025), 0, -0.02, 0.43)
		stick:Add(sweet:Turn(0, 0, 180), 0, 0, 0)
		on:Add(stick:Turn(0, 0, 152), 1.35, 6.85, 0.75)
		-- Two huts at the foot, one with its light on, and rocks.
		for i, at in { { -4.3, 2.9, 24 }, { 4.5, 2.2, -30 } } do
			local hut = open(Shape, { { 0.5, 0 }, { 0.52, 0.55 }, { 0, 0.56 } }, CREAM, 12, 0)
			hut:Add(
				open(
					Shape,
					{ { 0.78, 0.5 }, { 0.4, 0.95 }, { 0, 1.25 } },
					if i == 1 then OCHRE else TEAL,
					12,
					0
				)
			)
			hut:Add(Bits.arch(Shape, 0.36, 0.46, 0.08, INK), 0, 0, 0.5)
			on:Add(hut:Turn(0, at[3], 0), at[1], 0.2, at[2])
		end
		crumbs(
			Shape,
			on,
			{ { 2.5, 4.5, 0.6 }, { -2.2, 4.7, 0.45 }, { 5, -0.8, 0.7 }, { -5, -0.5, 0.6 } },
			{ 0xE08A5A, 0xC2613F }
		)
		local lava = coat(
			Shape,
			{
				{ 0, 5.95 },
				{ 1, 5.95 },
				{ 1.75, 5.95 },
				{ 2.15, 5.8 },
				{ 2.4, 5.1 },
				{ 2.8, 3.9 },
				{ 3.45, 2.5 },
				{ 4.35, 1.2 },
			},
			0xFF6A1E,
			{
				sides = 40,
				thick = 0.36,
				fall = drips(2.65, {
					{ 20, 2.4, 13 },
					{ 62, 0.7, 10 },
					{ 92, 0.5, 9 },
					{ 122, 0.9, 10 },
					{ 160, 2.7, 13 },
					{ 205, 1.3, 12 },
					{ 250, 2.4, 14 },
					{ 300, 1, 12 },
					{ 335, 1.6, 12 },
				}),
			}
		)
		lava:Paint(function(_, y)
			return Shape.Colour.mix(0xF2400E, 0xFFB52E, math.clamp((y - 3.4) / 2.8, 0, 1))
		end)
		local pieces = clay(
			make,
			hill,
			shade(make, on),
			{ unit = 8, marks = 3, second = 0xF0A070, streaks = 0, seed = 8 }
		)
		table.insert(pieces, make.Craft.piece(lava:Minor(), "Neon", { light = true }))
		return pieces
	end),

	-- Three heads on top of each other that copy the face of whoever looks at them. The one below has carried the others for years.
	["clay/decor_totem1"] = star(lean(function(make)
		local Shape = make.Shape
		local head = Shape.box(
			Vector3.new(4, 3, 3.6),
			{ round = 0.85, steps = 2, cells = 2, bulge = 0.12, colour = RED }
		):Move(0, 1.5, 0)
		head:Split(function(_, y)
			return y - 2.55
		end, 0xFF9A5A)
		local on = Shape.new()
		face(Shape, head, on, 0, 1.72, 1.15, {
			look = { 0, 0.9 },
			lid = 0xC24A2C,
			heavy = 0.2,
			mood = "none",
			drop = -9,
			brow = 20,
			hair = 0x7A2E1E,
			cheeks = false,
			iris = 0x3E8E5A,
		})
		-- Teeth clenched under the load.
		local teeth = mouth(Shape, 1.75, 0.62, { teeth = { -0.33, -0.11, 0.11, 0.33 }, tongue = false })
		Bits.on(head, teeth, 0, 0.72, on, 0.04)
		on:Add(Shape.ball(Vector3.new(0.85, 0.7, 0.7), 3):Paint(0xFF9A5A), 0, 1.22, 2)
		-- A row of triangles pressed into his brow; paint on his cheeks; arms that push.
		for i = -3, 3 do
			local wedge = Shape.slab(
				{ { 0, 0.17 }, { -0.21, -0.17 }, { 0.21, -0.17 } },
				0.1,
				{ colour = if i % 2 == 0 then CREAM else TEAL }
			)
			Bits.on(head, wedge, i * 0.48, 2.72, on, 0.04, true)
		end
		for _, side in { -1, 1 } do
			for k = 0, 1 do
				Bits.on(
					head,
					line(Shape, { { -0.24, 0 }, { 0, 0.03 }, { 0.24, 0 } }, 0.085, CREAM):Turn(
						0,
						0,
						side * 14
					),
					side * 1.42,
					0.95 - k * 0.27,
					on,
					0.04
				)
			end
			on:Add(roll(Shape, {
				{ side * 1.85, 1.2, 0.1 },
				{ side * 2.95, 0.8, 0.4 },
				{ side * 2.9, 0.35, 0.85 },
				{ side * 2.55, 0.32, 1.3 },
			}, 0.4, RED, 8, 1))
			for k = -1, 1 do
				on:Add(
					Shape.ball(Vector3.new(0.34, 0.36, 0.62), 1):Soft(180):Paint(0xFF9A5A),
					side * 2.5 + k * 0.32,
					0.18,
					1.62
				)
			end
			on:Add(band(Shape, 0.46, 0, 0.13, OCHRE, 12):Turn(0, 0, side * 70), side * 2.4, 1, 0.22)
		end
		return clay(make, head, shade(make, on), { second = 0xFFA76B, unit = 4, seed = 2, fine = 0.8 })
	end)),
	["clay/decor_totem2"] = star(function(make)
		-- The middle one has a wonderful time.
		local Shape = make.Shape
		local head = Shape.ball(Vector3.new(4, 3, 3.6), 5, 2.8):Paint(TEAL):Move(0, 1.5, 0)
		head:Split(function(x, y, z)
			return if z > 0 then 1 - (x / 1.62) ^ 2 - ((y - 1.45) / 1.12) ^ 2 else -1
		end, 0x6FE0CC)
		local on = Shape.new()
		face(Shape, head, on, 0, 2.02, 1.12, {
			happy = true,
			mood = "laugh",
			wide = 1.25,
			drop = 0.55,
			cheeks = PINK,
			brow = -16,
			hair = 0x146B66,
		})
		for _, side in { -1, 1 } do
			on:Add(coil(Shape, 0.95, 1.7, 0.26, OCHRE, 7):Turn(0, side * 78, 0), side * 1.98, 1.55, 0.1)
			on:Add(Shape.ball(0.42, 2):Soft(180):Paint(RED), side * 2.12, 0.55, 0.25)
		end
		for i = -2, 2 do
			Bits.on(
				head,
				dome(Shape, 0.34, 0.34, 0.1, if i % 2 == 0 then OCHRE else CREAM, 10),
				i * 0.52,
				2.78 - 0.05 * i * i,
				on,
				0,
				true
			)
		end
		return clay(make, head, shade(make, on), { second = 0x7FE8D6, unit = 4, seed = 7 })
	end),
	["clay/decor_totem3"] = star(lean(function(make)
		-- The one on top is a bird, and always gets it wrong.
		local Shape = make.Shape
		local head = Shape.ball(Vector3.new(3.6, 3, 3.4), 5, 2.6):Paint(OCHRE):Move(0, 1.5, 0)
		local on = Shape.new()
		face(Shape, head, on, 0, 1.95, 1.25, {
			look = { 0.9, 0.4 },
			one = { look = { -0.9, -0.6 }, size = 0.82, iris = 0x8A5BC8 },
			iris = 0x8A5BC8,
			mood = "none",
			drop = -9,
			cheeks = false,
			apart = 0.56,
		})
		for _, side in { -1, 1 } do
			Bits.on(head, dome(Shape, 0.8, 0.56, 0.12, 0xFF8A6A, 14), side * 1.25, 1, on, 0, true)
			-- Wings, half open.
			on:Add(
				Shape.slab(
					Shape.Outline.leaf(2, 1.1, 6),
					0.26,
					{ round = 0.1, steps = 1, puff = 0.08, rings = 1, colour = RED }
				)
					:Turn(0, 0, side * 118)
					:Turn(0, side * 24, 0),
				side * 1.6,
				1.2,
				-0.2
			)
		end
		-- The beak: open, with a tongue that hangs out.
		local beak = Shape.lathe(
			{ { 0, 1.35 }, { 0.32, 0.85 }, { 0.6, 0.2 }, { 0.66, -0.2 }, { 0, -0.3 } },
			{ sides = 14, smooth = 1, colour = 0xFF7A3E }
		)
			:Scale(1, 1, 0.62)
			:Turn(100, 0, 0)
		on:Add(beak, 0, 1.32, 1.62)
		on:Add(
			Shape.lathe(
				{ { 0, 0.85 }, { 0.3, 0.45 }, { 0.46, -0.1 }, { 0, -0.2 } },
				{ sides = 12, smooth = 1, colour = 0xE0592A }
			)
				:Scale(1, 1, 0.5)
				:Turn(122, 0, 0),
			0,
			0.92,
			1.6
		)
		on:Add(
			Shape.ball(Vector3.new(0.4, 0.14, 0.95), 2):Soft(180):Paint(0xFF7F8C):Turn(34, 14, 0),
			0.18,
			0.92,
			2.2
		)
		-- A crown of feathers in a rolled band.
		on:Add(band(Shape, 1.34, 2.72, 0.2, RED, 24))
		beads(Shape, on, 10, 1.46, 2.72, 0.32, { CREAM, TEAL }, 0.3)
		for i = -2, 2 do
			local long = 2.9 - 0.25 * math.abs(i)
			local feather = Shape.slab(
				Shape.Outline.leaf(long, 0.95, 7),
				0.24,
				{ round = 0.1, steps = 1, puff = 0.06, rings = 1, colour = ({ TEAL, RED, CREAM })[i % 3 + 1] }
			)
			feather:Split(function(_, y)
				return y - long * 0.22
			end, ({ GREEN, OCHRE, RED })[i % 3 + 1])
			feather:Add(
				line(Shape, { { 0, -long * 0.38 }, { 0, 0 }, { 0, long * 0.34 } }, 0.05, 0x7A3A22),
				0,
				0,
				0.15
			)
			local _, foot = feather:Bounds()
			on:Add(feather:Move(0, -foot, 0):Turn(-6, 0, -i * 23), i * 0.5, 2.3 - 0.06 * i * i, -0.25)
		end
		return clay(make, head, shade(make, on), { second = 0xFFE08A, unit = 4, seed = 3 })
	end)),

	-- Mud, warm, and it blops. The best guest never leaves.
	["clay/decor_mud"] = star(function(make)
		local Shape = make.Shape
		local tub = open(
			Shape,
			{
				{ 4.7, 0 },
				{ 5.3, 0.45 },
				{ 5.45, 1 },
				{ 5.25, 1.55 },
				{ 4.8, 1.7 },
				{ 4.4, 1.5 },
				{ 4.25, 0.9 },
				{ 0, 0.85 },
			},
			CREAM,
			36,
			0,
			{
				wave = function(a)
					return 1 + 0.03 * math.sin(a * 4 + 1)
				end,
			}
		)
		local on = Shape.new()
		-- Tiles, pressed in while it was wet.
		around(14, function(a, i)
			local colour = ({ TEAL, OCHRE, RED, 0x7FA4F0, PINK })[i % 5 + 1]
			local r = 5.5 * (1 + 0.03 * math.sin(a * 4 + 1))
			on:Add(
				Shape.slab(
					Shape.Outline.rect(1.25 + 0.25 * math.sin(i * 2.1), 0.78),
					0.2,
					{ round = 0.1, steps = 1, puff = 0.04, colour = colour }
				)
					:Turn(0, 0, 9 * math.sin(i * 1.7))
					:Turn(-6, 90 - math.deg(a), 0),
				math.cos(a) * r,
				0.86,
				math.sin(a) * r
			)
		end)
		-- Mud that slopped over.
		for i, a in { 0.95, 2.35, 4.2 } do
			local c, s = math.cos(a), math.sin(a)
			on:Add(roll(Shape, {
				{ c * 4.5, 1.62, s * 4.5 },
				{ c * 5.1, 1.74, s * 5.1 },
				{ c * 5.55, 1.35, s * 5.55 },
				{ c * 5.62, 0.55 + 0.2 * (i % 2), s * 5.62 },
			}, function(t)
				return 0.36 - 0.1 * math.sin(t * math.pi) + 0.06 * t
			end, 0x9A6244, 7, 1))
		end
		-- A duck in a shower cap keeps an eye on the water.
		local duck = Shape.ball(Vector3.new(1.35, 0.95, 1.7), 2):Soft(180):Paint(0xFFD23F)
		duck:Add(Shape.ball(1.05, 2):Soft(180):Paint(0xFFD23F), 0, 0.78, 0.5)
		duck:Add(roll(Shape, { { 0, 0.1, -0.7 }, { 0, 0.45, -1.05 } }, 0.2, 0xFFD23F, 6, 1))
		duck:Add(Shape.ball(Vector3.new(0.56, 0.2, 0.52), 2):Soft(180):Paint(0xFF8A2B), 0, 0.68, 1.02)
		for _, side in { -1, 1 } do
			duck:Add(eye(Shape, 0.34, { look = { 0, 0.4 } }), side * 0.21, 0.94, 0.94)
			duck:Add(
				Shape.ball(Vector3.new(0.3, 0.5, 0.95), 2):Soft(180):Paint(0xFFB52E):Turn(0, 0, side * -12),
				side * 0.62,
				0.1,
				-0.1
			)
		end
		duck:Add(
			open(Shape, { { 0.6, 0 }, { 0.66, 0.1 }, { 0.55, 0.42 }, { 0, 0.62 } }, 0x9ED6FF, 14, 1):Turn(
				-16,
				0,
				0
			),
			0,
			1.02,
			0.42
		)
		on:Add(duck:Turn(0, -26, 0), 3.9, 2.15, 2.2)
		return clay(
			make,
			tub,
			shade(make, on),
			{ second = 0xFFD0A0, unit = 6, marks = 3, fine = 0.7, seed = 4 }
		)
	end),
	["clay/decor_mud_top"] = star(lean(function(make)
		local Shape = make.Shape
		local mud = open(
			Shape,
			{ { 4.5, -0.3 }, { 4.5, 0.02 }, { 3.2, 0.2 }, { 1.6, 0.3 }, { 0, 0.34 } },
			0x9A6244,
			28,
			0
		)
		mud:Split(function(x, _, z)
			local a, r = math.atan2(z, x), math.sqrt(x * x + z * z)
			return math.sin(r * 2.3 - a * 2) - 0.72
		end, 0xB97C58)
		for _, at in
			{
				{ 1.9, 1.9, 1.2 },
				{ -2.7, 1.2, 0.95 },
				{ 0.2, 3.1, 0.7 },
				{ 2.9, 0.2, 0.7 },
				{ -1.4, 2.7, 0.5 },
			}
		do
			mud:Add(
				Shape.ball(Vector3.new(at[3], at[3] * 0.8, at[3]), 2):Soft(180):Paint(0xB97C58),
				at[1],
				0.22,
				at[2]
			)
			mud:Add(
				Bits.disc(Shape, at[3] * 0.26, at[3] * 0.18, WHITE, 8):Turn(-40, -20, 20),
				at[1] - at[3] * 0.18,
				0.22 + at[3] * 0.3,
				at[2] + at[3] * 0.24
			)
		end
		-- A hippo in a towel, slices of cucumber on her eyes.
		local hippo = Shape.puff(
			{ { 0, 1, 0, 1.3 }, { 0, 0.62, 1.05, 1.02 } },
			{ detail = 4, blend = 0.3, colour = 0xC79BE8 }
		)
		local on = Shape.new()
		for _, side in { -1, 1 } do
			local slice = Shape.lathe(
				{ { 0, 0.07 }, { 0.4, 0.07 }, { 0.46, 0 }, { 0.4, -0.07 }, { 0, -0.07 } },
				{ sides = 18, colour = 0x5FB03A }
			):Turn(90, 0, 0)
			slice:Add(Bits.disc(Shape, 0.74, 0.74, 0xD9F7A8, 18), 0, 0, 0.08)
			for k = 0, 4 do
				slice:Add(
					Bits.disc(Shape, 0.09, 0.17, 0x8FCB5A, 6):Turn(0, 0, k * 72),
					-math.sin(math.rad(k * 72)) * 0.2,
					math.cos(math.rad(k * 72)) * 0.2,
					0.1
				)
			end
			Bits.on(hippo, slice, side * 0.5, 1.45, on, 0.1, true)
			Bits.on(hippo, Bits.disc(Shape, 0.2, 0.26, 0x7A4FA8, 10), side * 0.34, 0.92, on, 0.03)
			Bits.on(hippo, dome(Shape, 0.5, 0.34, 0.08, PINK, 12), side * 0.78, 0.62, on, 0, true)
			on:Add(
				Shape.ball(Vector3.new(0.5, 0.55, 0.3), 2):Soft(180):Paint(0xC79BE8):Turn(0, 0, side * -30),
				side * 1.1,
				1.75,
				-0.1
			)
		end
		Bits.on(
			hippo,
			line(
				Shape,
				{ { -0.62, 0.12 }, { -0.35, -0.06 }, { 0, -0.12 }, { 0.35, -0.06 }, { 0.62, 0.12 } },
				0.06
			),
			0,
			0.42,
			on,
			0.03
		)
		-- The towel is wound up like an ice cream.
		on:Add(
			open(
				Shape,
				{ { 0.95, 0 }, { 1.1, 0.22 }, { 0.98, 0.62 }, { 0.6, 1 }, { 0.2, 1.28 }, { 0, 1.34 } },
				0xFFF6EA,
				20,
				1,
				{
					wave = function(a, t)
						return 1 + 0.05 * math.sin(a * 4 + t * 7)
					end,
				}
			):Turn(-8, 0, 7),
			0,
			1.86,
			-0.12
		)
		on:Add(
			roll(
				Shape,
				{ { -1.02, 0, 0.1 }, { -0.4, 0.05, 0.98 }, { 0.45, 0.1, 0.96 }, { 1.05, 0.05, 0.05 } },
				0.17,
				0xFF9FB4,
				7,
				2
			),
			0,
			2,
			-0.1
		)
		mud:Add(shade(make, hippo:Add(on)):Scale(1.22), 0, 0, -2.1)
		mud:Calm(0.5)
		return { make.Craft.piece(mud, "SmoothPlastic", { reflectance = 0.04 }) }
	end)),

	-- A snail so big that her house is a slide. She has a door, and she is at home.
	["clay/decor_snail"] = star(lean(function(make)
		local Shape = make.Shape
		-- The house: one fat roll, wound up to a point.
		local points = {}
		for i = 0, 31 do
			local t = i / 31
			local a = -0.5 + t * 3.2 * 2 * math.pi
			local r = 2.9 * (1 - t) ^ 0.8
			points[i + 1] = { math.cos(a) * r, 1.45 + 6.6 * t ^ 0.92, math.sin(a) * r - 1 }
		end
		local house = Shape.tube(points, function(t)
			return 1.5 - 1.02 * t
		end, { sides = 9, smooth = 0, cap = "round", colour = OCHRE, soft = 180, up = Vector3.new(0, 1, 0) })
		house:Paint(function(_, y)
			return Shape.Colour.mix(0x8E6BE8, 0xFF9AD0, math.clamp((y - 1.2) / 5.5, 0, 1))
		end)
		house:Add(
			open(Shape, { { 2.9, 0.3 }, { 2.4, 4 }, { 1.1, 7 }, { 0, 7.4 } }, 0x6A4AC0, 12, 0),
			0,
			0,
			-1
		)
		-- She herself looks out to the side of the slide.
		local snail = Shape.tube({
			{ 3.4, 0.35, -2.4 },
			{ 1, 0.6, -1 },
			{ -2, 0.75, 0.2 },
			{ -4, 0.95, 1.9 },
			{ -5, 2.1, 2.9 },
			{ -5.2, 3.6, 3.2 },
		}, function(t)
			return 0.35 + 0.75 * math.min(1, t * 2.4)
		end, { sides = 10, smooth = 1, cap = "round", colour = 0xFFD49C, soft = 180 })
		snail:Add(Shape.ball(Vector3.new(2.9, 2.5, 2.6), 4):Paint(0xFFD49C), -5.2, 4.1, 3.35)
		house:Add(snail)
		local on = Shape.new()
		-- The slide: a gutter with a rolled edge.
		local gutter = Shape.sheet(2, 20, {
			cells = { 5, 24 },
			thick = 0.45,
			colour = TEAL,
			at = function(u, v)
				local a = 1.2 + v * 1.62 * math.pi
				local ends = math.clamp(math.min(1, v / 0.05, (1 - v) / 0.05), 0, 1)
				local out = 1.4 + 2.6 * math.min(1, v * 1.3) + u * (2.1 + 0.4 * math.sqrt(ends))
				return math.sin(a) * out,
					6.7 * (1 - v) ^ 1.1 + 0.4 + 0.95 * math.max(0, 2 * u - 1) ^ 2 * (0.4 + 0.6 * ends),
					math.cos(a) * out - 1
			end,
		}):Soft(180)
		gutter:Split(function(x, _, z)
			return math.sin(math.atan2(z + 1, x) * 16) - 0.55
		end, 0x6FE0CC)
		local rail = {}
		for i = 0, 18 do
			local v = 0.02 + 0.95 * i / 18
			local a = 1.2 + v * 1.62 * math.pi
			local out = 1.4 + 2.6 * math.min(1, v * 1.3) + 2.5
			rail[i + 1] = { math.sin(a) * out, 6.7 * (1 - v) ^ 1.1 + 1.55, math.cos(a) * out - 1 }
		end
		on:Add(roll(Shape, rail, 0.2, CREAM, 5, 0))
		-- Eyes on stalks, a big smile.
		local head = Shape.ball(Vector3.new(2.9, 2.5, 2.6), 4):Move(-5.2, 4.1, 3.35)
		for _, side in { -1, 1 } do
			on:Add(roll(Shape, {
				{ -5.2 + side * 0.55, 5, 3.5 },
				{ -5.2 + side * 0.85, 5.7, 3.6 },
				{ -5.2 + side * 0.9, 6.3, 3.6 },
			}, 0.24, 0xFFD49C, 7, 1))
			on:Add(Shape.ball(1.5, 3):Paint(0xFFD49C), -5.2 + side * 0.92, 6.55, 3.6)
			on:Add(
				eye(
					Shape,
					1.35,
					{ look = { -side * 0.2 + 0.5, 0.1 }, lid = 0xF0A070, heavy = 0.15, iris = 0x3E8E5A }
				),
				-5.2 + side * 0.92,
				6.55,
				4.02
			)
			Bits.on(head, dome(Shape, 0.8, 0.55, 0.12, PINK, 14), -5.2 + side * 0.95, 3.9, on, 0, true)
		end
		Bits.on(head, mouth(Shape, 1.15, 0.72, { teeth = { 0.02 } }), -5.2, 4.2, on, 0.08, true)
		-- A scarf; her tail has a bow of its own.
		on:Add(
			Shape.tube(
				ring(18, 1.12, true),
				0.3,
				{ closed = true, smooth = 0, sides = 6, colour = RED, soft = 180 }
			)
				:Turn(16, 0, 0),
			-5.12,
			2.75,
			3.1
		)
		on:Add(Shape.ball(Vector3.new(0.6, 1.4, 0.35), 3):Paint(RED):Turn(0, 0, 14), -4.55, 2.05, 4.25)
		-- The door, a bell, a mat; a window with its light on.
		local door = Shape.new()
		door:Add(Bits.arch(Shape, 1.9, 2.5, 0.4, CREAM))
		door:Add(Bits.arch(Shape, 1.45, 2.2, 0.3, NIGHT), 0, 0, 0.14)
		door:Add(Bits.disc(Shape, 0.5, 0.5, 0xFFE27A, 14), 0, 1.5, 0.31)
		door:Add(Shape.ball(0.24, 2):Paint(OCHRE), 0.45, 0.95, 0.34)
		door:Add(
			Shape.box(Vector3.new(1.9, 0.14, 0.9), { round = 0.06, steps = 1, colour = 0xD96A3F }),
			0,
			0.08,
			0.85
		)
		on:Add(door:Turn(0, 58, 0), 3.35, 0, 1.25)
		-- Buttons of clay pressed into the roll.
		for i = 0, 9 do
			local t = 0.02 + i * 0.066
			local a = -0.5 + t * 3.2 * 2 * math.pi
			local r = 2.9 * (1 - t) ^ 0.8 + (1.5 - 1.02 * t) * 0.93
			on:Add(
				dome(Shape, 0.95 - 0.5 * t, 0.95 - 0.5 * t, 0.16, if i % 2 == 0 then OCHRE else CREAM, 12):Turn(
					0,
					90 - math.deg(a),
					0
				),
				math.cos(a) * r,
				1.45 + 6.6 * t ^ 0.92,
				math.sin(a) * r - 1
			)
		end
		-- A chimney on a snail.
		on:Add(
			open(Shape, { { 0.3, 0 }, { 0.34, 0.9 }, { 0.46, 0.95 }, { 0.46, 1.2 }, { 0, 1.15 } }, RED, 12, 0):Turn(
				0,
				0,
				-10
			),
			0.55,
			7.7,
			-1.1
		)
		shade(make, on)
		return clay(
			make,
			house,
			on:Add(shade(make, gutter):Calm(0.92)),
			{ unit = 7, marks = 1, streaks = 0, seed = 5, fine = 0.8, lumps = 0.004 }
		)
	end)),

	-- A triceratops on rockers. She has been a rocking horse in her dreams.
	["clay/decor_rocker"] = star(lean(function(make)
		local Shape = make.Shape
		local dino = Shape.puff(
			{ { 0, 3.35, -1.1, 1.75 }, { 0, 3.3, 0.7, 1.55 } },
			{ detail = 5, blend = 0.3, colour = TEAL }
		)
		dino:Split(function(_, y, z)
			return 2.55 + 0.1 * z - y
		end, 0xBFF2E2)
		local head = Shape.puff(
			{ { 0, 4.05, 2.6, 1.5 }, { 0, 3.5, 3.5, 1.02 } },
			{ detail = 5, blend = 0.3, colour = 0x3FCBB8 }
		)
		dino:Add(head:Clone())
		dino:Add(roll(Shape, { { 0, 3.3, -2.2 }, { 0, 3.5, -3.7 }, { 0, 4.5, -4.8 } }, function(t)
			return 0.75 - 0.5 * t
		end, TEAL, 9, 3))
		local on = Shape.new()
		-- The frill: a plate with a wavy edge and a pearl on every wave.
		local frill = Shape.lathe(
			{ { 0, 0.15 }, { 1.7, 0.3 }, { 2.3, 0.62 }, { 2.42, 0.42 }, { 2.1, 0.05 }, { 0, -0.2 } },
			{
				sides = 27,
				smooth = 0,
				colour = 0xFF9A5A,
				soft = 90,
				wave = function(a)
					return 1 + 0.06 * math.cos(a * 9)
				end,
			}
		)
		frill:Split(function(x, y, z)
			local r = math.sqrt(x * x + z * z)
			return if y > 0 then 1.78 + 0.1 * math.cos(math.atan2(z, x) * 9) - r else -1
		end, OCHRE)
		around(9, function(a)
			frill:Add(
				Shape.ball(0.55, 2):Soft(180):Paint(CREAM),
				math.cos(a) * 2.38,
				0.52,
				math.sin(a) * 2.38
			)
		end)
		on:Add(frill:Turn(70, 0, 0), 0, 4.75, 1.8)
		face(Shape, head, on, 0, 4.3, 0.98, {
			look = { 0, 0.2 },
			mood = "none",
			drop = -9,
			cheeks = false,
			apart = 0.78,
			lid = 0x1C8F84,
			iris = 0xB5703F,
		})
		Bits.on(head, mouth(Shape, 1.15, 0.55, { teeth = { -0.24, 0.24 } }), 0, 3.32, on, 0.08, true)
		for _, side in { -1, 1 } do
			Bits.on(head, dome(Shape, 0.55, 0.4, 0.1, PINK, 12), side * 0.98, 3.55, on, 0, true)
			Bits.on(head, Bits.disc(Shape, 0.16, 0.2, 0x146B66, 8), side * 0.24, 3.78, on, 0.03)
			local horn = Shape.lathe(
				{ { 0, 1.75 }, { 0.16, 1.2 }, { 0.34, 0.2 }, { 0.38, -0.3 }, { 0, -0.3 } },
				{ sides = 10, smooth = 0, colour = CREAM }
			)
			horn:Split(function(_, y)
				return math.sin(y * 7) - 0.45
			end, 0xE8B98A)
			-- Somebody has hung a doughnut on one.
			if side == 1 then
				horn:Add(
					Shape.tube(
						ring(16, 0.42, true, 0.62),
						0.24,
						{ closed = true, smooth = 0, sides = 6, colour = PINK, soft = 180 }
					):Turn(0, 0, 8)
				)
				for k = 0, 4 do
					horn:Add(
						Shape.box(
							Vector3.new(0.17, 0.06, 0.06),
							{ colour = ({ WHITE, OCHRE, NIGHT })[k % 3 + 1] }
						)
							:Turn(0, k * 50, 0),
						math.cos(k * 1.3) * 0.44,
						0.87,
						math.sin(k * 1.3) * 0.44
					)
				end
			end
			on:Add(horn:Turn(44, 0, side * -10), side * 0.72, 4.95, 3.2)
			-- Legs with toes, on the runners.
			for _, z in { -1.9, 1 } do
				on:Add(
					roll(
						Shape,
						{ { side * 0.95, 2.6, z }, { side * 1.4, 1.6, z }, { side * 1.5, 0.75, z + 0.1 } },
						0.62,
						TEAL,
						8,
						1
					)
				)
				for k = -1, 1 do
					on:Add(
						Shape.ball(Vector3.new(0.32, 0.3, 0.28), 1):Soft(180):Paint(CREAM),
						side * 1.5 + k * 0.33,
						0.62,
						z + 0.66 - 0.08 * k * k
					)
				end
			end
			local runner = {}
			for i = 0, 12 do
				local t = i / 12
				local z = -4.2 + 7.8 * t
				runner[i + 1] = { side * 1.5, 0.28 + 1.5 * math.abs(2 * t - 1) ^ 2.6, z }
			end
			on:Add(roll(Shape, runner, 0.3, RED, 7, 0))
			for _, z in { -4.15, 3.55 } do
				on:Add(Shape.ball(0.85, 2):Soft(180):Paint(OCHRE), side * 1.5, 1.86, z)
			end
			-- Spots.
			for _, at in { { 3.9, -0.2, 0.62 }, { 3.1, -1.3, 0.75 }, { 4.1, -1.9, 0.5 } } do
				on:Add(
					dome(Shape, at[3], at[3], 0.12, 0x1C8F84, 12):Turn(0, side * 90, 0):Turn(0, 0, side * 14),
					side * (1.62 - 0.1 * math.abs(at[2] + 0.8) - 0.18 * math.max(0, at[1] - 3.4)),
					at[1],
					at[2]
				)
			end
		end
		on:Add(
			Shape.lathe(
				{ { 0, 1.05 }, { 0.2, 0.5 }, { 0.36, 0 }, { 0, -0.2 } },
				{ sides = 10, smooth = 1, colour = CREAM }
			):Turn(40, 0, 0),
			0,
			4.12,
			4.25
		)
		-- A saddle blanket with a fringe.
		local saddle = Shape.sheet(3.2, 2.2, {
			cells = { 7, 2 },
			thick = 0.22,
			colour = RED,
			at = function(u, v)
				local a = (u - 0.5) * 2.3
				return math.sin(a) * 1.92, 3.32 + math.cos(a) * 1.92 + 0.12 * (2 * v - 1) ^ 2, -1.85 + 2.1 * v
			end,
		}):Soft(120)
		saddle:Split(function(_, _, z)
			return math.abs(z + 0.8) - 0.72
		end, OCHRE)
		on:Add(saddle)
		return clay(
			make,
			dino,
			shade(make, on),
			{ second = 0x7FE8D6, unit = 6, marks = 2, fine = 0.8, seed = 6, streaks = 0.12 }
		)
	end)),

	-- A lump that makes a clay copy of whoever stands in front of it, and always gets one thing wrong.
	["clay/decor_lump"] = star(function(make)
		local Shape = make.Shape
		local stand = open(Shape, {
			{ 3, 0 },
			{ 3.35, 0.35 },
			{ 3.2, 0.75 },
			{ 2.6, 0.95 },
			{ 2.55, 1.1 },
			{ 2.75, 1.25 },
			{ 2.65, 1.4 },
			{ 0, 1.4 },
		}, OCHRE, 30, 0)
		stand:Split(function(_, y)
			return y - 1.02
		end, 0xFF9A5A)
		local on = Shape.new()
		around(12, function(a, i)
			on:Add(
				dome(Shape, 0.52, 0.42, 0.12, if i % 2 == 0 then TEAL else CREAM, 12):Turn(
					0,
					90 - math.deg(a),
					0
				),
				math.cos(a) * 3.32,
				0.38,
				math.sin(a) * 3.32
			)
		end)
		-- Tools in a cup with a face of its own.
		local cup = open(
			Shape,
			{ { 0.6, 0 }, { 0.76, 0.3 }, { 0.72, 0.95 }, { 0.8, 1.15 }, { 0.66, 1.1 }, { 0, 0.9 } },
			TEAL,
			18,
			1
		)
		face(Shape, cup:Clone(), cup, 0, 0.66, 0.36, { sleep = true, mood = "smile" })
		cup:Add(roll(Shape, { { -0.2, 0.8, 0 }, { -0.55, 2.5, -0.1 } }, 0.09, CREAM, 6, 0))
		cup:Add(
			Shape.tube(ring(10, 0.2), 0.05, { closed = true, smooth = 0, sides = 4, colour = NIGHT }),
			-0.6,
			2.72,
			-0.1
		)
		cup:Add(roll(Shape, { { 0.15, 0.8, 0 }, { 0.42, 2.1, 0 } }, 0.1, RED, 6, 0))
		cup:Add(
			Shape.ball(Vector3.new(0.34, 0.75, 0.16), 2):Soft(180):Paint(0xD8D8E4):Turn(0, 0, -12),
			0.5,
			2.45,
			0
		)
		cup:Add(roll(Shape, { { 0.05, 0.8, -0.25 }, { 0.05, 1.9, -0.4 } }, 0.08, OCHRE, 6, 0))
		on:Add(cup:Turn(0, 18, 0), 3.55, 0, 1.7)
		-- The picture it works from: that is you. It has given you three eyes.
		local easel = Shape.new()
		for _, side in { -1, 1 } do
			easel:Add(
				roll(Shape, { { side * 0.95, 0, 0.2 }, { side * 0.35, 3.4, -0.35 } }, 0.11, BROWN, 6, 0)
			)
		end
		local sheet = Shape.box(Vector3.new(1.9, 2.1, 0.12), { round = 0.05, steps = 1, colour = 0xFFF6EA })
		sheet:Add(Shape.box(Vector3.new(0.6, 0.6, 0.08), { colour = 0xFFD23F }), 0, 0.4, 0.08)
		sheet:Add(Shape.box(Vector3.new(0.95, 0.62, 0.08), { colour = NIGHT }), 0, -0.24, 0.08)
		sheet:Add(Shape.box(Vector3.new(0.7, 0.4, 0.08), { colour = GREEN }), 0, -0.72, 0.08)
		for k = -1, 1 do
			sheet:Add(Bits.disc(Shape, 0.12, 0.15, INK, 8), k * 0.18, 0.46, 0.14)
		end
		sheet:Add(line(Shape, { { -0.14, 0 }, { 0, -0.07 }, { 0.14, 0 } }, 0.03), 0, 0.28, 0.14)
		easel:Add(sheet:Turn(-9, 0, 0), 0, 1.95, 0.05)
		easel:Add(
			Shape.box(Vector3.new(2.1, 0.14, 0.34), { round = 0.05, steps = 1, colour = BROWN }),
			0,
			0.88,
			0.22
		)
		on:Add(easel:Turn(0, 32, 0), -3.45, 0, 0.9)
		return clay(
			make,
			stand,
			shade(make, on),
			{ second = 0xFFD98A, unit = 5, seed = 2, marks = 2, streaks = 0.12 }
		)
	end),
	["clay/decor_lump_clay"] = star(lean(function(make)
		local Shape = make.Shape
		local tone = 0xF7B8A0
		local lump = Shape.puff(
			{ { 0, 1.15, 0, 1.7 }, { 0.15, 2.55, 0, 1.4 }, { -1, 0.6, 0.35, 0.85 }, { 1.05, 0.5, 0.3, 0.8 } },
			{ detail = 5, blend = 0.3, centre = { 0, 1.6, 0 }, colour = tone }
		)
		lump:Split(function(x, y)
			return 1.2 + 0.18 * math.sin(x * 3) - y
		end, 0xFFD6BE)
		lump:Flat(0)
		local on = Shape.new()
		face(Shape, lump, on, 0.12, 2.55, 1.2, {
			look = { -0.4, 0.8 },
			one = { size = 0.72, look = { -0.4, 0.8 }, iris = 0x4F86E0 },
			iris = 0x4F86E0,
			mood = "tongue",
			wide = 1,
			drop = 0.78,
			brow = false,
			hair = BROWN,
		})
		-- It has the arms right. Nearly.
		on:Add(
			roll(Shape, { { -1.35, 1.5, 0.2 }, { -2.2, 1.8, 0.4 }, { -2.35, 2.7, 0.5 } }, 0.36, tone, 8, 1)
		)
		on:Add(roll(Shape, { { 1.4, 1.4, 0.3 }, { 2, 0.95, 0.7 }, { 1.55, 0.55, 1.2 } }, 0.34, tone, 8, 1))
		for k = -1, 1 do
			on:Add(
				Shape.ball(Vector3.new(0.3, 0.55, 0.3), 1):Soft(180):Paint(tone):Turn(0, 0, k * -26),
				-2.35 + k * 0.24,
				3.12 - 0.08 * k * k,
				0.52
			)
		end
		-- An ear on the top of its head, and your hat on it.
		on:Add(Shape.ball(Vector3.new(0.62, 0.78, 0.4), 3):Paint(tone), -0.72, 3.9, 0.1)
		on:Add(dome(Shape, 0.34, 0.46, 0.06, 0xE8907A, 10), -0.72, 3.92, 0.28)
		local cap = open(Shape, { { 0.92, 0 }, { 0.95, 0.3 }, { 0.7, 0.68 }, { 0, 0.85 } }, RED, 20, 1)
		cap:Add(Shape.ball(Vector3.new(1.35, 0.16, 1.1), 3):Paint(0xC24A2C), 0, 0.06, 0.95)
		cap:Add(Shape.ball(0.24, 2):Paint(OCHRE), 0, 0.86, 0)
		on:Add(cap:Turn(-8, 24, -18), 0.62, 3.62, 0)
		return clay(make, lump, shade(make, on), { second = 0xFF9A8A, marks = 4, unit = 4, seed = 9 })
	end)),

	-- A cactus strung like a harp. It plays with its eyes closed.
	["clay/decor_harp"] = star(function(make)
		local Shape = make.Shape
		local dark = 0x5FA63A
		-- The trunk has ribs like a pumpkin.
		local cactus = open(
				Shape,
				{
					{ 1, 1.2 },
					{ 1.2, 2.4 },
					{ 1.24, 4.2 },
					{ 1.2, 6 },
					{ 1.02, 7.3 },
					{ 0.6, 8.05 },
					{ 0, 8.3 },
				},
				GREEN,
				32,
				0,
				{
					wave = function(a)
						return 1 + 0.055 * math.cos(a * 8)
					end,
				}
			)
			:Soft(120)
			:Turn(0, 11, 0)
			:Move(-2.35, 0, 0)
		cactus:Split(function(x, _, z)
			return -0.55 - math.cos((math.atan2(z, x + 2.35) + math.rad(11)) * 8)
		end, dark)
		local body = cactus:Clone()
		local arm = function(points)
			cactus:Add(roll(Shape, points, function(t)
				return 0.72 - 0.1 * math.sin(t * math.pi)
			end, GREEN, 10, 2))
		end
		arm({ { -1.9, 6.6, 0 }, { -0.4, 7.7, 0 }, { 1.4, 7.75, 0 }, { 2.8, 6.95, 0 }, { 3.15, 5.7, 0 } })
		arm({ { -2.2, 1.6, 0 }, { 0.2, 1.05, 0 }, { 2, 1.3, 0 }, { 3, 2.2, 0 }, { 3.15, 3.4, 0 } })
		local on = Shape.new()
		face(
			Shape,
			body,
			on,
			-2.35,
			5,
			1.05,
			{ sleep = true, mood = "o", wide = 1, drop = 0.7, brow = -18, hair = 0x2F6B2A, apart = 0.56 }
		)
		-- Flowers where it is happiest.
		local function bloom(size, colour)
			local out = Shape.new()
			around(6, function(a)
				out:Add(
					Shape.ball(Vector3.new(size * 0.52, size * 0.2, size * 0.36), if size > 1.5 then 2 else 1)
						:Soft(180)
						:Paint(colour)
						:Turn(0, 0, 24)
						:Move(size * 0.34, 0.06 * size, 0)
						:Turn(0, math.deg(a), 0)
				)
			end)
			return out:Add(
				Shape.ball(Vector3.new(size * 0.36, size * 0.24, size * 0.36), 1):Soft(180):Paint(OCHRE),
				0,
				size * 0.1,
				0
			)
		end
		on:Add(bloom(1.9, 0xFF6FA0):Turn(0, 20, 8), -2.3, 8.3, 0)
		on:Add(bloom(1.1, OCHRE):Turn(40, 0, -20), 1.9, 8.15, 0.35)
		on:Add(bloom(0.95, 0xFF6FA0):Turn(0, 0, -10), 3.15, 4.15, 0)
		-- Thorns: three rolls crossed, like stitches.
		for _, at in { { -2.95, 2.9 }, { -1.75, 3.1 }, { -2.35, 2.3 }, { -2.75, 6.6 }, { -1.9, 7 } } do
			local spike = Shape.new()
			for k = 0, 2 do
				spike:Add(
					Shape.tube(
						{ { -0.17, 0, 0 }, { 0, 0, 0.12 }, { 0.17, 0, 0 } },
						0.04,
						{ sides = 3, smooth = 0, colour = CREAM }
					):Turn(0, 0, k * 60)
				)
			end
			Bits.on(body, spike, at[1], at[2], on, 0.02, true)
		end
		-- Pegs for the strings.
		for i, x in { -1, 0, 1, 2 } do
			for k, y in { ({ 6.75, 7.12, 7.15, 6.85 })[i], ({ 2.05, 1.72, 1.7, 1.95 })[i] } do
				on:Add(Shape.ball(0.42, 1):Soft(180):Paint(if k == 1 then OCHRE else RED), x, y, 0.1)
			end
		end
		-- A painted pot, and a small one that has heard enough.
		local pot = open(Shape, {
			{ 1.55, 0 },
			{ 1.95, 0.5 },
			{ 2.15, 1.35 },
			{ 2.35, 1.4 },
			{ 2.4, 1.85 },
			{ 2.1, 1.85 },
			{ 1.9, 1.6 },
			{ 0, 1.6 },
		}, RED, 28, 0)
		local wave = {}
		for i = 0, 27 do
			local a = i / 28 * 2 * math.pi
			local up = i % 2
			wave[i + 1] =
				{ math.cos(a) * (1.86 + 0.13 * up), 0.55 + 0.42 * up, math.sin(a) * (1.86 + 0.13 * up) }
		end
		on:Add(Shape.tube(wave, 0.1, { closed = true, smooth = 0, sides = 4, colour = CREAM }), -2.35, 0, 0)
		cactus:Add(pot, -2.35, 0, 0)
		local small = Shape.ball(Vector3.new(0.95, 1.15, 0.95), 2):Soft(180):Paint(0xA6DD6A)
		face(Shape, small:Clone(), small, 0, 0.14, 0.32, { mood = "grump", brow = 18, cheeks = false })
		for _, side in { -1, 1 } do
			small:Add(
				roll(
					Shape,
					{ { side * 0.42, -0.15, 0.1 }, { side * 0.7, 0, 0.1 }, { side * 0.52, 0.25, 0.1 } },
					0.13,
					0xA6DD6A,
					6,
					2
				)
			)
		end
		on:Add(small:Turn(0, 14, 0), -0.95, 2.15, 1.15)
		return clay(
			make,
			cactus,
			shade(make, on),
			{ second = 0xB6E87A, streaks = 0, unit = 6, marks = 2, fine = 0.6, seed = 4 }
		)
	end),
	["clay/decor_string"] = function(make)
		-- One string, its middle at the origin, four studs long.
		return {
			make.Craft.piece(
				Bits.post(make.Shape, { 0, -2, 0 }, { 0, 2, 0 }, 0.075, 0xFFF0C0, 6),
				"SmoothPlastic",
				{ reflectance = 0.1 }
			),
		}
	end,

	-- A bed of earth. Worms look out, say something, and are gone.
	["clay/decor_worms"] = star(lean(function(make)
		local Shape = make.Shape
		local bed = Shape.box(
			Vector3.new(9, 1.4, 5),
			{ round = 0.55, steps = 2, cells = 1, bulge = 0.08, colour = OCHRE }
		):Move(0, 0.65, 0)
		bed:Split(function(_, y)
			return y - 1.08
		end, 0xFF9A5A)
		local on = Shape.new()
		local soil = Shape.sheet(7.9, 3.9, {
			cells = { 8, 4 },
			thick = 0.3,
			colour = 0x8A5236,
			at = function(u, v)
				local x, z = (u - 0.5) * 7.9, (v - 0.5) * 3.9
				return x, 1.56 + 0.07 * math.sin(x * 2.2) * math.cos(z * 1.9), z
			end,
		}):Soft(180)
		on:Add(soil)
		for _, at in { { -2.6, 0.7 }, { 0, -0.6 }, { 2.6, 0.7 } } do
			on:Add(
				open(
					Shape,
					{ { 1.25, 0 }, { 1.05, 0.24 }, { 0.78, 0.34 }, { 0.62, 0.22 } },
					0xB0714C,
					16,
					0,
					{
						wave = function(a)
							return 1 + 0.05 * math.sin(a * 5 + at[1])
						end,
					}
				),
				at[1],
				1.54,
				at[2]
			)
			on:Add(Bits.disc(Shape, 1.3, 1.3, INK, 14):Turn(-90, 0, 0), at[1], 1.76, at[2])
		end
		-- Beads on the wall, and the name of the place.
		for _, x in { -3.6, -2.5, 2.5, 3.6 } do
			on:Add(dome(Shape, 0.6, 0.6, 0.18, if math.abs(x) > 3 then TEAL else CREAM, 12), x, 0.55, 2.52)
		end
		local sign = Shape.box(Vector3.new(2.7, 0.92, 0.2), { round = 0.09, steps = 1, colour = CREAM })
		sign:Add(
			roll(Shape, {
				{ -0.95, -0.02, 0 },
				{ -0.6, 0.2, 0 },
				{ -0.2, -0.16, 0 },
				{ 0.2, 0.18, 0 },
				{ 0.55, -0.06, 0 },
			}, 0.13, PINK, 6, 3),
			0,
			0,
			0.14
		)
		sign:Add(Shape.ball(0.36, 2):Soft(180):Paint(PINK), 0.72, 0.02, 0.16)
		sign:Add(Bits.disc(Shape, 0.09, 0.12, INK, 6), 0.76, 0.06, 0.36)
		sign:Add(
			roll(Shape, { { 0, 0.2, 0 }, { 0.12, 0, 0 }, { 0, -0.2, 0 } }, 0.05, RED, 4, 2),
			1.08,
			0.02,
			0.12
		)
		on:Add(sign:Turn(-4, 0, -3), 0, 0.62, 2.56)
		-- What grows here: a carrot, a radish with a face, mushrooms.
		local function leaves(into, x, y, z, tall, count)
			for k = 1, count do
				local a = k * 2.4
				into:Add(
					Shape.slab(
						Shape.Outline.leaf(tall, tall * 0.42, 5),
						0.13,
						{ round = 0.05, steps = 1, colour = if k % 2 == 0 then GREEN else 0x5FA63A }
					)
						:Move(0, tall * 0.42, 0)
						:Turn(26, 0, 0)
						:Turn(0, math.deg(a), 0),
					x,
					y,
					z
				)
			end
		end
		local radish = Shape.ball(Vector3.new(1.35, 1.2, 1.3), 3):Paint(0xFF5A8A)
		radish:Split(function(_, y)
			return -0.2 - y
		end, 0xFFF0F2)
		face(
			Shape,
			radish:Clone(),
			radish,
			0,
			0.12,
			0.42,
			{ happy = true, mood = "smile", cheeks = 0xFFB0C8 }
		)
		on:Add(radish, 1.35, 1.75, 1.35)
		leaves(on, 1.35, 2.25, 1.3, 1.15, 4)
		on:Add(
			open(Shape, { { 0.42, -0.1 }, { 0.5, 0.35 }, { 0.2, 0.55 }, { 0, 0.55 } }, 0xFF8A3E, 12, 1),
			-1.4,
			1.45,
			1.35
		)
		leaves(on, -1.4, 1.95, 1.35, 1.1, 4)
		for i, at in { { -3.5, -1.2, 1.25 }, { 3.35, -1.25, 1.05 }, { -2.5, -1.5, 0.7 } } do
			local cap = Shape.new()
			cap:Add(open(Shape, { { 0.24, 0 }, { 0.2, 0.55 }, { 0.3, 0.85 } }, CREAM, 9, 0))
			cap:Add(
				open(
					Shape,
					{ { 0.35, 0.78 }, { 0.82, 0.74 }, { 0.84, 0.92 }, { 0.55, 1.32 }, { 0, 1.46 } },
					if i % 2 == 1 then RED else TEAL,
					16,
					0
				)
			)
			for k = 0, 3 do
				local a = k * 1.7 + i
				cap:Add(
					dome(Shape, 0.28, 0.28, 0.07, CREAM, 6):Turn(-52, 0, 0):Turn(0, math.deg(a), 0),
					math.sin(a) * 0.6,
					1.16,
					math.cos(a) * 0.6
				)
			end
			on:Add(cap:Scale(at[3]), at[1], 1.4, at[2])
		end
		return clay(make, bed, shade(make, on), { second = 0xFFD98A, unit = 5, marks = 3, seed = 6 })
	end)),
	["clay/decor_worm"] = lean(function(make)
		-- Stands on the origin.
		local Shape = make.Shape
		local worm = Shape.tube(
			{ { 0, -1.6, 0 }, { 0.1, -0.4, 0 }, { 0.05, 0.8, 0 }, { 0, 1.7, 0.05 }, { 0, 2.35, 0.12 } },
			function(t)
				return 0.52 + 0.06 * math.sin(t * 34) * (1 - t) + 0.2 * t ^ 3
			end,
			{ sides = 13, smooth = 3, cap = "round", colour = 0xFF9FB0 }
		)
		worm:Split(function(_, y)
			return 0.22 - math.abs(y - 0.55)
		end, 0xFF7088)
		local on = Shape.new()
		face(Shape, worm, on, 0, 2.3, 0.78, {
			look = { 0, 0.3 },
			mood = "laugh",
			teeth = { 0 },
			wide = 0.95,
			drop = 0.6,
			apart = 0.5,
			cheeks = 0xFF6F8C,
			iris = 0x4F86E0,
		})
		-- One hair, combed.
		on:Add(roll(Shape, { { 0, 2.95, 0.1 }, { 0.05, 3.3, 0.1 }, { 0.35, 3.35, 0.15 } }, 0.05, INK, 5, 3))
		on:Add(Bits.bow(Shape, 0.95, NIGHT), 0, 1.22, 0.62)
		return clay(make, worm, shade(make, on), { second = 0xFFC2CC, marks = 0, unit = 2.5, streaks = 0.15 })
	end),
}
