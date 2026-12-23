-- Decor of Foil Fair: blown-up foil, lamps, a fairground that is always open. What each does: src/client/Acts/foil.luau.
-- The mirror look is made here (skin): one clean horizon in the deep tone of the same colour, a window of light, no stains.
local Bits = require(script.Parent.Parent.Bits)

local PINK, GOLD, SILVER, CYAN, GREEN, VIOLET = 0xFF6AB0, 0xFFC638, 0xE6EDFA, 0x3FD2FF, 0x4BEBA2, 0xA874FF
local RED, WHITE, ORANGE, INK, CREAM = 0xFF6470, 0xFFFFFF, 0xFFA544, Bits.INK, Bits.CREAM
local WARM, NIGHT, DUCK = 0xFFD966, 0x2A1C6E, 0xFFE83D
local FRAME = 0x6A2CE2 -- the ferris wheel: one strong colour, so that its cars are what is colourful

-- What each colour turns to in the dark line of the mirrored horizon: its own deep tone, never grey or brown.
local DEEP = {
	[PINK] = 0xE83A9A,
	[GOLD] = 0xFFB032,
	[DUCK] = 0xFFC93A,
	[SILVER] = 0x8F9FD6,
	[CYAN] = 0x1779E6,
	[GREEN] = 0x0E9E92,
	[VIOLET] = 0x5A2FD6,
	[RED] = 0xC41650,
	[WHITE] = 0xB4BCEB,
	[ORANGE] = 0xE0541C,
	[FRAME] = 0x4313B4,
}

local open, pot = Bits.open, Bits.pot

-- More than 2,500 triangles: the stars of the fair.
local function star(make)
	return { landmark = true, make = make }
end

-- A window of light where a body looks up to the front left: an oval and a dot, lying on the skin.
local function window(Shape, body, share, dx, dy)
	local nx, ny, nz = body:Smooth()
	local best, at = -2, 1
	for n = 1, #nx do
		local d = -0.5 * nx[n] + 0.52 * ny[n] + 0.69 * nz[n]
		if d > best then
			best, at = d, n
		end
	end
	local ax, ay, az, bx, by, bz = body:Bounds()
	local size = share * math.min(bx - ax, by - ay, bz - az)
	local light = Bits.disc(Shape, size * 0.56, size, WHITE, 12):Turn(0, 0, -40)
	light:Add(Bits.disc(Shape, size * 0.26, size * 0.28, WHITE, 7), -size * 0.52, -size * 0.52, 0)
	return Bits.on(body, light, body.x[at] + (dx or 0), body.y[at] + (dy or 0), body, 0.03)
end

-- A colour for every triangle by where its middle is: crisp checks and stripes without a cut.
local function facet(shape, fn)
	local f, x, y, z = shape.f, shape.x, shape.y, shape.z
	for t = 1, #f, 3 do
		local a, b, c = f[t], f[t + 1], f[t + 2]
		local tone = fn((x[a] + x[b] + x[c]) / 3, (y[a] + y[b] + y[c]) / 3, (z[a] + z[b] + z[c]) / 3)
		if tone then
			shape.c[t], shape.c[t + 1], shape.c[t + 2] = tone, tone, tone
		end
	end
	return shape
end

-- A little star or heart to stick on, seen from the front only. 60 triangles.
local function sticker(Shape, kind, size, colour, thick)
	local Colour = Shape.Colour
	local out = Shape.new()
	local tone = Colour.of(colour)
	local edge = DEEP[colour] or Colour.dark(tone, 0.25, 0.4)
	local high = thick or size * 0.14
	local middle = out:Vertex(0, 0, high * 1.25)
	local top, foot = {}, {}
	for i = 0, 19 do
		local a = i / 20 * 2 * math.pi
		local x, y
		if kind == "heart" then
			x = size * 0.5 * math.sin(a) ^ 3
			y = size
				* (
					0.4 * math.cos(a)
					- 0.155 * math.cos(2 * a)
					- 0.06 * math.cos(3 * a)
					- 0.03 * math.cos(4 * a)
				)
		else
			local r = size * (0.385 + 0.115 * math.cos(5 * a))
			x, y = math.sin(a) * r, math.cos(a) * r
		end
		top[i + 1] = out:Vertex(x * 0.88, y * 0.88, high)
		foot[i + 1] = out:Vertex(x, y, 0)
	end
	for i = 1, 20 do
		local n = i % 20 + 1
		out:Triangle(middle, top[n], top[i], Colour.mix(tone, WHITE, if i > 12 then 0.4 else 0.12), 0, 0)
		out:Quad(foot[n], foot[i], top[i], top[n], edge, 0, 0)
	end
	return out:Calm(0.7):Minor()
end

-- Light on foil. cut = false: only the soft run of light, for small things; line: where the horizon lies;
-- pale: how white the top gets (0.55);
-- glint = "streak" along a sausage, a number = size of the window of light, false = none.
local function skin(make, shape, options)
	local o = options or {}
	local Colour = make.Shape.Colour
	local mix = Colour.mix
	local function deep(colour)
		return DEEP[colour] or Colour.dark(colour, 0.34, 0.4)
	end
	local function above(_, _, _, nx, ny, nz, colour)
		-- Bright on top, a little deeper on the side away from the light.
		local far = 0.3 * math.clamp(0.55 * nx - 0.45 * nz - 0.2 * ny, 0, 1)
		return mix(
			mix(colour, deep(colour), far),
			WHITE,
			(o.pale or 0.55) * math.clamp((ny - 0.05) / 0.95, 0, 1) ^ 1.3
		)
	end
	local line = o.line or -0.24
	local function below(_, _, _, _, ny, _, colour)
		return mix(deep(colour), mix(colour, 0xFFD9B8, 0.25), 0.8 * math.clamp((line - ny) / 0.7, 0, 1))
	end
	shape:Soft(o.soft or 70)
	if o.cut == false then
		shape:Paint(function(x, y, z, nx, ny, nz, colour)
			if ny > 0 then
				return above(x, y, z, nx, ny, nz, colour)
			end
			return mix(mix(colour, WHITE, 0.1), deep(colour), 0.5 * math.clamp(-ny * 1.6, 0, 1))
		end)
		return shape
	end
	local bright = {}
	if o.glint == "streak" then
		shape:Split(function(_, _, _, nx, ny, nz)
			return -0.55 * nx + 0.42 * ny + 0.72 * nz - 0.955
		end, function(_, _, _, _, _, _, colour)
			local pale = mix(colour, WHITE, 0.78)
			bright[pale] = true
			return pale
		end)
	end
	shape:Split(function(_, _, _, _, ny)
		return ny - line
	end, function(x, y, z, nx, ny, nz, colour)
		return if bright[colour] then colour else above(x, y, z, nx, ny, nz, colour)
	end, function(x, y, z, nx, ny, nz, colour)
		return if bright[colour] then colour else below(x, y, z, nx, ny, nz, colour)
	end)
	if o.glint ~= false and o.glint ~= "streak" then
		window(make.Shape, shape, o.glint or 0.2)
	end
	return shape
end

-- For what is small: a soft run of light, no cuts.
local function tin(make, shape)
	return skin(make, shape, { cut = false, soft = 180 }):Minor()
end

-- The welded edge of a balloon: a thin band, pinched to and fro. steps = { { x, y, z, outwards x, y, z, across x, y, z } }.
local function crimp(Shape, steps, wide, colour, closed)
	local Colour = Shape.Colour
	local pale, dark = Colour.mix(Colour.of(colour), WHITE, 0.5), DEEP[colour] or Colour.dark(colour, 0.25)
	local out = Shape.new()
	local rows = {}
	for i, at in steps do
		local side = if i % 2 == 0 then 1 else -1
		local far, fold = wide * (if side > 0 then 1.05 else 0.88), wide * 0.2 * side
		rows[i] = {
			out:Vertex(at[1] - at[4] * wide * 0.3, at[2] - at[5] * wide * 0.3, at[3] - at[6] * wide * 0.3),
			out:Vertex(
				at[1] + at[4] * far + at[7] * fold,
				at[2] + at[5] * far + at[8] * fold,
				at[3] + at[6] * far + at[9] * fold
			),
		}
	end
	for i = 1, if closed == false then #rows - 1 else #rows do
		local a, b = rows[i], rows[i % #rows + 1]
		local tone = if i % 2 == 0 then pale else Colour.mix(Colour.of(colour), dark, 0.55)
		out:Quad(a[1], b[1], b[2], a[2], tone, 1, 0)
		out:Quad(a[1], a[2], b[2], b[1], tone, 1, 0)
	end
	return out:Minor()
end

-- A crimped edge along the line where a field on the skin of a body is 0.
local function seam(Shape, body, field, wide, colour)
	local out = Shape.new()
	for _, loop in body:Trace(field) do
		local steps = Shape.along(loop, wide * 0.95)
		if #steps < 8 then
			continue
		end
		if loop.closed and #steps % 2 == 1 then
			table.remove(steps)
		end
		for _, at in steps do
			local nx, ny, nz, tx, ty, tz = at[4], at[5], at[6], at[7], at[8], at[9]
			at[7], at[8], at[9] = ny * tz - nz * ty, nz * tx - nx * tz, nx * ty - ny * tx
		end
		out:Add(crimp(Shape, steps, wide, colour, loop.closed))
	end
	return out
end

-- A foil balloon cut from two sheets: a pillow with pleats that run in from its welded edge.
-- outline: { x, y } points; puff: how far it swells to each side. o: step between pleats, rim = width of the edge.
local function pillow(make, outline, puff, colour, options)
	local Shape = make.Shape
	local Colour = Shape.Colour
	local o = options or {}
	local long, count = 0, #outline
	local area = 0
	for i, a in outline do
		local b = outline[i % count + 1]
		long += math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2)
		area += a[1] * b[2] - b[1] * a[2]
	end
	-- Even steps along the outline, an even number of them.
	local many = math.max(8, math.floor(long / (o.step or 0.3) / 2 + 0.5)) * 2
	local line, i, before = {}, 1, 0
	for k = 0, many - 1 do
		local goal = k / many * long
		while true do
			local a, b = outline[i], outline[i % count + 1]
			local part = math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2)
			if before + part >= goal or i == count then
				local t = math.clamp((goal - before) / math.max(part, 1e-6), 0, 1)
				line[k + 1] = { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t }
				break
			end
			before += part
			i += 1
		end
	end
	if area < 0 then
		local turned = {}
		for k = #line, 1, -1 do
			table.insert(turned, line[k])
		end
		line = turned
	end
	local cx, cy = 0, 0
	for _, p in line do
		cx, cy = cx + p[1] / many, cy + p[2] / many
	end
	local body = Shape.new()
	local owner = body:Part("ball")
	local flat = Colour.of(colour)
	local shares = o.rings or { 0, 0.15, 0.55 }
	local pleat = {}
	for _, side in { 1, -1 } do
		local rows = {}
		for r, t in shares do
			rows[r] = {}
			for k, p in line do
				local high = puff * (1 - (1 - t) ^ 2.4) ^ 0.62
				-- Every other pleat lies deeper.
				if r == 2 and k % 2 == 0 then
					high *= 0.72
				end
				local n = body:Vertex(cx + (p[1] - cx) * (1 - t), cy + (p[2] - cy) * (1 - t), side * high)
				rows[r][k] = n
				if r <= 2 then
					pleat[n] = (k % 2 == 0) == (r == 1)
				end
			end
		end
		local peak = body:Vertex(cx, cy, side * puff)
		for r = 2, #rows + 1 do
			local a, b = rows[r - 1], rows[r]
			for k = 1, many do
				local n = k % many + 1
				if not b then
					if side > 0 then
						body:Triangle(a[k], a[n], peak, flat, 0, owner)
					else
						body:Triangle(a[n], a[k], peak, flat, 0, owner)
					end
				elseif side > 0 then
					body:Quad(a[k], a[n], b[n], b[k], flat, 0, owner)
				else
					body:Quad(a[n], a[k], b[k], b[n], flat, 0, owner)
				end
			end
		end
	end
	if o.paint then
		o.paint(body)
	end
	skin(make, body, { soft = 100, glint = false, line = o.line })
	-- The pleats: light and deep in turn, gone a little way in.
	local dark = DEEP[colour] or Colour.dark(flat, 0.3)
	for at, n in body.f do
		if pleat[n] == true then
			body.c[at] = Colour.mix(body.c[at], WHITE, 0.38)
		elseif pleat[n] == false then
			body.c[at] = Colour.mix(body.c[at], dark, 0.5)
		end
	end
	if o.rim ~= 0 then
		local steps = {}
		for k, p in line do
			local a, b = line[(k - 2) % many + 1], line[k % many + 1]
			local dx, dy = b[1] - a[1], b[2] - a[2]
			local far = math.max(math.sqrt(dx * dx + dy * dy), 1e-6)
			steps[k] = { p[1], p[2], 0, dy / far, -dx / far, 0, 0, 0, 1 }
		end
		body:Add(crimp(Shape, steps, o.rim or 0.2, colour))
	end
	return body
end

local function starline(size)
	local line = {}
	for i = 0, 59 do
		local a = i / 60 * 2 * math.pi + math.pi / 2
		local r = size
			* (0.385 + 0.105 * math.cos(5 * (a - math.pi / 2)) + 0.012 * math.cos(10 * (a - math.pi / 2)))
		line[i + 1] = { math.cos(a) * r, math.sin(a) * r }
	end
	return line
end

local function heartline(size)
	local line = {}
	for i = 0, 47 do
		local a = i / 48 * 2 * math.pi
		line[i + 1] = {
			size * 0.5 * math.sin(a) ^ 3,
			size * (0.4 * math.cos(a) - 0.155 * math.cos(2 * a) - 0.06 * math.cos(3 * a) - 0.03 * math.cos(
				4 * a
			)),
		}
	end
	return line
end

-- One sausage of a balloon artist from a to b, pinched at both ends. bow = how far its middle leaves the straight line.
local function sausage(Shape, a, b, r, colour, sides, bow)
	local c = bow or { 0, 0, 0 }
	return Shape.tube({
		a,
		{ (a[1] + b[1]) / 2 + c[1], (a[2] + b[2]) / 2 + c[2], (a[3] + b[3]) / 2 + c[3] },
		b,
	}, function(t)
		return r * math.max(0.3, math.sin(math.clamp(t, 0.02, 0.98) * math.pi) ^ 0.36)
	end, { sides = sides or 9, smooth = 2, cap = "round", colour = colour, soft = 180 })
end

-- Sausages one after the other along a line of points.
local function chain(Shape, points, r, colours, sides)
	local out = Shape.new()
	for i = 2, #points do
		out:Add(sausage(Shape, points[i - 1], points[i], r, colours[(i - 2) % #colours + 1], sides))
	end
	return out
end

-- A curl of gift ribbon that hangs from the origin.
local function curl(Shape, long, r, colour, seed)
	local line = {}
	for i = 0, 12 do
		local a = i * 0.95 + (seed or 0)
		local wide = r * math.min(1, i / 3)
		line[i + 1] = { math.cos(a) * wide, -i / 12 * long, math.sin(a) * wide }
	end
	return Shape.tube(line, 0.09, { sides = 3, smooth = 0, colour = colour, soft = 180 })
end

-- The small faces of side characters: asleep, or cross. No whites, no lashes. 200 triangles.
local function nap(Shape, size, cross)
	local out = Shape.new()
	for _, side in { -1, 1 } do
		if cross then
			out:Add(Bits.disc(Shape, size * 0.2, size * 0.28, INK, 10), side * size * 0.27, 0, 0)
			out:Add(
				Bits.disc(Shape, size * 0.07, size * 0.08, WHITE, 6),
				side * size * 0.27 - size * 0.03,
				size * 0.05,
				0.02
			)
			out:Add(
				Bits.line(
					Shape,
					{ { -size * 0.2, side * size * 0.07 }, { size * 0.2, -side * size * 0.07 } },
					size * 0.1
				):Scale(1, -1, 1),
				side * size * 0.28,
				size * 0.24,
				0.01
			)
		else
			local line = {}
			for i = 0, 4 do
				local a = i / 4 * math.pi
				line[i + 1] = { -math.cos(a) * size * 0.17, -math.sin(a) * size * 0.13 }
			end
			out:Add(Bits.line(Shape, line, size * 0.085), side * size * 0.28, size * 0.05, 0)
		end
	end
	out:Add(
		Bits.disc(
			Shape,
			size * (if cross then 0.26 else 0.15),
			size * (if cross then 0.09 else 0.17),
			INK,
			10
		),
		0,
		-size * 0.25,
		0
	)
	return out
end

-- What a fair leaves in the grass: dots of confetti, a few tufts.
local function litter(Shape, into, radius, count, seed)
	local colours = { PINK, GOLD, CYAN, GREEN, VIOLET, WHITE }
	for i = 1, count do
		local a = i * 2.4 + (seed or 0)
		local r = radius * (0.86 + 0.2 * math.sin(i * 5.1 + (seed or 0)))
		into:Add(
			Bits.disc(Shape, 0.34, 0.2 + 0.1 * (i % 3), colours[i % 6 + 1], 6):Turn(-90, i * 47, 0),
			math.cos(a) * r,
			0.05,
			math.sin(a) * r
		)
	end
	return into
end

-- Body, what is drawn on it, and rows of lamps that run: lamps = { points = { { x, y, z } }, size, colours }.
local function done(make, body, face, lamps, options)
	local o = options or {}
	if o.trim then
		Bits.trim(body)
	end
	body:Shade({
		top = 0,
		bottom = 0,
		hollow = 0,
		edge = 0,
		fall = 0.05,
		contact = o.contact or 0.24,
		under = 0,
		warm = 0.5,
	})
	if face then
		body:Add(face)
	end
	local pieces = { make.Craft.piece(body, "SmoothPlastic", { reflectance = o.mirror or 0.04 }) }
	if lamps then
		local colours = lamps.colours or { WARM, 0xFF8CCB, 0x8FE4FF }
		for i, row in make.Craft.Details.bulbs(lamps.points, lamps.size) do
			if #row.x > 0 then
				table.insert(
					pieces,
					make.Craft.piece(row:Paint(colours[i]), "Neon", { light = true, blink = i })
				)
			end
		end
	end
	return pieces
end

-- A popped corn: three lumps. 60 triangles.
local function popped(Shape, size, seed)
	local out = Shape.new()
	for k = 0, 2 do
		local a = k * 2.1 + seed
		out:Add(
			Shape.ball(size * (0.68 + 0.08 * math.sin(seed + k * 2)), 1)
				:Paint(if (k + seed) % 3 < 1 then 0xFFEFB8 else 0xFFFBEE)
				:Turn(seed * 40, k * 50, 0),
			math.cos(a) * size * 0.24,
			size * 0.06 * math.sin(k * 3 + seed),
			math.sin(a) * size * 0.24
		)
	end
	return out:Soft(180)
		:Paint(function(_, _, _, _, ny, _, colour)
			return Shape.Colour.mix(colour, 0xF2B95E, 0.5 * math.clamp(0.1 - ny, 0, 1))
		end)
		:Calm(0.75)
end

return {
	-- Nine tiles that light up under paws, and a ball of mirrors on a pole of tied balloons.
	["foil/decor_dance"] = star(function(make)
		local Shape = make.Shape
		local floor = Shape.box(Vector3.new(11.4, 0.6, 11.4), { round = 0.28, steps = 2, colour = VIOLET })
			:Move(0, 0.3, 0)
		skin(make, floor, { glint = false })
		local face = Shape.new()
		-- Cushions on the corners, each with its star.
		for i, at in { { 5.35, 5.35 }, { -5.35, 5.35 }, { 5.35, -5.35 } } do
			local cushion = skin(
				make,
				Shape.ball(Vector3.new(1.7, 1.15, 1.7), 3, 2.4):Paint(({ PINK, CYAN, GOLD })[i]),
				{ glint = false }
			)
			cushion:Add(
				sticker(Shape, "star", 0.95, if i == 3 then PINK else GOLD):Turn(-90, 45, 0),
				0,
				0.52,
				0
			)
			floor:Add(cushion, at[1], 0.62, at[2])
		end
		-- The pole.
		local pole = chain(Shape, {
			{ -5.35, 0.3, -5.35 },
			{ -5.55, 3, -5.55 },
			{ -5.5, 6, -5.5 },
			{ -4.9, 8.7, -4.9 },
			{ -3, 10.9, -3 },
			{ 0, 11.15, 0 },
		}, 0.64, { PINK, GOLD, CYAN }, 10)
		floor:Add(skin(make, pole, { cut = false, soft = 180 }))
		floor:Add(
			skin(make, Shape.ball(Vector3.new(2, 1.1, 2), 3):Paint(VIOLET), { glint = false }),
			-5.35,
			0.6,
			-5.35
		)
		-- A speaker that knows the words and sings along.
		local speaker = skin(
			make,
			Shape.ball(Vector3.new(3, 2.9, 2.1), 4, 3.2):Paint(VIOLET),
			{ cut = false, soft = 180 }
		)
		speaker:Add(seam(Shape, speaker, function(_, _, z)
			return z
		end, 0.2, VIOLET))
		local song = Bits.on(
			speaker,
			Bits.face(
				Shape,
				1.75,
				{ mood = "laugh", open = true, iris = 0xFF4F9A, look = { 0, 0.4 }, cheeks = false }
			),
			0,
			0.22,
			Shape.new()
		)
		for _, side in { -1, 1 } do
			Bits.on(speaker, Bits.disc(Shape, 0.32, 0.32, GOLD, 9), side * 0.98, 0.98, song)
			Bits.on(speaker, Bits.disc(Shape, 0.32, 0.32, GOLD, 9), side * 0.98, -0.98, song)
		end
		speaker:Add(song)
		floor:Add(speaker:Turn(0, 26, 0), -4.9, 4.4, -4.8)
		-- Somebody danced right out of a slipper.
		local shoe = Shape.ball(Vector3.new(0.75, 0.5, 1.3), 2, 2.4):Paint(GOLD)
		shoe:Add(Shape.ball(Vector3.new(0.42, 0.42, 0.42), 1):Paint(PINK), 0, 0.26, 0.45)
		face:Add(tin(make, shoe):Turn(0, 130, 0), 5.35, 0.85, 2.4)
		local list = {}
		for _, way in { { 1, 0, 0, 5.45 }, { 0, -1, 5.45, 0 }, { -1, 0, 0, -5.45 }, { 0, 1, -5.45, 0 } } do
			for i = 0, 5 do
				local t = (i / 5 * 2 - 1) * 3.9
				table.insert(list, { way[1] * t + way[3], 0.56, way[2] * t + way[4] })
			end
		end
		return done(make, floor, face, { points = list, size = 0.46 })
	end),
	["foil/decor_tile"] = function(make)
		-- White and grey: the row and the dance give it its colour.
		local Shape = make.Shape
		local tile = Shape.box(Vector3.new(3.3, 0.3, 3.3), { round = 0.14, steps = 2, colour = WHITE })
		local mark = Shape.new()
		local flat = Bits.disc(Shape, 1, 1, 0xD6D6D6, 30)
		for i = 1, 30 do
			local a = (i - 1) / 30 * 2 * math.pi
			local r = 2.2 * (0.385 + 0.105 * math.sin(5 * a))
			flat.x[i + 1], flat.y[i + 1] = math.cos(a) * r, math.sin(a) * r
		end
		mark:Add(flat:Touch():Turn(-90, 0, 0), 0, 0.21, 0)
		mark:Add(
			Shape.tube(
				Bits.ring(24, 1.36, true),
				0.05,
				{ closed = true, sides = 4, smooth = 0, colour = 0xD0D0D0 }
			),
			0,
			0.15,
			0
		)
		tile:Add(mark:Minor())
		return { make.Craft.piece(tile, "Neon") }
	end,
	["foil/decor_mirrorball"] = function(make)
		-- Hangs from the origin. Every facet a mirror of its own.
		local Shape = make.Shape
		local profile = {}
		for i = 0, 10 do
			local a = i / 10 * math.pi
			profile[i + 1] = { math.max(0, math.sin(a) * 1.35), -2.2 - math.cos(a) * 1.35, true }
		end
		profile[1][1], profile[11][1] = 0, 0
		local ball = Shape.lathe(profile, { sides = 20, smooth = 0, soft = 0, colour = SILVER })
		local tones = { 0xFFFFFF, 0xC3D2F5, 0xFFFFFF, 0x9FB4EC, 0xF6C9EE, 0xE8F6FF, 0xB9A6F2, 0xBFF3F6 }
		facet(ball, function(x, y, z)
			local a = math.floor((math.atan2(z, x) / math.pi + 1) * 10)
			local up = (y + 2.2) / math.sqrt(x * x + (y + 2.2) ^ 2 + z * z)
			local b = math.floor(math.acos(math.clamp(up, -1, 1)) / math.pi * 10)
			return tones[(a * 5 + b * 3 + a * b) % 8 + 1]
		end)
		ball:Add(tin(make, open(Shape, { { 0.5, -1.02 }, { 0.42, -0.72 }, { 0.12, -0.6 } }, GOLD, 12)))
		ball:Add(Bits.post(Shape, { 0, 0.1, 0 }, { 0, -0.8, 0 }, 0.09, GOLD, 5))
		-- Star glasses: it is the star here.
		local face = Shape.new()
		for _, side in { -1, 1 } do
			local glass = sticker(Shape, "star", 1.3, PINK, 0.12)
			local dark = Bits.disc(Shape, 1, 1, 0x251A52, 20)
			for i = 1, 20 do
				local a = (i - 1) / 20 * 2 * math.pi
				local r = 0.4 + 0.1 * math.sin(5 * a)
				dark.x[i + 1], dark.y[i + 1] = math.cos(a) * r, math.sin(a) * r
			end
			glass:Add(dark:Touch(), 0, 0, 0.17)
			glass:Add(Bits.disc(Shape, 0.13, 0.36, 0xD8F2FF, 7):Turn(0, 0, -38), -0.1, 0.06, 0.19)
			face:Add(glass:Turn(-4, side * 20, side * -8), side * 0.58, -1.95, 1.24)
		end
		face:Add(Bits.line(Shape, { { -0.16, 0 }, { 0.16, 0 } }, 0.12, PINK), 0, -1.95, 1.42)
		Bits.on(ball, Bits.mouth(Shape, 0.72, 0.48), 0, -2.56, face, 0.08)
		ball:Calm(0.45):Add(face)
		return { make.Craft.piece(ball, "SmoothPlastic", { reflectance = 0.1 }) }
	end,

	-- A dog made of one long balloon. It comes along.
	["foil/decor_dog"] = star(function(make)
		local Shape = make.Shape
		local dog = Shape.new()
		dog:Add(sausage(Shape, { 0, 2.95, -1.9 }, { 0, 3, 1.5 }, 0.95, PINK, 11))
		for _, side in { -1, 1 } do
			for _, z in { -1.8, 1.3 } do
				dog:Add(Shape.tube({
					{ side * 0.4, 2.8, z },
					{ side * 0.66, 1.6, z + 0.05 },
					{ side * 0.8, 0.62, z + 0.1 },
				}, function(t)
					return 0.24 + 0.4 * math.sin(math.min(1, t * 1.5) * math.pi / 2) + 0.03 * t
				end, { sides = 11, smooth = 2, cap = "round", colour = PINK, soft = 180 }))
			end
			dog:Add(
				sausage(
					Shape,
					{ side * 0.45, 6.3, 1.4 },
					{ side * 1.55, 7.5, 0.9 },
					0.54,
					PINK,
					10,
					{ 0.15 * side, 0.2, 0 }
				)
			)
		end
		dog:Add(sausage(Shape, { 0, 3.3, 1.5 }, { 0, 4.8, 1.7 }, 0.62, PINK, 10))
		dog:Add(Shape.ball(Vector3.new(2.5, 2.2, 2.1), 5):Paint(PINK), 0, 5.75, 1.7)
		dog:Add(sausage(Shape, { 0, 5.05, 2.3 }, { 0, 5, 3.95 }, 0.68, PINK, 12))
		dog:Add(sausage(Shape, { 0, 3.4, -2.2 }, { 0, 5.1, -3.1 }, 0.44, PINK, 9, { 0, 0, -0.3 }))
		skin(make, dog, { cut = false, soft = 180 })
		local small = Shape.new()
		-- Its nose is the knot; a collar with a star, a ribbon on the tail.
		small:Add(Shape.ball(Vector3.new(0.74, 0.62, 0.55), 3):Paint(0x8E1A5E), 0, 5.14, 4.12)
		small:Add(Shape.ball(0.62, 2):Paint(PINK), 0, 5.3, -3.2)
		small:Add(
			Shape.tube(
				Bits.ring(14, 0.44, true),
				0.17,
				{ closed = true, sides = 6, smooth = 0, colour = GOLD }
			),
			0,
			4.05,
			1.6
		)
		small:Add(curl(Shape, 2, 0.3, CYAN, 1), 0.1, 5, -3.2)
		small:Add(curl(Shape, 1.5, 0.26, GOLD, 3), -0.1, 5, -3.2)
		local face = tin(make, small)
		face:Add(Bits.disc(Shape, 0.24, 0.15, WHITE, 8), -0.13, 5.3, 4.39)
		face:Add(sticker(Shape, "star", 1.05, GOLD, 0.16), 0, 3.55, 2.32)
		for _, side in { -1, 1 } do
			Bits.on(
				dog,
				Bits.eye(Shape, 0.98, { look = { -side * 0.35, 0.25 }, iris = 0x35B6E8 }),
				side * 0.56,
				6.08,
				face
			)
			Bits.on(dog, Bits.disc(Shape, 0.46, 0.32, 0xFFC4E0, 12), side * 0.92, 5.4, face)
		end
		-- Out of breath with joy.
		face:Add(
			tin(make, Shape.ball(Vector3.new(0.62, 0.26, 1), 3):Paint(0xFF8FA3):Turn(48, 0, 0)):Calm(0.8),
			0,
			4.3,
			3.5
		)
		-- It leaked once. All better.
		for turn = 0, 1 do
			Bits.on(
				dog,
				Bits.disc(Shape, 0.26, 0.86, 0xFFE2B8, 10):Turn(0, 0, 38 + turn * 90),
				0.72,
				1.6,
				face,
				0.05
			)
		end
		-- Light runs down everything blown up.
		for _, side in { -1, 1 } do
			Bits.on(
				dog,
				Bits.disc(Shape, 0.15, 1.05, 0xFFE3F2, 8):Turn(0, 0, side * 6),
				side * 0.74 - 0.2,
				1.65,
				face,
				0.03
			)
			Bits.on(
				dog,
				Bits.disc(Shape, 0.16, 0.7, 0xFFE3F2, 8):Turn(0, 0, side * -45),
				side * 1.02 - 0.12,
				7.05,
				face,
				0.03
			)
		end
		Bits.on(dog, Bits.disc(Shape, 0.7, 0.22, 0xFFE3F2, 10):Turn(0, 0, 12), -0.1, 6.72, face, 0.03)
		return done(make, dog, face)
	end),
	-- Pull the string: everything is a party. It can hardly hold it in.
	["foil/decor_popper"] = star(function(make)
		local Shape = make.Shape
		local cone = open(Shape, {
			{ 0.7, 0.1 },
			{ 0.98, 0.7 },
			{ 1.2, 1.5 },
			{ 1.45, 2.3 },
			{ 1.72, 3.1 },
			{ 2.05, 3.9 },
			{ 2.42, 4.65 },
			{ 2.75, 5.3 },
		}, PINK, 32, 0)
		-- Stripes follow the edges, then the whole cone is turned: a clean spiral.
		facet(cone, function(x, _, z)
			local k = math.floor((math.atan2(z, x) / math.pi + 1) * 16) % 8
			return if k < 4 then PINK elseif k < 7 then GOLD else CYAN
		end)
		cone:Warp(function(x, y, z)
			local a = 0.2 * y
			return x * math.cos(a) - z * math.sin(a), y, x * math.sin(a) + z * math.cos(a)
		end)
		skin(make, cone, { cut = false, soft = 180 })
		-- The crimped lip.
		local lip = {}
		for i = 0, 47 do
			local a = i / 48 * 2 * math.pi
			local c, s = math.cos(a), math.sin(a)
			lip[i + 1] = { c * 2.74, 5.3, s * 2.74, c * 0.8, 0.6, s * 0.8, -s, 0, c }
		end
		cone:Add(crimp(Shape, lip, 0.4, GOLD))
		-- All that waits inside.
		local party = Shape.new()
		local colours = { CYAN, GOLD, GREEN, PINK, VIOLET, WHITE }
		for i = 1, 17 do
			local a, r = i * 2.4, 0.54 * math.sqrt(i)
			party:Add(
				Shape.ball(1, 1):Paint(colours[i % 6 + 1]),
				math.cos(a) * r,
				6 - r * 0.42,
				math.sin(a) * r
			)
		end
		local toys = Shape.new()
		for i, at in { { -1.5, 1.7, 0.3, 24 }, { 0.2, 2.5, -0.3, -4 }, { 1.6, 1.6, 0.4, -26 } } do
			party:Add(Shape.tube({
				{ at[1] * 0.4, 5.6, at[3] },
				{ at[1] * 0.8, 6 + at[2] * 0.5, at[3] },
				{ at[1] * 1.25, 5.8 + at[2], at[3] },
			}, 0.07, { sides = 4, smooth = 2, colour = WHITE }))
			local toy = if i == 2
				then pillow(make, heartline(1.7), 0.36, RED, { step = 0.17, rim = 0.12, rings = { 0, 0.3 } })
				else pillow(
					make,
					starline(1.7),
					0.36,
					if i == 1 then CYAN else GREEN,
					{ step = 0.2, rim = 0.12, rings = { 0, 0.3 } }
				)
			toys:Add(toy:Turn(0, 0, at[4]):Minor(), at[1] * 1.25, 6.3 + at[2], at[3])
		end
		for i, a in { 0.7, 2.1, 1.3 } do
			party:Add(
				curl(Shape, 2.3 - 0.3 * i, 0.3, ({ CYAN, GREEN, WHITE })[i], i),
				math.cos(a) * 3,
				5.5,
				math.sin(a) * 3
			)
		end
		cone:Add(tin(make, party)):Add(toys)
		cone:Turn(-14, 0, 0)
		local face = Bits.on(
			cone,
			Bits.face(
				Shape,
				2.2,
				{ mood = "wow", brows = true, look = { 0, 0.9 }, iris = 0x2FB8E8, cheeks = false }
			),
			0,
			3.1,
			Shape.new()
		)
		-- Three legs, and the string with its ring.
		for _, side in { -1, 1 } do
			cone:Add(
				skin(
					make,
					sausage(Shape, { side * 0.7, 1.5, 0.3 }, { side * 2.2, 0.42, 1.1 }, 0.44, VIOLET),
					{ glint = "streak" }
				)
			)
			cone:Add(
				tin(make, Shape.ball(Vector3.new(1.05, 0.7, 1.25), 3):Paint(CYAN)),
				side * 2.35,
				0.32,
				1.35
			)
		end
		cone:Add(tin(make, sausage(Shape, { 0, 1.2, -0.2 }, { 0, 0.4, -2.3 }, 0.44, VIOLET, 8)))
		cone:Add(tin(make, Shape.ball(Vector3.new(1.05, 0.7, 1.05), 2):Paint(CYAN)), 0, 0.32, -2.5)
		local string = Shape.tube({
			{ 0, 0.3, 0.6 },
			{ 0.2, 0.14, 1.6 },
			{ -0.4, 0.12, 2.3 },
			{ 0.2, 0.12, 2.8 },
			{ 0.5, 0.3, 3.1 },
		}, 0.08, { sides = 5, smooth = 3, colour = CREAM })
		string:Add(
			Shape.tube(Bits.ring(12, 0.42), 0.13, { closed = true, sides = 6, smooth = 0, colour = GOLD })
				:Turn(-60, 0, 0),
			0.55,
			0.42,
			3.5
		)
		face:Add(tin(make, string))
		litter(Shape, face, 3.2, 9, 1)
		return done(make, cone, face)
	end),
	-- Hit the pillow; the heavier the hitter, the higher the heart. A giant rings the bell off.
	["foil/decor_striker"] = star(function(make)
		local Shape = make.Shape
		local tower = Shape.box(Vector3.new(2.6, 13, 1), { round = 0.42, steps = 2, colour = CYAN })
			:Move(0, 7, -1.6)
		skin(make, tower, { glint = false })
		tower:Add(seam(Shape, tower, function(_, _, z)
			return z + 1.6
		end, 0.22, CYAN))
		tower:Add(
			skin(
				make,
				Shape.box(Vector3.new(4.4, 1.1, 2.5), { round = 0.45, steps = 2, colour = VIOLET })
					:Move(0, 0.55, -1.6),
				{ glint = false }
			)
		)
		-- The pillow to hit: a target with a button.
		local pad = open(Shape, {
			{ 0, 1.12 },
			{ 0.62, 1.11 },
			{ 1.2, 1.05 },
			{ 1.72, 0.9 },
			{ 2.18, 0.56 },
			{ 2.3, 0.2 },
			{ 2.12, 0 },
		}, PINK, 28, 0)
		facet(pad, function(x, _, z)
			local r = math.sqrt(x * x + z * z)
			return if r < 0.62 or (r > 1.2 and r < 1.72) then WHITE else PINK
		end)
		tower:Add(skin(make, pad, { glint = false, cut = false, soft = 180 }), 0, 0, 1.7)
		-- A dial of stripes up the tower: from kitten to giant.
		local face = Shape.new()
		face:Add(
			Shape.slab(Shape.Outline.rect(0.66, 10.8, 0.32, 4), 0.1, { colour = NIGHT }):Calm(0.9):Minor(),
			0,
			7.1,
			-1.07
		)
		for i, tone in { GREEN, 0xD2F560, GOLD, ORANGE, RED, PINK } do
			for _, side in { -1, 1 } do
				face:Add(Bits.disc(Shape, 0.4, 0.24, tone, 10), side * 0.58, 1.6 + i * 1.6, -1.06)
			end
		end
		-- The star on top thinks nobody can do it.
		tower:Add(tin(make, sausage(Shape, { 0, 13.2, -1.6 }, { 0, 14.5, -1.6 }, 0.5, VIOLET)))
		local top = pillow(make, starline(4.1), 0.78, GOLD, { step = 0.32, rim = 0.2 })
		Bits.on(
			top,
			Bits.face(Shape, 1.9, { mood = "smirk", brows = true, look = { 0, -0.8 }, iris = 0xE0702E }),
			0,
			0.1,
			top,
			0.08
		)
		tower:Add(top, 0, 15.3, -1.6)
		-- The hook the bell hangs from.
		tower:Add(
			tin(
				make,
				Shape.tube(
					{ { 0, 13.3, -1.4 }, { 0, 13.75, -1.1 }, { 0, 13.5, -0.8 } },
					0.12,
					{ sides = 6, smooth = 2, colour = SILVER }
				)
			)
		)
		-- The hammer leans on the tower, worn out.
		local hammer = Shape.tube(
			{ { 0, 0, 0 }, { 0, 3.6, 0 } },
			0.16,
			{ sides = 7, smooth = 1, colour = GOLD }
		)
		local head = pot(Shape, {
			{ 0, -1.05 },
			{ 0.6, -1.05 },
			{ 0.78, -0.85 },
			{ 0.68, 0 },
			{ 0.78, 0.85 },
			{ 0.6, 1.05 },
			{ 0, 1.05 },
		}, RED, 16, { smooth = 1 })
		hammer:Add(head:Turn(0, 0, 90), 0, 0.72, 0)
		skin(make, hammer, { glint = false })
		local nap = Bits.on(hammer, nap(Shape, 1.15), 0, 0.76, Shape.new(), 0.04)
		tower:Add(hammer:Add(nap):Turn(-12, 14, 14), 2.75, 0.1, -0.5)
		litter(Shape, face, 2.7, 7, 2)
		-- Lamps up one side and down the other.
		local rows = {}
		for i = 0, 8 do
			table.insert(rows, { -1.05, 1.75 + i * 1.36, -1.05 })
		end
		for i = 8, 0, -1 do
			table.insert(rows, { 1.05, 1.75 + i * 1.36, -1.05 })
		end
		return done(make, tower, face, { points = rows, size = 0.42 })
	end),
	["foil/decor_puck"] = function(make)
		local Shape = make.Shape
		local puck = pillow(make, heartline(1.8), 0.46, PINK, { step = 0.18, rim = 0.12, rings = { 0, 0.3 } })
		return done(
			make,
			puck,
			Bits.on(
				puck,
				Bits.face(Shape, 1.05, { mood = "wow", cheeks = false, look = { 0, 0.9 } }),
				0,
				0.1,
				Shape.new(),
				0.05
			)
		)
	end,
	["foil/decor_bell"] = function(make)
		-- Hangs from the origin.
		local Shape = make.Shape
		local bell = open(Shape, {
			{ 0, 0 },
			{ 0.42, -0.06 },
			{ 0.7, -0.35 },
			{ 0.84, -0.85 },
			{ 0.98, -1.2 },
			{ 1.4, -1.52 },
			{ 1.42, -1.68 },
			{ 1.15, -1.55 },
		}, GOLD, 20, 0)
		facet(bell, function(_, y)
			return if y < -0.85 and y > -1.2 then WHITE else nil
		end)
		skin(make, bell, { cut = false })
		bell:Add(tin(make, Shape.ball(0.52, 2):Paint(RED)), 0, -1.68, 0)
		local face = Bits.on(bell, nap(Shape, 1), 0, -0.55, Shape.new(), 0.04)
		return done(make, bell, face)
	end,
	-- Get in, up it goes, look around, down it comes.
	["foil/decor_lift"] = star(function(make)
		local Shape = make.Shape
		local profile = {
			{ 0, 14.7 },
			{ 1.3, 14.52 },
			{ 2.5, 14 },
			{ 3.5, 13.1 },
			{ 4.15, 11.9 },
			{ 4.32, 10.6 },
			{ 4, 9.3 },
			{ 3.35, 8.2 },
			{ 2.62, 7.3 },
			{ 1.7, 6.35 },
		}
		local envelope = open(Shape, profile, PINK, 32, 0, {
			-- Eight fat gores, a crease between each two.
			wave = function(a)
				return 0.95 + 0.085 * math.abs(math.sin(a * 4)) ^ 0.7
			end,
		})
		facet(envelope, function(x, y, z)
			if y > 7.3 and y < 8.2 then
				return CYAN
			end
			return if math.sin(math.atan2(z, x) * 4) > 0 then GOLD else PINK
		end)
		skin(make, envelope, { soft = 60, cut = false, glint = false })
		window(Shape, envelope, 0.2, -0.5, 1.5)
		-- The skirt: a wavy hem.
		local hem = open(Shape, { { 1.72, 6.42 }, { 2, 5.75 } }, VIOLET, 24, 0, {
			wave = function(a)
				return 1 + 0.05 * math.sin(a * 12)
			end,
		})
		envelope:Add(skin(make, hem, { cut = false }))
		-- The basket is woven: light and dark in turn.
		local basket = pot(Shape, {
			{ 0, 0.3 },
			{ 1.75, 0.3 },
			{ 1.9, 0.8 },
			{ 2.05, 1.3 },
			{ 2.2, 1.8 },
			{ 2.3, 2.3 },
			{ 1.98, 2.3 },
			{ 1.6, 0.55 },
			{ 0, 0.5 },
		}, 0xC98645, 24, { smooth = 0 })
		facet(basket, function(x, y, z)
			if math.sqrt(x * x + z * z) < 1.72 + 0.2 * (y - 0.3) then
				return 0xB9743A
			end
			local a = math.floor((math.atan2(z, x) / math.pi + 1) * 12)
			return if (a + math.floor((y - 0.3) / 0.5)) % 2 == 0 then 0xFFD08A else 0xDE9850
		end)
		for _, ring in { { 2.3, 2.32 }, { 1.86, 0.34 } } do
			basket:Add(
				skin(
					make,
					Shape.tube(
						Bits.ring(22, ring[1], true),
						0.25,
						{ closed = true, sides = 6, smooth = 0, colour = PINK }
					),
					{ cut = false }
				),
				0,
				ring[2],
				0
			)
		end
		envelope:Add(basket)
		local face = Shape.new()
		-- Ropes, and sandbags that would rather stay.
		Bits.around(4, function(a, i)
			local c, s = math.cos(a), math.sin(a)
			envelope:Add(
				tin(
					make,
					Shape.tube(
						{ { c * 2.25, 2.3, s * 2.25 }, { c * 1.85, 6.4, s * 1.85 } },
						0.1,
						{ sides = 6, cap = "flat", colour = CREAM }
					)
				)
			)
			local b = a + 0.42
			local out = 2.72
			local bag = skin(
				make,
				open(Shape, {
					{ 0.12, 0 },
					{ 0.16, -0.16 },
					{ 0.3, -0.4 },
					{ 0.52, -0.75 },
					{ 0.46, -1.08 },
					{ 0, -1.22 },
				}, ({ GREEN, CYAN, GOLD, VIOLET })[i], 12),
				{ cut = false, glint = false }
			)
			if math.sin(b) > 0 then
				Bits.on(bag, nap(Shape, 0.8, i ~= 1), 0, -0.7, bag, 0.03)
				bag:Turn(0, (90 - math.deg(b)) * 0.55, 0)
			end
			envelope:Add(bag, math.cos(b) * out, 2.2, math.sin(b) * out)
		end, 0.78)
		Bits.on(
			envelope,
			Bits.face(Shape, 4.3, { mood = "laugh", open = true, iris = 0x8A5BFF, look = { 0, -0.6 } }),
			0,
			11.2,
			face,
			0.12
		)
		envelope:Add(
			pillow(make, heartline(1.6), 0.34, RED, { step = 0.17, rim = 0.12, rings = { 0, 0.3 } }),
			0,
			15.35,
			0
		)
		-- A string of little flags from rope to rope in front.
		local tones = { PINK, GOLD, CYAN, GREEN, VIOLET }
		for i = 1, 5 do
			local u = (i - 3) / 2
			face:Add(
				Shape.slab({ { -0.26, 0.1 }, { 0, -0.52 }, { 0.26, 0.1 } }, 0.05, { colour = tones[i] })
					:Calm(0.7)
					:Minor(),
				u * 1.15,
				4.55 + 0.45 * u * u,
				1.42
			)
		end
		face:Add(
			Bits.line(
				Shape,
				{ { -1.45, 5.15 }, { -0.7, 4.78 }, { 0, 4.66 }, { 0.7, 4.78 }, { 1.45, 5.15 } },
				0.07,
				WHITE
			),
			0,
			0,
			1.4
		)
		litter(Shape, face, 2.9, 8, 3)
		return done(make, envelope, face)
	end),
	-- A robot that says only nice things, and means them.
	["foil/decor_robot"] = star(function(make)
		local Shape = make.Shape
		local robot = Shape.ball(Vector3.new(3.9, 3.6, 2.9), 5, 3.2):Paint(SILVER):Move(0, 3, 0)
		robot:Split(function(x, y, z)
			-- A belly of another foil.
			return math.min(1 - (x / 1.42) ^ 4 - ((y - 2.95) / 1.25) ^ 4, z)
		end, 0xBFE8FF)
		robot:Add(Shape.ball(Vector3.new(4.2, 3, 3.1), 5, 3):Paint(CYAN):Move(0, 6.4, 0))
		skin(make, robot, { line = -0.42, glint = false })
		window(Shape, robot, 0.1)
		robot:Add(seam(Shape, robot, function(_, _, z)
			return z
		end, 0.24, SILVER))
		local small = Shape.new()
		for _, side in { -1, 1 } do
			robot:Add(
				tin(make, sausage(Shape, { side * 0.95, 1.7, 0 }, { side * 1.05, 0.7, 0.1 }, 0.62, VIOLET, 8))
			)
			robot:Add(
				skin(make, Shape.ball(Vector3.new(1.5, 1, 1.9), 3, 2.5):Paint(PINK), { cut = false }),
				side * 1.1,
				0.46,
				0.35
			)
			robot:Add(
				tin(
					make,
					sausage(
						Shape,
						{ side * 1.8, 3.7, 0 },
						{ side * 3, 3.3, 0.5 },
						0.42,
						VIOLET,
						8,
						{ 0, -0.2, 0 }
					)
				)
			)
			robot:Add(
				tin(make, sausage(Shape, { side * 3, 3.3, 0.5 }, { side * 3.25, 4.6, 1.2 }, 0.42, VIOLET, 8))
			)
			robot:Add(skin(make, Shape.ball(1.15, 3):Paint(PINK), { cut = false }), side * 3.25, 4.95, 1.4)
			for finger = -1, 1 do
				small:Add(
					Shape.ball(Vector3.new(0.34, 0.6, 0.34), 1):Paint(PINK):Turn(0, 0, -finger * 22),
					side * 3.25 + finger * 0.34,
					5.5 - 0.08 * math.abs(finger),
					1.5
				)
			end
			-- Ears that are knobs.
			small:Add(
				open(Shape, { { 0.62, 0 }, { 0.62, 0.3 }, { 0.36, 0.42 }, { 0, 0.44 } }, GOLD, 14):Turn(
					0,
					0,
					-side * 90
				),
				side * 2.02,
				6.45,
				0
			)
			-- Rivets on the chest.
			small:Add(Shape.ball(0.3, 1):Paint(GOLD), side * 1.52, 4.1, 1.3)
			small:Add(Shape.ball(0.3, 1):Paint(GOLD), side * 1.52, 1.95, 1.3)
		end
		-- How much it likes you: always all the way to the right.
		local dial = Shape.new()
		for i, tone in { CYAN, GREEN, GOLD, ORANGE, PINK } do
			local a, b = math.pi - (i - 1) / 5 * math.pi, math.pi - i / 5 * math.pi
			dial:Add(Shape.slab({
				{ math.cos(a) * 0.8, math.sin(a) * 0.8 },
				{ math.cos(a) * 0.45, math.sin(a) * 0.45 },
				{ math.cos(b) * 0.45, math.sin(b) * 0.45 },
				{ math.cos(b) * 0.8, math.sin(b) * 0.8 },
				{ math.cos((a + b) / 2) * 0.83, math.sin((a + b) / 2) * 0.83 },
			}, 0.06, { colour = tone }))
		end
		dial:Add(Bits.line(Shape, { { 0, 0 }, { 0.36, 0.12 }, { 0.68, 0.22 } }, 0.12, INK), 0, 0, 0.06)
		dial:Add(Bits.disc(Shape, 0.26, 0.26, INK, 10), 0, 0, 0.1)
		-- A flower for whoever comes first.
		small:Add(
			Shape.tube(
				{ { 3.3, 4.9, 1.75 }, { 3.4, 6, 1.95 }, { 3.3, 6.7, 2 } },
				0.07,
				{ sides = 4, smooth = 1, colour = GREEN }
			)
		)
		small:Add(
			Shape.tube(
				{ { 0, 7.8, 0 }, { 0.12, 8.4, 0 }, { 0, 8.9, 0 } },
				0.13,
				{ sides = 7, smooth = 2, colour = SILVER }
			)
		)
		small:Add(open(Shape, { { 0.6, 7.72 }, { 0.42, 8 }, { 0.12, 8.1 } }, GOLD, 12))
		local face = tin(make, small)
		face:Add(Bits.flower(Shape, 1.15, GOLD, 0xFF7A3C):Turn(66, 0, 0), 3.3, 6.75, 2.1)
		Bits.on(robot, dial:Minor(), 0, 1.98, face, 0.05)
		Bits.on(
			robot,
			Bits.face(Shape, 2.8, { mood = "smile", lash = true, iris = 0xFF4F9A, cheeks = false }),
			0,
			6.5,
			face
		)
		for _, side in { -1, 1 } do
			Bits.on(robot, Bits.disc(Shape, 0.62, 0.4, 0xFF9FD0, 14), side * 1.18, 5.72, face)
		end
		-- The key on its back: somebody winds up all this kindness.
		local key = tin(
			make,
			Shape.tube(Bits.ring(10, 0.42), 0.15, { closed = true, sides = 5, smooth = 0, colour = GOLD })
		)
		face:Add(Bits.post(Shape, { 0, 3.4, -1.3 }, { 0, 3.4, -2 }, 0.14, GOLD, 5))
		face:Add(key:Clone():Turn(0, 90, 0), 0, 3.85, -2)
		face:Add(key:Turn(0, 90, 0), 0, 2.95, -2)
		litter(Shape, face, 2.6, 6, 4)
		local glow = sticker(Shape, "heart", 1.35, 0xFF3F7F):Move(0, 3.55, 1.55)
		-- The one on the aerial has two sides.
		for turn = 0, 1 do
			glow:Add(sticker(Shape, "heart", 1, 0xFF3F7F):Turn(0, turn * 180, 0), 0, 9.25, 0)
		end
		local pieces = done(make, robot, face)
		table.insert(pieces, make.Craft.piece(glow, "Neon", { light = true }))
		return pieces
	end),

	-- Pop, pop, pop. There is always one more in there.
	["foil/decor_popcorn"] = star(function(make)
		local Shape = make.Shape
		local cart = Shape.box(Vector3.new(4.8, 3, 3.1), { round = 0.5, steps = 2, colour = PINK })
			:Move(0, 2.7, 0)
		cart:Split(function(x, _, z)
			-- Stripes at both sides; the middle stays free for the face.
			return math.min(0.3 - math.abs(math.abs(x) - 1.95), z)
		end, WHITE)
		skin(make, cart, { glint = false })
		cart:Add(seam(Shape, cart, function(_, y)
			return y - 4
		end, 0.24, PINK))
		local small = Shape.new()
		for _, side in { -1, 1 } do
			local wheel =
				Shape.tube(Bits.ring(20, 1.22), 0.24, { closed = true, sides = 6, smooth = 0, colour = GOLD })
			for spoke = 0, 3 do
				wheel:Add(Shape.box(Vector3.new(2.3, 0.18, 0.16), { colour = WHITE }):Turn(0, 0, spoke * 45))
			end
			wheel:Add(Shape.ball(Vector3.new(0.62, 0.62, 0.55), 2):Paint(RED))
			cart:Add(skin(make, wheel, { cut = false, glint = false }):Turn(0, 90, 0), side * 2.72, 1.45, 0)
			for _, z in { -1.2, 1.2 } do
				small:Add(
					Shape.tube(
						{ { side * 2, 4.1, z }, { side * 2, 8.3, z } },
						0.15,
						{ sides = 7, cap = "flat", colour = GOLD }
					)
				)
				small:Add(Shape.ball(0.52, 1):Paint(GOLD), side * 2, 4.25, z)
			end
		end
		-- The roof with its scalloped hem: every stripe hangs down in a tongue.
		local roof = open(Shape, {
			{ 0, 1.75 },
			{ 0.9, 1.5 },
			{ 1.9, 0.88 },
			{ 2.8, 0.36 },
			{ 3.5, 0 },
			{ 3.6, -0.5 },
		}, PINK, 32, 0)
		for n = 1, #roof.x do
			if roof.y[n] < -0.4 then
				roof.y[n] -= 0.36 * math.abs(math.sin(math.atan2(roof.z[n], roof.x[n]) * 4))
			end
		end
		facet(roof:Touch(), function(x, _, z)
			return if math.sin(math.atan2(z, x) * 4) > 0 then WHITE else PINK
		end)
		skin(make, roof, { cut = false, glint = false })
		roof:Add(
			Shape.lathe(
				{ { 0, 0.05 }, { 3.5, -0.02 } },
				{ sides = 20, smooth = 0, open = true, colour = 0xD94593 }
			)
				:Flip()
		)
		cart:Add(roof:Scale(1, 1, 0.74), 0, 8.4, 0)
		-- The kettle in the roof and the hill of corn under it.
		small:Add(
			open(Shape, { { 0.3, 0.9 }, { 0.85, 0.8 }, { 1, 0.35 }, { 0.8, 0 }, { 0, -0.1 } }, SILVER, 14, 0),
			0,
			7.35,
			0
		)
		small:Add(Bits.post(Shape, { 0, 8, 0 }, { 0, 9, 0 }, 0.12, SILVER, 6))
		local face = tin(make, small)
		local heap = Shape.ball(Vector3.new(4, 2.4, 2.4), 2):Paint(0xFFE3A0):Move(0, 4.35, 0):Minor()
		for i = 0, 16 do
			local a, r = i * 2.4, 0.5 * math.sqrt(i)
			heap:Add(
				popped(Shape, 1.12, i):Turn(i * 40, i * 70, 0),
				math.cos(a) * r,
				5.75 - r * 0.62,
				math.sin(a) * r * 0.62
			)
		end
		for _, at in { { 2.9, 0.34, 1.9 }, { -2.5, 0.34, 2.1 }, { 1.2, 0.34, 2.4 } } do
			heap:Add(popped(Shape, 0.85, at[1]), at[1], at[2], at[3])
		end
		face:Add(heap)
		-- A mouse was hungry and is stuck.
		local mouse = Shape.ball(Vector3.new(1.15, 1.05, 1), 3):Paint(0xC9C4EE)
		for _, side in { -1, 1 } do
			mouse:Add(Shape.ball(Vector3.new(0.6, 0.6, 0.22), 2):Paint(0xC9C4EE), side * 0.46, 0.5, 0)
			mouse:Add(Bits.disc(Shape, 0.38, 0.38, 0xFF9FC4, 10), side * 0.46, 0.5, 0.13)
			mouse:Add(Bits.disc(Shape, 0.22, 0.32, INK, 10), side * 0.2, 0.06, 0.5)
			mouse:Add(Bits.disc(Shape, 0.09, 0.11, WHITE, 6), side * 0.2 - 0.03, 0.13, 0.53)
		end
		mouse:Add(Shape.ball(0.2, 1):Paint(0xFF6F9F), 0, -0.12, 0.52)
		face:Add(tin(make, mouse):Turn(-6, 0, -10), 0.95, 5.5, 1.2)
		Bits.on(
			cart,
			Bits.face(Shape, 2.5, { mood = "tongue", iris = 0x8A4AE0, cheeks = 0xFFB4D4 }),
			0,
			2.95,
			face
		)
		-- A star on the roof, turned to the visitors.
		cart:Add(
			pillow(make, starline(2.1), 0.42, GOLD, { step = 0.2, rim = 0.14, rings = { 0, 0.3 } }),
			0,
			10.8,
			0
		)
		face:Add(sticker(Shape, "heart", 0.75, RED), 0, 10.78, 0.38)
		local list = {}
		for i = 0, 11 do
			local a = (i / 11) * math.pi
			table.insert(list, { math.cos(a) * 3.62, 8.42, math.sin(a) * 2.68 })
		end
		return done(make, cart, face, { points = list, size = 0.36 }, { contact = 0.12 })
	end),
	["foil/decor_corn"] = function(make)
		return { make.Craft.piece(popped(make.Shape, 0.95, 1):Calm(0.4), "SmoothPlastic") }
	end,

	-- It shows you as you are after three cakes.
	["foil/decor_mirror"] = star(function(make)
		local Shape = make.Shape
		local line = Shape.Outline.smooth({
			{ 0, 0.8 },
			{ 1.7, 1 },
			{ 2.35, 2.1 },
			{ 1.75, 3.9 },
			{ 1.75, 4.9 },
			{ 2.55, 6.6 },
			{ 1.7, 8.2 },
			{ 0, 8.6 },
			{ -1.7, 8.2 },
			{ -2.55, 6.6 },
			{ -1.75, 4.9 },
			{ -1.75, 3.9 },
			{ -2.35, 2.1 },
			{ -1.7, 1 },
		}, 4)
		local points = {}
		for i, p in line do
			points[i] = { p[1], p[2], 0 }
		end
		local frame = Shape.tube(points, function(t)
			return 0.52 + 0.06 * math.sin(t * 2 * math.pi * 14)
		end, { closed = true, sides = 8, smooth = 1, colour = GOLD })
		skin(make, frame, { cut = false, soft = 180 })
		for _, side in { -1, 1 } do
			-- Shoes, pointing out.

			frame:Add(
				skin(
					make,
					Shape.ball(Vector3.new(1.4, 0.95, 2.1), 3, 2.3):Paint(PINK):Turn(0, side * 24, 0),
					{ cut = false, soft = 180 }
				),
				side * 1.65,
				0.46,
				0.55
			)

			frame:Add(
				tin(
					make,
					sausage(Shape, { side * 1.2, 0.8, -0.2 }, { side * 1.7, 0.25, -1.4 }, 0.34, VIOLET, 8)
				)
			)
		end
		local crown = pillow(make, heartline(2.3), 0.55, PINK, { step = 0.2, rim = 0.15 })
		Bits.on(crown, Bits.face(Shape, 1.15, { mood = "laugh", cheeks = 0xFFA6CC }), 0, 0.12, crown, 0.05)
		frame:Add(crown, 0, 9.55, 0)
		-- The glass: sky above, meadow below, all of it bent, and beams of light across.
		local inside = {}
		for i, p in line do
			inside[i] = { p[1] * 0.93, 4.7 + (p[2] - 4.7) * 0.96 }
		end
		local glass = Shape.slab(inside, 0.16, { colour = 0xBDEBFF })
		glass:Paint(function(_, y)
			return Shape.Colour.mix(0xA6F0DC, 0x9FD4FF, math.clamp((y - 1.5) / 6, 0, 1))
		end)
		-- How far a beam reaches to one side before it meets the frame.
		local function reach(y, side)
			local x = 0
			while math.abs(x) < 3 do
				local px, py, inner = x, y - 0.6 * x, false
				for i, p in inside do
					local q = inside[i % #inside + 1]
					if
						(p[2] > py) ~= (q[2] > py)
						and px < p[1] + (py - p[2]) / (q[2] - p[2]) * (q[1] - p[1])
					then
						inner = not inner
					end
				end
				if not inner then
					break
				end
				x += side * 0.04
			end
			return x, y - 0.6 * x
		end
		for _, beam in { { 7.35, 6.65 }, { 7.85, 7.6 }, { 2.3, 1.9 } } do
			local ax, ay = reach(beam[1], -1)
			local bx, by = reach(beam[1], 1)
			local cx, cy = reach(beam[2], 1)
			local dx, dy = reach(beam[2], -1)
			local light = Shape.new()
			light:Quad(
				light:Vertex(dx, dy, 0.1),
				light:Vertex(cx, cy, 0.1),
				light:Vertex(bx, by, 0.1),
				light:Vertex(ax, ay, 0.1),
				0xEAF8FF,
				0,
				0
			)
			glass:Add(light:Minor())
		end
		-- What looks back at you.
		local you = Shape.new()
		you:Add(Bits.eye(Shape, 1.45, { look = { 0.4, -0.3 }, iris = 0x8A5BFF }), -0.62, 6.05, 0)
		you:Add(Bits.eye(Shape, 0.86, { look = { -0.4, 0.2 }, iris = 0x8A5BFF }), 0.8, 6.2, 0)
		you:Add(Bits.disc(Shape, 0.66, 0.42, 0xFFA8CC, 14), -0.82, 4.86, 0.02)
		you:Add(Bits.disc(Shape, 0.46, 0.3, 0xFFA8CC, 12), 0.88, 5.42, 0.02)
		you:Add(Bits.mouth(Shape, 1.5, 1.15):Turn(0, 0, 9), 0.02, 4.55, 0)
		-- Three chins.
		for i = 0, 2 do
			you:Add(Bits.arc(Shape, 1.3 + 0.42 * i, -0.34, 0.13, 0x5E9FD0), 0, 2.75 - 0.42 * i, 0)
		end
		frame:Add(you, 0, 0, 0.1)
		-- What is left of the third cake.
		local cake = open(Shape, { { 0.42, 0 }, { 0.6, 0.6 } }, WHITE, 14, 0)
		cake:Paint(function(x, _, z)
			return if math.sin(math.atan2(z, x) * 7) > 0 then CYAN else WHITE
		end)
		cake:Add(open(Shape, { { 0.72, 0.55 }, { 0.62, 0.85 }, { 0.3, 1.1 }, { 0, 1.2 } }, 0xFFB0D8, 14))
		cake:Add(Shape.ball(0.36, 2):Paint(RED), 0, 1.3, 0)
		local face = tin(make, cake):Move(0.1, 0, 1.75)
		litter(Shape, face, 2.4, 6, 5)
		local list = {}
		for i, at in
			Shape.along({
				closed = true,
				points = (function()
					local ring = {}
					for k, p in line do
						ring[k] = { p[1], p[2], 0.5, 0, 0, 1 }
					end
					return ring
				end)(),
			}, 0.93)
		do
			list[i] = { at[1], at[2], 0.52 }
		end
		local pieces = done(make, frame, face, { points = list, size = 0.34 })
		table.insert(pieces, make.Craft.piece(glass:Calm(0.7), "SmoothPlastic", { reflectance = 0.1 }))
		return pieces
	end),

	-- Six gondolas, one of them always gets a better view.
	["foil/decor_ferris"] = star(function(make)
		local Shape = make.Shape
		local stand = Shape.new()
		for _, z in { -2.1, 2.1 } do
			for _, side in { -1, 1 } do
				stand:Add(
					skin(
						make,
						sausage(Shape, { side * 0.2, 8, z }, { side * 3.7, 0.7, z * 1.16 }, 0.46, SILVER, 10),
						{ cut = false, soft = 180 }
					)
				)
				stand:Add(
					skin(
						make,
						Shape.ball(Vector3.new(1.6, 1.1, 1.4), 3, 2.4):Paint(GOLD),
						{ cut = false, soft = 180 }
					),
					side * 3.8,
					0.62,
					z * 1.2
				)
			end
			stand:Add(tin(make, Shape.ball(1.3, 2):Paint(GOLD)), 0, 8, z)
		end
		-- Four long cushions; between them the cars swing through.
		for _, side in { -1, 1 } do
			stand:Add(
				skin(
					make,
					Shape.box(Vector3.new(9.2, 0.76, 0.95), { round = 0.36, steps = 2, colour = FRAME })
						:Move(0, 0.38, side * 2.45),
					{ cut = false, pale = 0.25 }
				)
			)
			stand:Add(
				skin(
					make,
					Shape.box(Vector3.new(0.95, 0.76, 5.2), { round = 0.36, steps = 2, colour = FRAME })
						:Move(side * 4.4, 0.38, 0),
					{ cut = false, pale = 0.25 }
				)
			)
		end
		local face = Shape.new()
		face:Add(
			Shape.slab(Shape.Outline.rect(8.4, 4.4, 0.2, 1), 0.08, { colour = 0xC9B4FF })
				:Turn(-90, 0, 0)
				:Minor(),
			0,
			0.06,
			0
		)
		for i = -1, 1 do
			face:Add(sticker(Shape, "star", 0.8, GOLD), i * 1.9, 0.4, 2.95)
		end
		litter(Shape, face, 4.6, 7, 6)
		return done(make, stand, face)
	end),
	["foil/decor_ferris_wheel"] = star(function(make)
		-- Turns around z at the origin.
		local Shape = make.Shape
		local wheel = Shape.new()
		-- Two rims and six fat spokes in front: no more, or the cars get lost behind it.
		for _, z in { -1.55, 1.55 } do
			local ring = Shape.tube(
				Bits.ring(40, 5.4),
				if z > 0 then 0.34 else 0.26,
				{ closed = true, sides = if z > 0 then 8 else 6, smooth = 0, colour = FRAME }
			)
			wheel:Add(skin(make, ring, { cut = false, soft = 180, pale = 0.25 }), 0, 0, z)
		end
		local list = {}
		Bits.around(6, function(a)
			local x, y = math.cos(a), math.sin(a)
			wheel:Add(
				skin(
					make,
					Shape.tube({ { x * 0.9, y * 0.9, 1.6 }, { x * 5.3, y * 5.3, 1.55 } }, function(t)
						return 0.5 - 0.16 * t
					end, { sides = 10, smooth = 1, cap = "flat", colour = FRAME, soft = 180 }),
					{ cut = false, soft = 180, pale = 0.25 }
				)
			)
			wheel:Add(
				tin(
					make,
					Bits.post(Shape, { x * 5.4, y * 5.4, -1.8 }, { x * 5.4, y * 5.4, 1.8 }, 0.2, GOLD, 8)
				)
			)
			wheel:Add(tin(make, Shape.ball(Vector3.new(1, 1, 0.5), 2):Paint(GOLD)), x * 5.4, y * 5.4, 1.85)
			for k = 1, 2 do
				local b = a + k * math.pi / 9
				table.insert(list, { math.cos(b) * 5.4, math.sin(b) * 5.4, 1.92 })
			end
		end)
		wheel:Add(
			skin(
				make,
				Bits.post(Shape, { 0, 0, -2.6 }, { 0, 0, 2.6 }, 0.42, GOLD, 10),
				{ cut = false, soft = 180 }
			)
		)
		wheel:Add(
			skin(
				make,
				Bits.post(Shape, { 0, 0, 1.2 }, { 0, 0, 2 }, 1.15, FRAME, 18),
				{ cut = false, pale = 0.25 }
			)
		)
		-- The hub goes round all day: its eyes too.
		local hub = pillow(make, starline(4.1), 0.72, GOLD, { step = 0.34, rim = 0.2 })
		local dizzy = Shape.new()
		for _, side in { -1, 1 } do
			dizzy:Add(Bits.disc(Shape, 1, 1.12, INK, 20), side * 0.56, 0.2, 0)
			dizzy:Add(Bits.disc(Shape, 0.86, 0.98, WHITE, 20), side * 0.56, 0.2, 0.03)
			local swirl = {}
			for i = 0, 17 do
				local a = i / 17 * 3.6 * math.pi
				local r = 0.04 + 0.33 * i / 17
				swirl[i + 1] = { side * math.cos(a) * r, math.sin(a) * r * 1.1, 0 }
			end
			dizzy:Add(
				Shape.tube(swirl, 0.055, { sides = 3, smooth = 0, colour = 0x7A3BE0, soft = 180 })
					:Calm(0.95)
					:Minor(),
				side * 0.56,
				0.2,
				0.06
			)
			dizzy:Add(Bits.disc(Shape, 0.42, 0.26, 0xFFA6CC, 12), side * 1, -0.42, 0)
		end
		dizzy:Add(
			Bits.line(
				Shape,
				{ { -0.42, 0 }, { -0.21, 0.13 }, { 0, 0 }, { 0.21, 0.13 }, { 0.42, 0 } },
				0.11,
				INK
			),
			0,
			-0.62,
			0.02
		)
		Bits.on(hub, dizzy, 0, 0, hub, 0.07)
		wheel:Add(hub, 0, 0, 2.72)
		return done(
			make,
			wheel,
			nil,
			{ points = list, size = 0.5, colours = { 0xFFE38A, 0xFFF3C4, 0xFFD24A } },
			{ contact = 0.12 }
		)
	end),
	["foil/decor_gondola"] = function(make)
		-- Hangs from the origin. White and grey: the row gives it its colour.
		local Shape = make.Shape
		local grey = 0xB8B8B8
		DEEP[grey] = 0x8C8C8C
		local car = pot(Shape, {
			{ 0, -2.6 },
			{ 0.7, -2.55 },
			{ 1.12, -2.2 },
			{ 1.26, -1.6 },
			{ 1.22, -1.42 },
			{ 1.05, -1.5, true },
			{ 0.8, -2.2 },
			{ 0, -2.3 },
		}, WHITE, 20, { smooth = 1 })
		car:Split(function(_, y)
			return 0.14 - math.abs(y + 1.72)
		end, grey)
		local roof = open(
			Shape,
			{ { 0, 0.35 }, { 0.5, 0.22 }, { 1.1, -0.08 }, { 1.42, -0.32 }, { 1.38, -0.5 } },
			WHITE,
			24,
			1,
			{
				wave = function(a, share)
					return 1 + (if share > 0.8 then 0.035 * math.sin(a * 12) else 0)
				end,
			}
		)
		roof:Split(function(x, _, z)
			return math.sin(math.atan2(z, x) * 6)
		end, grey)
		car:Add(roof)
		-- Its light is grey too, so that the colour of the car stays clean.
		car:Soft(70):Paint(function(_, _, _, _, ny, _, colour)
			return Shape.Colour.mix(colour, if ny > 0 then WHITE else 0x909090, 0.4 * math.abs(ny))
		end)
		car:Add(
			Shape.lathe(
				{ { 0, -0.12 }, { 1.36, -0.46 } },
				{ sides = 16, smooth = 0, open = true, colour = grey }
			)
				:Flip()
		)
		for _, side in { -1, 1 } do
			car:Add(Bits.post(Shape, { side * 1.05, -1.6, 0 }, { side * 1.05, -0.3, 0 }, 0.09, 0xF0F0F0, 6))
		end
		local face = Bits.on(
			car,
			Bits.face(Shape, 1.1, { mood = "smile", bead = true, iris = 0x555577, cheeks = grey }),
			0,
			-1.98,
			Shape.new(),
			0.05
		)
		car:Add(face)
		-- Narrow enough to swing between the rims.
		return { make.Craft.piece(car:Scale(0.88, 1, 0.88), "SmoothPlastic", { reflectance = 0.05 }) }
	end,

	-- Rockets in a crate. One of them is shy; the crate finds that funny.
	["foil/decor_rockets"] = star(function(make)
		local Shape = make.Shape
		local crate = Shape.box(Vector3.new(6.6, 2.3, 3.1), { round = 0.4, steps = 2, colour = VIOLET })
			:Move(0, 1.15, 0)
		skin(make, crate, { glint = false })

		-- Cushioned corners.
		for _, side in { -1, 1 } do
			for _, z in { -1.4, 1.4 } do
				crate:Add(
					skin(
						make,
						Shape.ball(Vector3.new(0.9, 2.5, 0.9), 3, 2.6):Paint(CYAN),
						{ cut = false, glint = 0.3 }
					),
					side * 3.1,
					1.2,
					z
				)
			end
		end
		local face = Shape.new()
		-- Shreds of paper the rockets stand in.
		local tones = { GOLD, CYAN, PINK, GREEN, WHITE }
		local shreds = Shape.new()
		for i = 1, 20 do
			local x, z = -2.7 + (i * 1.37) % 5.4, -0.9 + (i * 0.77) % 2
			shreds:Add(
				Shape.tube(
					{ { -0.4, 0, 0 }, { 0, 0.42, 0.1 }, { 0.42, 0.05, 0 } },
					0.11,
					{ sides = 3, smooth = 1, colour = tones[i % 5 + 1], soft = 180 }
				):Turn(0, i * 50, 0),
				x,
				2.25,
				z
			)
		end
		face:Add(tin(make, shreds))
		face:Add(sticker(Shape, "star", 1.35, GOLD):Turn(0, 0, 14), 1.95, 1.15, 1.52)
		face:Add(sticker(Shape, "heart", 0.8, PINK):Turn(0, 0, -12), -2.25, 1.5, 1.52)
		face:Add(sticker(Shape, "star", 0.62, CYAN):Turn(0, 0, 20), -2.2, 0.7, 1.52)
		Bits.on(crate, Bits.face(Shape, 2.4, { mood = "laugh", cheeks = 0xE3A6FF }), -0.15, 1.2, face)
		-- Matches, fast asleep: nobody lights anything today.
		local box = skin(
			make,
			Shape.box(Vector3.new(1.5, 0.75, 0.9), { round = 0.12, steps = 1, colour = RED }):Move(0, 0.38, 0),
			{ glint = false }
		)
		box:Add(nap(Shape, 0.85), -0.1, 0.42, 0.5)
		for i = -1, 1 do
			box:Add(
				Bits.post(Shape, { 0.6, 0.45, i * 0.22 }, { 1.15, 0.5 + 0.1 * i, i * 0.26 }, 0.055, CREAM, 4)
			)
			box:Add(Shape.ball(0.2, 1):Paint(ORANGE):Soft(180), 1.18, 0.5 + 0.1 * i, i * 0.26)
		end
		crate:Add(box:Turn(0, -16, 0):Minor(), 2.6, 0, 2.35)
		litter(Shape, face, 3.6, 7, 7)
		return done(make, crate, face)
	end),
	["foil/decor_rocket"] = function(make)
		-- Stands on the origin. White and grey: the row gives it its colour.
		local Shape = make.Shape
		local grey = 0xB4B4B4
		local rocket =
			open(Shape, { { 0.5, 0.35 }, { 0.68, 0.7 }, { 0.72, 1.6 }, { 0.68, 2.55, true } }, WHITE, 18, 1)
		rocket:Split(function(x, y, z)
			return math.min(math.sin(math.atan2(z, x) * 1 + y * 5), 0.95 - y)
		end, grey)
		rocket:Add(open(Shape, {
			{ 0.7, 2.4 },
			{ 1, 2.42 },
			{ 0.95, 2.62 },
			{ 0.66, 3.35 },
			{ 0.28, 4.05 },
			{ 0, 4.35 },
		}, 0xE4E4E4, 18, 1))
		for i = 0, 2 do
			local a = i / 3 * 360 + 90
			rocket:Add(
				Shape.slab(
					Shape.Outline.smooth(
						{ { 0, 1.1 }, { 0.35, 0.75 }, { 0.62, 0.1 }, { 0.5, -0.12 }, { 0, 0.3 } },
						2
					),
					0.16,
					{ round = 0.05, steps = 1, colour = grey }
				)
					:Move(0.55, 0.2, 0)
					:Turn(0, a, 0)
			)
		end
		rocket:Soft(60):Paint(function(_, _, _, nx, ny, nz, colour)
			local light = -0.36 * nx + 0.6 * ny + 0.5 * nz
			return Shape.Colour.mix(colour, if light > 0 then WHITE else 0x909090, 0.4 * math.abs(light))
		end)
		rocket:Add(Shape.ball(0.36, 2):Soft(180):Paint(0xFFFFFF), 0, 4.4, 0)
		rocket:Add(Bits.post(Shape, { 0, -1, -0.62 }, { 0, 2, -0.72 }, 0.1, 0xF0D8B0, 5))
		-- A window of light down its left side.
		Bits.on(rocket, Bits.disc(Shape, 0.12, 0.8, WHITE, 8), -0.46, 1.9, rocket, 0.03)
		rocket:Add(
			Bits.on(
				rocket,
				Bits.face(Shape, 1.05, { mood = "wow", bead = true, iris = 0x55557A, cheeks = false }),
				0,
				1.72,
				Shape.new(),
				0.05
			)
		)
		return { make.Craft.piece(rocket, "SmoothPlastic", { reflectance = 0.05 }) }
	end,

	-- A river that goes round, and ducks that do not mind.
	["foil/decor_river"] = star(function(make)
		local Shape = make.Shape
		-- The rim: twelve cushions welded together.
		local pool = Shape.tube(Bits.ring(36, 5.2, true), function(t)
			return 0.68 + 0.14 * math.abs(math.sin(t * 12 * math.pi)) ^ 0.6
		end, { closed = true, sides = 10, smooth = 1, colour = CYAN }):Move(0, 0.75, 0)
		facet(pool, function(x, _, z)
			return if math.sin(math.atan2(z, x) * 6) > 0 then WHITE else CYAN
		end)
		pool:Turn(0, 15, 0)
		skin(make, pool, { cut = false, soft = 180 })
		window(Shape, pool, 0.32)
		-- The island, a palm of balloons, coconuts, a crab that watches.
		pool:Add(
			skin(
				make,
				pot(
					Shape,
					{ { 0, 1.75 }, { 0.9, 1.6 }, { 1.7, 1.05 }, { 2.05, 0.4 } },
					0xFFE28A,
					20,
					{ open = true }
				),
				{ cut = false }
			)
		)
		pool:Add(
			skin(
				make,
				chain(
					Shape,
					{ { 0, 1.5, 0 }, { 0.12, 2.7, 0 }, { 0.36, 3.85, 0 }, { 0.6, 4.9, 0 } },
					0.44,
					{ ORANGE, GOLD },
					9
				),
				{ cut = false }
			)
		)
		Bits.around(6, function(a, i)
			local leaf = pillow(make, Shape.Outline.leaf(3, 1.35, 9), 0.2, GREEN, {
				step = 0.36,
				rim = 0.13,
				rings = { 0, 0.35 },
			})
			-- Bent over like a palm leaf: up, then down to the tip.
			leaf:Turn(-90, 0, 0):Warp(function(x, y, z)
				local far = -z
				return x, y + 0.55 * far - 0.27 * far * far - 0.22 * math.abs(x), z
			end)
			pool:Add(leaf:Turn(0, math.deg(a), 0), 0.62, 4.95 + 0.05 * (i % 2), 0)
		end, 0.3)
		local small = Shape.new()
		for i = 0, 2 do
			small:Add(
				Shape.ball(0.62, 2):Paint(0xB8652E),
				0.62 + 0.42 * math.cos(i * 2.1 + 0.9),
				4.72,
				0.42 * math.sin(i * 2.1 + 0.9)
			)
		end
		local crab = Shape.ball(Vector3.new(1, 0.6, 0.7), 2):Paint(RED)
		for _, side in { -1, 1 } do
			crab:Add(Bits.post(Shape, { side * 0.18, 0.2, 0.1 }, { side * 0.22, 0.52, 0.12 }, 0.06, RED, 4))
			crab:Add(Shape.ball(Vector3.new(0.42, 0.34, 0.3), 1):Paint(RED), side * 0.68, 0.2, 0.2)
			crab:Add(
				Shape.ball(Vector3.new(0.18, 0.3, 0.16), 1):Paint(RED):Turn(0, 0, side * 20),
				side * 0.72,
				0.42,
				0.2
			)
		end
		small:Add(crab, -0.75, 1.35, 1.05)
		local face = tin(make, small)
		for _, side in { -1, 1 } do
			face:Add(Bits.disc(Shape, 0.36, 0.42, INK, 12), -0.75 + side * 0.22, 1.98, 1.24)
			face:Add(Bits.disc(Shape, 0.28, 0.34, WHITE, 12), -0.75 + side * 0.22, 1.98, 1.26)
			face:Add(Bits.disc(Shape, 0.15, 0.2, INK, 10), -0.69 + side * 0.22, 1.97, 1.28)
		end
		face:Add(Bits.arc(Shape, 0.3, -0.1, 0.06, INK), -0.75, 1.42, 1.42)
		-- The valve, and the pool's own face: drowsy with all this going round.
		Bits.on(
			pool,
			Bits.face(
				Shape,
				1.45,
				{ mood = "smirk", look = { 0.9, 0.5 }, iris = 0xFF8A3C, cheeks = 0xFF9FC8 }
			),
			0,
			0.78,
			face
		)
		face:Add(
			tin(
				make,
				open(
					Shape,
					{ { 0.22, 0 }, { 0.18, 0.3 }, { 0.3, 0.34 }, { 0.3, 0.5 }, { 0, 0.52 } },
					RED,
					10,
					0
				)
			),
			4.1,
			1.35,
			3.2
		)
		litter(Shape, face, 5.7, 6, 8)
		for i, at in { { 5.3, 3, 0.9 }, { -5.4, 2.9, 0.8 }, { -5.9, 1.4, 0.7 } } do
			face:Add(Bits.tuft(Shape, at[3], 0x4FBF45, 5, i), at[1], 0, at[2])
		end
		local water = open(Shape, { { 4.75, 0.62 }, { 3.4, 0.66 }, { 1.4, 0.7 } }, 0x43BDFF, 36, 0)
		water:Fine(1.1)
		water:Split(function(x, _, z)
			local r, a = math.sqrt(x * x + z * z), math.atan2(z, x)
			-- Streaks that go round with the ducks.
			return math.sin(r * 5.2 + 0.7 * math.sin(a * 3)) * math.sin(a * 4 + r * 1.4) - 0.52
		end, 0xE9FBFF)
		return make.Craft.pieces(
			done(make, pool, face, nil, { contact = 0.16 }),
			{ make.Craft.piece(water, "SmoothPlastic", { transparency = 0.06, reflectance = 0.1 }) }
		)
	end),
	["foil/decor_duck"] = function(make)
		-- Swims with y = 0 at the water.
		local Shape = make.Shape
		local duck = Shape.ball(Vector3.new(1.95, 1.35, 2.3), 3):Paint(DUCK):Move(0, 0.32, -0.1)
		duck:Add(Shape.ball(Vector3.new(1.55, 1.5, 1.5), 3):Paint(DUCK), 0, 1.45, 0.45)
		duck:Add(Shape.ball(Vector3.new(0.6, 0.5, 1.1), 2):Paint(DUCK):Turn(48, 0, 0), 0, 0.92, -1.15)
		for _, side in { -1, 1 } do
			duck:Add(
				Shape.ball(Vector3.new(0.34, 0.75, 1.25), 2):Paint(ORANGE):Turn(0, 0, -side * 14),
				side * 0.95,
				0.45,
				-0.2
			)
		end
		skin(make, duck, { cut = false, glint = false, soft = 180 })
		local small =
			Shape.ball(Vector3.new(0.9, 0.3, 0.75), 3, 2.4):Paint(ORANGE):Turn(-10, 0, 0):Move(0, 1.32, 1.3)
		small:Add(
			Shape.ball(Vector3.new(0.7, 0.2, 0.55), 2, 2.4):Paint(0xE0541C):Turn(14, 0, 0),
			0,
			1.13,
			1.2
		)
		-- A paper cap: the admiral of this river.
		small:Add(
			Shape.slab(
				{ { -0.72, 0 }, { 0.72, 0 }, { 0.42, 0.28 }, { 0, 0.72 }, { -0.42, 0.28 } },
				0.4,
				{ round = 0.12, steps = 1, colour = WHITE }
			),
			0,
			2.02,
			0.4
		)
		local face = tin(make, small)
		face:Add(sticker(Shape, "heart", 0.42, PINK, 0.05), 0, 2.28, 0.6)
		for _, side in { -1, 1 } do
			Bits.on(
				duck,
				Bits.eye(Shape, 0.62, { look = { -side * 0.3, 0.2 }, iris = 0x2F7BE0 }),
				side * 0.4,
				1.68,
				face,
				0.04
			)
			Bits.on(duck, Bits.disc(Shape, 0.3, 0.2, 0xFF9A5A, 10), side * 0.62, 1.28, face, 0.03)
		end
		return done(make, duck, face)
	end,

	-- A robot with eight things to hit.
	["foil/decor_drummer"] = star(function(make)
		local Shape = make.Shape
		local kit = Shape.new()
		-- A drum standing up: a foil shell with white stripes, white skins, hoops of gold.
		local function drum(r, tall, colour, sides)
			local out = open(Shape, {
				{ 0, tall / 2 + 0.04 },
				{ r, tall / 2 },
				{ r * 1.03, 0 },
				{ r, -tall / 2 },
				{ 0, -tall / 2 },
			}, colour, sides, 0)
			facet(out, function(x, _, z)
				if math.sqrt(x * x + z * z) < r * 0.8 then
					return 0xF4F6FF
				end
				return if math.floor((math.atan2(z, x) / math.pi + 1) * sides / 2) % 4 == 0
					then WHITE
					else colour
			end)
			skin(make, out, { cut = false, glint = false })
			for _, side in { -1, 1 } do
				out:Add(
					tin(
						make,
						Shape.tube(
							Bits.ring(sides, r * 1.02, true),
							0.15,
							{ closed = true, sides = 4, smooth = 0, colour = GOLD }
						)
					),
					0,
					side * tall / 2,
					0
				)
			end
			return out
		end
		local bass = drum(1.75, 2, PINK, 24)
		kit:Add(bass:Turn(90, 0, 0), 0, 1.9, 1.6)
		for _, side in { -1, 1 } do
			local tom = drum(1.12, 1, if side < 0 then CYAN else GREEN, 20)
			kit:Add(tom:Turn(20, 0, 0), side * 1.42, 4.05, 1.4)
			-- A cymbal on three feet.
			kit:Add(tin(make, Bits.post(Shape, { side * 3, 0.5, 1 }, { side * 3, 5.5, 1 }, 0.11, SILVER, 7)))
			for foot = 0, 2 do
				local a = foot * 2.1 + 0.5
				kit:Add(
					tin(
						make,
						Bits.post(
							Shape,
							{ side * 3, 1, 1 },
							{ side * 3 + math.cos(a) * 0.62, 0.12, 1 + math.sin(a) * 0.8 },
							0.09,
							SILVER,
							5
						)
					)
				)
			end
			local plate = pot(Shape, {
				{ 0, 0.32 },
				{ 0.42, 0.24 },
				{ 0.52, 0.09 },
				{ 1, 0.03 },
				{ 1.1, 0.02 },
				{ 1.55, -0.08 },
				{ 0, -0.12 },
			}, GOLD, 22, { smooth = 0 })
			facet(plate, function(x, y, z)
				local r = math.sqrt(x * x + z * z)
				return if y > 0 and r > 0.98 and r < 1.12 then ORANGE else GOLD
			end)
			kit:Add(
				skin(make, plate, { glint = false, cut = false }):Turn(14, 0, side * -12),
				side * 3,
				5.25,
				1
			)
			kit:Add(tin(make, Shape.ball(0.3, 1):Paint(PINK)), side * 3, 5.62, 1)
			-- The shoes of the drummer beside the big drum.
			kit:Add(
				skin(
					make,
					sausage(Shape, { side * 0.6, 1.4, -1.2 }, { side * 1.9, 0.7, 0 }, 0.4, VIOLET, 8),
					{ cut = false }
				)
			)
			kit:Add(
				skin(make, Shape.ball(Vector3.new(0.9, 0.7, 1.4), 3, 2.4):Paint(CYAN)),
				side * 2,
				0.34,
				0.4
			)
		end
		-- The drummer: a silver chest in braces, on a round stool.
		local chest = skin(
			make,
			Shape.ball(Vector3.new(2.9, 3, 2.2), 4, 3):Paint(SILVER),
			{ cut = false, soft = 180, glint = false }
		)
		local face = Shape.new()
		chest:Add(sticker(Shape, "heart", 0.8, RED), 0, 0.15, 1.08)
		kit:Add(chest, 0, 4.15, -1.6)
		kit:Add(tin(make, sausage(Shape, { 0, 2.9, -1.6 }, { 0, 0.7, -1.6 }, 0.5, VIOLET, 8)))
		kit:Add(
			tin(make, open(Shape, { { 0, 0.75 }, { 1.2, 0.62 }, { 1.75, 0.3 }, { 1.7, 0 } }, VIOLET, 18)),
			0,
			0,
			-1.6
		)
		-- The big drum counts the beats and squints at each.
		face:Add(
			Bits.face(Shape, 2.1, { mood = "wow", iris = 0xFF4F9A, brows = true, look = { 0, 0.9 } }),
			0,
			1.92,
			2.7
		)
		litter(Shape, face, 3.4, 6, 9)
		return done(make, kit, face, nil, { contact = 0.18 })
	end),
	["foil/decor_drummer_head"] = function(make)
		local Shape = make.Shape
		local head = Shape.ball(Vector3.new(3.2, 2.4, 2.4), 5, 3.2):Paint(CYAN):Move(0, 1.2, 0)
		skin(make, head, { line = -0.42, glint = 0.14 })
		head:Add(seam(Shape, head, function(_, _, z)
			return z
		end, 0.2, CYAN))
		-- A quiff of foil and headphones.
		local hair = Shape.new()
		for i = -1, 1 do
			hair:Add(
				sausage(
					Shape,
					{ i * 0.55, 2.2, -0.1 },
					{ i * 0.85 + 0.35, 3.3 - 0.15 * math.abs(i), 0.75 },
					0.44,
					if i == 0 then GOLD else PINK,
					8,
					{ -0.1, 0.35, -0.2 }
				)
			)
		end
		head:Add(tin(make, hair))
		local small = Shape.tube(
			{ { -1.7, 1.3, 0 }, { -1.45, 2.3, 0 }, { 0, 2.62, 0 }, { 1.45, 2.3, 0 }, { 1.7, 1.3, 0 } },
			0.13,
			{ sides = 6, smooth = 2, colour = VIOLET }
		)
		for _, side in { -1, 1 } do
			small:Add(Shape.ball(Vector3.new(0.55, 1.15, 1.15), 3, 2.6):Paint(VIOLET), side * 1.68, 1.2, 0)
		end
		local face = tin(make, small)
		Bits.on(
			head,
			Bits.face(
				Shape,
				2.35,
				{ mood = "laugh", open = true, iris = 0x35C08A, look = { 0, -0.5 }, cheeks = false }
			),
			0,
			1.28,
			face
		)
		for _, side in { -1, 1 } do
			Bits.on(head, Bits.disc(Shape, 0.5, 0.32, 0xFF9FD0, 12), side * 1.02, 0.78, face)
		end
		return done(make, head, face)
	end,
	["foil/decor_drummer_arm"] = function(make)
		-- From the shoulder at the origin along +z, with its stick.
		local Shape = make.Shape
		local arm = chain(Shape, { { 0, 0, 0 }, { 0, -0.6, 1 }, { 0, -0.2, 1.9 } }, 0.4, { VIOLET, PINK }, 8)
		arm:Add(Shape.ball(0.85, 2):Paint(CYAN), 0, -0.16, 1.95)
		skin(make, arm, { cut = false, glint = false })
		local stick = Bits.post(Shape, { 0, -0.3, 1.5 }, { 0, 0.3, 3.55 }, 0.1, 0xFFE3B0, 6)
		stick:Add(Shape.ball(0.42, 2):Paint(RED), 0, 0.32, 3.6)
		return done(make, arm, tin(make, stick))
	end,
}
