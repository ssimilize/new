--[[
	Ink: how the things of Comic City are printed. Flat colour, one hard line between light and shade, the shade in print dots
	(the picture `dots` of packages/Craft/Tiles), an ink line around everything, and no soft light anywhere.

		Ink.make(make, shape, { line, level, fine, more, ink }) -> pieces     more = drawings that lie on it, without a line
		Ink.stroke(Shape, points, wide, colour)     a flat pen stroke through { x, y } with round ends, facing +z
		Ink.poly(Shape, outline, colour, z)         any flat form, also one with dents
		Ink.word(Shape, text, high, colour)         fat letters with an ink edge and a shadow, middle at 0
		Ink.bang(Shape, size, word, one, two)       a burst with a word on it     Ink.burst(points, out, inner, seed) its outline
		Ink.rays(Shape, w, h, count, one, two, x, y) a box full of rays           Ink.dots(...) a box full of growing dots
		Ink.mask(Shape, body, { size, y, colour, mouth })   mask, eyes, nose and mouth of a hero, on the front of a body
		Ink.sheet(Shape, across, down, at, thick, front, back)   a cape, a page: at(u, v) -> x, y, z
		Ink.hole(points, outer, inner, seed)     Ink.torn(Shape, outline, hole, z, colour, rows)     Ink.rags(...)   a punched page
		Ink.comet(Shape, size, one, two)            the mark of the heroes: a star with three strokes behind it
	The rest is from world_neon/Lux: ring belt disc flat round on wrap bowl line blade cull.
]]

type Any = any

local Ink = {}

Ink.INK, Ink.PAPER = 0x15122E, 0xFFFBEE
Ink.RED, Ink.CYAN, Ink.YELLOW, Ink.BLUE = 0xFF3B3F, 0x1BB4FF, 0xFFD21F, 0x1B5FE0
Ink.PINK, Ink.ORANGE, Ink.MINT, Ink.VIOLET = 0xFF4FA3, 0xFF8A1F, 0x3FE0B4, 0x7A4BF0
Ink.MOUTH, Ink.TONGUE, Ink.CHEEK = 0x8A1430, 0xFF8FA0, 0xFF9C8A

local TAU = 2 * math.pi

function Ink.ring(radius: number, count: number, z: number?): { { number } }
	local list = {}
	for i = 0, count - 1 do
		local a = i / count * TAU
		list[i + 1] = { math.cos(a) * radius, math.sin(a) * radius, z or 0 }
	end
	return list
end

-- The same lying down: around the y axis.
function Ink.belt(radius: number, count: number, y: number): { { number } }
	local list = {}
	for i = 0, count - 1 do
		local a = i / count * TAU
		list[i + 1] = { math.cos(a) * radius, y, math.sin(a) * radius }
	end
	return list
end

function Ink.disc(Shape: Any, width: number, height: number, colour: any, points: number?): Any
	local out = Shape.new()
	local middle = out:Vertex(0, 0, 0)
	local count = points or 18
	for i = 1, count do
		local a = i / count * TAU
		out:Vertex(math.cos(a) * width / 2, math.sin(a) * height / 2, 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, Shape.Colour.of(colour), -1, 0)
	end
	return out:Calm(0.95)
end

-- Any flat form around its own middle, facing +z.
function Ink.flat(Shape: Any, outline: { any }, colour: any): Any
	local out = Shape.new()
	local x, y = 0, 0
	for _, p in outline do
		x += p[1] / #outline
		y += p[2] / #outline
	end
	local area = 0
	for i, p in outline do
		local q = outline[i % #outline + 1]
		area += p[1] * q[2] - q[1] * p[2]
	end
	local middle = out:Vertex(x, y, 0)
	for _, p in outline do
		out:Vertex(p[1], p[2], 0)
	end
	for i = 1, #outline do
		local a, b = middle + i, middle + i % #outline + 1
		if area < 0 then
			a, b = b, a
		end
		out:Triangle(middle, a, b, Shape.Colour.of(colour), -1, 0)
	end
	return out:Calm(0.95)
end

-- An outline with round corners.
function Ink.round(points: { { number } }, radius: number, steps: number?): { { number } }
	local out, count = {}, steps or 4
	for i, p in points do
		local a, b = points[(i - 2) % #points + 1], points[i % #points + 1]
		local function towards(q: { number }): (number, number)
			local x, y = q[1] - p[1], q[2] - p[2]
			local size = math.sqrt(x * x + y * y)
			local far = math.min(radius, size * 0.45)
			return p[1] + x / size * far, p[2] + y / size * far
		end
		local ax, ay = towards(a)
		local bx, by = towards(b)
		for k = 0, count do
			local t = k / count
			local u = 1 - t
			out[#out + 1] = {
				u * u * ax + 2 * u * t * p[1] + t * t * bx,
				u * u * ay + 2 * u * t * p[2] + t * t * by,
			}
		end
	end
	return out
end

-- Lays a flat thing on the front of a body, tilted as the skin is there.
function Ink.on(body: Any, thing: Any, x: number, y: number, into: Any, lift: number?): Any
	local z, nx, ny, nz = body:Front(x, y)
	if not z then
		return into
	end
	local away = lift or 0.05
	thing:Turn(-math.deg(math.asin(math.clamp(ny, -1, 1))), 0, 0):Turn(0, math.deg(math.atan2(nx, nz)), 0)
	return into:Add(thing, x + nx * away, y + ny * away, z + nz * away)
end

-- Lays a drawing (made flat, at x and y) on a round body, every corner of it by itself: nothing of it dips under the skin.
function Ink.wrap(body: Any, drawing: Any, lift: number?, size: number?): Any
	local away = lift or 0.1
	return drawing:Fine(size or 4):Warp(function(x, y, z)
		local front = body:Front(x, y)
		return x, y, (front or 0) + away + z
	end)
end

-- Half a disc, flat above, round below.
function Ink.bowl(Shape: Any, width: number, height: number, colour: any, points: number?): Any
	local out = Shape.new()
	local count = points or 14
	local middle = out:Vertex(0, 0, 0)
	for i = 0, count do
		local a = math.pi + math.pi * i / count
		out:Vertex(math.cos(a) * width / 2, math.sin(a) * height, 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i + 1, Shape.Colour.of(colour), -1, 0)
	end
	return out:Calm(0.95)
end

-- A line on a face through points { x, y }.
function Ink.line(Shape: Any, points: { { number } }, thick: number, colour: any?, fine: boolean?): Any
	local list = {}
	for i, p in points do
		list[i] = { p[1], p[2], 0 }
	end
	return Shape.tube(list, thick / 2, {
		sides = if fine then 6 else 4,
		smooth = if fine then 4 else 2,
		colour = colour or Ink.INK,
		soft = 180,
		flat = 0.4,
	}):Calm(0.95)
end

function Ink.blade(Shape: Any, points: { { number } }, wide: number, o: Any): Any
	local rings, count = o.rings or 9, #points
	local function spot(t: number): Vector3
		local at = math.clamp(t, 0, 1) * (count - 1)
		local i = math.min(math.floor(at), count - 2)
		local u = at - i
		local function p(k: number): Vector3
			local q = points[math.clamp(k, 1, count)]
			return Vector3.new(q[1], q[2], q[3])
		end
		local a, b, c, d = p(i), p(i + 1), p(i + 2), p(i + 3)
		return b
			+ (c - a) * (0.5 * u)
			+ (a * 2 - b * 5 + c * 4 - d) * (0.5 * u * u)
			+ (b * 3 - a - c * 3 + d) * (0.5 * u * u * u)
	end
	local out = Shape.new()
	local along, across = {}, {}
	local function vertex(at: Vector3, t: number, s: number): number
		local index = out:Vertex(at.X, at.Y, at.Z)
		along[index], across[index] = t, s
		return index
	end
	local SPOTS = { -1, -0.5, 0, 0.5, 1 }
	local bulge, root = o.bulge or 0.55, o.root or 0.6
	local centre = o.centre and Vector3.new(o.centre[1], o.centre[2], o.centre[3])
	local before
	local function face(a: number, b: number, c: number)
		out:Triangle(a, b, c, 0xFFFFFF, 0.1, 0)
	end
	for i = 0, rings do
		local t = i / rings
		local at = spot(t)
		local go = (spot(t + 0.03) - spot(t - 0.03)).Unit
		local up = if centre then at - centre else Vector3.new(o.out[1], o.out[2], o.out[3])
		local side = go:Cross(up).Unit
		up = side:Cross(go).Unit
		local ring
		if i == rings then
			local tip = vertex(at, 1, 0)
			for k = 1, #before.front - 1 do
				face(before.front[k], before.front[k + 1], tip)
			end
			for k = 1, #before.back - 1 do
				face(before.back[k + 1], before.back[k], tip)
			end
			break
		end
		local w = wide
			* (root + (1 - root) * math.min(1, t / 0.4) ^ 0.7)
			* (1 - math.max(0, (t - 0.4) / 0.6) ^ 2.2)
		ring = { front = {}, back = {} }
		for k, s in SPOTS do
			ring.front[k] = vertex(at + side * (s * w) + up * (bulge * w * (1 - s * s)), t, s)
		end
		ring.back[1], ring.back[5] = ring.front[1], ring.front[5]
		for k = 2, 4 do
			local s = SPOTS[k]
			local low = if o.both then bulge * (1 - s * s) else -0.1
			ring.back[k] = if o.both or k == 3 then vertex(at + side * (s * w) - up * (low * w), t, s) else 0
		end
		if not o.both then
			ring.back = { ring.front[1], ring.back[3], ring.front[5] }
		end
		if before then
			for _, name in { "front", "back" } do
				local a, b = before[name], ring[name]
				for k = 1, #a - 1 do
					if name == "front" then
						face(a[k], a[k + 1], b[k + 1])
						face(a[k], b[k + 1], b[k])
					else
						face(a[k + 1], a[k], b[k])
						face(a[k + 1], b[k], b[k + 1])
					end
				end
			end
		else
			-- The root is closed.
			for k = 2, #ring.front - 1 do
				face(ring.front[1], ring.front[k + 1], ring.front[k])
			end
			for k = 2, #ring.back - 1 do
				face(ring.back[1], ring.back[k], ring.back[k + 1])
			end
		end
		before = ring
	end
	for i, n in out.f do
		out.c[i] = Shape.Colour.of(o.colour(along[n], across[n], out.x[n], out.y[n], out.z[n]))
	end
	return out:Outward():Plain("ball")
end

-- Takes away what nobody ever sees: the triangles whose middle says so.
function Ink.cull(shape: Any, hidden: (number, number, number) -> boolean): Any
	local x, y, z, f = shape.x, shape.y, shape.z, shape.f
	local keep = { f = {}, c = {}, k = {}, g = {}, o = {} }
	for i = 1, #f, 3 do
		local a, b, c = f[i], f[i + 1], f[i + 2]
		if not hidden((x[a] + x[b] + x[c]) / 3, (y[a] + y[b] + y[c]) / 3, (z[a] + z[b] + z[c]) / 3) then
			for e = 0, 2 do
				table.insert(keep.f, f[i + e])
				table.insert(keep.c, shape.c[i + e])
			end
			local t = (i + 2) // 3
			table.insert(keep.k, shape.k[t])
			table.insert(keep.g, shape.g[t])
			table.insert(keep.o, shape.o[t])
		end
	end
	for key, list in keep do
		shape[key] = list
	end
	return shape:Touch()
end

local function hash(n: number): number
	local v = math.sin(n * 12.9898) * 43758.5453
	return v - math.floor(v)
end

local LX, LY, LZ = -0.42, 0.72, 0.55 -- the light of the page: from the upper left

function Ink.make(make: Any, shape: Any, options: Any?): { any }
	local o = options or {}
	local Shape, Craft = make.Shape, make.Craft
	local Colour = Shape.Colour
	local ax, ay, az, bx, by, bz = shape:Bounds()
	local unit = (bx - ax + by - ay + bz - az) / 3
	local line = o.line or math.clamp(unit * 0.018, 0.07, 1.6)
	local plain = shape:Clone()
	if o.fine then
		shape:Fine(unit * o.fine)
	end
	-- What lies in the shade is marked in the lowest bit of its colour, and becomes a piece of its own.
	shape:Paint(function(_, _, _, _, _, _, colour)
		return colour - colour % 2
	end)
	local level = o.level or 0.02
	shape:Split(
		function(_, _, _, nx, ny, nz)
			return nx * LX + ny * LY + nz * LZ - level
		end,
		nil,
		function(_, _, _, _, _, _, colour)
			local deep = Colour.of(Colour.mix(colour, Colour.dark(colour, 0.5, 0), 0.42))
			return deep - deep % 2 + 1
		end
	)
	local dark = shape:Clone()
	local function split(one: Any, wanted: number)
		local keep = { f = {}, c = {}, k = {}, g = {}, o = {} }
		for i = 1, #one.f, 3 do
			if one.c[i] % 2 == wanted then
				for e = 0, 2 do
					table.insert(keep.f, one.f[i + e])
					table.insert(keep.c, one.c[i + e])
				end
				local t = (i + 2) // 3
				table.insert(keep.k, one.k[t])
				table.insert(keep.g, one.g[t])
				table.insert(keep.o, one.o[t])
			end
		end
		for key, list in keep do
			one[key] = list
		end
		one:Touch()
	end
	split(shape, 0)
	split(dark, 1)
	shape:Calm(0.92)
	dark:Calm(0.92)
	if o.more then
		shape:Add(o.more)
	end
	if o.ink ~= false then
		shape:Hull(line, Ink.INK, { of = plain, uneven = 0.25, below = 0.2 })
	end
	local out = { Craft.piece(shape, "SmoothPlastic") }
	if #dark.f > 0 then
		table.insert(
			out,
			Craft.piece(
				dark,
				"SmoothPlastic",
				{ tile = if Craft.Tiles.Of.dots then "dots" else nil, grain = o.grain }
			)
		)
	end
	return out
end

function Ink.stroke(Shape: Any, points: { { number } }, wide: number, colour: any): Any
	local out, half, tint = Shape.new(), wide / 2, Shape.Colour.of(colour)
	for i = 1, #points do
		local p, q = points[i], points[i + 1]
		if q then
			local dx, dy = q[1] - p[1], q[2] - p[2]
			local size = math.sqrt(dx * dx + dy * dy) + 1e-9
			local ox, oy = -dy / size * half, dx / size * half
			local a, b = out:Vertex(p[1] - ox, p[2] - oy, 0), out:Vertex(q[1] - ox, q[2] - oy, 0)
			local c, d = out:Vertex(q[1] + ox, q[2] + oy, 0), out:Vertex(p[1] + ox, p[2] + oy, 0)
			out:Triangle(a, b, c, tint, -1, 0)
			out:Triangle(a, c, d, tint, -1, 0)
		end
		out:Add(Ink.disc(Shape, wide, wide, colour, 7), p[1], p[2], 0.001 * i)
	end
	return out:Calm(0.95)
end

function Ink.poly(Shape: Any, outline: { any }, colour: any, z: number?): Any
	local out = Shape.slab(outline, 0.02, { colour = colour })
	-- Only its front.
	Ink.cull(out, function(_, _, d)
		return d < 0.005
	end)
	return out:Move(0, 0, (z or 0) - 0.01):Calm(0.95)
end

-- Strokes of the letters, 10 high; the first number is how wide the letter is.
local LETTERS: { [string]: any } = {
	A = { 7, { { 0, 0 }, { 3.5, 10 }, { 7, 0 } }, { { 1.5, 3.6 }, { 5.5, 3.6 } } },
	B = {
		6.4,
		{
			{ 0, 5.4 },
			{ 3.8, 5.4 },
			{ 5.6, 6.6 },
			{ 5.6, 8.8 },
			{ 3.8, 10 },
			{ 0, 10 },
			{ 0, 0 },
			{ 4.2, 0 },
			{ 6.2, 1.2 },
			{ 6.2, 4 },
			{ 3.8, 5.4 },
		},
	},
	M = { 8, { { 0, 0 }, { 0.6, 10 }, { 4, 3.8 }, { 7.4, 10 }, { 8, 0 } } },
	O = {
		7.2,
		{
			{ 3.6, 10 },
			{ 1, 8.6 },
			{ 0, 5 },
			{ 1, 1.4 },
			{ 3.6, 0 },
			{ 6.2, 1.4 },
			{ 7.2, 5 },
			{ 6.2, 8.6 },
			{ 3.6, 10 },
		},
	},
	P = { 6, { { 0, 0 }, { 0, 10 }, { 4, 10 }, { 6, 8.8 }, { 6, 6 }, { 4, 4.6 }, { 0, 4.6 } } },
	W = { 9, { { 0, 10 }, { 2.2, 0 }, { 4.5, 7 }, { 6.8, 0 }, { 9, 10 } } },
	H = { 6.4, { { 0, 0 }, { 0, 10 } }, { { 6.4, 0 }, { 6.4, 10 } }, { { 0, 5 }, { 6.4, 5 } } },
	Z = { 6.8, { { 0, 10 }, { 6.8, 10 }, { 0, 0 }, { 6.8, 0 } } },
	["!"] = { 1, { { 0.5, 10 }, { 0.5, 3.6 } }, { { 0.5, 0.2 }, { 0.5, 0 } } },
	["?"] = {
		5.6,
		{ { 0, 8 }, { 1.2, 9.8 }, { 4, 10 }, { 5.6, 8.2 }, { 5, 6 }, { 2.8, 4.8 }, { 2.8, 3.4 } },
		{ { 2.8, 0.2 }, { 2.8, 0 } },
	},
	[" "] = { 2.4 },
}

function Ink.word(Shape: Any, text: string, high: number, colour: any, bare: boolean?): Any
	local out, long = Shape.new(), -2.6
	for i = 1, #text do
		long += LETTERS[string.sub(text, i, i)][1] + 2.6
	end
	local layers: { any } = if bare
		then { { 2.6, colour, 0, 0, 0 } }
		else { { 4.7, Ink.INK, 0.4, -0.5, 0 }, { 2.4, colour, 0, 0, 0.2 } }
	for _, layer in layers do
		local x = -long / 2
		for i = 1, #text do
			local letter = LETTERS[string.sub(text, i, i)]
			for n = 2, #letter do
				local points = {}
				for k, p in letter[n] do
					points[k] = { x + p[1] + layer[3], p[2] - 5 + layer[4] }
				end
				out:Add(Ink.stroke(Shape, points, layer[1], layer[2]), 0, 0, layer[5] * 10)
			end
			x += letter[1] + 2.6
		end
	end
	return out:Scale(high / 10, high / 10, high / 100)
end

function Ink.burst(points: number, out: number, inner: number, seed: number, wide: number?): { { number } }
	local list = {}
	for i = 0, points * 2 - 1 do
		local a = i / points * math.pi + 0.2
		local r = if i % 2 == 0 then out * (0.84 + 0.32 * hash(i + seed)) else inner
		list[i + 1] = { math.cos(a) * r * (wide or 1.3), math.sin(a) * r }
	end
	return list
end

-- The same form a little larger: what is seen of the ink behind it.
local function grown(outline: { { number } }, by: number): { { number } }
	local out = {}
	for i, p in outline do
		local r = math.sqrt(p[1] ^ 2 + p[2] ^ 2)
		local k = 1 + by * (if i % 2 == 1 then 2.1 else 1.15) / r
		out[i] = { p[1] * k, p[2] * k }
	end
	return out
end

function Ink.bang(
	Shape: Any,
	size: number,
	word: string,
	one: any,
	two: any,
	seed: number?,
	thick: number?
): Any
	local wide = 1.36
	local outer, inner =
		Ink.burst(13, size, size * 0.68, seed or 1, wide),
		Ink.burst(11, size * 0.8, size * 0.54, (seed or 1) + 40, wide)
	local out = Shape.slab(grown(outer, size * 0.055), thick or size * 0.12, { colour = Ink.INK }):Calm(0.95)
	local z = (thick or size * 0.12) / 2 + size * 0.012
	out:Add(Ink.poly(Shape, outer, two, z))
	out:Add(Ink.poly(Shape, grown(inner, size * 0.035), Ink.INK, z + size * 0.012))
	out:Add(Ink.poly(Shape, inner, one, z + size * 0.024))
	local long = 0
	for i = 1, #word do
		long += LETTERS[string.sub(word, i, i)][1] + 2.6
	end
	local high = math.min(size * 1.7 / long * 10, size * 0.72)
	out:Add(Ink.word(Shape, word, high, Ink.PAPER):Turn(0, 0, 7), 0, 0, z + size * 0.045)
	return out
end

-- A box w x h (halves) full of rays that meet at x, y.
function Ink.rays(
	Shape: Any,
	w: number,
	h: number,
	count: number,
	one: any,
	two: any,
	x: number?,
	y: number?
): Any
	local out = Shape.new()
	local cx, cy = x or 0, y or 0
	local function edge(i: number): (number, number)
		local a = i / count * TAU + 0.137
		local c, s = math.cos(a), math.sin(a)
		local tx = if c > 0 then (w - cx) / c elseif c < 0 then (-w - cx) / c else math.huge
		local ty = if s > 0 then (h - cy) / s elseif s < 0 then (-h - cy) / s else math.huge
		local t = math.min(tx, ty)
		return cx + c * t, cy + s * t
	end
	for i = 0, count - 1 do
		local colour = Shape.Colour.of(if i % 2 == 0 then one else two)
		local ax, ay = edge(i)
		local bx, by = edge(i + 1)
		local m, a, b = out:Vertex(cx, cy, 0), out:Vertex(ax, ay, 0), out:Vertex(bx, by, 0)
		if math.abs(ax - bx) > 1e-4 and math.abs(ay - by) > 1e-4 then
			local corner = out:Vertex(
				if math.abs(math.abs(ax) - w) < 1e-4 then ax else bx,
				if math.abs(math.abs(ay) - h) < 1e-4 then ay else by,
				0
			)
			out:Triangle(m, a, corner, colour, -1, 0)
			out:Triangle(m, corner, b, colour, -1, 0)
		else
			out:Triangle(m, a, b, colour, -1, 0)
		end
	end
	return out:Calm(0.95)
end

-- Dots that grow from the top to the bottom of a box (halves w, h), on nothing.
function Ink.dots(Shape: Any, w: number, h: number, step: number, colour: any): Any
	local out, row = Shape.new(), 0
	for y = -h + step * 0.5, h - step * 0.5, step * 0.86 do
		row += 1
		local r = step * 0.5 * math.clamp((h * 0.7 - y) / (2 * h) * 1.25, 0, 0.92)
		if r > step * 0.07 then
			for x = -w + step * (0.5 + (row % 2) * 0.5), w - step * 0.45, step do
				out:Add(Ink.disc(Shape, r * 2, r * 2, colour, 6), x, y, 0)
			end
		end
	end
	return out:Calm(0.95)
end

-- A sheet that hangs or waves: at(u, v) -> x, y, z with u -1..1 and v 0..1 (down). Closed, so that it can have an ink line.
function Ink.sheet(
	Shape: Any,
	across: number,
	down: number,
	at: (number, number) -> (number, number, number),
	thick: number,
	front: any,
	back: any
): Any
	local out = Shape.new()
	local a, b = {}, {}
	local face, rear = Shape.Colour.of(front), Shape.Colour.of(back)
	for j = 0, down do
		a[j], b[j] = {}, {}
		for i = 0, across do
			local u, v = i / across * 2 - 1, j / down
			local x, y, z = at(u, v)
			local e = 0.02
			local ax, ay, az = at(u + e, v)
			local bx, by, bz = at(u, v + e)
			ax, ay, az, bx, by, bz = ax - x, ay - y, az - z, bx - x, by - y, bz - z
			local nx, ny, nz = by * az - bz * ay, bz * ax - bx * az, bx * ay - by * ax
			local size = math.sqrt(nx * nx + ny * ny + nz * nz) + 1e-9
			local k = thick / 2 / size
			a[j][i] = out:Vertex(x + nx * k, y + ny * k, z + nz * k)
			b[j][i] = out:Vertex(x - nx * k, y - ny * k, z - nz * k)
		end
	end
	for j = 0, down - 1 do
		for i = 0, across - 1 do
			out:Quad(a[j + 1][i], a[j + 1][i + 1], a[j][i + 1], a[j][i], face, 0.5, 0)
			out:Quad(b[j][i], b[j][i + 1], b[j + 1][i + 1], b[j + 1][i], rear, 0.5, 0)
		end
		out:Quad(a[j][0], b[j][0], b[j + 1][0], a[j + 1][0], face, 0.5, 0)
		out:Quad(a[j + 1][across], b[j + 1][across], b[j][across], a[j][across], face, 0.5, 0)
	end
	for i = 0, across - 1 do
		out:Quad(a[0][i], a[0][i + 1], b[0][i + 1], b[0][i], face, 0.5, 0)
		out:Quad(a[down][i + 1], a[down][i], b[down][i], b[down][i + 1], face, 0.5, 0)
	end
	return out
end

-- Where a line from 0 at this angle leaves an outline: the way to it.
local function edge(outline: { any }, a: number): number
	local dx, dy = math.cos(a), math.sin(a)
	local best = 0
	for i, p in outline do
		local q = outline[i % #outline + 1]
		local ex, ey = q[1] - p[1], q[2] - p[2]
		local cross = dx * ey - dy * ex
		if math.abs(cross) > 1e-9 then
			local t = (p[1] * ey - p[2] * ex) / cross
			local u = (p[1] * dy - p[2] * dx) / cross
			if t > best and u >= -1e-6 and u <= 1 + 1e-6 then
				best = t
			end
		end
	end
	return best
end

-- The star that is punched out of a page: `points` tips; every second point lies on `inner`.
function Ink.hole(points: number, outer: number, inner: number, seed: number): { { number } }
	return Ink.burst(points, outer, inner, seed, 1)
end

-- A flat page with that hole, facing +z at z. paint(x, y, share) -> colour, share 0 at the hole and 1 at the edge.
function Ink.torn(Shape: Any, outline: { any }, hole: { any }, z: number, colour: any, rows: number?): Any
	local out = Shape.new()
	local angles: { number } = {}
	for _, p in outline do
		table.insert(angles, math.atan2(p[2], p[1]) % TAU)
	end
	for _, p in hole do
		table.insert(angles, math.atan2(p[2], p[1]) % TAU)
	end
	table.sort(angles)
	local list, last = {}, -1
	for _, a in angles do
		if a - last > 1e-3 then
			table.insert(list, a)
			last = a
		end
	end
	local steps, rings = rows or 1, {}
	for i, a in list do
		local from, to = edge(hole, a), edge(outline, a)
		rings[i] = {}
		for k = 0, steps do
			local r = from + (to - from) * k / steps
			rings[i][k] = out:Vertex(math.cos(a) * r, math.sin(a) * r, z)
		end
	end
	for i in list do
		local j = i % #list + 1
		for k = 0, steps - 1 do
			local tint = Shape.Colour.of(if type(colour) == "function" then colour(i, k, list[i]) else colour)
			out:Triangle(rings[i][k], rings[i][k + 1], rings[j][k + 1], tint, -1, 0)
			out:Triangle(rings[i][k], rings[j][k + 1], rings[j][k], tint, -1, 0)
		end
	end
	return out:Calm(0.95)
end

-- The rags around the hole: every tooth of the page between two tips is bent back.
function Ink.rags(Shape: Any, hole: { any }, long: number, back: number, colour: any): Any
	local out = Shape.new()
	for i = 1, #hole, 2 do
		local a, b, c = hole[i], hole[i % #hole + 1], hole[(i + 1) % #hole + 1]
		-- b is the inner point: its two flanks fold outwards over the page.
		local size = math.sqrt(b[1] ^ 2 + b[2] ^ 2)
		local tip = { b[1] * (1 + long / size), b[2] * (1 + long / size) }
		local function side(p: { number })
			local m = { p[1] * 0.35 + b[1] * 0.65, p[2] * 0.35 + b[2] * 0.65 }
			local v1, v2, v3 =
				out:Vertex(b[1], b[2], 0), out:Vertex(m[1], m[2], 0), out:Vertex(tip[1], tip[2], back)
			local v4, v5, v6 =
				out:Vertex(b[1], b[2], 0), out:Vertex(m[1], m[2], 0), out:Vertex(tip[1], tip[2], back)
			local tint = Shape.Colour.of(colour)
			out:Triangle(v1, v2, v3, tint, -1, 0)
			out:Triangle(v4, v6, v5, tint, -1, 0)
		end
		side(a)
		side(c)
	end
	return out:Calm(0.9)
end

function Ink.comet(Shape: Any, size: number, one: any, two: any): Any
	local out = Shape.new()
	for i = -1, 1 do
		out:Add(
			Ink.stroke(
				Shape,
				{ { -1.2 - math.abs(i) * 0.5, i * 1.5 - 0.6 }, { -4.6 + math.abs(i) * 1.1, i * 1.7 - 2.2 } },
				0.9,
				two
			),
			0,
			0,
			0.1
		)
	end
	out:Add(Ink.poly(Shape, Shape.Outline.star(5, 3.5, 1.7, 0.4), one, 0.25), 1, 0.8, 0)
	return out:Scale(size / 7, size / 7, size / 7)
end

-- size = height of the mask. mouth = "grin" | "smile" | "oh" | false; look = { x, y } of the pupils.
function Ink.mask(Shape: Any, body: Any, options: Any): Any
	local o = options
	local s, y = o.size, o.y or 0
	local face = Shape.new()
	local w = s * (o.wide or 1.55)
	local outline = Shape.Outline.smooth({
		{ -w * 1.06, s * 0.5 },
		{ -w * 0.5, s * 0.62 },
		{ 0, s * 0.42 },
		{ w * 0.5, s * 0.62 },
		{ w * 1.06, s * 0.5 },
		{ w * 0.98, -s * 0.12 },
		{ w * 0.56, -s * 0.56 },
		{ s * 0.2, -s * 0.36 },
		{ 0, -s * 0.24 },
		{ -s * 0.2, -s * 0.36 },
		{ -w * 0.56, -s * 0.56 },
		{ -w * 0.98, -s * 0.12 },
	}, 2)
	face:Add(Ink.poly(Shape, outline, o.colour, 0), 0, y, 0)
	local look = o.look or { 0, 0 }
	local deep = s * (o.deep or 1)
	for side = -1, 1, 2 do
		local x = side * w * 0.47
		face:Add(Ink.disc(Shape, s * 0.98, s * 0.94, Ink.INK, 20), x, y + s * 0.02, deep * 0.03)
		face:Add(Ink.disc(Shape, s * 0.84, s * 0.8, 0xFFFFFF, 20), x, y + s * 0.02, deep * 0.05)
		local px, py = x - side * s * 0.1 + look[1] * s * 0.16, y + look[2] * s * 0.16
		face:Add(Ink.disc(Shape, s * 0.46, s * 0.54, Ink.INK, 16), px, py, deep * 0.07)
		face:Add(Ink.disc(Shape, s * 0.17, s * 0.17, 0xFFFFFF, 8), px - s * 0.07, py + s * 0.13, deep * 0.09)
		if o.cheeks ~= false then
			face:Add(Ink.disc(Shape, s * 0.5, s * 0.3, Ink.CHEEK, 14), side * w * 0.8, y - s * 0.72, 0)
		end
	end
	local low = y - (o.low or s * 0.78)
	if o.nose ~= false then
		face:Add(Ink.disc(Shape, s * 0.3, s * 0.2, Ink.INK, 12), 0, low + s * 0.16, s * 0.03)
	end
	if o.mouth == "grin" then
		local mouth = Ink.bowl(Shape, s * 0.98, s * 0.6, Ink.INK, 18)
		mouth:Add(Ink.bowl(Shape, s * 0.82, s * 0.48, Ink.MOUTH, 18), 0, -s * 0.04, s * 0.02)
		mouth:Add(Ink.disc(Shape, s * 0.42, s * 0.24, Ink.TONGUE, 12), 0, -s * 0.36, s * 0.04)
		face:Add(mouth, 0, low - s * 0.06, 0)
	elseif o.mouth == "oh" then
		face:Add(Ink.disc(Shape, s * 0.42, s * 0.52, Ink.INK, 16), 0, low - s * 0.3, 0)
	elseif o.mouth ~= false then
		face:Add(
			Ink.stroke(
				Shape,
				{ { -s * 0.36, 0 }, { -s * 0.18, -s * 0.16 }, { s * 0.18, -s * 0.16 }, { s * 0.36, 0 } },
				s * 0.12,
				Ink.INK
			),
			0,
			low - s * 0.12,
			0
		)
	end
	return Ink.wrap(body, face, o.lift or s * 0.05, o.fine or s * 0.6)
end

return Ink
