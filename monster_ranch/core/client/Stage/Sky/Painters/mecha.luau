--!native
-- Robot Hangar: a launch base in orbit on a bright morning. Cobalt above, peach and gold around the horizon, and below it the blue
-- planet with the sun just coming over its edge. The base is a broken ring around us: white decks that float, and on them the
-- giants, who are roosters and hens, with everything that keeps giants flying.
--
-- Where what stands (azimuth): 339 the hero in his launch tower, 20 nothing but the sunrise, 34 to 74 the runway that ends in the
-- air, 94 the dome with its roof open and the egg in it, 128 the one who hangs up his socks, 175 the one who sleeps standing, 212
-- the carrier, a hen, 253 the one who kneels and is painted, 291 the one who is only a head and two boots so far. Three depths:
-- decks at -9, smaller ones at -5, and a last row at -2 that the haze has nearly taken. Above 34 a ring of satellites (from 100 to
-- 290), a patrol of three eggs (52), a wheel that sleeps (332) and the moon (258).
-- Every light comes from the sun: whatever stands to the left of it is bright on its right side, and the other way round. White is
-- armour, petrol and coral are paint, gold is beaks and warnings.
-- Whoever looks twice: the egg above the runway has misunderstood the direction, and one island straight below is a chick.

local Brushes = require(script.Parent.Parent.Brushes)

local sin, cos, rad, deg, abs, sqrt, floor, ceil, clamp, max, min, pi, atan2 =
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
	math.atan2

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

type Tones = { Color3 } -- in the light, half, in the shade

local ARMOUR: Tones = { rgb(0xFFFFFF), rgb(0xEDF1F8), rgb(0xA8B8E0) }
local PETROL: Tones = { rgb(0x45C4CE), rgb(0x12879A), rgb(0x0C5A7C) }
local CORAL: Tones = { rgb(0xFF9C70), rgb(0xFF6238), rgb(0xC43C44) }
local GOLD: Tones = { rgb(0xFFEA9A), rgb(0xFFC02E), rgb(0xDB8A22) }
local COMB: Tones = { rgb(0xFF8468), rgb(0xF0382F), rgb(0xAE2140) }
local STEEL: Tones = { rgb(0xA9BBDF), rgb(0x7186B8), rgb(0x47588C) }
local DARK: Tones = { rgb(0x50639E), rgb(0x33427A), rgb(0x232C5A) }
local PRIMER: Tones = { rgb(0xD7DCE4), rgb(0xB4BCCB), rgb(0x8390AE) }
local CHICK: Tones = { rgb(0xFFF2A6), rgb(0xFFD54A), rgb(0xEBA02E) }

local INK = rgb(0x1C2145)
local WHITE = Color3.new(1, 1, 1)
local EYE = rgb(0x9CF6F0)
local SUNNY = rgb(0xFFD79A) -- the edge that looks at the sun
-- What the air makes of things far away: blue, against the peach behind them.
local HAZE = rgb(0xC3CDEB)

local SUN, LIMB = 20, -17 -- where it comes up, and the edge of the planet
local DECK = -9

local function smooth(from: number, to: number, x: number): number
	local u = clamp((x - from) / (to - from), 0, 1)
	return u * u * (3 - 2 * u)
end

local function apart(one: number, two: number): number
	return abs((one - two + 180) % 360 - 180)
end

-- The same number for the same place, 0 to 1.
local function luck(a: number, b: number): number
	local v = sin(a * 12.9898 + b * 78.233) * 43758.5453
	return v - floor(v)
end

-- ─── Outlines ───────────────────────────────────────────────────────────────────────

-- Corners rounded off.
local function soften(points: { number }, times: number, share: number?): { number }
	local k = share or 0.2
	for _ = 1, times do
		local list, n = {}, #points
		for i = 1, n, 2 do
			local j = i % n + 2
			if j > n then
				j = 1
			end
			local x0, y0, x1, y1 = points[i], points[i + 1], points[j], points[j + 1]
			table.insert(list, x0 * (1 - k) + x1 * k)
			table.insert(list, y0 * (1 - k) + y1 * k)
			table.insert(list, x0 * k + x1 * (1 - k))
			table.insert(list, y0 * k + y1 * (1 - k))
		end
		points = list
	end
	return points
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

-- What of an outline lies where x * nx + y * ny > d.
local function clip(points: { number }, nx: number, ny: number, d: number): { number }
	local list, n = {}, #points
	for i = 1, n, 2 do
		local j = if i + 2 > n then 1 else i + 2
		local x0, y0, x1, y1 = points[i], points[i + 1], points[j], points[j + 1]
		local a, b = x0 * nx + y0 * ny - d, x1 * nx + y1 * ny - d
		if a >= 0 then
			table.insert(list, x0)
			table.insert(list, y0)
		end
		if (a >= 0) ~= (b >= 0) then
			local t = a / (a - b)
			table.insert(list, x0 + (x1 - x0) * t)
			table.insert(list, y0 + (y1 - y0) * t)
		end
	end
	return list
end

-- A feather or a fin: from a root, so long and wide, in a direction, bent.
local function leaf(x: number, y: number, long: number, wide: number, turn: number, bend: number): { number }
	local left, right = {}, {}
	for k = 0, 10 do
		local t = k / 10
		local a = rad(turn + bend * t)
		local cx, cy =
			x + long * t * cos(rad(turn + bend * t * 0.5)), y + long * t * sin(rad(turn + bend * t * 0.5))
		local w = wide * (0.42 + 0.58 * sin(pi * min(t * 1.15, 1) ^ 0.8)) * sqrt(max(1 - t ^ 5, 0)) / 2
		table.insert(left, { cx - sin(a) * w, cy + cos(a) * w })
		table.insert(right, 1, { cx + sin(a) * w, cy - cos(a) * w })
	end
	local list = {}
	for _, side in { left, right } do
		for _, q in side do
			table.insert(list, q[1])
			table.insert(list, q[2])
		end
	end
	return list
end

-- ─── A pen for armour ───────────────────────────────────────────────────────────────

-- Everything stands on (az, el); x and y are degrees times size. far: 0 near to 1 lost in the haze. Every solid thing gets its edge
-- by itself; what is drawn inside p.part has one edge together.
local function pen(c: any, az: number, el: number, size: number, far: number, edge: number?): any
	local mode: boolean? = nil -- true: only the edge, false: only the colours
	local grow = (edge or 0.2) / size
	local L = if (SUN - az + 180) % 360 - 180 >= 0 then 1 else -1
	local p: any = { c = c, Size = size, Far = far, L = L }
	local function tone(colour: Color3): Color3
		return if far > 0 then colour:Lerp(HAZE, far) else colour
	end
	p.tone = tone
	local ink = INK:Lerp(rgb(0x8FA2D6), min(far * 1.25, 1))
	function p.place(x: number, y: number): (number, number)
		return c:At(az, el, x * size, y * size)
	end
	local function oval(
		x: number,
		y: number,
		rx: number,
		ry: number,
		colour: Color3,
		alpha: number?,
		turn: number?
	)
		local a, e = c:At(az, el, x * size, y * size)
		c:Oval(a, e, rx * size, ry * size, colour, alpha, nil, turn)
	end
	local function line(points: { number }, width: number, colour: Color3, alpha: number?)
		local list = {}
		for i = 1, #points, 2 do
			local a, e = c:At(az, el, points[i] * size, points[i + 1] * size)
			table.insert(list, a)
			table.insert(list, e)
		end
		c:Line(list, width * size, colour, alpha)
	end
	local function solid(draw: (...any) -> ()): (...any) -> ()
		return function(...)
			if mode == nil then
				mode = true
				draw(...)
				mode = false
				draw(...)
				mode = nil
			else
				draw(...)
			end
		end
	end
	p.part = solid(function(fn: () -> ())
		fn()
	end)
	p.oval = solid(function(x: number, y: number, rx: number, ry: number, colour: Color3, turn: number?)
		if mode then
			oval(x, y, rx + grow, ry + grow, ink, 1, turn)
		else
			oval(x, y, rx, ry, tone(colour), 1, turn)
		end
	end)
	local function ring(points: { number })
		local list = table.clone(points)
		table.insert(list, points[1])
		table.insert(list, points[2])
		line(list, grow * 2, ink)
	end
	p.poly = solid(function(points: { number }, colour: Color3)
		if mode then
			ring(points)
		else
			c:Shape(az, el, points, tone(colour), 1, 0, size)
		end
	end)
	-- A plate of armour: half in the light, its far side in the shade, a gleam, and the edge that looks at the sun.
	-- dim: the share in the shade.
	p.plate = solid(function(points: { number }, of: Tones, dim: number?)
		if mode then
			ring(points)
			return
		end
		c:Shape(az, el, points, tone(of[2]), 1, 0, size)
		local nx, ny = 0.86 * L, 0.51
		local lo, hi = math.huge, -math.huge
		for i = 1, #points, 2 do
			local v = points[i] * nx + points[i + 1] * ny
			lo, hi = min(lo, v), max(hi, v)
		end
		local long = hi - lo
		local function part(from: number, to: number, colour: Color3, alpha: number?)
			local list = clip(clip(points, nx, ny, from), -nx, -ny, -to)
			if #list >= 6 then
				c:Shape(az, el, list, tone(colour), alpha, 0, size)
			end
		end
		part(lo - 1, lo + long * (dim or 0.34), of[3])
		if far < 0.6 then
			part(hi - long * 0.36, hi - long * 0.2, of[1])
			part(hi - min(long * 0.12, 0.45 / size), hi + 1, of[1]:Lerp(SUNNY, 0.62))
		end
	end)
	-- Only in colours: what is painted on.
	function p.dot(
		x: number,
		y: number,
		rx: number,
		ry: number,
		colour: Color3,
		alpha: number?,
		turn: number?
	)
		if not mode then
			oval(x, y, rx, ry, tone(colour), alpha, turn)
		end
	end
	function p.flat(points: { number }, colour: Color3, alpha: number?)
		if not mode and #points >= 6 then
			c:Shape(az, el, points, tone(colour), alpha, 0, size)
		end
	end
	function p.bar(x0: number, y0: number, x1: number, y1: number, colour: Color3, alpha: number?)
		p.flat({ x0, y0, x1, y0, x1, y1, x0, y1 }, colour, alpha)
	end
	function p.line(points: { number }, width: number, colour: Color3, alpha: number?)
		if not mode then
			line(points, width, tone(colour), alpha)
		end
	end
	p.rod = solid(function(points: { number }, width: number, colour: Color3)
		if mode then
			line(points, width + grow * 2, ink)
		else
			line(points, width, tone(colour))
		end
	end)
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
		if not mode then
			local a, e = c:At(az, el, x * size, y * size)
			c:Arc(a, e, r * size, width * size, from, to, tone(colour), alpha)
		end
	end
	function p.glow(x: number, y: number, r: number, colour: Color3, alpha: number, add: boolean?)
		if not mode then
			local a, e = c:At(az, el, x * size, y * size)
			c:Glow(a, e, r * size, r * size, colour, alpha, add)
		end
	end
	p.lump = solid(function(x: number, y: number, rx: number, ry: number, of: Tones, turn: number?)
		p.oval(x, y, rx, ry, of[3], turn)
		p.dot(x + rx * 0.09 * L, y + ry * 0.07, rx * 0.9, ry * 0.9, of[2], 1, turn)
		p.dot(x + rx * 0.3 * L, y + ry * 0.36, rx * 0.46, ry * 0.4, of[1], 1, turn)
	end)
	-- An arm or a leg: from one place to another, so wide (half) at its start, at its thickest and at its end.
	function p.seg(
		x0: number,
		y0: number,
		x1: number,
		y1: number,
		w0: number,
		wm: number,
		w1: number,
		of: Tones,
		thick: number?
	)
		local dx, dy = x1 - x0, y1 - y0
		local long = max(sqrt(dx * dx + dy * dy), 1e-6)
		local nx, ny = -dy / long, dx / long
		local m = thick or 0.45
		local mx, my = x0 + dx * m, y0 + dy * m
		p.plate(
			soften({
				x0 + nx * w0,
				y0 + ny * w0,
				mx + nx * wm,
				my + ny * wm,
				x1 + nx * w1,
				y1 + ny * w1,
				x1 - nx * w1,
				y1 - ny * w1,
				mx - nx * wm,
				my - ny * wm,
				x0 - nx * w0,
				y0 - ny * w0,
			}, 2),
			of
		)
	end
	return p
end

-- ─── Small parts of everything ──────────────────────────────────────────────────────

local function stripes(p: any, x0: number, y0: number, x1: number, y1: number)
	p.poly({ x0, y0, x1, y0, x1, y1, x0, y1 }, GOLD[2])
	local h = y1 - y0
	local step = max(h * 1.5, 0.9 / p.Size)
	local x = x0 - h
	while x < x1 do
		p.flat(
			clip(clip({ x, y0, x + step / 2, y0, x + step / 2 + h, y1, x + h, y1 }, 1, 0, x0), -1, 0, -x1),
			INK,
			if p.Far > 0.3 then 0.7 else 1
		)
		x += step
	end
end

-- The sign of the base: an egg in a ring.
local function sign(p: any, x: number, y: number, r: number, of: Tones)
	p.dot(x, y, r, r, INK)
	p.dot(x, y, r * 0.88, r * 0.88, of[2])
	p.dot(x, y - r * 0.05, r * 0.5, r * 0.62, rgb(0xFFF7E4))
	p.dot(x, y - r * 0.32, r * 0.42, r * 0.34, rgb(0xFFF7E4))
	p.dot(x + r * 0.16 * p.L, y + r * 0.2, r * 0.13, r * 0.18, WHITE)
end

-- A house of the base: its front, the side away from the sun, a light edge on top.
local function block(p: any, x0: number, y0: number, x1: number, y1: number, of: Tones, side: number?)
	local w = x1 - x0
	local s = w * (side or 0.24)
	p.poly({ x0, y0, x1, y0, x1, y1, x0, y1 }, of[2])
	if p.L > 0 then
		p.bar(x0, y0, x0 + s, y1, of[3])
		p.bar(x1 - min(w * 0.08, 0.4 / p.Size), y0, x1, y1, of[1]:Lerp(SUNNY, 0.6))
	else
		p.bar(x1 - s, y0, x1, y1, of[3])
		p.bar(x0, y0, x0 + min(w * 0.08, 0.4 / p.Size), y1, of[1]:Lerp(SUNNY, 0.6))
	end
	p.bar(x0, y1 - min((y1 - y0) * 0.12, 0.4 / p.Size), x1, y1, of[1])
end

local function windows(p: any, x0: number, y0: number, x1: number, y1: number, across: number, down: number)
	local w, h = (x1 - x0) / across, (y1 - y0) / down
	for i = 0, across - 1 do
		for k = 0, down - 1 do
			local lit = luck(x0 + i * 3.1, y0 + k * 7.7 + x1) < 0.24
			local x, y = x0 + (i + 0.5) * w, y0 + (k + 0.5) * h
			p.bar(
				x - w * 0.34,
				y - h * 0.3,
				x + w * 0.34,
				y + h * 0.3,
				if lit then rgb(0xFFD978) else rgb(0x2E6A94)
			)
		end
	end
end

-- Two posts and what holds them together.
local function truss(
	p: any,
	x0: number,
	y0: number,
	x1: number,
	y1: number,
	w: number,
	of: Tones,
	count: number
)
	p.part(function()
		local h = (y1 - y0) / count
		for k = 0, count - 1 do
			local a, b = y0 + h * k, y0 + h * (k + 1)
			p.rod({ x0, a, x1, b }, w * 0.55, of[3])
			p.rod({ x1, a, x0, b }, w * 0.55, of[2])
			p.rod({ x0, b, x1, b }, w * 0.6, of[2])
		end
		p.rod({ x0, y0, x0, y1 }, w, if p.L > 0 then of[3] else of[1])
		p.rod({ x1, y0, x1, y1 }, w, if p.L > 0 then of[1] else of[3])
	end)
end

local function lamp(p: any, x: number, y: number, r: number, colour: Color3)
	p.glow(x, y, r * 4.5, colour, 0.6)
	p.dot(x, y, r, r, colour:Lerp(WHITE, 0.55))
end

local function mast(p: any, x: number, y: number, high: number, w: number)
	p.rod({ x, y, x, y + high }, w, STEEL[2])
	p.rod({ x - w * 2.4, y + high * 0.62, x + w * 2.4, y + high * 0.62 }, w * 0.8, STEEL[2])
	lamp(p, x, y + high, w * 1.1, rgb(0xFF5A48))
end

local function dish(p: any, x: number, y: number, r: number, way: number)
	p.plate({ x - r * 0.5, y, x + r * 0.5, y, x + r * 0.16, y + r * 1.1, x - r * 0.16, y + r * 1.1 }, STEEL)
	p.part(function()
		p.oval(x, y + r * 1.4, r, r * 0.8, ARMOUR[3], 35 * way)
		p.dot(x + 0.06 * r * way, y + r * 1.47, r * 0.88, r * 0.66, ARMOUR[2], 1, 35 * way)
	end)
	p.rod({ x, y + r * 1.4, x + r * 0.62 * way, y + r * 2.25 }, r * 0.12, CORAL[2])
	p.lump(x + r * 0.62 * way, y + r * 2.25, r * 0.17, r * 0.17, CORAL)
end

local function container(p: any, x: number, y: number, w: number, h: number, of: Tones)
	block(p, x, y, x + w, y + h, of, 0.12)
	for k = 1, 5 do
		p.bar(x + w * (k / 6 - 0.012), y + h * 0.16, x + w * (k / 6 + 0.012), y + h * 0.82, of[3])
	end
end

-- A tank like an egg on three legs.
local function tank(p: any, x: number, y: number, r: number, of: Tones)
	for s = -1, 1 do
		p.rod({ x + s * r * 0.6, y, x + s * r * 0.5, y + r }, r * 0.13, STEEL[2])
	end
	p.lump(x, y + r * 1.75, r, r * 1.3, ARMOUR)
	p.flat(
		clip(
			clip(rounded(x - r, y + r * 1.4, x + r, y + r * 1.9, 0.01), 1, 0, x - r * 0.96),
			-1,
			0,
			-x - r * 0.96
		),
		of[2]
	)
end

-- A chick with a helmet. arm: it waves a light in that colour.
local function chick(p: any, x: number, y: number, s: number, arm: Color3?, way: number?)
	local w = way or 1
	if arm then
		p.rod({ x + 0.75 * s * w, y + 0.8 * s, x + 1.35 * s * w, y + 1.5 * s }, 0.3 * s, CHICK[2])
		p.glow(x + 1.75 * s * w, y + 2.4 * s, 2 * s, arm, 0.75)
		p.rod({ x + 1.4 * s * w, y + 1.6 * s, x + 2 * s * w, y + 3.1 * s }, 0.34 * s, arm:Lerp(WHITE, 0.5))
	end
	p.rod({ x - 0.35 * s, y, x - 0.35 * s, y + 0.4 * s }, 0.2 * s, GOLD[3])
	p.rod({ x + 0.35 * s, y, x + 0.35 * s, y + 0.4 * s }, 0.2 * s, GOLD[3])
	p.lump(x, y + 1.05 * s, 0.95 * s, 0.88 * s, CHICK)
	p.part(function()
		p.oval(x, y + 1.95 * s, 0.82 * s, 0.72 * s, ARMOUR[3])
		p.dot(x + 0.08 * s * p.L, y + 2 * s, 0.72 * s, 0.63 * s, ARMOUR[2])
	end)
	p.dot(x + 0.12 * s * w, y + 1.75 * s, 0.58 * s, 0.42 * s, CHICK[2])
	p.dot(x + (-0.16 + 0.1 * w) * s, y + 1.82 * s, 0.1 * s, 0.13 * s, INK)
	p.dot(x + (0.32 + 0.1 * w) * s, y + 1.82 * s, 0.1 * s, 0.13 * s, INK)
	p.dot(x + 0.18 * s * w, y + 1.6 * s, 0.17 * s, 0.11 * s, CORAL[2])
	p.dot(x, y + 2.6 * s, 0.2 * s, 0.24 * s, COMB[2])
end

-- ─── The giants ─────────────────────────────────────────────────────────────────────

-- A head: its neck stands on (x, y). look: how far it is turned, -1 to 1. mood: nil, "sleep".
local function head(p: any, x: number, y: number, k: number, of: Tones, look: number, mood: string?)
	local function at(points: { number }, move: number?): { number }
		local list = {}
		for i = 1, #points, 2 do
			list[i], list[i + 1] = x + (points[i] + (move or 0)) * k, y + points[i + 1] * k
		end
		return list
	end
	p.part(function() -- the comb
		p.lump(x + (-1.75 - look * 0.4) * k, y + 5.5 * k, 1.05 * k, 1.35 * k, COMB, 18)
		p.lump(x + (1.75 - look * 0.4) * k, y + 5.5 * k, 1.05 * k, 1.35 * k, COMB, -18)
		p.lump(x - look * 0.4 * k, y + 6.1 * k, 1.2 * k, 1.8 * k, COMB)
	end)
	for s = -1, 1, 2 do
		p.lump(x + s * 2.95 * k, y + 2.7 * k, 0.75 * k, 1.05 * k, of)
	end
	p.plate(
		soften(at({ -2.3, 0.1, 2.3, 0.1, 3, 2.2, 2.75, 4.4, 1.5, 5.7, -1.5, 5.7, -2.75, 4.4, -3, 2.2 }), 2),
		ARMOUR
	)
	p.flat(at({ -0.75, 3.7, 0.75, 3.7, 0.5, 5.6, -0.5, 5.6 }, look * 0.7), of[2])
	p.poly(soften(at({ -2.4, 1.75, 2.4, 1.75, 2.65, 3.55, 0, 3.95, -2.65, 3.55 }, look * 0.25), 1), DARK[3])
	for s = -1, 1, 2 do
		local m = look * 0.7 + s * 0.05
		if mood == "sleep" then
			local a = at({ s * 0.55, 2.75, s * 1.15, 2.45, s * 1.8, 2.75 }, m)
			p.line(a, 0.3 * k, EYE)
		else
			local a, b = x + (m + s * 1.2) * k, y + 2.75 * k
			p.glow(a, b, 1.7 * k, EYE, 0.55)
			p.flat(at({ s * 0.5, 2.2, s * 1.75, 2.35, s * 2, 3.3, s * 0.55, 2.8 }, m), EYE)
			p.flat(at({ s * 0.8, 2.4, s * 1.4, 2.5, s * 1.45, 2.85, s * 0.8, 2.7 }, m), WHITE)
		end
		p.lump(x + (look * 0.95 + s * 0.5) * k, y - 0.15 * k, 0.45 * k, 0.72 * k, COMB)
	end
	-- Cheeks and beak.
	for s = -1, 1, 2 do
		p.plate(at({ s * 1.1, 0.2, s * 2.2, 0.2, s * 2.55, 1.9, s * 1.5, 1.6 }, look * 0.4), of)
	end
	p.plate(
		soften(at({ -1.15, 1.95, 0, 2.35, 1.15, 1.95, 0.75, 0.7, 0, -0.2, -0.75, 0.7 }, look), 1, 0.12),
		GOLD
	)
	p.line(at({ -0.85, 1.05, 0, 0.8, 0.85, 1.05 }, look), 0.16 * k, GOLD[3])
end

-- A closed hand at the end of an arm that comes from (-dx, -dy).
local function fist(p: any, x: number, y: number, dx: number, dy: number, s: number)
	local d = max(sqrt(dx * dx + dy * dy), 1e-6)
	local ux, uy = dx / d, dy / d
	local vx, vy = -uy, ux
	local function at(points: { number }): { number }
		local list = {}
		for i = 1, #points, 2 do
			table.insert(list, x + ux * points[i] + vx * points[i + 1])
			table.insert(list, y + uy * points[i] + vy * points[i + 1])
		end
		return list
	end
	p.plate(soften(at({ -0.4, -1.7, 2.3, -1.9, 3.1, -1.3, 3.1, 1.3, 2.3, 1.9, -0.4, 1.7 }), 1), STEEL)
	for k = -1, 1 do
		p.line(at({ 1.5, k * 0.9, 3, k * 0.86 }), 0.2, DARK[3])
	end
	p.plate(soften(at({ 0.2, -s * 0.2, 1.7, -s * 0.5, 1.9, -s * 1.5, 0.4, -s * 1.7 }), 1), DARK)
end

-- A giant from the front, 33 units high. o: main, trim (tones); fins; look; mood; arms = { [-1] = { elbow x, y, hand x, y } }; kneel;
-- half = tones: one side is not painted yet.
local function giant(p: any, o: any)
	local main: Tones, trim: Tones = o.main, o.trim
	local low = if o.kneel then -8.2 else 0
	local function skin(s: number, of: Tones): Tones
		return if o.half and s > 0 then o.half else of
	end
	-- Behind him: feathers that are thrusters.
	if o.fins then
		for s = -1, 1, 2 do
			for i, q in { { 26, 15.5, -14 }, { 47, 16.5, -12 }, { 66, 15, -9 } } do
				local turn = if s > 0 then q[1] else 180 - q[1]
				local of = if i == 2 then trim else main
				p.plate(leaf(s * 2.5, 20 + low, q[2], 4.6, turn, q[3] * -s * -1), of)
				local tip = leaf(s * 2.5, 20 + low, q[2], 4.6, turn, q[3] * -s * -1)
				local a = rad(turn)
				p.flat(
					clip(tip, cos(a), sin(a), s * 2.5 * cos(a) + (20 + low) * sin(a) + q[2] * 0.78),
					ARMOUR[2]
				)
			end
		end
	end
	-- Legs.
	if o.kneel then
		-- One knee on the ground, the other foot in front of it.
		p.seg(2.6, 6.6, 7.6, 3.4, 2, 2.4, 2, STEEL)
		p.plate(soften({ 5.2, 0, 12.4, 0, 12.8, 2.6, 10.6, 4.6, 6, 4.6 }, 2), skin(1, ARMOUR))
		p.plate(soften({ 4.6, 0, 9, 0, 9.4, 3, 7.2, 5.4, 4.8, 4 }, 2), skin(1, main))
		p.seg(-2.4, 7, -6.4, 9.2, 2, 2.5, 2.1, STEEL)
	else
		for s = -1, 1, 2 do
			p.seg(s * 2.8, 16, s * 3.4, 11.2, 1.7, 2, 1.7, STEEL)
		end
	end
	for s = -1, if o.kneel then -1 else 1, 2 do
		local m = if o.kneel then -2.4 else 0
		local function side(points: { number }): { number }
			local list = {}
			for i = 1, #points, 2 do
				list[i], list[i + 1] = s * points[i] + m, points[i + 1]
			end
			return list
		end
		for _, x in { 2.4, 5.7, 4 } do -- three toes
			p.lump(s * x + m, 0.75, 1.15, 0.85, GOLD)
		end
		p.plate(soften(side({ 1.8, 1.2, 6.1, 1.2, 5.6, 3.6, 2.4, 3.6 }), 1), skin(s, main))
		p.plate(
			soften(side({ 2.1, 2.7, 6.1, 2.7, 7.3, 5.6, 6.5, 9.4, 5.7, 11, 2.7, 11, 1.7, 8.6, 1.4, 5.4 }), 2),
			skin(s, ARMOUR)
		)
		p.flat(side({ 3.4, 3.4, 4.8, 3.4, 5, 8.4, 3.2, 8.4 }), skin(s, main)[2])
		p.flat(side({ 3.7, 4.2, 4.5, 4.2, 4.55, 4.9, 3.65, 4.9 }), INK)
		p.flat(side({ 3.65, 5.6, 4.55, 5.6, 4.6, 6.3, 3.6, 6.3 }), INK)
		p.plate(soften(side({ 2.5, 9.6, 5.9, 9.6, 6.3, 11.8, 4.2, 13.6, 2.1, 11.8 }), 1), skin(s, trim))
	end
	-- Hips and waist.
	p.plate({ -2.4, 16 + low, 2.4, 16 + low, 2.7, 18.4 + low, -2.7, 18.4 + low }, DARK)
	for s = -1, 1, 2 do
		p.plate(
			soften({
				s * 1.5,
				13.6 + low,
				s * 4.9,
				12.4 + low,
				s * 5.9,
				14.4 + low,
				s * 4.7,
				17.3 + low,
				s * 1.5,
				17.3 + low,
			}, 1),
			skin(s, ARMOUR)
		)
		p.flat(
			{ s * 2.4, 14 + low, s * 4.6, 13.3 + low, s * 4.9, 14.2 + low, s * 2.4, 14.9 + low },
			skin(s, main)[2]
		)
	end
	p.plate(
		soften(
			{ -1.5, 16.9 + low, 1.5, 16.9 + low, 1.3, 13.8 + low, 0, 12.4 + low, -1.3, 13.8 + low },
			1,
			0.12
		),
		trim
	)
	-- Arms, up to the shoulder.
	local arms = o.arms or {}
	local function arm(s: number)
		local q = arms[s] or { s * 9.6, 17.2, s * 9.9, 11 }
		local ex, ey, hx, hy = q[1], q[2] + low, q[3], q[4] + low
		p.seg(s * 7.8, 23.4 + low, ex, ey, 1.5, 1.6, 1.3, STEEL)
		fist(p, hx, hy, hx - ex, hy - ey, s)
		p.seg(ex, ey, hx, hy, 1.5, 2.5, 2, skin(s, ARMOUR), 0.55)
		local dx, dy = hx - ex, hy - ey
		p.seg(
			ex + dx * 0.7,
			ey + dy * 0.7,
			ex + dx * 0.92,
			ey + dy * 0.92,
			2.35,
			2.35,
			2.25,
			skin(s, trim),
			0.5
		)
	end
	if not o.over then
		arm(-1)
		arm(1)
	end
	-- Chest.
	p.plate(
		soften({
			-2.7,
			17.8 + low,
			2.7,
			17.8 + low,
			5.2,
			20.4 + low,
			5.8,
			24.4 + low,
			3.4,
			26.2 + low,
			-3.4,
			26.2 + low,
			-5.8,
			24.4 + low,
			-5.2,
			20.4 + low,
		}, 2, 0.14),
		main
	)
	for s = -1, 1, 2 do
		p.plate(
			soften(
				{ s * 1.3, 25.7 + low, s * 5.3, 24.9 + low, s * 5.1, 21.9 + low, s * 2.1, 21.6 + low },
				1,
				0.14
			),
			skin(s, ARMOUR)
		)
		for i = 0, 2 do
			p.flat({
				s * 2.7,
				22.4 + i * 0.85 + low,
				s * 4.7,
				22.6 + i * 0.85 + low,
				s * 4.7,
				23.05 + i * 0.85 + low,
				s * 2.6,
				22.85 + i * 0.85 + low,
			}, if i == 1 then GOLD[2] else DARK[2])
		end
	end
	sign(p, 0, 21.4 + low, 1.75, trim)
	p.plate({ -1.5, 25 + low, 1.5, 25 + low, 1.2, 26.6 + low, -1.2, 26.6 + low }, DARK)
	-- Shoulders: wings of three plates.
	for s = -1, 1, 2 do
		for i = 2, 0, -1 do
			local d = i * 1.75
			p.plate(
				soften({
					s * (5.3 + i * 0.55),
					20.9 - d * 0.62 + low,
					s * (9.7 + i * 0.35),
					19.7 - d + low,
					s * (11.9 - i * 0.35),
					23 - d + low,
					s * 11,
					27 - i * 2 + low,
					s * 7,
					27.9 - i * 2 + low,
					s * 4.9,
					25.6 - i * 1.4 + low,
				}, 2, 0.17),
				skin(s, if i == 0 then ARMOUR elseif i == 1 then main else trim)
			)
		end
		p.flat(
			soften({
				s * 6.2,
				25.6 + low,
				s * 10.7,
				24.9 + low,
				s * 10.4,
				26.3 + low,
				s * 7.1,
				27.1 + low,
			}, 1, 0.12),
			skin(s, trim)[2]
		)
		sign(p, s * 8.3, 22.9 + low, 1.45, skin(s, main))
	end
	if o.over then
		arm(-1)
		arm(1)
	end
	head(
		p,
		(o.nod or 0),
		26 + low - (if o.mood == "sleep" then 0.8 else 0),
		1.06,
		o.crown or main,
		o.look or 0,
		o.mood
	)
end

-- ─── The air, the sun, the planet ───────────────────────────────────────────────────

local AIR = {
	{ -90, 0xFFF3D2 },
	{ -17, 0xFFF3D2 },
	{ -14.5, 0xFFE0A2 },
	{ -9, 0xFFCB8C },
	{ -1, 0xFFCF9E },
	{ 6, 0xFFDDB6 },
	{ 12, 0xFCEAD6 },
	{ 18, 0xD6E6F2 },
	{ 25, 0x9AC4EE },
	{ 34, 0x5A92E0 },
	{ 46, 0x2F66C8 },
	{ 62, 0x1E4FB4 },
	{ 90, 0x1A46A4 },
}

local function air(c: any)
	-- A curve without corners through the colours, or every one of them makes a band.
	local function curve(name: string, i: number, t: number): number
		local function of(k: number): (number, number)
			local s = AIR[clamp(k, 1, #AIR)]
			return s[1], (rgb(s[2]) :: any)[name]
		end
		local x0, y0 = of(i)
		local x1, y1 = of(i + 1)
		local xa, ya = of(i - 1)
		local xb, yb = of(i + 2)
		local long = x1 - x0
		local m0, m1 = (y1 - ya) / max(x1 - xa, 1) * long, (yb - y0) / max(xb - x0, 1) * long
		local t2, t3 = t * t, t * t * t
		return clamp(
			(2 * t3 - 3 * t2 + 1) * y0 + (t3 - 2 * t2 + t) * m0 + (3 * t2 - 2 * t3) * y1 + (t3 - t2) * m1,
			0,
			1
		)
	end
	local stops = {}
	for i = 1, #AIR - 1 do
		local a, b = AIR[i][1], AIR[i + 1][1]
		local count = ceil((b - a) / 1.5)
		for k = 0, count - 1 do
			local t = k / count
			table.insert(stops, {
				a + (b - a) * t,
				Color3.new(curve("R", i, t), curve("G", i, t), curve("B", i, t)),
			})
		end
	end
	table.insert(stops, { 90, rgb(AIR[#AIR][2]) })
	c:Sweep(stops)
	-- Golden where the sun is, rose on the other side.
	c:Field(LIMB, 40, 1.4, function(az, el)
		local near = max(cos(rad(az - SUN)), 0) ^ 3
		local far = max(-cos(rad(az - SUN)), 0)
		local up = smooth(34, -8, el)
		if near > 0 then
			return 1, 0.83, 0.5, 0.55 * near * up
		end
		return 0.98, 0.7, 0.72, 0.3 * far * up * smooth(LIMB - 2, -4, el)
	end)
end

local function sunrise(c: any)
	local el = LIMB + 1.6
	c:Glow(SUN, el, 62, 36, rgb(0xFFC76A), 0.55)
	c:Glow(SUN, el, 30, 20, rgb(0xFFE7A4), 0.8)
	-- Rays, uneven, each soft at its end.
	for i, q in
		{
			{ 168, 34, 2.4 },
			{ 150, 22, 1.8 },
			{ 131, 40, 2.8 },
			{ 112, 25, 1.7 },
			{ 93, 47, 3 },
			{ 72, 27, 1.9 },
			{ 54, 38, 2.6 },
			{ 33, 24, 1.8 },
			{ 13, 36, 2.4 },
		}
	do
		for k = 1, 5 do
			local long = q[2] * (0.35 + 0.65 * k / 5)
			c:Shape(
				SUN,
				el,
				{ 0, -q[3] * 0.5, long, -0.15 - 0.2 * k * (i % 2), long, 0.15 + 0.2 * k, 0, q[3] * 0.5 },
				rgb(0xFFF3C8),
				0.075,
				q[1]
			)
		end
	end
	c:Glow(SUN, el, 12, 12, rgb(0xFFFBE4), 1)
	c:Disc(SUN, el, 4.4, rgb(0xFFF0B0))
	c:Disc(SUN, el, 3.8, rgb(0xFFFDF0))
end

-- Towers of cloud behind the edge, the sun on their heads.
local function heads(c: any, rng: any)
	for _, q in
		{
			{ -3, 3.4 },
			{ 5, 4.6 },
			{ 11, 3 },
			{ 29.5, 3.4 },
			{ 36, 5 },
			{ 42, 3 },
			{ 116, 3.6 },
			{ 203, 4 },
			{ 209, 3 },
			{ 229, 4 },
			{ 314, 3.4 },
		}
	do
		local near = max(cos(rad(q[1] - SUN)), 0) ^ 2
		Brushes.cloud(c, q[1], LIMB - 0.5, q[2], Brushes.puffs(rng, 6), {
			body = rgb(0xF2F1FA):Lerp(rgb(0xFFE6B8), near),
			shade = rgb(0xBFCDEE):Lerp(rgb(0xF6B486), near),
			light = rgb(0xFFFFFF):Lerp(rgb(0xFFFBE6), near),
		})
	end
end

local EDGE = cos(rad(LIMB))
-- Storms: where on the ground (degrees of the planet to the right and ahead), how large, which way they turn.
local STORMS = {
	{ -1.75, 0.3, 0.95, 1 },
	{ 1.3, -1.35, 0.8, -1 },
	{ 3.4, 2.4, 1.6, 1 },
	{ -3.8, -2.6, 1.7, 1 },
	{ 0.4, 4.4, 1.7, -1 },
	{ 4.6, -2, 1.5, -1 },
	{ -0.8, -4.2, 1.6, 1 },
}
local CHICKLAND = { 0, -64 } -- the island: azimuth, elevation

local function planet(c: any)
	local fbm, noise = Brushes.fbm, math.noise
	local below = 90 + CHICKLAND[2]
	local ix, iy = 0, deg(math.asin(sin(rad(below)) / EDGE)) - below
	local sx, sy = sin(rad(SUN)), cos(rad(SUN))
	local function cloud(u: number, v: number, soft: number): number
		local w = noise(u * 0.5 + 3.1, v * 0.5, 5.3)
		local n = noise(u * 0.62 + w * 1.5, v * 0.95 - w * 1.2, 9.3)
			+ soft * noise(u * 2.1 + w * 2.6, v * 3 + 4.4, 2.3) * 0.5
			+ soft * noise(u * 5 + w * 3, v * 7, 6.6) * 0.2
		for _, s in STORMS do
			local dx, dy = u - s[1], v - s[2]
			local d = sqrt(dx * dx + dy * dy) / s[3]
			if d < 1.25 then
				local a = atan2(dy, dx) * s[4]
				local arms = 0.5 + 0.5 * cos(2 * a + 7.5 * math.log(d + 0.12))
				local inside = smooth(1.25, 0.75, d)
				n = n * (1 - inside) + inside * (-0.2 + 0.85 * arms * (1.15 - d * 0.75)) + 0.1 * inside * n
				if d < 0.09 then
					n = -0.3
				end
			end
		end
		return n
	end
	c:Field(-90, LIMB, 0.35, function(az, el)
		local down = rad(90 + el)
		local g = deg(math.asin(min(sin(down) / EDGE, 1)) - down)
		local a = rad(az)
		local sa, ca = sin(a), cos(a)
		local u, v = g * sa, g * ca
		local soft = smooth(6.5, 1.6, g) -- fine things only near by: far away they would fray
		-- Land and water.
		local near = ((u - ix) ^ 2 + (v - iy) ^ 2) / 1.1
		local land = fbm(u * 0.36 + 4.4, v * 0.36 + 1.7, 3.6) + 0.02 - 1.1 * math.exp(-near * near)
		local r, gr, b
		local w = 0.007 + 0.009 * min(g, 5) -- as sharp as the net allows
		local shelf, shore, grass =
			smooth(-0.09 - w, -0.09 + w, land), smooth(-w, w, land), smooth(0.032 - w, 0.032 + w, land)
		local deep = smooth(-0.04, -0.32, land)
		r, gr, b = 0.17 - 0.05 * deep, 0.6 - 0.14 * deep, 0.9 - 0.08 * deep
		r, gr, b = r + 0.2 * shelf, gr + 0.16 * shelf, b + 0.01 * shelf
		if land > -w then
			local high = smooth(0.17, 0.17 + w * 2, land + 0.12 * noise(u * 3, v * 3, 1.5))
			local dry = smooth(0.4, 0.4 + w * 2, land + 0.1 * noise(u * 4, v * 4, 8.5))
			r, gr, b = r + (0.99 - r) * shore, gr + (0.9 - gr) * shore, b + (0.66 - b) * shore
			local r1, g1, b1 =
				0.55 - 0.2 * high + 0.5 * dry, 0.83 - 0.14 * high + 0.1 * dry, 0.5 + 0.02 * high + 0.1 * dry
			r, gr, b = r + (r1 - r) * grass, gr + (g1 - gr) * grass, b + (b1 - b) * grass
		end
		r, gr, b = r * 0.88 + 0.07, gr * 0.88 + 0.095, b * 0.88 + 0.118 -- the air between
		-- Clouds and their shadows, which fall away from the sun.
		local thick = cloud(u, v, soft)
		local dark = smooth(0.2, 0.3, cloud(u + sx * 0.16, v + sy * 0.16, 0)) * 0.34 * soft
		r, gr, b = r * (1 - dark), gr * (1 - dark * 0.8), b * (1 - dark * 0.5)
		local white = smooth(0.2 - w * 1.5, 0.24 + w * 2.4, thick)
		local bright = smooth(0.33, 0.42, thick)
		local warm = max(ca * sy + sa * sx, 0) ^ 2 * smooth(-80, LIMB, el)
		r += (0.8 + 0.19 * bright + 0.12 * warm - r) * white
		gr += (0.88 + 0.11 * bright - 0.03 * warm - gr) * white
		b += (0.98 + 0.02 * bright - 0.24 * warm - b) * white
		-- The sun on the sea, and the air towards the edge.
		local way = apart(az, SUN)
		local glint = math.exp(-(way / 9) ^ 2)
			* smooth(-52, LIMB - 2, el)
			* (0.6 + 0.4 * noise(u * 6, v * 9, 4.2))
		r, gr, b = r + (1 - r) * glint * 0.8, gr + (0.9 - gr) * glint * 0.8, b + (0.62 - b) * glint * 0.8
		local thin = smooth(LIMB - 15, LIMB - 0.8, el) ^ 1.6 * 0.86
		local glow = max(ca * sy + sa * sx, 0) ^ 4
		r += (0.72 + 0.28 * glow - r) * thin
		gr += (0.89 + 0.02 * glow - gr) * thin
		b += (0.99 - 0.36 * glow - b) * thin
		return r, gr, b, 1
	end)
	-- The band of light along the edge.
	c:Field(LIMB - 1.2, LIMB + 2.2, 0.35, function(az, el)
		local d = el - LIMB
		local glow = 0.5 + 0.5 * cos(rad(az - SUN))
		local a = math.exp(-(d / (if d > 0 then 0.7 else 0.4)) ^ 2)
		return 0.86 + 0.14 * glow, 0.97, 1 - 0.18 * glow, a * 0.95
	end)
end

-- Straight below: an island that is a chick. Nobody planned it.
local function chickland(c: any)
	local az, el = CHICKLAND[1], CHICKLAND[2]
	local body = {}
	for k = 0, 47 do
		local a = rad(k * 7.5)
		local x, y = cos(a), sin(a)
		-- An egg, with coasts.
		local r = 7.6 + 0.35 * sin(a * 5 + 1) + 0.22 * sin(a * 11)
		table.insert(body, x * r * (1 - 0.13 * y))
		table.insert(body, y * r * 1.12)
	end
	local beak = soften({ 6.2, 4.4, 10.6, 2.6, 6.4, 0.6 }, 2)
	local comb = {}
	for _, q in { { -2, 8.8, 1.5 }, { 0.2, 9.8, 1.7 }, { 2.4, 8.9, 1.4 } } do
		table.insert(comb, q)
	end
	local tail = soften({ -6.4, 0.6, -10.4, 3.6, -9.8, -0.4, -6.4, -3.4 }, 2)
	local function all(grow: number, colour: Color3, alpha: number?)
		for _, list in { body, beak, tail } do
			if grow > 0 then
				local line = {}
				for i = 1, #list + 2, 2 do
					local j = (i - 1) % #list + 1
					local a, e = c:At(az, el, list[j], list[j + 1])
					table.insert(line, a)
					table.insert(line, e)
				end
				c:Line(line, grow * 2, colour, alpha)
			end
			c:Shape(az, el, list, colour, alpha)
		end
		for _, q in comb do
			local a, e = c:At(az, el, q[1], q[2])
			c:Disc(a, e, q[3] + grow, colour, alpha)
		end
	end
	all(1.8, rgb(0x46B4DA))
	all(1, rgb(0x82D8E0))
	all(0.42, rgb(0xFFF0C2))
	local function on(x: number, y: number, rx: number, ry: number, colour: Color3, alpha: number?)
		local a, e = c:At(az, el, x, y)
		c:Oval(a, e, rx, ry, colour, alpha)
	end
	c:Shape(az, el, body, rgb(0xF6D35E)) -- corn
	c:Shape(az, el, beak, rgb(0xF2894A))
	c:Shape(az, el, tail, rgb(0xE9BE4C))
	for _, q in comb do
		on(q[1], q[2], q[3], q[3], rgb(0xE5583F)) -- maples
	end
	on(-1.6, -2.6, 4.2, 2.9, rgb(0xE2B142)) -- the wing: a wood in autumn
	on(-1.2, -2.2, 3.6, 2.3, rgb(0xF0C552))
	for k = 0, 8 do
		local a = rad(200 + 17 * k)
		on(-1.4 + 3.6 * cos(a), -2.4 + 2.5 * sin(a), 0.5, 0.45, rgb(0xA98C34))
	end
	on(2.9, 3.5, 1.15, 1.35, rgb(0xFFF0C2)) -- a lake looks up
	on(2.9, 3.5, 0.9, 1.1, rgb(0x1F5C9C))
	on(2.6, 4, 0.32, 0.36, WHITE)
	on(3.4, 0.7, 1.1, 0.6, rgb(0xF5A66A), 0.8)
end

-- ─── High above ─────────────────────────────────────────────────────────────────────

local function cirrus(c: any)
	local noise = math.noise
	c:Field(15, 90, 0.7, function(az, el)
		local x, y, z = Brushes.way(az, el)
		-- On a flat ceiling, combed in one direction, a little curled.
		local u, v = x / (y + 0.22), z / (y + 0.22)
		local a, b = u * 0.8 + v * 0.6, v * 0.8 - u * 0.6
		local w = noise(a * 0.8, b * 0.8, 3.3)
		local wide = smooth(0.0, 0.42, noise(a * 0.7 + 1.7, b * 1.7 + w, 7.1) + 0.14)
		if wide <= 0 then
			return 1, 1, 1, 0
		end
		local hair = 0.55
			+ 0.6 * noise(a * 1.3 + w, b * 9 + w * 6, 1.9)
			+ 0.3 * noise(a * 2.4, b * 24 + w * 9, 4.9)
		local t = wide * clamp(hair, 0, 1)
		-- Peach only where the blue is thin already: over cobalt it would be mud.
		local warm = smooth(44, 20, el)
		return 1, 0.93 - 0.05 * warm, 0.95 - 0.13 * warm, t * (0.36 + 0.34 * warm) * smooth(15, 25, el)
	end)
end

-- The ring of satellites: a great circle, tilted.
local function ringway(turn: number): (number, number)
	local tilt = rad(57)
	local a = rad(turn)
	local x, y, z = sin(a), cos(a) * sin(tilt), cos(a) * cos(tilt)
	local b = rad(196)
	return deg(atan2(x * cos(b) + z * sin(b), -(-z * cos(b) + x * sin(b)))) % 360, deg(math.asin(y))
end

local function satellite(p: any, tilt: number, of: Tones, mood: number)
	local co, si = cos(rad(tilt)), sin(rad(tilt))
	local function turned(points: { number }): { number }
		local list = {}
		for i = 1, #points, 2 do
			table.insert(list, points[i] * co - points[i + 1] * si)
			table.insert(list, points[i] * si + points[i + 1] * co)
		end
		return list
	end
	p.rod(turned({ -4.2, 0, 4.2, 0 }), 0.24, STEEL[2])
	for s = -1, 1, 2 do
		p.poly(turned({ s * 1.7, -0.95, s * 4.6, -0.95, s * 4.6, 0.95, s * 1.7, 0.95 }), PETROL[2])
		p.flat(turned({ s * 1.7, 0.1, s * 4.6, 0.1, s * 4.6, 0.95, s * 1.7, 0.95 }), PETROL[1])
		for k = 1, 3 do
			p.line(turned({ s * (1.7 + 0.725 * k), -0.95, s * (1.7 + 0.725 * k), 0.95 }), 0.13, PETROL[3])
		end
	end
	local x, y = -1.7 * si, 1.7 * co
	p.rod({ 0, 0, x, y }, 0.2, STEEL[2])
	p.lump(x * 1.05, y * 1.05, 0.34, 0.34, COMB)
	p.lump(0, 0, 1.3, 1.25, of)
	for s = -1, 1, 2 do
		if mood == 1 then
			p.arc(s * 0.45, 0.05, 0.25, 0.16, 15, 165, INK)
		else
			p.dot(s * 0.45, 0.15, 0.17, 0.22, INK)
		end
	end
	p.dot(0, -0.25, 0.24, 0.16, GOLD[2])
end

local function heights(c: any, rng: any)
	for _ = 1, 46 do -- few stars, small ones
		local az, el = rng:Float(0, 360), deg(math.asin(rng:Float(sin(rad(36)), 1)))
		c:Disc(az, el, rng:Float(0.1, 0.24), WHITE, rng:Float(0.3, 0.8) * smooth(34, 52, el))
	end
	-- The moon by day.
	c:Disc(258, 47, 4.6, rgb(0xCFE2FA), 0.42)
	for _, q in { { -1.6, 1, 1.1 }, { 1.2, -0.8, 1.5 }, { 1.6, 2, 0.7 }, { -1, -2, 0.8 } } do
		local a, e = c:At(258, 47, q[1], q[2])
		c:Disc(a, e, q[3], rgb(0x5A8CD8), 0.24)
	end
	-- The ring: two hair lines and beads.
	for off = 0, 1 do
		local list: { number } = {}
		for turn = -84, 84, 2 do
			local a, e = ringway(turn)
			if e > 14 then
				if #list > 0 then
					a = list[#list - 1] + (a - list[#list - 1] + 180) % 360 - 180
				end
				table.insert(list, a)
				table.insert(list, e + off * 1.1)
			end
		end
		c:Line(list, 0.16, rgb(0xE4F0FF), 0.5)
	end
	for turn = -80, 80, 5 do
		local a, e = ringway(turn)
		if e > 15 then
			local fade = smooth(14, 26, e)
			c:Glow(a, e + 0.5, 1.5, 1.5, rgb(0xCFE6FF), 0.5 * fade)
			c:Shape(a, e + 0.5, { -0.8, -0.24, 0.8, -0.24, 0.8, 0.24, -0.8, 0.24 }, rgb(0xF2F7FF), 0.9 * fade)
			c:Disc(a, e + 0.5, 0.42, WHITE, fade)
		end
	end
	for _, q in
		{
			{ 352, 44, 1.1, 18, 0, 1 },
			{ 104, 50, 1.25, -14, 1, 2 },
			{ 128, 38, 0.9, 10, 0, 1 },
			{ 168, 62, 1.1, 24, 0, 2 },
			{ 236, 34, 0.85, -20, 1, 1 },
			{ 300, 52, 1.2, -10, 0, 2 },
		}
	do
		satellite(pen(c, q[1], q[2], q[3], 0.12, 0.16), q[4], if q[6] == 1 then ARMOUR else GOLD, q[5])
	end
end

-- A trail through points { az, el, ... }, thin and old at its start.
local function trail(c: any, points: { number }, from: number, to: number, alpha: number)
	local n = #points // 2
	-- In parts, for where a path crosses itself an outline would have a hole.
	for part = 0, 3 do
		local first, last = 1 + part * (n // 4), if part < 3 then (part + 1) * (n // 4) + 1 else n
		for pass = 1, 2 do
			local left, right = {}, {}
			for i = first, last do
				local p, q = max(i - 1, 1), min(i + 1, n)
				local a, e = points[i * 2 - 1], points[i * 2]
				local flat = cos(rad(e))
				local dx, dy = (points[q * 2 - 1] - points[p * 2 - 1]) * flat, points[q * 2] - points[p * 2]
				local d = max(sqrt(dx * dx + dy * dy), 1e-6)
				local w = (from + (to - from) * (i - 1) / (n - 1)) / 2 * (if pass == 1 then 1 else 0.72)
				local up = if pass == 1 then -w * 0.3 else 0
				table.insert(left, { a - dy / d * w / flat, e + dx / d * w + up })
				table.insert(right, 1, { a + dy / d * w / flat, e - dx / d * w + up })
			end
			local list = {}
			for _, side in { left, right } do
				for _, q in side do
					table.insert(list, q[1])
					table.insert(list, q[2])
				end
			end
			c:Fill(
				list,
				if pass == 1 then rgb(0xFFCBA4) else rgb(0xFFF8EE),
				if pass == 1 then alpha * 0.8 else alpha
			)
		end
	end
end

-- Three eggs in formation, high up, and a wheel where the people live who know everybody down here.
local function patrol(c: any)
	for i = -1, 1 do
		local points = {}
		for k = 0, 24 do
			local x = -30 + 44 * k / 24 - abs(i) * 3
			local a, e = c:At(52, 54, x, 0.012 * (x + 6) ^ 2 + i * 3.4)
			table.insert(points, a)
			table.insert(points, e)
		end
		trail(c, points, 0.12, 0.85, 0.72)
		local p = pen(c, points[#points - 1], points[#points], 0.62, 0.06, 0.14)
		p.plate(leaf(-1.2, 1.2, 3.4, 1.9, 140, 8), CORAL)
		p.plate(leaf(-1.2, -1, 3.4, 1.9, 232, -8), PETROL)
		p.lump(0.4, 0.2, 3.1, 2, ARMOUR, 20)
		p.dot(1.5, 1, 0.95, 0.8, rgb(0x57B7D8), 1, 20)
	end
	local p = pen(c, 332, 66, 1, 0.34, 0.16)
	for k = 0, 2 do
		local a = rad(k * 60 + 15)
		p.rod({ -5.4 * cos(a), -5.4 * sin(a), 5.4 * cos(a), 5.4 * sin(a) }, 0.6, STEEL[1])
	end
	local shade = INK:Lerp(rgb(0x8FA2D6), 0.4)
	for i, q in { { 5.8, 1.9, shade }, { 5.8, 1.5, ARMOUR[2] }, { 6.3, 0.4, ARMOUR[1] } } do
		for k = 0, 9 do -- piece by piece, for one bow all around would have corners
			p.arc(0, 0, q[1], q[2], k * 36 - (if i == 1 then 1 else 0.3), k * 36 + 36.3, q[3])
		end
	end
	for k = 0, 11 do
		local a = rad(k * 30)
		p.dot(5.7 * cos(a), 5.7 * sin(a), 0.36, 0.36, if k % 4 == 1 then GOLD[2] else PETROL[2])
	end
	p.lump(0, 0, 2.3, 2.3, CORAL)
	p.arc(-0.8, 0.2, 0.45, 0.26, 15, 165, INK)
	p.arc(0.8, 0.2, 0.45, 0.26, 15, 165, INK)
	p.dot(0, -0.5, 0.42, 0.28, GOLD[2])
end

-- ─── Decks ──────────────────────────────────────────────────────────────────────────

-- A piece of the ring, from one azimuth to another: a top, an edge with stripes and lamps, a hull and what keeps it up.
local function deck(c: any, a0: number, a1: number, el: number, size: number, far: number)
	local function tone(colour: Color3): Color3
		return colour:Lerp(HAZE, far)
	end
	local ink = INK:Lerp(rgb(0x8FA2D6), min(far * 1.25, 1))
	local g = 0.2 * (if far > 0 then 0.8 else 1)
	local y1, y2, y3 = el - 1.4 * size, el - 3.1 * size, el - 6.6 * size
	local mid = (a0 + a1) / 2
	local light = if (SUN - mid + 180) % 360 - 180 >= 0 then 1 else -1
	-- What keeps it up: breath of the engines.
	local count = max(2, floor((a1 - a0) / (12 * size) + 0.5))
	for k = 0, count - 1 do
		local x = a0 + (a1 - a0) * (k + 0.5) / count
		local low = y3 + 0.7 * size
		c:Glow(x, low - 1.6 * size, 3.6 * size, 4.6 * size, rgb(0x9FF0FF), 0.75 * (1 - far * 0.6))
		c:Shape(
			x,
			low,
			{ -1.1, 0, 1.1, 0, 0.1, -4.4, -0.1, -4.4 },
			rgb(0xCFFBFF),
			0.75 * (1 - far * 0.5),
			0,
			size
		)
		c:Shape(x, low, { -0.6, 0, 0.6, 0, 0, -2.6 }, WHITE, 0.9, 0, size)
		c:Shape(x, low, { -1.7, -0.2, 1.7, -0.2, 1.2, 1.4, -1.2, 1.4 }, ink, 1, 0, size)
		c:Shape(x, low, { -1.4, 0, 1.4, 0, 1, 1.4, -1, 1.4 }, tone(STEEL[2]), 1, 0, size)
	end
	local s = size
	local hull = {
		a0 + 1.2 * s,
		y2,
		a1 - 1.2 * s,
		y2,
		a1 - 3.4 * s,
		y2 - 1.7 * s,
		a1 - 8 * s,
		y3 + 1.2 * s,
		a0 + 8 * s,
		y3 + 1.2 * s,
		a0 + 3.4 * s,
		y2 - 1.7 * s,
	}
	local line = table.clone(hull)
	table.insert(line, hull[1])
	table.insert(line, hull[2])
	c:Line(line, g * 2, ink)
	c:Fill(hull, tone(PETROL[2]))
	c:Fill({
		a0 + 3.4 * s,
		y2 - 1.7 * s,
		a1 - 3.4 * s,
		y2 - 1.7 * s,
		a1 - 8 * s,
		y3 + 1.2 * s,
		a0 + 8 * s,
		y3 + 1.2 * s,
	}, tone(PETROL[3]))
	c:Fill(
		{ a0 + 1.2 * s, y2 - 0.45 * s, a1 - 1.2 * s, y2 - 0.45 * s, a1 - 1.2 * s, y2, a0 + 1.2 * s, y2 },
		tone(DARK[3]),
		0.6
	)
	local x = a0 + 6 * s
	while x < a1 - 6 * s do
		c:Fill({ x, y3 + 1.2 * s, x + 0.35 * s, y3 + 1.2 * s, x + 0.35 * s, y2, x, y2 }, tone(DARK[2]), 0.55)
		c:Disc(x + 2.6 * s, y2 - 1.15 * s, 0.4 * s, tone(rgb(0xFFE08A)))
		x += 5.2 * s
	end
	-- Edge and top.
	local w = 0.8 * s
	c:Fill(
		{ a0 - g, y2 - g, a1 + g, y2 - g, a1 + g, y1, a1 - w + g, el + g, a0 + w - g, el + g, a0 - g, y1 },
		ink
	)
	c:Fill({ a0, y1, a1, y1, a1 - w, el, a0 + w, el }, tone(rgb(0xDCE4F4)))
	c:Fill(
		{ a0, y1 + 0.55 * s, a1, y1 + 0.55 * s, a1 - w * 0.6, y1 + 0.8 * s, a0 + w * 0.6, y1 + 0.8 * s },
		tone(CORAL[1]),
		0.8
	)
	c:Fill({ a0, y2, a1, y2, a1, y1, a0, y1 }, tone(ARMOUR[2]))
	c:Fill({ a0, y1 - 0.22 * s, a1, y1 - 0.22 * s, a1, y1, a0, y1 }, tone(rgb(0xFFF1D8)))
	c:Fill({ a0, y2, a1, y2, a1, y2 + 0.5 * s, a0, y2 + 0.5 * s }, tone(ARMOUR[3]))
	if light > 0 then
		c:Fill({ a0, y2, a0 + 3 * s, y2, a0 + 3 * s, y1, a0, y1 }, tone(ARMOUR[3]))
		c:Fill({ a1 - 0.5 * s, y2, a1, y2, a1, y1, a1 - 0.5 * s, y1 }, tone(SUNNY))
	else
		c:Fill({ a1 - 3 * s, y2, a1, y2, a1, y1, a1 - 3 * s, y1 }, tone(ARMOUR[3]))
		c:Fill({ a0, y2, a0 + 0.5 * s, y2, a0 + 0.5 * s, y1, a0, y1 }, tone(SUNNY))
	end
	x = a0 + 4 * s
	local k = 0
	while x + 7 * s < a1 - 3 * s do
		k += 1
		if k % 3 == 1 then
			local h, u, v = 0.85 * s, y2 + 0.5 * s, x + 6 * s
			c:Fill({ x, u, v, u, v, u + h, x, u + h }, tone(GOLD[2]))
			local q = x
			while q < v - h do
				c:Fill(
					{ q, u, min(q + 0.75 * s, v), u, min(q + 0.75 * s + h, v), u + h, q + h, u + h },
					tone(INK)
				)
				q += 1.5 * s
			end
		else
			c:Fill({ x, y2 + 0.5 * s, x + 0.16 * s, y2 + 0.5 * s, x + 0.16 * s, y1, x, y1 }, tone(ARMOUR[3]))
			c:Disc(x + 3 * s, y2 + 0.95 * s, 0.3 * s, tone(rgb(0x2E6A94)))
			c:Disc(x + 4.2 * s, y2 + 0.95 * s, 0.3 * s, tone(rgb(0x2E6A94)))
		end
		x += 7 * s
	end
end

-- Behind: whole small bases with their own giant. kind chooses what stands on them.
local function outpost(c: any, az: number, el: number, wide: number, size: number, far: number, kind: number)
	deck(c, az - wide / 2, az + wide / 2, el, size * 0.8, far)
	local p = pen(c, az, el, size, far, 0.13)
	local w = wide / size / 2
	local function tower(x: number, high: number)
		block(p, x - 1.6, 0, x + 1.6, high, ARMOUR)
		p.bar(x - 1.6, high * 0.62, x + 1.6, high * 0.7, PETROL[2])
		windows(p, x - 0.6, high * 0.12, x + 1, high * 0.56, 2, 4)
		p.plate({ x - 2.3, high, x + 2.3, high, x + 1.7, high + 1.6, x - 1.7, high + 1.6 }, CORAL)
		mast(p, x, high + 1.6, 3, 0.2)
	end
	if kind == 1 then
		truss(p, -7.4, 0, -4.4, 17, 0.5, CORAL, 5)
		stripes(p, -7.8, 16.4, 0, 17.6)
		local q = pen(c, az, el, size * 0.44, far, 0.13)
		giant(q, { main = PETROL, trim = CORAL, fins = true })
		tower(w - 3, 9)
		tank(p, w - 7.5, 0, 1.6, CORAL)
	elseif kind == 2 then
		p.part(function()
			p.oval(0, 0, 6.4, 6.2, ARMOUR[3])
			p.dot(0.6 * p.L, 0.3, 5.7, 5.7, ARMOUR[2])
			p.dot(2 * p.L, 2.6, 2.4, 2, ARMOUR[1])
		end)
		p.bar(-0.9, 0, 0.9, 6, DARK[2])
		tower(-w + 2.8, 12)
		dish(p, w - 3.4, 0, 2, 1)
	else
		tower(-2, 13)
		tower(3.2, 8)
		tank(p, -w + 3, 0, 1.6, PETROL)
		tank(p, -w + 6.4, 0, 1.6, CORAL)
		mast(p, w - 2, 0, 8, 0.24)
	end
	deck(c, az - wide / 2, az + wide / 2, el, size * 0.8, far)
end

local function beam(c: any, az: number, el: number, turn: number, long: number)
	for pass = 1, 2 do
		local wide = if pass == 1 then 1 else 0.5
		for k = 0, 23 do
			local a, b = k / 24, (k + 1) / 24
			local wa, wb = (0.5 + 3.4 * a) * wide, (0.5 + 3.4 * b) * wide
			c:Shape(
				az,
				el,
				{ long * a, -wa, long * b, -wb, long * b, wb, long * a, wa },
				rgb(0xFFFDF2),
				0.28 * (1 - a) ^ 1.3,
				turn
			)
		end
	end
	c:Glow(az, el, 3, 3, rgb(0xFFFBEA), 0.7)
end

-- ─── What stands on them ────────────────────────────────────────────────────────────

-- The tower a giant is launched from: a post on each side, arms that hold him.
local function gantry(p: any, half: number, high: number, of: Tones)
	for s = -1, 1, 2 do
		local x = s * half
		truss(p, x - 1.5, 4, x + 1.5, high, 0.6, of, 8)
		block(p, x - 2.6, 0, x + 2.6, 5, ARMOUR)
		stripes(p, x - 2.6, 3.7, x + 2.6, 4.8)
		block(p, x - 2.2, high * 0.52, x + 2.2, high * 0.64, ARMOUR)
		windows(p, x - 1.6, high * 0.54, x + 1.6, high * 0.62, 3, 1)
		block(p, x - 2.4, high, x + 2.4, high + 2.4, ARMOUR)
		p.bar(x - 2.4, high + 0.5, x + 2.4, high + 1.2, CORAL[2])
		mast(p, x, high + 2.4, 3.4, 0.3)
	end
end

-- Clouds of steam on the ground.
local function steam(p: any, x0: number, x1: number, r: number, seed: number)
	local count = ceil((x1 - x0) / (r * 1.2))
	for pass = 1, 2 do
		for k = 0, count do
			local x = x0 + (x1 - x0) * k / count
			local own = r * (0.7 + 0.5 * luck(seed, k))
			if pass == 1 then
				p.dot(x, own * 0.35, own, own * 0.8, rgb(0xC6D3F0))
			else
				p.dot(x + 0.12 * own * p.L, own * 0.5, own * 0.84, own * 0.64, WHITE)
			end
		end
	end
end

local function hero(c: any)
	local p = pen(c, 339, DECK, 0.96, 0)
	-- The tower stands back, a little paler than he is. Behind it a hall.
	local t = pen(c, 339, DECK, 0.96, 0.2)
	block(t, -22.6, 0, -16, 12, ARMOUR)
	windows(t, -21, 2, -17, 8, 3, 4)
	t.bar(-22.6, 9, -16, 10.4, CORAL[2])
	dish(t, -19.6, 12, 2.6, -1)
	gantry(t, 15.4, 33, STEEL)
	t.rod({ -15.4, 34.2, 15.4, 34.2 }, 1.5, ARMOUR[2])
	stripes(t, -6, 33.6, 6, 34.8)
	for x = -12, 12, 6 do
		lamp(t, x, 33, 0.42, rgb(0xFFE08A))
	end
	giant(p, {
		main = PETROL,
		trim = CORAL,
		fins = true,
		look = 0.45,
		over = true,
		arms = { [-1] = { -13.6, 18.4, -8, 15.4 }, [1] = { 13.2, 22.2, 13.6, 30 } },
	})
	steam(p, -9, 9, 1.7, 3)
	container(p, 18, 0, 5, 2.7, CORAL)
	container(p, 18.4, 2.7, 4.4, 2.6, PETROL)
	chick(p, -12.2, -0.8, 1.25, rgb(0x7CF6E0), -1)
	chick(p, 11, -1, 1.3, rgb(0xFF9A5C), 1)
	chick(p, 14.6, -0.7, 1.2, rgb(0x7CF6E0), 1)
end

local function runway(c: any)
	local p = pen(c, 56, DECK, 1, 0)
	local function top(x: number): number
		return 5 + (if x < -4 then 9.5 * ((-4 - x) / 19) ^ 2 else 0)
	end
	-- The tower that watches it.
	block(p, 10.6, 0, 15.4, 15, ARMOUR)
	windows(p, 11.4, 7, 14.2, 13.6, 2, 4)
	p.plate({ 8.8, 15, 17.2, 15, 18.4, 19, 7.6, 19 }, DARK)
	p.flat({ 8.7, 15.8, 17.3, 15.8, 18, 18.4, 8, 18.4 }, rgb(0x57B7D8))
	p.flat({ 9, 17.2, 13, 17.2, 11.4, 15.8, 8.8, 15.8 }, rgb(0xC9F2F6))
	block(p, 7.2, 19, 18.8, 20.6, ARMOUR)
	p.bar(7.2, 19.4, 18.8, 19.9, CORAL[2])
	mast(p, 13, 20.6, 5, 0.28)
	dish(p, 16.4, 20.6, 1.2, 1)
	-- What carries it.
	for _, x in { -13, -5, 3, 11 } do
		local y = top(x)
		if x < -9 then
			p.rod({ -8.6, 0.6, x, y - 1.4 }, 0.9, STEEL[2])
			p.rod({ -8.6, 0.6, x - 5, top(x - 5) - 1.4 }, 0.9, STEEL[3])
		else
			truss(p, x - 1.1, 0, x + 1.1, y - 1, 0.45, STEEL, 2)
		end
	end
	local upper, lower = {}, {}
	for x = 20, -23, -1 do
		table.insert(upper, x)
		table.insert(upper, top(x))
	end
	for x = -23, 20, 1 do
		table.insert(lower, x)
		table.insert(lower, top(x) - 1.7)
	end
	local slab = table.clone(upper)
	table.move(lower, 1, #lower, #slab + 1, slab)
	p.poly(slab, ARMOUR[2])
	local function strip(from: number, to: number, x0: number, x1: number, colour: Color3)
		local list = {}
		for x = x0, x1 do
			table.insert(list, x)
			table.insert(list, top(x) + from)
		end
		for x = x1, x0, -1 do
			table.insert(list, x)
			table.insert(list, top(x) + to)
		end
		p.flat(list, colour)
	end
	strip(-1.7, -1.2, -23, 20, ARMOUR[3])
	strip(-0.35, 0, -23, 20, rgb(0xFFF1D8))
	strip(-1.1, -0.6, -23, 20, CORAL[2])
	stripes(p, 14, 3.5, 20, 4.7)
	for x = -22, 18, 4 do
		p.rod({ x, top(x), x, top(x) + 0.7 }, 0.24, STEEL[2])
		lamp(p, x, top(x) + 1, 0.42, rgb(0xFFC65C))
	end
	-- Ready to go: a small one on the catapult, made for speed.
	local a, e = p.place(1.5, top(1.5) + 0.5)
	local q = pen(c, a, e, 1, 0)
	q.glow(6.5, 2, 3.4, rgb(0x9FF0FF), 0.9)
	q.flat({ 4.4, 1.2, 4.4, 2.7, 8.8, 1.9 }, rgb(0xE6FFFF))
	q.plate(leaf(2.4, 2.4, 6.4, 2.4, 62, 14), CORAL)
	q.plate(soften({ -7.4, 1.6, -3, 0.7, 4.4, 0.7, 5, 2.9, 1, 3.8, -4, 3.2 }, 2), ARMOUR)
	q.flat({ -3, 1.1, 4.6, 1.1, 4.8, 1.8, -3.4, 1.8 }, PETROL[2])
	q.plate(soften({ -7, 1.2, -9, 1.7, -6.6, 2.5 }, 1, 0.1), GOLD)
	q.lump(-2.6, 3.4, 1.9, 1.2, { rgb(0xE4FCFF), rgb(0x6CC6E4), rgb(0x2E6A94) })
	for k = 0, 2 do
		q.lump(-1.4 + k * 0.95, 4.6 - k * 0.12, 0.6, 0.75, COMB)
	end
	q.plate(leaf(1.4, 1.7, 6, 2.6, -16, 6), PETROL)
	chick(p, 9, top(9), 0.95, rgb(0xFF9A5C), -1)
end

local function dome(c: any)
	local p = pen(c, 94, DECK, 1, 0)
	-- Low halls beside it.
	block(p, -19, 0, -9, 6, ARMOUR)
	windows(p, -18, 1.6, -11, 4.4, 5, 1)
	container(p, 12, 0, 5.4, 2.8, PETROL)
	container(p, 12.8, 2.8, 5, 2.7, GOLD)
	-- The egg in the open shell.
	local R = 10.5
	local steamy = rgb(0xFFF4E2)
	p.poly({ -4, 4, 4, 4, 4, 15.4, -4, 15.4 }, DARK[3])
	p.bar(-4, 4, -2.6, 15.4, DARK[2])
	p.glow(0, 6, 6, rgb(0xFFB878), 0.8)
	p.part(function()
		p.oval(0, 14.6, 5, 7, ARMOUR[3])
		p.dot(0.5 * p.L, 14.8, 4.4, 6.4, ARMOUR[2])
		p.dot(1.9 * p.L, 17.4, 1.5, 2.2, ARMOUR[1])
	end)
	local band = {}
	for k = 0, 8 do
		table.insert(band, -4.92 + k * 1.23)
		table.insert(band, 14.4 + (if k % 2 == 0 then 0 else 1.5))
	end
	for k = 8, 0, -1 do
		table.insert(band, (-4.92 + k * 1.23) * 0.97)
		table.insert(band, 12.4 + (if k % 2 == 0 then 0 else 1.5))
	end
	p.flat(band, CORAL[2])
	p.lump(0, 22, 0.7, 1, COMB)
	p.part(function() -- a round window in it
		p.oval(0, 17.8, 1.5, 1.5, GOLD[2])
		p.dot(0, 17.8, 1.1, 1.1, rgb(0x3F9AC4))
		p.dot(0.35 * p.L, 18.2, 0.4, 0.4, WHITE)
	end)
	for k = 0, 4 do
		p.dot(-3 + k * 1.5, 7.2 - 0.5 * (k % 2), 1.6, 1.5, steamy)
	end
	-- Two halves of the roof, moved apart.
	for s = -1, 1, 2 do
		local shell = {}
		for k = 0, 12 do
			local a = rad(90 * k / 12)
			table.insert(shell, s * (3.4 + (R - 0.6) * cos(a)))
			table.insert(shell, 4.6 + (R + 1.2) * sin(a) * 0.98)
		end
		table.insert(shell, s * 3.4)
		table.insert(shell, 4.6)
		p.plate(shell, ARMOUR, if s == p.L then 0.2 else 0.62)
		p.flat({ s * 3.4, 4.6, s * 4.6, 4.6, s * 4.6, 16, s * 3.4, 16.2 }, DARK[3])
		p.arc(s * 3.4, 4.6, R - 3.4, 0.16, if s > 0 then 0 else 90, if s > 0 then 90 else 180, ARMOUR[3])
		sign(p, s * 8.8, 8.4, 1.8, PETROL)
	end
	block(p, -14.4, 0, 14.4, 4.8, ARMOUR, 0.16)
	p.bar(-14.4, 3, 14.4, 4, PETROL[2])
	stripes(p, -5, 0, 5, 1.6)
	windows(p, -12.8, 0.9, -6, 2.4, 5, 1)
	windows(p, 6, 0.9, 12.8, 2.4, 5, 1)
	for k = 0, 2 do
		chick(
			p,
			-10.4 + k * 2.5,
			4.8,
			0.9,
			if k == 1 then rgb(0xFF9A5C) else rgb(0x7CF6E0),
			if k == 0 then -1 else 1
		)
	end
end

local function sock(p: any, x: number, y: number, s: number, of: Tones, tilt: number)
	local co, si = cos(rad(tilt)) * s, sin(rad(tilt)) * s
	local function at(points: { number }): { number }
		local list = {}
		for i = 1, #points, 2 do
			table.insert(list, x + points[i] * co - points[i + 1] * si)
			table.insert(list, y + points[i] * si + points[i + 1] * co)
		end
		return list
	end
	p.plate(soften(at({ -1, 0, 1, 0, 1, -3.6, 3, -4.6, 3, -6, 0.2, -6.2, -1, -4.6 }), 2, 0.17), of)
	p.flat(at({ -1, -1.7, 1, -1.7, 1, -2.5, -1, -2.5 }), rgb(0xFFF7E4))
	p.flat(at({ -1, -3.1, 1, -3.1, 1.1, -3.8, -1, -3.9 }), rgb(0xFFF7E4))
	p.flat(at({ -1, -0.1, 1, -0.1, 1, -0.9, -1, -0.9 }), of[3])
	p.plate(at({ -0.25, 0.7, 0.25, 0.7, 0.25, -0.6, -0.25, -0.6 }), GOLD)
end

local function washing(c: any)
	local p = pen(c, 139, DECK, 0.82, 0)
	block(p, 19.4, 0, 26.2, 26, ARMOUR)
	p.bar(19.4, 19.6, 26.2, 21.4, PETROL[2])
	windows(p, 21, 2.6, 25.4, 17.6, 3, 6)
	p.plate({ 18.4, 26, 27.2, 26, 25.8, 28.6, 19.8, 28.6 }, PETROL)
	mast(p, 24, 28.6, 3.4, 0.3)
	truss(p, -0.6, 0, 2, 29, 0.55, CORAL, 9)
	block(p, -1.6, 29, 3, 31, ARMOUR)
	-- The line, from tower to tower.
	local function hang(x: number): number
		local u = (x - 1) / 18.6
		return 30 - 2.8 * u - 7 * u * (1 - u)
	end
	local line = {}
	for x = 1, 19.6, 1.24 do
		table.insert(line, x)
		table.insert(line, hang(x))
	end
	p.rod(line, 0.24, STEEL[1])
	local a = p.place(-13.4, 0)
	giant(pen(c, a, DECK, 0.82, 0), {
		main = CORAL,
		trim = GOLD,
		look = 0.85,
		over = true,
		arms = { [-1] = { -10.6, 16.8, -7.4, 12.6 }, [1] = { 13.6, 21.4, 15.4, 27.4 } },
	})
	sock(p, 5.6, hang(5.6), 1.5, COMB, 2)
	sock(p, 10.4, hang(10.4), 1.5, PETROL, -5)
	sock(p, 15.2, hang(15.2), 1.5, GOLD, 4)
	sock(p, -20.4, 9.6, 1.4, COMB, -10)
	p.plate({ 4.4, 0, 10.4, 0, 11.4, 3.4, 3.4, 3.4 }, GOLD) -- the basket
	p.line({ 4, 1.9, 10.8, 1.9 }, 0.24, GOLD[3])
	p.lump(5.8, 3.8, 1.6, 0.9, PETROL)
	p.lump(8.8, 3.8, 1.8, 0.8, COMB)
	chick(p, 14.4, -0.7, 1.3, nil, -1)
end

local function sleeper(c: any)
	local p = pen(c, 175, DECK, 0.84, 0)
	gantry(p, 14, 28, GOLD)
	giant(p, {
		main = GOLD,
		trim = PETROL,
		crown = CORAL,
		look = 0.7,
		nod = 0.6,
		mood = "sleep",
		arms = { [-1] = { -9.4, 17, -8.8, 10.8 }, [1] = { 9.4, 17, 8.8, 10.8 } },
	})
	-- The bubble at his beak.
	local a, e = p.place(6.6, 25.2)
	c:Disc(a, e, 3.7, INK, 0.75)
	c:Disc(a, e, 3.5, rgb(0xBFEAF6), 1)
	c:Disc(a - 0.3, e - 0.35, 2.9, rgb(0xDDF7FB))
	c:Oval(a - 1.4, e + 1.5, 0.9, 0.55, WHITE, 1, nil, 40)
	c:Arc(a, e, 2.8, 0.3, 285, 350, rgb(0xFFC9B4))
	chick(p, 10.6, -0.8, 1.1, nil, -1)
	tank(p, 19.6, 0, 2, CORAL)
	tank(p, 24.4, 0, 2, PETROL)
end

-- The carrier: a hen, and a ship.
local function carrier(c: any)
	local p = pen(c, 212, 2.5, 1, 0)
	local breath = rgb(0x9FF0FF)
	for _, x in { -9, -1, 7 } do
		p.glow(x, -10.4, 5, breath, 0.8)
		p.flat({ x - 1.4, -8.4, x + 1.4, -8.4, x + 0.2, -14, x - 0.2, -14 }, rgb(0xE0FCFF), 0.85)
		p.plate({ x - 2, -8.8, x + 2, -8.8, x + 1.5, -6, x - 1.5, -6 }, STEEL)
	end
	-- Its tail: engines behind fins.
	for i, q in { { 158, 13 }, { 141, 15 }, { 124, 15.5 }, { 107, 14 } } do
		p.plate(leaf(-13, 0.5, q[2], 5.4, q[1], -16), if i % 2 == 1 then PETROL else ARMOUR)
	end
	for k = 0, 1 do
		p.glow(-23.6, -2.4 + k * 3.8, 3.6, rgb(0xFFB060), 0.9)
		p.plate(
			{ -20, -3.6 + k * 3.8, -23.4, -4 + k * 3.8, -23.4, -0.8 + k * 3.8, -20, -1.2 + k * 3.8 },
			STEEL
		)
		p.dot(-23.4, -2.4 + k * 3.8, 0.5, 1.2, rgb(0xFFF1B8))
	end
	-- Hull with neck.
	p.plate(
		soften({
			-21,
			1.6,
			-18.4,
			-4.6,
			-10,
			-7.6,
			6,
			-7.8,
			14.4,
			-4.6,
			18.4,
			2,
			18.8,
			9.6,
			17,
			14.6,
			11,
			14.8,
			8.6,
			9.4,
			4,
			5.2,
			-8,
			4.6,
			-15,
			5.4,
		}, 3, 0.2),
		ARMOUR,
		0.4
	)
	p.flat(soften({ -17, -4.6, -10, -7.4, 6, -7.6, 13.6, -4.8, 15, -3.4, 4, -4.8, -10, -4.6 }, 1), PETROL[2])
	p.line({ -18, -1.6, -8, -2.8, 6, -2.8, 16.4, -0.6 }, 0.2, ARMOUR[3])
	for k = 0, 9 do
		p.dot(-8 + k * 2.1, 3.1 - 0.02 * k, 0.42, 0.42, if k % 3 == 1 then rgb(0xFFD978) else rgb(0x2E6A94))
	end
	-- Plates like feathers, in rows.
	for row, q in
		{
			{ -18.4, 2.4, 3 },
			{ -17.6, 0.2, 3 },
			{ -16.8, -2, 2 },
			{ 9.4, 1.4, 4 },
			{ 10.4, -0.8, 3 },
			{ 11.6, 10.6, 3 },
			{ 11.2, 8.8, 3 },
		}
	do
		for k = 0, q[3] - 1 do
			local x, y = q[1] + k * 2 + (row % 2) * 0.5, q[2]
			p.arc(x, y, 1, 0.24, 180, 360, if row <= 3 then rgb(0x8496CC) else rgb(0xB4C2E4))
		end
	end
	-- Its wing is a hangar, with somebody at the door.
	p.plate(soften({ -10.4, 1.9, -11.6, -2, -7, -5.4, 2, -5.8, 7.6, -3, 7, 1.6, 0, 2.7 }, 2), CORAL)
	p.poly(soften({ -8.6, 0.8, -9, -2.2, -6, -4, 1.6, -4.4, 5.4, -2.4, 5, 0.6 }, 1), DARK[3])
	p.bar(-8, -3.2, 4.4, -2.7, rgb(0xFFD978), 0.9)
	for k = 0, 2 do
		local a, e = p.place(-5.6 + k * 3.8, -3)
		local q = pen(c, a, e, 0.115, 0, 0.1)
		giant(q, { main = if k == 1 then CORAL else PETROL, trim = GOLD })
	end
	-- Head: the bridge.
	p.part(function()
		p.lump(9.6, 19.4, 1.7, 2, COMB, 20)
		p.lump(12.6, 21, 2, 2.6, COMB)
		p.lump(15.6, 19.8, 1.7, 2.1, COMB, -20)
	end)
	p.lump(18.6, 11.2, 1.2, 1.9, COMB)
	p.lump(13, 15, 5.4, 4.8, ARMOUR)
	p.plate(soften({ 17.4, 17, 23.6, 14.4, 17.6, 12.6 }, 1, 0.12), GOLD)
	p.flat({ 17.8, 14.9, 22.6, 14.5, 17.8, 14.4 }, GOLD[3])
	p.poly(soften({ 11, 16.8, 17.4, 16.8, 17.8, 14.4, 11.4, 14.2 }, 1), DARK[3])
	p.flat({ 11.6, 16.4, 17, 16.4, 17.2, 15.7, 11.7, 15.7 }, rgb(0x57B7D8))
	p.part(function()
		p.oval(14.6, 15.5, 1.05, 1.15, WHITE)
		p.dot(14.8, 15.4, 0.6, 0.72, INK)
		p.dot(15, 15.8, 0.24, 0.24, WHITE)
	end)
	mast(p, 8.2, 15.4, 4, 0.24)
	sign(p, 11.6, 5.8, 2.5, PETROL)
	-- A way over to the deck.
	stripes(p, 18.8, -3, 24, -2.1)
end

local function painted(c: any)
	local p = pen(c, 253, DECK, 0.92, 0)
	giant(p, {
		main = PETROL,
		trim = COMB,
		kneel = true,
		half = PRIMER,
		fins = false,
		look = -0.6,
		over = true,
		arms = { [-1] = { -11.6, 17.4, -9, 21.6 }, [1] = { 11, 17.4, 11.6, 11.4 } },
	})
	-- Scaffold, painters.
	truss(p, 14.6, 0, 17.4, 19, 0.45, GOLD, 6)
	truss(p, 21.8, 0, 24.6, 19, 0.45, GOLD, 6)
	for _, y in { 7, 13.6, 19 } do
		block(p, 13, y, 26, y + 0.8, STEEL, 0)
	end
	p.rod({ 15.4, 15.8, 11.6, 16.8 }, 0.3, GOLD[3])
	p.plate(rounded(10.6, 15.4, 12, 18.6, 0.4), CORAL)
	chick(p, 16.2, 14.4, 1.15, nil, -1)
	chick(p, 20.6, 7.8, 1.15, nil, -1)
	p.plate({ 22, 14.4, 24, 14.4, 24.3, 16.2, 21.7, 16.2 }, STEEL)
	p.dot(23, 16.2, 1.25, 0.34, CORAL[2])
	-- What is wet on his shoulder.
	p.flat(
		soften({ 5.8, 18.6, 9, 18.8, 10.6, 17.4, 9.6, 13.8, 8.9, 15, 8.2, 12.2, 7.3, 14.6, 6.4, 13.4 }, 2),
		CORAL[2]
	)
	p.plate({ -17.6, 0, -13.8, 0, -13.2, 3.4, -18.2, 3.4 }, STEEL)
	p.dot(-15.7, 3.4, 2.4, 0.6, PETROL[1])
	p.flat({ -17.2, 3.3, -16.2, 3.3, -16.4, 1.2, -16.9, 1.2 }, PETROL[1])
	chick(p, -20.6, -0.4, 1.15, rgb(0x7CF6E0), -1)
end

local function headonly(c: any)
	local p = pen(c, 291, DECK, 0.9, 0)
	block(p, 9, 0, 21, 10, ARMOUR)
	p.part(function()
		local roof = {}
		for k = 0, 12 do
			table.insert(roof, 15 + 6 * cos(rad(15 * k)))
			table.insert(roof, 10 + 3.6 * sin(rad(15 * k)))
		end
		p.plate(roof, PETROL)
	end)
	p.poly({ 11, 0, 19, 0, 19, 7.4, 11, 7.4 }, DARK[3])
	stripes(p, 11, 7.4, 19, 8.6)
	for k = 0, 3 do
		p.bar(11.4, 0.6 + k * 1.7, 18.6, 0.8 + k * 1.7, STEEL[3])
	end
	-- The crane.
	truss(p, -17, 0, -13.6, 32, 0.7, GOLD, 9)
	p.part(function()
		for k = 0, 9 do
			local x = -20 + k * 3
			p.rod({ x, 32.4, x + 1.5, 34.8, x + 3, 32.4 }, 0.4, GOLD[3])
		end
		p.rod({ -24, 32.4, 11, 32.4 }, 0.7, GOLD[2])
		p.rod({ -20, 34.8, 8.6, 34.8 }, 0.5, GOLD[1])
	end)
	block(p, -25, 29.4, -20.6, 32.6, STEEL)
	block(p, -17.6, 28.4, -12.4, 32, ARMOUR)
	windows(p, -16.6, 29.4, -13.4, 31.2, 2, 1)
	mast(p, -15.3, 35, 3, 0.3)
	-- His head.
	p.rod({ 0, 32, 0, 27.6 }, 0.3, STEEL[1])
	p.rod({ 0, 27.8, -3.8, 21.6 }, 0.24, STEEL[1])
	p.rod({ 0, 27.8, 3.8, 21.6 }, 0.24, STEEL[1])
	head(p, 0, 14, 1.62, CORAL, -0.5)
	p.plate({ -2.4, 12.6, 2.4, 12.6, 2.8, 14.2, -2.8, 14.2 }, DARK)
	for s = -1, 1 do
		p.rod(
			{ s * 1.2, 12.6, s * 1.5, 11, s * 0.9 + 0.3, 9.8 },
			0.34,
			if s == 0 then CORAL[2] else PETROL[2]
		)
	end
	-- And his boots, which have been here since Tuesday.
	for s = -1, 1, 2 do
		for _, x in { 2.4, 5.7, 4 } do
			p.lump(s * x, 0.75, 1.15, 0.85, GOLD)
		end
		p.plate(
			soften({ s * 1.8, 1.2, s * 6.1, 1.2, s * 7, 5, s * 6, 7.6, s * 2.4, 7.6, s * 1.4, 5 }, 2),
			ARMOUR
		)
		p.flat({ s * 3.2, 2.2, s * 4.8, 2.2, s * 5, 6, s * 3, 6 }, CORAL[2])
		p.part(function()
			p.oval(s * 4.1, 7.6, 1.9, 0.6, DARK[2])
		end)
	end
	container(p, -12.4, 0, 5.2, 2.8, CORAL)
	container(p, -11.8, 2.8, 4.8, 2.7, ARMOUR)
	chick(p, 7.6, -0.6, 1.1, rgb(0xFF9A5C), -1)
end

-- An egg with fins, on its way to nowhere in particular.
local function lost(c: any)
	local points = {}
	local function add(az: number, el: number)
		table.insert(points, az)
		table.insert(points, el)
	end
	local start = 238
	local function around(turn: number): (number, number)
		local a, u = rad(start - turn), turn / 510
		return 13 + 5 * u + (8.6 - 1.2 * u) * cos(a), 26 + 1.6 * u + (7.8 - 1.2 * u) * sin(a)
	end
	local ax, ay = around(0)
	for k = 0, 11 do -- up from the end of the runway
		local t = k / 12
		add(33 + (ax - 33) * t, 7.5 + (ay - 7.5) * t - 1.2 * sin(pi * t))
	end
	for k = 0, 44 do -- once around and over the top again
		local x, y = around(k * 510 / 44)
		add(x, y)
	end
	local bx, by = points[#points - 1], points[#points]
	for k = 1, 12 do
		local t = k / 12
		add(bx + (43 - bx) * t, by - 3.4 * t - 2 * t * (1 - t))
	end
	trail(c, points, 0.4, 1.6, 1)
	local az, el = points[#points - 1], points[#points]
	local p = pen(c, az + 2.6, el - 0.6, 1, 0)
	p.glow(-4, 0.6, 3.6, rgb(0xFFB060), 0.9)
	p.flat({ -2.6, 1.6, -2.6, -0.6, -6.4, 0.8 }, rgb(0xFFF1B8))
	for _, q in { { 128, 1 }, { 232, -1 } } do
		p.plate(leaf(-1.4, q[2] * 1.2, 3.8, 2, q[1], 8 * q[2]), CORAL)
	end
	p.lump(0.4, 0, 3.4, 2.4, ARMOUR, -6)
	p.flat({ -1.9, -1.7, -0.9, -2.1, -0.5, 2.3, -1.6, 2.1 }, CORAL[2])
	p.part(function()
		p.oval(1.7, 0.35, 1.2, 1.15, GOLD[2])
		p.dot(1.7, 0.35, 0.9, 0.86, CHICK[2])
	end)
	p.dot(1.45, 0.5, 0.16, 0.22, INK)
	p.dot(2.15, 0.5, 0.16, 0.22, INK)
	p.dot(1.85, 0.12, 0.24, 0.17, CORAL[2])
end

return {
	Turn = 0,

	Paint = function(c: any, _look: any, rng: any)
		air(c)
		cirrus(c)
		heights(c, rng)
		patrol(c)
		sunrise(c)
		heads(c, rng)
		planet(c)
		chickland(c)

		-- ─── Far away ───────────────────────────────────────────────────────────
		for _, q in
			{
				{ 356, 0.36, 3 },
				{ 44, 0.32, 2 },
				{ 80, 0.38, 1 },
				{ 114, 0.42, 3 },
				{ 156, 0.4, 1 },
				{ 190, 0.36, 2 },
				{ 233, 0.42, 1 },
				{ 272, 0.4, 3 },
				{ 314, 0.44, 2 },
			}
		do
			outpost(c, q[1], -2, 13, q[2], 0.68, q[3])
		end
		for _, q in
			{ { 114, 0.72, 1 }, { 155, 0.68, 2 }, { 233, 0.7, 3 }, { 272, 0.74, 1 }, { 315, 0.72, 3 } }
		do
			outpost(c, q[1] + 1, -5, 17, q[2], 0.36, q[3])
		end
		for _, q in
			{ { 318, 100 }, { 326, 78 }, { 108, 97 }, { 120, 72 }, { 196, 108 }, { 230, 80 }, { 276, 96 } }
		do
			beam(c, q[1], -4, q[2], 56)
		end

		-- ─── Near ───────────────────────────────────────────────────────────────
		deck(c, 316, 363, DECK, 1, 0)
		hero(c)
		deck(c, 45, 113, DECK, 1, 0)
		runway(c)
		dome(c)
		deck(c, 119, 199, DECK, 1, 0)
		washing(c)
		sleeper(c)
		carrier(c)
		deck(c, 234, 312, DECK, 1, 0)
		painted(c)
		headonly(c)
		lost(c)
	end,
}
