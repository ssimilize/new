--!native
--!optimize 2
--[[
	Plush: a cuddly toy. A form swells between its seams and sinks in at each of them, small creases run from the seam into the
	cloth, thick even stitches cross it, and the nap lies in short strokes, three and three.

		local plush = Plush.new(w, { seams = { {
		        across = fn(x, y, z) -> studs to the seam (its sign tells the side),
		        along = fn(x, y, z) -> studs along it,
		        on = fn(x, y, z) -> above 0 where there is this seam (default: everywhere),
		        deep = 0.045, wide = 0.11, step = 0.17 (between two stitches), long = 0.062, thick = 0.017, skip = { [n] = true } } },
		        thread = colour })
		plush:Form(field) -> Field
		plush:Paint(shape, colour, { nap = fn(x, y, z) -> u, v (nil: none there), size = 0.27 })      creases, seam, stitches, nap
		Plush.wrap(cx, cz, r) -> such a nap place: around an upright axis, on all sides
		Plush.tone(colour)                      the shade of plush: deeper and fuller. For tones.tint
		Plush.stuffing(w, { Vector3 }, r, colour) -> Shape      a wad that wells out
		Plush.label(w, colour) -> Shape         a folded label with washing signs, 0.17 x 0.13, sewn in at its upper edge at the origin,
		                                        looks to -Z
		Plush.zip(w, places, outs, { gap = fn(t) -> half the opening, size = 0.1, brass, tape,
		                                        onto = fn(Vector3) -> Vector3 (back onto the cloth) }) -> tape, teeth      both sides of
		                                        a zip along these places; outs: the way out of the cloth at each
		Plush.slider(w, size, brass, pull) -> body, tab      its slider around the origin, looks to -Z, up is shut; the tab hangs down
		Plush.quilt(w, map, { across, up, cells = 3, thick = 0.05, puff = 0.07, colour = fn(i, k) }) -> Shape      a quilt of patches:
		                                        map(u, v) -> Vector3, 0..1 each; both sides, closed at its edge
		Plush.stitches(w, shape, map, back, across, up, thread)      its seams painted: back(x, y, z) -> u, v
]]
type Any = any
local abs, sin, min, max, floor, sqrt, exp =
	math.abs, math.sin, math.min, math.max, math.floor, math.sqrt, math.exp

local Plush = {}
Plush.__index = Plush

function Plush.new(w: Any, o: Any): Any
	return setmetatable({ w = w, seams = o.seams or {}, thread = o.thread }, Plush)
end

function Plush:Form(field: any): any
	local seams = self.seams
	return function(x: number, y: number, z: number): number
		local far = field(x, y, z)
		if far > 0.3 or far < -0.3 then
			return far
		end
		for _, one in seams do
			if one.on and one.on(x, y, z) <= -0.02 then
				continue
			end
			local d = abs(one.across(x, y, z)) / (one.wide or 0.11)
			if d < 3 then
				far += (one.deep or 0.045) * exp(-d * d)
			end
		end
		return far
	end
end

function Plush.tone(colour: number): number
	local r, g, b = colour // 65536, colour // 256 % 256, colour % 256
	local grey = (r * 0.3 + g * 0.59 + b * 0.11)
	local k = if grey > 210 then 0.86 else 0.76
	r, g, b =
		(grey + (r - grey) * 1.14) * k,
		(grey + (g - grey) * 1.14) * k,
		(grey + (b - grey) * 1.14) * (k + 0.05)
	r, g, b = math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(b, 0, 255)
	return floor(r + 0.5) * 65536 + floor(g + 0.5) * 256 + floor(b + 0.5)
end

function Plush.wrap(cx: number, cz: number, r: number): any
	return function(x: number, y: number, z: number): (number, number)
		return math.atan2(x - cx, cz - z) * r, y
	end
end

function Plush:Paint(shape: Any, colour: number, o: Any?)
	local w, more = self.w, o or {}
	if w.far then
		return
	end
	local Cut, mix = w.Cut, w.Colour.mix
	local dark, light = Plush.tone(colour), mix(colour, 0xFFFFFF, 0.3)
	if more.nap then
		local size = more.size or 0.27
		local function strokes(which: number): any
			return function(x: number, y: number, z: number): number
				local u, v = more.nap(x, y, z)
				if not u then
					return -0.1
				end
				local row = floor(v / size)
				u += size * 0.5 * (row % 2)
				local column = floor(u / size)
				local own = sin(column * 12.99 + row * 78.23) * 43758.5
				own -= floor(own)
				if (own > 0.5) ~= (which == 1) or own > 0.86 then
					return -0.05
				end
				u = u / size - column - 0.5 + 0.16 * (own - 0.4)
				v = v / size - row - 0.5
				-- Three strokes side by side, the middle one is the longest; they lean a little.
				u += v * 0.22
				local best = -1
				for k = -1, 1 do
					local long = if k == 0 then 0.3 else 0.21
					local t = (v + 0.05 * abs(k)) / long
					if abs(t) < 1 then
						best = max(best, 0.05 * (1 - t * t) * (0.6 + 0.4 * t) - abs(u - k * 0.17))
					end
				end
				return best * size
			end
		end
		Cut.split(shape, strokes(1), mix(colour, dark, 0.7))
		Cut.split(shape, strokes(2), light)
	end
	for _, one in self.seams do
		local on = one.on or function()
			return 1
		end
		local step = one.step or 0.17
		-- Creases: small wedges that run out of the seam between the stitches.
		Cut.split(shape, function(x, y, z)
			local d = abs(one.across(x, y, z))
			local s = one.along(x, y, z) / step
			local n = floor(s)
			local u = abs(s - n - 0.5) * step
			local long = 0.1 + 0.05 * sin(n * 2.4)
			return min(0.015 * (1 - d / long) - u * 0.9, on(x, y, z))
		end, dark)
		Cut.split(shape, function(x, y, z)
			return min(0.0125 - abs(one.across(x, y, z)), on(x, y, z))
		end, mix(dark, w.ink, 0.62))
		local thread = one.thread or self.thread
		if thread then
			local long, thick, skip = one.long or 0.062, one.thick or 0.017, one.skip or {}
			local function bar(grow: number): any
				return function(x: number, y: number, z: number): number
					local s = one.along(x, y, z) / step
					local n = floor(s + 0.5)
					if skip[n] then
						return -0.05
					end
					local u = abs(s - n) * step
					local v = max(abs(one.across(x, y, z)) - long + thick, 0)
					return min(thick + grow - sqrt(u * u + v * v), on(x, y, z))
				end
			end
			Cut.split(shape, bar(0.009), mix(dark, w.ink, 0.7))
			Cut.split(shape, bar(0), thread)
		end
	end
end

function Plush.stuffing(w: Any, places: { Vector3 }, r: number, colour: number): Any
	local whole = w.Shape.new()
	for i, at in places do
		local own = r * (1 + 0.22 * sin(i * 2.4))
		whole:Add(
			w.Loft.make({
				{ -own * 0.8, own * 0.55 },
				{ -own * 0.15, own },
				{ own * 0.5, own * 0.8 },
				{ own * 0.86, own * 0.3 },
			}, { sides = if w.far then 4 else 7, crisp = 180, colour = colour }),
			CFrame.new(at) * CFrame.Angles(i * 1.3, i * 2.1, i * 0.7)
		)
	end
	whole:Touch()
	return whole
end

function Plush.label(w: Any, colour: number): Any
	local label = w.Shape.new()
	local owner = label:Part("label")
	local X, Y, Z = 0.085, -0.15, 0.012
	local function corner(x: number, y: number, z: number): number
		return label:Vertex(x, y, z)
	end
	local a, b, d, e = corner(-X, 0.02, -Z), corner(X, 0.02, -Z), corner(X, Y, -Z * 2), corner(-X, Y, -Z * 2)
	local f, g, h, i = corner(-X, 0.02, Z), corner(X, 0.02, Z), corner(X, Y, Z * 2), corner(-X, Y, Z * 2)
	label:Quad(a, b, d, e, colour, -0.5, owner)
	label:Quad(g, f, i, h, colour, -0.5, owner)
	label:Quad(b, g, h, d, colour, -0.5, owner)
	label:Quad(f, a, e, i, colour, -0.5, owner)
	label:Quad(e, d, h, i, colour, -0.5, owner)
	if not w.far then
		-- A tub, a circle that has been crossed out, a heart: whoever can read it.
		w.Cut.split(label, function(x, y, _z)
			local tub = max(abs(x) - 0.05 - 0.12 * (y + 0.05), abs(y + 0.045) - 0.022)
			local ring = abs(sqrt((x + 0.03) ^ 2 + (y + 0.108) ^ 2) - 0.02) - 0.005
			local cross = max(abs(x + 0.03 - (y + 0.108)) - 0.006, abs(x + 0.03) - 0.02)
			local u, v = abs(x - 0.035), y + 0.108
			local heart = sqrt((u - 0.01) ^ 2 + (v - 0.006) ^ 2) - 0.013
			local tip = max(u + v * -0.9 - 0.021, v - 0.004)
			return -min(abs(tub) - 0.005, ring, cross, heart, tip)
		end, w.Colour.mix(0x35607A, w.ink, 0.3))
	end
	return label
end

function Plush.zip(w: Any, places: { Vector3 }, outs: { Vector3 }, o: Any): (Any, Any)
	local size, gap = o.size or 0.1, o.gap or function()
		return 0
	end
	local onto = o.onto or function(q: Vector3): Vector3
		return q
	end
	local tape, teeth = w.Shape.new(), w.Shape.new()
	local cloth, brass = tape:Part("tape"), teeth:Part("teeth")
	local n = #places
	local long = 0
	local at = { 0 }
	for i = 2, n do
		long += (places[i] - places[i - 1]).Magnitude
		at[i] = long
	end
	local function frame(s: number): (Vector3, Vector3, Vector3, Vector3)
		local i = 1
		while i < n - 1 and at[i + 1] < s do
			i += 1
		end
		local t = math.clamp((s - at[i]) / (at[i + 1] - at[i]), 0, 1)
		local p, out = places[i]:Lerp(places[i + 1], t), outs[i]:Lerp(outs[i + 1], t)
		local way = (places[i + 1] - places[i]).Unit
		out = (out - way * out:Dot(way)).Unit
		return p, way, out, way:Cross(out)
	end
	local rows = if w.far then 5 else o.rows or 14
	for side = -1, 1, 2 do
		local before: { number }? = nil
		for i = 0, rows do
			local s = long * i / rows
			local p, _, out, across = frame(s)
			local inner = onto(p + across * (side * (gap(i / rows) + size * 0.12)))
			local outer = onto(p + across * (side * (gap(i / rows) + size * 0.85)))
			local ring = {}
			for k, q in { inner + out * 0.012, outer + out * 0.02, outer - out * 0.05 } do
				ring[k] = tape:Vertex(q.X, q.Y, q.Z)
			end
			if before then
				for k = 1, 2 do
					if side > 0 then
						tape:Quad(before[k], before[k + 1], ring[k + 1], ring[k], o.tape, -0.5, cloth)
					else
						tape:Quad(before[k + 1], before[k], ring[k], ring[k + 1], o.tape, -0.5, cloth)
					end
				end
			end
			before = ring
		end
		if not w.far then
			-- Teeth: one of this side, one of the other; where it is shut they fill each other's gaps.
			local step = size * 0.95
			local many = floor(long / step)
			for i = 0, many - 1 do
				local s = (i + (if side > 0 then 0.75 else 0.25)) * step
				local p, way, out, across = frame(s)
				local open = gap(s / long)
				local a = onto(p + across * (side * (open - size * 0.16)))
				local b = onto(p + across * (side * (open + size * 0.42)))
				local top, low = out * (size * 0.34), way * (size * 0.24)
				local v = {}
				for k, q in { a - low, a + low, b + low * 0.7, b - low * 0.7 } do
					v[k] = teeth:Vertex(q.X + top.X, q.Y + top.Y, q.Z + top.Z)
					v[k + 4] = teeth:Vertex(q.X, q.Y, q.Z)
				end
				local function face(i1: number, i2: number, i3: number, i4: number)
					if side > 0 then
						teeth:Quad(v[i4], v[i3], v[i2], v[i1], o.brass, -0.5, brass)
					else
						teeth:Quad(v[i1], v[i2], v[i3], v[i4], o.brass, -0.5, brass)
					end
				end
				face(1, 2, 3, 4)
				face(2, 1, 5, 6)
				face(1, 4, 8, 5)
				face(3, 2, 6, 7)
			end
		end
	end
	return tape, teeth
end

function Plush.slider(w: Any, size: number, brass: number, pull: number): (Any, Any)
	local s = size
	local body = w.Loft.make({
		{ -0.62 * s, 0.34 * s, 0.2 * s, 0.1 * s },
		{ -0.4 * s, 0.46 * s, 0.36 * s, 0.1 * s },
		{ 0.35 * s, 0.6 * s, 0.38 * s, 0.1 * s },
		{ 0.62 * s, 0.46 * s, 0.2 * s, 0.1 * s },
	}, { sides = if w.far then 5 else 10, crisp = 60, colour = brass })
	local tab = w.Loft.make({
		{ -1.75 * s, 0.16 * s, 0.07 * s, 0.07 * s },
		{ -1.5 * s, 0.32 * s, 0.1 * s, 0.1 * s },
		{ -0.8 * s, 0.24 * s, 0.09 * s, 0.09 * s },
		{ -0.1 * s, 0.13 * s, 0.07 * s, 0.07 * s },
		{ 0.05 * s, 0.09 * s, 0.05 * s, 0.05 * s },
	}, { sides = if w.far then 4 else 8, crisp = 60, colour = pull })
	return body, tab
end

function Plush.quilt(w: Any, map: (number, number) -> Vector3, o: Any): Any
	local across, up = o.across, o.up
	local cells = if w.far then 1 else o.cells or 3
	local columns, rows = across * cells, up * cells
	local thick, puff = o.thick or 0.05, if w.far then 0 else o.puff or 0.07
	local shape = w.Shape.new()
	local owner = shape:Part("quilt")
	local function way(u: number, v: number): Vector3
		local e = 0.02
		local a = map(min(u + e, 1), v) - map(max(u - e, 0), v)
		local b = map(u, min(v + e, 1)) - map(u, max(v - e, 0))
		return a:Cross(b).Unit
	end
	local net: { { { number } } } = { {}, {} }
	for face = 1, 2 do
		local sign = if face == 1 then 1 else -1
		for i = 0, columns do
			net[face][i] = {} :: any
			for k = 0, rows do
				local u, v = i / columns, k / rows
				local swell = abs(sin(math.pi * u * across) * sin(math.pi * v * up)) ^ 0.7
				local p = map(u, v) + way(u, v) * (sign * (thick * 0.5 + puff * swell))
				local number = shape:Vertex(p.X, p.Y, p.Z)
				net[face][i][k] = number
			end
		end
		for i = 0, columns - 1 do
			for k = 0, rows - 1 do
				local own = net[face]
				local colour = o.colour(i // cells + 1, k // cells + 1)
				local a, b, d, e = own[i][k], own[i + 1][k], own[i + 1][k + 1], own[i][k + 1]
				if face == 1 then
					shape:Quad(a, b, d, e, colour, -0.5, owner)
				else
					shape:Quad(b, a, e, d, colour, -0.5, owner)
				end
			end
		end
	end
	-- Its edge, all the way around.
	local edge = {}
	for i = 0, columns - 1 do
		table.insert(edge, { i, 0 })
	end
	for k = 0, rows - 1 do
		table.insert(edge, { columns, k })
	end
	for i = columns, 1, -1 do
		table.insert(edge, { i, rows })
	end
	for k = rows, 1, -1 do
		table.insert(edge, { 0, k })
	end
	for n, one in edge do
		local two = edge[n % #edge + 1]
		shape:Quad(
			net[1][two[1]][two[2]],
			net[1][one[1]][one[2]],
			net[2][one[1]][one[2]],
			net[2][two[1]][two[2]],
			o.edge or o.colour(1, 1),
			-0.5,
			owner
		)
	end
	return shape
end

function Plush.stitches(w: Any, shape: Any, back: any, across: number, up: number, o: Any)
	if w.far then
		return
	end
	local Cut, mix = w.Cut, w.Colour.mix
	-- How large a patch is in studs, so that a stitch is as long everywhere.
	local wide, high = o.wide, o.high
	local function near(x: number, y: number, z: number): (number, number)
		local u, v = back(x, y, z)
		local a, b = u * across, v * up
		local da, db = (a - floor(a + 0.5)) * wide, (b - floor(b + 0.5)) * high
		-- (The outer edge has a hem of its own.)
		if a < 0.4 or a > across - 0.4 then
			da = 1
		end
		if b < 0.4 or b > up - 0.4 then
			db = 1
		end
		if abs(da) < abs(db) then
			return abs(da), b * high
		end
		return abs(db), a * wide
	end
	Cut.split(shape, function(x, y, z)
		local d = near(x, y, z)
		return 0.014 - d
	end, function(_x, _y, _z, _a, _b, _c, colour)
		return mix(Plush.tone(colour), w.ink, 0.6)
	end)
	local function bar(grow: number): any
		return function(x: number, y: number, z: number): number
			local d, s = near(x, y, z)
			local u = (s / 0.17) % 1 - 0.5
			local v = max(d - 0.05, 0)
			return 0.019 + grow - sqrt((u * 0.17) ^ 2 + v * v)
		end
	end
	Cut.split(shape, bar(0.009), function(_x, _y, _z, _a, _b, _c, colour)
		return mix(Plush.tone(colour), w.ink, 0.7)
	end)
	Cut.split(shape, bar(0), o.thread)
end

return Plush
