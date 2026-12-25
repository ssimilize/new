--!native
--!optimize 2
--[[
	Jelly: cloth one sees through. A clear thing never gets ink round it (one would see the ink of its back through it), so it is
	told by four things: a dark edge that is clear too, a thick solid lip with ink, hard wet lights, and what is caught in it.

		local bell = Jelly.bell(w, { rows = { { y, wide, front, back, z?, x? } } from above to below, flutes = { many, deep, from = 0.2, turn = 0 },
		                             from = 0, to = 360, place = CFrame?, side = 1 | -1, lift = fn(degrees) -> studs? })
			fluted like a mould; soft between the rows; lift: so much higher its hem is there
			bell:At(degrees, t, out?) -> Vector3      t: 0 above .. 1 at the hem; degrees: 0 = in front, 90 = her right
			bell:Shell(options, { colour, deep, light, rows, each, layers })      the clear wall and its edge; options as w:Put;
			                       layers = { { until t, colour, deep? }, ... } from above to below: poured in one after the other.
			                       (Yellow before something dark is mud: give it an orange as deep)
			bell:Lip(options, { path = { { degrees, t } }?, r, colour, sides })      the solid bead along its hem, or along a path
			bell:Light(options, { { degrees, from t, to t, wide, sway? }, ... })     wet lights: strokes round at both ends;
			options.finish = "glow" when they shine by themselves
		Jelly.skin(w, options, field, box, cell, { colour, tone = fn(x, y, z) -> colour? })      any form, clear, with its dark edge
		Jelly.bubbles(w, options, { { x, y, z, r }, ... })      caught in it: small round lights
		Jelly.slice(w, r, { rind, thick, many }) -> Shape, base       a slice of fruit, looks to -Z and to +Z; w:Put(shape, { base = base,
		                                                  tones = false })
		Jelly.colours(w, colour) -> clear, deep, light          the three tones of a jelly of that colour
		Jelly.late(w, { name, above, at = Vector3, much, quick, calm, spots = { Vector3 } }) -> bind(before, share)
			bones that come a beat late and swing over twice: what is bound so wobbles. before = the binding it would have
			had; share(x, y, z) 0..1 = how loose a place is
]]
type Any = any
local V = Vector3.new
local rad, sin, cos, abs, min, max, floor, sqrt =
	math.rad, math.sin, math.cos, math.abs, math.min, math.max, math.floor, math.sqrt

local Jelly = {}
local Bell = {}
Bell.__index = Bell

function Jelly.colours(w: Any, colour: number): (number, number, number)
	local mix = w.Colour.mix
	return colour, w.Colour.rich(mix(colour, w.ink, 0.42), 0.3), mix(colour, 0xFFFFFF, 0.62)
end

-- Between the rows it runs round, as something poured does.
local function soft(rows: { { number } }, t: number, n: number): number
	local many = #rows
	local at = math.clamp(t, 0, 1) * (many - 1)
	local i = min(floor(at), many - 2)
	local k = at - i
	local function v(j: number): number
		local row = rows[math.clamp(j, 0, many - 1) + 1]
		return row[n] or (if n > 4 then 0 else row[2])
	end
	local a, b, c, d = v(i - 1), v(i), v(i + 1), v(i + 2)
	return b + 0.5 * k * (c - a + k * (2 * a - 5 * b + 4 * c - d + k * (3 * (b - c) + d - a)))
end

function Jelly.bell(w: Any, o: Any): Any
	return setmetatable({ w = w, o = o, from = o.from or 0, to = o.to or 360 }, Bell)
end

function Bell:At(degrees: number, t: number, out: number?): Vector3
	local o = self.o
	local rows = o.rows
	local wide, front, back = soft(rows, t, 2), soft(rows, t, 3), soft(rows, t, 4)
	local swell = out or 0
	local flutes = o.flutes
	if flutes then
		-- Lobes are round, the valleys between them narrow.
		local k = math.clamp((t - (flutes.from or 0.15)) / 0.5, 0, 1)
		local f = abs(sin(rad((degrees - (flutes.turn or 0)) * flutes.many / 2))) ^ 0.8
		swell += flutes.deep * k * (f - 0.62)
	end
	local s, c = sin(rad(degrees)), -cos(rad(degrees))
	local p = V(
		(s * (wide + swell) + soft(rows, t, 6)) * (o.side or 1),
		soft(rows, t, 1) + (if o.lift then o.lift(degrees) * t * t else 0),
		c * ((if c < 0 then front else back) + swell) + soft(rows, t, 5)
	)
	return if o.place then o.place * p else p
end

function Bell:Shell(options: Any, more: Any?)
	local w, o, m = self.w, self.o, more or {}
	local far = w.far
	local clear, deep, light = Jelly.colours(w, m.colour or w.colours.main)
	deep, light = m.deep or deep, m.light or light
	-- Poured in layers: { { until t, colour }, ... } from above to below.
	local layer: any = nil
	if m.layers then
		local tones = {}
		for i, one in m.layers do
			local a, b = Jelly.colours(w, one[2])
			tones[i] = { one[1], a, one[3] or b }
		end
		layer = function(t: number): (number, number)
			for _, one in tones do
				if t < one[1] then
					return one[2], one[3]
				end
			end
			return tones[#tones][2], tones[#tones][3]
		end
	end
	local pale = w.Colour.mix(clear, light, 0.4) -- above, where the light goes in
	local flutes = o.flutes
	local whole = self.to - self.from >= 359.9
	local each = if far then 2 else m.each or 4
	local columns = if flutes then flutes.many * each else m.columns or (if far then 10 else 28)
	columns = floor(columns * (self.to - self.from) / 360 + 0.5)
	local rows = if far then 2 else m.rows or 6
	-- Where the columns stand. In a fluted wall one narrow column lies in each valley and is dark, and all of the lobe is of one
	-- colour: with columns of one width every other one was dark or light, and a jelly was a striped umbrella.
	local turns: { number }, dark: { [number]: boolean } = {}, {}
	if flutes and not far then
		local step = 360 / flutes.many
		local v = step * 0.07
		local first = floor((self.from - (flutes.turn or 0)) / step) - 1
		for k = first, first + flutes.many + 2 do
			local base = (flutes.turn or 0) + k * step
			for j = 0, each - 1 do
				local at = if j == 0 then base - v else base + v + (step - 2 * v) * (j - 1) / (each - 1)
				if whole then
					if k > first and k <= first + flutes.many then
						table.insert(turns, at)
						dark[#turns] = j == 0
					end
				elseif at > self.from + 0.4 and at < self.to - 0.4 then
					if #turns == 0 then
						turns[1] = self.from
						dark[1] = j == 1
					end
					table.insert(turns, at)
					dark[#turns] = j == 0
				end
			end
		end
		table.insert(turns, if whole then turns[1] + 360 else self.to)
		columns = #turns - 1
	else
		for i = 0, columns do
			turns[i + 1] = self.from + (self.to - self.from) * i / columns
		end
	end
	local function make(out: number, turned: boolean, rows: number, tone: (number, number) -> number): Any
		local shape = w.Shape.new()
		local owner = shape:Part("lathe")
		local n = columns + 1
		for r = 0, rows do
			for i = 0, columns do
				local p = self:At(turns[(if whole then i % columns else i) + 1], r / rows, out)
				shape:Vertex(p.X, p.Y, p.Z)
			end
		end
		local flip = ((o.side or 1) > 0) ~= turned
		for r = 0, rows - 1 do
			for i = 0, columns - 1 do
				local j = if whole then (i + 1) % columns else i + 1
				local a, b = r * n + i + 1, (r + 1) * n + i + 1
				local d, c = r * n + j + 1, (r + 1) * n + j + 1
				local colour = tone(i + 1, (r + 0.5) / rows)
				if flip then
					shape:Quad(a, d, c, b, colour, 0.2, owner)
				else
					shape:Quad(a, b, c, d, colour, 0.2, owner)
				end
			end
		end
		return shape
	end
	local put = table.clone(options)
	put.finish, put.line, put.tones, put.thin = "clear", false, false, false
	if not far then
		-- Its own back, seen through the front: it makes the outline and gives it depth.
		w:Put(
			make(0.03, true, if layer then rows else max(2, rows // 2), function(_, t)
				return if layer then select(2, layer(t)) else deep
			end),
			put
		)
	end
	w:Put(
		make(0, false, rows, function(column, t)
			if layer then
				local own, under = layer(t)
				return if dark[column] and t > 0.2 then under else own
			end
			if t > 1 - 1.2 / rows or dark[column] and t > 0.2 then
				return deep -- thick at the hem, and in the valleys
			end
			return if t < 0.34 then pale else clear
		end),
		put
	)
end

-- A round bead along places: solid, and its ink is a bead of four sides around it.
local function tube(
	w: Any,
	places: { Vector3 },
	closed: boolean,
	r: number,
	sides: number,
	colour: any,
	line: number?
): Any
	local shape = w.Shape.new()
	local owner = shape:Part("rod")
	if line then
		shape.u, shape.v, shape.w = {}, {}, {}
	end
	local n = #places
	for i, p in places do
		local a = places[if i > 1 then i - 1 elseif closed then n else 1]
		local b = places[if i < n then i + 1 elseif closed then 1 else n]
		local way = (b - a).Unit
		local side = way:Cross(V(0, 1, 0))
		side = if side.Magnitude > 0.05 then side.Unit else V(1, 0, 0)
		local up = side:Cross(way)
		local own = (if closed or (i > 1 and i < n) then r else r * 0.35) + (line or 0)
		for k = 0, sides - 1 do
			local e = 2 * math.pi * k / sides
			local out = side * cos(e) + up * sin(e)
			local q = p + out * own
			local v = shape:Vertex(q.X, q.Y, q.Z)
			if line then
				shape.u[v], shape.v[v], shape.w[v] = out.X, out.Y, out.Z
			end
		end
	end
	for i = 1, if closed then n else n - 1 do
		local a, b = (i - 1) * sides, (i % n) * sides
		for k = 0, sides - 1 do
			local l = (k + 1) % sides
			local tone = if type(colour) == "function" then colour(i / n) else colour
			shape:Quad(a + k + 1, b + k + 1, b + l + 1, a + l + 1, tone, -0.5, owner)
		end
	end
	if line then
		shape._settled = shape.f
	end
	return shape
end
local function bead(w: Any, places: { Vector3 }, closed: boolean, r: number, sides: number, colour: any): Any
	local shape = tube(w, places, closed, r, sides, colour)
	shape._hull = function(line: number): Any
		return tube(w, places, closed, r, if w.far then 3 else 4, 0, line)
	end
	return shape
end
Jelly.bead = bead

function Bell:Lip(options: Any, more: Any?)
	local w, o, m = self.w, self.o, more or {}
	local far = w.far
	local places = {}
	local closed = false
	local r = m.r or 0.036
	if m.path then
		local STEP = if far then 0.5 else m.step or 0.12
		for i = 1, #m.path - 1 do
			local a, b = m.path[i], m.path[i + 1]
			local from, to = self:At(a[1], a[2]), self:At(b[1], b[2])
			local round = abs(b[1] - a[1]) * 0.012
			local steps = max(1, floor(max((to - from).Magnitude, round) / STEP + 0.5))
			for k = if i == 1 then 0 else 1, steps do
				local t = k / steps
				table.insert(places, self:At(a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, r * 0.3))
			end
		end
	else
		closed = self.to - self.from >= 359.9
		local many = if o.flutes
			then o.flutes.many * (if far then 2 else m.each or 3)
			else (if far then 10 else 30)
		many = floor(many * (self.to - self.from) / 360 + 0.5)
		for i = 0, if closed then many - 1 else many do
			places[i + 1] = self:At(self.from + (self.to - self.from) * i / many, 1, r * 0.3)
		end
	end
	local _, _, light = Jelly.colours(w, m.colour or w.colours.main)
	local put = table.clone(options)
	put.finish, put.thin = "satin", false
	put.line = if options.line == nil then 0.028 else options.line
	put.tones = if options.tones == nil then { depth = 0.7 } else options.tones
	w:Put(bead(w, places, closed, r, if far then 3 else m.sides or 5, m.tone or light), put)
end

function Bell:Light(options: Any, list: { Any }, colour: number?)
	local w = self.w
	if w.far then
		return
	end
	local shape = w.Shape.new()
	local owner = shape:Part("box")
	local flip = (self.o.side or 1) > 0
	for _, one in list do
		local steps = max(3, floor(abs(one[3] - one[2]) * 12 + 0.5))
		local before
		for i = 0, steps do
			local t = i / steps
			local down = one[2] + (one[3] - one[2]) * t
			local degrees = one[1] + (one[5] or 0) * sin(t * math.pi * 0.5)
			local middle = self:At(degrees, down, 0.02)
			local beside = self:At(degrees + 1, down, 0.02) - middle
			-- (Broad above, thin below, round at both ends.)
			local wide = one[4] * sqrt(max(0.02, 1 - (2 * t - 1) ^ 4)) * (1 - 0.35 * t)
			local off = beside.Unit * wide
			local l = shape:Vertex(middle.X - off.X, middle.Y - off.Y, middle.Z - off.Z)
			local r = shape:Vertex(middle.X + off.X, middle.Y + off.Y, middle.Z + off.Z)
			if before then
				if flip then
					shape:Quad(before[1], before[2], r, l, colour or 0xFFFFFF, 0.2, owner)
				else
					shape:Quad(before[1], l, r, before[2], colour or 0xFFFFFF, 0.2, owner)
				end
			end
			before = { l, r }
		end
	end
	local put = table.clone(options)
	put.finish, put.line, put.tones, put.thin = options.finish or "night", false, false, false
	w:Put(shape, put)
end

function Jelly.skin(w: Any, options: Any, field: any, box: { number }, cell: number, more: Any?)
	local m = more or {}
	local clear, deep = Jelly.colours(w, m.colour or w.colours.main)
	local put = table.clone(options)
	put.finish, put.line, put.tones, put.thin = "clear", false, false, false
	if not w.far then
		local out = 0.03
		local large = w.Skin.over(function(x: number, y: number, z: number): number
			return field(x, y, z) - out
		end, {
			box[1] - out,
			box[2] - out,
			box[3] - out,
			box[4] + out,
			box[5] + out,
			box[6] + out,
		}, cell * 1.4, { colour = deep, keep = m.keep })
		local shape = w.Shape.new()
		local owner = shape:Part("lathe")
		for i = 1, #large.x do
			shape:Vertex(large.x[i], large.y[i], large.z[i])
		end
		for i = 1, #large.f, 3 do
			shape:Triangle(large.f[i], large.f[i + 2], large.f[i + 1], deep, 0.2, owner)
		end
		w:Put(shape, put)
	end
	w:Put(
		w.Skin.over(field, box, cell, {
			colour = if m.tone
				then function(x: number, y: number, z: number): number
					return m.tone(x, y, z) or clear
				end
				else clear,
			keep = m.keep,
		}),
		put
	)
end

function Jelly.bubbles(w: Any, options: Any, list: { Any })
	if w.far then
		return
	end
	local mix = w.Colour.mix
	local shape = w.Shape.new()
	local body, rim = mix(w.colours.glow, 0xFFFFFF, 0.6), mix(w.colours.glow, 0xFFFFFF, 0.12)
	for _, one in list do
		local owner = shape:Part("ball")
		local r = one[4]
		local ROWS, SIDES = 3, 6
		local rings = {}
		local low, high = shape:Vertex(one[1], one[2] - r, one[3]), shape:Vertex(one[1], one[2] + r, one[3])
		for k = 1, ROWS - 1 do
			local e = math.pi * (k / ROWS - 0.5)
			rings[k] = {}
			for i = 1, SIDES do
				local a = 2 * math.pi * (i + k % 2 * 0.5) / SIDES
				rings[k][i] = shape:Vertex(
					one[1] + cos(a) * cos(e) * r,
					one[2] + sin(e) * r,
					one[3] + sin(a) * cos(e) * r
				)
			end
		end
		for i = 1, SIDES do
			local j = i % SIDES + 1
			shape:Triangle(low, rings[1][i], rings[1][j], rim, 0.2, owner)
			shape:Triangle(high, rings[ROWS - 1][j], rings[ROWS - 1][i], 0xFFFFFF, 0.2, owner)
			for k = 1, ROWS - 2 do
				shape:Quad(
					rings[k][i],
					rings[k + 1][i],
					rings[k + 1][j],
					rings[k][j],
					if k == 1 then rim else body,
					0.2,
					owner
				)
			end
		end
	end
	local put = table.clone(options)
	put.finish, put.line, put.tones, put.thin = "night", false, false, false
	w:Put(shape, put)
end

function Jelly.slice(w: Any, r: number, o: Any?): Any
	local m = o or {}
	local mix = w.Colour.mix
	local far = w.far
	local rind = m.rind or w.colours.accent
	local flesh, pith = mix(rind, 0xFFFFFF, 0.28), mix(rind, 0xFFFFFF, 0.86)
	local h, many = (m.thick or 0.05) / 2, m.many or 7
	local sides = if far then 8 else many * 2
	local shape = w.Shape.new()
	local owner = shape:Part("rod")
	shape._hull = function(line: number): Any
		-- A plain disc: its rim is all one sees of the ink.
		local disc = w.Shape.new()
		local part = disc:Part("rod")
		disc.u, disc.v, disc.w = {}, {}, {}
		local n = if far then 6 else many + 4
		local function put(x: number, y: number, z: number, a: number, b: number, c: number): number
			local v = disc:Vertex(x, y, z)
			disc.u[v], disc.v[v], disc.w[v] = a, b, c
			return v
		end
		local wide = (r + line) / cos(math.pi / n)
		local low, high = put(0, 0, -h - line, 0, 0, -1), put(0, 0, h + line, 0, 0, 1)
		local one, two = {}, {}
		for i = 1, n do
			local a = 2 * math.pi * i / n
			one[i] = put(cos(a) * wide, sin(a) * wide, -h - line, cos(a), sin(a), 0)
			two[i] = put(cos(a) * wide, sin(a) * wide, h + line, cos(a), sin(a), 0)
		end
		for i = 1, n do
			local j = i % n + 1
			disc:Triangle(low, one[j], one[i], 0, 1, part)
			disc:Triangle(high, two[i], two[j], 0, 1, part)
			disc:Quad(one[i], one[j], two[j], two[i], 0, 1, part)
		end
		disc._settled = disc.f
		return disc
	end
	shape.p, shape.q, shape.h, shape.long = {}, {}, {}, 1
	local function corner(x: number, y: number, z: number, side: number): number
		local v = shape:Vertex(x, y, z)
		shape.p[v], shape.q[v], shape.h[v] = x, y, side
		return v
	end
	local rings = {}
	for k, row in { { r, -h * 0.7, 1 }, { r, -h * 0.7, 0 }, { r, h * 0.7, 0 }, { r, h * 0.7, 1 } } do
		rings[k] = {}
		for i = 1, sides do
			local a = 2 * math.pi * i / sides
			rings[k][i] = corner(cos(a) * row[1], sin(a) * row[1], row[2], row[3])
		end
	end
	local front, back = corner(0, 0, -h, 1), corner(0, 0, h, 1)
	for i = 1, sides do
		local j = i % sides + 1
		shape:Quad(rings[2][i], rings[2][j], rings[3][j], rings[3][i], rind, 0.8, owner)
		shape:Triangle(front, rings[1][j], rings[1][i], flesh, 0.8, owner)
		shape:Triangle(back, rings[4][i], rings[4][j], flesh, 0.8, owner)
	end
	local juice = mix(rind, 0xFFFFFF, 0.55)
	return shape,
		function(x: number, y: number, side: number): number
			local d = sqrt(x * x + y * y) / r
			if side < 0.98 or d > 0.89 then
				return rind
			elseif d > 0.76 or d < 0.07 then
				return pith
			end
			-- Segments, round at their outer corners; in each a few drops of light.
			local a = math.atan2(y, x) / (2 * math.pi) * many
			local off = abs(a - floor(a + 0.5)) * 2 * math.pi / many * d * r
			if off < 0.011 + 0.03 * max(0, d - 0.66) then
				return pith
			end
			return if (a * 3 + d * 2.2) % 1 < 0.16 and d > 0.34 and d < 0.66 then juice else flesh
		end
end

function Jelly.late(w: Any, o: Any): any
	if w.far then
		return function(before)
			return before
		end
	end
	local Move = w.Move
	local much, quick, calm = o.much or 1, o.quick or 8, o.calm or 0.15
	local points, from = { o.at }, { 0 }
	for i, p in o.spots or {} do
		points[i + 1], from[i + 1] = p, 1
	end
	points[#points + 1] = points[#points] + V(0, -0.1, 0)
	local clamp = math.clamp
	local chain = w:Chain({
		name = o.name or "late",
		kind = "own",
		above = o.above or "root",
		points = points,
		from = from,
		move = function(i: number, s: any): CFrame
			local own, dt, jolt, air = s.own, s.dt, s.jolt, s.air
			if i == 1 then
				-- The whole of it slides after her and sinks when she lands.
				local x = clamp(jolt.X * 0.0016 + air.X * 0.0035, -0.13, 0.13) * much
				local y = clamp(air.Y * 0.0045 - jolt.Y * 0.0014, -0.16, 0.2) * much
				local z = clamp(jolt.Z * 0.0016 + air.Z * 0.0035, -0.1, 0.16) * much
				x = Move.spring(own, "x", x, quick, calm, dt)
				y = Move.spring(own, "y", y, quick * 1.25, calm, dt)
				z = Move.spring(own, "z", z, quick, calm, dt)
				local turn =
					Move.spring(own, "turn", clamp(-s.turn * 0.06, -16, 16) * much, quick * 0.8, calm, dt)
				local breath = 0.012 * sin(s.time * 2.1) + s.lift * 0.05 * sin(s.time * 6)
				return CFrame.new(x, y + breath, z) * Move.turn(0, turn, 0)
			end
			-- And every side of it for itself, one after the other.
			local way = (o.spots[i - 1] - o.at) * V(1, 0, 1)
			way = if way.Magnitude > 0.01 then way.Unit else V(0, 1, 0)
			local push = clamp(abs(jolt.Y) * 0.0011 + abs(s.turn) * 0.0002, 0, 0.12) * much
			local out = Move.spring(own, "out" .. i, push, quick * (1.15 + 0.12 * i), calm * 0.8, dt)
			local wave = 0.012 * sin(s.time * 2.1 - i * 1.3) + s.lift * 0.05 * sin(s.time * 6 - i * 1.3)
			return CFrame.new(way * (out + wave) + V(0, -0.5 * out, 0))
		end,
	})
	local bones = chain.bones
	return function(before: any, share: (number, number, number) -> number): any
		local first = if type(before) == "function" then before else w:_binding(before)
		local spots = o.spots or {}
		return function(x: number, y: number, z: number, out: { number }): number
			local n = first(x, y, z, out)
			local loose = clamp(share(x, y, z), 0, 1)
			if loose < 0.004 then
				return n
			end
			for k = 1, n do
				out[k * 2] *= 1 - loose
			end
			local best, near, second, next_ = 0, 9e9, 0, 9e9
			for i, p in spots do
				local d = (V(x, y, z) - p).Magnitude
				if d < near then
					second, next_, best, near = best, near, i, d
				elseif d < next_ then
					second, next_ = i, d
				end
			end
			n += 1
			if best == 0 then
				out[n * 2 - 1], out[n * 2] = bones[1], loose
				return n
			end
			local part = if second == 0 then 1 else next_ / max(near + next_, 1e-6)
			part = clamp((part - 0.5) * 2, 0, 1) * 0.5 + 0.5
			out[n * 2 - 1], out[n * 2] = bones[best + 1], loose * part
			if second ~= 0 then
				n += 1
				out[n * 2 - 1], out[n * 2] = bones[second + 1], loose * (1 - part)
			end
			return n
		end
	end
end

return Jelly
