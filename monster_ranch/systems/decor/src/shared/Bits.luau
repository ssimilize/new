--[[
	Bits: what many pieces of decor have in common, in every craft: faces, rings, posts, arches. A helper of the recipes
	in Kit/, no recipe itself. `Shape` comes from `make`. Everything that is only drawn on is Minor.
]]

type Any = any

local Bits = {}

Bits.INK = 0x1B1B2F
Bits.GOLD = 0xFFD23F
Bits.BARK = 0xB5703F
Bits.CREAM = 0xFFF3DC
Bits.WHITE = 0xFFFFFF
Bits.CHEEK = 0xFF8FA3

-- A flat disc that faces +z, drawn as it is: no light on it. `low`: its colour at the foot, for a soft run of colour.
function Bits.disc(Shape: Any, width: number, height: number, colour: any, points: number?, low: any?): Any
	local Colour = Shape.Colour
	local out = Shape.new()
	local middle = out:Vertex(0, 0, 0)
	local count = points or 20
	for i = 1, count do
		local a = i / count * 2 * math.pi
		out:Vertex(math.cos(a) * width / 2, math.sin(a) * height / 2, 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, Colour.of(colour), -1, 0)
	end
	if low then
		local top, foot = Colour.of(colour), Colour.of(low)
		for at, n in out.f do
			out.c[at] = Colour.mix(foot, top, math.clamp(out.y[n] / height + 0.5, 0, 1))
		end
	end
	return out:Calm(0.95):Minor()
end

-- A cartoon eye facing +z: a lined white, a deep iris with a pupil, two lights, a heavy upper lid.
-- look = { x, y } from -1 to 1; happy = a closed, laughing eye; ink, white, iris: its colours; lid = false: no lid line;
-- lash = -1 or 1: two lashes on that side; bead = true: a black shining bead without white.
function Bits.eye(Shape: Any, size: number, options: any?): Any
	local o = options or {}
	local ink = o.ink or Bits.INK
	if o.happy then
		return Bits.arc(Shape, size * 0.98, size * 0.52, size * 0.17, ink):Move(0, -size * 0.12, 0)
	end
	local look = o.look or { 0, 0 }
	local x, y = math.clamp(look[1], -1, 1) * size * 0.13, math.clamp(look[2], -1, 1) * size * 0.17
	local out
	if o.bead then
		out = Bits.disc(Shape, size, size * 1.18, ink, 20)
		out:Add(
			Bits.disc(Shape, size * 0.72, size * 0.5, o.iris or 0x4A5BA8, 14),
			x,
			-size * 0.27,
			size * 0.03
		)
	else
		out = Bits.disc(Shape, size * 1.02, size * 1.3, ink, 22)
		out:Add(
			Bits.disc(Shape, size * 0.86, size * 1.13, 0xD5DCF2, 22, o.white or 0xFFFFFF),
			0,
			0,
			size * 0.03
		)
		local iris = Shape.Colour.of(o.iris or 0x3B7BEA)
		out:Add(Bits.disc(Shape, size * 0.66, size * 0.86, ink, 18), x, y, size * 0.055)
		out:Add(
			Bits.disc(
				Shape,
				size * 0.56,
				size * 0.76,
				Shape.Colour.dark(iris, 0.5),
				18,
				Shape.Colour.light(iris, 0.3)
			),
			x,
			y,
			size * 0.08
		)
		out:Add(Bits.disc(Shape, size * 0.34, size * 0.46, ink, 14), x, y + size * 0.03, size * 0.105)
	end
	out:Add(
		Bits.disc(Shape, size * 0.25, size * 0.29, 0xFFFFFF, 11),
		x - size * 0.12,
		y + size * 0.21,
		size * 0.135
	)
	out:Add(
		Bits.disc(Shape, size * 0.12, size * 0.13, 0xFFFFFF, 8),
		x + size * 0.13,
		y - size * 0.18,
		size * 0.135
	)
	if o.lid ~= false and not o.bead then
		local lid = {}
		for i = 0, 6 do
			local a = math.rad(28 + 124 * i / 6)
			lid[i + 1] = { math.cos(a) * size * 0.5, math.sin(a) * size * 0.64, size * 0.04 }
		end
		out:Add(Bits.line(Shape, lid, size * 0.085, ink))
	end
	if o.lash then
		for i = 0, 1 do
			local a = math.rad(30 + 27 * i)
			local cx, cy = o.lash * math.cos(a), math.sin(a)
			out:Add(Bits.line(Shape, {
				{ cx * size * 0.46, cy * size * 0.6 },
				{ cx * size * 0.72, cy * size * 0.86 + size * 0.05 },
			}, size * 0.1, ink))
		end
	end
	return out:Minor()
end

-- A line through points { x, y } or { x, y, z }, thick in the middle, thin at its ends.
function Bits.line(Shape: Any, points: { { number } }, thick: number, colour: any?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], p[3] or 0 }
	end
	return Shape.tube(list, function(share)
		return thick * (0.45 + 0.55 * math.sin(share * math.pi))
	end, { sides = 4, smooth = if #points > 4 then 1 else 3, colour = colour or Bits.INK, soft = 180 })
		:Calm(0.95)
		:Minor()
end

-- A round bow of a line, `width` across: its middle `rise` above its ends (below them when negative).
function Bits.arc(Shape: Any, width: number, rise: number, thick: number, colour: any?): Any
	local points = {}
	for i = 0, 8 do
		local a = math.pi * i / 8
		points[i + 1] = { -math.cos(a) * width / 2, math.sin(a) * rise }
	end
	return Bits.line(Shape, points, thick, colour)
end

-- An open laughing mouth facing +z with a tongue and a row of teeth; its upper lip at y = 0. teeth = false: none.
function Bits.mouth(Shape: Any, width: number, tall: number, options: any?): Any
	local o = options or {}
	local out = Shape.new()
	local count = 18
	-- The half below the lip, its corners rounded; `from`, `to`: only the slice between two depths.
	local function bowl(w: number, h: number, colour: any, z: number, dy: number)
		local shape = Shape.new()
		local middle = shape:Vertex(0, dy - h * 0.4, z)
		for i = 0, count do
			local a = math.pi + math.pi * i / count
			local c, s = math.cos(a), math.sin(a)
			shape:Vertex(math.sign(c) * math.abs(c) ^ 0.8 * w / 2, dy + s * h, z)
		end
		for i = 1, count do
			shape:Triangle(middle, middle + i, middle + i + 1, Shape.Colour.of(colour), -1, 0)
		end
		shape:Triangle(middle, middle + count + 1, middle + 1, Shape.Colour.of(colour), -1, 0)
		out:Add(shape)
	end
	local edge = math.min(width, tall) * 0.1
	bowl(width + edge * 2, tall + edge * 2, o.ink or Bits.INK, 0, edge)
	bowl(width, tall, o.deep or 0x8E1F3C, width * 0.025, 0)
	-- The tongue: two soft halves that stay inside the mouth.
	out:Add(
		Bits.disc(Shape, width * 0.54, tall * 0.5, o.tongue or 0xFF7F96, 16, 0xFFA3B2),
		0,
		-tall * 0.66,
		width * 0.05
	)
	if o.teeth ~= false then
		local teeth = Shape.new()
		local w, h = width * 0.76, tall * 0.2
		local corners = {
			teeth:Vertex(-w / 2, -tall * 0.03, 0),
			teeth:Vertex(w / 2, -tall * 0.03, 0),
			teeth:Vertex(w * 0.44, -h, 0),
			teeth:Vertex(-w * 0.44, -h, 0),
		}
		teeth:Triangle(corners[1], corners[4], corners[3], 0xFFFFFF, -1, 0)
		teeth:Triangle(corners[1], corners[3], corners[2], 0xFFFFFF, -1, 0)
		out:Add(teeth, 0, 0, width * 0.06)
	end
	return out:Calm(0.95):Minor()
end

--[[
	A whole face facing +z around the origin, `size` = width between the outer edges of the eyes.
	  mood    smile (default), laugh, sleep, wow, grump, tongue, cat, smirk
	  look    { x, y }       cheeks  colour or false        ink, white, iris, bead, lash = true, brows = true
]]
function Bits.face(Shape: Any, size: number, options: any?): Any
	local o = options or {}
	local mood = o.mood or "smile"
	local out = Shape.new()
	local e = size * 0.41
	for _, side in { -1, 1 } do
		local eye
		if mood == "sleep" then
			eye = Bits.arc(Shape, e * 1.05, -e * 0.42, e * 0.16, o.ink):Move(0, e * 0.12, 0)
			for i = -1, 1 do
				eye:Add(Bits.line(Shape, {
					{ i * e * 0.36, -e * (0.3 - 0.12 * math.abs(i)) },
					{ i * e * 0.5, -e * (0.56 - 0.16 * math.abs(i)) },
				}, e * 0.09, o.ink))
			end
		else
			eye = Bits.eye(Shape, e, {
				look = o.look or { -side * 0.3, 0 },
				ink = o.ink,
				white = o.white,
				iris = o.iris,
				bead = o.bead,
				lid = o.lid,
				lash = if o.lash then side else nil,
				happy = mood == "laugh" and not o.open,
			})
		end
		out:Add(eye, side * size * 0.3, size * 0.14, 0)
		if mood == "grump" or o.brows then
			local tilt = if mood == "grump" then 1 else -0.5
			out:Add(
				Bits.line(Shape, {
					{ -side * e * 0.62, -e * 0.28 * tilt },
					{ 0, e * 0.06 },
					{ side * e * 0.62, e * 0.28 * tilt },
				}, e * 0.2, o.ink),
				side * size * 0.3,
				size * (if mood == "grump" then 0.4 else 0.5),
				size * 0.07
			)
		end
		if o.cheeks ~= false then
			local cheek = Shape.Colour.of(o.cheeks or Bits.CHEEK)
			out:Add(Bits.disc(Shape, e * 0.72, e * 0.46, cheek, 16), side * size * 0.56, -size * 0.16, 0)
		end
	end
	local m = size * 0.2
	if mood == "laugh" then
		out:Add(Bits.mouth(Shape, size * 0.44, size * 0.34, o), 0, -size * 0.11, 0)
	elseif mood == "wow" then
		out:Add(Bits.disc(Shape, m * 1.1, m * 1.4, o.ink or Bits.INK, 18), 0, -size * 0.29, 0)
		out:Add(Bits.disc(Shape, m * 0.7, m * 0.55, 0xE0526E, 12), 0, -size * 0.35, size * 0.02)
	elseif mood == "sleep" then
		out:Add(Bits.disc(Shape, m * 0.62, m * 0.72, o.ink or Bits.INK, 14), 0, -size * 0.25, 0)
	elseif mood == "grump" then
		out:Add(Bits.arc(Shape, m * 2, m * 0.75, m * 0.27, o.ink), 0, -size * 0.34, 0)
	elseif mood == "cat" then
		for _, side in { -1, 1 } do
			out:Add(Bits.arc(Shape, m * 1.15, -m * 0.6, m * 0.25, o.ink), side * m * 0.56, -size * 0.14, 0)
		end
	elseif mood == "smirk" then
		out:Add(
			Bits.line(Shape, { { -m, -m * 0.35 }, { 0, -m * 0.55 }, { m * 1.1, m * 0.25 } }, m * 0.27, o.ink),
			0,
			-size * 0.18,
			0
		)
	else
		if mood == "tongue" then
			local tongue = Bits.disc(Shape, m * 1.06, m * 1.5, o.ink or Bits.INK, 16)
			tongue:Add(Bits.disc(Shape, m * 0.82, m * 1.26, 0xFF7F96, 16, 0xFFA3B2), 0, 0, size * 0.015)
			tongue:Add(
				Bits.line(Shape, { { 0, m * 0.5 }, { 0, -m * 0.15 } }, m * 0.1, 0xD9536F),
				0,
				0,
				size * 0.02
			)
			out:Add(tongue, m * 0.28, -size * 0.31, 0)
		end
		out:Add(Bits.arc(Shape, m * 2.1, -m * 0.85, m * 0.27, o.ink), 0, -size * 0.13, size * 0.035)
	end
	return out:Minor()
end

-- Lays a drawn thing on the front of a body like a sticker: every point of it follows the skin. `lift`: studs above it.
-- Where the skin is too steep for that it is turned with the skin there. flat = true: always turned, never bent.
function Bits.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?, flat: boolean?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if not z then
		return into
	end
	local l = lift or 0.07
	local turn = math.deg(math.atan2(nx, nz))
	local tilt = -math.deg(math.asin(math.clamp(ny, -1, 1)))
	thing:Turn(tilt, turn, 0)
	if flat or nz < 0.35 then
		into:Add(thing, x + nx * l, y + ny * l, z + nz * l)
		return into
	end
	-- How far each point stands off its own plane stays; the plane itself is pressed onto the skin.
	local known = {}
	thing:Warp(function(a, b, c)
		local off = a * nx + b * ny + c * nz
		local u, v = a - nx * off, b - ny * off
		local key = math.floor(u * 64 + 0.5) * 65536 + math.floor(v * 64 + 0.5)
		local skin = known[key]
		if skin == nil then
			local w = c - nz * off
			local there, mx, my, mz = body:Front(x + u, y + v)
			if there and mz > 0.2 and math.abs(there - z - w) < 1.2 * math.sqrt(u * u + v * v) + 0.1 then
				skin = { there - z, mx, my, mz }
			else
				skin = { w, nx, ny, nz } -- an edge of the body or a hole: stay on the plane
			end
			known[key] = skin
		end
		local far = off + l
		return u + skin[2] * far, v + skin[3] * far, skin[1] + skin[4] * far
	end)
	into:Add(thing, x, y, z)
	return into
end

-- Leaves out what nobody can see: triangles deep inside another ball or box of the same shape, or below
-- `floor` (the ground, or the rim of what it lies in).
-- Call it before the craft (ink doubles what is left). Not for shapes with a hollow round body that holds something.
function Bits.trim(shape: Any, floor: number?): Any
	local solid = {}
	for index, part in shape:Fit() do
		if part.kind == "ball" or part.kind == "box" then
			local share = if part.kind == "ball" then 0.43 else 0.4
			solid[index] = { part, part.sx * share, part.sy * share, part.sz * share, part.kind == "ball" }
		end
	end
	local x, y, z, f, c, o = shape.x, shape.y, shape.z, shape.f, shape.c, shape.o
	-- Per vertex the bodies it is inside of; asked for only when needed.
	local known = {}
	local function inside(n: number, own: number): boolean
		local list = known[n]
		if not list then
			list = {}
			known[n] = list
			for index, body in solid do
				local p, r = body[1], body[1].r
				local dx, dy, dz = x[n] - p.x, y[n] - p.y, z[n] - p.z
				local a = (dx * r[1] + dy * r[4] + dz * r[7]) / body[2]
				local b = (dx * r[2] + dy * r[5] + dz * r[8]) / body[3]
				local d = (dx * r[3] + dy * r[6] + dz * r[9]) / body[4]
				if
					if body[5]
						then a * a + b * b + d * d < 1
						else math.max(math.abs(a), math.abs(b), math.abs(d)) < 1
				then
					table.insert(list, index)
				end
			end
		end
		for _, index in list do
			if index ~= own then
				return true
			end
		end
		return false
	end
	local f2, c2, k2, g2, o2 = {}, {}, {}, {}, {}
	for t = 1, #o do
		local at = t * 3 - 2
		local p, q, r = f[at], f[at + 1], f[at + 2]
		local gone = o[t] >= 0 and inside(p, o[t]) and inside(q, o[t]) and inside(r, o[t])
		if floor and not gone then
			gone = y[p] < floor and y[q] < floor and y[r] < floor
		end
		if not gone then
			for k = 0, 2 do
				table.insert(f2, f[at + k])
				table.insert(c2, c[at + k])
			end
			table.insert(k2, shape.k[t])
			table.insert(g2, shape.g[t])
			table.insert(o2, o[t])
		end
	end
	-- Points that no triangle names any more go too: size and middle are measured from the points.
	local new, count = table.create(#x, 0), 0
	local keep = {}
	for at, n in f2 do
		if new[n] == 0 then
			count += 1
			new[n], keep[count] = count, n
		end
		f2[at] = new[n]
	end
	for _, key in { "x", "y", "z", "u", "v", "w" } do
		local old = shape[key]
		if old then
			local list = table.create(count, 0)
			for at, n in keep do
				list[at] = old[n]
			end
			shape[key] = list
		end
	end
	shape.f, shape.c, shape.k, shape.g, shape.o = f2, c2, k2, g2, o2
	return shape:Touch()
end

-- ─── Small things that make a big thing dear ────────────────────────────────────────────

-- A five-petalled flower lying on the ground, looking up. Its foot at the origin. 60 triangles.
function Bits.flower(Shape: Any, size: number, colour: any, heart: any?): Any
	local Colour = Shape.Colour
	local out = Shape.new()
	local pale, deep = Colour.of(colour), Colour.dark(Colour.of(colour), 0.16)
	Bits.around(5, function(a)
		-- One petal: a fan over its own middle, hollow towards the heart.
		local c, s = math.cos(a), math.sin(a)
		local middle = out:Vertex(c * size * 0.32, size * 0.1, s * size * 0.32)
		local ring = {}
		for k = 0, 7 do
			local b = k / 8 * 2 * math.pi
			local along, side = 0.31 + 0.24 * math.cos(b), 0.19 * math.sin(b)
			ring[k + 1] = out:Vertex(
				(c * along - s * side) * size,
				size * (0.02 + 0.22 * along),
				(s * along + c * side) * size
			)
		end
		for k = 1, 8 do
			out:Triangle(middle, ring[k % 8 + 1], ring[k], if k > 2 and k < 7 then deep else pale, -1, 0)
		end
	end)
	out:Add(
		Shape.ball(Vector3.new(size * 0.34, size * 0.24, size * 0.34), 1):Paint(heart or Bits.GOLD):Soft(180),
		0,
		size * 0.13,
		0
	)
	return out:Calm(0.8):Minor()
end

-- A tuft of `count` fat blades of grass, `tall` studs, bent outwards. 9 triangles a blade.
function Bits.tuft(Shape: Any, tall: number, colour: any, count: number?, seed: number?): Any
	local Colour = Shape.Colour
	local out = Shape.new()
	local s = seed or 1
	local base = Colour.of(colour)
	Bits.around(count or 5, function(a, i)
		local high = tall * (0.7 + 0.3 * math.sin(i * 2.3 + s) ^ 2)
		local lean = tall * (0.34 + 0.16 * math.cos(i * 1.7 + s))
		local wide = tall * 0.13
		local c, d = math.cos(a), math.sin(a)
		local rows = {}
		for r, row in { { 0.1 * tall, 0, 1 }, { lean * 0.5, high * 0.62, 0.8 } } do
			rows[r] = {}
			for k = 0, 2 do
				local b = a + k * 2 * math.pi / 3
				rows[r][k + 1] = out:Vertex(
					c * row[1] + math.cos(b) * wide * row[3],
					row[2],
					d * row[1] + math.sin(b) * wide * row[3]
				)
			end
		end
		local peak = out:Vertex(c * lean * 1.15, high, d * lean * 1.15)
		for k = 1, 3 do
			local n = k % 3 + 1
			local tone = if k == 2 then Colour.dark(base, 0.2) else base
			out:Triangle(rows[1][k], rows[2][k], rows[1][n], Colour.dark(tone, 0.18), -1, 0)
			out:Triangle(rows[1][n], rows[2][k], rows[2][n], tone, -1, 0)
			out:Triangle(rows[2][k], peak, rows[2][n], Colour.light(tone, 0.18), -1, 0)
		end
	end, s)
	return out:Calm(0.5):Minor()
end

-- A round, slightly squashed pebble standing on 0.
function Bits.pebble(Shape: Any, size: number, colour: any, seed: number?): Any
	local s = seed or 1
	return Shape.ball(Vector3.new(size, size * 0.62, size * (0.8 + 0.15 * math.sin(s))), 2, 2.5)
		:Soft(180)
		:Paint(colour)
		:Turn(0, s * 57, 0)
		:Move(0, size * 0.22, 0)
end

-- A plump heart or a rounded star facing +z, for badges and buttons.
function Bits.badge(Shape: Any, kind: string, size: number, colour: any, thick: number?): Any
	local outline = {}
	if kind == "heart" then
		for i = 0, 23 do
			local a = i / 24 * 2 * math.pi
			outline[i + 1] = {
				size * 0.5 * math.sin(a) ^ 3,
				size
					* (
						0.4 * math.cos(a)
						- 0.155 * math.cos(2 * a)
						- 0.06 * math.cos(3 * a)
						- 0.03 * math.cos(4 * a)
					),
			}
		end
	else
		for i = 0, 24 do
			local a = i / 25 * 2 * math.pi + math.pi / 2
			local r = size * (0.39 + 0.11 * math.cos(5 * (a - math.pi / 2)))
			outline[i + 1] = { math.cos(a) * r, math.sin(a) * r }
		end
	end
	return Shape.slab(
		outline,
		thick or size * 0.25,
		{ round = size * 0.07, steps = 1, puff = size * 0.08, rings = 2, colour = colour }
	)
end

-- A bow of ribbon facing +z, `width` across.
function Bits.bow(Shape: Any, width: number, colour: any): Any
	local out = Shape.new()
	local deep = Shape.Colour.dark(Shape.Colour.of(colour), 0.16)
	for _, side in { -1, 1 } do
		out:Add(
			Shape.ball(Vector3.new(width * 0.44, width * 0.36, width * 0.22), 3, 2.6)
				:Paint(colour)
				:Turn(0, 0, side * 14),
			side * width * 0.27,
			width * 0.04,
			0
		)
		out:Add(
			Shape.ball(Vector3.new(width * 0.2, width * 0.15, width * 0.08), 2)
				:Paint(deep)
				:Turn(0, 0, side * 14),
			side * width * 0.27,
			width * 0.045,
			width * 0.09
		)
		out:Add(Shape.tube({
			{ side * width * 0.05, 0, 0 },
			{ side * width * 0.16, -width * 0.2, width * 0.03 },
			{ side * width * 0.24, -width * 0.42, 0 },
		}, width * 0.075, { sides = 5, smooth = 0, flat = 0.4, colour = deep }))
	end
	out:Add(
		Shape.ball(Vector3.new(width * 0.2, width * 0.2, width * 0.2), 2, 2.6):Paint(colour),
		0,
		0,
		width * 0.04
	)
	return out
end

-- Points of a closed ring. flat = true: lying on the ground, else standing with its hole towards z.
function Bits.ring(count: number, radius: any, flat: boolean?, height: any?): { { number } }
	local points = {}
	for i = 1, count do
		local a = (i - 1) / count * 2 * math.pi
		local r = if type(radius) == "function" then radius(a) else radius
		local h = if type(height) == "function" then height(a) else height or 0
		points[i] = if flat
			then { math.cos(a) * r, h, math.sin(a) * r }
			else { math.cos(a) * r, math.sin(a) * r, h }
	end
	return points
end

-- fn(angle, index) for `count` places around the middle.
function Bits.around(count: number, fn: (number, number) -> (), from: number?)
	for i = 1, count do
		fn((i - 1) / count * 2 * math.pi + (from or 0), i)
	end
end

-- An arched door or sign lying in the plane z = 0, standing on y = 0.
function Bits.arch(Shape: Any, width: number, height: number, thick: number, colour: any): Any
	local outline = {}
	local r = width / 2
	table.insert(outline, { r, 0 })
	for i = 0, 8 do
		local a = i / 8 * math.pi
		table.insert(outline, { math.cos(a) * r, height - r + math.sin(a) * r })
	end
	table.insert(outline, { -r, 0 })
	for _, p in outline do
		p[2] -= height / 2
	end
	return Shape.slab(outline, thick, { round = 0.12, steps = 1, colour = colour }):Move(0, height / 2, 0)
end

-- A lathe body that stands on 0 from { radius, height } points.
function Bits.pot(Shape: Any, profile: Any, colour: any, sides: number?, more: any?): Any
	local options = more or {}
	options.sides, options.smooth, options.colour = sides or 18, options.smooth or 2, colour
	return Shape.lathe(profile, options)
end

-- The same without a floor or a lid: cheaper by what nobody sees. Its outside is where the profile is widest.
function Bits.open(
	Shape: Any,
	profile: { { any } },
	colour: any,
	sides: number?,
	smooth: number?,
	more: any?
): Any
	local options = more or {}
	options.sides, options.smooth, options.colour, options.open = sides or 18, smooth or 1, colour, true
	local volume = 0
	for i = 2, #profile do
		local a, c = profile[i - 1], profile[i]
		volume += (a[1] + c[1]) ^ 2 * (c[2] - a[2])
	end
	local list = profile
	if volume > 0 then
		list = {}
		for i = #profile, 1, -1 do
			table.insert(list, profile[i])
		end
	end
	return Shape.lathe(list, options)
end

-- A round post from a to b.
function Bits.post(Shape: Any, a: any, b: any, radius: any, colour: any, sides: number?): Any
	return Shape.tube({ a, b }, radius, { sides = sides or 7, cap = "round", colour = colour })
end

return Bits
