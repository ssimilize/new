-- Sneezy Spring: everything wakes up, sprouts and sneezes. In the ink of the ranch, fresh and wet.
local Bits = require(script.Parent.Parent.Bits)

local GOLD, INK, WHITE, CREAM = 0xFFD43F, Bits.INK, Bits.WHITE, Bits.CREAM
local FRESH, LEAF, PINK, DEEP, BUTTER, SKY, SOIL =
	0x7ED957, 0x3FA65A, 0xFFA9C9, 0xFF6F9F, 0xFFE27A, 0x8FD8FF, 0x8A5A3C
local WOOD, STONE, RED, ORANGE, STRAW = 0xD08A4E, 0xB9BFDD, 0xFF5A5F, 0xFF9238, 0xF6CF6A
local SIDES = { -1, 1 }
local V, FRONT = Vector3.new, Vector3.zAxis
local new, angles = CFrame.new, CFrame.Angles
local rad, sin, cos, max, min, pi = math.rad, math.sin, math.cos, math.max, math.min, math.pi
local abs, floor, sqrt, clamp, ceil, atan2 =
	math.abs, math.floor, math.sqrt, math.clamp, math.ceil, math.atan2

--[[
	The ink line needs fewer triangles than the body it goes around: nobody sees its corners. So each thing is made twice:
	once with this coarse set of builders for the line (make.rough), once properly.
]]
local COARSE = { 1, 1, 2, 3, 3, 4 }
local function coarse(S)
	local out = { Rough = true }
	local function whole(shape)
		shape.Split = function(self)
			return self
		end
		return shape
	end
	local function less(options, more)
		local copy = table.clone(options or {})
		for key, value in more(copy) do
			copy[key] = value
		end
		return copy
	end
	function out.ball(size, detail, square)
		local wide = if type(size) == "number" then size else max(size.X, size.Y, size.Z)
		local d = detail or 4
		return whole(
			S.ball(size, if (d == 2 and wide > 0.9) or (d == 4 and wide < 1.8) then 2 else COARSE[d], square)
		)
	end
	function out.tube(points, radius, options)
		return whole(S.tube(
			points,
			radius,
			less(options, function(o)
				local thin = type(radius) == "number" and radius < 0.17
				return {
					sides = if thin then min(o.sides, 4) else max(5, ceil((o.sides or 8) * 0.68)),
				}
			end)
		))
	end
	function out.lathe(profile, options)
		return whole(S.lathe(
			profile,
			less(options, function(o)
				return { sides = max(7, ceil((o.sides or 14) * 0.7)) }
			end)
		))
	end
	for _, name in { "puff", "bunch" } do
		out[name] = function(balls, options)
			return whole(S[name](
				balls,
				less(options, function(o)
					return {
						detail = if name == "puff" then max(3, o.detail - 1) else max(2, o.detail - 2),
					}
				end)
			))
		end
	end
	return setmetatable(out, { __index = S })
end

-- star: a landmark of at most 6,000 triangles; inked: 2,500.
local R = {}
local function inked(name, build)
	local function run(make)
		local rough = { Shape = coarse(make.Shape), Craft = make.Craft, name = make.name, rough = true }
		return build(setmetatable({ twin = build(rough, rough.Shape) }, { __index = make }), make.Shape)
	end
	R["spring/decor_" .. name] = run
	return run
end
local function star(name, build)
	R["spring/decor_" .. name] = { landmark = true, make = inked(name, build) }
end

local function cel(make, shape, shade)
	local S = make.Shape
	local L = S.LIGHT
	if make.rough then
		return shape
	end
	shape:Paint(function(_, _, _, nx, ny, nz, colour)
		local light = nx * L[1] + ny * L[2] + nz * L[3]
		return if light > 0.1 then colour else S.Colour.dark(colour, shade or 0.2)
	end)
	return shape:Calm(0.7):Minor()
end

local BARE = { trim = false }
-- Two tones with one clean edge, and ink around it. What is drawn on comes after. `scale`: the whole of it, not its line.
local function toon(make, shape, face, line, options)
	local o = options or {}
	local S = make.Shape
	local L, Colour = S.LIGHT, S.Colour
	if o.trim ~= false then
		Bits.trim(shape, o.floor)
	end
	shape:Scale(o.scale or 1)
	if make.rough then
		return shape
	end
	-- Shadows of spring are never grey: yellow turns to orange, pink to a deeper pink.
	local function shadow(colour)
		local r, g, b = Colour.split(colour)
		local a = (o.shade or 0.27) * (1.2 - 0.55 * Colour.bright(colour))
		local warm = clamp((r - b) / 150, 0, 1)
		local red = max(warm, clamp((r - max(g, b)) / 90, 0, 1))
		return Colour.rgb(r * (1 - a * (0.9 - 0.8 * red)), g * (1 - a), b * (1 - a * (0.5 + 0.4 * warm)))
	end
	-- Small bodies get their shadow without a cut edge: nobody sees one there, and it costs triangles.
	local small, owner = {}, {}
	for index, part in shape:Fit() do
		small[index] = max(part.sx, part.sy, part.sz) < (o.cut or 1.9)
	end
	for t, index in shape.o do
		for k = 0, 2 do
			owner[shape.f[t * 3 - k]] = small[index] or false
		end
	end
	local corners = shape:Corners()
	for i, n in shape.f do
		local m = corners.id[i]
		if owner[n] and corners.x[m] * L[1] + corners.y[m] * L[2] + corners.z[m] * L[3] < 0.03 then
			shape.c[i] = shadow(shape.c[i])
		end
	end
	shape:Split(
		function(_, _, _, nx, ny, nz, m)
			return if owner[corners.v[m]] then 1 else nx * L[1] + ny * L[2] + nz * L[3] - 0.03
		end,
		nil,
		function(_, _, _, _, _, _, colour)
			return shadow(colour)
		end
	)
	shape:Calm(0.8):Hull(line, INK, { of = make.twin, uneven = 0.3, below = 0.45 })
	if face then
		shape:Add(face:Scale(o.scale or 1))
	end
	return { make.Craft.piece(shape, "SmoothPlastic") }
end

-- ─── The hand of this file ───────────────────────────────────────────────────────────
local disc = Bits.disc
local function place(x, y, z, tilt, turn, roll)
	return new(x, y, z) * angles(rad(tilt), rad(turn), rad(roll))
end
-- Rows of numbers written down: "x y z, x y z"; side = -1 mirrors them.
local function P(text, side)
	local out = {}
	for point in string.gmatch(text, "[^,]+") do
		local row = {}
		for number in string.gmatch(point, "%S+") do
			table.insert(row, tonumber(number))
		end
		row[1] *= side or 1
		table.insert(out, row)
	end
	return out
end

local function on(S, body, thing, x, y, into, lift, flat)
	return if S.Rough then into else Bits.on(body, thing, x, y, into, lift, flat)
end

-- Leaves out the triangles whose three corners a, b, c (numbers of vertices) are `hidden`.
local function filter(shape, hidden)
	local f, c, k, g, o = {}, {}, {}, {}, {}
	for t = 1, #shape.o do
		local i = t * 3 - 2
		if not hidden(shape.f[i], shape.f[i + 1], shape.f[i + 2]) then
			table.move(shape.f, i, i + 2, #f + 1, f)
			table.move(shape.c, i, i + 2, #c + 1, c)
			table.insert(k, shape.k[t])
			table.insert(g, shape.g[t])
			table.insert(o, shape.o[t])
		end
	end
	shape.f, shape.c, shape.k, shape.g, shape.o = f, c, k, g, o
	return shape:Touch()
end

-- The same for those that lie wholly where `hidden(x, y, z)` says.
local function drop(shape, hidden)
	local x, y, z = shape.x, shape.y, shape.z
	return filter(shape, function(a, b, c)
		return hidden(x[a], y[a], z[a]) and hidden(x[b], y[b], z[b]) and hidden(x[c], y[c], z[c])
	end)
end

-- A belly in another colour.
local function bib(shape, colour, y, wide, high)
	shape:Split(function(px, py, pz)
		return if pz < 0.05 then -1 else 1 - (px / wide) ^ 2 - ((py - y) / high) ^ 2
	end, colour)
end

-- Another colour for every triangle whose middle says so.
local function dye(shape, tone)
	local f, x, y, z = shape.f, shape.x, shape.y, shape.z
	for t = 1, #f, 3 do
		local a, b, c = f[t], f[t + 1], f[t + 2]
		local colour = tone((x[a] + x[b] + x[c]) / 3, (y[a] + y[b] + y[c]) / 3, (z[a] + z[b] + z[c]) / 3)
		if colour then
			shape.c[t], shape.c[t + 1], shape.c[t + 2] = colour, colour, colour
		end
	end
	return shape
end

-- For what is drawn on: lines are ribbons that face +z, not tubes. Nobody sees their other side.
local function flat(S)
	return setmetatable({
		tube = function(points, radius, options)
			local out = S.tube(points, function(t)
				return radius(t) * min(1.1, 0.4 + 9 * min(t, 1 - t))
			end, {
				sides = 2,
				smooth = options.smooth,
				up = FRONT,
				open = true,
				colour = options.colour,
				soft = 180,
			})
			local x, y = out.x, out.y
			return filter(out, function(a, b, c)
				return (x[b] - x[a]) * (y[c] - y[a]) <= (y[b] - y[a]) * (x[c] - x[a])
			end)
		end,
	}, { __index = S })
end

local function ribbon(name)
	return function(S, ...)
		return Bits[name](flat(S), ...)
	end
end
local stroke, mien, bead, curve = ribbon("line"), ribbon("face"), ribbon("eye"), ribbon("arc")

local function ball(S, size, colour, detail)
	return S.ball(size, detail or 2):Soft(180):Paint(colour)
end

-- cap = "open": without its ends, where they are inside something.
local function rod(S, points, radius, colour, sides, smooth, cap)
	return S.tube(if type(points) == "string" then P(points) else points, radius, {
		sides = sides or 6,
		smooth = smooth or 1,
		cap = cap or "round",
		open = cap == "open",
		colour = colour,
		soft = if cap == "flat" then 60 else 180,
	})
end

local function hoop(S, radius, thick, colour, count, flat, sides)
	return S.tube(
		Bits.ring(count or 14, radius, flat),
		thick,
		{ sides = sides or 5, smooth = 1, closed = true, colour = colour, soft = 180 }
	)
end

-- A chest, a plank, a sign: its corners cut off, its edges broken.
local function box(S, x, y, z, colour, round)
	local a, b, r = x / 2, y / 2, round or 0.12
	local line = {
		{ a - r, -b },
		{ a, r - b },
		{ a, b - r },
		{ a - r, b },
		{ r - a, b },
		{ -a, b - r },
		{ -a, r - b },
		{ r - a, -b },
	}
	return S.slab(line, z, { round = if S.Rough then 0 else min(r, z / 2) * 0.7, steps = 1, colour = colour })
end

-- A flat sign facing +z, its corners counter-clockwise.
local function poly(S, points, colour)
	local out = S.new()
	for _, p in points do
		out:Vertex(p[1], p[2], p[3] or 0)
	end
	for i = 2, #points - 1 do
		out:Triangle(1, i, i + 1, S.Colour.of(colour), -1, 0)
	end
	return out:Calm(0.95):Minor()
end

local function bar(S, x, y, w, h, colour)
	local a, b = w / 2, h / 2
	return poly(S, { { x - a, y - b }, { x + a, y - b }, { x + a, y + b }, { x - a, y + b } }, colour)
end

-- A flat heart with its own ink.
local function heart(S, size, colour)
	local out = S.new()
	for i, row in { { size * 1.28, INK }, { size, S.Colour.of(colour) } } do
		local middle = out:Vertex(0, 0, i * 0.02)
		for k = 0, 12 do
			local a, s = k / 13 * 2 * pi, row[1]
			local up = 0.4 * cos(a) - 0.155 * cos(2 * a) - 0.06 * cos(3 * a) - 0.03 * cos(4 * a)
			out:Vertex(-s * 0.5 * sin(a) ^ 3, s * up, i * 0.02)
		end
		for k = 1, 13 do
			out:Triangle(middle, middle + k, middle + k % 13 + 1, row[2], -1, 0)
		end
	end
	return out:Calm(0.95):Minor()
end

-- A leaf or a petal along points, flat, thin at both ends.
local function leaf(S, points, wide, colour, sides, smooth)
	return S.tube(
		if type(points) == "string" then P(points) else points,
		function(t)
			return wide * max(0, sin((0.06 + 0.94 * t) * pi)) ^ 0.75 + 0.015
		end,
		{ sides = sides or 5, smooth = smooth or 1, flat = 0.24, cap = "point", colour = colour, soft = 180 }
	)
end

-- A flat oval, for wings.
local function oval(S, w, h, colour)
	local line = {}
	for i = 0, 10 do
		local a = i / 11 * 2 * pi
		line[i + 1] = { cos(a) * w / 2, sin(a) * h / 2 }
	end
	return S.slab(line, 0.12, { colour = colour })
end

-- A bow on a present, facing +z.
local function bow(S, wide, colour)
	local out = ball(S, wide * 0.24, colour, 1):Move(0, 0, wide * 0.05)
	for _, side in SIDES do
		out:Add(
			ball(S, V(wide * 0.52, wide * 0.4, wide * 0.24), colour, 1):Turn(0, 0, side * 20),
			side * wide * 0.29,
			wide * 0.06,
			0
		)
	end
	return out
end

-- The light on something wet or shiny.
local function gleam(S, body, x, y, size, into)
	return on(S, body, disc(S, size, size * 0.5, WHITE, 9):Turn(0, 0, 32), x, y, into, 0.04)
end

--[[
	A real eye: a white ball with a lid of skin, a deep iris on it. Gives the ball and what is drawn on it.
	  lid    0.45 = wide open, 0 = half asleep       skin   colour of the lid      look   { x, y } from -1 to 1
]]
local function eye(make, size, o)
	local S = make.Shape
	local r = size / 2
	local white = ball(S, size, WHITE, 3)
	white:Split(function(_, py, pz)
		return (py * 0.9 - pz * 0.45) / r - (o.lid or 0.4)
	end, o.skin)
	drop(white, function(_, _, pz)
		return pz < -0.25 * r
	end)
	local small = S.new()
	if make.rough then
		return white, small
	end
	local wide = size * (o.iris or 0.64)
	local tone = S.Colour.of(o.colour or 0x2E7FC2)
	local iris = disc(S, wide * 1.12, wide * 1.22, INK, 16)
	local deep, pale = S.Colour.dark(tone, 0.45), S.Colour.light(tone, 0.35)
	iris:Add(disc(S, wide * 0.94, wide * 1.04, deep, 16, pale), 0, 0, 0.015)
	iris:Add(disc(S, wide * 0.56, wide * 0.68, INK, 12), 0, wide * 0.03, 0.03)
	iris:Add(disc(S, wide * 0.36, wide * 0.4, WHITE, 9), -wide * 0.18, wide * 0.26, 0.045)
	iris:Add(disc(S, wide * 0.16, wide * 0.17, WHITE, 7), wide * 0.2, -wide * 0.22, 0.045)
	if o.clip then
		-- Half shut: the lid lies across the iris, with its line.
		iris:Warp(function(a, b, c)
			return a, min(b, o.clip * size + 0.06 * (b - o.clip * size)), c
		end)
		local lid = {
			{ -size * 0.42, o.clip * size - 0.02, 0.05 },
			{ 0, o.clip * size + 0.03, 0.05 },
			{ size * 0.42, o.clip * size - 0.02, 0.05 },
		}
		iris:Add(stroke(S, lid, size * 0.09, INK))
	end
	local look = o.look or { 0, 0 }
	Bits.on(white, iris, look[1] * r * 0.4, look[2] * r * 0.4, small, 0.03)
	return white, small
end

local function cheeks(S, body, x, y, size, into, colour)
	for _, side in SIDES do
		on(S, body, disc(S, size, size * 0.66, colour or 0xFF8FA8, 13), x[1] + side * x[2], y, into, 0.04)
	end
end

-- What the lawn leaves around a foot: "x z height flower?", the flower white, pink or yellow.
local function lawn(make, small, places)
	local S = make.Shape
	if make.rough then
		return
	end
	for i, at in P(places) do
		small:Add(
			cel(make, Bits.tuft(S, at[3], if i % 2 == 0 then LEAF else 0x57BF4A, 5, i)),
			at[1],
			0,
			at[2]
		)
		if at[4] then
			local flower = cel(make, Bits.flower(S, 0.85, ({ WHITE, PINK, BUTTER })[at[4]])):Turn(38, 0, 0)
			small:Add(flower, at[1] + 0.1, at[3] * 0.95, at[2] + 0.25)
		end
	end
end

-- Water seen from above in clean tones, its edge given by radius(angle).
local function pool(S, radius, y)
	local out = S.new()
	local count = 28
	for i, tone in { { 1.02, 0xDDF8FF }, { 0.88, SKY }, { 0.58, 0x66BFF6 } } do
		local middle = out:Vertex(0, y + i * 0.02, 0)
		for k = 1, count do
			local a = k / count * 2 * pi
			local r = radius(a) * (tone[1] + (if i > 1 then 0.03 * sin(5 * a + i * 2) else 0))
			out:Vertex(cos(a) * r, y + i * 0.02, sin(a) * r)
		end
		for k = 1, count do
			out:Triangle(middle, middle + k % count + 1, middle + k, tone[2], -1, 0)
		end
	end
	return out:Calm(0.95):Minor()
end

-- Rings of light on water, open where the wave breaks: { x, z, radius, from, to }.
local function ripples(S, small, y, places)
	for _, at in places do
		local out = S.new()
		local count = 12
		for i = 0, count do
			local a = rad(at[4] + (at[5] - at[4]) * i / count)
			local w = at[3] + 0.11 * (0.25 + 0.75 * sin(i / count * pi))
			out:Vertex(cos(a) * at[3], 0, sin(a) * at[3])
			out:Vertex(cos(a) * w, 0, sin(a) * w)
		end
		for n = 1, count * 2, 2 do
			out:Triangle(n, n + 2, n + 1, WHITE, -1, 0)
			out:Triangle(n + 1, n + 2, n + 3, WHITE, -1, 0)
		end
		small:Add(out:Calm(0.95):Minor(), at[1], y, at[2])
	end
end

-- A rubber duck looking to +z, its water line at 0.
local function duck(make, out, small, place, size)
	local S = make.Shape
	local body = ball(S, V(0.95, 0.74, 1.2), GOLD, 2):Move(0, 0.2, 0)
	body:Add(leaf(S, "0 0.25 -0.35, 0 0.5 -0.62, 0 0.85 -0.75", 0.2, GOLD))
	body:Add(ball(S, 0.78, GOLD, 2):Turn(0, 0, 20), 0, 0.82, 0.3)
	body:Add(ball(S, V(0.42, 0.18, 0.42), ORANGE, 1), 0, 0.74, 0.68)
	local face = S.new()
	for _, side in SIDES do
		on(S, body, bead(S, 0.21, { bead = true }), side * 0.17, 0.93, face, 0.02)
	end
	out:Add(body:Scale(size), place)
	small:Add(face:Scale(size), place)
end

--[[
	A frog looking to +z, its seat at the origin. skin, belly, deep = its colours; lid, look, iris of its eyes; big = size of
	the eyes; draw(body, out, small) adds its mouth and whatever makes it somebody.
]]
local function frog(make, o)
	local S = make.Shape
	local w = o.wide or 1
	local out = S.puff({
		{ 0, 0.74, -0.12, 0.8 * w },
		{ -0.4 * w, 1.28, 0.1, 0.62 },
		{ 0.4 * w, 1.28, 0.1, 0.62 },
		{ 0, 1.24, 0.2, 0.7 },
		{ -0.5 * w, 1.78, 0.1, 0.4 },
		{ 0.5 * w, 1.78, 0.1, 0.4 },
	}, { detail = o.detail or 4, blend = 0.13, centre = { 0, 1.08, 0 }, colour = o.skin })
	bib(out, o.belly, 0.42, 0.6 * w, 0.55)
	local small = S.new()
	for _, side in SIDES do
		-- A thigh, a long foot, toes with pads.
		local knee, foot = side * (0.8 * w + 0.02), side * (0.86 * w + 0.12)
		out:Add(ball(S, V(0.72, 0.88, 1.2), o.skin, 2):Turn(-18, side * 24, 0), knee, 0.48, -0.12)
		out:Add(ball(S, V(0.5, 0.22, 0.95), o.deep, 1):Turn(0, side * 22, 0), foot, 0.12, 0.52)
		for i = -1, 1 do
			local a = rad(side * 22 + i * 26)
			local toe = cel(make, ball(S, V(0.27, 0.2, 0.27), o.deep, 1))
			small:Add(toe, foot + sin(a) * 0.55, 0.11, 0.52 + cos(a) * 0.55)
		end
		-- Arms: on the ground between the knees, or up in the air.
		local arm = if o.up
			then P("0.62 0.95 0.3, 1.1 1.25 0.45, 1.32 1.95 0.5", side)
			else {
				{ side * 0.52 * w, 0.82, 0.5 },
				{ side * 0.6 * w, 0.42, 0.82 },
				{ side * 0.46 * w, 0.12, 0.92 },
			}
		out:Add(rod(S, arm, 0.16, o.skin, 6, 1))
		local hand = arm[3]
		local palm = cel(make, ball(S, V(0.5, if o.up then 0.42 else 0.24, 0.34), o.deep, 1))
		small:Add(palm, hand[1], hand[2] + (if o.up then 0.14 else 0), hand[3] + (if o.up then 0.05 else 0.1))
		local white, drawn = eye(make, o.big or 0.72, {
			lid = o.lid,
			clip = o.clip,
			skin = o.skin,
			colour = o.iris,
			look = o.look or { -side * 0.25, 0 },
		})
		local at = V(side * 0.5 * w, 1.84, 0.26)
		out:Add(white, at)
		small:Add(drawn, at)
		on(S, out, disc(S, 0.07, 0.09, INK, 7), side * 0.1, 1.44, small, 0.03)
	end
	cheeks(S, out, { 0, 0.78 * w }, 1.2, 0.36, small)
	o.draw(S, out, small)
	return toon(make, out, small, o.line or 0.11, { scale = o.scale, floor = 0 })
end

-- ─── The leapfrog pond ───────────────────────────────────────────────────────────
star("pond", function(make, S)
	local function shore(a)
		return 4.6 + 0.3 * sin(2 * a + 1) + 0.18 * sin(3 * a)
	end
	-- The bank: turf above, a darker foot.
	local out = S.tube(
		Bits.ring(24, function(a)
			return shore(a) + 0.3
		end, true, 0.12),
		function(t)
			return 0.52 + 0.14 * sin(t * 10 * pi)
		end,
		{ sides = 8, smooth = 1, closed = true, colour = 0x7FDB55, soft = 180 }
	)
	out:Split(function(_, py)
		return 0.26 - py
	end, 0x3FA850)
	for i, at in P("4.3 2.5 1.3, 3.4 3.6 0.85, -4.6 1.7 1.3, -4.9 0.4 0.8, 5.1 -1.1 1") do
		local stone = ball(S, V(at[3] * 1.2, at[3] * 0.8, at[3]), if i % 2 == 0 then 0xDDE0F2 else STONE, 2)
		out:Add(stone:Turn(0, i * 50, 0), at[1], 0.4, at[2])
	end
	local small = S.new()
	small:Add(pool(S, shore, 0.3))
	ripples(
		S,
		small,
		0.4,
		P(
			"-2.3 -0.7 2.05 30 170, 3 -0.4 1.7 -40 100, 0.5 2.3 1.35 40 150, -1.9 3 0.75 -20 200, -1.9 3 1.1 60 170"
		)
	)
	-- Reeds at the back.
	for i, at in P("-3.5 -3.3 3.2, -2.8 -3.8 4.1, -4.1 -2.6 2.5") do
		local lean, tall = -0.16 * i, at[3]
		local reed =
			rod(S, { { 0, 0, 0 }, { 0.08, tall * 0.5, 0 }, { lean, tall, 0 } }, 0.09, LEAF, 5, 1, "open")
		reed:Add(rod(S, { { lean * 0.7, tall - 0.75, 0 }, { lean, tall + 0.1, 0 } }, 0.26, 0xA8623C, 7))
		out:Add(reed, at[1], 0.3, at[2])
		small:Add(cel(make, leaf(S, "0 0 0, 0.3 1.2 0.1, 0.9 2 0.2", 0.22, FRESH)), at[1], 0.3, at[2] + 0.1)
	end
	-- No jumping in. Nobody here can read.
	out:Add(rod(S, "0 0 0, 0.08 2.6 0", 0.16, WOOD, 6, 1, "open"), 3.5, 0.2, -3.3)
	out:Add(rod(S, "0 0 -0.13, 0 0 0.13", 1.1, WHITE, 20, 1, "flat"), 3.6, 3.7, -3.3)
	local sign = disc(S, 1.9, 1.9, RED, 22)
	sign:Add(disc(S, 1.6, 1.6, 0xF7F9FF, 20), 0, 0, 0.02)
	sign:Add(disc(S, 0.74, 0.44, LEAF, 14):Turn(0, 0, 24), -0.02, 0.02, 0.04)
	sign:Add(disc(S, 0.36, 0.34, LEAF, 10), 0.36, 0.27, 0.04)
	sign:Add(stroke(S, P("-0.3 -0.05, -0.62 0.02, -0.34 -0.3, -0.7 -0.4"), 0.15, LEAF), 0, 0, 0.04)
	sign:Add(stroke(S, P("0.2 0, 0.34 -0.22, 0.54 -0.3"), 0.12, LEAF), 0, 0, 0.04)
	sign:Add(poly(S, P("-0.68 0.48, 0.48 -0.68, 0.68 -0.48, -0.48 0.68"), RED), 0, 0, 0.13)
	small:Add(sign, 3.6, 3.7, -3.15)
	-- The judge, and what he thinks of it.
	duck(make, out, small, place(-4.5, 1.05, 1.75, 0, 35, 0), 1)
	local card = place(-3.65, 2.35, 2, 0, 12, -7)
	out:Add(rod(S, "-0.05 -1.15 0, 0 0 0", 0.07, WOOD, 5), card)
	out:Add(box(S, 1.35, 1.05, 0.14, WHITE, 0.08), card * new(0, 0.35, 0))
	local ten = stroke(S, P("-0.42 0.18, -0.25 0.32, -0.25 -0.3"), 0.17, RED)
	ten:Add(disc(S, 0.52, 0.72, RED, 14), 0.2, 0, 0)
	ten:Add(disc(S, 0.2, 0.38, WHITE, 10), 0.2, 0, 0.02)
	small:Add(ten, card * new(0, 0.35, 0.1))
	-- A goldfish who lives below and would like some sleep.
	local fish = drop(ball(S, V(1.25, 1.25, 1.1), ORANGE, 3), function(_, py)
		return py < -0.3
	end)
	for i = -1, 1 do
		local fin =
			{ { i * 0.12, 0.5, -0.1 }, { i * 0.3, 0.78, -0.16 }, { i * 0.5, 0.98 - 0.12 * abs(i), -0.2 } }
		fish:Add(leaf(S, fin, 0.17, 0xFFC04A, 4))
		if i ~= 0 then
			fish:Add(
				leaf(
					S,
					{ { i * 0.5, -0.1, 0.1 }, { i * 0.85, 0.02, 0.16 }, { i * 1.15, 0.3, 0.2 } },
					0.24,
					0xFFC04A,
					4
				)
			)
		end
	end
	local drawn = S.new()
	on(
		S,
		fish,
		mien(S, 0.88, { mood = "grump", iris = 0x3B5FC9, cheeks = 0xFF6F5A, lid = false }),
		0,
		0.1,
		drawn,
		0.03
	)
	out:Add(fish, -1.9, 0.6, 3)
	small:Add(drawn, -1.9, 0.6, 3)
	lawn(make, small, "1.6 5.3 0.8 1, -3 4.5 0.9, 5.5 0.9 0.9 2, -5.6 -0.9 1 3")
	return toon(make, out, small, 0.12, { floor = 0 })
end)
-- A pad, its middle and the water line at the origin.
inked("pond_pad", function(make, S)
	local across = if make.rough then 14 else 20
	local pad = S.sheet(1, 1, {
		cells = { across, 3 },
		thick = 0.14,
		at = function(u, v)
			local a = pi / 2 + 0.3 + (2 * pi - 0.6) * u
			local near = min(u, 1 - u) * across
			local r = 1.42 * v ^ 0.6 * (1 - 0.1 * max(0, 1 - near)) + 0.03
			return cos(-a) * r, 0.12 + 0.24 * v ^ 5 + 0.02 * sin(a * 5) * v, sin(-a) * r
		end,
	}):Soft(180)
	local small = S.new()
	for i = 0, 6 do
		local a = -pi / 2 - 2.5 + 5 * i / 6
		local c, s = cos(a), sin(a)
		small:Add(
			rod(S, { { c * 0.1, 0.15, s * 0.1 }, { c * 1.1, 0.2, s * 1.1 } }, 0.035, 0xB4F08A, 3, 1, "open")
				:Calm(0.9)
				:Minor()
		)
	end
	pad:Paint(function(x, _, z)
		return if x * x + z * z > 1.5 then 0x3FA84E else 0x66CF58
	end)
	return toon(make, pad, small, 0.1, { trim = false, cut = 9 })
end)
-- A water lily, its foot at the origin.
inked("pond_lily", function(make, S)
	local out = S.new()
	for ring, row in { { 7, 0.85, 0.36, PINK, 0.27 }, { 5, 0.5, 0.66, 0xFFD3E4, 0.24 } } do
		Bits.around(row[1], function(a)
			local c, s, far = cos(a), sin(a), row[2]
			local way = {
				{ c * 0.1, 0.05, s * 0.1 },
				{ c * far * 0.75, 0.12 * ring, s * far * 0.75 },
				{ c * far, row[3], s * far },
			}
			out:Add(leaf(S, way, row[5], row[4], 4))
		end, ring * 0.4)
	end
	local small = cel(make, ball(S, V(0.42, 0.36, 0.42), GOLD, 2)):Move(0, 0.34, 0)
	return toon(make, out, small, 0.07, BARE)
end)
-- The king of the pond: heavy, pleased with himself. His leap is why the others fly.
star("pond_frog_big", function(make)
	return frog(make, {
		skin = 0x45B85C,
		belly = 0xEAF5A8,
		deep = 0x2B8F58,
		detail = 5,
		wide = 1.2,
		lid = 0.02,
		clip = 0.12,
		look = { 0.1, 0 },
		iris = 0xE08A2E,
		scale = 1.42,
		line = 0.13,
		draw = function(S, out, small)
			local smile = P("-0.72 0.08, -0.45 -0.08, 0 -0.15, 0.45 -0.06, 0.76 0.2")
			on(S, out, stroke(S, smile, 0.09, INK), 0, 1.22, small, 0.03)
			on(S, out, stroke(S, P("-0.07 0.05, 0 -0.04, 0.07 0.05"), 0.05, 0xB7BC62), 0, 0.5, small, 0.03)
			local crown = Bits.open(S, P("0.4 0, 0.45 0.32"), GOLD, 10, 0)
			local at = place(0.06, 1.9, 0.02, 0, 0, -10)
			Bits.around(5, function(a)
				local c, s = cos(a) * 0.42, sin(a) * 0.42
				crown:Add(rod(S, { { c, 0.2, s }, { c * 1.12, 0.62, s * 1.12 } }, function(t)
					return 0.21 - 0.17 * t
				end, GOLD, 4, 1, "open"))
				small:Add(cel(make, ball(S, 0.18, RED, 1)), at * new(c * 1.14, 0.68, s * 1.14))
			end, 0.3)
			out:Add(crown, at)
		end,
	})
end)
-- The one who trained for this: goggles, a swimming ring, a shout.
star("pond_frog_mid", function(make)
	return frog(make, {
		skin = FRESH,
		belly = 0xF7FBC8,
		deep = 0x4FAE3E,
		lid = 0.5,
		iris = 0x2E7FC2,
		scale = 1.12,
		draw = function(S, out, small)
			on(S, out, Bits.mouth(S, 0.72, 0.42), 0, 1.3, small, 0.04)
			local ring = hoop(S, 1.02, 0.25, WHITE, 20, true)
			dye(ring, function(x, _, z)
				return floor(atan2(z, x) / pi * 5 + 20) % 2 == 0 and RED
			end)
			out:Add(ring:Turn(9, 0, 5), 0, 0.66, 0.04)
			for _, side in SIDES do
				small:Add(cel(make, hoop(S, 0.36, 0.09, ORANGE, 13, false, 4)), side * 0.5, 1.84, 0.45)
				small:Add(
					cel(
						make,
						rod(
							S,
							P("0.84 1.86 0.42, 0.98 1.84 0, 0.6 1.9 -0.42, 0 1.92 -0.5", side),
							0.07,
							ORANGE,
							4
						)
					)
				)
			end
			small:Add(cel(make, rod(S, "-0.16 1.86 0.5, 0.16 1.86 0.5", 0.07, ORANGE, 4)))
		end,
	})
end)
-- The smallest. Water wings on, both arms up, not at all sure.
star("pond_frog_small", function(make)
	return frog(make, {
		skin = 0xD3EE58,
		belly = 0xFFFBDD,
		deep = 0x9CC63A,
		big = 0.88,
		lid = 0.8,
		up = true,
		look = { -0.3, 0.35 },
		iris = 0x8E54C9,
		scale = 0.9,
		line = 0.1,
		draw = function(S, out, small)
			local mouth = disc(S, 0.3, 0.36, INK, 14)
			mouth:Add(disc(S, 0.18, 0.15, 0xE0526E, 10), 0, -0.08, 0.02)
			on(S, out, mouth, 0, 1.12, small, 0.04)
			for _, side in SIDES do
				out:Add(hoop(S, 0.2, 0.17, DEEP, 10, true):Turn(0, 0, -side * 20), side * 1.19, 1.5, 0.47)
			end
		end,
	})
end)

-- ─── The snail with a garden ─────────────────────────────────────────────────────
-- Where it walks: a shining trail, and what fell off on the last round.
inked("snail_ground", function(make, S)
	local small = S.new()
	for i, row in { { 1, 0xC9F3E4 }, { 0.62, 0xEAFFF6 } } do
		local trail = S.new()
		for k = 0, 24 do
			local a = rad(20 + 325 * k / 24)
			local w = row[1] * (0.62 + 0.16 * sin(k * 1.9)) * min(1, (k + 0.2) / 3, (24.3 - k) / 3)
			local c, s = cos(a), sin(a)
			trail:Vertex(c * (3.3 - w), 0.05 + 0.02 * i, s * (2.1 - w))
			trail:Vertex(c * (3.3 + w), 0.05 + 0.02 * i, s * (2.1 + w))
		end
		for n = 1, 48, 2 do
			trail:Triangle(n, n + 2, n + 1, row[2], -1, 0)
			trail:Triangle(n + 1, n + 2, n + 3, row[2], -1, 0)
		end
		small:Add(trail:Calm(0.95):Minor())
	end
	local radish = ball(S, V(0.85, 0.85, 0.8), DEEP, 2)
	radish:Split(function(_, py)
		return -0.2 - py
	end, WHITE)
	local out = S.new()
	out:Add(radish:Turn(0, 0, 65), -3.6, 0.38, 3)
	for i = -1, 1 do
		local way = { { -0.36, 0, 0 }, { -0.75, 0.2, i * 0.2 }, { -1.15, 0.1, i * 0.4 } }
		small:Add(cel(make, leaf(S, way, 0.17, LEAF)), -3.6, 0.55, 3)
	end
	lawn(make, small, "3.9 2.6 0.9 1, -4.6 -1.2 0.9, 0.6 3.5 0.7, 4.6 -1.7 1 3")
	return toon(make, out, small, 0.09, { floor = 0 })
end)
-- It walks towards +x and looks at who stands before it. Its bed lies 4.6 studs up, its middle at x = -0.8.
star("snail", function(make, S)
	local skin = 0xFF9FBE
	local way = "-4.8 0.1 -0.3, -3.2 0.42 -0.2, -0.8 0.6 0, 1.6 0.68 0.1, 2.9 1.1 0.5, 3.4 2 1, 3.45 2.7 1.15"
	local out = rod(S, way, function(t)
		return 0.2 + 1.05 * sin(min(1, t * 1.9) * pi / 2) - 0.35 * max(0, t - 0.6) / 0.4
	end, skin, 11, 2)
	-- The frill it walks on.
	out:Split(function(px, py)
		return if px > 3 then -1 else 0.5 + 0.13 * sin(px * 4) - py
	end, 0xFFDDE6)
	-- The shell: round below, a flower pot on top.
	local shell = S.ball(V(5.1, 4.2, 4), 5, 2.3):Soft(180):Paint(0x57C2EE)
	drop(shell, function(_, py)
		return py > 1.62
	end)
	out:Add(shell, -0.8, 2.85, 0)
	local small = S.new()
	local path = {}
	for i = 0, 20 do
		local a = -0.6 - i * 0.49
		local r = 0.16 + 1.62 * (1 - i / 20) ^ 1.15
		local px, py = -0.8 + cos(a) * r * 1.12, 2.62 + sin(a) * r * 0.86
		table.insert(path, { px, py, out:Front(px, py) or 2 })
	end
	out:Add(rod(S, path, function(t)
		return 0.31 - 0.15 * t
	end, 0xFFE98A, 5, 1))
	out:Add(
		hoop(S, 1, 0.27, 0xF0814C, 18, true, 6):Warp(function(px, py, pz)
			local far = sqrt(px * px + pz * pz)
			return px / far * (1.3 + far), py + 4.38, pz / far * (0.85 + far)
		end),
		-0.8,
		0,
		0
	)
	local bed = drop(ball(S, V(4.6, 0.95, 3.7), SOIL, 4), function(_, py)
		return py < 0.05
	end)
	out:Add(bed, -0.8, 4.28, 0)
	-- The fence: around the back, open to whoever looks.
	local rail = {}
	for i = 0, 8 do
		local a = rad(164 + 212 * i / 8)
		local fx, fz = -0.8 + cos(a) * 2.28, sin(a) * 1.84
		rail[i + 1] = { fx, 5.05, fz }
		out:Add(
			S.slab(P("-0.2 0, 0.2 0, 0.2 0.95, 0 1.2, -0.2 0.95"), 0.13, { colour = WHITE }),
			new(fx, 4.35, fz) * angles(0, pi / 2 - a, rad(4 * sin(i * 2.6)))
		)
	end
	small:Add(cel(make, rod(S, rail, 0.07, 0xE3E8F7, 4)))
	-- Lettuce.
	for i, at in P("-2.35 -0.25 0.95, 0.95 -0.15 0.95") do
		local salad = ball(S, V(0.62, 0.6, 0.62), 0xB9F07A, 2):Move(0, 0.24, 0)
		Bits.around(5, function(a, n)
			local c, s = cos(a), sin(a)
			local curl =
				{ { c * 0.1, 0, s * 0.1 }, { c * 0.46, 0.2, s * 0.46 }, { c * 0.62, 0.58, s * 0.62 } }
			salad:Add(leaf(S, curl, 0.33, if n % 2 == 0 then FRESH else 0x9BE45F, 4))
		end, i)
		small:Add(cel(make, salad:Scale(at[3])), at[1], 4.6, at[2])
	end
	-- A rope ladder for the gardener.
	for _, side in SIDES do
		local rope = {}
		for i = 0, 4 do
			local py = 4.45 - i * 0.52
			rope[i + 1] = { -2.35 + side * 0.34, py, (out:Front(-2.35 + side * 0.34, py) or 1) + 0.08 }
		end
		small:Add(cel(make, rod(S, rope, 0.055, STRAW, 3, 1, "open")))
	end
	for i = 0, 3 do
		local py = 4.1 - i * 0.5
		local depth = (out:Front(-2.35, py) or 1) + 0.1
		small:Add(cel(make, rod(S, { { -2.8, py, depth }, { -1.9, py, depth } }, 0.08, WOOD, 4, 1, "flat")))
	end
	for i, at in P("1.95 1.15 0.46, 1.5 0.85 0.28, -3.3 0.75 0.4, 2.45 0.85 0.3, -3.9 0.62 0.24") do
		on(S, out, disc(S, at[3], at[3] * (0.8 + 0.05 * i), 0xFF86AB, 11), at[1], at[2], small, 0.04)
	end
	-- The head, half turned to us, and one cheek full of something green.
	local face = S.new()
	local head = ball(S, V(2.7, 2.3, 2.4), skin, 5):Turn(0, 0, 9)
	head:Add(ball(S, V(0.9, 0.85, 0.75), skin, 2), 0.84, -0.3, 0.78)
	on(
		S,
		head,
		stroke(S, P("-0.55 0.04, -0.2 -0.12, 0.12 -0.1, 0.36 0.06"), 0.11, INK),
		-0.05,
		-0.3,
		face,
		0.05
	)
	cheeks(S, head, { 0, 0.92 }, -0.14, 0.52, face, DEEP)
	for i, at in P("0.26 -0.36 1.14 24, 0.06 -0.4 1.14 -8") do
		local bite =
			leaf(S, "0 0.05 0, 0.12 -0.34 0.2, 0.3 -0.8 0.16", 0.3, if i == 1 then FRESH else LEAF, 5, 1)
		face:Add(cel(make, bite), place(at[1], at[2], at[3], 0, 0, at[4]))
	end
	local where = place(3.5, 3, 1.3, 0, 24, 0)
	for _, side in SIDES do
		head:Add(rod(S, P("0.5 0.85 0.1, 0.62 1.4 0.12, 0.6 1.9 0.15", side), 0.2, skin, 7, 1, "open"))
		local white, drawn =
			eye(make, 1.25, { lid = 0.3, skin = skin, look = { -0.5, 0.35 }, colour = 0x7A4BC2 })
		head:Add(white, side * 0.64, 2.15, 0.2)
		face:Add(drawn, side * 0.64, 2.15, 0.2)
	end
	out:Add(head, where)
	small:Add(face, where)
	return toon(make, out, small, 0.13, { floor = 0 })
end)
-- Its shoulders in the soil at the origin, a long tip below: there is room to duck.
local function carrot(name, profile, colour, face, size, y, leaves)
	inked(name, function(make, S)
		local out = S.lathe(P(profile), { sides = 13, smooth = 1, colour = colour, soft = 180 })
		local small = S.new()
		on(S, out, mien(S, size, face), 0, y, small, 0.03)
		for i, at in P(leaves) do
			local x, top, z = at[1], at[2], at[3]
			local way = { { x * 0.2, y + 0.35, 0 }, { x * 0.7, y + 0.75, z }, { x * 1.55, top, z * 1.6 } }
			out:Add(leaf(S, way, 0.25, if i % 2 == 0 then LEAF else FRESH))
		end
		return toon(make, out, small, 0.09, BARE)
	end)
end
carrot(
	"snail_carrot",
	"0 -1.1, 0.44 0, 0.57 0.3, 0.56 0.62, 0.38 0.88, 0 0.96",
	ORANGE,
	{ mood = "wow", iris = 0x3FA65A, cheeks = 0xFF6F4A },
	0.82,
	0.46,
	"-0.32 1.7 0.05, 0 1.98 -0.1, 0.34 1.66 0.05"
)
carrot(
	"snail_carrot_calm",
	"0 -1.1, 0.52 -0.05, 0.63 0.24, 0.6 0.48, 0.4 0.7, 0 0.76",
	0xFFA94D,
	{ mood = "sleep", cheeks = 0xFF6F4A },
	0.84,
	0.34,
	"-0.4 1.4 0.05, 0.05 1.7 -0.1, 0.42 1.36 0.05"
)
-- Meant to frighten birds. Its stick in the soil at the origin.
star("snail_scare", function(make, S)
	local shirt, sack = 0xF0525A, 0xFFD2A0
	local out = rod(S, "0 -0.4 0, 0 1 0", 0.13, WOOD, 6, 1, "open")
	out:Add(Bits.open(S, P("0.62 0.5, 0.55 1, 0.36 1.62"), shirt, 11, 1, { soft = 180 }))
	out:Add(rod(S, "-1.15 1.5 0.1, -0.5 1.42 0, 0.5 1.42 0, 1.15 1.6 0.1", 0.26, shirt, 7, 1))
	out:Add(ball(S, V(1.4, 1.26, 1.2), sack, 4), 0, 2.25, 0.05)
	local brim = P("1.15 0, 1.08 0.12, 0.6 0.2, 0.56 0.44, 0.48 0.74, 0 0.92")
	local hat = Bits.open(S, brim, STRAW, 14, 1, { soft = 60 })
	dye(hat, function(_, y)
		return y > 0.21 and y < 0.44 and 0x3FA9FF -- its ribbon
	end)
	out:Add(hat, place(0, 2.68, 0, -7, 0, 6))
	local small = S.new()
	for _, side in SIDES do
		-- Straw for hands, buttons for eyes.
		for i = -1, 1 do
			local way = { { side * 1.3, 1.55, 0.1 }, { side * 1.8, 1.56 + i * 0.26, 0.14 } }
			small:Add(cel(make, rod(S, way, 0.07, STRAW, 4, 1, "point")))
		end
		local button = disc(S, 0.42, 0.42, INK, 14)
		button:Add(disc(S, 0.33, 0.33, if side < 0 then 0x4A7BE8 else 0x4FBF6A, 14), 0, 0, 0.02)
		for _, dot in SIDES do
			button:Add(disc(S, 0.07, 0.07, INK, 6), dot * 0.06, 0, 0.04)
		end
		on(S, out, button, side * 0.3, 2.26, small, 0.04)
	end
	cheeks(S, out, { 0, 0.48 }, 2, 0.28, small)
	on(S, out, curve(S, 0.56, -0.18, 0.07), 0, 2, small, 0.03)
	for i = -1, 1 do
		on(S, out, bar(S, 0, 0, 0.04, 0.14, INK), i * 0.16, 1.84 + 0.05 * i * i, small, 0.045)
	end
	on(S, out, bar(S, 0, 0, 0.36, 0.34, GOLD):Turn(0, 0, 8), 0.16, 0.95, small, 0.04)
	-- The bird it should frighten. It lives here.
	local bird = ball(S, V(0.78, 0.68, 0.75), SKY, 3)
	bird:Add(ball(S, V(0.22, 0.14, 0.26), ORANGE, 1), 0, -0.02, 0.4)
	bird:Add(leaf(S, "0 0.05 -0.25, 0 0.2 -0.5, 0 0.45 -0.65", 0.16, 0x4FAEE8))
	local face = S.new()
	for _, side in SIDES do
		on(S, bird, curve(S, 0.16, -0.07, 0.05), side * 0.16, 0.08, face, 0.03)
	end
	local where = place(-0.06, 3.86, 0, 0, 14, 6)
	out:Add(bird, where)
	small:Add(face, where)
	return toon(make, out, small, 0.1)
end)

-- ─── The rain cloud on a string ──────────────────────────────────────────────────
star("cloud_post", function(make, S)
	local out = rod(S, "-3.4 -0.2 0.4, -3.46 1.4 0.4, -3.4 2.7 0.4", function(t)
		return 0.48 - 0.06 * t
	end, WOOD, 11)
	out:Add(hoop(S, 0.48, 0.13, RED, 12, true), -3.42, 2.2, 0.4)
	out:Add(hoop(S, 0.26, 0.08, 0xD3D9F0, 10), -3.35, 1.98, 0.92)
	local small = S.new()
	small:Add(
		pool(S, function(a)
			return 2.6 + 0.25 * sin(3 * a) + 0.16 * sin(5 * a + 1)
		end, 0.03),
		0.7,
		0,
		0.3
	)
	ripples(
		S,
		small,
		0.12,
		P(
			"-0.3 0.9 0.62 0 200, -0.3 0.9 0.95 30 170, 1.7 -0.6 0.6 -30 160, 0.9 2 0.35 0 220, 1.7 0.9 0.5 0 200"
		)
	)
	-- A bowl, as every good dog has one, with its picture on it.
	local rim = P("1 0, 0.93 0.32, 0.76 0.66, 0.62 0.62, 0.58 0.4")
	out:Add(Bits.open(S, rim, RED, 16, 1, { soft = 60 }), -3.2, 0, 2.5)
	small:Add(disc(S, 1.2, 1.2, SKY, 14):Turn(-90, 0, 0), -3.2, 0.53, 2.5)
	ripples(S, small, 0.56, P("-3.2 2.5 0.28 20 200"))
	local tag = disc(S, 0.24, 0.24, WHITE, 9):Move(-0.16, -0.02, 0)
	tag:Add(disc(S, 0.32, 0.32, WHITE, 10), 0.02, 0.06, 0)
	tag:Add(disc(S, 0.24, 0.24, WHITE, 9), 0.2, -0.02, 0)
	tag:Add(bar(S, 0.02, -0.08, 0.36, 0.12, WHITE))
	on(S, out, tag, -3.2, 0.3, small, 0.05)
	-- Boots: one stands, one gave up.
	for i, at in P("4.1 0 -0.5 8 0, 3.7 0.36 2.2 -30 86") do
		local spot = place(at[1], at[2], at[3], 0, at[4], at[5])
		local boot = rod(S, "0 0.2 0, 0 1.25 0", 0.38, BUTTER, 9, 1, "open")
		boot:Add(ball(S, V(0.82, 0.72, 1.35), BUTTER, 2), 0, 0.32, 0.28)
		boot:Add(hoop(S, 0.38, 0.11, ORANGE, 9, true, 4), 0, 1.25, 0)
		out:Add(boot, spot)
		small:Add(disc(S, 0.7, 0.7, 0x7A4A1E, 11):Turn(-90, 0, 0), spot * new(0, 1.27, 0))
		if i == 1 then
			small:Add(cel(make, rod(S, "0 1 0, 0 1.75 0.05", 0.06, LEAF, 4)), spot)
			small:Add(cel(make, Bits.flower(S, 0.8, PINK)):Turn(40, 0, 0), spot * new(0, 1.75, 0.1))
		end
	end
	duck(make, out, small, place(-0.3, 0.12, 0.9, 0, -24, -5), 0.95)
	lawn(make, small, "-4.2 0.9 0.9, -2.6 0.9 0.75 1, 4.9 0.2 1, -1.6 -2.3 0.9 3, 2.5 3 0.7")
	return toon(make, out, small, 0.12, { floor = 0 })
end)
-- Its middle at the origin; the leash is tied to the knot of its scarf at (-1.2, -1, 1.5).
star("cloud", function(make, S)
	local grey = 0xCBD8F8
	local out = S.bunch(
		P(
			"0 0 0.35 1.85, -1.95 -0.35 0.05 1.2, 1.95 -0.3 0.05 1.25, -1.15 0.95 -0.25 1.25, 0.85 1.2 -0.3 1.4, -2.95 -0.7 -0.1 0.68, 2.95 -0.65 0 0.75, 0 -0.3 -1 1.35"
		),
		{ detail = 5, colour = grey, soft = 180 }
	)
	-- One curl that never lies down.
	out:Add(rod(S, "0.5 2.4 0, 0.35 2.95 0.1, 0.85 3.3 0.1, 1.15 2.95 0.15, 0.85 2.8 0.2", function(t)
		return 0.26 - 0.14 * t
	end, grey, 6, 2))
	local small = S.new()
	local mood = { mood = "grump", iris = 0x3B6FD9, cheeks = 0xF59AC0, look = { 0, -0.2 } }
	on(S, out, mien(S, 2.3, mood), 0, 0.52, small, 0.07)
	-- A cold. In spring everybody has one.
	out:Add(ball(S, V(0.66, 0.56, 0.5), RED, 3), 0, 0.36, 2.2)
	gleam(S, out, -0.1, 0.48, 0.18, small)
	local drip =
		Bits.pot(S, P("0 -0.2, 0.12 -0.08, 0.09 0.08, 0 0.26"), 0x5FBDF5, 7, { soft = 180, smooth = 1 })
	small:Add(cel(make, drip), 0.2, -0.06, 2.42)
	-- So it got a scarf, and the leash is tied to that.
	local band = {}
	for i = 0, 9 do
		local px = -3.3 + 6.6 * i / 9
		local py = -1.06 + 0.036 * px * px
		table.insert(band, { px, py, (out:Front(px, py) or 1) + 0.02 })
	end
	local scarf = rod(S, band, 0.27, RED, 7, 1)
	dye(scarf, function(x)
		return floor((x + 3.3) / 0.733) % 2 == 1 and CREAM
	end)
	out:Add(scarf)
	local tail = S.tube(P("-1.2 -1 1.75, -1.35 -1.7 1.75, -1.25 -2.4 1.65"), 0.36, {
		sides = 7,
		smooth = 1,
		flat = 0.4,
		up = FRONT,
		cap = "flat",
		colour = RED,
		soft = 180,
	})
	out:Add(tail)
	out:Add(ball(S, V(0.62, 0.62, 0.5), RED, 2), -1.2, -1, 1.85)
	small:Add(bar(S, 0, 0, 0.68, 0.2, CREAM):Turn(0, 0, -4), -1.32, -2.02, 1.88)
	return toon(make, out, small, 0.14, { trim = false, shade = 0.2 })
end)
-- From the ring on the post, at the origin, up to the knot of the scarf.
inked("cloud_string", function(make, S)
	local blue = 0x3F7BE8
	local out = rod(
		S,
		"0 0 0, 0.35 -0.75 0.25, 1.05 -0.35 0.4, 1.7 1.2 0.5, 2.4 2.9 0.7, 2.85 4.1 0.95",
		0.1,
		blue,
		5,
		2
	)
	out:Add(ball(S, 0.38, blue, 1))
	out:Add(hoop(S, 0.22, 0.08, blue, 9), 0.14, -0.32, 0.1)
	return toon(make, out, nil, 0.08, BARE)
end)
-- She has never had it so good. Her foot at the origin.
star("cloud_daisy", function(make, S)
	local out = rod(S, "0 -0.1 0, 0.14 0.9 0, 0 1.9 0", 0.17, LEAF, 7, 2, "open")
	for _, side in SIDES do
		-- Arms thrown up into the rain.
		out:Add(leaf(S, P("0.1 0.65 0, 0.75 0.85 0.2, 1.4 1.6 0.3", side), 0.32, FRESH, 6, 2))
	end
	local tilt = place(0, 2.45, 0.05, -16, 0, -6)
	local head = S.new()
	Bits.around(10, function(a, i)
		local c, s = cos(a), sin(a)
		local petal = {
			{ c * 0.5, s * 0.5, 0 },
			{ c * 0.95, s * 0.95, 0.08 },
			{ c * 1.3, s * 1.3, 0.06 },
			{ c * 1.5, s * 1.5, 0 },
		}
		head:Add(S.tube(petal, { 0.14, 0.34, 0.34, 0.15 }, {
			sides = 5,
			smooth = 1,
			flat = 0.34,
			up = FRONT,
			cap = "flat",
			colour = if i % 2 == 0 then WHITE else 0xEFEEFF,
			soft = 180,
		}))
	end)
	local face = S.new()
	local middle = drop(ball(S, V(1.6, 1.55, 0.85), GOLD, 4), function(_, _, pz)
		return pz < -0.1
	end)
	on(S, middle, mien(S, 1.14, { mood = "laugh", cheeks = 0xFF9A4A }), 0, 0.02, face, 0.04)
	head:Add(middle, 0, 0, 0.12)
	out:Add(head, tilt)
	local small = S.new()
	small:Add(face, tilt * new(0, 0, 0.12))
	return toon(make, out, small, 0.09, BARE)
end)
-- Five drops on their way, the cloud's belly at the origin.
inked("cloud_drops", function(make, S)
	local out, small = S.new(), S.new()
	for i, at in P("-2.1 -0.5 0.2, -0.6 -1.7 0.9, 0.6 -0.8 0.1, 2.3 -1.5 0.5, 0.1 -3 0") do
		local size = 0.95 + 0.3 * (i % 2)
		local line = P("0 -0.3, 0.2 -0.2, 0.22 0, 0.09 0.28, 0 0.5")
		out:Add(Bits.pot(S, line, 0x5FBDF5, 7, { smooth = 1, soft = 180 }):Scale(size), at[1], at[2], at[3])
		small:Add(
			disc(S, 0.09 * size, 0.15 * size, WHITE, 8),
			at[1] - 0.07,
			at[2] + 0.02,
			at[3] + 0.24 * size
		)
	end
	return toon(make, out, small, 0.07, BARE)
end)
inked("cloud_bolt", function(make)
	local line = P("0.25 1, -0.55 -0.1, -0.08 -0.1, -0.32 -1.05, 0.6 0.22, 0.12 0.22, 0.62 1")
	local out = make.Shape.slab(line, 0.3, { round = 0.08, steps = 1, colour = GOLD })
	return toon(make, out, nil, 0.09, BARE)
end)
-- Its middle on the ground at the origin.
inked("cloud_rainbow", function(make, S)
	local tones = { 0xFF6B6B, 0xFFA94D, 0xFFE066, 0x7ED957, 0x5CB8FF, 0xB98CFF }
	local arch = S.sheet(1, 1, {
		cells = if make.rough then { 14, 1 } else { 18, 6 },
		thick = 0.5,
		at = function(u, v)
			local a, r = pi * u, 5.4 - 2.3 * v
			return cos(a) * r, sin(a) * r, 0.25
		end,
	})
	dye(arch, function(x, y)
		return tones[clamp(floor((5.4 - sqrt(x * x + y * y)) / 2.3 * 6) + 1, 1, 6)]
	end)
	local out = S.new()
	out:Add(arch)
	for _, side in SIDES do
		out:Add(S.bunch({
			{ side * 4.25, 0.35, 0.1, 1 },
			{ side * 3.35, 0.2, 0.25, 0.68 },
			{ side * 5.1, 0.2, 0.2, 0.72 },
		}, { detail = 3, colour = WHITE, soft = 180 }))
	end
	return toon(make, out, nil, 0.11, { trim = false, floor = 0 })
end)

-- ─── The bee post office ─────────────────────────────────────────────────────────
star("bee_post", function(make, S)
	local small, out, dark = S.new(), S.new(), 0x53395C
	-- The post box: a hive with stripes, and its slot is its mouth.
	local hive = Bits.open(
		S,
		P("1.74 0, 1.8 0.5, 1.7 0.78, 1.68 1.05, 1.7 1.55, 1.76 3, 1.62 4.3, 1.3 4.9"),
		GOLD,
		20,
		1,
		{ soft = 180 }
	)
	hive:Paint(dark, function(_, py)
		return py < 0.55
	end)
	hive:Split(function(_, py)
		return max(0.5 - py, 0.27 - abs(py - 1.3))
	end, dark, GOLD)
	out:Add(hive, -3.3, 0, 0)
	-- A roof with a brim, two feelers.
	local roof = P("1.95 4.5, 2.02 4.78, 1.55 5.35, 0.8 5.8, 0 5.95")
	out:Add(Bits.open(S, roof, 0x4A8BF5, 20, 1, { soft = 60 }), -3.3, 0, 0)
	for _, side in SIDES do
		out:Add(rod(S, P("0.35 5.7 0, 0.5 6.4 0.1, 1 6.75 0.3", side), 0.1, dark, 5, 2, "open"), -3.3, 0, 0)
		out:Add(ball(S, 0.42, GOLD, 2), -3.3 + side * 1.05, 6.8, 0.32)
		local look = { look = { -side * 0.15, -0.25 }, iris = 0xB0662A }
		on(S, out, bead(S, 1, look), -3.3 + side * 0.62, 3.82, small, 0.05)
	end
	cheeks(S, out, { -3.3, 1.16 }, 3.05, 0.55, small, 0xFF8F5A)
	out:Add(box(S, 2, 0.9, 0.6, 0xFFF1C9, 0.18), -3.3, 2.62, 1.7)
	small:Add(bar(S, 0, 0, 1.6, 0.52, 0x5A2430), -3.3, 2.6, 2.03)
	-- The counter, and what drips from it when bees are in a hurry.
	out:Add(box(S, 3.9, 1.8, 1.1, 0xEBA55C, 0.12), 0.75, 0.9, 0.55)
	out:Add(box(S, 4.3, 0.36, 1.6, 0xFFC52E, 0.14), 0.75, 1.95, 0.6)
	for _, at in P("-0.75 0.62, -0.4 0.34, 1.75 0.45, 2.1 0.8") do
		out:Add(rod(S, { { at[1], 1.95, 1.32 }, { at[1], 1.84 - at[2], 1.32 } }, 0.16, 0xFFC52E, 6))
	end
	for i = -1, 1 do
		small:Add(bar(S, 0.75 + i * 1.2, 0.72, 0.06, 1.3, 0xC07A38), 0, 0, 1.12)
	end
	local stamp = bar(S, 0, 0, 0.92, 0.92, WHITE)
	stamp:Add(bar(S, 0, 0, 0.74, 0.74, 0xFF9FC0), 0, 0, 0.02)
	stamp:Add(Bits.flower(S, 0.62, WHITE):Turn(90, 0, 0), 0, 0, 0.03)
	small:Add(stamp, place(0.15, 0.82, 1.14, 0, 0, 6))
	-- Two posts and a roof of cloth.
	for _, side in SIDES do
		out:Add(rod(S, P("1.95 0 -0.4, 1.95 5.95 -0.4", side), 0.16, WHITE, 6, 1, "open"), 0.75, 0, 0)
	end
	local cloth = S.sheet(1, 1, {
		cells = { 18, if make.rough then 2 else 3 },
		thick = 0.14,
		at = function(u, v)
			local wave = if v > 0.9 then -0.2 * abs(sin(u * 6 * pi)) - 0.05 else 0
			return (u - 0.5) * (4.6 + 0.5 * v), 6.45 - 0.55 * v - 0.5 * v * v + wave, -0.75 + 2.3 * v
		end,
	})
	dye(cloth, function(x, _, z)
		local u = x / (4.6 + 0.5 * (z + 0.75) / 2.3) + 0.5
		return if floor(clamp(u, 0.001, 0.999) * 6) % 2 == 0 then GOLD else WHITE
	end)
	out:Add(cloth:Soft(180), 0.75, 0, 0)
	-- Parcels. One of them looks back.
	out:Add(box(S, 1.35, 1.1, 1.1, 0xE3A868, 0.1):Turn(0, 14, 0), 2.1, 2.67, 0.35)
	out:Add(box(S, 0.85, 0.62, 0.8, SKY, 0.1):Turn(0, -20, 0), 2, 3.53, 0.35)
	small:Add(cel(make, bow(S, 0.8, DEEP)), 2, 3.95, 0.45)
	local hole = disc(S, 0.95, 0.52, 0x2A1A2E, 16)
	for _, side in SIDES do
		local look = disc(S, 0.27, 0.36, WHITE, 11)
		look:Add(disc(S, 0.16, 0.22, INK, 9), -0.04, 0, 0.02)
		look:Add(disc(S, 0.07, 0.08, WHITE, 6), -0.06, 0.05, 0.04)
		hole:Add(look, side * 0.19, 0, 0.03)
	end
	small:Add(hole, place(2.1, 2.72, 0.35, 0, 14, 0) * new(0, 0, 0.58))
	local gift = place(-1.35, 0.5, 2, 0, 24, 0)
	out:Add(box(S, 1.25, 1, 1, PINK, 0.1), gift)
	small:Add(bar(S, 0, 0, 0.2, 0.98, WHITE), gift * new(0, 0, 0.52))
	small:Add(cel(make, bow(S, 0.85, RED)), gift * new(0, 0.65, 0))
	lawn(make, small, "-4.9 1.4 1 1, -1.9 0.9 0.7, 3.1 1.1 0.7 2, -2.5 2.4 0.7")
	return toon(make, out, small, 0.12, { floor = 0 })
end)
-- Hangs from its hinge at the origin.
inked("bee_flap", function(make, S)
	local out = box(S, 1.74, 0.48, 0.13, ORANGE, 0.08):Move(0, -0.2, 0.02)
	out:Add(rod(S, "-0.86 0.03 0, 0.86 0.03 0", 0.1, 0xE0701F, 6))
	local small = cel(make, ball(S, V(0.32, 0.17, 0.18), WHITE, 1)):Move(0, -0.3, 0.13)
	return toon(make, out, small, 0.08, BARE)
end)
-- The clerk. Stands on her box behind the counter; her feet at the origin.
star("bee_bee", function(make, S)
	local dark = 0x53395C
	local out = S.new()
	local belly = S.lathe(
		P("0 -0.05, 0.42 0.08, 0.6 0.4, 0.68 0.72, 0.66 1.04, 0.5 1.36, 0 1.5"),
		{ sides = 12, smooth = 1, colour = GOLD, soft = 180 }
	)
	dye(belly, function(_, y)
		return (y < 0.12 or abs(y - 0.56) < 0.16 or abs(y - 1.2) < 0.16) and dark
	end)
	out:Add(belly)
	out:Add(ball(S, V(1.95, 1.7, 1.65), GOLD, 5), 0, 2.1, 0.12)
	-- The cap of the post: blue, with a peak.
	local cap =
		Bits.open(S, P("0.72 0, 0.76 0.26, 0.98 0.54, 0.72 0.74, 0 0.82"), 0x4A8BF5, 14, 1, { soft = 60 })
	cap:Paint(0x2C55B8, function(_, py)
		return py < 0.27
	end)
	cap:Add(ball(S, V(1.25, 0.15, 0.8), 0x2C55B8, 2), 0, 0.05, 0.62)
	local tilt = place(0.05, 2.72, 0.12, -7, 0, -8)
	out:Add(cap, tilt)
	local small = S.new()
	small:Add(heart(S, 0.4, GOLD), tilt * new(0, 0.42, 0.93))
	local mood = { mood = "laugh", open = true, iris = 0x8A4FD0, lash = true, cheeks = 0xFF8A5A }
	on(S, out, mien(S, 1.42, mood), 0, 1.98, small, 0.05)
	for _, side in SIDES do
		out:Add(rod(S, P("0.5 2.85 0.1, 0.85 3.5 0.2, 1.2 3.6 0.35", side), 0.08, dark, 5, 1, "open"))
		out:Add(ball(S, 0.34, dark, 1), side * 1.24, 3.62, 0.37)
		-- Wings, wet and bright.
		out:Add(oval(S, 1.05, 1.75, 0xDDF4FF):Turn(0, side * 14, -side * 48), side * 1.3, 1.62, -0.55)
		out:Add(oval(S, 0.75, 1.1, 0xBFE6FF):Turn(0, side * 14, -side * 82), side * 1.15, 0.92, -0.5)
	end
	-- One hand with the stamp, one on a letter.
	out:Add(rod(S, "-0.5 1 0.35, -0.95 0.95 0.85, -0.95 1.4 1.15", 0.13, dark, 5))
	out:Add(rod(S, "0.5 1 0.35, 0.8 0.7 0.8, 0.6 0.62 1.15", 0.13, dark, 5))
	out:Add(rod(S, "-0.95 1.05 1.2, -0.95 1.7 1.2", 0.1, WOOD, 5, 1, "open"))
	out:Add(ball(S, 0.36, WOOD, 2), -0.95, 1.8, 1.2)
	out:Add(rod(S, "-0.95 0.92 1.2, -0.95 1.12 1.2", 0.32, RED, 11, 1, "flat"))
	return toon(make, out, small, 0.11)
end)
-- First in the queue: what he sends is bigger than he is.
star("bee_beetle_parcel", function(make, S)
	local dark, coat = 0x3FB9B0, 0x74E6CB
	local out = ball(S, V(1.8, 2, 1.65), coat, 3):Move(0, 1.2, -0.1)
	out:Add(ball(S, V(1.65, 1.38, 1.4), dark, 4), 0, 2.78, 0.05)
	for _, side in SIDES do
		out:Add(ball(S, V(0.58, 0.4, 0.9), RED, 2), side * 0.47, 0.2, 0.18)
		out:Add(rod(S, P("0.3 3.3 0, 0.55 3.85 0.05, 1 3.95 0.2", side), 0.085, 0x1F6F70, 5, 1, "open"))
		out:Add(ball(S, 0.34, GOLD, 1), side * 1.05, 3.96, 0.22)
		out:Add(rod(S, P("0.8 1.6 0.1, 1.22 1.2 0.5, 0.98 0.92 1.15", side), 0.14, dark, 5, 1))
	end
	-- The parcel hides everything but his pride.
	local front = place(0, 1.25, 1.25, 0, 0, -5)
	out:Add(box(S, 1.85, 1.5, 1.1, 0xE8AE70, 0.1), front)
	local small = S.new()
	small:Add(bar(S, 0, 0, 0.26, 1.48, DEEP), front * new(0.35, 0, 0.57))
	small:Add(bar(S, 0, 0, 1.83, 0.26, DEEP), front * new(0, 0.1, 0.58))
	small:Add(cel(make, bow(S, 1, DEEP)), front * new(0.35, 0.92, 0.25))
	small:Add(heart(S, 0.36, RED), front * new(-0.5, -0.34, 0.58))
	local mood = { mood = "smile", iris = 0xE08A2E, brows = true, cheeks = 0xFF8FA3 }
	on(S, out, mien(S, 1.2, mood), 0, 2.68, small, 0.05)
	for _, side in SIDES do
		small:Add(cel(make, ball(S, 0.34, dark, 1)), side * 0.95, 0.88, 1.35)
		for i, at in P("0.74 1.72, 0.8 1.1") do
			on(S, out, disc(S, 0.3, 0.3, GOLD, 10), side * at[1], at[2] + 0.05 * i, small, 0.04, true)
		end
	end
	return toon(make, out, small, 0.11, { floor = 0 })
end)
-- Second in the queue, since Tuesday.
star("bee_beetle_sleepy", function(make, S)
	local dark, coat = 0xA077EC, 0xC9A0FF
	local out = ball(S, V(1.75, 2.05, 1.6), coat, 3):Move(0, 1.2, -0.1)
	out:Split(function(px, _, pz)
		return pz * 0.62 + 0.2 - abs(px)
	end, 0xF0DAFF)
	out:Add(ball(S, V(1.8, 1.38, 1.45), dark, 4):Turn(0, 0, -8), 0.08, 2.66, 0.1)
	for _, side in SIDES do
		out:Add(ball(S, V(0.58, 0.4, 0.9), GOLD, 2):Turn(0, side * 12, 0), side * 0.47, 0.2, 0.18)
		-- Antlers of a stag beetle.
		out:Add(rod(S, P("0.4 3.1 0.2, 0.95 3.6 0.25, 0.95 4.2 0.3, 0.45 4.5 0.35", side), function(t)
			return 0.2 - 0.1 * t
		end, 0xF2A83C, 6, 1))
		out:Add(rod(S, P("0.98 3.75 0.25, 0.62 3.95 0.3", side), 0.1, 0xF2A83C, 5, 1, "point"))
	end
	out:Add(rod(S, "-0.78 1.65 0.1, -1.1 1.15 0.3, -0.95 0.7 0.45", 0.14, dark, 5))
	out:Add(rod(S, "0.78 1.65 0.1, 1.05 1.25 0.55, 0.62 1.2 0.95", 0.14, dark, 5))
	local small = S.new()
	-- His letter, held on to in his sleep.
	local letter = place(0.42, 1.28, 1.02, -6, 0, -9)
	out:Add(box(S, 1, 0.68, 0.1, WHITE, 0.05), letter)
	small:Add(stroke(S, P("-0.44 0.28, 0 -0.04, 0.44 0.28"), 0.06, INK), letter * new(0, 0, 0.08))
	small:Add(heart(S, 0.28, RED), letter * new(0, -0.08, 0.09))
	small:Add(cel(make, ball(S, 0.32, dark, 1)), 0.76, 1.1, 1.12)
	on(S, out, mien(S, 1.25, { mood = "sleep", cheeks = 0xFF8FCB }), 0.06, 2.64, small, 0.05)
	-- The bubble at his nose.
	small:Add(ball(S, 0.66, 0xCFF1FF, 2):Calm(0.9):Minor(), 0.42, 2.3, 1.05)
	small:Add(disc(S, 0.18, 0.11, WHITE, 8):Turn(0, 0, 30), 0.34, 2.45, 1.38)
	return toon(make, out, small, 0.11, { floor = 0 })
end)
-- Its middle at the origin, the same on both sides.
inked("bee_letter", function(make, S)
	local out = box(S, 1.25, 0.85, 0.12, WHITE, 0.06)
	local small = S.new()
	for _, turn in { 0, 180 } do
		local side = stroke(S, P("-0.56 0.36, 0 -0.06, 0.56 0.36"), 0.07, INK)
		side:Add(heart(S, 0.42, RED), 0, -0.08, 0.02)
		small:Add(side:Turn(0, turn, 0), 0, 0, if turn == 0 then 0.09 else -0.09)
	end
	return toon(make, out, small, 0.07, BARE)
end)

-- ─── The cherry tree that blushes ────────────────────────────────────────────────
star("cherry_trunk", function(make, S)
	local bark = 0xC67E5C
	local out = rod(S, "0 -0.2 0, 0.05 1.2 0, -0.05 2.8 0, 0.05 4.4 -0.1, 0 6 -0.2", function(t)
		local foot, waist = max(0, 1 - t * 3.2) ^ 1.5, sin(clamp(t * 1.5, 0, 1) * pi)
		return 1.5 + 0.55 * foot + 0.22 * waist - 0.35 * max(0, t - 0.6)
	end, bark, 17, 2, "open")
	Bits.around(5, function(a, i)
		local c, s, far = cos(a), sin(a), 2.5 + 0.35 * (i % 2)
		local root = { { c * 1.3, 0.75, s * 1.3 }, { c * 2, 0.36, s * 2 }, { c * far, 0.02, s * far } }
		out:Add(rod(S, root, function(t)
			return 0.55 - 0.25 * t
		end, bark, 7, 1))
	end, 0.35)
	local small = S.new()
	-- Both hands at the cheeks: oh, stop it.
	for _, side in SIDES do
		out:Add(
			rod(
				S,
				P("1.35 4 0.1, 2.5 3.5 0.45, 2.75 2.3 0.95, 2.05 1.5 1.35, 1.6 1.75 1.5", side),
				function(t)
					return 0.36 - 0.14 * t
				end,
				bark,
				7,
				2
			)
		)
		for i = -1, 1 do
			local finger = {
				{ side * 1.6, 1.7, 1.5 },
				{ side * (1.42 + i * 0.26), 2.15 - 0.08 * abs(i), 1.62 - 0.04 * i },
			}
			out:Add(rod(S, finger, 0.15, bark, 5, 1, "point"))
		end
		small:Add(cel(make, leaf(S, P("2.75 2.5 0.95, 3.15 2.85 1, 3.5 2.8 1.1", side), 0.26, FRESH)))
		small:Add(
			cel(make, Bits.flower(S, 0.7, 0xFFC4DA, DEEP)):Turn(60, side * 30, 0),
			side * 2.72,
			3.05,
			0.95
		)
	end
	cheeks(S, out, { 0, 1.06 }, 2.62, 0.92, small, 0xFF7FA5)
	local mood = { mood = "cat", iris = 0x5FA84A, lash = true, cheeks = false, look = { 0.35, -0.35 } }
	on(S, out, mien(S, 2.4, mood), 0, 2.92, small, 0.06)
	on(S, out, stroke(S, P("-0.3 0.1, 0 -0.05, 0.32 0.08"), 0.07, 0x945643), -0.2, 0.95, small, 0.04)
	-- What has already come down.
	for i, at in
		P(
			"2.6 2 0, 1.2 3.1 1, -1.5 2.9 2, -2.9 1.6 0, 3.4 0.5 1, 0.3 2.5 2, -3.6 0.2 1, 2.1 3.3 2, -0.4 3.6 0, -2.4 3 1"
		)
	do
		local petal = disc(S, 0.52, 0.34, ({ DEEP, 0xFFC9DD, 0xFF93BA })[at[3] + 1], 9)
		small:Add(petal:Turn(-80, 0, 0):Turn(0, i * 71, 0), at[1], 0.12, at[2])
	end
	lawn(make, small, "-2.4 2.3 0.9 1, 3 1.3 0.9, -3.2 -0.5 1, 1.9 2.6 0.6")
	return toon(make, out, small, 0.14, { floor = 0 })
end)
-- Her hair. Its foot at the origin, on top of the trunk.
star("cherry_blossom", function(make, S)
	local pale, fringe = 0xFFBDD6, 0xFF9CC0
	local out = S.bunch({
		{ 0, 2.1, -0.1, 2.7 },
		{ -2.75, 1.25, 0.05, 1.85 },
		{ 2.75, 1.35, 0, 1.95 },
		{ -1.5, 3.75, -0.25, 1.8, pale },
		{ 1.55, 3.65, -0.3, 1.95, pale },
		{ -1.25, 0.35, 1.45, 1, fringe },
		{ 0.25, 0.6, 1.75, 1.1, pale },
		{ 1.6, 0.4, 1.35, 0.95, fringe },
		{ 0, 1.3, -1.6, 2.1 },
	}, { detail = 5, colour = PINK, soft = 180 })
	local small = S.new()
	for i, at in
		P(
			"-0.9 2.7 1, 0.9 2.35 0.8, 0.1 3.7 0.85, -2.1 3.9 0.95, 2.1 3.9 0.9, -3.2 1.4 0.95, 3.3 1.6 1, -1.3 0.5 0.75, 0.4 0.75 0.85, 1.2 4.9 0.7"
		)
	do
		local flower = Bits.flower(S, at[3] * 1.15, if i % 3 == 0 then 0xFFE3EE else WHITE, DEEP)
		on(S, out, cel(make, flower:Turn(90, 0, 0):Turn(0, 0, i * 31), 0.08), at[1], at[2], small, 0.02, true)
	end
	for _, at in P("-3.9 0.35 0.8 -1, 4.1 0.35 0.7 1, 0.2 5.3 0.2 1") do
		for i = 0, 1 do
			local way = {
				{ 0, 0, 0 },
				{ at[4] * 0.4, 0.2 + 0.25 * i, 0.15 },
				{ at[4] * 0.95, 0.1 + 0.6 * i, 0.2 },
			}
			out:Add(leaf(S, way, 0.3, if i == 0 then LEAF else FRESH), at[1], at[2], at[3])
		end
	end
	return toon(make, out, small, 0.15, { trim = false, shade = 0.24 })
end)
-- He sweeps. He has been sweeping since morning. His feet at the origin.
star("cherry_bird", function(make, S)
	local blue, wing = 0x63BEF7, 0x3F8FD9
	local out = S.puff(
		P("0 0.62 0 0.56, 0 1.18 0.08 0.5"),
		{ detail = 4, blend = 0.2, centre = { 0, 0.88, 0 }, colour = blue }
	)
	bib(out, CREAM, 0.52, 0.38, 0.42)
	out:Add(ball(S, V(0.32, 0.18, 0.38), ORANGE, 1), 0, 1.1, 0.6)
	out:Add(leaf(S, "0 0.4 -0.4, 0 0.55 -0.85, 0 0.95 -1.1", 0.22, wing))
	local small = S.new()
	for _, side in SIDES do
		small:Add(cel(make, ball(S, V(0.3, 0.15, 0.44), ORANGE, 1)), side * 0.24, 0.07, 0.12)
		on(
			S,
			out,
			bead(S, 0.32, { look = { 0.3, 0.7 }, iris = 0x7A4A2A, lid = false }),
			side * 0.2,
			1.3,
			small,
			0.03
		)
		on(
			S,
			out,
			stroke(S, { { -side * 0.13, -0.05 }, { side * 0.13, 0.03 } }, 0.06),
			side * 0.2,
			1.52,
			small,
			0.04
		)
	end
	-- Both wings on a broom as tall as he is.
	out:Add(rod(S, "-0.5 0.75 0.05, -0.75 0.75 0.35, -0.82 0.95 0.55", 0.14, wing, 5))
	out:Add(rod(S, "0.5 0.75 0.05, 0.2 0.62 0.62, -0.5 0.78 0.66", 0.14, wing, 5))
	out:Add(rod(S, "-0.62 1.95 0.45, -1.02 0.42 0.72", 0.075, WOOD, 5))
	out:Add(rod(S, "-1 0.55 0.7, -1.14 0.04 0.82", function(t)
		return 0.17 + 0.24 * t
	end, STRAW, 8, 1, "flat"))
	small:Add(cel(make, hoop(S, 0.21, 0.05, RED, 9, true, 4)), -1.02, 0.42, 0.72)
	-- His heap.
	out:Add(ball(S, V(1.2, 0.8, 0.95), PINK, 2), -1.8, 0.12, 0.95)
	for i, at in P("-1.55 0.5 1.25, -2 0.48 1.15, -1.8 0.56 0.85") do
		local petal = disc(S, 0.38, 0.25, if i == 2 then DEEP else 0xFFD3E4, 8)
		small:Add(petal:Turn(-40, i * 40, i * 50), at[1], at[2], at[3])
	end
	return toon(make, out, small, 0.08, { floor = 0 })
end)
-- To let fall.
inked("petal", function(make)
	local out = leaf(make.Shape, "0 -0.3 0, 0 0 0.1, 0 0.32 0", 0.24, PINK, 6, 1)
	return toon(make, out, nil, 0.05, BARE)
end)

-- ─── The mole who says hello ─────────────────────────────────────────────────────
-- Three holes, 1.3 studs up: (-2.9, 0.2), (0.3, 1.4), (3.2, -0.2).
star("mole_hills", function(make, S)
	local out, small = S.new(), S.new()
	local soil, crumb = 0xA0643C, 0xC98B5A
	for i, at in P("-2.9 0.2 0, 0.3 1.4 0, 3.2 -0.2 0") do
		local line = P("2.1 -0.1, 1.95 0.42, 1.62 1, 1.24 1.4, 0.98 1.32, 0.9 0.75")
		local hill = Bits.open(S, line, soil, 17, 1, {
			soft = 180,
			wave = function(a, share)
				return if share > 0.85 then 1 else 1 + 0.07 * sin(3 * a + i * 2) + 0.04 * sin(7 * a + i)
			end,
		})
		hill:Split(function(px, py, pz)
			return py - 0.98 + 0.14 * sin(6 * atan2(pz, px) + i)
		end, crumb)
		out:Add(hill, at[1], 0, at[2])
		small:Add(disc(S, 2, 2, 0x46263A, 16):Turn(-90, 0, 0), at[1], 0.95, at[2])
		-- Crumbs, just thrown out.
		for k, one in P("1.75 1.4 0.55, -1.5 1.6 0.46, 2.25 0.4 0.4, 0.2 2.25 0.46") do
			if (k + i) % 4 ~= 0 then
				local clod = ball(S, V(one[3] * 1.2, one[3], one[3]), if k % 2 == 0 then soil else crumb, 1)
				out:Add(clod:Turn(0, k * 40, 0), at[1] + one[1], 0.16, at[2] + one[2])
			end
		end
		-- Lawn that was lifted with it.
		for k = 0, 1 do
			local a = 0.7 + i * 0.5 + k * 1.5
			small:Add(
				cel(make, Bits.tuft(S, 0.62, if k == 0 then 0x57BF4A else LEAF, 4, k + i)),
				at[1] + cos(a) * 1.62,
				0.8,
				at[2] + sin(a) * 1.62
			)
		end
	end
	-- He was told to read the lowest line.
	out:Add(rod(S, "-2 0 -2.1, -1.9 2.6 -2.1", 0.16, WOOD, 6, 1, "open"))
	local chart = place(-1.95, 4, -2, 0, 0, 4)
	out:Add(box(S, 2.5, 3.1, 0.2, WHITE, 0.1), chart)
	out:Add(rod(S, "-1.32 1.56 0, 1.32 1.56 0", 0.16, WOOD, 6), chart)
	local signs = S.new()
	local function letter(kind, x, y, s)
		local w = s * 0.24
		if kind == "O" then
			signs:Add(disc(S, s, s, INK, 14), x, y, 0)
			signs:Add(disc(S, s * 0.5, s * 0.5, WHITE, 12), x, y, 0.02)
			return
		end
		signs:Add(bar(S, if kind == "E" then x - s * 0.36 else x, y, w, s, INK))
		for k = if kind == "E" then -1 else 1, 1 do
			signs:Add(
				bar(S, if kind == "E" then x + s * 0.02 else x, y + k * s * 0.39, s * 0.92, w * 0.9, INK)
			)
		end
	end
	letter("E", 0, 0.8, 1.05)
	letter("O", -0.45, -0.14, 0.6)
	letter("T", 0.45, -0.14, 0.6)
	for i, kind in { "T", "E", "O" } do
		letter(kind, (i - 2) * 0.55, -0.78, 0.36)
	end
	for i = -2, 2 do
		signs:Add(disc(S, 0.15, 0.15, INK, 7), i * 0.32, -1.22, 0)
	end
	small:Add(signs, chart * new(0, 0, 0.13))
	-- A worm in the right hill who can read all of it.
	out:Add(rod(S, "4.2 0.35 0.7, 4.7 0.75 1.4, 4.65 1.5 1.65, 4.6 2.05 1.75", 0.36, 0xFF9AAE, 10, 2))
	for _, y in { 1.05, 1.32 } do
		small:Add(cel(make, hoop(S, 0.36, 0.05, 0xE8738E, 9, true, 3)), 4.68, y, 1.55)
	end
	on(S, out, mien(S, 0.64, { mood = "laugh", cheeks = 0xFF6F8F }), 4.6, 2, small, 0.04)
	-- The left one is where he lives: a door mat, and the milk.
	out:Add(box(S, 1.8, 1, 0.14, RED, 0.1):Turn(-90, 8, 0), -3.1, 0.1, 2.75)
	small:Add(heart(S, 0.6, WHITE):Turn(-90, 8, 0), -3.1, 0.19, 2.75)
	out:Add(
		Bits.pot(S, P("0.32 0, 0.34 0.65, 0.17 0.92, 0.18 1.12"), WHITE, 10, { smooth = 1 }),
		-4.5,
		0,
		2.2
	)
	out:Add(rod(S, "-4.5 1.08 2.2, -4.5 1.2 2.2", 0.22, 0x3FA9FF, 9, 1, "flat"))
	lawn(make, small, "-5 0.8 0.9 3, -1.4 2.6 0.7, 2.3 2.9 0.8 1, 5.3 0.4 0.8")
	return toon(make, out, small, 0.13, { floor = 0 })
end)
-- Comes out of a hole at the origin; his feet are a stud below it.
star("mole", function(make, S)
	local fur, pink = 0x7A6CC0, 0xFFB3BF
	local out = S.puff(
		P("0 -0.6 0 0.86, 0 0.4 0 0.98, 0 1.6 0.05 1.12"),
		{ detail = 4, blend = 0.3, centre = { 0, 0.7, 0 }, colour = fur }
	)
	bib(out, 0xC6BCEB, 0.05, 0.62, 0.72)
	-- A muzzle, a nose for two, teeth.
	out:Add(ball(S, V(1.25, 0.9, 1), 0xE3DBF7, 3), 0, 1.12, 0.86)
	out:Add(ball(S, V(0.76, 0.62, 0.62), DEEP, 3), 0, 1.38, 1.44)
	local small = S.new()
	gleam(S, out, -0.13, 1.52, 0.2, small)
	on(S, out, Bits.mouth(S, 0.62, 0.36, { teeth = false }), 0, 1.02, small, 0.04)
	for _, side in SIDES do
		small:Add(bar(S, 0, 0, 0.18, 0.24, WHITE):Turn(-6, 0, 0), side * 0.1, 0.92, 1.46)
		for i = 0, 1 do
			local hair = { { side * 0.52, 1.12 - 0.13 * i, 1.12 }, { side * 1.25, 1.12 - 0.34 * i, 1.14 } }
			small:Add(rod(S, hair, 0.022, INK, 3, 1, "point"):Minor())
		end
		-- The glasses: as thick as the bottom of a bottle, and behind them two enormous eyes.
		local at = place(side * 0.64, 1.98, 0.94, -4, side * 9, 0)
		local lens = drop(ball(S, V(1.12, 1.12, 0.5), 0xF2FBFF, 4), function(_, _, pz)
			return pz < 0.02
		end)
		local drawn = S.new()
		local iris = disc(S, 0.76, 0.82, INK, 18)
		iris:Add(disc(S, 0.66, 0.72, 0x2A5E3A, 18, 0x7FE08A), 0, 0, 0.02)
		iris:Add(disc(S, 0.42, 0.5, INK, 14), 0, 0.02, 0.04)
		iris:Add(disc(S, 0.24, 0.28, WHITE, 10), -0.13, 0.19, 0.06)
		iris:Add(disc(S, 0.11, 0.12, WHITE, 8), 0.14, -0.17, 0.06)
		on(S, lens, iris, -side * 0.09, -0.02, drawn, 0.03)
		out:Add(lens, at)
		small:Add(drawn, at)
		out:Add(hoop(S, 0.58, 0.13, ORANGE, 17), at * new(0, 0, 0.05))
		small:Add(cel(make, rod(S, P("1.18 2.05 0.75, 1.2 2 0.1", side), 0.08, ORANGE, 4)))
		out:Add(ball(S, V(0.42, 0.42, 0.26), pink, 2), side * 0.98, 2.38, -0.1)
	end
	out:Add(rod(S, "-0.12 2.02 1.12, 0.12 2.02 1.12", 0.1, ORANGE, 5, 1, "open"))
	-- A hand as big as a spade on the edge of the hole; the other brings you a flower.
	out:Add(rod(S, "-0.8 0.75 0.2, -1.3 0.55 0.6, -1.25 0.25 0.95", 0.27, fur, 7, 2, "open"))
	out:Add(ball(S, V(0.82, 0.4, 0.76), pink, 2):Turn(12, -20, 0), -1.22, 0.16, 1.15)
	out:Add(rod(S, "0.8 0.75 0.2, 1.4 0.6 0.6, 1.62 1.1 0.95", 0.27, fur, 7, 2, "open"))
	out:Add(ball(S, V(0.74, 0.78, 0.44), pink, 2):Turn(0, 10, -14), 1.66, 1.38, 1.02)
	for i = -1, 1 do
		local low = { { -1.22 + i * 0.24, 0.14, 1.42 }, { -1.24 + i * 0.3, 0.04, 1.7 } }
		local high = { { 1.7 + i * 0.2, 1.68, 1.04 }, { 1.76 + i * 0.27, 1.92, 1.1 } }
		small:Add(cel(make, rod(S, low, 0.1, WHITE, 5, 1, "point")))
		small:Add(cel(make, rod(S, high, 0.095, WHITE, 5, 1, "point")))
	end
	out:Add(rod(S, "1.55 0.7 1.32, 1.62 1.5 1.35, 1.86 2.5 1.3", 0.09, LEAF, 5, 1))
	out:Add(leaf(S, "1.6 1.6 1.35, 2 1.8 1.4, 2.4 1.72 1.4", 0.22, FRESH))
	local bloom = place(1.88, 2.72, 1.32, 0, 0, -9)
	Bits.around(6, function(a)
		local c, s = cos(a), sin(a)
		out:Add(
			leaf(
				S,
				{ { c * 0.1, s * 0.1, 0 }, { c * 0.45, s * 0.45, 0.03 }, { c * 0.72, s * 0.72, 0 } },
				0.3,
				0xFF8FB4
			),
			bloom
		)
	end)
	out:Add(ball(S, V(0.46, 0.46, 0.34), GOLD, 2), bloom * new(0, 0, 0.1))
	-- He took a piece of the lawn along.
	out:Add(ball(S, V(1.45, 0.46, 1.3), 0xA0643C, 2), place(0.1, 2.68, 0, 0, 0, -6))
	small:Add(cel(make, Bits.tuft(S, 0.85, 0x57BF4A, 7, 2)), 0.1, 2.8, 0)
	small:Add(cel(make, Bits.flower(S, 0.66, WHITE)):Turn(45, 0, 0), -0.32, 3.16, 0.3)
	return toon(make, out, small, 0.11)
end)

return R
