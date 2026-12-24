--!native
-- Midnight Sea: no sky but water, at night. The light comes from BELOW, as if somebody had left a lamp on at the bottom of the
-- sea: everything here is bright on its underside and dark on top, and far things stand with their feet in the glow.
--
-- Where what stands (azimuth): 0 five whales that sleep standing up, 23 the octopus with eight socks, 52 the town of sea shells, 76
-- two crabs with a sofa, 97 the wreck with its washing, 122 the teacup somebody moves into, 143 the kelp wood, 180 the squid with
-- the newspaper, 209 the cave, 221 the submarine and (240) the sign, over them jellyfish on two lines, 277 the skeleton with the
-- swing, 309 the eel, over it the shoal, 326 the chimneys. Above 34 only soft and dark shapes: a hull with a fishing line (32), rays,
-- whales; below -18 the sea floor from above: the town along its streets (52), gardens in circles, a trench that glows, a ray (350).
-- Whoever looks twice: one fish of the shoal has lost the others, and the eyes in the cave (209) have a very small owner.

local Brushes = require(script.Parent.Parent.Brushes)

local sin, cos, rad, deg, abs, sqrt, floor, ceil, clamp, max, min, pi, atan2, noise =
	math.sin,
	math.cos,
	math.rad,
	math.deg,
	math.abs,
	math.sqrt,
	math.floor,
	math.ceil,
	math.clamp,
	math.max,
	math.min,
	math.pi,
	math.atan2,
	math.noise

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

type Tones = { Color3 } -- in the light (below), half, in the dark (above)

local AQUA, PINK, LIME, LAMP = rgb(0x6CFFE2), rgb(0xFF8AD2), rgb(0xD2FF7A), rgb(0xFFD66E)
local WHITE, INK, NIGHT = rgb(0xF4FFFA), rgb(0x061730), rgb(0x04152E)
-- What the water makes of things far away.
local HAZE = rgb(0x1489A4)

local BONE: Tones = { rgb(0xE6FFF0), rgb(0xA9D8D2), rgb(0x5F96A8) }
local CREAM: Tones = { rgb(0xFFF8DE), rgb(0xE9D9BE), rgb(0xA08FA4) }
local ROSE: Tones = { rgb(0xFFC2E2), rgb(0xF07EBC), rgb(0x9A4596) }
local LILAC: Tones = { rgb(0xDCC4FF), rgb(0xA383E8), rgb(0x5A47A8) }
local SAND: Tones = { rgb(0xFFE7A6), rgb(0xE8B26C), rgb(0x94627A) }
local SEA: Tones = { rgb(0x9DF6E4), rgb(0x3FB6BC), rgb(0x1D668E) }
local RED: Tones = { rgb(0xFF9AA0), rgb(0xE04C6A), rgb(0x8A2A5C) }
local WOOD: Tones = { rgb(0xD9A27C), rgb(0x9A6458), rgb(0x553650) }
local ROCK: Tones = { rgb(0x3C9FB0), rgb(0x1D6485), rgb(0x0E3A5E) }
local LEAF: Tones = { rgb(0x7CE8A4), rgb(0x2C9C86), rgb(0x12566A) }

local function smooth(from: number, to: number, x: number): number
	local u = clamp((x - from) / (to - from), 0, 1)
	return u * u * (3 - 2 * u)
end

local function apart(one: number, two: number): number
	return (one - two + 180) % 360 - 180
end

-- The same number for the same place, 0 to 1.
local function luck(a: number, b: number): number
	local v = sin(a * 12.9898 + b * 78.233) * 43758.5453
	return v - floor(v)
end

-- A smooth line through points { x, y, ... }; closed: an outline without corners.
local function spline(list: { number }, steps: number, closed: boolean?): { number }
	local n = #list // 2
	local out = {}
	local function at(i: number): (number, number)
		local k = if closed then (i - 1) % n + 1 else clamp(i, 1, n)
		return list[k * 2 - 1], list[k * 2]
	end
	for i = 1, if closed then n else n - 1 do
		local ax, ay = at(i - 1)
		local bx, by = at(i)
		local cx, cy = at(i + 1)
		local dx, dy = at(i + 2)
		for k = 0, steps - 1 do
			local t = k / steps
			local t2, t3 = t * t, t * t * t
			local a, b, c, d = -t + 2 * t2 - t3, 2 - 5 * t2 + 3 * t3, t + 4 * t2 - 3 * t3, t3 - t2
			table.insert(out, (a * ax + b * bx + c * cx + d * dx) / 2)
			table.insert(out, (a * ay + b * by + c * cy + d * dy) / 2)
		end
	end
	if not closed then
		table.insert(out, list[n * 2 - 1])
		table.insert(out, list[n * 2])
	end
	return out
end

-- A smooth line through { x, y, x, y ... } with x growing.
local function curve(list: { number }): (number) -> number
	local n = #list // 2
	return function(x: number): number
		local i = 1
		while i < n - 1 and x > list[i * 2 + 1] do
			i += 1
		end
		local x0, y0, x1, y1 = list[i * 2 - 1], list[i * 2], list[i * 2 + 1], list[i * 2 + 2]
		local long = x1 - x0
		local t = clamp((x - x0) / long, 0, 1)
		local straight = (y1 - y0) / long
		local before = if i > 1 then (y1 - list[i * 2 - 2]) / (x1 - list[i * 2 - 3]) else straight
		local after = if i < n - 1 then (list[i * 2 + 4] - y0) / (list[i * 2 + 3] - x0) else straight
		local t2, t3 = t * t, t * t * t
		return (2 * t3 - 3 * t2 + 1) * y0
			+ (t3 - 2 * t2 + t) * before * long
			+ (3 * t2 - 2 * t3) * y1
			+ (t3 - t2) * after * long
	end
end

-- The outline of something long and round: its middle line, and half its width at a share of the way.
local function hose(line: { number }, wide: (number) -> number): { number }
	local n = #line // 2
	local out, back = {}, {}
	for i = 1, n do
		local p, q = max(i - 1, 1), min(i + 1, n)
		local dx, dy = line[q * 2 - 1] - line[p * 2 - 1], line[q * 2] - line[p * 2]
		local long = max(sqrt(dx * dx + dy * dy), 1e-6)
		local w = wide((i - 1) / (n - 1))
		local x, y = line[i * 2 - 1], line[i * 2]
		table.insert(out, x - dy / long * w)
		table.insert(out, y + dx / long * w)
		table.insert(back, 1, y - dx / long * w)
		table.insert(back, 1, x + dy / long * w)
	end
	table.move(back, 1, #back, #out + 1, out)
	return out
end

local function rounded(x0: number, y0: number, x1: number, y1: number, r: number): { number }
	local list = {}
	for i, q in { { x1 - r, y0 + r }, { x1 - r, y1 - r }, { x0 + r, y1 - r }, { x0 + r, y0 + r } } do
		for k = 0, 4 do
			local a = rad(-180 + 90 * i + 22.5 * k)
			table.insert(list, q[1] + r * cos(a))
			table.insert(list, q[2] + r * sin(a))
		end
	end
	return list
end

-- ─── The water ──────────────────────────────────────────────────────────────────────

local WATER = {
	{ -90, rgb(0x0B3A5C) },
	{ -16, rgb(0x1C8CA0) },
	{ -5, rgb(0x45D2C6) },
	{ 0, rgb(0x34BFC0) },
	{ 5, rgb(0x1A9DB2) },
	{ 11, rgb(0x107C9A) },
	{ 19, rgb(0x0B5B7E) },
	{ 28, rgb(0x094062) },
	{ 40, rgb(0x072E50) },
	{ 56, rgb(0x062344) },
	{ 72, rgb(0x072846) },
	{ 90, rgb(0x0A3354) },
}

local function water(): { any }
	local parts = {}
	for i, name in { "R", "G", "B" } do
		local list = {}
		for _, s in WATER do
			table.insert(list, s[1] :: any)
			table.insert(list, (s[2] :: any)[name])
		end
		parts[i] = curve(list)
	end
	local stops = {}
	for el = -90, 90, 1.5 do
		table.insert(stops, {
			el,
			Color3.new(clamp(parts[1](el), 0, 1), clamp(parts[2](el), 0, 1), clamp(parts[3](el), 0, 1)),
		})
	end
	return stops
end

-- Rays that rise from the sea floor in five fans.
local FANS = { 34, 118, 206, 252, 334 }

local function rays(c: any)
	c:Field(-14, 58, 1, function(az, el)
		local light = 0
		for i, middle in FANS do
			local off = apart(az, middle)
			if abs(off) < 46 then
				local way = atan2(off * cos(rad(el)), el + 24)
				local n = noise(way * 9, i * 7.3, 0.4) + 0.5 * noise(way * 23, i * 3.1, 2.7)
				light += smooth(0.02, 0.55, n) * smooth(46, 8, abs(off))
			end
		end
		return 0.5, 1, 0.9, min(light, 1) * 0.36 * smooth(56, 2, el)
	end)
end

-- The surface, far above: a wide net of light, and broad paler water where something dark is to be seen in front of it.
local function surface(c: any, pale: { { number } })
	local list = {}
	for _, s in pale do
		local x, y, z = Brushes.way(s[1], s[2])
		table.insert(list, { x, y, z, 1 - cos(rad(s[3])), s[4] })
	end
	c:Field(20, 90, 1.4, function(az, el)
		local x, y, z = Brushes.way(az, el)
		local light = 0
		for _, s in list do
			local d = 1 - (x * s[1] + y * s[2] + z * s[3])
			if d < s[4] then
				local u = 1 - d / s[4]
				light = max(light, u * u * (3 - 2 * u) * s[5])
			end
		end
		return 0.1, 0.42, 0.56, light
	end)
	-- The net: bright where two of its meshes meet.
	c:Field(42, 90, 0.7, function(az, el)
		local x, y, z = Brushes.way(az, el)
		local u, v = x / y * 5.2, z / y * 5.2
		u, v = u + noise(u * 0.5, v * 0.5, 3.1) * 1.3, v + noise(u * 0.5, v * 0.5, 7.7) * 1.3
		local iu, iv = floor(u), floor(v)
		local one, two = 9, 9
		for i = iu - 1, iu + 1 do
			for j = iv - 1, iv + 1 do
				local dx, dy = i + luck(i, j) - u, j + luck(j + 40, i) - v
				local d = dx * dx + dy * dy
				if d < one then
					one, two = d, one
				elseif d < two then
					two = d
				end
			end
		end
		local near = 1 - clamp((sqrt(two) - sqrt(one)) * 1.7, 0, 1)
		-- It comes and goes, or it would be a window of glass.
		local here = clamp(0.55 + noise(u * 0.4 + 9, v * 0.4, 2.2) * 1.5, 0.08, 1)
		return 0.2, 0.66, 0.76, near ^ 2.2 * 0.34 * here * smooth(44, 78, el)
	end)
end

-- ─── A pen for one thing ────────────────────────────────────────────────────────────

-- Everything it draws stands on (az, el); x and y are degrees times size. far: 0 near to 1 lost in the water. What stands in
-- p.part(fn) is drawn twice: first all of it a little larger and dark, which is its edge, then in colours.
local function pen(c: any, az: number, el: number, size: number, far: number, more: any?): any
	local set = more or {}
	local dark = false
	local grow = (set.edge or 0.17) / size
	local turn, flip = set.turn or 0, if set.flip then -1 else 1
	local co, si = cos(rad(turn)) * size, sin(rad(turn)) * size
	local haze = set.haze or HAZE
	local p: any = { c = c, Size = size, Far = far }
	local ink = INK:Lerp(haze, far * 0.9)
	local function tone(colour: Color3): Color3
		return colour:Lerp(haze, far)
	end
	local function place(x: number, y: number): (number, number)
		x *= flip
		return c:At(az, el, x * co - y * si, x * si + y * co)
	end
	local function oval(
		x: number,
		y: number,
		rx: number,
		ry: number,
		colour: Color3,
		alpha: number?,
		angle: number?,
		soft: number?
	)
		local a, e = place(x, y)
		c:Oval(a, e, rx * size, ry * size, colour, alpha, soft, turn + (angle or 0) * flip)
	end
	local function line(points: { number }, width: number, colour: Color3, alpha: number?)
		local list = {}
		for i = 1, #points, 2 do
			local a, e = place(points[i], points[i + 1])
			table.insert(list, a)
			table.insert(list, e)
		end
		c:Line(list, width * size, colour, alpha)
	end
	local function shape(points: { number }, colour: Color3, alpha: number?)
		local list = points
		if flip < 0 then
			list = {}
			for i = 1, #points, 2 do
				table.insert(list, -points[i])
				table.insert(list, points[i + 1])
			end
		end
		c:Shape(az, el, list, colour, alpha, turn, size)
	end
	p.place, p.tone = place, tone
	function p.part(fn: () -> ())
		dark = true
		fn()
		dark = false
		fn()
	end
	function p.oval(x: number, y: number, rx: number, ry: number, colour: Color3, angle: number?)
		if dark then
			oval(x, y, rx + grow, ry + grow, ink, 1, angle)
		else
			oval(x, y, rx, ry, tone(colour), 1, angle)
		end
	end
	function p.poly(points: { number }, colour: Color3)
		if dark then
			local ring = table.clone(points)
			table.insert(ring, points[1])
			table.insert(ring, points[2])
			line(ring, grow * 2, ink)
		else
			shape(points, tone(colour))
		end
	end
	function p.rod(points: { number }, width: number, colour: Color3)
		if dark then
			line(points, width + grow * 2, ink)
		else
			line(points, width, tone(colour))
		end
	end
	-- Only in colours: what is painted on.
	function p.dot(
		x: number,
		y: number,
		rx: number,
		ry: number,
		colour: Color3,
		alpha: number?,
		angle: number?,
		soft: number?
	)
		if not dark then
			oval(x, y, rx, ry, tone(colour), alpha, angle, soft)
		end
	end
	function p.flat(points: { number }, colour: Color3, alpha: number?)
		if not dark then
			shape(points, tone(colour), alpha)
		end
	end
	function p.line(points: { number }, width: number, colour: Color3, alpha: number?)
		if not dark then
			line(points, width, tone(colour), alpha)
		end
	end
	function p.arc(
		x: number,
		y: number,
		r: number,
		width: number,
		from: number,
		to: number,
		colour: Color3,
		alpha: number?
	)
		local list = {}
		local count = max(6, ceil(abs(to - from) / 14))
		for k = 0, count do
			local a = rad(from + (to - from) * k / count)
			table.insert(list, x + r * cos(a))
			table.insert(list, y + r * sin(a))
		end
		p.line(list, width, colour, alpha)
	end
	function p.glow(x: number, y: number, r: number, colour: Color3, alpha: number, add: boolean?)
		if not dark then
			local a, e = place(x, y)
			c:Glow(a, e, r * size, r * size, colour, alpha, add)
		end
	end
	-- Round and solid, the light from below.
	function p.lump(x: number, y: number, rx: number, ry: number, of: Tones, angle: number?)
		p.oval(x, y, rx, ry, of[3], angle)
		p.dot(x, y - ry * 0.1, rx * 0.95, ry * 0.88, of[2], 1, angle)
		p.dot(x + rx * 0.04, y - ry * 0.5, rx * 0.66, ry * 0.4, of[1], 0.9, angle)
	end
	-- An outline and its lit underside: the same outline drawn smaller towards (x, y), a place on its upper edge.
	function p.body(points: { number }, of: Tones, x: number, y: number, share: number?)
		p.poly(points, of[1])
		if not dark then
			for pass = 1, 2 do
				local k = if pass == 1 then share or 0.9 else 1 - (1 - (share or 0.9)) * 3.4
				local list = {}
				for i = 1, #points, 2 do
					table.insert(list, x + (points[i] - x) * k)
					table.insert(list, y + (points[i + 1] - y) * k)
				end
				shape(list, tone(of[pass + 1]))
			end
		end
	end
	-- A light, with its halo.
	function p.lamp(x: number, y: number, r: number, colour: Color3, strong: number?)
		if dark then
			return
		end
		local s = (strong or 1) * (1 - far * 0.45)
		local a, e = place(x, y)
		local q = max(r * size, 0.17)
		c:Glow(a, e, q * 7, q * 7, colour, 0.34 * s, true)
		c:Glow(a, e, q * 3, q * 3, colour, 0.75 * s)
		c:Disc(a, e, q, colour)
		c:Disc(a, e, q * 0.58, colour:Lerp(WHITE, 0.75))
	end
	return p
end

-- ─── Small lights and bubbles ───────────────────────────────────────────────────────

local function lamp(c: any, az: number, el: number, r: number, colour: Color3, strong: number)
	c:Glow(az, el, r * 7, r * 7, colour, 0.34 * strong, true)
	c:Glow(az, el, r * 3, r * 3, colour, 0.7 * strong)
	c:Disc(az, el, r, colour:Lerp(WHITE, 0.35), strong)
end

local function bubble(c: any, az: number, el: number, r: number, alpha: number)
	c:Disc(az, el, r, rgb(0x8AF6EA), 0.13 * alpha)
	if r > 0.32 then
		c:Arc(az, el, r, max(r * 0.12, 0.13), 0, 360, rgb(0x9FF4EC), 0.42 * alpha)
		c:Arc(az, el, r * 0.7, max(r * 0.2, 0.16), 215, 300, WHITE, 0.85 * alpha)
	else
		c:Disc(az, el, r, rgb(0x9FF4EC), 0.6 * alpha)
	end
end

-- A chain of them, larger the higher they are.
local function chain(c: any, az: number, from: number, to: number, count: number, size: number, seed: number)
	for i = 1, count do
		local t = (i - 0.5 + 0.5 * (luck(seed, i) - 0.5)) / count
		local el = from + (to - from) * t
		local r = size * (0.35 + 0.9 * t) * (0.55 + 0.8 * luck(seed, i + 40))
		local x = (sin(t * 7 + seed) * 1.1 + 1.6 * (luck(seed, i + 80) - 0.5)) * (0.35 + t)
		bubble(c, az + x / cos(rad(el)), el, r, 0.55 + 0.45 * luck(seed, i + 20))
	end
end

local function drift(c: any)
	local from, to = sin(rad(-14)), sin(rad(74))
	for i = 1, 300 do
		local el = deg(math.asin(from + (to - from) * ((i - 0.5) / 300) ^ 1.25))
		local az = i * 137.508
		local r = 0.08 + 0.13 * luck(i, 3) ^ 2
		local tint = luck(i, 4)
		local colour = if tint < 0.7 then AQUA elseif tint < 0.85 then PINK else LIME
		local calm = 1 - 0.45 * smooth(24, 60, el)
		if i % 6 == 0 then
			c:Glow(az, el, 1.3, 1.3, colour, 0.36 * calm, true)
			c:Disc(az, el, 0.2, colour:Lerp(WHITE, 0.5), calm)
		else
			c:Disc(az, el, r, colour, (0.25 + 0.4 * luck(i, 5)) * calm)
		end
	end
end

-- ─── Corals ─────────────────────────────────────────────────────────────────────────

-- A bush that forks; its tips glow.
local function coral(
	p: any,
	x: number,
	y: number,
	high: number,
	of: Tones,
	tip: Color3,
	depth: number,
	seed: number,
	spread: number?,
	strong: number?
)
	local rods, tips = {}, {}
	local function grow(x0: number, y0: number, way: number, long: number, left: number, s: number)
		local bend = way + (luck(s, 1) - 0.5) * 22
		local x1, y1 = x0 + long * cos(rad(way)) * 0.5, y0 + long * sin(rad(way)) * 0.5
		local x2, y2 = x1 + long * cos(rad(bend)) * 0.5, y1 + long * sin(rad(bend)) * 0.5
		table.insert(rods, { { x0, y0, x1, y1, x2, y2 }, left } :: any)
		if left == 0 then
			table.insert(tips, { x2, y2 })
			return
		end
		local count = if luck(s, 2) > 0.62 then 3 else 2
		for k = 1, count do
			local open = (spread or 27) * (0.8 + 0.5 * luck(s, k + 3))
			local off = if count == 3 then (k - 2) * open else (k - 1.5) * 2 * open * 0.8
			grow(
				x2,
				y2,
				bend + off + (90 - bend) * 0.18,
				long * (0.66 + 0.2 * luck(s, k + 7)),
				left - 1,
				s * 2.3 + k * 1.7
			)
		end
	end
	grow(x, y, 90, high * 0.38, depth, seed)
	local thick = high * 0.036
	p.part(function()
		for _, r in rods do
			p.rod(r[1], thick * (0.8 + 0.9 * (r[2] :: any)), of[2])
		end
	end)
	for _, r in rods do
		p.line(r[1], thick * (0.8 + 0.9 * (r[2] :: any)) * 0.4, of[1], 0.75)
	end
	for _, t in tips do
		p.lamp(t[1], t[2], thick * 0.85, tip, strong or 0.8)
	end
end

-- A tube or two of sponge, dark within.
local function sponge(p: any, x: number, y: number, s: number, of: Tones)
	for i, q in { { -0.9, 1.9, 0.55 }, { 0.85, 2.3, 0.6 }, { 0, 3.1, 0.7 } } do
		p.part(function()
			p.poly({
				x + (q[1] - q[3] * 0.62) * s,
				y,
				x + (q[1] + q[3] * 0.62) * s,
				y,
				x + (q[1] * 1.2 + q[3]) * s,
				y + q[2] * s,
				x + (q[1] * 1.2 - q[3]) * s,
				y + q[2] * s,
			}, of[2])
			p.oval(x + q[1] * 1.2 * s, y + q[2] * s, q[3] * s, q[3] * 0.42 * s, of[1])
		end)
		p.dot(x + q[1] * 1.2 * s, y + q[2] * s, q[3] * 0.66 * s, q[3] * 0.24 * s, of[3])
		p.dot(x + q[1] * s, y + 0.35 * s, q[3] * 0.4 * s, 0.3 * s, of[1], 0.6 + i * 0.05)
	end
end

local function boulder(p: any, x: number, y: number, r: number, of: Tones?)
	local s = floor(x * 3 + y * 7)
	local list = {}
	for k = 0, 8 do
		local a = rad(180 - k * 22.5)
		local q = r * (0.85 + 0.3 * luck(s, k))
		table.insert(list, x + q * cos(a) * 1.25)
		table.insert(list, y + q * sin(a) * 0.85)
	end
	table.insert(list, x + r * 0.9)
	table.insert(list, y - r * 0.4)
	table.insert(list, x - r * 0.9)
	table.insert(list, y - r * 0.4)
	local outline = spline(list, 3, true)
	p.part(function()
		p.body(outline, of or ROCK, x, y + r * 0.8, 0.88)
	end)
end

-- ─── The whales ─────────────────────────────────────────────────────────────────────

local WHALE = spline({
	0.2,
	30.6,
	3.3,
	29.6,
	4.9,
	26.4,
	5.3,
	20,
	4.6,
	12.6,
	2.7,
	6.2,
	1.2,
	2.4,
	3,
	0.4,
	6,
	-0.6,
	6.4,
	-1.9,
	2.8,
	-1.7,
	0,
	-0.5,
	-2.8,
	-1.7,
	-6.4,
	-1.9,
	-6,
	-0.6,
	-3,
	0.4,
	-1.2,
	2.4,
	-3,
	6.2,
	-4.9,
	12.6,
	-5.4,
	20,
	-4.9,
	26.4,
	-3,
	29.6,
}, 4, true)
local BELLY =
	spline({ 4.7, 22.4, 5, 19, 4.3, 12.8, 2.6, 7, 1.2, 3.2, 0.9, 7, 1.1, 13, 0.7, 17.4, 1.7, 20.6 }, 4, true)
local CAP = spline({
	4.4,
	28,
	3.6,
	31.4,
	0.6,
	34.4,
	-3.8,
	34.8,
	-7.4,
	32,
	-8.7,
	28.4,
	-7.6,
	28,
	-6,
	30.2,
	-4.6,
	29.6,
	-4.3,
	28,
}, 4, true)
local HIDE: Tones = { rgb(0x6FC4D6), rgb(0x2F7CA6), rgb(0x1C4F7E) }

local function whale(
	c: any,
	az: number,
	el: number,
	size: number,
	far: number,
	cap: Tones,
	flip: boolean,
	turn: number
)
	local p = pen(c, az, el, size, far, { flip = flip, turn = turn, edge = 0.2 })
	p.part(function()
		p.poly(WHALE, HIDE[2])
	end)
	-- Its back is dark, its tail stands in the light.
	p.flat(
		spline({
			-2.6,
			29,
			-4.7,
			26,
			-5.2,
			20,
			-4.7,
			12.8,
			-2.8,
			6.4,
			-1.4,
			3.6,
			-2,
			8,
			-3,
			14,
			-3.2,
			21,
			-2.4,
			26,
		}, 3, true),
		HIDE[3],
		0.85
	)
	p.flat(BELLY, rgb(0xD2FFF2), 0.92)
	for k = 0, 3 do
		local x = 1.7 + k * 0.85
		p.line({ x + 0.2, 19.4 - k * 0.2, x + 0.3, 13, x * 0.62 + 0.3, 7.6 + k * 0.6 }, 0.17, HIDE[2], 0.6)
	end
	p.line({ -5.6, -1.4, -2.6, -1.1, 0, 0.1, 2.6, -1.1, 5.6, -1.4 }, 0.5, HIDE[1], 0.85)
	-- It sleeps, and it dreams something good.
	p.line(spline({ 5, 23.4, 3.4, 21.6, 1.4, 21.2, 0.2, 22.2 }, 4), 0.34, INK, 0.85)
	p.arc(0.4, 24.4, 0.95, 0.34, 200, 340, INK)
	p.dot(1.6, 22.7, 0.7, 0.42, PINK, 0.5)
	p.part(function()
		p.poly(
			spline({ -1.4, 17.4, 0.4, 17.2, 0.6, 13.4, -1.4, 9.8, -3.4, 8.8, -3.2, 12.6 }, 4, true),
			HIDE[2]
		)
	end)
	p.line({ 0.3, 13.2, -1.4, 10.2, -3, 9.3 }, 0.42, HIDE[1], 0.8)
	for k = 1, 9 do -- small lights on its back, like stars
		p.dot(-4.2 + 1.9 * luck(k, 61), 8 + 18 * luck(k, 62), 0.2, 0.2, AQUA, 0.9)
	end
	p.part(function()
		p.poly(CAP, cap[2])
	end)
	for k = 0, 3 do
		local t = k / 3.2
		local x, y = 1.8 - 7.6 * t, 32.6 + 1.6 * sin(t * 2.6) - 3 * t * t
		p.line({ x + 0.4, y + 1.5 - t, x - 0.5, y - 1.4 + t }, 0.95, cap[1], 0.95)
	end
	p.part(function()
		for k = 0, 5 do
			p.lump(-4.6 + 1.85 * k, 28.2 + 0.35 * sin(k * 0.63), 1.15, 0.95, CREAM)
		end
	end)
	p.part(function()
		p.oval(-8.3, 27.2, 1.35, 1.35, cap[1])
	end)
	p.lamp(-8.3, 27.2, 1.05, cap[1], 0.85)
end

local function whales(c: any)
	local YELLOW: Tones = { rgb(0xFFF0B4), rgb(0xFFC46A), rgb(0x9A6458) }
	whale(c, -19, 1.5, 0.56, 0.52, SEA, false, 3)
	whale(c, 20.5, 2, 0.6, 0.5, ROSE, true, -2)
	whale(c, 9.6, 0.6, 0.78, 0.28, YELLOW, true, -3)
	whale(c, -10.6, 0.2, 0.72, 0.26, LILAC, false, 4)
	whale(c, -0.4, -1.4, 0.98, 0.06, ROSE, false, 1)
end

-- ─── The town of shells ─────────────────────────────────────────────────────────────

local GOLD = rgb(0xFFB648)

local function door(p: any, x: number, y: number, r: number)
	p.glow(x, y, r * 4.4, LAMP, 0.4, true)
	p.part(function()
		p.oval(x, y, r * 1.3, r * 1.3, CREAM[2])
	end)
	p.dot(x, y, r, r, GOLD)
	p.dot(x, y - r * 0.12, r * 0.78, r * 0.78, rgb(0xFFEFA8))
	p.line({ x, y + r * 0.9, x, y - r * 0.9 }, r * 0.14, WOOD[2], 0.8)
	p.dot(x + r * 0.3, y, r * 0.12, r * 0.12, WOOD[2])
end

local function pane(p: any, x: number, y: number, r: number)
	p.glow(x, y, r * 4.5, LAMP, 0.42, true)
	p.dot(x, y, r * 1.35, r * 1.35, INK, 0.55)
	p.dot(x, y, r, r, rgb(0xFFE48A))
end

-- A tall shell that winds up to a point.
local function turret(p: any, x: number, y: number, w: number, h: number, of: Tones, count: number)
	p.part(function()
		p.oval(x + w * 0.05, y + h, w * 0.12, w * 0.24, of[1])
		for i = count - 1, 0, -1 do
			local t = i / count
			local half = w * (1 - t) ^ 0.82
			local step = h / count
			local cy = y + h * (1 - (1 - t) ^ 1.25) * 0.98 + step * 0.4
			p.lump(x + w * 0.06 * sin(i * 2), cy, half, max(step * 0.72, half * 0.44), of, -9)
			if i % 2 == 0 then
				p.dot(x - half * 0.45, cy + step * 0.1, half * 0.16, half * 0.11, CREAM[1], 0.7)
				p.dot(x + half * 0.2, cy + step * 0.16, half * 0.16, half * 0.11, CREAM[1], 0.7)
			end
		end
	end)
end

local function snail(p: any, x: number, y: number, r: number, of: Tones, way: number)
	p.part(function()
		p.poly(
			spline({
				x + way * r * 0.3,
				y - r * 0.9,
				x + way * r * 1.4,
				y - r * 0.95,
				x + way * r * 1.55,
				y - r * 0.2,
				x + way * r * 0.7,
				y + r * 0.4,
			}, 4, true),
			of[2]
		)
		p.lump(x, y, r, r, of)
	end)
	local list = {}
	for k = 0, 42 do
		local t = k / 42
		local a = rad(-50 + 860 * t)
		local q = r * (0.96 - 0.9 * t)
		table.insert(list, x + way * q * cos(a))
		table.insert(list, y + q * sin(a))
	end
	p.line(list, r * 0.1, of[3])
	for k = 0, 8 do
		local a = rad(40 + k * 32)
		p.line(
			{ x + r * 0.76 * cos(a), y + r * 0.76 * sin(a), x + r * 0.93 * cos(a), y + r * 0.93 * sin(a) },
			r * 0.09,
			of[1],
			0.75
		)
	end
end

local function scallop(p: any, x: number, y: number, r: number, of: Tones)
	local list = { x - r * 0.3, y, x + r * 0.3, y }
	for k = 0, 48 do
		local a = rad(8 + 164 * k / 48)
		local q = r * (1 + 0.045 * abs(sin(k / 48 * pi * 8)))
		table.insert(list, x + q * cos(a) * 1.02)
		table.insert(list, y + q * sin(a) * 1.08)
	end
	p.part(function()
		p.poly(rounded(x - r * 0.5, y - r * 0.1, x + r * 0.5, y + r * 0.16, r * 0.06), of[2])
		p.poly(list, of[2])
	end)
	for k = 1, 7 do
		local a = rad(8 + 164 * k / 8)
		p.line(
			{ x + r * 0.12 * cos(a), y + r * 0.1, x + r * 0.98 * cos(a), y + r * 1.04 * sin(a) },
			r * 0.05,
			of[3],
			0.8
		)
	end
	for k = 0, 7 do
		local a = rad(8 + 164 * (k + 0.5) / 8)
		p.line(
			{ x + r * 0.3 * cos(a), y + r * 0.3 * sin(a), x + r * 0.7 * cos(a), y + r * 0.74 * sin(a) },
			r * 0.07,
			of[1],
			0.55
		)
	end
	p.arc(x, y, r * 0.86, r * 0.05, 14, 166, of[1], 0.55)
end

-- Steps from (x0, y0) down to (x1, y1).
local function stairs(p: any, x0: number, y0: number, x1: number, y1: number, count: number, w: number)
	p.part(function()
		for k = 0, count do
			local t = k / count
			local x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
			local h = abs(y1 - y0) / count
			local half = w * (0.7 + 0.45 * t)
			p.poly(
				{ x - half, y - h * 0.95, x + half, y - h * 0.95, x + half, y, x - half, y },
				rgb(0x7FA9B4)
			)
		end
	end)
	for k = 0, count do
		local t = k / count
		local x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
		local half = w * (0.7 + 0.45 * t)
		p.line({ x - half * 0.86, y - 0.12, x + half * 0.86, y - 0.12 }, 0.26, CREAM[1])
	end
end

-- Lights on a string that hangs from (x0, y0) to (x1, y1).
local LIGHTS = { LAMP, PINK, AQUA, LIME }

local function garland(
	p: any,
	x0: number,
	y0: number,
	x1: number,
	y1: number,
	sag: number,
	count: number,
	r: number,
	first: number
)
	local list = {}
	for k = 0, 14 do
		local t = k / 14
		table.insert(list, x0 + (x1 - x0) * t)
		table.insert(list, y0 + (y1 - y0) * t - sag * 4 * t * (1 - t))
	end
	p.line(list, 0.16 / p.Size, INK, 0.8)
	for k = 1, count do
		local t = (k - 0.5) / count
		p.lamp(
			x0 + (x1 - x0) * t,
			y0 + (y1 - y0) * t - sag * 4 * t * (1 - t) - r * 1.1,
			r,
			LIGHTS[(k + first) % 4 + 1]
		)
	end
end

local function town(c: any)
	c:Glow(52, -2, 27, 13, LAMP, 0.32)
	local q = pen(c, 52, -5, 0.86, 0.38)
	turret(q, -16.4, 2, 3.4, 15, LILAC, 7)
	snail(q, 17.4, 5, 3.8, SEA, -1)
	turret(q, 3, 4, 3.8, 20, SEA, 8)
	turret(q, -5.4, 4, 3, 13, ROSE, 6)
	pane(q, -16.4, 5.6, 0.8)
	pane(q, -16.2, 10, 0.55)
	pane(q, 16.4, 3.8, 0.8)
	pane(q, 3.2, 14, 0.72)
	pane(q, 3.2, 18.6, 0.5)
	pane(q, -5.2, 12.4, 0.6)
	local p = pen(c, 52, -8.6, 1.06, 0)
	-- The rock they live on: three terraces, each with a lit edge.
	local STONE: Tones = { rgb(0x8FD0D2), rgb(0x3D7FA0), rgb(0x27557F) }
	p.part(function()
		p.poly(
			spline({ -13, -1, -12, 3, -8.4, 5.4, -3, 5.8, 1, 5.2, 5, 7.4, 10, 7, 13, 3.6, 14, -1 }, 4),
			STONE[3]
		)
	end)
	p.line(
		spline({ -11.6, 3, -8.4, 4.9, -3, 5.3, 1, 4.7, 5, 6.9, 10, 6.5, 12.6, 3.4 }, 4),
		0.34,
		STONE[1],
		0.7
	)
	turret(p, -10.4, 4, 4, 16, ROSE, 7)
	snail(p, 7.6, 11, 4.7, SAND, -1)
	scallop(p, -2.4, 5, 5, SEA)
	door(p, -10.4, 5.9, 1.4)
	pane(p, -10.2, 10.9, 0.72)
	pane(p, -10.4, 14.5, 0.52)
	door(p, -2.4, 6.6, 1.5)
	pane(p, -4.6, 8.6, 0.55)
	pane(p, -0.2, 8.6, 0.55)
	door(p, 3.6, 8, 1.4)
	pane(p, 8.4, 11.2, 0.8)
	p.part(function()
		p.poly(
			spline({
				-20,
				-2,
				-18.4,
				1,
				-13,
				2,
				-9,
				1.4,
				-5,
				2.4,
				0,
				1.8,
				5,
				2.8,
				10,
				1.6,
				15,
				2,
				19,
				0.6,
				20.6,
				-2,
			}, 4),
			STONE[2]
		)
	end)
	p.line(
		spline({ -18.2, 0.6, -13, 1.5, -9, 0.9, -5, 1.9, 0, 1.3, 5, 2.3, 10, 1.1, 15, 1.5, 18.6, 0.2 }, 4),
		0.36,
		STONE[1],
		0.85
	)
	for k = 1, 16 do -- its stones
		p.dot(
			-17 + 34 * luck(k, 91),
			-1.3 + 1.7 * luck(k, 92),
			0.7,
			0.3,
			if k % 2 == 0 then STONE[3] else STONE[1],
			0.5
		)
	end
	turret(p, 14.4, 1.4, 2.8, 10.4, LILAC, 6)
	snail(p, -15.8, 3.2, 2.7, LILAC, 1)
	scallop(p, 9.4, 1.4, 2.1, ROSE)
	pane(p, 9.4, 2.3, 0.62)
	door(p, 14.4, 2.9, 1)
	pane(p, 14.5, 6.8, 0.5)
	door(p, -13.2, 2.1, 0.85)
	stairs(p, -10, 4.2, -7.6, -1.6, 7, 0.95)
	stairs(p, -2, 4.8, 0.2, -1.8, 8, 1)
	stairs(p, 4, 6.3, 7, -1.6, 9, 0.95)
	garland(p, -10.2, 18.6, 7.4, 15.8, 2.4, 9, 0.3, 0)
	garland(p, 7.6, 15.8, 14.4, 12, 1.6, 4, 0.28, 2)
	garland(p, -19.6, 8, -11.4, 14, 1.4, 4, 0.28, 1)
	coral(p, -20, -2.4, 5, ROSE, PINK, 3, 3)
	coral(p, 20, -2.4, 6, SAND, LAMP, 3, 8)
	sponge(p, 11.4, -2.4, 0.9, SEA)
	chain(c, 45, 14, 36, 12, 0.7, 5)
end

-- ─── The wreck ──────────────────────────────────────────────────────────────────────

local HULL = {
	-20.4,
	10.6,
	-17,
	8.2,
	-12,
	7,
	-4,
	6.4,
	5,
	6.8,
	9.4,
	8,
	9.8,
	12.6,
	17.4,
	14,
	17.4,
	9,
	15.6,
	2,
	13,
	-3,
	-11.6,
	-3,
	-15.4,
	1.6,
	-18.4,
	6.6,
}

-- What somebody washed: { how far along the line, what, colours }.
local WASHING = {
	{ 0.08, "sock", RED },
	{ 0.2, "sock", RED },
	{ 0.36, "shirt", LILAC },
	{ 0.55, "trousers", SEA },
	{ 0.73, "sheet", CREAM },
	{ 0.91, "sock", SAND },
}

local function washing(p: any, x: number, y: number, what: string, of: Tones)
	local list
	if what == "sock" then
		list = { -0.5, 0, 0.5, 0, 0.5, -1.7, 1.3, -2.1, 1.2, -2.8, -0.1, -2.8, -0.5, -2 }
	elseif what == "shirt" then
		list = {
			-1.1,
			0,
			1.1,
			0,
			2.2,
			-1.2,
			1.6,
			-1.9,
			1.1,
			-1.4,
			1.2,
			-3.4,
			-1.2,
			-3.4,
			-1.1,
			-1.4,
			-1.6,
			-1.9,
			-2.2,
			-1.2,
		}
	elseif what == "trousers" then
		list = { -1.2, 0, 1.2, 0, 1.5, -3.6, 0.3, -3.6, 0, -1.4, -0.3, -3.6, -1.5, -3.6 }
	else
		list = { -1.5, 0, 1.5, 0, 1.4, -3, 0.7, -2.7, 0, -3.1, -0.7, -2.8, -1.5, -3.1 }
	end
	for i = 1, #list, 2 do
		list[i] = x + list[i] + 0.18 * list[i + 1] * -1 * 0.6
		list[i + 1] += y
	end
	p.part(function()
		p.poly(list, of[2])
	end)
	if what == "sock" then
		for k = 0, 2 do
			p.line(
				{ x - 0.35 + 0.05 * k, y - 0.35 - 0.6 * k, x + 0.5 + 0.05 * k, y - 0.35 - 0.6 * k },
				0.26,
				of[1]
			)
		end
	elseif what == "shirt" then
		p.dot(x + 0.2, y - 1.8, 0.55, 0.55, of[1])
	elseif what == "trousers" then
		for _, d in { { -0.6, -0.8 }, { 0.7, -1.1 }, { -0.7, -2.4 }, { 1.2, -2.6 } } do
			p.dot(x + d[1] + 0.2, y + d[2], 0.24, 0.24, of[1])
		end
	else
		p.line({ x - 1.1, y - 1.1, x + 1.5, y - 1.1 }, 0.32, RED[2], 0.9)
		p.line({ x - 1, y - 2, x + 1.5, y - 2 }, 0.32, RED[2], 0.9)
	end
	p.line({ x - 0.5, y + 0.3, x - 0.5, y - 0.3 }, 0.2, LAMP)
	p.line({ x + 0.5, y + 0.3, x + 0.5, y - 0.3 }, 0.2, LAMP)
end

local function wreck(c: any)
	c:Glow(97, -1, 24, 9, LAMP, 0.18)
	local p = pen(c, 97, -5.4, 1, 0.04, { turn = 7 })
	-- The masts, and what is left on them.
	p.part(function()
		p.rod({ -7, 5, -7.6, 25 }, 0.9, WOOD[2])
		p.rod({ 6, 5, 6.2, 21 }, 0.9, WOOD[2])
		p.poly({ 5.7, 20.8, 6.7, 20.8, 6.9, 23.4, 6.3, 22.2, 5.9, 22.8 }, WOOD[2])
		p.rod({ -13, 19.6, -2, 20.6 }, 0.55, WOOD[2])
		p.rod({ 1.4, 18.4, 11, 16.6 }, 0.55, WOOD[2])
		p.rod({ -19.6, 10, -25, 13.6 }, 0.7, WOOD[2])
	end)
	p.line({ -7.3, 6, -7.8, 24.6 }, 0.25, WOOD[1], 0.8)
	p.line({ 5.8, 6, 6, 20.6 }, 0.25, WOOD[1], 0.8)
	for _, r in
		{ { -7.6, 24.6, -24, 13 }, { -7.6, 24.6, -13.6, 8 }, { 6.2, 20.4, 16.6, 14 }, { 6, 18, 1, 7 } }
	do
		p.line(r, 0.17, INK, 0.75)
	end
	-- A sail that has seen better days.
	p.part(function()
		p.poly(
			spline({
				-12.4,
				19.4,
				-8,
				19.8,
				-8.2,
				15,
				-8.8,
				11.4,
				-10,
				13.6,
				-11,
				11,
				-12,
				13.4,
				-13,
				12.2,
				-13.2,
				16,
			}, 3, true),
			CREAM[2]
		)
	end)
	p.flat(
		spline({ -12.2, 14.2, -9, 14, -9, 12, -10, 14, -11, 11.6, -12, 13.8, -12.8, 12.6 }, 3, true),
		CREAM[1],
		0.8
	)
	p.part(function()
		p.poly(rounded(-9.4, 21.6, -5.8, 23.4, 0.3), WOOD[2]) -- the crow's nest: somebody lives there too
	end)
	p.lamp(-7.6, 24.2, 0.42, LAMP)
	p.part(function()
		p.poly(
			spline(
				{ -7.6, 27.4, -5, 27.8, -3.4, 26.8, -1, 27.2, -2.4, 26, -1.2, 24.8, -4, 25.2, -7.6, 25.2 },
				3,
				true
			),
			ROSE[2]
		)
	end)
	-- The hull: planks, windows, a hole with a view.
	p.part(function()
		p.poly(spline(HULL, 3, true), WOOD[2])
	end)
	p.flat(
		spline(
			{ -19, 8.6, -12, 6.4, 5, 6.2, 9.2, 7.6, 10, 12, 17, 13.4, 16.9, 9, 5, 4.6, -11, 4.8, -17, 6.4 },
			3,
			true
		),
		WOOD[3],
		0.75
	)
	p.flat({ -15, 1.2, -5, -0.4, 6, -0.4, 14.6, 1.4, 13, -3, -11.6, -3 }, WOOD[1], 0.6)
	for k = 0, 4 do
		p.line(
			spline({
				-17.6 + k * 1.4,
				6.6 - k * 1.9,
				-8,
				4.8 - k * 1.7,
				4,
				4.8 - k * 1.7,
				16.6 - k * 0.7,
				7 - k * 2,
			}, 5),
			0.2,
			INK,
			0.5
		)
	end
	p.part(function()
		p.rod({ -20.6, 10.8, -17, 8.5, -12, 7.3, -4, 6.7, 5, 7.1, 9.6, 8.2 }, 0.7, WOOD[1])
		p.rod({ 9.8, 13, 17.6, 14.4 }, 0.8, WOOD[1])
		for k = 0, 3 do
			p.rod({ 10.4 + k * 2.2, 13.2 + k * 0.36, 10.4 + k * 2.2, 14.6 + k * 0.36 }, 0.4, WOOD[1])
		end
		p.rod({ 9.8, 14.6, 17.8, 16 }, 0.45, WOOD[1])
	end)
	p.glow(-9, 1.6, 7, LAMP, 0.4, true)
	p.part(function()
		p.poly({
			-12,
			1.2,
			-11,
			3.4,
			-9.6,
			3,
			-8.4,
			4.2,
			-6.8,
			3,
			-5.6,
			3.2,
			-5.8,
			1,
			-6.6,
			-0.6,
			-8.4,
			-0.2,
			-10,
			-1,
			-11,
			0.4,
		}, GOLD)
	end)
	p.dot(-8.8, 1.2, 2, 1.4, rgb(0xFFF0B0))
	p.dot(-8.6, 0.6, 1.25, 0.95, SEA[3]) -- who lives there looks out
	p.dot(-9, 0.9, 0.34, 0.38, WHITE)
	p.dot(-8.1, 0.9, 0.34, 0.38, WHITE)
	p.dot(-9, 0.85, 0.16, 0.2, INK)
	p.dot(-8.1, 0.85, 0.16, 0.2, INK)
	for k = 0, 3 do
		pane(p, -2.6 + k * 3.4, 3.4 + k * 0.14, 0.82)
	end
	for k = 0, 2 do -- the captain's cabin
		local x, y = 11.4 + k * 2.1, 10.2 + k * 0.3
		p.glow(x, y, 3.4, LAMP, 0.4, true)
		p.part(function()
			p.poly(rounded(x - 0.75, y - 1.1, x + 0.75, y + 1.1, 0.2), rgb(0xFFE48A))
		end)
		p.line({ x, y - 1, x, y + 1 }, 0.16, WOOD[3])
		p.line({ x - 0.7, y + 0.1, x + 0.7, y + 0.1 }, 0.16, WOOD[3])
	end
	p.lamp(18.6, 16.4, 0.6, LAMP)
	-- Washing day.
	local list = {}
	local function sag(t: number): (number, number)
		return -7.4 + 13.5 * t, 17 - 1.2 * t - 4.4 * t * (1 - t)
	end
	for k = 0, 16 do
		local x, y = sag(k / 16)
		table.insert(list, x)
		table.insert(list, y)
	end
	p.line(list, 0.17, CREAM[1], 0.9)
	for _, w in WASHING do
		local x, y = sag(w[1] :: number)
		washing(p, x, y, w[2] :: any, w[3] :: any)
	end
	local g = pen(c, 97, -7.4, 1, 0)
	boulder(g, -17, 0, 2.6)
	boulder(g, 16, -0.4, 3)
	boulder(g, 3, -0.8, 1.8)
	coral(g, -20.4, -0.6, 6.4, LILAC, PINK, 3, 5)
	coral(g, 19.4, -0.6, 5, SEA, AQUA, 3, 11)
	coral(g, -12.6, -0.8, 3.6, SAND, LAMP, 2, 14)
	sponge(g, 8, -0.8, 0.9, ROSE)
end

-- ─── The kelp wood ──────────────────────────────────────────────────────────────────

local function kelp(p: any, x: number, y: number, high: number, seed: number, of: Tones, light: Color3?)
	local list = {}
	local sway = 1.2 + luck(seed, 1)
	for k = 0, 10 do
		local t = k / 10
		table.insert(
			list,
			x + sway * sin(t * 5 + seed * 2) * (0.25 + t) + 2.4 * t * t * (luck(seed, 2) - 0.3)
		)
		table.insert(list, y + high * t)
	end
	local line = spline(list, 3)
	local n = #line // 2
	-- The leaves: long tongues, left and right in turn, all of them drawn upwards by the light water.
	local count = floor(high / 1.75)
	for pass = 1, 2 do
		for k = 1, count do
			if k % 2 == pass % 2 then
				local i = clamp(floor(k / (count + 0.6) * n), 1, n)
				local bx, by = line[i * 2 - 1], line[i * 2]
				local side = if pass == 1 then 1 else -1
				local long = (2.7 + 1.7 * luck(seed, k + 5)) * (1 - 0.35 * k / count)
				local way = 26 + 26 * luck(seed, k + 30)
				local ex, ey = bx + side * long * cos(rad(way)), by + long * sin(rad(way))
				local mx, my = (bx + ex) / 2, (by + ey) / 2
				local leaf = spline(
					{ bx, by, mx + side * 0.1, my - 0.8, ex, ey, mx - side * 0.24, my + 0.55 },
					3,
					true
				)
				p.part(function()
					p.poly(leaf, if pass == 1 then of[2] else of[2]:Lerp(of[3], 0.45))
				end)
				p.line({ bx, by - 0.1, mx, my - 0.28, ex, ey - 0.1 }, 0.17, of[1], 0.75)
			end
		end
	end
	p.part(function()
		p.poly(
			hose(line, function(t)
				return 0.5 * (1 - 0.7 * t)
			end),
			of[2]
		)
	end)
	p.line(line, 0.16, of[1], 0.7)
	if light then
		for k = 1, 3 do
			local i = clamp(floor(n * (0.2 + 0.27 * k + 0.1 * luck(seed, k + 50))), 1, n)
			local lx = line[i * 2 - 1] + (if k % 2 == 0 then 0.9 else -0.9)
			p.lamp(lx, line[i * 2] - 0.3, 0.36, light)
		end
	end
end

local function seahorse(p: any, x: number, y: number, s: number, of: Tones, light: Color3)
	local function put(list: { number }): { number }
		local out = {}
		for i = 1, #list, 2 do
			table.insert(out, x + list[i] * s)
			table.insert(out, y + list[i + 1] * s)
		end
		return out
	end
	local back = spline(
		put({ 0.5, 5.6, -0.6, 5, -0.3, 3.8, 0.5, 2.6, 0.3, 1.2, -0.7, 0.2, -0.9, -0.9, -0.1, -1.4, 0.5, -0.9 }),
		5
	)
	p.part(function()
		p.poly(spline(put({ -0.4, 3.6, -1.7, 3.8, -1.5, 2.2, -0.1, 2.1 }), 3, true), of[1])
		p.poly(
			hose(back, function(t)
				return s * (0.5 + 0.55 * sin(clamp(t * 1.7, 0, 1) * pi) ^ 1.2) * (1 - t) ^ 0.55 + s * 0.1
			end),
			of[2]
		)
		p.oval(x + 0.45 * s, y + 5.6 * s, 0.95 * s, 0.8 * s, of[2])
		p.rod({ x + 1 * s, y + 5.3 * s, x + 2.1 * s, y + 4.9 * s }, 0.5 * s, of[2])
		for k = -1, 1 do
			p.rod(
				{ x + (0.2 + 0.4 * k) * s, y + 6.1 * s, x + (0.1 + 0.6 * k) * s, y + 6.9 * s },
				0.24 * s,
				of[1]
			)
		end
	end)
	for k = 0, 4 do
		p.line({
			x + (0.1 - 0.05 * k) * s,
			y + (3.7 - 0.6 * k) * s,
			x + (0.95 - 0.12 * k) * s,
			y + (3.5 - 0.6 * k) * s,
		}, 0.17 * s, of[1], 0.9)
	end
	p.dot(x + 0.65 * s, y + 5.75 * s, 0.3 * s, 0.34 * s, WHITE)
	p.dot(x + 0.75 * s, y + 5.72 * s, 0.17 * s, 0.22 * s, INK)
	p.line({ x + 0.5 * s, y - 0.9 * s, x + 0.9 * s, y - 2 * s }, 0.17 * s, INK)
	p.part(function()
		p.poly(rounded(x + 0.3 * s, y - 3.6 * s, x + 1.5 * s, y - 2 * s, 0.25 * s), WOOD[2])
	end)
	p.lamp(x + 0.9 * s, y - 2.8 * s, 0.5 * s, light)
end

local function forest(c: any)
	c:Glow(143, 0, 24, 14, LIME, 0.16)
	local a = pen(c, 143, -3, 0.8, 0.55)
	for k, q in { { -21, 28 }, { -14.6, 40 }, { -8, 33 }, { 0, 50 }, { 6.6, 36 }, { 13, 46 }, { 20.6, 30 } } do
		kelp(a, q[1], 0, q[2], k + 20, LEAF, if k % 2 == 0 then LIME else nil)
	end
	local p = pen(c, 143, -7, 1, 0.04)
	kelp(p, -15, 0, 29, 3, LEAF, LIME)
	kelp(p, -10.4, -0.4, 41, 4, LEAF, LAMP)
	kelp(p, 9.6, 0, 46, 6, LEAF, LIME)
	kelp(p, 14, -0.4, 25, 7, LEAF, AQUA)
	seahorse(p, -4.6, 14.6, 1.3, SAND, LAMP)
	seahorse(p, 1, 9.4, 1.05, ROSE, PINK)
	seahorse(p, 5.4, 5.6, 0.82, SEA, LIME)
	boulder(p, -12.6, 0, 2.2)
	boulder(p, 11.6, 0, 2.6)
	coral(p, -17.6, -0.6, 4.4, ROSE, PINK, 3, 17)
	sponge(p, 6.6, -0.8, 0.9, LILAC)
end

-- ─── The squid ──────────────────────────────────────────────────────────────────────

local function lampshade(p: any, x: number, y: number, s: number, colour: Color3)
	p.glow(x, y - 0.6 * s, 7 * s, colour, 0.36, true)
	p.part(function()
		p.rod({ x, y - 1.4 * s, x, y - 0.2 * s }, 0.3 * s, WOOD[2])
		p.poly({
			x - 1.5 * s,
			y - 0.4 * s,
			x + 1.5 * s,
			y - 0.4 * s,
			x + 0.8 * s,
			y + 1.3 * s,
			x - 0.8 * s,
			y + 1.3 * s,
		}, colour)
	end)
	p.flat({
		x - 1.2 * s,
		y - 0.4 * s,
		x + 1.2 * s,
		y - 0.4 * s,
		x + 0.6 * s,
		y + 0.7 * s,
		x - 0.6 * s,
		y + 0.7 * s,
	}, colour:Lerp(WHITE, 0.65))
	p.lamp(x, y - 0.6 * s, 0.42 * s, colour)
end

local function squid(c: any)
	c:Glow(180, 3, 22, 14, PINK, 0.2)
	local p = pen(c, 180, -6, 1.08, 0)
	local arm = function(points: { number }, w: number, tones: Color3)
		p.part(function()
			p.poly(
				hose(spline(points, 5), function(t)
					return w * (1 - 0.72 * t)
				end),
				tones
			)
		end)
		p.line(spline(points, 5), w * 0.4, ROSE[1], 0.55)
	end
	boulder(p, 0, -0.6, 7.6)
	boulder(p, -9.4, -1, 2.6)
	boulder(p, 10, -1, 3)
	-- Four arms hold a lamp each: who reads needs light.
	arm({ -1.8, 9, -6, 8.6, -9.4, 10.6, -10.6, 14.2, -9.8, 16.4 }, 0.85, ROSE[2])
	arm({ 1.8, 9, 6, 8.6, 9.6, 11, 10.8, 15.2, 9.8, 17.6 }, 0.85, ROSE[2])
	arm({ -2, 7.6, -7, 5.4, -11.4, 5.4, -14, 7.6, -14, 9.4 }, 0.85, ROSE[2])
	arm({ 2, 7.6, 7, 5.2, 11.6, 5.2, 14.4, 7.6, 14.4, 9.8 }, 0.85, ROSE[2])
	arm({ -2, 6.4, -5.6, 3, -9, 1.6, -12.6, 0.6, -13.6, -1 }, 0.95, ROSE[2])
	arm({ 2, 6.4, 5.6, 3, 9.6, 1.8, 13.2, 1, 14.8, -0.8 }, 0.95, ROSE[2])
	-- The hood with its two fins, and the head.
	p.part(function()
		p.poly(
			spline(
				{ 0, 27, 2.4, 24.6, 6, 21.6, 6.6, 19.6, 3, 18.4, -3, 18.4, -6.6, 19.6, -6, 21.6, -2.4, 24.6 },
				4,
				true
			),
			ROSE[3]
		)
	end)
	p.flat(spline({ 5.6, 20.4, 3, 19, -3, 19, -5.6, 20.4, -3, 20.6, 3, 20.6 }, 4, true), ROSE[2], 0.9)
	p.part(function()
		p.body(
			spline(
				{ 0, 26.4, 2, 23, 3.7, 18, 4, 13.6, 2.8, 11.2, -2.8, 11.2, -4, 13.6, -3.7, 18, -2, 23 },
				4,
				true
			),
			{ ROSE[1], ROSE[2], rgb(0xC45CA8) },
			0,
			26.4,
			0.94
		)
	end)
	for k = 1, 8 do
		p.dot((luck(k, 71) - 0.5) * 4.4, 13.6 + 8 * luck(k, 72), 0.34, 0.34, ROSE[1], 0.8)
	end
	p.part(function()
		p.lump(0, 9.4, 3.9, 3.1, ROSE)
	end)
	for s = -1, 1, 2 do
		p.part(function()
			p.oval(s * 1.85, 10, 1.65, 1.65, GOLD) -- glasses
		end)
		p.dot(s * 1.85, 10, 1.32, 1.32, WHITE)
		p.dot(s * 1.85 + 0.1, 9.35, 0.62, 0.68, INK)
		p.dot(s * 1.85 + 0.3, 9.6, 0.2, 0.2, WHITE)
		p.flat({
			s * 1.85 - 1.3,
			10.5,
			s * 1.85 + 1.3,
			10.5,
			s * 1.85 + 0.85,
			11.1,
			s * 1.85,
			11.36,
			s * 1.85 - 0.85,
			11.1,
		}, ROSE[2])
	end
	p.line({ -0.4, 10.2, 0.4, 10.2 }, 0.3, GOLD)
	-- The paper: today there is a picture of a fish in it.
	p.glow(0, 4, 11, WHITE, 0.24, true)
	p.part(function()
		p.poly({ 0, 0.2, 6.6, 1.2, 7, 7, 0.1, 6, -7, 7, -6.6, 1.2 }, CREAM[1])
	end)
	p.flat({ 0, 0.2, 6.6, 1.2, 7, 7, 0.1, 6 }, CREAM[2], 0.55)
	p.line({ 0, 0.3, 0.1, 5.9 }, 0.2, CREAM[3])
	for s = -1, 1, 2 do
		local function on(x: number, y: number): (number, number)
			return s * x, y + 0.15 * x
		end
		local x0, y0 = on(0.9, 5)
		local x1, y1 = on(6.2, 5)
		p.line({ x0, y0, x1, y1 }, 0.55, INK, 0.7)
		for k = 0, 4 do
			for half = 0, 1 do
				if not (s == 1 and half == 1 and k < 4) then
					local a0, b0 = on(0.9 + half * 2.9, 3.9 - k * 0.72)
					local a1, b1 = on(3.3 + half * 2.9 - (if k == 4 then 0.9 else 0), 3.9 - k * 0.72)
					p.line({ a0, b0, a1, b1 }, 0.25, INK, 0.42)
				end
			end
		end
	end
	p.flat({ 3.8, 1.8, 6.3, 2.1, 6.4, 4.8, 3.8, 4.4 }, SEA[2])
	p.dot(5.1, 3.3, 0.8, 0.5, LAMP, 1, 8)
	p.flat({ 4.5, 3.2, 3.95, 3.8, 3.95, 2.7 }, LAMP)
	p.part(function()
		p.oval(-7, 4.2, 0.95, 0.75, ROSE[2])
		p.oval(7, 4.2, 0.95, 0.75, ROSE[2])
	end)
	lampshade(p, -9.7, 17.4, 1, LAMP)
	lampshade(p, 9.7, 18.6, 1, LIME)
	lampshade(p, -14, 10.4, 1, AQUA)
	lampshade(p, 14.4, 10.8, 1, LAMP)
	coral(p, -15.6, -2, 4, LILAC, PINK, 3, 31)
	sponge(p, 15.6, -1.6, 0.9, SAND)
end

-- ─── The cave, and who is in it ─────────────────────────────────────────────────────

local function cave(c: any)
	-- Tall kelp behind it, far away: the quiet place needs one high thing.
	local k = pen(c, 200.4, -3, 0.8, 0.5)
	kelp(k, 0, 0, 38, 61, LEAF, LIME)
	kelp(k, 4, 0, 26, 62, LEAF, nil)
	local p = pen(c, 208.6, -10, 1.12, 0)
	p.part(function()
		p.body(
			spline({ -7.6, -1, -6.8, 3.4, -3.6, 6.4, 0.6, 7.4, 4.8, 5.8, 7.2, 2.4, 7.8, -1 }, 4, true),
			{ ROCK[1], ROCK[2], rgb(0x164A6E) },
			0,
			7.2,
			0.93
		)
		p.poly(
			spline({ -4.6, -0.4, -4.7, 2.8, -2.2, 5.2, 1.2, 5.2, 4.2, 3, 4.5, -0.4 }, 4, true),
			rgb(0x030F22)
		)
	end)
	-- Two great eyes in the dark. They are on stalks, and the stalks belong to a shrimp.
	p.flat({ -0.5, 0.55, -4.3, 2, -4.4, -0.2 }, LAMP, 0.72)
	p.flat({ -0.5, 0.5, -4.3, 1.3, -4.4, 0.1 }, rgb(0xFFF0B0), 0.75)
	p.glow(-0.6, 0.5, 2, LAMP, 0.5)
	for s = -1, 1, 2 do
		p.line(spline({ 1, 0.95, 0.9 + s * 0.4, 2, 0.7 + s * 1.2, 3 }, 4), 0.17, ROSE[1])
		p.glow(0.7 + s * 1.25, 3.4, 2.4, AQUA, 0.34, true)
		p.dot(0.7 + s * 1.25, 3.4, 0.98, 1.04, rgb(0xE8FFD8))
		p.dot(0.45 + s * 1.25, 3.2, 0.36, 0.48, INK)
	end
	-- Head, a bent back in rings, a fan for a tail, and little legs.
	for i, q in
		{ { 1, 0.75, 0.5 }, { 1.6, 0.86, 0.46 }, { 2.15, 0.72, 0.4 }, { 2.6, 0.4, 0.34 }, { 2.85, 0, 0.28 } }
	do
		p.dot(q[1], q[2], q[3], q[3], if i % 2 == 1 then ROSE[1] else ROSE[2])
	end
	p.flat({ 2.8, 0, 3.4, -0.1, 3.3, -0.5, 2.7, -0.55 }, ROSE[1])
	for i = 0, 3 do
		p.line({ 1 + 0.36 * i, 0.4, 0.94 + 0.36 * i, -0.1 }, 0.13, ROSE[1])
	end
	p.line({ 0.7, 0.6, -0.1, 0.52 }, 0.4, SEA[1])
	p.dot(-0.3, 0.5, 0.26, 0.4, WHITE)
	coral(p, 7, -1, 3.4, SAND, LAMP, 2, 41)
	coral(p, -7.8, -1.2, 4.6, ROSE, PINK, 3, 43)
end

-- ─── The submarine, and the sign ────────────────────────────────────────────────────

local function submarine(c: any)
	local p = pen(c, 221, 9.6, 1.02, 0.02, { turn = -5 })
	-- Its lamp shines at the sign; the sign stays what it is.
	for k = 0, 7 do
		local w = 1 - k / 9
		p.flat(
			{ 9, -1.4 + 0.5 * w, 9, -1.4 - 0.5 * w, 17.4 - 2 * w, -10 - 3.6 * w, 22.6 + w, -7.2 + 3.8 * w },
			LAMP,
			0.09
		)
	end
	p.part(function()
		p.rod({ 0.6, 5, 0.6, 8.6, 1.7, 9 }, 0.62, RED[2]) -- the periscope looks too
		p.oval(2.2, 9, 1, 0.95, WHITE)
		p.body(spline({ -1.8, 3, -1.4, 5.6, 1.8, 5.8, 3, 5.2, 3.4, 3 }, 4, true), RED, 0.6, 5.8, 0.9)
		p.poly(spline({ -7.4, 0.6, -10.4, 3, -10.6, 0.2, -10.6, -2.6, -7.4, -0.8 }, 3, true), RED[2])
	end)
	p.dot(2.5, 8.9, 0.5, 0.52, INK)
	p.dot(2.65, 9.1, 0.16, 0.16, WHITE)
	p.flat({ 1.3, 9.3, 3.1, 9.3, 2.7, 9.85, 1.8, 9.85 }, RED[2]) -- a lid: it squints
	p.part(function()
		for s = -1, 1, 2 do
			p.oval(-11.4, s * 1.5, 0.55, 1.4, SAND[2], s * 8)
		end
		p.oval(-11.2, 0, 0.6, 0.6, SAND[1])
	end)
	p.part(function()
		p.oval(0, 0, 9, 3.6, RED[2])
	end)
	p.dot(0, 0.6, 8.7, 2.9, RED[3], 0.55)
	p.dot(0, -0.1, 8.7, 2.9, RED[2])
	p.flat(
		spline({ -8.6, -0.9, -4, -1.3, 4, -1.3, 8.6, -0.9, 7, -2.3, 3, -3.3, -3, -3.3, -7, -2.3 }, 4, true),
		CREAM[1]
	)
	p.line({ -8.6, -0.85, -4, -1.2, 4, -1.2, 8.6, -0.85 }, 0.3, SAND[2])
	for k = -1, 1 do
		local x = k * 3.7 - 0.6
		p.glow(x, 0.7, 3.4, LAMP, 0.34, true)
		p.part(function()
			p.oval(x, 0.7, 1.25, 1.25, SAND[2])
		end)
		p.dot(x, 0.7, 0.92, 0.92, rgb(0xFFE48A))
		p.dot(x + 0.1, 0.35, 0.56, 0.6, ({ SEA, LILAC, SEA })[k + 2][2]) -- three heads, all looking there
		p.dot(x + 0.22, 0.52, 0.17, 0.2, WHITE)
		p.dot(x + 0.55, 0.48, 0.15, 0.18, WHITE)
	end
	p.part(function()
		p.poly(rounded(7.6, -2.2, 9, -0.6, 0.4), SAND[2])
	end)
	p.lamp(9.1, -1.4, 0.7, LAMP)
	chain(c, 209.4, 11, 26, 9, 0.62, 9)

	-- The sign: a spiral, a wave, a fish, a star. It must mean something.
	local s = pen(c, 239.6, -7, 1.05, 0, { turn = 4 })
	s.part(function()
		s.rod({ 0, -1, 0, 4 }, 0.7, WOOD[2])
		s.poly(rounded(-4.4, 3.2, 4.4, 8.6, 0.5), WOOD[2])
	end)
	s.flat(rounded(-4.1, 3.4, 4.1, 8.3, 0.4), WOOD[1], 0.75)
	s.glow(-0.6, 5.8, 5.4, LAMP, 0.55)
	local spiral = {}
	for k = 0, 24 do
		local t = k / 24
		table.insert(spiral, -2.6 + 0.95 * t * cos(t * 13))
		table.insert(spiral, 7 + 0.85 * t * sin(t * 13))
	end
	s.line(spiral, 0.28, WOOD[3])
	s.line({ -0.9, 7, -0.4, 7.4, 0.1, 6.9, 0.6, 7.4, 1.1, 6.9 }, 0.3, WOOD[3])
	s.dot(2.7, 7.1, 0.75, 0.45, WOOD[3])
	s.flat({ 3.2, 7.1, 3.8, 7.6, 3.8, 6.6 }, WOOD[3])
	for k = 0, 3 do
		s.dot(-3 + k * 0.75, 4.7, 0.24, 0.24, WOOD[3])
	end
	local star = Brushes.star(5, 0.85, 0.4)
	for i = 1, #star, 2 do
		star[i] += 2.6
		star[i + 1] += 4.7
	end
	s.flat(star, WOOD[3])
	s.dot(0.7, 4.7, 0.55, 0.55, WOOD[3])
	s.dot(0.95, 4.85, 0.45, 0.45, WOOD[1])
	boulder(s, -0.6, -1.2, 1.7)
end

-- A jellyfish like a lampshade, with a fringe.
local function jelly(c: any, az: number, el: number, r: number, colour: Color3, strong: number, turn: number?)
	local p = pen(c, az, el, r, (1 - strong) * 0.5, { turn = turn or 0, edge = 0.12, haze = rgb(0x0B3E62) })
	p.glow(0, 0, 3.6, colour, 0.34 * strong, true)
	for k = -2, 2 do
		local list = {}
		for i = 0, 6 do
			local t = i / 6
			table.insert(list, k * 0.3 + 0.13 * sin(t * 7 + k * 1.4))
			table.insert(list, -0.25 - (1.7 - 0.2 * abs(k)) * t)
		end
		p.line(list, 0.1, colour, 0.75 * strong)
	end
	local bell = spline(
		{ -1, -0.3, -0.92, 0.1, -0.5, 0.95, 0, 1.12, 0.5, 0.95, 0.92, 0.1, 1, -0.3, 0, -0.42 },
		4,
		true
	)
	p.flat(bell, colour:Lerp(rgb(0x17487A), 0.42), 0.55 + 0.45 * strong)
	p.flat(
		spline({ -0.86, -0.28, -0.6, 0.3, 0, 0.56, 0.6, 0.3, 0.86, -0.28, 0, -0.4 }, 4, true),
		colour,
		0.85 * strong
	)
	p.dot(0, -0.08, 0.46, 0.26, WHITE, 0.8 * strong)
	for k = -3, 3 do
		p.dot(k * 0.3, -0.36 + 0.02 * k * k * 0.3, 0.14, 0.16, colour:Lerp(WHITE, 0.45), strong)
	end
	p.arc(0, 0.2, 0.72, 0.08, 40, 140, colour:Lerp(WHITE, 0.4), 0.6 * strong)
end

local function jellies(c: any)
	for row, q in { { 207, 26.6, 246, 30.4, 5.2 }, { 203, 35.4, 251, 39.4, 6 } } do
		local list = {}
		for k = 0, 24 do
			local t = k / 24
			table.insert(list, q[1] + (q[3] - q[1]) * t)
			table.insert(list, q[2] + (q[4] - q[2]) * t - q[5] * 4 * t * (1 - t) * 0.62 + 1.9)
		end
		c:Line(list, 0.18, rgb(0xA8E6E2), if row == 1 then 0.5 else 0.35)
		local count = if row == 1 then 6 else 5
		for k = 1, count do
			local t = (k - 0.5) / count
			local el = q[2] + (q[4] - q[2]) * t - q[5] * 4 * t * (1 - t) * 0.62
			jelly(
				c,
				q[1] + (q[3] - q[1]) * t,
				el,
				if row == 1 then 1.65 else 1.35,
				({ LAMP, PINK, AQUA })[(k + row) % 3 + 1],
				if row == 1 then 0.95 else 0.6,
				6 * sin(k * 2.2)
			)
		end
	end
end

-- ─── The skeleton ───────────────────────────────────────────────────────────────────

local function skeleton(c: any)
	local p = pen(c, 277, -6, 1.04, 0.1)
	local spine = spline({ -15, 12.6, -9.6, 19, -2, 22, 6, 21, 13.4, 16.4, 18.6, 10, 22.6, 4, 26.6, 0.4 }, 6)
	local n = #spine // 2
	local function on(t: number): (number, number)
		local i = clamp(floor(t * (n - 1)) + 1, 1, n)
		return spine[i * 2 - 1], spine[i * 2]
	end
	local far: Tones = { BONE[2]:Lerp(HAZE, 0.45), BONE[3]:Lerp(HAZE, 0.3), BONE[3] }
	local function rib(t: number, side: number, of: Tones)
		local x, y = on(t)
		local belly = side * (3.4 + 0.09 * y)
		local line = spline(
			{ x, y, x + belly * 0.8, y * 0.72, x + belly, y * 0.4, x + belly * 0.45, y * 0.05 - 0.6 },
			6
		)
		p.part(function()
			p.poly(
				hose(line, function(u)
					return 0.72 * (1 - 0.5 * u) + 0.12
				end),
				of[2]
			)
		end)
		p.line(line, 0.34, of[1], 0.75)
	end
	for i = 1, 7 do
		rib(0.13 + i * 0.09, 1, far)
	end
	-- The swing hangs from the spine, and somebody is on it.
	local sx, sy = on(0.43)
	local swing = pen(c, 277, -6, 1.04, 0, {})
	swing.line({ sx - 0.6, sy, sx - 4.6, 6 }, 0.2, CREAM[1])
	swing.line({ sx + 0.8, sy, sx - 1.4, 5.2 }, 0.2, CREAM[1])
	swing.part(function()
		swing.rod({ sx - 5.2, 6, sx - 0.8, 5 }, 0.62, SAND[2])
	end)
	swing.part(function()
		for k = -2, 2 do
			swing.rod({ sx - 3 + k * 0.55, 6.6, sx - 3.4 + k * 0.9 + 0.5, 4.2 - 0.3 * abs(k) }, 0.5, ROSE[2])
		end
		swing.lump(sx - 3, 7.9, 1.75, 1.75, ROSE)
	end)
	for s = -1, 1, 2 do
		swing.dot(sx - 3 + s * 0.62, 8.1, 0.36, 0.46, WHITE)
		swing.dot(sx - 3 + s * 0.62 + 0.06, 8.1, 0.2, 0.28, INK)
	end
	swing.arc(sx - 3, 7.5, 0.5, 0.2, 190, 350, INK)
	for i = 1, 7 do
		rib(0.09 + i * 0.09, -1, BONE)
	end
	p.part(function()
		for i = 0, 27 do
			local x, y = on(0.02 + i / 28)
			local r = 1.15 * (1 - 0.72 * (i / 27) ^ 1.6)
			p.lump(x, y, r, r * 0.86, BONE)
			if i % 2 == 0 then
				p.rod({ x, y + r * 0.5, x + r * 0.3, y + r * 1.7 }, r * 0.5, BONE[2])
			end
		end
	end)
	-- Its skull lies on the sand and smiles, for that is how skulls are.
	p.part(function()
		p.body(
			spline({ -24.6, 0.4, -20, -0.6, -14.6, 0, -12.6, 0.6, -13.4, 2, -18, 1.8, -23, 2.6 }, 4, true),
			BONE,
			-18,
			2.6,
			0.8
		)
		p.body(
			spline({
				-25.4,
				4,
				-25,
				7.2,
				-21,
				9.6,
				-17,
				12.8,
				-12.4,
				13,
				-9.8,
				9.6,
				-10.6,
				5.4,
				-13,
				3.2,
				-18,
				2.6,
				-23.4,
				2.4,
			}, 4, true),
			BONE,
			-15,
			13,
			0.95
		)
		for k = 0, 6 do
			p.poly({ -23.6 + k * 1.6, 3, -22.4 + k * 1.6, 3, -23 + k * 1.6, 1.4 }, WHITE)
		end
	end)
	p.dot(-15, 8.8, 2, 2.2, rgb(0x0B2A48))
	p.dot(-23, 6.4, 0.7, 0.5, rgb(0x0B2A48), 1, 30)
	p.glow(-15, 8.2, 3, LAMP, 0.6)
	pane(p, -15, 8.2, 0.72)
	-- Fairy lights from rib to rib.
	for i = 1, 6 do
		local x0, y0 = on(0.09 + i * 0.09)
		local x1, y1 = on(0.18 + i * 0.09)
		garland(
			p,
			x0 - (3.4 + 0.09 * y0) * 0.86,
			y0 * 0.66,
			x1 - (3.4 + 0.09 * y1) * 0.86,
			y1 * 0.66,
			1,
			3,
			0.33,
			i
		)
	end
	coral(p, 25, -0.8, 5.6, SEA, AQUA, 3, 51)
	coral(p, -27, -0.8, 5, ROSE, PINK, 3, 53)
	boulder(p, 20.6, -0.6, 2)
end

-- ─── The eel, the chimneys, the shoal ───────────────────────────────────────────────

local function eel(c: any)
	local p = pen(c, 309.5, -13, 1, 0)
	boulder(p, 6.6, -0.6, 3.6)
	-- What it lights up.
	for i, x in { -8.8, -4.8, -0.8 } do
		p.part(function()
			p.rod({ x, -0.6, x, 5.4 + (i % 2) * 0.9 }, 0.34, WOOD[2])
		end)
		p.lamp(x, 6 + (i % 2) * 0.9, 0.8, ({ LAMP, LIME, LAMP })[i])
		p.glow(x, -0.4, 3.4, LAMP, 0.3)
	end
	local line = spline(
		{ 5.2, 2, 4, 2.6, 2.4, 1.2, 0.4, 0.2, -1.8, 1.4, -4, 2.8, -6.2, 1.8, -8.2, 1.2, -10.4, 2.6 },
		5
	)
	-- Two sockets in the rock: one is free, one is taken by a tail.
	p.part(function()
		p.poly(rounded(5, 0.6, 9.4, 3.4, 0.5), CREAM[1])
	end)
	p.dot(8, 2, 0.95, 0.95, CREAM[2])
	p.dot(7.65, 2, 0.2, 0.28, INK)
	p.dot(8.35, 2, 0.2, 0.28, INK)
	p.part(function()
		p.poly(rounded(4.7, 1.2, 6.5, 2.8, 0.3), WOOD[3])
		p.poly(
			hose(line, function(t)
				return 0.34 + 0.62 * smooth(0, 0.5, t)
			end),
			rgb(0x9FDC5A)
		)
		p.oval(-10.6, 2.7, 1.5, 1.2, rgb(0x9FDC5A), -16)
	end)
	p.line(line, 0.36, LIME, 0.95)
	for k = 0, 5 do -- sparks around the plug
		local a = rad(k * 60 + 20)
		p.line({ 5.6 + 1.7 * cos(a), 2 + 1.7 * sin(a), 5.6 + 2.5 * cos(a), 2 + 2.5 * sin(a) }, 0.22, LAMP)
	end
	p.glow(5.6, 2, 3.6, LIME, 0.5, true)
	p.dot(-10.9, 3.2, 0.44, 0.48, WHITE)
	p.dot(-11, 3.2, 0.24, 0.3, INK)
	p.line(spline({ -12, 2.4, -11.2, 1.9, -10, 2.1 }, 3), 0.2, INK)
end

local function chimneys(c: any)
	c:Glow(326, -2, 14, 8, LIME, 0.2)
	local STONE: Tones = { rgb(0x9CC4B4), rgb(0x3F7C94), rgb(0x1C4668) }
	for i, q in { { 319.4, -4.6, 0.66, 0.3 }, { 333, -5, 0.78, 0.2 }, { 326.4, -7.4, 1.12, 0 } } do
		local p = pen(c, q[1], q[2], q[3], q[4], { flip = i == 2 })
		p.part(function()
			p.body(
				spline({
					-4.6,
					-1,
					-3.6,
					2,
					-2.6,
					6,
					-2.4,
					10,
					-2.9,
					12.8,
					2.9,
					12.8,
					2.3,
					10,
					2.8,
					6,
					3.4,
					2,
					5,
					-1,
				}, 3, true),
				STONE,
				0,
				12.8,
				0.95
			)
			p.oval(0, 12.8, 2.9, 0.95, STONE[1])
		end)
		p.dot(0, 12.8, 2.2, 0.62, rgb(0x0B2A48))
		p.glow(0, 12.8, 5, LIME, 0.5, true)
		p.dot(0, 12.6, 1.4, 0.36, LIME)
		-- It breathes, and it likes it.
		p.arc(-1, 7.2, 0.6, 0.24, 20, 160, INK)
		p.arc(1.1, 7.2, 0.6, 0.24, 20, 160, INK)
		p.arc(0.05, 6.2, 0.7, 0.24, 200, 340, INK)
		p.dot(-1.7, 6.3, 0.42, 0.28, PINK, 0.8)
		p.dot(1.8, 6.3, 0.42, 0.28, PINK, 0.8)
		for k = 1, 4 do
			p.lamp(-2.4 + 5 * luck(k + i, 81), 0.6 + 3.4 * luck(k + i, 82), 0.2, LIME, 0.8)
		end
	end
	chain(c, 326.4, 8, 33, 17, 1.2, 2)
	chain(c, 319.4, 5, 24, 11, 0.8, 7)
	chain(c, 333, 6, 27, 12, 0.85, 12)
end

local function minnow(c: any, az: number, el: number, long: number, colour: Color3, way: number, turn: number)
	c:Shape(az, el, {
		way * -0.3 * long,
		0,
		way * -0.62 * long,
		0.24 * long,
		way * -0.54 * long,
		0,
		way * -0.62 * long,
		-0.24 * long,
	}, colour, 1, turn)
	c:Oval(az, el, 0.44 * long, 0.2 * long, colour, 1, 0, turn)
	c:Oval(az, el - 0.07 * long, 0.34 * long, 0.09 * long, WHITE, 0.6, 0, turn)
	local a, e = c:At(az, el, way * 0.26 * long, 0.04 * long)
	c:Disc(a, e, max(0.06 * long, 0.12), INK)
end

-- An outline with a soft edge, for the pictures overhead and underfoot are coarse and a sharp one would fray there.
local function feather(
	c: any,
	az: number,
	el: number,
	points: { number },
	colour: Color3,
	alpha: number,
	turn: number,
	size: number,
	reach: number
)
	local count = if reach > 0.1 then 11 else 6
	local each = 1 - (1 - alpha) ^ (1 / count)
	for k = 0, count - 1 do
		c:Shape(az, el, points, colour, each, turn, size * (1 + reach * (1 - 2 * k / (count - 1))))
	end
end

-- Is (x, y) inside an outline?
local function inside(points: { number }, x: number, y: number): boolean
	local odd = false
	local j = #points - 1
	for i = 1, #points, 2 do
		local xi, yi, xj, yj = points[i], points[i + 1], points[j], points[j + 1]
		if (yi > y) ~= (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi then
			odd = not odd
		end
		j = i
	end
	return odd
end

-- Many small fish that are one great one.
local function shoal(c: any)
	local FISH = spline({
		-12,
		0.6,
		-8,
		4.4,
		-1,
		5.8,
		5,
		3.6,
		9,
		1,
		13.6,
		5,
		12.6,
		0,
		13.6,
		-5,
		9,
		-1,
		5,
		-3.4,
		-1,
		-5.4,
		-8,
		-3.8,
	}, 4, true)
	local AZ, EL = 303, 24
	c:Glow(AZ, EL, 17, 9, AQUA, 0.16, true)
	for row = 0, 10 do
		for k = 0, 17 do
			local x = -13 + k * 1.72 + (row % 2) * 0.86 + (luck(row, k) - 0.5) * 0.3
			local y = -5.4 + row * 1.08 + (luck(row, k + 50) - 0.5) * 0.24
			local eye = (x + 7.6) ^ 2 + (y - 1.3) ^ 2
			if inside(FISH, x, y) and eye > 1.7 then
				local a, e = c:At(AZ, EL, x, y)
				local up = smooth(4, -4, y)
				minnow(c, a, e, 1.72, rgb(0x3AA6C4):Lerp(rgb(0xA8FFEC), up), -1, (luck(k, row) - 0.5) * 14)
			end
		end
	end
	local a, e = c:At(AZ, EL, -7.6, 1.3)
	c:Glow(a, e, 3, 3, LAMP, 0.5, true)
	minnow(c, a, e, 2.3, LAMP, -1, 0)
	for _, q in { { 72, 13, PINK, 1 }, { 119, 21, LIME, -1 }, { 164, 24, LAMP, 1 }, { 262, 25, AQUA, -1 } } do
		for k = 0, 6 do
			local x, y = (k % 4) * 2.3 + 1.1 * (k // 4), (k // 4) * 1.5 + 0.8 * sin(k * 2.1)
			minnow(
				c,
				q[1] :: any + x,
				q[2] :: any + y,
				1.5,
				(q[3] :: any):Lerp(HAZE, 0.25),
				q[4] :: any,
				5 * sin(k)
			)
		end
	end
	-- And one of them has been thinking of something else.
	a, e = c:At(AZ, EL, 3.4, 8.4)
	c:Glow(a, e, 2.6, 2.6, PINK, 0.45, true)
	minnow(c, a, e, 2, PINK, 1, 14)
end

-- ─── In front ───────────────────────────────────────────────────────────────────────

local function octopus(c: any)
	local p = pen(c, 23.4, -12.4, 1, 0)
	local SKIN: Tones = { rgb(0xFFD0A0), rgb(0xF08E6E), rgb(0xA4486E) }
	local SOCKS = { RED, SEA, LILAC, SAND }
	-- Eight arms, eight socks, and no two of them make a pair.
	local ENDS = { { 4.2, 11.4 }, { 7, 8.4 }, { 8.2, 4.8 }, { 7, 1.4 } }
	for i = 0, 7 do
		local side = if i < 4 then -1 else 1
		local q = ENDS[i % 4 + 1]
		local x1, y1 = side * q[1], q[2]
		local line = spline({
			side * 0.9,
			4.4,
			side * (1.6 + q[1] * 0.35),
			3 + q[2] * 0.22,
			x1 - side * 0.8,
			y1 - 1.2,
			x1,
			y1,
		}, 5)
		p.part(function()
			p.poly(
				hose(line, function(t)
					return 0.66 * (1 - 0.5 * t)
				end),
				SKIN[2]
			)
		end)
		p.line(line, 0.24, SKIN[1], 0.8)
		local of = SOCKS[(i * 3 + i // 4) % 4 + 1]
		p.part(function()
			p.poly({
				x1 - 0.6 * side,
				y1 + 0.5,
				x1 + 0.6 * side,
				y1 + 0.5,
				x1 + 0.6 * side,
				y1 - 1,
				x1 + 1.6 * side,
				y1 - 1.3,
				x1 + 1.6 * side,
				y1 - 2.1,
				x1 - 0.1 * side,
				y1 - 2.1,
				x1 - 0.6 * side,
				y1 - 1.5,
			}, of[2])
		end)
		p.line({ x1 - 0.42, y1, x1 + 0.42, y1 }, 0.34, of[1])
		p.line({ x1 - 0.42, y1 - 0.75, x1 + 0.42, y1 - 0.75 }, 0.34, of[1])
		p.dot(x1 + 1.25 * side, y1 - 1.7, 0.3, 0.32, of[1])
	end
	boulder(p, 0, -0.6, 3.6)
	p.part(function()
		p.lump(0, 8, 3.1, 3.4, SKIN)
		p.lump(0, 4.8, 2.3, 1.6, SKIN)
	end)
	for s = -1, 1, 2 do
		p.dot(s * 1.15, 7.4, 0.7, 0.86, WHITE)
		p.dot(s * 1.1, 7.1, 0.38, 0.5, INK)
		p.dot(s * 2, 6.2, 0.5, 0.32, PINK, 0.8)
	end
	p.arc(0, 6.2, 0.55, 0.22, 200, 340, INK)
	-- The needles, and the wool.
	p.part(function()
		p.rod({ -2.5, 2, 1.5, 4.8 }, 0.26, CREAM[1])
		p.rod({ 2.5, 2, -1.5, 4.8 }, 0.26, CREAM[1])
		p.oval(3.4, 0.4, 1.4, 1.4, ROSE[2])
	end)
	p.arc(3.4, 0.4, 0.86, 0.2, 20, 200, ROSE[1])
	p.arc(3.7, 0.2, 0.74, 0.2, 120, 330, ROSE[1])
	p.lamp(-3.4, 0.6, 0.45, LAMP)
end

local function crab(p: any, x: number, y: number, s: number)
	p.part(function()
		for k = -1, 1, 2 do
			for i = 0, 2 do
				p.rod({
					x + k * 0.9 * s,
					y,
					x + k * (1.9 + 0.35 * i) * s,
					y + (0.35 - 0.3 * i) * s,
					x + k * (2.1 + 0.45 * i) * s,
					y - (0.9 + 0.1 * i) * s,
				}, 0.26 * s, SAND[2])
			end
			p.rod(
				{ x + k * 1.1 * s, y + 0.3 * s, x + k * 1.9 * s, y + 1.1 * s, x + k * 1.5 * s, y + 2 * s },
				0.36 * s,
				SAND[2]
			)
			p.oval(x + k * 1.45 * s, y + 2.2 * s, 0.6 * s, 0.45 * s, SAND[1])
		end
		p.lump(x, y, 1.5 * s, 1 * s, SAND)
	end)
	for k = -1, 1, 2 do
		p.dot(x + k * 0.5 * s, y + 0.45 * s, 0.32 * s, 0.36 * s, WHITE)
		p.dot(x + k * 0.5 * s, y + 0.5 * s, 0.17 * s, 0.2 * s, INK)
	end
end

local function sofa(c: any)
	local p = pen(c, 76.5, -12.6, 1, 0, { turn = -4 })
	crab(p, -3.4, 0.6, 1.05)
	crab(p, 3.4, 0.6, 1.05)
	p.part(function()
		p.poly(rounded(-5, 4.4, 5, 8.6, 1.2), LILAC[2])
		p.poly(rounded(-5.8, 2.8, 5.8, 5.2, 0.5), LILAC[2])
		p.poly(rounded(-6.4, 2.8, -4.4, 6.6, 0.9), LILAC[2])
		p.poly(rounded(4.4, 2.8, 6.4, 6.6, 0.9), LILAC[2])
	end)
	p.flat(rounded(-5.6, 2.9, 5.6, 3.7, 0.4), LILAC[1], 0.9)
	p.flat(rounded(-4.2, 5.2, -0.1, 7.8, 0.6), LILAC[1], 0.4)
	p.flat(rounded(0.1, 5.2, 4.2, 7.8, 0.6), LILAC[1], 0.4)
	p.part(function()
		p.poly({ 1.4, 5, 3.6, 5.4, 3.2, 7.4, 1, 7 }, LAMP)
	end)
	p.dot(2.3, 6.2, 0.45, 0.45, ROSE[2])
end

local function teacup(c: any)
	local p = pen(c, 121.6, -12, 1, 0)
	-- The old house stands empty, the door open.
	snail(p, 5.4, 1.2, 1.7, SAND, 1)
	p.dot(7.4, 0.3, 0.6, 0.6, rgb(0x0B2A48))
	p.part(function()
		for k = -2, 2 do
			if k ~= 0 then
				p.rod({ k * 0.8, 0.6, k * 1.5, 0.2, k * 1.7, -1 }, 0.42, RED[2])
			end
		end
	end)
	p.part(function()
		p.poly(spline({ -3, 5, 3, 5, 2.8, 2.6, 1.6, 0.8, -1.6, 0.8, -2.8, 2.6 }, 4, true), WHITE)
		p.arc(3.2, 3.4, 1, 0.5, -90, 90, WHITE)
		p.oval(0, 5, 3, 0.75, CREAM[2])
	end)
	p.arc(3.1, 3.4, 1.1, 0.5, -80, 80, WHITE)
	p.dot(0, 5, 2.4, 0.46, rgb(0x0B2A48))
	p.line({ -2.7, 3.2, -1.4, 2.8, 0, 2.7, 1.4, 2.8, 2.7, 3.2 }, 0.4, SEA[2])
	for k = -2, 2 do
		p.dot(k * 0.9, 1.9 + 0.1 * abs(k), 0.27, 0.27, ROSE[2])
	end
	for s = -1, 1, 2 do -- it looks out at the top and is content
		p.part(function()
			p.rod({ s * 0.4, 4.8, s * 0.75, 6.8 }, 0.32, RED[2])
			p.oval(s * 0.8, 7.2, 0.62, 0.66, WHITE)
		end)
		p.dot(s * 0.8 + 0.1, 7.2, 0.3, 0.36, INK)
	end
	p.lamp(8.8, -0.4, 0.34, LAMP)
end

-- ─── The land ───────────────────────────────────────────────────────────────────────

-- Mountains of coral: { azimuth, height, half its width }.
local FAR = {
	{ 32, 13, 17 },
	{ 74, 9, 13 },
	{ 118, 14, 15 },
	{ 160, 8, 16 },
	{ 200, 13, 14 },
	{ 233, 6, 14 },
	{ 262, 15, 14 },
	{ 300, 8, 16 },
	{ 340, 15, 13 },
}
local HALF = {
	{ 26, 5, 12 },
	{ 68, 7, 10 },
	{ 86, 4, 14 },
	{ 124, 6.4, 10 },
	{ 170, 5, 13 },
	{ 206, 6, 10 },
	{ 240, 3, 14 },
	{ 258, 6.6, 10 },
	{ 292, 5, 12 },
	{ 314, 4, 12 },
	{ 343, 6.6, 9 },
}

local function massif(list: { { number } }, low: number, seed: number): (number) -> number
	return function(az: number): number
		local top = 0
		for _, m in list do
			local d = apart(az, m[1]) / m[3]
			if d * d < 1 then
				-- Lumps on lumps, for coral has no sharp edge anywhere.
				local a = rad(az)
				local rough = abs(noise(cos(a) * 11 + seed, sin(a) * 11, 0.5)) * 2.2
					+ abs(noise(cos(a) * 29, sin(a) * 29 + seed, 3.5)) * 0.8
				local h = m[2] * (1 - d * d) ^ 1.3
				top = max(top, h * (0.8 + 0.28 * rough))
			end
		end
		return low + top
	end
end

local function flora(
	c: any,
	list: { { number } },
	top: (number) -> number,
	far: number,
	seed: number,
	size: number
)
	local TIPS = { AQUA, PINK, LIME, AQUA, LAMP }
	for i, m in list do
		for k = 1, 3 do
			local az = m[1] + (k - 2) * m[3] * 0.36 + 2.4 * (luck(seed + i, k) - 0.5)
			local p = pen(c, az, top(az) - 0.5, size, far, { edge = 0.05 })
			local high = 2.6 + 2.6 * luck(seed + i, k + 9) + (if k == 2 then 1.4 else 0)
			coral(
				p,
				0,
				0,
				high,
				ROCK,
				TIPS[(i + k) % 5 + 1],
				if high > 4 then 3 else 2,
				i * 3 + k + seed,
				30,
				0.42
			)
		end
	end
end

-- ─── The sea floor, seen from above ─────────────────────────────────────────────────

-- It is flat and one deep below us: a place on it, x to the right of azimuth 0 and y ahead.
local function onfloor(x: number, y: number): (number, number)
	return deg(atan2(x, y)), -deg(atan2(1, sqrt(x * x + y * y)))
end

local TRENCH =
	curve({ -5, 1.1, -2.2, 0.46, -1, 0.24, -0.3, -0.2, 0.45, -0.56, 1.3, -0.5, 2.4, -0.9, 5, -1.5 })

-- { x, y, radius, light }
local GARDENS = {
	{ -1.02, 1.02, 0.36, PINK },
	{ -0.32, 1.75, 0.36, LIME },
	{ -1.05, -0.5, 0.36, AQUA },
	{ 0.72, -1.15, 0.36, PINK },
	{ 1.5, -0.02, 0.3, LIME },
	{ -0.35, -1.45, 0.4, LAMP },
	{ -2.2, -0.1, 0.42, LIME },
	{ 1.75, -1.6, 0.42, AQUA },
	{ -1.9, 1.7, 0.42, AQUA },
}

local STREETS = {
	{ 0.42, 0.42, 0.66, 0.44, 0.84, 0.68, 1.25, 0.8, 1.55, 1.25, 2.2, 1.5, 2.9, 2.2 },
	{ 0.42, 0.42, 0.36, 0.74, 0.54, 1.02, 0.7, 1.45, 0.42, 1.9, 0.6, 2.7 },
	{ 1.25, 0.8, 1.7, 0.55, 2.3, 0.66, 3, 0.4 },
	{ 0.7, 1.45, 1.15, 1.5, 1.4, 1.95, 1.3, 2.6 },
	{ 0.54, 1.02, 0.84, 1.04, 1.02, 0.86, 1.06, 0.74 },
	{ 1.15, 1.5, 1.2, 1.3, 1.42, 1.1 },
}

local function spot(c: any, x: number, y: number, r: number, colour: Color3, alpha: number?, soft: number?)
	local az, el = onfloor(x, y)
	local s = sin(rad(-el))
	c:Oval(az, el, deg(r) * s, deg(r) * s * s, colour, alpha, soft)
end

local function bottom(c: any)
	local PALE, DIM, DEEP = rgb(0x52B8B0), rgb(0x176684), rgb(0x0C3C60)
	c:Field(-90, -11, 0.9, function(az, el)
		local away = 1 / math.tan(rad(clamp(-el, 1, 89.95)))
		local x, y = away * sin(rad(az)), away * cos(rad(az))
		-- Broad light and dark, then ripples where one can see them.
		local n = clamp(
			noise(x * 1.1 + 3, y * 1.1, 6.2) * 1.5 + noise(x * 2.6, y * 2.6 + 5, 2.2) * 0.5 + 0.46,
			0,
			1
		)
		local base = DEEP:Lerp(DIM, smooth(-80, -20, el) * 0.8 + 0.2):Lerp(PALE, 0.62 * n * n)
		local bend = noise(x * 1.3, y * 1.3, 9) * 6
		local wave = sin((x * 0.8 + y * 0.6) * 34 + bend * 1.3) * smooth(-34, -52, el)
			+ sin(math.log(max(away, 0.05)) * 26 + bend) * smooth(-48, -34, el) * smooth(-14, -21, el)
		local k = 1 + 0.12 * wave * (0.45 + n)
		return base.R * k, base.G * k, base.B * k, smooth(-11, -17, el)
	end)
end

-- A crack in the floor: terraces that go down, and at the bottom something shines.
local function trench(c: any)
	local line = {}
	for i = 0, 260 do
		local x = -3.9 + 7.1 * i / 260
		table.insert(line, x)
		table.insert(line, TRENCH(x))
	end
	for k = 12, 248, 17 do
		local az, el = onfloor(line[k * 2 + 1], line[k * 2 + 2])
		local s = sin(rad(-el))
		c:Glow(az, el, 22 * s, 20 * s * s, AQUA, 0.13, true)
	end
	-- { share of the width, colour, alpha }: two terraces, then light that gets stronger the deeper it is.
	local steps: { { any } } = {
		{ 1.16, rgb(0x4FB4B0), 0.2 },
		{ 1.08, rgb(0x4FB4B0), 0.22 },
		{ 1, rgb(0x0E4666), 0.6 },
		{ 0.96, rgb(0x0D4260), 1 },
		{ 0.8, rgb(0x0A3252), 0.6 },
		{ 0.76, rgb(0x0A3050), 1 },
	}
	local dark, light = rgb(0x0A3654), rgb(0x3CCFC0)
	for k = 0, 8 do
		local tone = dark:Lerp(light, (k / 8) ^ 1.3)
		table.insert(steps, { 0.6 - 0.062 * k, tone, 0.85 })
	end
	table.insert(steps, { 0.06, rgb(0xA6FFEA), 0.6 })
	for i, q in steps do
		local outline = hose(line, function(t)
			local ends = smooth(0, 0.16, t) * smooth(1, 0.84, t)
			local rough = 1 + 0.42 * noise(t * 24, i * 0.12, 1.7) + 0.16 * noise(t * 60, i * 0.2, 4)
			-- The light lies in pools, not in a tube.
			local pool = if i > 9 then clamp(0.85 + 1.5 * noise(t * 17, 5.5, 0.3), 0.25, 1.7) else 1
			return 0.165 * ends * q[1] * rough * pool + 0.001
		end)
		-- Once around below us without a jump from 360 to 0.
		local points: { number }, last: number? = {}, nil
		for k = 1, #outline, 2 do
			local az, el = onfloor(outline[k], outline[k + 1])
			local on = if last then last + apart(az, last) else az
			last = on
			table.insert(points, on)
			table.insert(points, el)
		end
		c:Fill(points, q[2], q[3])
	end
	for k = 1, 26 do -- what rises out of it
		local i = 24 + floor(212 * luck(k, 95))
		local x, y = line[i * 2 + 1] + 0.16 * (luck(k, 96) - 0.5), line[i * 2 + 2] + 0.2 * (luck(k, 97) - 0.5)
		local az, el = onfloor(x, y)
		lamp(c, az, el, 0.2 + 0.2 * luck(k, 98), if k % 4 == 0 then LIME else AQUA, 0.8)
	end
end

local function garden(c: any, x: number, y: number, r: number, light: Color3, seed: number)
	local az, el = onfloor(x, y)
	local s = sin(rad(-el))
	c:Glow(az, el, deg(r) * s * 1.6, deg(r) * s * s * 1.6, light, 0.36)
	local OF = { ROSE, LILAC, SEA, SAND }
	local function bush(cx: number, cy: number, size: number, of: Tones, kind: number, n: number)
		spot(c, cx + size * 0.12, cy - size * 0.14, size * 1.12, INK, 0.4)
		if kind == 0 then -- a round one with folds
			spot(c, cx, cy, size, of[3])
			spot(c, cx, cy, size * 0.84, of[2])
			spot(c, cx, cy, size * 0.5, of[3], 0.7)
			spot(c, cx, cy, size * 0.3, light:Lerp(WHITE, 0.3))
			return
		end
		-- A star of branches, with light in the tips.
		local count = 6 + n % 3
		for pass = 1, 2 do
			for k = 1, count do
				local a = (k / count + luck(n, k) * 0.09) * 2 * pi + n
				local q = size * (0.92 + 0.3 * luck(n, k + 9))
				local tx, ty = cx + q * cos(a), cy + q * sin(a)
				if pass == 1 then
					local a0, e0 = onfloor(cx, cy)
					local a1, e1 = onfloor(tx, ty)
					c:Line({ a0, e0, a0 + apart(a1, a0), e1 }, deg(size) * 0.3 * s ^ 1.5, of[2])
				else
					spot(c, tx, ty, size * 0.2, light:Lerp(WHITE, 0.35))
				end
			end
		end
		spot(c, cx, cy, size * 0.36, of[1])
	end
	for ring = 3, 1, -1 do
		local count = ring * 5
		for k = 1, count do
			local n = seed * 17 + ring * 31 + k
			local a = (k + ring * 0.37 + 0.5 * luck(n, 1)) / count * 2 * pi
			local q = r * (0.3 * ring + 0.1 * (luck(n, 2) - 0.5))
			if luck(n, 3) > 0.16 then
				bush(
					x + q * cos(a),
					y + q * sin(a),
					r * (0.075 + 0.075 * luck(n, 4)),
					OF[(floor(luck(n, 5) * 2.4) + seed) % 4 + 1],
					n % 2,
					n
				)
			end
		end
	end
	bush(x, y, r * 0.2, OF[seed % 4 + 1], 1, seed)
	local gx, ge = onfloor(x, y)
	c:Glow(gx, ge, deg(r) * s * 0.7, deg(r) * s * s * 0.7, light, 0.22, true)
end

local function streets(c: any)
	local az, el = onfloor(1, 1)
	c:Glow(az, el, 36, 24, LAMP, 0.2)
	local lines = {}
	for i, s in STREETS do
		lines[i] = spline(s, 9)
	end
	spot(c, 0.42, 0.42, 0.1, rgb(0x0F4D6E), 0.7)
	for pass = 1, 2 do
		for _, line in lines do
			for i = 1, #line - 3, 2 do
				local a0, e0 = onfloor(line[i], line[i + 1])
				local a1, e1 = onfloor(line[i + 2], line[i + 3])
				local w = deg(if pass == 1 then 0.05 else 0.03) * sin(rad(-e0)) ^ 1.5
				c:Line(
					{ a0, e0, a1, e1 },
					w,
					if pass == 1 then rgb(0x0F4D6E) else rgb(0xB79C86),
					if pass == 1 then 0.7 else 0.8
				)
			end
		end
	end
	-- The square, with a well of light in the middle.
	spot(c, 0.42, 0.42, 0.082, rgb(0xD8B98C))
	spot(c, 0.42, 0.42, 0.045, SEA[3])
	spot(c, 0.42, 0.42, 0.033, AQUA)
	local wa, we = onfloor(0.42, 0.42)
	c:Glow(wa, we, 5, 4, AQUA, 0.5, true)
	local OF = { ROSE, CREAM, LILAC, SAND, SEA }
	local built = { { 0.42, 0.42, 0.09 } }
	for n, line in lines do
		for i = 3, #line - 3, 4 do
			for side = -1, 1, 2 do
				local dx, dy = line[i + 2] - line[i], line[i + 3] - line[i + 1]
				local long = max(sqrt(dx * dx + dy * dy), 1e-6)
				local r = 0.034 + 0.026 * luck(n * 3 + side, i)
				local off = r + 0.03 + 0.02 * luck(n + side, i + 5)
				local x, y = line[i] - side * dy / long * off, line[i + 1] + side * dx / long * off
				local free = luck(n * 7 + side, i + 2) > 0.18
				for _, b in built do
					free = free and (b[1] - x) ^ 2 + (b[2] - y) ^ 2 > (b[3] + r + 0.012) ^ 2
				end
				if free then
					table.insert(built, { x, y, r })
					local a, e = onfloor(x, y)
					local s = sin(rad(-e))
					local raw = OF[(i + n * 2 + side) % 5 + 1]
					local dim = 0.22 + 0.2 * luck(i, n) -- asleep, most of them
					local shade = rgb(0x0E3E62)
					local of = { raw[1]:Lerp(shade, dim), raw[2]:Lerp(shade, dim), raw[3]:Lerp(shade, dim) }
					c:Glow(a, e, deg(r) * s * 3, deg(r) * s * s * 3, LAMP, 0.34)
					spot(c, x + r * 0.18, y - r * 0.24, r * 1.12, INK, 0.5)
					spot(c, x, y, r, of[3])
					spot(c, x - r * 0.06, y + r * 0.05, r * 0.9, of[2])
					-- Its winding, up to the point.
					spot(c, x + r * 0.12, y + r * 0.1, r * 0.62, of[3], 0.8)
					spot(c, x + r * 0.14, y + r * 0.12, r * 0.5, of[2])
					spot(c, x + r * 0.2, y + r * 0.16, r * 0.24, of[1])
					-- Somebody is at home.
					local la, le = onfloor(x + side * dy / long * r * 0.9, y - side * dx / long * r * 0.9)
					lamp(c, la, le, max(deg(r) * 0.2 * sin(rad(-le)), 0.16), LAMP, 0.95)
				end
			end
		end
	end
end

-- What lies about on the sand between here and there.
local function strand(c: any)
	local function free(x: number, y: number): boolean
		if abs(y - TRENCH(clamp(x, -4.9, 4.9))) < 0.3 and abs(x) < 3.8 then
			return false
		end
		for _, g in GARDENS do
			if (g[1] - x) ^ 2 + (g[2] - y) ^ 2 < (g[3] * 1.15) ^ 2 then
				return false
			end
		end
		if x > -0.25 and x < 0.5 and y > 0.4 and y < 1.15 then -- the ray and its shadow
			return false
		end
		return not (x > 0.2 and y > 0.2 and abs(x - y) < 1.2 and x < 2.4)
	end
	local lying = {}
	for k = 1, 210 do
		local el = -13.6 - 40 * luck(k, 101) ^ 1.9
		local az = k * 137.508
		local away = 1 / math.tan(rad(-el))
		if not free(away * sin(rad(az)), away * cos(rad(az))) then
			continue
		end
		local size = 0.5 + 0.9 * smooth(-12, -46, el) + 0.35 * luck(k, 102)
		local flat = 0.35 + 0.55 * sin(rad(-el))
		local alone = true
		for _, o in lying do
			local dx, dy = apart(az, o[1]) * cos(rad(el)), el - o[2]
			alone = alone and dx * dx + dy * dy > (2.2 * (size + o[3])) ^ 2
		end
		if not alone then
			continue
		end
		table.insert(lying, { az, el, size })
		local kind = k % 6
		c:Oval(az + size * 0.3, el - size * 0.25, size * 1.4, size * 0.8 * flat, INK, 0.28, 0.6)
		if kind == 0 then -- a starfish
			local colour = ({ LAMP, PINK, rgb(0xFFA060) })[k % 3 + 1]
			local star = Brushes.star(5, size * 1.25, size * 0.56)
			local co, si = cos(k), sin(k)
			for i = 1, #star, 2 do
				star[i], star[i + 1] =
					star[i] * co - star[i + 1] * si, (star[i] * si + star[i + 1] * co) * flat
			end
			star = spline(star, 2, true)
			c:Glow(az, el, size * 3.2, size * 3.2 * flat, colour, 0.34)
			c:Shape(az, el, star, colour:Lerp(NIGHT, 0.24), 1)
			c:Shape(az, el, star, colour, 1, 0, 0.74)
		elseif kind == 1 or kind == 4 then -- grass that leans to the light
			for i = -2, 2 do
				local a0, e0 = c:At(az, el, i * 0.3 * size, 0)
				local a1, e1 = c:At(az, el, (i * 0.42 + 0.2 * sin(k)) * size, (1.1 - 0.12 * i * i) * size)
				local a2, e2 = c:At(az, el, (i * 0.75 + 0.5 * sin(k)) * size, (2 - 0.3 * abs(i)) * size)
				c:Line({ a0, e0, a1, e1, a2, e2 }, 0.26 * size, LEAF[if i % 2 == 0 then 2 else 1])
			end
			if kind == 4 then
				local a, e = c:At(az, el, 0.5 * sin(k) * size, 2.1 * size)
				lamp(c, a, e, 0.2 * size, LIME, 0.9)
			end
		elseif kind == 2 then -- pebbles
			c:Oval(az, el, size, size * 0.72 * flat, ROCK[1])
			c:Oval(az, el + 0.14 * size, size * 0.9, size * 0.58 * flat, ROCK[2])
			c:Oval(az + 1.3 * size, el - 0.2 * size, size * 0.5, size * 0.4 * flat, ROCK[1])
			c:Oval(az + 1.3 * size, el - 0.1 * size, size * 0.42, size * 0.3 * flat, ROCK[3])
		elseif kind == 3 then -- an anemone
			local colour = ({ PINK, AQUA, LIME })[k % 3 + 1]
			c:Glow(az, el + 0.5 * size, size * 2.8, size * 2.2, colour, 0.3, true)
			for i = -3, 3 do
				local a1, e1 = c:At(az, el, i * 0.36 * size, (1.25 - 0.07 * i * i) * size)
				c:Line({ az, el, a1, e1 }, 0.24 * size, colour:Lerp(rgb(0x1A5C86), 0.4))
				c:Disc(a1, e1, 0.2 * size, colour:Lerp(WHITE, 0.3))
			end
			c:Oval(az, el, 0.6 * size, 0.36 * size, colour:Lerp(rgb(0x1A4C78), 0.55))
		else -- a small shell
			c:Oval(az, el, size * 0.8, size * 0.66 * flat, SAND[2])
			c:Oval(az - 0.1 * size, el - 0.06 * size, size * 0.52, size * 0.42 * flat, CREAM[1])
			c:Oval(az, el + 0.04 * size, size * 0.26, size * 0.2 * flat, SAND[3])
		end
	end
end

local MANTA = spline({
	0,
	7,
	1.6,
	6.6,
	2.4,
	8.4,
	3.4,
	6.4,
	7,
	3.4,
	12.6,
	-1.6,
	13.4,
	-3.2,
	8,
	-2.4,
	3.4,
	-4.6,
	0.8,
	-6.4,
	0,
	-7,
	-0.8,
	-6.4,
	-3.4,
	-4.6,
	-8,
	-2.4,
	-13.4,
	-3.2,
	-12.6,
	-1.6,
	-7,
	3.4,
	-3.4,
	6.4,
	-2.4,
	8.4,
	-1.6,
	6.6,
}, 4, true)

local function manta(c: any)
	-- Its shadow is much larger than itself.
	feather(c, 4, -54, MANTA, rgb(0x04182E), 0.6, 24, 1.34, 0.17)
	local p = pen(c, 348, -44, 0.86, 0, { turn = 24, edge = 0.22 })
	p.part(function()
		p.rod(spline({ 0, -6, 0.8, -10, -0.4, -13, 1, -16 }, 4), 0.4, rgb(0x2C6CA8))
		p.poly(MANTA, rgb(0x2C6CA8))
	end)
	p.flat(
		spline({ 0, 5.6, 5.4, 2.6, 9.6, -1, 5, -1.4, 0, -4.4, -5, -1.4, -9.6, -1, -5.4, 2.6 }, 4, true),
		rgb(0x1D4C86)
	)
	p.line(spline({ 3.6, 5.8, 7, 3, 12.2, -1.6 }, 4), 0.34, SEA[1], 0.9)
	p.line(spline({ -3.6, 5.8, -7, 3, -12.2, -1.6 }, 4), 0.34, SEA[1], 0.9)
	for k = 0, 3 do
		for s = -1, 1, 2 do
			p.lamp(s * (1.6 + k * 2.1), 2.2 - k * 0.95, 0.42 - k * 0.05, AQUA, 0.9)
		end
	end
	p.dot(2.5, 6, 0.36, 0.36, WHITE)
	p.dot(-2.5, 6, 0.36, 0.36, WHITE)
end

-- ─── Overhead ───────────────────────────────────────────────────────────────────────

-- A dark shape against the paler water, light along its underside.
local function shadow(
	c: any,
	az: number,
	el: number,
	points: { number },
	size: number,
	turn: number,
	alpha: number,
	belly: { number }
)
	feather(c, az, el, points, rgb(0x2F8FA4), 0.24 * alpha, turn, size * 1.09, 0.09)
	feather(c, az, el, points, NIGHT:Lerp(rgb(0x0C3656), 1 - alpha), 0.94, turn, size, 0.045)
	-- The light comes from below, so its belly shines a little.
	feather(c, az, el, belly, rgb(0x3FA9B8), 0.34 * alpha, turn, size * 0.72, 0.36)
end

-- A whale from below: its nose to the left.
local SWIMMER = spline({
	-14.6,
	0,
	-13,
	2.6,
	-8,
	4.1,
	-4.6,
	4.2,
	-3,
	7.4,
	0.4,
	10,
	1.4,
	9.4,
	-0.6,
	6,
	-0.2,
	3.7,
	5,
	2,
	10,
	0.8,
	13,
	3.4,
	16,
	5,
	15.4,
	2.4,
	14.2,
	0,
	15.4,
	-2.4,
	16,
	-5,
	13,
	-3.4,
	10,
	-0.8,
	5,
	-2,
	-0.2,
	-3.7,
	-0.6,
	-6,
	1.4,
	-9.4,
	0.4,
	-10,
	-3,
	-7.4,
	-4.6,
	-4.2,
	-8,
	-4.1,
	-13,
	-2.6,
}, 4, true)
local THROAT =
	spline({ -13.4, 0, -11, 2.4, -6, 3, 0, 2.4, 6, 0.8, 9, 0, 6, -0.8, 0, -2.4, -6, -3, -11, -2.4 }, 3, true)
local WINGS = spline({ 0, 5.6, 4.6, 3.2, 10, -1, 4, -1.6, 0, -5, -4, -1.6, -10, -1, -4.6, 3.2 }, 3, true)

-- Jellyfish on their way up, seen from above: a soft round thing with light in the middle and a fringe.
local function parasols(c: any)
	for _, q in
		{
			{ 322, -69, 5, PINK },
			{ 78, -73, 4.2, AQUA },
			{ 222, -56, 4.6, LIME },
			{ 18, -65, 3, AQUA },
			{ 150, -47, 3.6, PINK },
		}
	do
		local az, el, r, colour = q[1] :: number, q[2] :: number, q[3] :: number, q[4] :: Color3
		c:Glow(az, el, r * 2.6, r * 2.6, colour, 0.22, true)
		c:Disc(az, el, r, colour:Lerp(rgb(0x145078), 0.45), 0.6, 0.35)
		c:Disc(az, el, r * 0.8, colour:Lerp(rgb(0x145078), 0.65), 0.55, 0.5)
		c:Disc(az, el, r * 0.46, colour:Lerp(WHITE, 0.45), 0.6, 1)
		for k = 0, 10 do
			local way = rad(k * 360 / 11 + az)
			local a, e = c:At(az, el, r * 1.04 * cos(way), r * 1.04 * sin(way))
			c:Disc(a, e, r * 0.17, colour:Lerp(WHITE, 0.2), 0.6, 0.6)
		end
	end
end

local function overhead(c: any)
	surface(c, {
		{ 32, 60, 24, 0.55 },
		{ 252, 60, 26, 0.5 },
		{ 122, 56, 22, 0.48 },
		{ 152, 52, 18, 0.4 },
		{ 330, 54, 18, 0.42 },
	})
	-- Two whales on their way.
	local function giant(az: number, el: number, size: number, turn: number, alpha: number)
		shadow(c, az, el, SWIMMER, size, turn, alpha, THROAT)
		if size > 0.6 then
			for k = -1, 1 do
				local a, e = c:At(
					az,
					el,
					(-7 * cos(rad(turn)) - k * 1.5 * sin(rad(turn))) * size,
					(-7 * sin(rad(turn)) + k * 1.5 * cos(rad(turn))) * size
				)
				c:Oval(a, e, 5 * size, 0.62 * size, NIGHT, 0.55 * alpha, 0.8, turn)
			end
		end
	end
	giant(254, 57, 0.98, 205, 1)
	giant(231, 47, 0.42, 200, 0.75)
	-- From below every ray smiles.
	local function ray(az: number, el: number, size: number, turn: number, alpha: number)
		shadow(c, az, el, MANTA, size, turn, alpha, WINGS)
		local p = pen(c, az, el, size, 0, { turn = turn })
		local tail = hose(spline({ 0, -5.6, 0.7, -9, -0.4, -12, 0.8, -15 }, 4), function(t)
			return 0.75 * (1 - t) + 0.1
		end)
		feather(c, az, el, tail, NIGHT, 0.85 * alpha, turn, size, 0.03)
		if size > 0.8 then
			local smile = hose(spline({ -2.2, 4.3, -1.2, 3.3, 0, 2.9, 1.2, 3.3, 2.2, 4.3 }, 4), function(t)
				return 0.16 + 0.32 * sin(pi * t)
			end)
			feather(c, az, el, smile, NIGHT, 0.9, turn, size, 0.03)
			for s = -1, 1, 2 do
				local a, e = p.place(s * 2.2, 5.5)
				c:Disc(a, e, 0.75, NIGHT, 0.9, 0.6)
			end
		end
	end
	ray(122, 55, 0.98, 38, 1)
	ray(148, 47, 0.44, 48, 0.8)
	ray(160, 57, 0.36, 44, 0.7)
	ray(331, 53, 0.6, -30, 0.8)
	-- Somebody is up there with a fishing line: the bottom of a boat, a keel, a rudder.
	local HULL_BELOW =
		spline({ -11, 0, -8, 2.7, 0, 3.9, 7, 3.2, 9.6, 2, 9.6, -2, 7, -3.2, 0, -3.9, -8, -2.7 }, 4, true)
	shadow(c, 32, 61, HULL_BELOW, 1.15, 12, 1, spline({ -9, 0, 0, 2.6, 8, 1.6, 8, -1.6, 0, -2.6 }, 4, true))
	local b = pen(c, 32, 61, 1.15, 0, { turn = 12 })
	b.line({ -10, 0, 9.2, 0 }, 1.5, rgb(0x2E8CA4), 0.35)
	b.line({ -10.2, 0, 9.3, 0 }, 0.8, rgb(0x2E8CA4), 0.7)
	b.line({ 9.4, 0, 12, 0.5 }, 0.95, rgb(0x0B2C4C), 1)
	local a0, e0 = c:At(32, 61, 3, -3.6)
	local list = {}
	for k = 0, 12 do
		table.insert(list, a0 + 0.6 * sin(k / 12 * pi))
		table.insert(list, e0 + (30.6 - e0) * k / 12)
	end
	for _, q in { { 0.36, 0.2 }, { 0.17, 0.6 } } do -- in one piece, or every joint would be a bead
		local points = {}
		for i = 1, #list, 2 do
			table.insert(points, list[i] + q[1] / cos(rad(list[i + 1])))
			table.insert(points, list[i + 1])
		end
		for i = #list - 1, 1, -2 do
			table.insert(points, list[i] - q[1] / cos(rad(list[i + 1])))
			table.insert(points, list[i + 1])
		end
		c:Fill(points, rgb(0xA8E6E2), q[2])
	end
	local p = pen(c, a0, 30, 1.1, 0, { edge = 0.14 })
	p.part(function()
		p.rod({ 0, 0.8, 0, -1.6, -0.3, -2.4, -1.1, -2.6, -1.7, -2, -1.6, -1.3 }, 0.32, BONE[2])
	end)
	c:Glow(a0, 27.4, 10, 10, LAMP, 0.42, true)
	p.lamp(-0.9, -3.4, 0.9, LAMP)
	-- One is thinking about it.
	minnow(c, a0 - 5.4, 27, 3, rgb(0x6FD8EC), 1, -4)
	for _, j in
		{
			{ 82, 43, 2.1, PINK, 0.5 },
			{ 95, 51, 1.6, AQUA, 0.42 },
			{ 70, 52, 1.4, LIME, 0.36 },
			{ 172, 41, 2.1, AQUA, 0.5 },
			{ 200, 55, 1.7, PINK, 0.4 },
			{ 286, 42, 2, PINK, 0.48 },
			{ 300, 54, 1.6, LIME, 0.38 },
			{ 354, 49, 2, AQUA, 0.48 },
			{ 8, 44, 1.5, PINK, 0.4 },
		}
	do
		jelly(c, j[1], j[2], j[3], j[4] :: any, j[5], 14 * sin(j[1]))
	end
	for i, q in
		{
			{ 58, 34, 60, 0.8 },
			{ 108, 32, 46, 0.7 },
			{ 272, 30, 48, 0.75 },
			{ 344, 40, 62, 0.7 },
			{ 188, 30, 52, 0.7 },
		}
	do
		chain(c, q[1], q[2], q[3], 9, q[4], i * 3 + 30)
	end
end

return {
	Turn = 0,

	Paint = function(c: any, _look: any, rng: any)
		c:Sweep(water())
		overhead(c)
		rays(c)

		-- ─── Far away ───────────────────────────────────────────────────────────
		local far, half = massif(FAR, -1.6, 2), massif(HALF, -3.4, 7)
		flora(c, FAR, far, 0.72, 1, 0.8)
		c:Ridge({ top = far, low = -14, colour = rgb(0x0F7894), below = rgb(0x2BB4B6), fade = 13 })
		flora(c, HALF, half, 0.5, 5, 0.85)
		c:Ridge({ top = half, low = -16, colour = rgb(0x0C5E80), below = rgb(0x2AA6AE), fade = 10 })
		drift(c)
		whales(c)
		shoal(c)
		jellies(c)

		-- ─── Near ───────────────────────────────────────────────────────────────
		local function dunes(
			count: number,
			low: number,
			high: number,
			foot: number,
			light: number,
			colour: number,
			below: number,
			fade: number
		)
			local top = Brushes.bank(rng, count, low, high)
			c:Ridge({ top = top, low = foot, colour = rgb(light), below = rgb(colour), fade = 1.2 })
			c:Ridge({
				top = function(az)
					return top(az + 0.4) - 0.45
				end,
				low = foot,
				colour = rgb(colour),
				below = rgb(below),
				fade = fade,
			})
		end
		dunes(16, -5.6, -3, -16, 0x5CD8C8, 0x15758E, 0x2496A2, 6)
		skeleton(c)
		forest(c)
		wreck(c)
		submarine(c)
		dunes(13, -9.8, -7.2, -22, 0x7CEBD2, 0x1E8496, 0x135C7C, 8)
		bottom(c)
		town(c)
		squid(c)
		chimneys(c)
		cave(c)
		eel(c)
		octopus(c)
		sofa(c)
		teacup(c)

		-- ─── Below ──────────────────────────────────────────────────────────────
		trench(c)
		strand(c)
		streets(c)
		for i, g in GARDENS do
			garden(c, g[1] :: any, g[2] :: any, g[3] :: any, g[4] :: any, i)
		end
		parasols(c)
		manta(c)
	end,
}
