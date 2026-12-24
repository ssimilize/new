--!native
--!optimize 2
--[[
	Fluff: loose wool. Every form is a heap of round puffs, each lying over the one below and showing only its lower edge, as a cloud is
	drawn; tufts stand off from it; no seam, no stitch and no ink inside, and the line around it is plum instead of black.

		Fluff.soft(w, function() ... end)      what is put in there gets the plum line (Fluff.line(w))
		local fluff = Fluff.new(w, rows, { size = 0.26, seed = 1, deep = 0.05, from = y?, to = y? })      a heap in the form of a Loft: `rows`
		                       as Loft wants them. size = how far it is from puff to puff; from, to: only there
		fluff:Loft(options) -> Shape      with its bumps in the outline. Loft.make options; sides 28 is good for 8 puffs around
		fluff:Paint(shape, { colour, shade?, light?, line? })      the puffs as paint; colour may be fn(x, y, z)
		fluff:Tufts({ every = 3, long = 0.09, colour }) -> Shape      little horns of wool on every third puff, bent
		Fluff.ball(w, r, { size?, seed?, sides?, rows?, flat = 1 }) -> fluff      a pompom around the origin
		Fluff.spark(w, { from, to, colour, wide = 0.035, seed }) -> Shape      a small zigzag of static, flat, seen from all sides
		Fluff.tone(w, colour) -> colour      the shade of wool: lilac, never grey. For tones.tint
]]
type Any = any
local V = Vector3.new
local sqrt, min, max, sin, cos, floor, pi =
	math.sqrt, math.min, math.max, math.sin, math.cos, math.floor, math.pi

local Fluff = {}
Fluff.__index = Fluff

function Fluff.line(w: Any): number
	return w.Colour.mix(w.Colour.mix(w.colours.second, w.ink, 0.62), w.colours.accent, 0.08)
end

function Fluff.soft(w: Any, make: () -> ())
	local ink = w.ink
	w.ink = Fluff.line(w)
	local ok, why = pcall(make)
	w.ink = ink
	if not ok then
		error(why, 0)
	end
end

function Fluff.tone(w: Any, colour: number): number
	return w.Colour.mix(w.Cut.shade(colour, 0.9), w.colours.second, 0.45)
end

function Fluff.new(w: Any, rows: Any, o: Any): Any
	local size, seed = o.size or 0.26, o.seed or 1
	local self = setmetatable(
		{ w = w, rows = rows, size = size, deep = o.deep or 0.05, r = size * 0.74, puffs = {} },
		Fluff
	)
	-- Rings of puffs, one above the other along the wall (not along the height: a flat shoulder gets its own).
	local wall, sum = { 0 }, 0
	for i = 2, #rows do
		local a, b = rows[i - 1], rows[i]
		sum += sqrt((b[1] - a[1]) ^ 2 + ((b[2] - a[2]) ^ 2 + ((b[3] or b[2]) - (a[3] or a[2])) ^ 2) / 2)
		wall[i] = sum
	end
	local many = max(floor(sum / (size * 0.8) + 0.5), 1)
	for j = 0, many do
		local at = sum * j / many
		local i = 2
		while i < #rows and wall[i] < at do
			i += 1
		end
		local t = (at - wall[i - 1]) / max(wall[i] - wall[i - 1], 1e-6)
		local a, b = rows[i - 1], rows[i]
		local function get(k: number): number
			local function one(row: Any): number
				return row[k] or (if k >= 5 then 0 elseif k == 4 then row[3] or row[2] else row[2])
			end
			return one(a) + (one(b) - one(a)) * t
		end
		local y, wide, front, back, cx, cz = a[1] + (b[1] - a[1]) * t, get(2), get(3), get(4), get(5), get(6)
		if (o.from and y < o.from) or (o.to and y > o.to) then
			continue
		end
		local round = pi * (wide + (front + back) / 2)
		local count = max(floor(round / size + 0.5), 1)
		for k = 0, count - 1 do
			local n = j * 7.13 + k * 3.7 + seed * 11.3
			local turn = 2 * pi * (k + (j % 2) * 0.5 + 0.16 * math.noise(n, 1.5)) / count
			local s, c = sin(turn), -cos(turn)
			local up = y + size * 0.14 * math.noise(n, 7.5)
			local r = self.r * (1 + 0.22 * math.noise(n, 4.5))
			table.insert(self.puffs, { cx + s * wide, up, cz + c * (if c < 0 then front else back), r, s, c })
		end
	end
	-- The upper ones lie over the lower ones.
	table.sort(self.puffs, function(a, b)
		return a[2] > b[2]
	end)
	return self
end

function Fluff:Loft(options: Any?): Any
	local o = options or {}
	local w = self.w
	local shape = w.Loft.make(self.rows, {
		sides = o.sides or (if w.far then 10 else 28),
		crisp = o.crisp or 180,
		colour = o.colour or 0xFFFFFF,
		bottom = o.bottom,
		top = o.top,
	})
	local puffs, deep = self.puffs, self.deep * (if w.far then 0.7 else 1)
	for i = 1, #shape.x do
		local x, y, z = shape.x[i], shape.y[i], shape.z[i]
		local most, wx, wz = 0, 0, 0
		for _, p in puffs do
			local d = (x - p[1]) ^ 2 + (y - p[2]) ^ 2 + (z - p[3]) ^ 2
			local much = 1 - d / (p[4] * p[4])
			if much > most then
				most, wx, wz = much, p[5], p[6]
			end
		end
		if most > 0 then
			local out = deep * sqrt(most)
			shape.x[i], shape.z[i] = x + wx * out, z + wz * out
		end
	end
	return shape:Touch() or shape
end

function Fluff:Paint(shape: Any, o: Any)
	local w = self.w
	if w.far then
		return
	end
	local mix = w.Colour.mix
	local puffs = self.puffs
	local count = #puffs
	local shades, lines, lights = {}, {}, {}
	local function tint(base: number): (number, number, number)
		local shade = shades[base]
		if not shade then
			shade = o.shade or Fluff.tone(w, base)
			shades[base] = shade
			lines[base] = o.line or mix(shade, Fluff.line(w), 0.55)
			lights[base] = o.light or mix(base, 0xFFFFFF, 0.8)
		end
		return shade, lines[base], lights[base]
	end
	w.Cut.split(shape, function()
		return 1
	end, function(x, y, z, _, _, _, old)
		local base = if type(o.colour) == "function" then o.colour(x, y, z) else o.colour
		if not base then
			return old
		end
		local shade, line, light = tint(base)
		for i = 1, count do
			local p = puffs[i]
			local dy = y - p[2]
			local r = p[4]
			if dy > r or dy < -r then
				continue
			end
			local dx, dz = x - p[1], z - p[3]
			local d2 = dx * dx + dy * dy + dz * dz
			if d2 < r * r then
				local d = sqrt(d2)
				-- Across: along the wall, to its right.
				local a = dx * -p[6] + dz * p[5]
				local low = -dy / max(d, 1e-4)
				if low > 0.12 then
					local rim = r - d
					if rim < 0.013 * min((low - 0.12) * 5, 1) then
						return line
					elseif rim < r * 0.34 * low then
						return shade
					end
				elseif (a + r * 0.3) ^ 2 + ((dy - r * 0.34) * 1.7) ^ 2 < (r * 0.17) ^ 2 then
					return light
				end
				return base
			end
		end
		return shade
	end)
end

function Fluff:Tufts(o: Any): Any
	local w = self.w
	local shape = w.Shape.new()
	if w.far then
		return shape
	end
	local owner = shape:Part("lathe")
	local every, long, colour = o.every or 3, o.long or 0.09, o.colour
	local shade = Fluff.tone(w, colour)
	for i = o.first or 1, #self.puffs, every do
		local p = self.puffs[i]
		local out = V(p[5], 0.25 * sin(i * 2.1), p[6]).Unit
		local side = V(-p[6], 0, p[5])
		local up = out:Cross(side)
		local root = V(p[1], p[2], p[3]) + out * (self.deep * 0.4)
		local bend = side * (0.5 * sin(i * 1.7)) + V(0, 0.45, 0)
		local wide = long * 0.42
		local ring, mid = {}, {}
		for k = 0, 2 do
			local a = 2 * pi * k / 3
			local off = side * (cos(a) * wide) + up * (sin(a) * wide)
			local q = root + off
			ring[k + 1] = shape:Vertex(q.X, q.Y, q.Z)
			local m = root + out * (long * 0.55) + bend * (long * 0.18) + off * 0.62
			mid[k + 1] = shape:Vertex(m.X, m.Y, m.Z)
		end
		local t = root + out * long + bend * (long * 0.75)
		local tip = shape:Vertex(t.X, t.Y, t.Z)
		for k = 1, 3 do
			local n = k % 3 + 1
			shape:Quad(ring[k], ring[n], mid[n], mid[k], if k == 1 then shade else colour, 0.2, owner)
			shape:Triangle(mid[k], mid[n], tip, colour, 0.2, owner)
		end
	end
	return shape:Outward() or shape
end

function Fluff.ball(w: Any, r: number, options: Any?): Any
	local o = options or {}
	local rows = {}
	local many = o.rows or (if w.far then 4 else 7)
	for i = 0, many do
		local a = pi * i / many
		rows[i + 1] = { -r * (o.flat or 1) * cos(a), max(r * sin(a), 0.004) }
	end
	return Fluff.new(w, rows, { size = o.size or r * 0.72, seed = o.seed, deep = o.deep or r * 0.14 })
end

function Fluff.spark(w: Any, o: Any): Any
	local shape = w.Shape.new()
	local owner = shape:Part("lathe")
	local a, b, wide = o.from, o.to, o.wide or 0.035
	local way = b - a
	local side = way:Cross(o.up or V(0, 0, 1)).Unit
	local up = side:Cross(way.Unit)
	local seed = o.seed or 1
	local rows = {}
	for i = 0, 4 do
		local t = i / 4
		local off = if i == 0 or i == 4
			then 0
			else (if i % 2 == 0 then 1 else -1) * (0.16 + 0.06 * sin(seed + i))
		local p = a + way * t + side * (off * way.Magnitude)
		local half = wide * (if i == 0 or i == 4 then 0.12 else 1)
		rows[i + 1] = {}
		for k, one in { side * half, up * half, side * -half, up * -half } do
			local q = p + one
			rows[i + 1][k] = shape:Vertex(q.X, q.Y, q.Z)
		end
	end
	for i = 1, 4 do
		for k = 1, 4 do
			local n = k % 4 + 1
			shape:Quad(rows[i][k], rows[i][n], rows[i + 1][n], rows[i + 1][k], o.colour, -1, owner)
		end
	end
	return shape:Outward() or shape
end

return Fluff
