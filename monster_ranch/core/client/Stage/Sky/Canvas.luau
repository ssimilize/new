--!native
--!optimize 2
--[[
	Canvas: a whole sky painted by code as one long picture, then folded into the six faces of a skybox. Everything is
	in degrees as the player sees them from the middle: azimuth 0 looks to -Z and grows to the right (90 looks to +X),
	elevation 0 is the horizon, 90 straight up, -90 straight down. Shapes keep their form high up too.

		local canvas = Canvas.new(2048, pause)           pixels around; pause() is called often, it may wait
		canvas:Sweep({ { -90, colour }, { 0, colour }, { 90, colour } })         the air, from below to above. First.
		canvas:Disc(az, el, radius, colour, alpha?, soft?)                       soft: share of the radius that fades
		canvas:Oval(az, el, wide, high, colour, alpha?, soft?, turn?)            half axes; turn against the clock
		canvas:Glow(az, el, wide, high, colour, alpha, add?)                     very soft; add = light on light
		canvas:Fill({ x, y, x, y, ... }, colour, alpha?)                         any outline, azimuth and elevation
		canvas:Shape(az, el, { x, y, ... }, colour, alpha?, turn?, size?)        an outline in degrees around a middle
		canvas:Arc(az, el, radius, width, from, to, colour, alpha?)              a bow: angles against the clock from the right
		canvas:Ball(az, el, radius, fn(x, y, z) -> r, g, b)                      a ball lit by fn; z points at the player
		canvas:At(az, el, x, y) -> az, el                                        so far to the right and up from a point
		canvas:Line({ x, y, x, y, ... }, width, colour, alpha?)                  round ends
		canvas:Stroke(az, el, long, wide, turn, colour, alpha, seed)             one mark of a dry brush
		canvas:Ridge({ top = fn(az), low = el, colour, below?, fade?, line?, ink?, alpha?, hang? })
		                                                 hills, waves, banks: everything between top(az) and low;
		                                                 below/fade: other colour further in; line/ink: drawn edge;
		                                                 hang = true: from low upwards to straight above (drips)
		canvas:Field(low, high, step, fn(az, el) -> r, g, b, a)                  mist: fn on a coarse net, 0..1 each
		canvas:Faces(side) -> { Front, Back, Left, Right, Up, Down }             buffers; Up and Down half as large
		Canvas.wave(seed, count, low, high) -> fn(az)                            a smooth line that closes around

	Colours are Color3, alpha 0 to 1. Painting blends over what is there.
]]

local Canvas = {}
Canvas.__index = Canvas

local floor, ceil, min, max, sqrt, abs = math.floor, math.ceil, math.min, math.max, math.sqrt, math.abs
local sin, cos, rad, deg, atan, atan2 = math.sin, math.cos, math.rad, math.deg, math.atan, math.atan2
local clamp, noise = math.clamp, math.noise
local readu8, writeu8, writeu32, copy = buffer.readu8, buffer.writeu8, buffer.writeu32, buffer.copy

local function packed(r: number, g: number, b: number): number
	return floor(r + 0.5) + floor(g + 0.5) * 256 + floor(b + 0.5) * 65536 + 0xFF000000
end

function Canvas.new(wide: number, pause: (() -> ())?)
	assert(wide % 8 == 0, "Canvas: the width must divide by 8")
	local tall = wide // 2
	local self = setmetatable({
		Wide = wide,
		Tall = tall,
		Unit = wide / 360, -- pixels a degree
		Pause = pause or function() end,
		_px = buffer.create(wide * tall * 4),
		_solid = buffer.create(wide * 4),
		_cos = table.create(tall, 1),
	}, Canvas)
	for y = 0, tall - 1 do
		-- How much a step to the side shrinks in this row; never quite nothing.
		self._cos[y + 1] = max(cos(rad(90 - (y + 0.5) * 180 / tall)), 0.02)
	end
	return self
end

-- Exact on the sphere, so that a shape is the same everywhere, even overhead.
function Canvas.At(_, az: number, el: number, x: number, y: number): (number, number)
	local far, way = rad(sqrt(x * x + y * y)), atan2(y, x)
	local a, e = rad(az), rad(el)
	local ca, sa, ce, se = cos(a), sin(a), cos(e), sin(e)
	local ahead, right, up = cos(far), sin(far) * cos(way), sin(far) * sin(way)
	local dx = sa * ce * ahead + ca * right - sa * se * up
	local dy = se * ahead + ce * up
	local dz = -ca * ce * ahead + sa * right + ca * se * up
	local turned = deg(atan2(dx, -dz))
	return az + (turned - az + 180) % 360 - 180, deg(math.asin(clamp(dy, -1, 1)))
end

function Canvas:Destroy()
	self._px, self._solid = nil, nil
end

-- ─── The air ────────────────────────────────────────────────────────────────────────

local BAYER = { 0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5 }

function Canvas:Sweep(stops: { any })
	local wide, tall, px = self.Wide, self.Tall, self._px
	local index = #stops
	for y = 0, tall - 1 do
		local el = 90 - (y + 0.5) * 180 / tall
		while index > 1 and el < stops[index][1] do
			index -= 1
		end
		local a, b = stops[index], stops[min(index + 1, #stops)]
		local u = if b[1] > a[1] then clamp((el - a[1]) / (b[1] - a[1]), 0, 1) else 0
		u = u * u * (3 - 2 * u)
		local from, to = a[2] :: Color3, b[2] :: Color3
		local r, g, bl =
			(from.R + (to.R - from.R) * u) * 255,
			(from.G + (to.G - from.G) * u) * 255,
			(from.B + (to.B - from.B) * u) * 255
		-- Four pixels with a pattern against bands, then doubled along the row.
		local at = y * wide * 4
		for x = 0, 3 do
			local d = (BAYER[(y % 4) * 4 + x + 1] + 0.5) / 16
			writeu32(
				px,
				at + x * 4,
				min(floor(r + d), 255)
					+ min(floor(g + d), 255) * 256
					+ min(floor(bl + d), 255) * 65536
					+ 0xFF000000
			)
		end
		local have = 16
		while have < wide * 4 do
			local more = min(have, wide * 4 - have)
			copy(px, at + have, px, at, more)
			have += more
		end
	end
	self.Pause()
end

-- ─── Ovals ──────────────────────────────────────────────────────────────────────────

local function blend(px: buffer, at: number, r: number, g: number, b: number, a: number)
	local br, bg, bb = readu8(px, at), readu8(px, at + 1), readu8(px, at + 2)
	writeu8(px, at, floor(br + (r - br) * a + 0.5))
	writeu8(px, at + 1, floor(bg + (g - bg) * a + 0.5))
	writeu8(px, at + 2, floor(bb + (b - bb) * a + 0.5))
end

function Canvas:Oval(
	az: number,
	el: number,
	rx: number,
	ry: number,
	colour: Color3,
	alpha: number?,
	soft: number?,
	turn: number?
)
	local wide, tall, unit, px, cosines = self.Wide, self.Tall, self.Unit, self._px, self._cos
	local r, g, b = colour.R * 255, colour.G * 255, colour.B * 255
	local a: number = alpha or 1
	local fades: number = soft or 0
	local cx, cy = (az % 360) * unit, (90 - el) * unit
	local wx, wy = rx * unit, ry * unit
	local least = min(wx, wy)
	if least <= 0 or a <= 0 then
		return
	end
	-- Smaller than a pixel: as large as one, but fainter.
	if least < 0.7 then
		a *= least / 0.7
		wx, wy = max(wx, 0.7), max(wy, 0.7)
		least = min(wx, wy)
	end
	local c, s = cos(rad(turn or 0)), sin(rad(turn or 0))
	local round = s == 0
	local edge = 1 / least
	local highest = sqrt((wx * s) ^ 2 + (wy * c) ^ 2) + 1
	local solid = a >= 1 and fades <= 0
	local fill, ready = self._solid, false
	for y = max(0, floor(cy - highest)), min(tall - 1, ceil(cy + highest)) do
		local dy = cy - (y + 0.5) -- up
		local shrink = cosines[y + 1]
		-- Where this row enters and leaves the oval (a little larger, for the edge).
		local half, middle
		if round then
			local v = dy / wy
			local rest = (1 + edge) ^ 2 - v * v
			if rest <= 0 then
				continue
			end
			half, middle = wx * sqrt(rest), 0
		else
			local qa = (c / wx) ^ 2 + (s / wy) ^ 2
			local qb = 2 * dy * c * s * (1 / wx ^ 2 - 1 / wy ^ 2)
			local qc = (dy * s / wx) ^ 2 + (dy * c / wy) ^ 2 - (1 + edge) ^ 2
			local root = qb * qb - 4 * qa * qc
			if root <= 0 then
				continue
			end
			half, middle = sqrt(root) / (2 * qa), -qb / (2 * qa)
		end
		local first, last = floor(cx + (middle - half) / shrink), ceil(cx + (middle + half) / shrink)
		if last - first >= wide then
			first, last = 0, wide - 1
		end
		local row = y * wide
		-- The inside of a plain oval is copied, only the edge is worked out.
		local from, to = 1, 0
		if solid and round then
			local v = dy / wy
			local rest = (1 - edge) ^ 2 - v * v
			if rest > 0 then
				local inner = wx * sqrt(rest)
				from, to = ceil(cx - inner / shrink), floor(cx + inner / shrink) - 1
				if to - from >= 3 then
					if not ready then
						ready = true
						local value = packed(r, g, b)
						for x = 0, min(wide, 8) - 1 do
							writeu32(fill, x * 4, value)
						end
						local have = 32
						while have < wide * 4 do
							local more = min(have, wide * 4 - have)
							copy(fill, have, fill, 0, more)
							have += more
						end
					end
					from, to = max(from, first), min(to, last)
					local start, count = from % wide, to - from + 1
					local before = min(count, wide - start)
					copy(px, (row + start) * 4, fill, 0, before * 4)
					if count > before then
						copy(px, row * 4, fill, 0, (count - before) * 4)
					end
				else
					from, to = 1, 0
				end
			end
		end
		local x = first
		while x <= last do
			if x == from and to >= from then
				x = to + 1
				continue
			end
			local dx = (x + 0.5 - cx) * shrink
			local u, v = (dx * c + dy * s) / wx, (dy * c - dx * s) / wy
			local d = sqrt(u * u + v * v)
			local cover
			if fades > 0 then
				cover = clamp((1 - d) / fades, 0, 1)
				cover = cover * cover * (3 - 2 * cover)
			else
				-- Pixels from the edge, along the line to the middle.
				cover = if d < 1e-6 then 1 else clamp(sqrt(dx * dx + dy * dy) * (1 / d - 1) + 0.5, 0, 1)
			end
			if cover > 0 then
				blend(px, (row + x % wide) * 4, r, g, b, cover * a)
			end
			x += 1
		end
	end
	self.Pause()
end

function Canvas:Disc(az: number, el: number, radius: number, colour: Color3, alpha: number?, soft: number?)
	self:Oval(az, el, radius, radius, colour, alpha, soft)
end

function Canvas:Glow(
	az: number,
	el: number,
	rx: number,
	ry: number,
	colour: Color3,
	alpha: number,
	add: boolean?
)
	local wide, tall, unit, px, cosines = self.Wide, self.Tall, self.Unit, self._px, self._cos
	local r, g, b = colour.R * 255, colour.G * 255, colour.B * 255
	local cx, cy = (az % 360) * unit, (90 - el) * unit
	local wx, wy = rx * unit, ry * unit
	-- Soft things need no more than some two dozen steps from the middle to the edge.
	local step = clamp(floor(min(wx, wy) / 24), 1, 8)
	local top = max(0, floor(cy - wy))
	for y0 = top - top % step, min(tall - 1, ceil(cy + wy)), step do
		local v = (cy - (y0 + step / 2)) / wy
		if v * v >= 1 then
			continue
		end
		local shrink = cosines[min(y0 + step // 2, tall - 1) + 1]
		local half = sqrt(1 - v * v) * wx / shrink
		local first, last = floor((cx - half) / step) * step, ceil(cx + half)
		if last - first >= wide then
			first, last = 0, wide - 1
		end
		for x0 = first, last, step do
			local u = (x0 + step / 2 - cx) * shrink / wx
			local d = 1 - u * u - v * v
			if d > 0 then
				local a = d * d * alpha
				for y = y0, min(y0 + step, tall) - 1 do
					for x = x0, x0 + step - 1 do
						local at = (y * wide + x % wide) * 4
						if add then
							writeu8(px, at, min(255, floor(readu8(px, at) + r * a + 0.5)))
							writeu8(px, at + 1, min(255, floor(readu8(px, at + 1) + g * a + 0.5)))
							writeu8(px, at + 2, min(255, floor(readu8(px, at + 2) + b * a + 0.5)))
						else
							blend(px, at, r, g, b, a)
						end
					end
				end
			end
		end
	end
	self.Pause()
end

function Canvas:Ball(
	az: number,
	el: number,
	radius: number,
	fn: (number, number, number) -> (number, number, number)
)
	local wide, tall, unit, px, cosines = self.Wide, self.Tall, self.Unit, self._px, self._cos
	local cx, cy, reach = (az % 360) * unit, (90 - el) * unit, radius * unit
	for y = max(0, floor(cy - reach - 1)), min(tall - 1, ceil(cy + reach + 1)) do
		local v = (cy - (y + 0.5)) / reach
		local shrink = cosines[y + 1]
		local half = sqrt(max((1 + 1 / reach) ^ 2 - v * v, 0)) * reach / shrink
		for x = floor(cx - half), ceil(cx + half) do
			local u = (x + 0.5 - cx) * shrink / reach
			local d = sqrt(u * u + v * v)
			local cover = clamp((1 - d) * reach + 0.5, 0, 1)
			if cover > 0 then
				local k = if d > 1 then 1 / d else 1
				local r, g, b = fn(u * k, v * k, sqrt(max(1 - d * d, 0)))
				blend(
					px,
					(y * wide + x % wide) * 4,
					clamp(r, 0, 1) * 255,
					clamp(g, 0, 1) * 255,
					clamp(b, 0, 1) * 255,
					cover
				)
			end
		end
	end
	self.Pause()
end

-- ─── Outlines ───────────────────────────────────────────────────────────────────────

local SUB = 4 -- lines worked out in a row of pixels

function Canvas:_polygon(xs: { number }, ys: { number }, colour: Color3, alpha: number)
	local wide, tall, px = self.Wide, self.Tall, self._px
	local r, g, b = colour.R * 255, colour.G * 255, colour.B * 255
	local value = packed(r, g, b)
	local count = #xs
	local left, right, top, low = math.huge, -math.huge, math.huge, -math.huge
	for i = 1, count do
		left, right = min(left, xs[i]), max(right, xs[i])
		top, low = min(top, ys[i]), max(low, ys[i])
	end
	local x0 = floor(left)
	local across = min(ceil(right) - x0 + 2, wide + 2)
	local cover, steps = table.create(across + 2, 0), table.create(across + 2, 0)
	local hits: { number } = {}
	for y = max(0, floor(top)), min(tall - 1, ceil(low)) do
		local any = false
		for sub = 0, SUB - 1 do
			local line = y + (sub + 0.5) / SUB
			local n = 0
			local j = count
			for i = 1, count do
				local yi, yj = ys[i], ys[j]
				if (yi > line) ~= (yj > line) then
					n += 1
					local x = xs[i] + (line - yi) / (yj - yi) * (xs[j] - xs[i])
					-- Kept in order while they come in: there are rarely more than four.
					local k = n
					while k > 1 and hits[k - 1] > x do
						hits[k] = hits[k - 1]
						k -= 1
					end
					hits[k] = x
				end
				j = i
			end
			for k = 1, n - 1, 2 do
				local from, to = clamp(hits[k] - x0, 0, across), clamp(hits[k + 1] - x0, 0, across)
				if to > from then
					any = true
					local ia, ib = floor(from), floor(to)
					if ia == ib then
						cover[ia + 1] += (to - from) / SUB
					else
						cover[ia + 1] += (ia + 1 - from) / SUB
						cover[ib + 1] += (to - ib) / SUB
						steps[ia + 2] += 1 / SUB
						steps[ib + 1] -= 1 / SUB
					end
				end
			end
		end
		if any then
			local run, row = 0, y * wide
			for i = 1, across + 1 do
				run += steps[i]
				local c = run + cover[i]
				if c > 0.002 then
					local at = (row + (x0 + i - 1) % wide) * 4
					if c * alpha > 0.996 then
						writeu32(px, at, value)
					else
						blend(px, at, r, g, b, min(c, 1) * alpha)
					end
				end
				cover[i], steps[i] = 0, 0
			end
		end
	end
	self.Pause()
end

function Canvas:Fill(points: { number }, colour: Color3, alpha: number?)
	local unit = self.Unit
	local xs, ys = {}, {}
	for i = 1, #points, 2 do
		table.insert(xs, points[i] * unit)
		table.insert(ys, (90 - points[i + 1]) * unit)
	end
	self:_polygon(xs, ys, colour, alpha or 1)
end

function Canvas:Shape(
	az: number,
	el: number,
	points: { number },
	colour: Color3,
	alpha: number?,
	turn: number?,
	size: number?
)
	local unit = self.Unit
	local k = size or 1
	local c, s = cos(rad(turn or 0)) * k, sin(rad(turn or 0)) * k
	local xs, ys = {}, {}
	for i = 1, #points, 2 do
		local x, y = points[i], points[i + 1]
		local to, up = self:At(az, el, x * c - y * s, x * s + y * c)
		table.insert(xs, to * unit)
		table.insert(ys, (90 - up) * unit)
	end
	self:_polygon(xs, ys, colour, alpha or 1)
end

function Canvas:Arc(
	az: number,
	el: number,
	radius: number,
	width: number,
	from: number,
	to: number,
	colour: Color3,
	alpha: number?
)
	local count = clamp(ceil(abs(to - from) * radius / 90), 8, 96)
	local points = {}
	for pass = 0, 1 do
		local r = radius + (if pass == 0 then width / 2 else -width / 2)
		for i = 0, count do
			local a = rad(from + (to - from) * (if pass == 0 then i else count - i) / count)
			table.insert(points, r * cos(a))
			table.insert(points, r * sin(a))
		end
	end
	self:Shape(az, el, points, colour, alpha)
end

function Canvas:Line(points: { number }, width: number, colour: Color3, alpha: number?)
	local wide, tall, unit, px, cosines = self.Wide, self.Tall, self.Unit, self._px, self._cos
	local r, g, b = colour.R * 255, colour.G * 255, colour.B * 255
	local a: number = alpha or 1
	local half = width * unit / 2
	if half < 0.5 then
		a, half = a * half / 0.5, 0.5
	end
	for i = 1, #points - 3, 2 do
		local ax, ay = points[i] * unit, (90 - points[i + 1]) * unit
		local bx, by = points[i + 2] * unit, (90 - points[i + 3]) * unit
		-- One piece is short, so the middle row speaks for all of it.
		local shrink = cosines[clamp(floor((ay + by) / 2), 0, tall - 1) + 1]
		local dx, dy = (bx - ax) * shrink, by - ay
		local long = max(dx * dx + dy * dy, 1e-9)
		local reach = (half + 1) / shrink
		for y = max(0, floor(min(ay, by) - half - 1)), min(tall - 1, ceil(max(ay, by) + half + 1)) do
			local py = y + 0.5 - ay
			-- Only the part of the row near the line.
			local from, to = min(ax, bx) - reach, max(ax, bx) + reach
			if abs(dy) > 1 then
				local slope = sqrt(long) / abs(dy)
				local x = ax + (dx / dy * py) / shrink
				from, to = max(from, x - reach * slope), min(to, x + reach * slope)
			end
			for x = floor(from), ceil(to) do
				local qx = (x + 0.5 - ax) * shrink
				local t = clamp((qx * dx + py * dy) / long, 0, 1)
				local ex, ey = qx - dx * t, py - dy * t
				local cover = clamp(half + 0.5 - sqrt(ex * ex + ey * ey), 0, 1)
				if cover > 0 then
					blend(px, (y * wide + x % wide) * 4, r, g, b, cover * a)
				end
			end
		end
	end
	self.Pause()
end

function Canvas:Stroke(
	az: number,
	el: number,
	long: number,
	width: number,
	turn: number,
	colour: Color3,
	alpha: number,
	seed: number
)
	local wide, tall, unit, px, cosines = self.Wide, self.Tall, self.Unit, self._px, self._cos
	local r, g, b = colour.R * 255, colour.G * 255, colour.B * 255
	local cx, cy = (az % 360) * unit, (90 - el) * unit
	local hl, hw = long * unit / 2, max(width * unit / 2, 0.6)
	local c, s = cos(rad(turn)), sin(rad(turn))
	local high = hl * abs(s) + hw * abs(c)
	for y = max(0, floor(cy - high)), min(tall - 1, ceil(cy + high)) do
		local dy = cy - (y + 0.5)
		local shrink = cosines[y + 1]
		-- |along| <= hl and |across| <= hw, both straight lines in x.
		local from, to = -math.huge, math.huge
		if abs(c) > 0.01 then
			local m, h = -dy * s / c, hl / abs(c)
			from, to = max(from, m - h), min(to, m + h)
		end
		if abs(s) > 0.01 then
			local m, h = dy * c / s, hw / abs(s)
			from, to = max(from, m - h), min(to, m + h)
		end
		for x = floor(cx + from / shrink), ceil(cx + to / shrink) do
			local dx = (x + 0.5 - cx) * shrink
			local along, across = (dx * c + dy * s) / hl, (dy * c - dx * s) / hw
			if along > -1 and along < 1 and across > -1 and across < 1 then
				-- Full where the brush came down, dry and streaky where it left; hairs lighter and darker.
				local hair = noise(across * 4 + seed, seed * 0.37, along * 0.6)
				local ends = clamp((1 - along) * 2.2 + hair * 1.6, 0, 1) * clamp((1 + along) * 9, 0, 1)
				local side = clamp((1 - abs(across)) * 5, 0, 1)
				local a = ends * side * alpha
				if a > 0.01 then
					local tone = hair * 34
					local at = (y * wide + x % wide) * 4
					blend(
						px,
						at,
						clamp(r + tone, 0, 255),
						clamp(g + tone, 0, 255),
						clamp(b + tone, 0, 255),
						a
					)
				end
			end
		end
	end
	self.Pause()
end

-- ─── Lands and mists ────────────────────────────────────────────────────────────────

function Canvas:Ridge(options: any)
	local wide, tall, unit, px = self.Wide, self.Tall, self.Unit, self._px
	local colour, below = options.colour :: Color3, options.below or options.colour :: Color3
	local r1, g1, b1 = colour.R * 255, colour.G * 255, colour.B * 255
	local r2, g2, b2 = below.R * 255, below.G * 255, below.B * 255
	local ink = options.ink or colour
	local r3, g3, b3 = ink.R * 255, ink.G * 255, ink.B * 255
	local line, fade = (options.line or 0) * unit, max((options.fade or 10) * unit, 1)
	local alpha: number = options.alpha or 1
	local top, hang = options.top, options.hang
	local bound = (90 - options.low) * unit
	for x = 0, wide - 1 do
		local e1, e2, e3 =
			(90 - top((x + 1 / 6) / unit)) * unit,
			(90 - top((x + 1 / 2) / unit)) * unit,
			(90 - top((x + 5 / 6) / unit)) * unit
		local from, to
		if hang then
			from, to = 0, min(tall - 1, ceil(max(e1, e2, e3)))
		else
			from, to = max(0, floor(min(e1, e2, e3))), min(tall - 1, floor(bound))
		end
		for y = from, to do
			-- How deep the pixel lies inside, by a third of its width at a time.
			local d1, d2, d3
			if hang then
				d1, d2, d3 = e1 - y, e2 - y, e3 - y
			else
				d1, d2, d3 = y + 1 - e1, y + 1 - e2, y + 1 - e3
			end
			local cover = (clamp(d1, 0, 1) + clamp(d2, 0, 1) + clamp(d3, 0, 1)) / 3 * alpha
			if cover > 0 then
				local deep = (d1 + d2 + d3) / 3
				local u = clamp(deep / fade, 0, 1)
				local r, g, b = r1 + (r2 - r1) * u, g1 + (g2 - g1) * u, b1 + (b2 - b1) * u
				if line > 0 then
					local k = clamp(line - min(d1, d2, d3) + 1, 0, 1)
					r, g, b = r + (r3 - r) * k, g + (g3 - g) * k, b + (b3 - b) * k
				end
				local at = (y * wide + x) * 4
				if cover > 0.996 then
					writeu32(px, at, packed(r, g, b))
				else
					blend(px, at, r, g, b, cover)
				end
			end
		end
		if x % 64 == 0 then
			self.Pause()
		end
	end
end

function Canvas:Field(
	low: number,
	high: number,
	step: number,
	fn: (number, number) -> (number, number, number, number)
)
	local wide, tall, unit, px = self.Wide, self.Tall, self.Unit, self._px
	local net = max(2, floor(step * unit + 0.5))
	while wide % net ~= 0 do
		net -= 1
	end
	local columns = wide // net
	local function line(y: number): { number }
		local values = table.create((columns + 1) * 4, 0)
		for i = 0, columns - 1 do
			local r, g, b, a = fn(i * net / unit, 90 - y / unit)
			local at = i * 4
			values[at + 1], values[at + 2] = clamp(r, 0, 1) * 255, clamp(g, 0, 1) * 255
			values[at + 3], values[at + 4] = clamp(b, 0, 1) * 255, a
		end
		for k = 1, 4 do
			values[columns * 4 + k] = values[k]
		end
		return values
	end
	local first, last = max(0, floor((90 - high) * unit)), min(tall - 1, ceil((90 - low) * unit))
	local above = line(first)
	for y0 = first, last, net do
		local under = line(y0 + net)
		for y = y0, min(y0 + net - 1, last) do
			local v = (y - y0) / net
			for i = 0, columns - 1 do
				local p, q = i * 4, i * 4 + 4
				local a0 = above[p + 4] + (under[p + 4] - above[p + 4]) * v
				local a1 = above[q + 4] + (under[q + 4] - above[q + 4]) * v
				if a0 > 0.004 or a1 > 0.004 then
					local ra, rb =
						above[p + 1] + (under[p + 1] - above[p + 1]) * v,
						above[q + 1] + (under[q + 1] - above[q + 1]) * v
					local ga, gb =
						above[p + 2] + (under[p + 2] - above[p + 2]) * v,
						above[q + 2] + (under[q + 2] - above[q + 2]) * v
					local ba, bb =
						above[p + 3] + (under[p + 3] - above[p + 3]) * v,
						above[q + 3] + (under[q + 3] - above[q + 3]) * v
					local at = (y * wide + i * net) * 4
					for x = 0, net - 1 do
						local u = x / net
						local a = clamp(a0 + (a1 - a0) * u, 0, 1)
						if a > 0.004 then
							blend(
								px,
								at + x * 4,
								ra + (rb - ra) * u,
								ga + (gb - ga) * u,
								ba + (bb - ba) * u,
								a
							)
						end
					end
				end
			end
		end
		above = under
		self.Pause()
	end
end

function Canvas.wave(seed: number, count: number, low: number, high: number): (number) -> number
	-- Around a circle in the noise, so that the end meets the start.
	local reach = count / (2 * math.pi)
	return function(az: number): number
		local a = rad(az)
		local n = noise(cos(a) * reach + seed * 3.17, sin(a) * reach - seed * 1.31, seed * 0.73)
		return low + (high - low) * clamp(n * 1.1 + 0.5, 0, 1)
	end
end

-- ─── The six faces ──────────────────────────────────────────────────────────────────

-- For the pixels of a face: the place on the canvas, once for each pair of sizes.
local maps: { [string]: any } = {}

local function mapOf(side: number, wide: number): any
	local key = side .. "x" .. wide
	if maps[key] then
		return maps[key]
	end
	local tall, unit = wide // 2, wide / 360
	local columns, rows = table.create(side, 0), buffer.create(side * side * 4)
	for x = 0, side - 1 do
		local u = (x + 0.5) / side * 2 - 1
		columns[x + 1] = deg(atan(u)) * unit - 0.5 -- from the middle of the face
	end
	for y = 0, side - 1 do
		local v = 1 - (y + 0.5) / side * 2
		for x = 0, side - 1 do
			local u = (x + 0.5) / side * 2 - 1
			local row = (90 - deg(atan(v / sqrt(1 + u * u)))) * unit - 0.5
			buffer.writef32(rows, (y * side + x) * 4, clamp(row, 0, tall - 1.001))
		end
	end
	maps[key] = { columns = columns, rows = rows }
	return maps[key]
end

-- turned: degrees of azimuth in the middle of the face.
function Canvas:_side(side: number, turned: number): buffer
	local wide, px = self.Wide, self._px
	local map = mapOf(side, wide)
	local columns, rows = map.columns, map.rows
	local out = buffer.create(side * side * 4)
	local shift = turned * self.Unit
	local starts, shares = table.create(side, 0), table.create(side, 0)
	for x = 1, side do
		local at = (columns[x] + shift) % wide
		starts[x], shares[x] = floor(at), at - floor(at)
	end
	for y = 0, side - 1 do
		local line = y * side
		for x = 0, side - 1 do
			local row = buffer.readf32(rows, (line + x) * 4)
			local r0 = floor(row)
			local fy, fx = row - r0, shares[x + 1]
			local x0 = starts[x + 1]
			local x1 = x0 + 1
			if x1 >= wide then
				x1 = 0
			end
			local a, b = (r0 * wide + x0) * 4, (r0 * wide + x1) * 4
			local c, d = a + wide * 4, b + wide * 4
			local wa, wb, wc, wd = (1 - fx) * (1 - fy), fx * (1 - fy), (1 - fx) * fy, fx * fy
			local at = (line + x) * 4
			writeu8(
				out,
				at,
				floor(readu8(px, a) * wa + readu8(px, b) * wb + readu8(px, c) * wc + readu8(px, d) * wd + 0.5)
			)
			writeu8(
				out,
				at + 1,
				floor(
					readu8(px, a + 1) * wa
						+ readu8(px, b + 1) * wb
						+ readu8(px, c + 1) * wc
						+ readu8(px, d + 1) * wd
						+ 0.5
				)
			)
			writeu8(
				out,
				at + 2,
				floor(
					readu8(px, a + 2) * wa
						+ readu8(px, b + 2) * wb
						+ readu8(px, c + 2) * wc
						+ readu8(px, d + 2) * wd
						+ 0.5
				)
			)
			writeu8(out, at + 3, 255)
		end
		if y % 8 == 0 then
			self.Pause()
		end
	end
	return out
end

-- up: 1 overhead, -1 underfoot. Measured in Studio with a sky of compass lines: overhead the top edge of the picture
-- meets the face towards +X, underfoot the one towards -X, and neither is mirrored.
function Canvas:_cap(side: number, up: number): buffer
	local wide, tall, unit, px = self.Wide, self.Tall, self.Unit, self._px
	local out = buffer.create(side * side * 4)
	for y = 0, side - 1 do
		local v = 1 - (y + 0.5) / side * 2
		for x = 0, side - 1 do
			local u = (x + 0.5) / side * 2 - 1
			local flat = sqrt(u * u + v * v)
			local el = up * deg(atan2(1, flat))
			local az = (deg(atan2(u, if up > 0 then -v else v)) - 90) % 360
			local row = clamp((90 - el) * unit - 0.5, 0, tall - 1.001)
			local column = (az * unit - 0.5) % wide
			local r0, x0 = floor(row), floor(column)
			local fy, fx = row - r0, column - x0
			local x1 = (x0 + 1) % wide
			local a, b = (r0 * wide + x0) * 4, (r0 * wide + x1) * 4
			local c, d = a + wide * 4, b + wide * 4
			local at = (y * side + x) * 4
			for k = 0, 2 do
				local above = readu8(px, a + k) * (1 - fx) + readu8(px, b + k) * fx
				local under = readu8(px, c + k) * (1 - fx) + readu8(px, d + k) * fx
				writeu8(out, at + k, floor(above + (under - above) * fy + 0.5))
			end
			writeu8(out, at + 3, 255)
		end
		if y % 4 == 0 then
			self.Pause()
		end
	end
	return out
end

function Canvas:Faces(side: number): { [string]: buffer }
	return {
		Front = self:_side(side, 0),
		Left = self:_side(side, 90), -- the engine shows this one towards +X
		Back = self:_side(side, 180),
		Right = self:_side(side, 270),
		Up = self:_cap(side // 2, 1),
		Down = self:_cap(side // 2, -1),
	}
end

-- The whole picture, for the pictures the tools make.
function Canvas:Pixels(): buffer
	return self._px
end

return Canvas
