--!native
--!optimize 2
--[[
	Clay: things kneaded by hand. No surface is even, no edge straight. What tells it: real dents with the lines of a thumb in them,
	rolls laid along the edges, streaks of the colour that was on the hands before, no wet light anywhere.

		local clay = Clay.new(w, { prints = { { at = Vector3, out = Vector3 (away from the form), up = Vector3?, size = 0.2, deep = 0.05 } },
		                           lumps = 0.02, seed = 1 })
		clay:Form(field) -> Field          the form as it is after somebody had it in his hands
		clay:Paint(shape, colour, { streak = colour?, streaks = { { x, y, z, long, wide, lean } }?, pair? })
		                                   the lines in every print, its shaded upper edge, the streaks. Colours as they lie there
		Clay.roll(w, places, r, { closed, colour, sides, uneven = 0.14, ends = 0.55, seed }) -> Shape     a sausage; r a number or fn(t)
		Clay.snail(middle, out, up, { r, turns, from, thick }) -> places         a roll curled up flat, outer end first
		Clay.rings(from, to, many, { wide, front, back, x, z, swell = 0.03, at = fn(t) -> more wide }) -> rows      for w.Loft.make: rolls stacked
		                                   on each other; pieces come in threes, so colour = Clay.turns(many, { colours })
		Clay.tone(colour) -> colour        the shade: warmer and deeper, never grey. For tones.tint
		Clay.twos(s) -> seconds            the clock of a film made by hand: eight pictures a second
		Clay.nudge(s, i, much) -> CFrame   how a part lies a little otherwise in every picture
]]
type Any = any
local V = Vector3.new
local sqrt, abs, min, sin, cos, floor, noise =
	math.sqrt, math.abs, math.min, math.sin, math.cos, math.floor, math.noise

local Clay = {}
Clay.__index = Clay

function Clay.new(w: Any, o: Any?): Any
	local want = o or {}
	local self = setmetatable({ w = w, seed = want.seed or 1, lumps = want.lumps or 0.02, list = {} }, Clay)
	for i, one in want.prints or {} do
		local out = one.out.Unit
		local up = one.up or V(0, 1, 0)
		up -= out * up:Dot(out)
		up = if up.Magnitude > 0.05 then up.Unit else V(1, 0, 0)
		local size = one.size or 0.2
		self.list[i] =
			{ at = one.at, out = out, up = up, side = up:Cross(out), size = size, deep = one.deep or 0.05 }
	end
	return self
end

-- Where a place lies in a print: across, along, how far from its middle (1 = the rim), before or behind the surface.
local function within(one: Any, x: number, y: number, z: number): (number, number, number, number)
	local dx, dy, dz = x - one.at.X, y - one.at.Y, z - one.at.Z
	local a, b, c = one.side, one.up, one.out
	local u = (dx * a.X + dy * a.Y + dz * a.Z) / (one.size * 0.76)
	local v = (dx * b.X + dy * b.Y + dz * b.Z) / one.size
	return u, v, sqrt(u * u + v * v), dx * c.X + dy * c.Y + dz * c.Z
end

function Clay:Form(field: any): any
	local list, lumps, seed = self.list, self.lumps, self.seed * 7.3
	if self.w.far then
		lumps *= 0.6
	end
	return function(x: number, y: number, z: number): number
		local far = field(x, y, z)
		if far > 0.35 or far < -0.35 then
			return far
		end
		far += lumps * (2.3 * noise(x * 2.1 + seed, y * 2.1, z * 2.1) + noise(x * 5 + seed, y * 5, z * 5))
		for _, one in list do
			local _, _, e, d = within(one, x, y, z)
			if e < 1.55 and abs(d) < one.size * 1.3 then
				if e < 1 then
					local k = 1 - e * e
					far += 1.25 * one.deep * k * (2 - k)
				else
					-- What was pressed away stands up around it.
					local k = (e - 1) / 0.55
					far -= one.deep * 0.6 * sin(k * math.pi) * (1 - k * 0.4)
				end
			end
		end
		return far
	end
end

function Clay.tone(colour: number): number
	-- Towards a warm brown-red, by a quarter; pale colours by less.
	local r, g, b = colour // 65536, colour // 256 % 256, colour % 256
	local light = (r * 0.3 + g * 0.6 + b * 0.1) / 255
	local k = 0.3 - 0.1 * light
	r, g, b = r + (118 - r) * k, g + (44 - g) * k, b + (62 - b) * k
	return floor(r + 0.5) * 65536 + floor(g + 0.5) * 256 + floor(b + 0.5)
end

function Clay:Paint(shape: Any, colour: number, o: Any?)
	local w, more = self.w, o or {}
	local Cut, mix = w.Cut, w.Colour.mix
	if w.far then
		return
	end
	local streak = more.streak
	if streak then
		for _, one in more.streaks or {} do
			local lean = math.rad(one[6] or 20)
			local ca, sa = cos(lean), sin(lean)
			Cut.split(shape, function(x, y, z)
				if (z - one[3]) * (if one[3] < 0 then -1 else 1) < -0.22 then
					return -0.1
				end
				local dx, dy = x - one[1], y - one[2]
				local u, v = dx * ca + dy * sa, dy * ca - dx * sa
				local t = u / one[4]
				if abs(t) > 1 then
					return -0.05
				end
				-- Drawn out thin at both ends, torn at its edge.
				v += 0.025 * sin(u * 9)
				return one[5] * (1 - t * t) * (0.7 + 0.5 * noise(u * 9, v * 6, 2.5)) - abs(v)
			end, mix(colour, streak, 0.62))
		end
	end
	-- (A dent is told by its shade and its rim. The lines of the thumb are faint: drawn dark they were a printed target.)
	local dark, line, lit =
		mix(Clay.tone(colour), w.ink, 0.1), mix(colour, Clay.tone(colour), 0.8), mix(colour, 0xFFFFFF, 0.42)
	for _, one in self.list do
		local size = one.size
		-- Its upper wall lies in the shade, on the lower one and on the rim below it lies the light.
		Cut.split(shape, function(x, y, z)
			local _, v, e, d = within(one, x, y, z)
			return if abs(d) > size * 1.3 then -0.1 else min(1.02 - e, v + 0.62 * e - 0.1) * size
		end, dark)
		Cut.split(shape, function(x, y, z)
			local u, v, e, d = within(one, x, y, z)
			if abs(d) > size * 1.3 or v > -0.2 then
				return -0.1
			end
			return (0.14 * (1 - abs(u) * 0.8) - abs(e - 1.14)) * size
		end, lit)
		-- The lines of the thumb: bows around a core that lies a little low, more upright below.
		Cut.split(shape, function(x, y, z)
			local u, v, e, d = within(one, x, y, z)
			if e > 0.8 or abs(d) > size * 1.3 then
				return -0.1
			end
			local core = v + 0.22
			local r = sqrt(
				u * u * (if core < 0 then 0.55 else 1.15) + core * core * (if core < 0 then 0.3 else 0.8)
			)
			local t = r * 3.7 + 0.12 * sin(u * 5 + 1)
			local off = abs(t % 1 - 0.5) / 3.7 * size
			return min(0.0135 * (1 - e) - off, (0.78 - e) * size)
		end, line)
	end
end

function Clay.roll(w: Any, places: { Vector3 }, r: any, o: Any?): Any
	local m = o or {}
	local far = w.far
	local closed, seed = m.closed == true, (m.seed or 1) * 3.7
	local uneven, ends = if far then 0 else m.uneven or 0.14, m.ends or 0.55
	local blunt = if m.soft then -0.5 else 0.6 -- (soft: an end like the tip of a finger)
	local n = #places
	local function radius(i: number): number
		local t = if closed then (i - 1) / n else (i - 1) / (n - 1)
		local own = if type(r) == "function" then r(t) else r
		own *= 1 + uneven * 2 * noise(i * 0.83 + seed, seed, 0.3)
		return if closed or (i > 1 and i < n) then own else own * ends
	end
	local function tube(sides: number, line: number?): Any
		local shape = w.Shape.new()
		local owner = shape:Part("rod")
		if line then
			shape.u, shape.v, shape.w = {}, {}, {}
		end
		local function put(p: Vector3, out: Vector3): number
			local v = shape:Vertex(p.X, p.Y, p.Z)
			if line then
				shape.u[v], shape.v[v], shape.w[v] = out.X, out.Y, out.Z
			end
			return v
		end
		local rings = {}
		local side: Vector3? = nil
		for i, p in places do
			local a = places[if i > 1 then i - 1 elseif closed then n else 1]
			local b = places[if i < n then i + 1 elseif closed then 1 else n]
			local way = (b - a).Unit
			local across = if side then side - way * side:Dot(way) else way:Cross(V(0, 1, 0))
			across = if across.Magnitude > 0.05 then across.Unit else way:Cross(V(1, 0, 0)).Unit
			side = across
			local up = across:Cross(way)
			local own = radius(i) + (line or 0)
			-- (An end is blunt: the last ring lies a little farther out than the path.)
			if not closed and (i == 1 or i == n) then
				p += way * (if i == 1 then -1 else 1) * ((line or 0) + own * 0.35)
			end
			rings[i] = {}
			for k = 1, sides do
				local e = 2 * math.pi * k / sides
				local out = across * cos(e) + up * sin(e)
				rings[i][k] = put(p + out * own, out)
			end
			if not closed and (i == 1 or i == n) then
				local out = way * (if i == 1 then -1 else 1)
				rings[i].cap = put(p + out * own * 0.3, out)
			end
		end
		for i = 1, if closed then n else n - 1 do
			local one, two = rings[i], rings[i % n + 1]
			local colour = m.colour
			local tone = if line
				then 0
				elseif type(colour) == "function" then colour((i - 0.5) / n)
				else colour
			for k = 1, sides do
				local l = k % sides + 1
				shape:Quad(one[k], two[k], two[l], one[l], tone, -0.5, owner)
			end
			if i == 1 and one.cap then
				for k = 1, sides do
					shape:Triangle(one.cap, one[k], one[k % sides + 1], tone, blunt, owner)
				end
			end
			if i == n - 1 and two.cap then
				for k = 1, sides do
					shape:Triangle(two.cap, two[k % sides + 1], two[k], tone, blunt, owner)
				end
			end
		end
		if line then
			shape._settled = shape.f
		end
		return shape
	end
	local shape = tube(if far then 3 else m.sides or 6)
	shape._hull = function(line: number): Any
		return tube(if far then 3 else m.ink or 4, line)
	end
	return shape
end

function Clay.snail(middle: Vector3, out: Vector3, up: Vector3, o: Any): { Vector3 }
	local side = up:Cross(out).Unit
	local places = {}
	local turns, r, thick = o.turns or 1.4, o.r or 0.16, o.thick or 0.05
	local many = math.ceil(turns * (o.steps or 8))
	for i = 0, many do
		local t = i / many
		local a = math.rad((o.from or 0) + 360 * turns * t * (o.hand or 1))
		local own = r * (1 - t) + thick * 0.35 * t
		places[i + 1] = middle + side * (cos(a) * own) + up * (sin(a) * own) + out * (thick * 0.5 * t)
	end
	return places
end

function Clay.rings(from: number, to: number, many: number, o: Any): { { any } }
	local rows = {}
	local swell = o.swell or 0.03
	local high = (to - from) / many
	local function row(t: number, out: number): { any }
		local more = if o.at then o.at(t) else 0
		local wide = o.wide + more
		return {
			from + (to - from) * t,
			wide + out,
			(o.front or o.wide) + more + out,
			(o.back or o.front or o.wide) + more + out,
			o.x,
			o.z,
		}
	end
	for i = 0, many - 1 do
		local own = swell * (1 + 0.3 * sin(i * 2.6 + 1))
		if i == 0 then
			table.insert(rows, row(0, 0))
		end
		table.insert(rows, row((i + 0.24) / many, own + abs(high) * 0.1))
		table.insert(rows, row((i + 0.76) / many, own + abs(high) * 0.1))
		table.insert(rows, row((i + 1) / many, 0))
	end
	return rows
end

function Clay.turns(many: number, colours: { number }): { number }
	local list = {}
	for i = 0, many - 1 do
		for _ = 1, 3 do
			table.insert(list, colours[i % #colours + 1])
		end
	end
	return list
end

function Clay.twos(s: any): number
	return floor(s.time * 8) / 8
end

function Clay.nudge(s: any, i: number, much: number): CFrame
	local t = floor(s.time * 8)
	local a, b, c =
		noise(t * 0.73, i * 3.1, 0.5), noise(t * 0.73, i * 3.1, 7.5), noise(t * 0.73, i * 3.1, 13.5)
	return CFrame.new(a * 0.02 * much, b * 0.02 * much, 0) * CFrame.Angles(0, 0, c * 0.05 * much)
end

return Clay
