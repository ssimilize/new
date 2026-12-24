--!native
--!optimize 2
--[[
	Scarf: one long scarf, ten stuffs. It lies twice round her neck, below her chin, and its two ends stream behind her left shoulder:
	at rest as if a light wind blew, at full gallop straight back. What it is made of is the business of each piece: a scarf of the great
	weathers she has wrung out of a cloud (content/Coats; design/wild/CLOUDS.md) is that weather, not a print of it.

		local s = Scarf.new(w, { stiff = 0.16, wind = 1.2, heavy = 0.5 })
		s:Roll{ cloth = 0x | { 0x, 0x } (each turn its own), deep = shade, paint = { { fn(a, v, x, y, z) -> studs, colour } }, wave = fn(degrees, row), finish, folds = false, rows }
		                 the two turns. a: degrees around her (0 = front, 90 = her right), v: degrees around the roll (0 = outside, 90 = above)
		s:Tail(n, { cloth = 0x | fn(u, v), deep, wide = 0.4 | fn(u), at = fn(u, v) -> along, across, cells = { us, vs }, few = 5 (pieces from afar), thick, finish, line,
		                 paint = { { fn(e, d, u, x, y, z) -> studs, colour, from afar too? } }, folds = false, long = 1 })
		                 n = 1 the long one, 2 the short one. e: studs still to go to its end, d: studs across (above 0 = its upper edge
		                 while it flies), u: share of the way; at = how far a place of the sheet is moved (zigzag, waves)
		s:Put(shape, name, n, u, options?)      something stiff that rides on tail n at share u: shape stands around the origin, +Y is the
		                 upper edge of the cloth, +X back to her neck, and it is seen along Z
		s:Motes(places, move = fn(i, state) -> CFrame) -> bones      small things that float around her, each on its own bone
		s:Pin(id, turn = degrees around her)      the sign of a weather (Build/Weather) on the roll, as large as a fist
		s.mid(n, u), s.frame(n, u), s.long[n]
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Lay = require(script.Parent.Lay)
local Leaf = require(Systems.HeroWings.Build.Leaf)
local Near = require(Systems.HeroWings.Build.Near)
local Weather = require(script.Parent.Weather)
local Small = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)

local V = Vector3.new
local rad, deg, sin, cos, atan2, abs, max, min, clamp =
	math.rad, math.deg, math.sin, math.cos, math.atan2, math.abs, math.max, math.min, math.clamp

local INK = 0.034
-- Both come out of the back of the roll, at her left. (Behind her arms, above the hip, beside most wings.)
local PATHS = {
	{
		V(-0.26, 3.0, 0.5),
		V(-0.6, 2.95, 0.86),
		V(-1.08, 2.7, 1.12),
		V(-1.6, 2.68, 1.2),
		V(-2.12, 2.42, 1.16),
		V(-2.64, 2.42, 1.04),
	},
	{
		V(-0.18, 2.96, 0.54),
		V(-0.42, 2.66, 0.86),
		V(-0.78, 2.3, 1.08),
		V(-1.22, 2.12, 1.18),
		V(-1.68, 1.86, 1.16),
	},
}
-- The middle of each turn: height, how far out at the side, in front, behind, half as thick across and up; how it lies.
local TURNS = {
	{ y = 3.0, x = 0.49, front = 0.47, back = 0.44, a = 0.17, b = 0.165, tilt = -0.055, roll = 0.03 },
	{ y = 2.9, x = 0.56, front = 0.55, back = 0.46, a = 0.15, b = 0.15, tilt = -0.1, roll = -0.06 },
}

type Any = any

local Scarf = {}
Scarf.__index = Scarf

function Scarf.new(w: Any, o: Any?): Any
	local own = o or {}
	local self =
		setmetatable({ w = w, mids = {}, long = {}, chains = {}, binds = {}, lines = {} }, Scarf) :: Any
	for n, path in PATHS do
		self.mids[n] = Leaf.edge(path, 6)
		local line = w.Lock.soft(path, 6)
		local long = 0
		for i = 2, #line do
			long += (line[i] - line[i - 1]).Magnitude
		end
		self.long[n], self.lines[n] = long, line
		self.chains[n] = w:Chain({
			name = "scarf",
			kind = "cloth",
			above = "waist",
			points = w.Lock.along(line, if n == 1 then 6 else 5),
			stiff = own.stiff or 0.16,
			damp = own.damp or 0.4,
			heavy = own.heavy or 0.45,
			wind = (own.wind or 1.25) + 0.2 * (n - 1),
		})
		self.binds[n] = w.Bind.chain(self.chains[n], 0.08)
	end
	function self.mid(n: number, u: number): Vector3
		return self.mids[n](clamp(u, 0, 1))
	end
	-- Across the cloth (its upper edge), and the way it goes.
	function self.across(n: number, u: number): (Vector3, Vector3)
		local way = (self.mid(n, min(u + 0.03, 1)) - self.mid(n, max(u - 0.03, 0))).Unit
		local up = way:Cross(V(0.05, 0.16 + 0.12 * u, 1).Unit).Unit
		return if up.Y < 0 then -up else up, way
	end
	function self.frame(n: number, u: number): CFrame
		local up, way = self.across(n, u)
		return CFrame.fromMatrix(self.mid(n, u), -way, up, (-way):Cross(up))
	end
	return self
end

function Scarf:Roll(o: Any)
	local w = self.w
	local far = w.far
	for index, t in TURNS do
		if far and index == 2 then
			break
		end
		local rows, colours = {}, {}
		local many = if far then 4 elseif index == 1 then 6 else 5
		for i = 0, many do
			-- From inside round below to the outside, up, and in again.
			local v = rad(-200 + 400 * i / many)
			local out, up = t.a * cos(v), t.b * sin(v)
			rows[i + 1] = { t.y + up, t.x + out, t.front + out, t.back + out }
		end
		local cloth = if type(o.cloth) == "table" then o.cloth[index] else o.cloth
		for i = 1, many do
			colours[i] = cloth
		end
		local function lift(degrees: number): number
			return t.tilt * cos(rad(degrees)) + t.roll * sin(rad(degrees))
		end
		local wave = o.wave
		local roll = w.Loft.make(rows, {
			sides = if far then 10 else o.sides or (if index == 1 then 18 else 16),
			bottom = false,
			top = false,
			crisp = o.crisp or 80,
			colour = if type(cloth) == "function" then cloth else colours,
			lift = lift,
			wave = function(degrees, row)
				-- Cloth that is wound is never quite round.
				local soft = 0.022 * sin(rad(degrees * 3 + index * 70)) + 0.014 * sin(rad(degrees * 5 + 40))
				return 1 + soft + (if wave then wave(degrees, row, index) else 0)
			end,
		})
		local function place(x: number, y: number, z: number): (number, number)
			local a = atan2(x, -z)
			local s, k = sin(a), cos(a)
			local deep = if k > 0 then t.front else t.back
			local middle = 1 / math.sqrt((s / t.x) ^ 2 + (k / deep) ^ 2)
			local r = math.sqrt(x * x + z * z)
			return deg(a), deg(atan2(y - t.y - lift(deg(a)), r - middle))
		end
		if not far or o.near then
			for _, one in o.paint or {} do
				local rule = one[1]
				w.Cut.split(roll, function(x, y, z)
					local a, v = place(x, y, z)
					return rule(a, v, x, y, z, index)
				end, one[2])
			end
			if o.folds ~= false then
				-- Four folds that run round with it and end in points.
				w.Cut.split(roll, function(x, y, z)
					local a, v = place(x, y, z)
					local best = -1
					for i, f in
						{
							{ -62, 58, 6 },
							{ 48, 66, -24 },
							{ 146, 52, 12 },
							{ -148, 44, -18 },
							{ -4, 40, -40 },
						}
					do
						local d = (a - f[1] - index * 37 + 180) % 360 - 180
						local s = abs(d) / f[2]
						if s < 1 then
							local line = f[3] + d * 0.32 * (if i % 2 == 0 then 1 else -1)
							best = max(best, 0.011 * (1 - s * s) - abs(v - line) * 0.0028)
						end
					end
					return best
				end, o.crease or w.ink)
			end
		end
		w:Put(roll, {
			name = "roll",
			bind = "body",
			home = "waist",
			far = true,
			finish = o.finish or "matt",
			line = if o.line == nil then INK else o.line,
			thin = false,
			tones = if o.tones ~= nil
				then o.tones
				else {
					tint = if o.deep
						then function(c)
							return if c == cloth then o.deep else Lay.tone(c)
						end
						else Lay.tone,
					drawn = function(x: number, y: number, z: number): number
						local a, v = place(x, y, z)
						return (-34 + 14 * sin(rad(a * 2)) - v) * 0.004
					end,
				},
		})
	end
	w:Cover(w.Field.column({ { 2.82, 0.5, 0.48, 0.42 }, { 3.1, 0.46, 0.44, 0.4 } }, 0.02))
end

function Scarf:Tail(n: number, o: Any)
	local w = self.w
	local far, size = w.far, self.long[n]
	local cells = o.cells
	if not cells or far then
		local many = if far then o.few or 5 else 9 - n
		local us = {}
		for i = 0, many do
			us[i + 1] = i / many
		end
		cells = { us, if far then 1 else 2 }
	end
	local wide, moved = o.wide or 0.4, o.at
	local strip = Leaf.make({
		at = function(u, v)
			local up, way = self.across(n, u)
			local own = if type(wide) == "function" then wide(u) else wide
			-- At the neck it is gathered.
			local gather = 0.4 + 0.6 * w.Bind.soft(0, 0.2, u)
			local along, across = 0, 0
			if moved then
				along, across = moved(u, v)
			end
			return self.mid(n, u)
				+ up * ((v - 0.5) * own * gather + across)
				+ way * along
				+ V(0, 0, 0.016 * cos(v * 8 + u * 9))
		end,
		cells = cells,
		thick = o.thick or 0.026,
		crisp = 80,
		colour = if type(o.cloth) == "function"
			then function(u, v)
				return o.cloth(u, v)
			end
			else o.cloth,
	})
	local near = Near.line(PATHS[n], 24, Vector3.zAxis)
	local sign = 1
	do
		-- (Which side Near calls the upper one.)
		local up = self.across(n, 0.5)
		local p = self.mid(n, 0.5) + up * 0.1
		local _, _, d = near(p.X, p.Y, p.Z)
		sign = if d < 0 then -1 else 1
	end
	for _, one in o.paint or {} do
		if far and not one[3] then
			continue
		end
		local rule = one[1]
		w.Cut.split(strip, function(x, y, z)
			local _, t, d = near(x, y, z)
			return rule((1 - t) * size, d * sign, t, x, y, z)
		end, one[2])
	end
	if o.folds ~= false and not far then
		w.Cut.split(strip, function(x, y, z)
			local _, t, d = near(x, y, z)
			local s, best = t * size, -1
			for _, f in { { 0.02, 0.95, 0.05 }, { 0.05, 0.62, -0.055 } } do
				if s > f[1] and s < f[2] then
					best = max(best, 0.009 * min(1, (f[2] - s) * 3) - abs(d * sign - f[3] * (0.4 + s)))
				end
			end
			return best
		end, o.crease or w.ink)
	end
	w:Put(strip, {
		name = "tail",
		bind = self.binds[n],
		home = "waist",
		far = true,
		finish = o.finish or "matt",
		line = if o.line == nil then 0.032 else o.line,
		thin = false,
		tones = if o.tones ~= nil
			then o.tones
			else {
				tint = if o.deep
					then function(c)
						return if c == o.cloth then o.deep else Lay.tone(c)
					end
					else Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local _, t, d = near(x, y, z)
					return max(-d * sign - 0.09 - 0.04 * sin(t * 11 + n), 0.2 - t * size)
				end,
			},
	})
end

function Scarf:Put(shape: Any, name: string, n: number, u: number, options: Any?)
	local w = self.w
	local chain = self.chains[n]
	local put = {
		name = name,
		-- The bone it lies on: point i of n points stands at share (i - 1) / (n - 1).
		bind = w.Hair.pin(chain, clamp(math.floor(u * #chain.bones) + 1, 1, #chain.bones)),
		home = "waist",
		thin = false,
		far = false,
		tones = false,
		line = 0.026,
	} :: Any
	for key, v in options or {} do
		put[key] = v
	end
	w:Put(Small.move(w, shape, self.frame(n, u) * (put.turn or CFrame.identity)), put)
end

function Scarf:Pin(id: string, turn: number?)
	local w = self.w
	local t, a = TURNS[1], rad(turn or -34)
	local s, k = sin(a), cos(a)
	local r = 1 / math.sqrt((s / t.x) ^ 2 + (k / t.front) ^ 2) + t.a + 0.035
	local place = CFrame.new(s * r, t.y - 0.05 + t.tilt * k + t.roll * s, -k * r)
		* CFrame.Angles(0, -a, 0)
		* CFrame.Angles(rad(-8), 0, rad(8))
	Weather.put(w, id, 0.17, function(shape, finish, line)
		w:Put(Small.move(w, shape, place), {
			name = "pin",
			bind = "waist",
			finish = finish,
			line = line,
			tones = false,
			thin = false,
			far = false,
		})
	end)
end

function Scarf:Motes(places: { Vector3 }, move: (number, any) -> CFrame): { Any }
	local w = self.w
	local points, from = table.clone(places), {}
	table.insert(points, places[#places] + Vector3.yAxis * 0.1)
	for i = 1, #points do
		from[i] = 0
	end
	local chain = w:Chain({
		name = "motes",
		kind = "own",
		above = "waist",
		points = points,
		from = from,
		move = function(i, s)
			return if i > #places then CFrame.identity else move(i, s)
		end,
	})
	local out = {}
	for i = 1, #places do
		out[i] = w.Hair.pin(chain, i)
	end
	return out
end

return Scarf
