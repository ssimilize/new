--!native
--!optimize 2
--[[
	Flesh: one soft skin over many lumps, with real hollows in it: what a face is made of that a puff of balls cannot do (sockets, nostrils,
	a lip that ends somewhere). Pure numbers, used by the recipes of the Kit only.

		Flesh.field(lumps, hollows) -> fn(x, y, z) -> studs        below 0 inside. lump = { x, y, z, rx, ry, rz, melt, pitch?, roll? }: an egg; melt = how
		                                                          far it flows into the others, in studs; hollow = the same, taken away
		Flesh.skin(Shape, field, { at, detail, colour, wide?, fine = { { cell, where(x, y, z) } } }) -> shape
		                                                          seen from `at` inside, every point of the skin must be in plain sight
		Flesh.part(Shape, shape, field) -> outside, inside         cuts it in two along field = 0; both stay open there
		Flesh.close(Shape, shape, rings)                           closes the open edge: rings = { { fn(x, y, z, nx, ny, nz) -> x, y, z, colour } },
		                                                          the last one a point { x, y, z, colour }
]]

type Any = any
type Field = (number, number, number) -> number

local Flesh = {}

local sqrt, abs, max, min = math.sqrt, math.abs, math.max, math.min
local MARK = 0x010204 -- nobody paints with it

local function melt(a: number, b: number, k: number): number
	local h = max(k - abs(a - b), 0) / k
	return min(a, b) - h * h * k / 4
end
Flesh.melt = melt

local function egg(o: { number }, x: number, y: number, z: number): number
	x, y, z = x - o[1], y - o[2], z - o[3]
	if o[8] then
		local c, s = math.cos(o[8]), math.sin(o[8])
		y, z = y * c - z * s, y * s + z * c
	end
	if o[9] then
		local c, s = math.cos(o[9]), math.sin(o[9])
		x, y = x * c + y * s, y * c - x * s
	end
	local a, b, c = x / o[4], y / o[5], z / o[6]
	local near = sqrt(a * a + b * b + c * c)
	if near < 1e-4 then
		return -min(o[4], o[5], o[6])
	end
	a, b, c = a / o[4], b / o[5], c / o[6]
	return near * (near - 1) / sqrt(a * a + b * b + c * c)
end
Flesh.egg = egg

function Flesh.field(lumps: { { number } }, hollows: { { number } }?): Field
	return function(x, y, z)
		local d = egg(lumps[1], x, y, z)
		for i = 2, #lumps do
			d = melt(d, egg(lumps[i], x, y, z), lumps[i][7])
		end
		for _, one in hollows or {} do
			d = -melt(-d, egg(one, x, y, z), one[7])
		end
		return d
	end
end

-- Every vertex goes out from `at` in its own direction until it stands on the skin.
local function lay(self: Any, field: Field, at: { number }, from: number)
	local ax, ay, az = at[1], at[2], at[3]
	local x, y, z = self.x, self.y, self.z
	for n = from, #x do
		local dx, dy, dz = x[n] - ax, y[n] - ay, z[n] - az
		local long = sqrt(dx * dx + dy * dy + dz * dz)
		dx, dy, dz = dx / long, dy / long, dz / long
		local r, before = 2, 0
		for _ = 1, 40 do
			local d = field(ax + dx * r, ay + dy * r, az + dz * r)
			if d > -0.02 then
				if d > 0.02 then -- past it: between the last two places
					local low, high = before, r
					for _ = 1, 7 do
						local middle = (low + high) / 2
						if field(ax + dx * middle, ay + dy * middle, az + dz * middle) > 0 then
							high = middle
						else
							low = middle
						end
					end
					r = (low + high) / 2
				end
				break
			end
			before = r
			r += max(-d * 0.85, 0.12)
		end
		x[n], y[n], z[n] = ax + dx * r, ay + dy * r, az + dz * r
	end
	self:Touch()
end

function Flesh.skin(Shape: Any, field: Field, o: Any): Any
	local at = o.at
	local self = Shape.ball(o.wide or 20, o.detail or 7):Paint(o.colour or 0xFFFFFF):Move(at[1], at[2], at[3])
	lay(self, field, at, 1)
	for _, one in o.fine or {} do
		for _ = 1, 2 do -- cut, laid on the skin, looked at again
			local count = #self.x
			self:Fine(one[1], one[2])
			if #self.x == count then
				break
			end
			lay(self, field, at, count + 1)
		end
	end
	return self:Soft(80)
end

-- Only what `of` says about each triangle, with only its own vertices.
local function only(Shape: Any, shape: Any, of: (number) -> boolean): Any
	local out = Shape.new()
	local owner, known = out:Part("ball"), {}
	local x, y, z, f = shape.x, shape.y, shape.z, shape.f
	for t = 1, #f // 3 do
		if of(t) then
			local ids = {}
			for e = 1, 3 do
				local n = f[t * 3 - 3 + e]
				known[n] = known[n] or out:Vertex(x[n], y[n], z[n])
				ids[e] = known[n]
			end
			out:Triangle(ids[1], ids[2], ids[3], shape.c[t * 3], shape.k[t], owner)
		end
	end
	return out
end

Flesh.only = only

-- The open edge, once around: vertex after vertex.
local function rim(shape: Any): { number }
	local f = shape.f
	local BIG = 1048576
	local there = {}
	for i = 1, #f, 3 do
		for e = 0, 2 do
			there[f[i + e] * BIG + f[i + (e + 1) % 3]] = true
		end
	end
	local after, first = {}, nil
	for i = 1, #f, 3 do
		for e = 0, 2 do
			local a, b = f[i + e], f[i + (e + 1) % 3]
			if not there[b * BIG + a] then
				after[a] = b
				first = first or a
			end
		end
	end
	local loop, at = {}, first
	while at and #loop < 4000 do
		table.insert(loop, at)
		at = after[at]
		if at == first then
			break
		end
	end
	return loop
end

-- Each place goes a little towards the middle of its neighbours, some times.
local function calm(places: { { number } }, times: number)
	local count = #places
	for _ = 1, times do
		local was = {}
		for i, p in places do
			was[i] = table.clone(p)
		end
		for i, p in places do
			local a, b = was[(i - 2) % count + 1], was[i % count + 1]
			for k = 1, #p do
				p[k] = (a[k] + 2 * p[k] + b[k]) / 4
			end
		end
	end
end

function Flesh.part(Shape: Any, shape: Any, field: Field, times: number?): (Any, Any)
	local colour = shape.c[1]
	shape:Split(field, MARK)
	local c = shape.c
	local halves = {}
	for index = 1, 2 do
		local half = only(Shape, shape, function(t)
			return (c[t * 3] == MARK) == (index == 2)
		end)
		-- A lip has no corners. Both sides have the same edge, so they still fit.
		local loop, places = rim(half), {}
		for i, n in loop do
			places[i] = { half.x[n], half.y[n], half.z[n] }
		end
		calm(places, times or 0)
		for i, n in loop do
			half.x[n], half.y[n], half.z[n] = places[i][1], places[i][2], places[i][3]
		end
		halves[index] = half:Touch():Paint(colour)
	end
	return halves[1], halves[2]
end

function Flesh.close(Shape: Any, shape: Any, rings: { Any }): Any
	local loop = rim(shape)
	local nx, ny, nz = shape:Smooth()
	local x, y, z = shape.x, shape.y, shape.z
	local places = {}
	for i, n in loop do
		places[i] = { x[n], y[n], z[n], nx[n], ny[n], nz[n] }
	end
	local round = {} -- what the rings follow
	for i, p in places do
		round[i] = table.clone(p)
	end
	calm(round, 8)
	-- Vertices of its own, or the edge of the lip would be shaded like the cheek.
	local cap = Shape.new()
	local owner, count = 0, #loop
	local before = {}
	for i, p in places do
		before[i] = cap:Vertex(p[1], p[2], p[3])
	end
	local crease = math.cos(math.rad(100))
	for _, ring in rings do
		if type(ring[1]) == "function" then
			local now = {}
			for i, p in round do
				now[i] = cap:Vertex(ring[1](p[1], p[2], p[3], p[4], p[5], p[6]))
			end
			for i = 1, count do
				local j = i % count + 1
				cap:Quad(before[j], before[i], now[i], now[j], ring[2], crease, owner)
			end
			before = now
		else
			local middle = cap:Vertex(ring[1], ring[2], ring[3])
			for i = 1, count do
				local from = #cap.c
				cap:Triangle(before[i % count + 1], before[i], middle, ring[4], crease, owner)
				if ring[5] then -- darker towards the throat
					cap.c[from + 1], cap.c[from + 2] = ring[5], ring[5]
				end
			end
		end
	end
	return cap
end

return Flesh
