--!native
--!optimize 2
--[[
	Puff: a mass of round bumps: an afro, puffs and buns of curls, clouds, foam. A smooth core and on it one dome for every
	bump, so that the outline is scalloped; what lies inside of others is left out. Painted in three flat tones whose borders
	are made of the bumps themselves.

		Puff.around(n, { r = 1, size = 0.3, vary = 0.2, flat = { a, b, c }, middle = Vector3, keep = fn(way) -> boolean, seed })
		          -> balls     n balls evenly over a round form: { a, b, c, radius }, from the middle of the head (or of the puff)
		Puff.egg(middle, a, b, c) -> form      a smooth core for Puff.head
		Puff.head(w, hair, { balls, form, line = Shell.line(...), step, back, rows, edge, thin, soft, from, to, top, fade, ... look })
		          on the head: the core down to a clean hair line, the domes on it. Without form the balls themselves are the core
		Puff.free(w, hair, { balls, core = radius, at = Vector3 (its middle, from the middle of the head), chain, ... look })
		          one that stands on its own
	look:     name, colour = 0x | fn(a, b, c) -> 0x (the calm middle), lit = 0x (the bumps in the light), deep = 0x (the underside),
		      high = 0.5, low = -0.3 (from where on a bump is lit, below which it is deep: 1 = straight to the light .. -1),
		      arc = 0x | false: the thin light on the upper edge of every bump that is not lit (without it the back of an afro is one flat mass),
		      ticks = false: no small marks, middle = Vector3 (of the whole), finish, domes = 9 (sides of a dome), fine = 3 (its rows), ink
		      swirl = 0x: curls as one draws them: a hook on most bumps, a whole spiral on every third; no two turned alike
		      round = 0.7: with cloud, every ball has its own light, from above and from outside: its shade is a sickle on its lower edge
		      cloud = 0.4: every ball white above, `colour` in between, `deep` below, and all of it deeper below that height
		      slope = 0.3: with cloud, how fast it gets lighter with the height. A high tower needs less, or its upper half has no shade at all
]]

local Shell = require(script.Parent.Shell)

local Puff = {}

local sqrt, max, sin, cos, abs = math.sqrt, math.max, math.sin, math.cos, math.abs
local LX, LY, LZ = 0.2, 0.94, -0.27 -- light from above: the crown is bright, the underside deep

function Puff.around(n: number, o: any): any
	local balls = {}
	local size, vary, seed = o.size or 0.3, o.vary or 0.2, o.seed or 0
	local flat, middle = o.flat or { 1, 1, 1 }, o.middle or Vector3.zero
	for i = 0, n - 1 do
		local y = 1 - 2 * (i + 0.5) / n
		local flatness = sqrt(1 - y * y)
		local t = i * 2.39996 + seed
		local way = Vector3.new(cos(t) * flatness, y, sin(t) * flatness)
		if not o.keep or o.keep(way) then
			local s = size * (1 + vary * sin(i * 2.7 + seed * 3))
			table.insert(balls, {
				middle.X + way.X * o.r * flat[1],
				middle.Y + way.Y * o.r * flat[2],
				middle.Z + way.Z * o.r * flat[3],
				s,
			})
		end
	end
	return balls
end

-- The distance to all of them together, with soft valleys.
function Puff.field(balls: any, smooth: number?): (number, number, number) -> number
	local k = smooth or 0.05
	return function(a, b, c)
		local best, next_ = 9, 9
		for _, one in balls do
			local x, y, z = a - one[1], b - one[2], c - one[3]
			local d = sqrt(x * x + y * y + z * z) - one[4]
			if d < best then
				best, next_ = d, best
			elseif d < next_ then
				next_ = d
			end
		end
		local gap = max(k - (next_ - best), 0) / k
		return best - gap * gap * k * 0.25
	end
end

-- Three flat tones whose borders are made of the bumps themselves: lit ones on top, the calm middle, the deep underside, and a
-- few ticks where a bump turns away from the light.
local function paint(w: any, hair: any, shape: any, o: any, origin: Vector3)
	local mix = w.Colour.mix
	local ox, oy, oz = origin.X, origin.Y, origin.Z
	local middle = o.middle
	if not middle then
		local mx, my, mz = 0, 0, 0
		for _, one in o.balls do
			mx, my, mz = mx + one[1], my + one[2], mz + one[3]
		end
		middle = Vector3.new(mx, my, mz) / #o.balls
	end
	local colour = o.colour or hair.base
	local lit = o.lit or mix(hair.base, 0xFFFFFF, 0.2)
	local deep = o.deep or w.Cut.shade(if type(colour) == "function" then hair.base else colour, 1)
	local high, low = o.high or 0.5, o.low or -0.3
	-- Every bump: where it looks out of the whole, and how far that is turned to the light.
	local bumps = {}
	for i, one in o.balls do
		local way = Vector3.new(one[1], one[2], one[3]) - middle
		if way.Magnitude < one[4] * 0.3 then
			continue -- the core
		end
		way = way.Unit
		local at = Vector3.new(one[1], one[2], one[3]) + way * one[4]
		local light = way.X * LX + way.Y * LY + way.Z * LZ
		-- Up the slope towards the light, along the surface.
		local up = Vector3.new(LX, LY, LZ) - way * light
		up = if up.Magnitude > 0.05 then up.Unit else Vector3.yAxis
		table.insert(bumps, { at.X, at.Y, at.Z, one[4], light, up.X, up.Y, up.Z, i })
	end
	local count = #bumps
	local px, py, pz = math.huge, 0, 0
	local top, calm, tick, arc = -1, -1, -1, -1
	local function find(x: number, y: number, z: number)
		if x == px and y == py and z == pz then
			return
		end
		px, py, pz = x, y, z
		local a, b, c = x - ox, y - oy, z - oz
		top, calm, tick, arc = -1, -1, -1, -1
		local first, first2 = 9, nil -- the bump this place belongs to
		for i = 1, count do
			local one = bumps[i]
			local r = one[4]
			local ex, ey, ez = a - one[1], b - one[2], c - one[3]
			local far = ex * ex + ey * ey + ez * ez
			if far > r * r * 2.2 then
				continue
			end
			if far / (r * r) < first then
				first, first2 = far / (r * r), one
			end
			if one[5] > low then
				calm = max(calm, r * 1.12 - sqrt(far))
			end
			if one[5] > high then
				local s = r * 0.14
				local hx, hy, hz = ex - one[6] * s, ey - one[7] * s, ez - one[8] * s
				top = max(top, r * 0.92 - sqrt(hx * hx + hy * hy + hz * hz))
			elseif one[9] % 2 == 0 then
				local d = sqrt(far)
				local down = -(ex * one[6] + ey * one[7] + ez * one[8]) / max(d, 1e-3)
				tick = max(tick, 0.045 * r * 3 * (down - 0.45) - abs(d - r * 0.66))
			end
		end
		-- A crescent: inside a circle pushed towards the light, outside of one pushed less.
		if first2 and first2[5] <= high then
			local one = first2
			local r = one[4]
			local ex, ey, ez = a - one[1], b - one[2], c - one[3]
			local s, q = r * 0.2, r * -0.12
			local gx, gy, gz = ex - one[6] * s, ey - one[7] * s, ez - one[8] * s
			local hx, hy, hz = ex - one[6] * q, ey - one[7] * q, ez - one[8] * q
			arc = math.min(
				r * 0.66 - sqrt(gx * gx + gy * gy + gz * gz),
				sqrt(hx * hx + hy * hy + hz * hz) - r * 0.68
			)
		end
	end
	local function base(x: number, y: number, z: number): any
		return if type(colour) == "function" then colour(x - ox, y - oy, z - oz) else colour
	end
	if o.cloud then
		local level, balls, round, slope = o.cloud, o.balls, o.round, o.slope or 0.3
		local mx, my, mz = 0, 0, 0
		if o.middle then
			mx, my, mz = o.middle.X, o.middle.Y, o.middle.Z
		end
		local function high(x: number, y: number, z: number): number
			local a, b, c = x - ox, y - oy, z - oz
			local best, up = 9, 0
			for _, one in balls do
				local ex, ey, ez = a - one[1], b - one[2], c - one[3]
				local d = sqrt(ex * ex + ey * ey + ez * ez)
				if d - one[4] < best then
					best = d - one[4]
					local lx, ly, lz = 0.24, 0.92, -0.2
					if round then
						local px, py, pz = one[1] - mx, one[2] - my, one[3] - mz
						local s = round / max(sqrt(px * px + py * py + pz * pz), 1e-3)
						lx, ly, lz = lx * 0.8 + px * s, ly * 0.8 + py * s, lz * 0.8 + pz * s
					end
					up = (ex * lx + ey * ly + ez * lz) / max(d, 1e-3)
				end
			end
			return (up * 0.72 + (b - level) * slope) * 0.8
		end
		shape:Paint(function(x, y, z)
			local value = high(x, y, z)
			return if not w.far then deep elseif value > 0.06 then lit elseif value > -0.1 then colour else deep
		end)
		if not w.far then
			shape.rules = {
				{
					field = function(x, y, z)
						return high(x, y, z) + 0.1
					end,
					inside = colour,
				},
				{
					field = function(x, y, z)
						return high(x, y, z) - 0.06
					end,
					inside = lit,
				},
			}
		end
		return
	end
	if w.far then
		shape:Paint(function(x, y, z)
			find(x, y, z)
			return if top > 0 then lit elseif calm > 0 then base(x, y, z) else deep
		end)
		return
	end
	shape:Paint(function()
		return deep
	end)
	local function add(field: any, inside: any)
		shape.rules = shape.rules or {}
		table.insert(shape.rules, { field = field, inside = inside })
	end
	add(
		function(x, y, z)
			find(x, y, z)
			return calm
		end,
		if type(colour) == "function"
			then function(x, y, z)
				return base(x, y, z)
			end
			else colour
	)
	if o.ticks ~= false then
		add(function(x, y, z)
			find(x, y, z)
			return if calm > 0 then tick else -0.1
		end, o.tick or deep)
	end
	if o.arc ~= false then
		local thin = o.arc or mix(if type(colour) == "function" then hair.base else colour, lit, 0.42)
		add(function(x, y, z)
			find(x, y, z)
			return arc
		end, thin)
	end
	add(function(x, y, z)
		find(x, y, z)
		return top
	end, lit)
end

-- A spiral on every bump: it begins at its lower edge and winds up into its middle; and a line around each.
local TURNS, WIDE = math.pi * 2 * 1.3, 1.02
local function swirl(shape: any, o: any, origin: Vector3, middle: Vector3)
	local list = {}
	for i, one in o.balls do
		local centre = Vector3.new(one[1], one[2], one[3])
		local pole = (centre - middle).Unit
		local side = pole:Cross(if abs(pole.Y) > 0.9 then Vector3.zAxis else Vector3.yAxis).Unit
		list[i] = {
			centre = centre + origin,
			r = one[4],
			pole = pole,
			side = side,
			up = side:Cross(pole),
			hand = if i % 2 == 0 then 1 else -1,
			from = -1.7 + 1.5 * sin(i * 2.4),
			turns = if i % 3 == 1 then TURNS else TURNS * (0.42 + 0.1 * sin(i * 1.7)),
			ends = if i % 3 == 1 then 0 else 0.34, -- a hook stops before the middle
		}
	end
	shape.rules = shape.rules or {}
	table.insert(shape.rules, {
		field = function(x, y, z)
			local best, next_, mine = 9, 9, nil
			for _, one in list do
				local centre = one.centre
				local a, b, c = x - centre.X, y - centre.Y, z - centre.Z
				local d = sqrt(a * a + b * b + c * c) - one.r
				if d < best then
					best, next_, mine = d, best, one
				elseif d < next_ then
					next_ = d
				end
			end
			if not mine then
				return -1
			end
			local n = (Vector3.new(x, y, z) - mine.centre).Unit
			local out = math.acos(math.clamp(n:Dot(mine.pole), -1, 1))
			local around = math.atan2(n:Dot(mine.up), n:Dot(mine.side) * mine.hand) - mine.from
			around %= math.pi * 2
			-- A line in the valley, below each bump and none above it or beside it: a line all around makes a stone of it.
			local value = 0.036 * math.clamp((-0.12 - n:Dot(mine.up)) * 2.4, 0, 1)
				- 0.006
				- (next_ - best) * 0.55
			for k = 0, 1 do
				local t = (around + k * math.pi * 2) / mine.turns
				if t <= 1 then
					-- Thin where it begins, full in its bend, thin in the middle.
					local wide = 0.026 * math.min(t * 5, 1) * (1 - 0.45 * t)
					value = max(
						value,
						wide - abs(out - WIDE * (mine.ends + (1 - mine.ends) * (1 - t) ^ 0.85)) * mine.r
					)
				end
			end
			return value
		end,
		inside = o.swirl,
	})
end

-- One dome a ball, its pole outwards; triangles that lie inside another ball or the core are left out.
local function domes(
	w: any,
	o: any,
	origin: Vector3,
	middle: Vector3,
	inside: ((number, number, number) -> number)?
): any
	local shape = w.Shape.new()
	local balls = o.balls
	local sides = if w.far then 5 else o.domes or 9
	local many = if w.far then 2 else o.fine or 3
	local ox, oy, oz = origin.X, origin.Y, origin.Z
	for index, one in balls do
		local centre = Vector3.new(one[1], one[2], one[3])
		local r = one[4]
		local pole = centre - middle
		if pole.Magnitude < r * 0.3 then
			continue
		end
		pole = pole.Unit
		local side = pole:Cross(if abs(pole.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis).Unit
		local up = side:Cross(pole)
		local function hidden(p: Vector3): boolean
			if inside and inside(p.X, p.Y, p.Z) < -0.04 then
				return true
			end
			for i, other in balls do
				if i ~= index then
					local x, y, z = p.X - other[1], p.Y - other[2], p.Z - other[3]
					local reach = other[4] - 0.045
					if x * x + y * y + z * z < reach * reach then
						return true
					end
				end
			end
			return false
		end
		local places, covered, ids = {}, {}, {}
		local function add(p: Vector3): number
			local i = #places + 1
			places[i], covered[i] = p, hidden(p)
			return i
		end
		local rings = { { add(centre + pole * r) } }
		for k = 1, many do
			local e = math.rad(k * (if w.far then 46 else 99 / many))
			local ring = {}
			for q = 0, sides - 1 do
				local a = math.pi * 2 * (q + (k % 2) * 0.5) / sides
				ring[q + 1] = add(centre + (pole * cos(e) + (side * cos(a) + up * sin(a)) * sin(e)) * r)
			end
			rings[k + 1] = ring
		end
		local owner = shape:Part("ball")
		local function id(i: number): number
			local known = ids[i]
			if not known then
				local p = places[i]
				known = shape:Vertex(p.X + ox, p.Y + oy, p.Z + oz)
				ids[i] = known
			end
			return known
		end
		local function face(a: number, b: number, c: number)
			if covered[a] and covered[b] and covered[c] then
				return
			end
			local pa, pb, pc = places[a], places[b], places[c]
			if (pb - pa):Cross(pc - pa):Dot((pa + pb + pc) / 3 - centre) < 0 then
				b, c = c, b
			end
			shape:Triangle(id(a), id(b), id(c), 0, -1, owner)
		end
		for q = 1, sides do
			local n = q % sides + 1
			local m = (q - 2) % sides + 1
			face(rings[1][1], rings[2][q], rings[2][n])
			for k = 2, many do
				local a, b = rings[k], rings[k + 1]
				if k % 2 == 0 then
					-- a is half a step ahead of b.
					face(a[q], b[q], b[n])
					face(a[m], b[q], a[q])
				else
					face(b[q], a[q], a[n])
					face(b[m], b[q], a[q])
				end
			end
		end
	end
	shape:Touch()
	return shape
end

function Puff.egg(middle: Vector3, a: number, b: number, c: number): (number, number, number) -> number
	local least = math.min(a, b, c)
	return function(x, y, z)
		local u, v, t = (x - middle.X) / a, (y - middle.Y) / b, (z - middle.Z) / c
		return (sqrt(u * u + v * v + t * t) - 1) * least
	end
end

local function put(w: any, hair: any, shape: any, o: any)
	w:Put(shape, {
		name = o.name or "puff",
		finish = o.finish or hair.finish,
		bind = o.chain or o.bind or "neck",
		home = "neck",
		line = o.ink,
		thin = false,
		tones = false,
		far = true,
	})
end

function Puff.head(w: any, hair: any, o: any): any
	local form = o.form or Puff.field(o.balls, o.smooth)
	local shape = Shell.make(w, {
		form = form,
		line = o.line,
		step = o.step or 7,
		back = o.back or 9,
		rows = o.rows or 11,
		edge = o.edge or 0.08,
		thin = o.thin or 0.4,
		soft = o.soft or 0.3,
		from = o.from,
		to = o.to,
		top = o.top,
		fade = o.fade,
	})
	paint(w, hair, shape, o, w.M.head)
	put(w, hair, shape, o)
	if o.form then
		local over = domes(w, o, w.M.head, o.middle or Vector3.zero, form)
		paint(w, hair, over, o, w.M.head)
		if o.swirl and not w.far then
			swirl(over, o, w.M.head, o.middle or Vector3.zero)
		end
		put(w, hair, over, o)
	end
	return form
end

function Puff.free(w: any, hair: any, o: any)
	local origin = w.M.head + (o.at or Vector3.zero)
	local middle = o.middle or Vector3.zero
	o = table.clone(o)
	o.middle = middle
	local core = o.core
	local shape = domes(w, o, origin, middle, if core then Puff.egg(middle, core, core, core) else nil)
	if core then
		-- What is seen between the domes.
		local ball = w.Loft.make(
			(function()
				local rows, many = {}, if w.far then 4 else 6
				for i = 0, many do
					local a = math.pi * i / many
					rows[i + 1] = { -core * cos(a), max(core * sin(a), 0.004), max(core * sin(a), 0.004) }
				end
				return rows
			end)(),
			{ sides = if w.far then 6 else 10, colour = 0, crisp = 80, bottom = false, top = false }
		)
		shape:Place(ball, 1, w.Shape.components(CFrame.new(origin + middle)))
	end
	paint(w, hair, shape, o, origin)
	put(w, hair, shape, o)
end

return Puff
