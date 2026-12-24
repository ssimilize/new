--!native
-- Pirate Sky: a red evening, a sailor's delight. Coral above, wine at the very top, gold at the horizon, and where other worlds
-- have a sea there are clouds: billows in rows like waves, cream on top, rose and plum in the shade. Ships sail in them.
--
-- Where what stands (azimuth): 20 the sun, half sunk, 346 the great galleon that sails towards it, 54 the island with the cave full
-- of gold, 82 the floating island and its waterfall, 113 the galleon with the patches, 150 the harbour town of stranded ships, 192
-- the rock that is an anchor, 226 the galleon on the crane, 266 the lighthouse on a capybara of rock, 306 the race of the rowing
-- boats. Above 32 long feathers of cloud, a kite, first stars and a compass rose (30, 62). Below: a dotted line from an island
-- in the shape of a paw to a great X (38, -27), and a whale of cloud (322, -37).
-- The light comes from the sun of this sky: from the left where it stands to the left, from the right where it stands there.
-- Whoever looks twice: the crews are capybaras with an orange on the head. One has caught a boot, one digs exactly beside the X,
-- and the shark's fins at 318 are paper hats.

local Brushes = require(script.Parent.Parent.Brushes)

local sin, cos, rad, deg, abs, sqrt, floor, ceil, clamp, max, min, pi, exp, atan2 =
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
	math.exp,
	math.atan2

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

type Tones = { Color3 } -- in the light, half, in the shade

local WOOD: Tones = { rgb(0xF2A262), rgb(0xCE6A44), rgb(0x92404A) }
local PALE: Tones = { rgb(0xFFD79A), rgb(0xF0AC6C), rgb(0xBE6E58) }
local CANVAS: Tones = { rgb(0xFFF8E6), rgb(0xFFEBCB), rgb(0xEDBCA0) }
local RED: Tones = { rgb(0xFF7D66), rgb(0xE5433F), rgb(0xA92A4C) }
local GOLD: Tones = { rgb(0xFFEE9E), rgb(0xFFC640), rgb(0xE08A34) }
local ROCK: Tones = { rgb(0xFFBE98), rgb(0xE08682), rgb(0xA3506E) }
local SAND: Tones = { rgb(0xFFF0B8), rgb(0xFFD588), rgb(0xE59C6C) }
local LEAF: Tones = { rgb(0x9FE3B8), rgb(0x4DBE9E), rgb(0x2A8B86) }
local FUR: Tones = { rgb(0xF8C48E), rgb(0xDE9862), rgb(0xA8604C) }
local ORANGE: Tones = { rgb(0xFFC25A), rgb(0xFF922E), rgb(0xDB5C2C) }
local CLOUD: Tones = { rgb(0xFFF6DF), rgb(0xFFDDAE), rgb(0xE6909A) }
local NIGHT = rgb(0x5A2348) -- inside of things
local GLOW = rgb(0xFFD75E)
local INK = rgb(0x4A1E3C)

local SUN = 20

local function smooth(from: number, to: number, x: number): number
	local u = clamp((x - from) / (to - from), 0, 1)
	return u * u * (3 - 2 * u)
end

-- The same number for the same place, 0 to 1.
local function luck(a: number, b: number): number
	local v = sin(a * 12.9898 + b * 78.233) * 43758.5453
	return v - floor(v)
end

local function apart(one: number, two: number): number
	return abs((one - two + 180) % 360 - 180)
end

-- On which side of a thing the sun stands: -1 left, 1 right.
local function sunward(az: number): number
	return if (az - SUN) % 360 < 180 then -1 else 1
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

-- Corners cut, again and again, until they are round.
local function soften(points: { number }, times: number, share: number?): { number }
	local s = share or 0.24
	for _ = 1, times do
		local list, n = {}, #points
		for i = 1, n, 2 do
			local j = if i + 2 > n then 1 else i + 2
			local x0, y0, x1, y1 = points[i], points[i + 1], points[j], points[j + 1]
			table.insert(list, x0 * (1 - s) + x1 * s)
			table.insert(list, y0 * (1 - s) + y1 * s)
			table.insert(list, x0 * s + x1 * (1 - s))
			table.insert(list, y0 * s + y1 * (1 - s))
		end
		points = list
	end
	return points
end

-- ─── The air ────────────────────────────────────────────────────────────────────────

local AIR = {
	{ -90, rgb(0xB4536E) },
	{ -20, rgb(0xF5A583) },
	{ -4, rgb(0xFFD28C) },
	{ 3, rgb(0xFFD88C) },
	{ 9, rgb(0xFFBE76) },
	{ 16, rgb(0xFF9A68) },
	{ 24, rgb(0xF27463) },
	{ 33, rgb(0xDB5462) },
	{ 45, rgb(0xBF3D60) },
	{ 62, rgb(0x9C2A56) },
	{ 90, rgb(0x7C1D4A) },
}

-- Between the colours a curve without corners, or every one of them makes a band.
local function air(): { any }
	local parts = {}
	for i, name in { "R", "G", "B" } do
		local list = {}
		for _, s in AIR do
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

local SUNK = 2.5 -- the elevation of the sun's middle

local function sun(c: any)
	-- The whole sky leans towards it: gold around it, more rose on the other side.
	c:Field(-6, 74, 2.4, function(az, el)
		local d = apart(az, SUN)
		local near = exp(-(d / 52) ^ 2) * exp(-((el - 4) / 26) ^ 2)
		local away = smooth(70, 180, d) * exp(-((el - 10) / 16) ^ 2)
		if near * 0.62 > away * 0.42 then
			return 1, 0.8, 0.47, near * 0.62
		end
		return 0.98, 0.5, 0.48, away * 0.42
	end)
	-- Broad rays that fade.
	local sx, sy, sz = Brushes.way(SUN, SUNK)
	local a, e = rad(SUN), rad(SUNK)
	c:Field(-4, 76, 0.9, function(az, el)
		local x, y, z = Brushes.way(az, el)
		local ahead = x * sx + y * sy + z * sz
		if ahead < 0.2 then
			return 1, 0.9, 0.6, 0
		end
		local right = x * cos(a) + z * sin(a)
		local up = -x * sin(a) * sin(e) + y * cos(e) + z * cos(a) * sin(e)
		local way = atan2(up, right)
		local far = deg(math.acos(min(ahead, 1)))
		local beam = smooth(0.1, 0.75, 0.5 + 0.5 * sin(way * 14 + 0.9 * sin(way * 5 + 1)))
		return 1, 0.91, 0.62, 0.36 * beam * smooth(74, 12, far) ^ 1.3
	end)
	c:Glow(SUN, SUNK, 34, 30, rgb(0xFFE08C), 0.75)
	c:Glow(SUN, SUNK, 21, 20, rgb(0xFFF0B4), 0.8)
	c:Disc(SUN, SUNK, 13.4, rgb(0xFFD45E))
	c:Disc(SUN, SUNK, 12.7, rgb(0xFFE88E))
	c:Disc(SUN, SUNK - 0.4, 11.4, rgb(0xFFF6C4))
end

-- Long and narrow, thin at both ends, bent: { x0, y0 } to { x1, y1 }.
local function wisp(
	x0: number,
	y0: number,
	x1: number,
	y1: number,
	bend: number,
	wide: number,
	lean: number
): { number }
	local over, under = {}, {}
	for k = 0, 16 do
		local t = k / 16
		local x = x0 + (x1 - x0) * t
		local y = y0 + (y1 - y0) * t + bend * sin(pi * t)
		local w = wide * sin(pi * t ^ lean) ^ 0.8
		table.insert(over, x)
		table.insert(over, y + w)
		table.insert(under, 1, y - w * 0.7)
		table.insert(under, 1, x)
	end
	return table.move(under, 1, #under, #over + 1, over)
end

-- A feather of cloud, lit from below: many wisps out of one quill.
local function feather(
	c: any,
	az: number,
	el: number,
	long: number,
	turn: number,
	way: number,
	seed: number,
	strong: number
)
	local high = smooth(30, 62, el)
	local rose = rgb(0xF07A78):Lerp(rgb(0xC94468), high)
	local gold = rgb(0xFFC98A):Lerp(rgb(0xF08A78), high)
	local co, si = cos(rad(turn)), sin(rad(turn))
	local function lay(points: { number }, colour: Color3, alpha: number)
		local list = {}
		for i = 1, #points, 2 do
			local x, y = points[i] * way, points[i + 1]
			table.insert(list, x * co - y * si)
			table.insert(list, x * si + y * co)
		end
		c:Shape(az, el, list, colour, alpha * strong)
	end
	for i = 1, 8 do
		local u = (i - 0.5) / 8
		local x0 = -long * 0.52 + long * 0.6 * u
		local y0 = long * 0.03 * sin(u * 4)
		local out = long * (0.34 + 0.16 * luck(seed, i)) * (1.1 - 0.4 * u)
		local up = 0.1 + 0.2 * luck(seed, i + 60)
		local wide = long * 0.026 * (0.75 + 0.6 * luck(seed, i + 30))
		local x1, y1 = x0 + out, y0 + out * up
		local bend = -out * 0.07
		lay(wisp(x0, y0, x1, y1, bend, wide * 1.9, 0.75), rose, 0.2)
		lay(wisp(x0, y0, x1, y1, bend, wide * 1.35, 0.72), rose, 0.3)
		lay(wisp(x0, y0, x1, y1, bend, wide * 0.85, 0.7), rose, 0.45)
		lay(wisp(x0, y0 - wide * 0.45, x1, y1 - wide * 0.3, bend, wide * 0.4, 0.7), gold, 0.5)
	end
	lay(wisp(-long * 0.58, -long * 0.02, long * 0.54, long * 0.03, long * 0.02, long * 0.045, 0.8), rose, 0.4)
	lay(wisp(-long * 0.56, -long * 0.025, long * 0.5, long * 0.02, long * 0.02, long * 0.03, 0.8), rose, 0.7)
	lay(wisp(-long * 0.54, -long * 0.045, long * 0.44, 0, long * 0.02, long * 0.014, 0.8), gold, 0.85)
end

-- What the evening makes of things far away.
local function hazeAt(az: number): Color3
	return rgb(0xFFB795):Lerp(rgb(0xFFDB98), exp(-(apart(az, SUN) / 60) ^ 2))
end

-- Clouds that stand at the horizon, lit by the sun from the side.
local function tower(c: any, az: number, el: number, wide: number, high: number, seed: number, far: number)
	local lit = sunward(az)
	local haze = hazeAt(az)
	local near = exp(-(apart(az, SUN) / 70) ^ 2)
	local tones = {
		rgb(0xFFF3D2):Lerp(haze, far * 0.35),
		rgb(0xFFC9A0):Lerp(rgb(0xFFD48E), near):Lerp(haze, far * 0.6),
		rgb(0xF59A90):Lerp(rgb(0xFFB47C), near):Lerp(haze, far * 0.7),
		rgb(0xDF7488):Lerp(rgb(0xF99A70), near):Lerp(haze, far * 0.75),
	}
	local rows = {}
	for row = 0, 3 do
		local puffs = {}
		local up = row / 3.6
		local half = (1 - up) ^ 0.75 * (0.86 + 0.2 * luck(seed, row))
		local count = max(2, 6 - row)
		for i = 0, count - 1 do
			local lean = 0.16 * up * (luck(seed, 9) - 0.5)
			local x = (-half + 2 * half * i / (count - 1) + (luck(seed + row, i) - 0.5) * 0.14 + lean) * wide
			local y = up * high + (luck(seed, i + row * 7) - 0.5) * high * 0.12
			local r = (0.32 - 0.12 * up) * (0.8 + 0.45 * luck(seed + i, row + 5)) * (wide + high) * 0.5
			table.insert(puffs, { x, y, r })
			for k = 0, 2 do -- smaller ones on its shoulders
				local a = rad(35 + 55 * k + 30 * luck(seed + i, k + row))
				local s = r * (0.34 + 0.2 * luck(seed + row, k + i))
				table.insert(puffs, { x + r * 0.8 * cos(a), y + r * 0.8 * sin(a), s })
			end
		end
		rows[4 - row] = puffs -- the upper ones stand behind
	end
	for _, puffs in rows do
		for pass, q in { { 1.03, 0, 0 }, { 0.95, 0.05, 0.05 }, { 0.78, 0.17, 0.18 }, { 0.46, 0.36, 0.4 } } do
			for _, s in puffs do
				local a, e = c:At(az, el, s[1] + lit * q[2] * s[3], s[2] + q[3] * s[3])
				c:Disc(a, e, s[3] * q[1], tones[5 - pass])
			end
		end
	end
	c:Glow(az, el - 1, wide * 1.7, high * 0.6, haze, 0.75)
end

-- ─── The sea of clouds ──────────────────────────────────────────────────────────────

-- From the horizon to the feet: { elevation, half the width of a billow }.
local ROWS = {
	{ -0.7, 1.1 },
	{ -2.2, 1.4 },
	{ -4.7, 1.9 },
	{ -8.5, 2.6 },
	{ -13.8, 3.5 },
	{ -21, 4.6 },
	{ -30, 5.8 },
	{ -41, 7 },
	{ -53.5, 8 },
}

-- How much of the lane of light lies here.
local function lane(az: number, el: number): number
	local wide = 11 + max(-el, 0) * 0.5
	return exp(-(apart(az, SUN) / wide) ^ 2) * smooth(-62, -18, el)
end

local function seaTones(az: number, el: number): Tones
	local far = smooth(-15, 0, el)
	local gold = lane(az, el)
	local near = exp(-(apart(az, SUN) / 80) ^ 2)
	local haze = hazeAt(az)
	local deepest = smooth(-36, -84, el)
	return {
		rgb(0xFFF1D6):Lerp(rgb(0xFFF9CE), gold):Lerp(haze, far * 0.3):Lerp(rgb(0xFFDDC4), deepest * 0.6),
		rgb(0xFFCB9C)
			:Lerp(rgb(0xFFD67E), max(gold, near * 0.6))
			:Lerp(haze, far * 0.5)
			:Lerp(rgb(0xF2A898), deepest * 0.8),
		rgb(0xEC8A8C)
			:Lerp(rgb(0xFFA95C), max(gold * 0.9, near * 0.4))
			:Lerp(haze, far * 0.4)
			:Lerp(rgb(0xCB6C88), deepest * 0.8),
		rgb(0xB0557E):Lerp(rgb(0xEA8258), gold):Lerp(haze, far * 0.35):Lerp(rgb(0x96476F), deepest * 0.7),
	}
end

-- A group of billows as one wave: first its shade, then its colours, then a curl on the greatest.
local function wave(c: any, az: number, el: number, r: number, seed: number, tones: Tones)
	local lit = sunward(az)
	local flat = 0.62 + 0.24 * smooth(-10, -50, el)
	local puffs = {}
	for i, q in
		{
			{ -1.5, -0.2, 0.62 },
			{ 1.45, -0.24, 0.58 },
			{ -0.72, 0.16, 0.84 },
			{ 0.75, 0.08, 0.78 },
			{ 0.02, 0.34, 1 },
		}
	do
		puffs[i] = {
			q[1] * r + (luck(seed, i) - 0.5) * r * 0.3,
			(q[2] * flat + (luck(seed, i + 8) - 0.5) * 0.12) * r,
			q[3] * r * (0.86 + 0.28 * luck(seed, i + 16)),
		}
	end
	for pass, q in { { 1.05, 0, -0.02 }, { 1, 0, 0.03 }, { 0.87, 0.07, 0.18 }, { 0.52, 0.24, 0.44 } } do
		for _, s in puffs do
			local a, e = c:At(az, el, s[1] + lit * q[2] * s[3], s[2] + q[3] * s[3] * flat)
			c:Oval(a, e, s[3] * q[1], s[3] * q[1] * flat, tones[5 - pass])
		end
	end
	if el < -2.5 then
		local s = puffs[if luck(seed, 40) > 0.5 then 5 else 3]
		local a, e = c:At(az, el, s[1] - lit * s[3] * 0.12, s[2] - s[3] * 0.05)
		local from = if lit < 0 then -70 else 160
		local w = max(r * 0.05, 0.14)
		c:Arc(a, e, s[3] * 0.6 * flat ^ 0.3, w, from, from + 90, tones[3], 0.8)
		if luck(seed, 41) > 0.4 then
			c:Arc(a, e, s[3] * 0.36 * flat ^ 0.3, w, from - 24, from + 84, tones[3], 0.65)
		end
	end
end

-- The rows from one elevation down to another, the far ones first. Between them the clouds lie flat, and long lanes of light on them.
local function sea(c: any, from: number, to: number)
	for i, row in ROWS do
		local el, r = row[1], row[2]
		if el > from or el <= to then
			continue
		end
		local seed = i * 17.3
		local function crest(az: number): number
			return el
				+ 0.36 * r * sin(rad(az * (4 + i % 3) + i * 77))
				+ 0.14 * r * sin(rad(az * (9 + i % 4) + i * 31))
		end
		c:Ridge({
			top = function(az)
				return crest(az) - r * 0.2
			end,
			low = -90,
			colour = rgb(0xD5677E)
				:Lerp(rgb(0xBC5278), smooth(-6, -40, el))
				:Lerp(hazeAt(200), smooth(-5, 0, el) * 0.5),
			below = rgb(0xFFB08E):Lerp(rgb(0xE88A8C), smooth(-10, -44, el)),
			fade = r * 2.6,
		})
		local reach = 22 + max(-el, 0) * 0.9
		c:Glow(SUN, el - r * 1.6, reach, r * 2.1, rgb(0xFFC468), 0.9)
		c:Glow(SUN, el - r * 1.6, reach * 0.6, r * 1.6, rgb(0xFFE79A), 0.8)
		for k = 1, 26 do
			local az = k * 137.508 + i * 40
			local e = crest(az) - r * (1 + 1.1 * luck(seed, k + 70))
			local long = r * (1.3 + 2.2 * luck(seed, k + 90))
			local of = seaTones(az, e)
			c:Oval(az, e, long, r * 0.07, of[2]:Lerp(of[1], 0.4), 0.75)
			c:Oval(az + long * 0.5, e - r * 0.2, long * 0.55, r * 0.05, of[2], 0.75)
		end
		local step = r * 2.7 / max(cos(rad(el)), 0.06)
		local count = max(3, floor(360 / step + 0.5))
		for pass = 0, 1 do
			for k = pass, count - 1, 2 do
				local much = luck(seed, k + 50)
				if much < 0.1 and el < -3 then
					continue -- a gap: here it stays flat
				end
				local az = (k + 0.5 * (i % 2) + (luck(seed, k) - 0.5) * 0.5) * 360 / count
				local e = crest(az) - pass * r * 0.24
				wave(c, az, e, r * (0.72 + 0.52 * much), seed + k, seaTones(az, e))
			end
		end
	end
end

-- Gold on the crests, on the way to the sun.
local function glints(c: any)
	for k = 1, 60 do
		local el = -1.2 - 30 * luck(k, 3) ^ 1.5
		local wide = 4 + -el * 0.42
		local az = SUN + (luck(k, 4) + luck(k, 5) - 1) * wide * 1.5
		local long = 0.8 + -el * 0.1 * (0.5 + luck(k, 6))
		c:Oval(az, el, long, 0.13 + -el * 0.008, rgb(0xFFFBDC), 0.85)
	end
end

-- ─── A pen for one thing ────────────────────────────────────────────────────────────

-- Everything it draws stands on (az, el); x and y are degrees times size. far: 0 near to 1 lost in the haze. What stands in
-- p.part(fn) is drawn twice: first all of it a little larger and dark, which is its edge, then in colours. p.at(...) moves, turns,
-- shrinks and mirrors whatever fn draws. p.Sun: the side of the light, as the thing itself sees it.
local function pen(c: any, az: number, el: number, size: number, far: number, edge: number?): any
	local dark = false
	local thick = edge or 0.17
	local lit = sunward(az)
	local ox, oy, k, co, si, flip = 0, 0, size, 1, 0, 1
	local turned = 0
	local p: any = { c = c, Far = far, Sun = lit, Scale = size }
	local haze = hazeAt(az)
	local function tone(colour: Color3): Color3
		if far <= 0.4 then
			return colour:Lerp(haze, far * 0.9)
		end
		-- So far away that only light and dark are left, in rose and gold.
		local light = 0.3 * colour.R + 0.59 * colour.G + 0.11 * colour.B
		local pale = rgb(0xE67F82):Lerp(rgb(0xFFF0CC), smooth(0.2, 0.92, light))
		return pale:Lerp(haze, (far - 0.4) * 0.9)
	end
	local ink = if far > 0.4 then rgb(0xEE9A84):Lerp(haze, (far - 0.4) * 0.9) else INK:Lerp(haze, far * 0.9)
	local function put(x: number, y: number): (number, number)
		x *= flip
		return c:At(az, el, ox + k * (x * co - y * si), oy + k * (x * si + y * co))
	end
	p.place = put
	-- Long straight edges are bows on this picture: they are walked in steps.
	local function walk(points: { number }, closed: boolean): { number }
		local list, n = {}, #points
		for i = 1, if closed then n else n - 3, 2 do
			local j = if i + 2 > n then 1 else i + 2
			local x0, y0, x1, y1 = points[i], points[i + 1], points[j], points[j + 1]
			local steps = clamp(ceil((abs(x1 - x0) + abs(y1 - y0)) * k / 4), 1, 12)
			for s = 0, steps - 1 do
				local a, e = put(x0 + (x1 - x0) * s / steps, y0 + (y1 - y0) * s / steps)
				table.insert(list, a)
				table.insert(list, e)
			end
		end
		if not closed then
			local a, e = put(points[n - 1], points[n])
			table.insert(list, a)
			table.insert(list, e)
		end
		return list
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
		local a, e = put(x, y)
		local t = turned + (turn or 0) * flip
		c:Oval(a, e, rx, ry, colour, alpha, nil, if t == 0 or rx == ry then nil else t)
	end
	function p.at(x: number, y: number, scale: number, turn: number, mirror: boolean, fn: () -> ())
		local a, b, d, f, g, h, t, s = ox, oy, k, co, si, flip, turned, p.Sun
		local mx = x * flip
		ox, oy = ox + k * (mx * co - y * si), oy + k * (mx * si + y * co)
		k *= scale
		turned += turn * flip
		co, si = cos(rad(turned)), sin(rad(turned))
		if mirror then
			flip = -flip
		end
		p.Scale = k
		p.Sun = lit * flip * (if co < 0 then -1 else 1)
		fn()
		ox, oy, k, co, si, flip, turned, p.Sun = a, b, d, f, g, h, t, s
		p.Scale = k
	end
	function p.part(fn: () -> ())
		dark = true
		fn()
		dark = false
		fn()
	end
	function p.oval(x: number, y: number, rx: number, ry: number, colour: Color3, turn: number?)
		if dark then
			oval(x, y, rx * k + thick, ry * k + thick, ink, 1, turn)
		else
			oval(x, y, rx * k, ry * k, tone(colour), 1, turn)
		end
	end
	function p.poly(points: { number }, colour: Color3)
		local list = walk(points, true)
		if dark then
			table.insert(list, list[1])
			table.insert(list, list[2])
			c:Line(list, thick * 2, ink)
		else
			c:Fill(list, tone(colour))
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
		turn: number?
	)
		if not dark then
			oval(x, y, rx * k, ry * k, tone(colour), alpha, turn)
		end
	end
	function p.flat(points: { number }, colour: Color3, alpha: number?)
		if not dark then
			c:Fill(walk(points, true), tone(colour), alpha)
		end
	end
	function p.line(points: { number }, width: number, colour: Color3, alpha: number?)
		if not dark and (far <= 0.4 or width > 0.3) then
			c:Line(walk(points, false), width * k, tone(colour), alpha)
		end
	end
	-- A line with an edge of its own.
	function p.rod(points: { number }, width: number, colour: Color3)
		c:Line(
			walk(points, false),
			width * k + (if dark then thick * 2 else 0),
			if dark then ink else tone(colour)
		)
	end
	function p.glow(x: number, y: number, r: number, colour: Color3, alpha: number)
		if not dark then
			local a, e = put(x, y)
			c:Glow(a, e, r * k, r * k, colour, alpha)
		end
	end
	function p.lump(x: number, y: number, rx: number, ry: number, of: Tones, turn: number?)
		p.oval(x, y, rx, ry, of[3], turn)
		p.dot(x + p.Sun * rx * 0.07, y + ry * 0.08, rx * 0.91, ry * 0.9, of[2], 1, turn)
		p.dot(x + p.Sun * rx * 0.26, y + ry * 0.34, rx * 0.54, ry * 0.46, of[1], 1, turn)
	end
	-- An upright thing: its light on the side of the sun.
	function p.post(x: number, y0: number, y1: number, w0: number, w1: number, of: Tones)
		local function part(a: number, b: number): { number }
			return { x + a * w0, y0, x + b * w0, y0, x + b * w1, y1, x + a * w1, y1 }
		end
		p.poly(part(-0.5, 0.5), of[2])
		local s = p.Sun
		p.flat(part(-0.5 * s, -0.16 * s), of[3])
		p.flat(part(0.26 * s, 0.44 * s), of[1])
	end
	function p.box(x0: number, y0: number, x1: number, y1: number, r: number, of: Tones)
		p.poly(rounded(x0, y0, x1, y1, r), of[3])
		local w, h = x1 - x0, y1 - y0
		local a, b = if p.Sun < 0 then 0 else 0.13, if p.Sun < 0 then 0.13 else 0
		p.flat(rounded(x0 + w * a, y0 + h * 0.08, x1 - w * b, y1, r), of[2])
		local s = min(w, h) * 0.12
		p.flat(rounded(x0 + s + w * a, y1 - s - h * 0.18, x1 - s - w * b, y1 - s, min(r, h * 0.09)), of[1])
	end
	return p
end

-- Foam of cloud where something stands in the sea.
local function foam(p: any, x0: number, x1: number, y: number, r: number, seed: number)
	local list = {}
	local x, i = x0, 0
	while x < x1 do
		i += 1
		local s = r * (0.65 + 0.7 * luck(seed, i))
		table.insert(list, { x, y + (luck(seed, i + 30) - 0.5) * r * 0.4, s })
		x += s * 1.25
	end
	for pass, q in { { 1.12, 0, -0.06 }, { 1, 0.03, 0.02 }, { 0.86, 0.06, 0.12 }, { 0.52, 0.24, 0.34 } } do
		local colour = ({ rgb(0xB45A80), CLOUD[3], CLOUD[2], CLOUD[1] })[pass]
		for _, s in list do
			p.dot(
				s[1] + p.Sun * q[2] * s[3],
				s[2] + q[3] * s[3],
				s[3] * q[1] * 1.2,
				s[3] * q[1] * 0.85,
				colour
			)
		end
	end
end

-- ─── Capybaras, palms, small things ─────────────────────────────────────────────────

local function orange(p: any, x: number, y: number, r: number)
	p.part(function()
		p.lump(x, y, r, r * 0.94, ORANGE)
	end)
	p.part(function()
		p.oval(x + r * 0.42, y + r * 1.02, r * 0.42, r * 0.2, LEAF[2], 24)
	end)
end

-- Head and shoulders, or with `whole` all of him sitting. He looks to the right.
local function capy(
	p: any,
	x: number,
	y: number,
	s: number,
	mirror: boolean?,
	whole: boolean?,
	bare: boolean?
)
	p.at(x, y, s, 0, mirror or false, function()
		p.part(function()
			if whole then
				p.lump(-0.5, 0.5, 1.25, 1.2, FUR)
				p.oval(-1, -0.45, 0.6, 0.26, FUR[3])
				p.oval(0.35, -0.45, 0.5, 0.26, FUR[3])
			else
				p.lump(-0.25, 0.1, 0.85, 1, FUR)
			end
			p.oval(-0.5, 2.25, 0.27, 0.3, FUR[3])
			p.oval(0, 1.55, 0.92, 0.76, FUR[2])
			p.poly(rounded(0, 0.86, 1.42, 1.98, 0.42), FUR[2])
		end)
		p.dot(0, 1.9, 0.6, 0.3, FUR[1])
		p.flat(rounded(0.2, 0.9, 1.36, 1.16, 0.12), FUR[3], 0.8)
		p.dot(1.2, 1.66, 0.24, 0.24, INK)
		p.line({ 0.28, 1.66, 0.5, 1.56, 0.74, 1.62 }, 0.17, INK)
		if not bare then
			orange(p, 0, 2.62, 0.46)
		end
	end)
end

-- His head from the side, for flags: brown, blunt, asleep, an orange on it.
local function portrait(p: any, x: number, y: number, s: number, way: number)
	p.dot(x - way * 0.62 * s, y + 0.8 * s, 0.28 * s, 0.32 * s, FUR[3])
	p.flat(rounded(x - 1.05 * s, y - 0.8 * s, x + 0.75 * s, y + 0.82 * s, 0.4 * s), FUR[2])
	p.flat(
		rounded(min(x, x + way * 1.6 * s), y - 0.62 * s, max(x, x + way * 1.6 * s), y + 0.56 * s, 0.24 * s),
		FUR[2]
	)
	p.dot(x + way * 1.42 * s, y + 0.34 * s, 0.2 * s, 0.17 * s, INK)
	p.line({ x + way * 0.1 * s, y + 0.34 * s, x + way * 0.56 * s, y + 0.3 * s }, 0.2 * s, INK)
	p.line({ x + way * 0.9 * s, y - 0.22 * s, x + way * 1.5 * s, y - 0.18 * s }, 0.14 * s, FUR[3])
	p.dot(x - way * 0.02 * s, y + 1.2 * s, 0.46 * s, 0.44 * s, ORANGE[2])
end

local function palm(p: any, x: number, y: number, high: number, lean: number, seed: number)
	local list = {}
	for k = 0, 9 do
		local t = k / 9
		table.insert(list, x + lean * t ^ 1.7)
		table.insert(list, y + high * t)
	end
	local w = high * 0.075
	p.part(function()
		p.rod(list, w, PALE[2])
	end)
	for k = 1, 8 do
		local cx, cy = list[k * 2 + 1], list[k * 2 + 2]
		p.line({ cx - w * 0.42, cy - w * 0.1, cx + w * 0.42, cy + w * 0.1 }, w * 0.2, PALE[3], 0.8)
	end
	local tx, ty = x + lean, y + high
	local r = high * 0.56
	-- { which way, how far, how high it goes, how low it hangs }
	local leaves = {
		{ -0.62, 0.5, -0.25, 3 },
		{ 0.62, 0.5, -0.25, 3 },
		{ -1.06, 0.34, -0.42, 3 },
		{ 1.06, 0.34, -0.42, 3 },
		{ -1, 0.62, 0.02, 2 },
		{ 1, 0.62, 0.02, 2 },
		{ -0.45, 0.72, 0.4, 1 },
		{ 0.5, 0.74, 0.36, 1 },
	}
	for i, q in leaves do
		local out = r * q[1] * (0.9 + 0.2 * luck(seed, i))
		local function at(t: number): (number, number)
			return tx + out * t, ty + r * (q[2] * sin(pi * t * 0.72) * 0.75 + (q[3] - q[2] * 0.58) * t * t)
		end
		local over, under = {}, {}
		for k = 0, 12 do
			local t = k / 12
			local ax, ay = at(t)
			local wide = r * 0.13 * sin(pi * min(t * 0.92 + 0.08, 1)) ^ 0.7
			table.insert(over, ax)
			table.insert(over, ay + wide * 0.5)
			table.insert(under, 1, ay - wide * (if k % 2 == 0 then 0.55 else 1.5))
			table.insert(under, 1, ax)
		end
		p.part(function()
			p.poly(table.move(under, 1, #under, #over + 1, table.clone(over)), LEAF[q[4]])
		end)
		local spine = {}
		for k = 0, 7 do
			local ax, ay = at(k / 8)
			table.insert(spine, ax)
			table.insert(spine, ay)
		end
		p.line(spine, r * 0.035, LEAF[max(q[4] - 1, 1)])
	end
	p.part(function()
		p.lump(tx - w * 0.7, ty - w * 0.6, w * 0.62, w * 0.62, PALE)
		p.lump(tx + w * 0.7, ty - w * 0.7, w * 0.62, w * 0.62, PALE)
	end)
end

local function lantern(p: any, x: number, y: number, s: number)
	p.glow(x, y, s * 4.4, rgb(0xFFE08A), 0.6)
	p.part(function()
		p.poly(rounded(x - 0.5 * s, y - 0.7 * s, x + 0.5 * s, y + 0.6 * s, 0.2 * s), GLOW)
		p.poly({ x - 0.7 * s, y + 0.6 * s, x + 0.7 * s, y + 0.6 * s, x, y + 1.2 * s }, RED[2])
	end)
	p.dot(x, y - 0.05 * s, 0.26 * s, 0.4 * s, rgb(0xFFF9D8))
end

-- A window with somebody at home behind it.
local function window(p: any, x: number, y: number, w: number, round: boolean?)
	p.dot(x, y + (if round then 0 else w * 0.5), w * 0.92, w * 0.92, PALE[1])
	if not round then
		p.flat({
			x - w * 0.92,
			y - w * 0.95,
			x + w * 0.92,
			y - w * 0.95,
			x + w * 0.92,
			y + w * 0.5,
			x - w * 0.92,
			y + w * 0.5,
		}, PALE[1])
		p.flat({
			x - w * 0.6,
			y - w * 0.62,
			x + w * 0.6,
			y - w * 0.62,
			x + w * 0.6,
			y + w * 0.5,
			x - w * 0.6,
			y + w * 0.5,
		}, rgb(0xF08A34))
		p.dot(x, y + w * 0.5, w * 0.6, w * 0.6, rgb(0xF08A34))
		p.flat({
			x - w * 0.48,
			y - w * 0.5,
			x + w * 0.48,
			y - w * 0.5,
			x + w * 0.48,
			y + w * 0.4,
			x - w * 0.48,
			y + w * 0.4,
		}, GLOW)
		p.dot(x, y + w * 0.4, w * 0.48, w * 0.48, GLOW)
	else
		p.dot(x, y, w * 0.62, w * 0.62, rgb(0xF08A34))
		p.dot(x, y - w * 0.06, w * 0.5, w * 0.48, GLOW)
	end
	p.line(
		{ x, y - w * 0.5, x, y + w * (if round then 0.5 else 0.9) },
		max(w * 0.12, 0.09 / p.Scale),
		PALE[3]
	)
	p.line({ x - w * 0.5, y + w * 0.08, x + w * 0.5, y + w * 0.08 }, max(w * 0.12, 0.09 / p.Scale), PALE[3])
end

-- A flag that waves away from the mast at (x, y), its top there.
local function flag(
	p: any,
	x: number,
	y: number,
	long: number,
	high: number,
	of: Tones,
	way: number,
	mark: boolean?
)
	local function strip(t0: number, t1: number, u0: number, u1: number): { number }
		local points = {}
		for pass = 0, 1 do
			for i = 0, 8 do
				local t = t0 + (t1 - t0) * (if pass == 0 then i else 8 - i) / 8
				local u = if pass == 0 then u0 else u1
				table.insert(points, x + way * long * t)
				table.insert(points, y - high * u * (1 - 0.12 * t) + high * 0.16 * sin(t * 6.4) * t ^ 0.6)
			end
		end
		return points
	end
	p.part(function()
		p.poly(strip(0, 1, 0, 1), of[2])
	end)
	p.flat(strip(0.36, 0.62, 0, 1), of[1], 0.55)
	p.flat(strip(0.8, 1, 0, 1), of[3], 0.75)
	if mark then
		portrait(p, x + way * long * 0.43, y - high * 0.6, high * 0.34, way)
	end
end

-- Long and narrow, two tongues at its end.
local function pennant(p: any, x: number, y: number, long: number, of: Tones, way: number)
	local over, under = {}, {}
	for i = 0, 10 do
		local t = i / 10
		local w = long * 0.1 * (1 - 0.72 * t)
		local cy = y + long * 0.09 * sin(t * 7) * t
		table.insert(over, x + way * long * t)
		table.insert(over, cy + w)
		table.insert(under, 1, cy - w)
		table.insert(under, 1, x + way * long * t)
	end
	p.part(function()
		p.poly(table.move(under, 1, #under, #over + 1, over), of[2])
	end)
end

-- ─── Ships ──────────────────────────────────────────────────────────────────────────

-- A ship sails to the right; y = 0 is its waterline. It is 23 long, its keel lies at -3.8.
local HULL = soften({
	-11.5,
	8.3,
	-8.4,
	7.7,
	-6.1,
	7.4,
	-5.9,
	5.7,
	-3,
	5.1,
	-2.7,
	3.9,
	0,
	3.6,
	3.7,
	3.8,
	4,
	5.1,
	7,
	5.6,
	10,
	6.4,
	12,
	7.2,
	11.6,
	5.4,
	10.3,
	3,
	8.7,
	0.2,
	6.8,
	-2.2,
	4,
	-3.6,
	-4.6,
	-3.8,
	-7.4,
	-3,
	-8.8,
	-0.6,
	-9.6,
	2.4,
	-10.6,
	5.4,
}, 2, 0.16)
local SHEER = curve({ -11.6, 6.7, -6, 4.4, 0, 3, 6, 3.7, 12, 6.2 })
local STERN = curve({ -3.8, -6.6, -0.6, -8.8, 2.4, -9.6, 5.4, -10.6, 8.3, -11.4 })
local BOW = curve({ -3.6, 4.2, -2.2, 6.8, 0.2, 8.7, 3, 10.3, 5.4, 11.5, 7.2, 12 })

-- A line along the hull, d below its sheer.
local function strake(d: number, from: number?, to: number?): { number }
	local list = {}
	for x = -11.5, 12, 0.5 do
		local y = SHEER(x) - d * (1 - 0.012 * x * x * (if d > 2 then 0.35 else 0))
		if x > STERN(y) + 0.15 and x < BOW(y) - 0.15 and x >= (from or -99) and x <= (to or 99) then
			table.insert(list, x)
			table.insert(list, y)
		end
	end
	return list
end

local STRAKES = {}
for i, d in { 0, 0.9, 1.8, 2.7, 3.6, 4.5, 5.4 } do
	STRAKES[i] = strake(d)
end
-- What lies above the sheer: the castles, painted.
local CASTLE = strake(0)
do
	local list = table.clone(CASTLE)
	for _, v in
		{
			11.4,
			6.6,
			7,
			5.5,
			4.2,
			5,
			3.8,
			3.8,
			0,
			3.6,
			-2.7,
			3.8,
			-3,
			5,
			-6,
			5.6,
			-6.2,
			7.3,
			-8.4,
			7.6,
			-11.2,
			8.1,
		}
	do
		table.insert(list, v)
	end
	CASTLE = list
end
local BILGE = strake(2.7)
do
	for _, v in { 8.4, -0.2, 6.6, -2.2, 4, -3.5, -4.6, -3.7, -7.3, -2.9, -8.6, -0.6 } do
		table.insert(BILGE, v)
	end
end

type Hull = { wood: Tones, paint: Tones, trim: Tones, ports: boolean?, lights: boolean? }

local function hull(p: any, of: Hull)
	local fine = max(0.1, 0.09 / p.Scale)
	p.part(function()
		p.poly(HULL, of.wood[2])
	end)
	p.flat(BILGE, of.wood[3], 0.85)
	p.flat(CASTLE, of.paint[2])
	for i, points in STRAKES do
		if i > 1 then
			p.line(points, fine, if i > 4 then INK else of.wood[3], if i > 4 then 0.4 else 0.85)
		end
	end
	p.line(strake(1.35), 0.4, of.wood[1], 0.9)
	-- What the sun finds first: the stern or the bow.
	if p.Sun < 0 then
		p.flat(
			{ -11.2, 7.9, -9.9, 7.8, -8.9, 3.4, -8, 0, -8.6, -0.6, -9.4, 2.4, -10.4, 5.4 },
			of.wood[1],
			0.8
		)
	else
		p.flat({ 11.7, 7, 10.2, 4.6, 8.4, 1.6, 6.8, -0.8, 8.6, 0.4, 10.2, 3, 11.4, 5.4 }, of.wood[1], 0.8)
	end
	p.part(function()
		p.rod(STRAKES[1], 0.42, of.trim[2])
	end)
	p.line(STRAKES[1], 0.15, of.trim[1])
	-- Rails.
	for _, r in
		{
			{ -11.3, 8.5, -6.1, 7.5 },
			{ -5.7, 5.9, -2.8, 5.3 },
			{ 4, 5.3, 11.6, 7.2 },
		}
	do
		for k = 0, 4 do
			local t = k / 4
			local x, y = r[1] + (r[3] - r[1]) * t, r[2] + (r[4] - r[2]) * t - 0.2
			p.line({ x, y, x, y + 1 }, 0.24, of.trim[3])
		end
		p.part(function()
			p.rod({ r[1], r[2] + 0.8, r[3], r[4] + 0.8 }, 0.34, of.trim[2])
		end)
	end
	if of.ports then -- they fire pillows
		for k = 0, 4 do
			local x = -5.4 + k * 2.8
			local y = SHEER(x) - 1.35
			p.part(function()
				p.poly(rounded(x - 0.62, y - 0.6, x + 0.62, y + 0.6, 0.1), NIGHT)
			end)
			p.part(function()
				p.poly(
					{ x - 0.7, y + 0.66, x + 0.7, y + 0.66, x + 0.62, y + 1.2, x - 0.62, y + 1.2 },
					of.paint[2]
				)
			end)
			p.dot(x, y - 0.12, 0.46, 0.34, CANVAS[1])
		end
	end
	if of.lights then
		for k = 0, 2 do
			local x = -9.8 + k * 1.5
			window(p, x, SHEER(x) + 0.75 + 0.2 * (2 - k), 0.46)
		end
	end
end

type Sail = {
	x: number,
	low: number,
	high: number,
	w0: number, -- width at the yard
	w1: number, -- and at the foot
	belly: number,
	of: Tones?, -- the stripes
	stripes: number?,
	patch: boolean?,
}

-- A square sail full of wind.
local function sail(p: any, s: Sail)
	local x, high, tall = s.x, s.high, s.high - s.low
	local function at(u: number, t: number): (number, number)
		local half = (s.w0 + (s.w1 - s.w0) * t ^ 0.8) / 2
		local blown = s.belly * sin(pi * (0.04 + 0.8 * t))
		local left, right = x - half + blown * 0.5, x + half + blown
		return left + (right - left) * u,
			high - tall * t + (0.13 * tall + 0.25) * t * t * 4 * u * (1 - u) - 0.1 * tall * t * (u - 0.5)
	end
	local function strip(u0: number, u1: number, t0: number, t1: number): { number }
		local points = {}
		for i = 0, 4 do
			local a, b = at(u0 + (u1 - u0) * i / 4, t0)
			table.insert(points, a)
			table.insert(points, b)
		end
		for i = 1, 9 do
			local a, b = at(u1, t0 + (t1 - t0) * i / 9)
			table.insert(points, a)
			table.insert(points, b)
		end
		for i = 1, 8 do
			local a, b = at(u1 + (u0 - u1) * i / 8, t1)
			table.insert(points, a)
			table.insert(points, b)
		end
		for i = 8, 1, -1 do
			local a, b = at(u0, t0 + (t1 - t0) * i / 9)
			table.insert(points, a)
			table.insert(points, b)
		end
		return points
	end
	p.part(function()
		p.poly(strip(0, 1, 0, 1), CANVAS[2])
	end)
	local n = s.stripes or 7
	if s.of then
		for i = 1, n - 2, 2 do
			p.flat(strip(i / n, (i + 1) / n, 0, 1), s.of[2])
		end
	end
	-- Shade where the wind leaves it, light where the sun shines on its belly.
	local lee = if p.Sun < 0 then { 0.72, 1 } else { 0, 0.26 }
	p.flat(strip(lee[1], lee[2], 0, 1), rgb(0xB24A6C), 0.26)
	p.flat(strip(0, 1, 0.84, 1), rgb(0xB24A6C), 0.2)
	p.flat(strip(0, 1, 0, 0.1), rgb(0xB24A6C), 0.24)
	local sunny = if p.Sun < 0 then { 0.06, 0.3 } else { 0.68, 0.94 }
	p.flat(strip(sunny[1], sunny[2], 0.2, 0.74), rgb(0xFFF6C8), 0.34)
	if s.patch then
		for i, q in { { 0.3, 0.5, GOLD }, { 0.68, 0.36, LEAF }, { 0.62, 0.76, RED } } do
			local a, b = at(q[1] :: number, q[2] :: number)
			local w = tall * (0.1 + 0.03 * (i % 2))
			local tones = q[3] :: any
			p.part(function()
				p.poly(
					{ a - w, b - w * 0.8, a + w * 0.9, b - w, a + w, b + w * 0.8, a - w * 0.8, b + w },
					tones[2]
				)
			end)
			for k = -1, 1 do
				p.line({ a + k * w * 0.55, b + w * 0.7, a + k * w * 0.55, b + w * 1.25 }, w * 0.16, INK)
				p.line({ a + k * w * 0.55, b - w * 0.7, a + k * w * 0.55, b - w * 1.2 }, w * 0.16, INK)
			end
		end
	end
	-- The yard it hangs from.
	p.part(function()
		p.rod({ x - s.w0 / 2 - 0.7, high + 0.12, x + s.w0 / 2 + 0.7, high + 0.12 }, 0.36, WOOD[2])
	end)
	p.line({ x - s.w0 / 2 - 0.5, high + 0.2, x + s.w0 / 2 + 0.5, high + 0.2 }, 0.13, WOOD[1])
end

-- A sail with three corners between two ropes, blown out towards the bow.
local function jib(p: any, x0: number, y0: number, x1: number, y1: number, x2: number, y2: number, of: Tones?)
	local points = {}
	local function side(ax: number, ay: number, bx: number, by: number, bend: number)
		local dx, dy = bx - ax, by - ay
		for i = 0, 7 do
			local t = i / 8
			local w = bend * sin(pi * t)
			table.insert(points, ax + dx * t - dy * w)
			table.insert(points, ay + dy * t + dx * w)
		end
	end
	side(x0, y0, x1, y1, 0.02)
	side(x1, y1, x2, y2, -0.16)
	side(x2, y2, x0, y0, 0.12)
	p.part(function()
		p.poly(points, CANVAS[2])
	end)
	if of then
		for _, q in { { 0.2, 0.36 }, { 0.54, 0.7 } } do
			local function on(t: number): (number, number, number, number)
				return x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, x0 + (x2 - x0) * t, y0 + (y2 - y0) * t
			end
			local a, b, d, e = on(q[1])
			local f, g, h, i = on(q[2])
			p.flat({ a, b, f, g, h, i, d, e }, of[2])
		end
	end
	p.flat(
		{ x0, y0, x0 * 0.5 + x1 * 0.5, y0 * 0.5 + y1 * 0.5, x2 * 0.6 + x1 * 0.4, y2 * 0.6 + y1 * 0.4 },
		rgb(0xFFFBEA),
		0.4
	)
end

local function mast(p: any, x: number, y0: number, y1: number, w: number)
	p.part(function()
		p.post(x, y0, y1, w, w * 0.55, WOOD)
	end)
end

-- The ropes that hold a mast, with steps between them.
local function shrouds(p: any, x: number, y0: number, y1: number, half: number)
	local w = max(0.09, 0.08 / p.Scale)
	for _, k in { -1, -0.45, 0.45, 1 } do
		p.line({ x + k * half, y0, x, y1 }, w, INK, 0.75)
	end
	for t = 0.14, 0.8, 0.13 do
		local r = half * (1 - t)
		p.line({ x - r, y0 + (y1 - y0) * t, x + r, y0 + (y1 - y0) * t }, w, INK, 0.55)
	end
end

local function nest(p: any, x: number, y: number)
	p.part(function()
		p.poly({ x - 1, y, x + 1, y, x + 1.35, y + 1.3, x - 1.35, y + 1.3 }, WOOD[2])
	end)
	p.line({ x - 1.2, y + 1.1, x + 1.2, y + 1.1 }, 0.3, WOOD[1])
	p.line({ x - 0.5, y + 0.1, x - 0.6, y + 1.1 }, 0.12, WOOD[3])
	p.line({ x + 0.5, y + 0.1, x + 0.6, y + 1.1 }, 0.12, WOOD[3])
end

type Galleon = {
	hull: Hull,
	stripes: Tones?,
	patch: boolean?,
	crew: boolean?,
	plain: boolean?,
	fisher: boolean?,
}

local function galleon(p: any, o: Galleon)
	local rope = max(0.1, 0.08 / p.Scale)
	local bare = p.Far > 0.4
	-- Behind everything: the ropes from mast to mast.
	p.line({ 17.6, 10.6, 6.4, 23.4, 0, 27.4, -6.8, 19.6, -11.2, 8.4 }, rope, INK, 0.7)
	p.line({ 14.6, 9, 6.4, 17.4 }, rope, INK, 0.7)
	p.part(function() -- the bowsprit
		p.rod({ 9.6, 6.4, 17.8, 10.8 }, 0.5, WOOD[2])
	end)
	mast(p, -6.8, 6, 20.4, 0.7)
	mast(p, 0, 3, 28.6, 0.9)
	mast(p, 6.4, 4, 24.6, 0.8)
	if not bare then
		shrouds(p, -6.8, 7.4, 14, 1.8)
		shrouds(p, 0, 3.9, 14, 2.6)
		shrouds(p, 6.4, 5.4, 13, 2)
	end
	local red = o.stripes
	-- The mizzen: a small square one over a slanted one.
	sail(p, { x = -6.8, low = 14.6, high = 18.4, w0 = 3.8, w1 = 5, belly = 0.8, of = red, stripes = 5 })
	p.part(function()
		p.rod({ -11.6, 9.4, -4.2, 15 }, 0.34, WOOD[2])
	end)
	jib(p, -4.4, 14.6, -11.4, 9.4, -4, 8.2, nil)
	nest(p, 0, 21.6)
	if o.crew and not bare then
		capy(p, 0.1, 22.6, 0.9, false)
	end
	sail(p, { x = 0, low = 21.2, high = 25.6, w0 = 4.2, w1 = 5.4, belly = 0.9, of = red, stripes = 5 })
	sail(p, { x = 0, low = 14.6, high = 21, w0 = 6, w1 = 8, belly = 1.4, of = red })
	sail(p, { x = 0, low = 6.2, high = 14.2, w0 = 8, w1 = 9.4, belly = 1.9, of = red, patch = o.patch })
	jib(p, 6.8, 21.6, 17, 10.6, 10.2, 11.2, nil)
	jib(p, 6.8, 17, 13.6, 8.8, 8.4, 9, red)
	sail(p, { x = 6.6, low = 18, high = 22.4, w0 = 3.6, w1 = 4.8, belly = 0.8, of = red, stripes = 5 })
	sail(p, { x = 6.6, low = 12.6, high = 17.8, w0 = 5, w1 = 6.6, belly = 1.2, of = red, patch = o.patch })
	sail(p, { x = 6.6, low = 7, high = 12.2, w0 = 6.4, w1 = 7.4, belly = 1.5, of = red })
	if o.crew and not bare then
		capy(p, -1.2, 3.9, 1.2, false)
		capy(p, 2.4, 3.9, 1.2, true)
		capy(p, 9.8, 6.6, 1.05, false)
		-- At the wheel.
		capy(p, -5, 5.9, 1.15, false)
	end
	hull(p, o.hull)
	if not bare then
		lantern(p, -11.4, 10.6, 0.72)
		p.part(function() -- at the bow somebody carved himself
			p.lump(12.1, 6.7, 0.8, 0.62, GOLD)
			p.oval(11.7, 7.3, 0.22, 0.24, GOLD[3])
			p.oval(12.8, 6.6, 0.42, 0.38, GOLD[2])
		end)
	end
	flag(p, 0, 28.6, 5.6, 3.5, if bare then RED else CANVAS, -1, not bare)
	pennant(p, 6.4, 24.4, 4.6, GOLD, -1)
	pennant(p, -6.8, 20.3, 4, RED, -1)
	if o.fisher then
		-- He fishes over the stern, and has caught a boot.
		p.line({ -9.4, 10.4, -14, 12.2, -17, 12 }, 0.2, WOOD[1])
		p.line({ -17, 12, -17.1, 5.6 }, rope, CANVAS[1])
		p.part(function()
			p.poly(
				soften({ -17.9, 5.6, -16.5, 5.6, -16.5, 3.9, -15.3, 3.5, -15.2, 2.8, -17.9, 2.8 }, 1),
				WOOD[3]
			)
			p.rod({ -17.9, 5.5, -16.5, 5.5 }, 0.36, PALE[2])
		end)
		p.dot(-17, 2.2, 0.2, 0.3, CLOUD[1])
		capy(p, -9.4, 8.2, 1.15, true)
	end
	-- She cuts through the clouds.
	if not bare then
		foam(p, -10, 9, -0.5, 1, 3)
		foam(p, 7, 11.6, 0.4, 1.2, 5)
		foam(p, -22, -9.6, -1.1, 0.72, 8)
	else
		foam(p, -10, 10, -0.6, 1.1, 3)
	end
end

local RUBY: Hull = { wood = WOOD, paint = RED, trim = GOLD, ports = true, lights = true }
local HONEY: Hull = { wood = PALE, paint = WOOD, trim = CANVAS, ports = true, lights = true }

-- The one on the crane: her sails are rolled up, and she has a hole.
local function mended(c: any)
	local p = pen(c, 226, -8.4, 1, 0)
	-- The crane on its rock.
	p.part(function()
		p.poly(soften({ 9, -1, 9.8, 2.6, 12, 4.4, 18, 4.6, 21, 2.6, 22.6, -1 }, 2), ROCK[2])
	end)
	p.flat(soften({ 10.6, 3, 12.4, 4.1, 17.8, 4.3, 18.6, 3, 14, 2.4 }, 2), ROCK[1])
	p.line({ 10.6, 1.4, 13.4, 1, 15.4, 1.5 }, 0.2, ROCK[3])
	p.line({ 17, 1.6, 19.6, 1.2 }, 0.2, ROCK[3])
	mast(p, 13.4, 4, 29.4, 1.3)
	p.part(function()
		p.rod({ 18.4, 4.4, 13.6, 20 }, 0.7, WOOD[2])
		p.rod({ -5, 30.6, 19.4, 27 }, 1, WOOD[2])
		p.rod({ 13.4, 22, 6.4, 28.9 }, 0.6, WOOD[2])
	end)
	p.line({ -4.8, 30.8, 19, 27.3 }, 0.32, WOOD[1])
	p.line({ 13.4, 33.4, -4.4, 30.8 }, 0.14, INK)
	p.line({ 13.4, 33.4, 19, 27.3 }, 0.14, INK)
	mast(p, 13.4, 28.4, 33.6, 0.7)
	-- What keeps the balance: a net full of oranges.
	p.line({ 18.6, 27, 18.6, 23.4 }, 0.16, INK)
	for i, q in { { 17.7, 21 }, { 19.5, 21.2 }, { 18.6, 20.2 }, { 18.7, 22.3 }, { 17.8, 22 }, { 19.4, 22.2 } } do
		p.part(function()
			p.lump(q[1], q[2], 0.95, 0.9, ORANGE)
		end)
		if i == 6 then
			p.line({ 16.9, 21.8, 18.6, 23.5, 20.3, 21.8 }, 0.14, INK)
			p.line({ 17, 20.6, 19.6, 22.8 }, 0.12, INK, 0.7)
			p.line({ 20.2, 20.6, 17.6, 22.8 }, 0.12, INK, 0.7)
		end
	end
	p.at(-2, 9.4, 0.8, -5, true, function()
		p.part(function()
			p.rod({ 9.6, 6.4, 16, 9.8 }, 0.5, WOOD[2])
		end)
		for _, m in { { -5.8, 16 }, { 5.2, 18 } } do
			mast(p, m[1], 4, m[2], 0.8)
			for _, h in { m[2] - 2, m[2] - 7 } do
				p.part(function()
					p.rod({ m[1] - 3, h, m[1] + 3, h }, 0.34, WOOD[2])
					for k = -2, 2 do
						p.lump(m[1] + k * 1.2, h - 0.55, 0.78, 0.55, CANVAS)
					end
				end)
			end
			pennant(p, m[1], m[2] - 0.2, 3.4, GOLD, -1)
		end
		hull(p, { wood = WOOD, paint = CANVAS, trim = RED, ports = false, lights = true })
		-- The hole, and the planks over it.
		p.part(function()
			p.poly({
				1.4,
				-1.8,
				3,
				-2.2,
				4.4,
				-1.4,
				5.8,
				-1.6,
				5.4,
				0.2,
				6,
				1.4,
				4.2,
				1.2,
				3,
				1.8,
				2.4,
				0.6,
				1,
				0.4,
			}, NIGHT)
		end)
		p.part(function()
			p.poly({ 0.4, 0.2, 5, -1.6, 5.4, -0.8, 0.8, 1 }, PALE[1])
		end)
		-- What hangs from her: a wet sock of cloud, drops.
		p.dot(-3, -5, 0.2, 0.5, CLOUD[1])
		p.dot(2.4, -5.6, 0.2, 0.5, CLOUD[1])
		p.dot(-6, -6.6, 0.16, 0.4, CLOUD[1])
	end)
	-- The slings.
	for _, x in { -8.4, 5 } do
		p.line({ -2, 26.4, x, 8.6 + (if x > 0 then 0 else 1.4) }, 0.2, CANVAS[1])
	end
	p.line({ -2, 30.2, -2, 27.2 }, 0.22, INK)
	p.part(function()
		p.lump(-2, 27, 0.7, 0.8, GOLD)
	end)
	-- A plank with a painter on it.
	p.line({ -8.6, 15, -8.8, 2.8 }, 0.12, INK)
	p.line({ -4.4, 14, -4.4, 2.8 }, 0.12, INK)
	p.part(function()
		p.box(-9.4, 2.2, -3.8, 2.9, 0.1, PALE)
	end)
	capy(p, -7.2, 3.5, 1, false, true)
	p.part(function()
		p.rod({ -5.8, 4.2, -4.4, 5.8 }, 0.24, PALE[2])
		p.oval(-4.2, 6.1, 0.4, 0.5, RED[2], 40)
	end)
	foam(p, 7.6, 24, -0.8, 1.2, 12)
	return p
end

-- ─── What stands in the clouds ──────────────────────────────────────────────────────

-- A parrot with a patch on one eye; he holds a lamp.
local function parrot(p: any, x: number, y: number, s: number)
	p.at(x, y, s, 0, false, function()
		lantern(p, 2.7, 1.3, 0.8)
		p.part(function()
			p.poly({ -0.6, 0.4, 0.3, 0.2, -0.5, -2.6, -1.2, -2.7 }, RED[3])
			p.poly({ -0.3, 0.4, 0.5, 0.3, 0.2, -2, -0.4, -2.2 }, LEAF[2])
			p.lump(0, 1.6, 1.15, 1.6, RED)
			p.lump(0.35, 3.4, 1.05, 1, RED)
			p.poly(soften({ 1.1, 4, 2.2, 3.7, 2.4, 2.9, 1.9, 2.4, 1.7, 3, 1, 2.9 }, 2), GOLD[2])
			p.poly({ -0.3, 4.2, 0, 5.3, 0.4, 4.4, 0.9, 5.2, 0.9, 4.2 }, RED[2])
		end)
		p.dot(0.95, 3.4, 0.5, 0.56, CANVAS[1])
		p.line({ -0.6, 4, 1.3, 3.5 }, 0.2, INK)
		p.dot(0.85, 3.55, 0.36, 0.4, INK)
		p.part(function()
			p.poly(soften({ -0.9, 2.5, 0.3, 2.6, 0.5, 1.2, -0.5, 0, -1.4, 0.4 }, 2), LEAF[2])
		end)
		p.line({ -0.8, 1.2, 0.1, 1.7 }, 0.2, LEAF[1])
		p.line({ -0.9, 0.7, 0, 1.1 }, 0.2, GOLD[2])
		p.line({ 0.7, 1.8, 2.7, 2.5 }, 0.3, RED[2])
		p.line({ 0.2, 0.1, 0.2, -0.5 }, 0.24, GOLD[3])
	end)
end

-- Rock: a mass of it, then its light, then cracks.
local function massif(p: any, points: { number }, of: Tones)
	local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
	for i = 1, #points, 2 do
		x0, x1 = min(x0, points[i]), max(x1, points[i])
		y0, y1 = min(y0, points[i + 1]), max(y1, points[i + 1])
	end
	p.part(function()
		p.poly(points, of[3])
	end)
	local cx, w, h = (x0 + x1) / 2, x1 - x0, y1 - y0
	for pass, q in { { 0.9, 0.035, 0.94 }, { 0.62, 0.14, 0.72 } } do
		local list = {}
		for i = 1, #points, 2 do
			table.insert(list, cx + (points[i] - cx) * q[1] + p.Sun * w * q[2])
			table.insert(list, y1 - h * 0.035 * pass - (y1 - points[i + 1]) * q[3])
		end
		p.flat(list, of[3 - pass], if pass == 2 then 0.75 else 1)
	end
end

local function chest(p: any, x: number, y: number, s: number)
	p.at(x, y, s, 0, false, function()
		p.part(function()
			p.poly(soften({ -1.6, 1.4, -1.5, 2.9, 0, 3.4, 1.5, 2.9, 1.6, 1.4 }, 2), RED[2])
		end)
		p.dot(0, 1.7, 1.4, 0.5, GOLD[2])
		p.dot(-0.5, 1.95, 0.4, 0.3, GOLD[1])
		p.dot(0.6, 1.95, 0.4, 0.3, GOLD[1])
		p.part(function()
			p.box(-1.6, 0, 1.6, 1.4, 0.15, WOOD)
		end)
		p.line({ -0.9, 0.1, -0.9, 1.3 }, 0.24, GOLD[2])
		p.line({ 0.9, 0.1, 0.9, 1.3 }, 0.24, GOLD[2])
		p.dot(0, 1, 0.3, 0.34, GOLD[2])
	end)
end

local function treasure(c: any)
	local p = pen(c, 54, -8, 1.06, 0)
	palm(p, -7, 4, 11, -3.4, 4)
	massif(
		p,
		soften({ -8, -1, -7.4, 4, -5, 8.4, -1.6, 11.6, 2.4, 12.2, 5.6, 9.6, 8.6, 7.4, 10, 3, 10.6, -1 }, 2),
		ROCK
	)
	-- The cave: gold up to the ceiling.
	local cave = soften({ -3.4, 0, -3.2, 4.4, -1, 7.4, 2.4, 7.4, 4.8, 4.4, 5, 0 }, 2)
	p.part(function()
		p.poly(cave, NIGHT)
	end)
	p.glow(0.8, 2.8, 5.6, rgb(0xFFC04A), 0.75)
	p.dot(0.8, 1, 3.6, 2.3, GOLD[3])
	p.dot(0.7, 1.1, 3.2, 2, GOLD[2])
	p.dot(-0.8, 1.8, 1.4, 0.9, GOLD[1])
	for k = 0, 22 do
		local u, v = luck(k, 3) * 2 - 1, luck(k, 4)
		p.dot(
			0.8 + u * 3.1 * (1 - v * 0.6),
			0.6 + v * 2.2,
			0.3,
			0.17,
			if k % 3 == 0 then GOLD[3] else GOLD[1]
		)
	end
	chest(p, 2.5, 1.5, 0.78)
	for _, q in { { -1.4, 4.4, 0.9 }, { 1, 5, 0.6 }, { 3.6, 5.1, 0.7 } } do
		p.flat({
			q[1],
			q[2] + q[3],
			q[1] + 0.16,
			q[2] + 0.16,
			q[1] + q[3],
			q[2],
			q[1] + 0.16,
			q[2] - 0.16,
			q[1],
			q[2] - q[3],
			q[1] - 0.16,
			q[2] - 0.16,
			q[1] - q[3],
			q[2],
			q[1] - 0.16,
			q[2] + 0.16,
		}, rgb(0xFFF9D0))
	end
	for _, q in
		{ { -5.2, 5.6, -4, 6.6 }, { 6.4, 5.4, 7.6, 4.8 }, { -1, 9.4, 1.2, 9.9 }, { 7, 2.6, 8.4, 2.2 } }
	do
		p.line(q, 0.2, ROCK[3], 0.8)
	end
	-- Sand in front, and what grows there.
	p.part(function()
		p.poly(
			soften({ -14, -1.4, -10.6, 1.2, -5, 2, -2.6, 0.6, 4.4, 0.6, 7, 1.6, 11, 1.4, 14.4, -1.4 }, 2),
			SAND[2]
		)
	end)
	p.line({ -10, 0.7, -5.4, 1.4 }, 0.5, SAND[1])
	p.line({ 7.2, 1.1, 10.4, 0.9 }, 0.5, SAND[1])
	palm(p, 8.6, 1.2, 9.6, 3.4, 9)
	palm(p, 10.8, 0.8, 6.4, 3.4, 11)
	for k = 0, 3 do
		p.dot(-1.8 + k * 1.6, 0.35, 0.36, 0.2, GOLD[1])
	end
	foam(p, -15.4, 15.4, -1.4, 1.1, 21)
end

local function waterfall(c: any)
	local p = pen(c, 82, 10, 1, 0.08, 0.17)
	-- Water first: it falls behind the lip of the island.
	local function water(share: number, colour: Color3, u0: number, u1: number, alpha: number?)
		local right, left = {}, {}
		for k = 0, 12 do
			local t = k / 12
			local half = (1.5 + 1.2 * t ^ 1.5) * share
			local x = -4.4 - 1.6 * t ^ 0.5
			table.insert(right, x + half * u1)
			table.insert(right, 1.6 - 15 * t)
			table.insert(left, 1, 1.6 - 15 * t)
			table.insert(left, 1, x + half * u0)
		end
		p.poly(table.move(left, 1, #left, #right + 1, right), colour)
		if alpha then
			return
		end
	end
	p.part(function()
		water(1, rgb(0xBDF0E0), -1, 1)
	end)
	for i, q in { { -0.8, -0.5 }, { -0.2, 0.12 }, { 0.4, 0.52 }, { 0.74, 1 } } do
		local colour = if i == 4 then rgb(0x86D6CC) else rgb(0xFFFBEC)
		p.at(0, 0, 1, 0, false, function()
			water(1, colour, q[1], q[2], 1)
		end)
	end
	massif(
		p,
		soften({
			-9,
			0.6,
			-7.6,
			-1.4,
			-5.4,
			-2,
			-4.6,
			-4.4,
			-2.4,
			-5,
			-1.2,
			-8.2,
			0.4,
			-9,
			1.6,
			-6.2,
			3.8,
			-5.4,
			5,
			-2.8,
			7.4,
			-2,
			9.4,
			0.6,
		}, 2),
		ROCK
	)
	for _, q in
		{ { -3.4, -2, -1.4, -2.6 }, { 0.4, -4, 2.2, -3.6 }, { 4, -1.6, 6, -1.4 }, { -0.4, -6, 0.4, -6.4 } }
	do
		p.line(q, 0.2, ROCK[3], 0.8)
	end
	p.part(function()
		p.poly(
			soften({
				-10,
				0.6,
				-8,
				2,
				-3,
				2.7,
				3,
				2.8,
				8,
				2,
				10.2,
				0.6,
				7,
				-0.6,
				4,
				0.1,
				1,
				-0.9,
				-2,
				0,
				-6,
				-0.8,
			}, 2),
			SAND[2]
		)
	end)
	p.line({ -7.6, 1.6, -2, 2.2, 2, 2.3 }, 0.5, SAND[1])
	-- The lip.
	p.dot(-4.4, 1.2, 1.7, 0.7, rgb(0xBDF0E0))
	p.dot(-4.5, 1.4, 1.1, 0.3, rgb(0xFFFBEC))
	palm(p, -1.4, 2.2, 7.6, -2, 31)
	-- Somebody lives here, in half a boat.
	p.part(function()
		p.poly(soften({ 1.4, 2.4, 1.6, 6, 3.6, 8.6, 5.6, 6, 5.8, 2.4 }, 2), RED[2])
	end)
	p.flat(soften({ 4.6, 2.5, 4.6, 6, 3.7, 8.4, 5.5, 6, 5.7, 2.5 }, 1), RED[3])
	p.line({ 1.8, 5.6, 5.4, 5.6 }, 0.3, CANVAS[1])
	window(p, 3.5, 4, 0.72)
	palm(p, 7.4, 1.6, 5, 1.6, 33)
	foam(p, -11, -1, -13.6, 1.3, 41)
	foam(p, -9.4, -2.6, -12.6, 0.9, 43)
end

-- A ship that stands on her end: a tower with a bow for a roof.
local function upended(p: any, x: number, y: number, w: number, high: number, of: Tones, seed: number)
	local function half(t: number): number
		return w / 2 * max(1 - (max(t - 0.36, 0) / 0.64) ^ 1.8, 0) ^ 0.85 * (0.9 + 0.1 * smooth(0, 0.3, t))
	end
	local function strip(a: number, b: number): { number }
		local points = {}
		for pass = 0, 1 do
			for k = 0, 22 do
				local q = if pass == 0 then k / 22 else 1 - k / 22
				local t = 1 - (1 - q) ^ 2.2
				table.insert(points, x + half(t) * (if pass == 0 then b else a))
				table.insert(points, y + high * t)
			end
		end
		return points
	end
	p.part(function()
		p.rod({ x, y + high - 0.4, x, y + high + 2.6 }, 0.3, WOOD[2])
		p.poly(strip(-1, 1), of[2])
	end)
	local s = p.Sun
	p.flat(strip(min(-s, -s * 0.36), max(-s, -s * 0.36)), of[3])
	p.flat(strip(min(s * 0.56, s * 0.86), max(s * 0.56, s * 0.86)), of[1])
	for _, u in { -0.72, -0.4, 0, 0.4, 0.72 } do
		local list = {}
		for k = 0, 14 do
			local t = k / 14 * 0.9
			table.insert(list, x + half(t) * u)
			table.insert(list, y + high * t)
		end
		p.line(list, 0.12, of[3], 0.9)
	end
	for _, t in { 0.34, 0.66 } do
		p.part(function()
			p.rod({ x - half(t) - 0.1, y + high * t, x + half(t) + 0.1, y + high * t }, 0.4, GOLD[2])
		end)
	end
	pennant(p, x, y + high + 2.4, 3.2, if seed % 2 == 0 then RED else GOLD, 1)
end

-- A line full of washing.
local function washing(p: any, x0: number, y0: number, x1: number, y1: number, seed: number)
	local n = floor(abs(x1 - x0) / 1.25)
	local sag = abs(x1 - x0) * 0.09
	local list = {}
	for k = 0, 10 do
		local t = k / 10
		table.insert(list, x0 + (x1 - x0) * t)
		table.insert(list, y0 + (y1 - y0) * t - sag * 4 * t * (1 - t))
	end
	p.line(list, 0.13, INK, 0.85)
	local colours = { CANVAS, RED, GOLD, CANVAS, LEAF, RED }
	for k = 1, n - 1 do
		local t = k / n
		local x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t - sag * 4 * t * (1 - t)
		local of = colours[(k + seed) % 6 + 1]
		local kind = (k * 2 + seed) % 3
		p.part(function()
			if kind == 0 then -- a shirt
				p.poly({
					x - 0.75,
					y,
					x + 0.75,
					y,
					x + 0.7,
					y - 0.6,
					x + 0.42,
					y - 0.5,
					x + 0.44,
					y - 1.4,
					x - 0.4,
					y - 1.4,
					x - 0.42,
					y - 0.5,
					x - 0.72,
					y - 0.6,
				}, of[2])
			elseif kind == 1 then -- trousers
				p.poly({
					x - 0.45,
					y,
					x + 0.45,
					y,
					x + 0.55,
					y - 1.5,
					x + 0.12,
					y - 1.5,
					x,
					y - 0.6,
					x - 0.14,
					y - 1.5,
					x - 0.55,
					y - 1.5,
				}, of[2])
			else
				p.poly({ x - 0.5, y, x + 0.5, y, x + 0.44, y - 1.2, x - 0.5, y - 1.1 }, of[2])
			end
		end)
		if kind == 0 and of == CANVAS then
			p.line({ x - 0.36, y - 0.7, x + 0.36, y - 0.7 }, 0.2, RED[2])
			p.line({ x - 0.36, y - 1.15, x + 0.36, y - 1.15 }, 0.2, RED[2])
		end
	end
end

local function ladder(p: any, x0: number, y0: number, x1: number, y1: number)
	local n = floor((y1 - y0) / 0.7)
	p.part(function()
		p.rod({ x0 - 0.45, y0, x1 - 0.45, y1 }, 0.16, PALE[2])
		p.rod({ x0 + 0.45, y0, x1 + 0.45, y1 }, 0.16, PALE[2])
	end)
	for k = 1, n do
		local t = k / (n + 1)
		local x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
		p.line({ x - 0.45, y, x + 0.45, y }, 0.17, PALE[1])
	end
end

local function harbour(c: any)
	local p = pen(c, 150, -7, 1.04, 0)
	-- Behind: three that stand on their ends.
	upended(p, -14.4, 1, 7.4, 20, PALE, 1)
	upended(p, 13.4, 1, 8, 23, WOOD, 2)
	upended(p, 19.6, 0, 5.4, 13.4, RED, 3)
	for _, q in
		{
			{ -14.4, 9.4, 0.8 },
			{ -14.4, 15.6, 0.7 },
			{ 13.4, 13, 0.85 },
			{ 13.4, 18.4, 0.75 },
			{ 19.6, 6.4, 0.66 },
		}
	do
		window(p, q[1], q[2], q[3])
	end
	-- A house under a ship that lies on her back.
	p.part(function()
		p.box(-7.4, 6, 6.8, 14, 0.2, CANVAS)
	end)
	for k = 0, 4 do
		p.line({ -7 + k * 3.45, 6.4, -7 + k * 3.45, 13.8 }, 0.34, WOOD[2])
	end
	p.line({ -7, 9.4, 6.6, 9.4 }, 0.3, WOOD[2])
	for k = 0, 3 do
		window(p, -5.3 + k * 3.45, 11.2, 0.78)
	end
	p.at(0, 16.4, 0.74, 180, false, function()
		hull(p, { wood = RED, paint = GOLD, trim = CANVAS })
	end)
	-- On top of her a small one, with a mast, and her sail for a roof.
	p.at(-0.6, 20.3, 0.46, 3, false, function()
		mast(p, 0, 3, 21, 1.3)
		p.part(function()
			p.rod({ -6, 13, 6, 14 }, 0.6, WOOD[2])
		end)
		sail(p, { x = 0, low = 5.4, high = 13.6, w0 = 10, w1 = 12.6, belly = 1.4, of = RED })
		flag(p, 0, 21.6, 8.4, 5.4, CANVAS, 1, true)
		hull(p, { wood = PALE, paint = LEAF, trim = GOLD, lights = true })
	end)
	-- In front: two that ran aground long ago.
	p.at(-9.4, 1.4, 0.8, 4, true, function()
		hull(p, { wood = WOOD, paint = GOLD, trim = CANVAS, lights = true })
	end)
	p.at(8.4, 1, 0.84, -3, false, function()
		hull(p, { wood = PALE, paint = RED, trim = GOLD, lights = true })
	end)
	for _, q in { { -13, 2.4 }, { -9.6, 1.9 }, { -6.2, 1.9 }, { 4.6, 1.6 }, { 8.2, 1.5 }, { 11.8, 1.8 } } do
		window(p, q[1], q[2], 0.7, true)
	end
	p.part(function() -- a door
		p.poly(soften({ 0.2, -0.4, 0.2, 2.6, 1.2, 3.6, 2.2, 2.6, 2.2, -0.4 }, 1), RED[3])
	end)
	ladder(p, -1.4, 0.4, -2.6, 6.2)
	ladder(p, 7.4, 5, 5, 9)
	washing(p, -13, 13.2, -5.4, 16.6, 1)
	washing(p, 3.4, 23, 11.4, 21.4, 2)
	washing(p, 14.6, 9.4, 19, 9.8, 4)
	-- The quay.
	p.part(function()
		for k = 0, 8 do
			p.rod({ -19 + k * 4.8, 0, -19 + k * 4.8, -3 }, 0.7, WOOD[3])
		end
		p.box(-20.6, -0.8, 21, 0.5, 0.2, PALE)
	end)
	for k = 0, 25 do
		p.line({ -19.8 + k * 1.6, -0.6, -19.8 + k * 1.6, 0.3 }, 0.12, PALE[3])
	end
	for _, x in { -17.6, -3.6, 3.6, 17.4 } do
		p.part(function()
			p.rod({ x, 0.4, x, 3.6 }, 0.26, WOOD[3])
		end)
		lantern(p, x, 4.2, 0.62)
	end
	capy(p, -4.9, 1.1, 1, true, true)
	capy(p, 15, 1.1, 1.05, true, true)
	p.part(function()
		p.box(19, 0.5, 20.4, 2.3, 0.35, WOOD)
	end)
	p.line({ 19, 1.4, 20.4, 1.4 }, 0.2, GOLD[2])
	foam(p, -23, 23, -2.6, 1.2, 51)
end

local function anchor(c: any)
	local p = pen(c, 192, -7.6, 1.02, 0)
	-- Out of round pieces along its lines: first dark, then in three tones.
	local list = {}
	local function limb(points: { number }, r0: number, r1: number)
		local n = #points // 2
		for k = 0, 30 do
			local u = k / 30 * (n - 1)
			local i = min(floor(u), n - 2)
			local f = u - i
			local r = r0 + (r1 - r0) * k / 30
			table.insert(list, {
				points[i * 2 + 1] + (points[i * 2 + 3] - points[i * 2 + 1]) * f,
				points[i * 2 + 2] + (points[i * 2 + 4] - points[i * 2 + 2]) * f,
				r * (1 + 0.08 * sin(k * 1.9 + #list)),
			})
		end
	end
	local function bow(from: number, to: number, r: number, x: number, y: number): { number }
		local points = {}
		for k = 0, 16 do
			local a = rad(from + (to - from) * k / 16)
			table.insert(points, x + r * cos(a))
			table.insert(points, y + r * sin(a))
		end
		return points
	end
	limb(bow(0, 360, 2.6, 0, 23.4), 0.95, 0.95)
	limb({ 0, 0, 0, 21 }, 2.1, 1.35)
	limb({ -5.6, 17.6, 0, 18.2, 5.6, 17.6 }, 1.1, 1.1)
	limb(bow(-90, -8, 10.4, 0, 10), 2.3, 1.5)
	limb(bow(-90, -172, 10.4, 0, 10), 2.3, 1.5)
	local flukes = {}
	for s = -1, 1, 2 do
		table.insert(
			flukes,
			soften({ s * 10.6, 14.6, s * 7, 9, s * 9.4, 9.6, s * 11.4, 8, s * 13.8, 8.6 }, 2, 0.14)
		)
	end
	p.part(function()
		for _, q in list do
			p.oval(q[1], q[2], q[3], q[3], ROCK[3])
		end
		for _, q in flukes do
			p.poly(q, ROCK[3])
		end
	end)
	for pass, q in { { 0.84, 0.1, 0.1 }, { 0.4, 0.4, 0.3 } } do
		for _, s in list do
			p.dot(s[1] + p.Sun * q[2] * s[3], s[2] + q[3] * s[3], s[3] * q[1], s[3] * q[1], ROCK[3 - pass])
		end
		if pass == 1 then
			for i, s in flukes do
				local f = {}
				local x = if i == 1 then -10.4 else 10.4
				for k = 1, #s, 2 do
					table.insert(f, x + (s[k] - x) * 0.84 + p.Sun * 0.3)
					table.insert(f, 10.6 + (s[k + 1] - 10.6) * 0.84)
				end
				p.flat(f, ROCK[2])
			end
		end
	end
	for k = 0, 16 do -- cracks
		local s = list[(k * 23) % #list + 1]
		p.line(
			{ s[1] - s[3] * 0.5, s[2] - 0.1, s[1] + s[3] * 0.1, s[2] + 0.12, s[1] + s[3] * 0.5, s[2] - 0.05 },
			0.16,
			ROCK[3],
			0.8
		)
	end
	-- Moss, and what found a place on it.
	for _, q in { { -4.6, 18.7, 1.4 }, { 3.6, 19, 1.9 }, { 10.6, 14, 0.8 }, { -10.6, 14, 0.8 } } do
		p.part(function()
			p.oval(q[1], q[2], q[3], 0.42, LEAF[2])
		end)
		p.dot(q[1] - 0.2, q[2] + 0.14, q[3] * 0.7, 0.16, LEAF[1])
	end
	palm(p, 4.6, 18.8, 5, 1.8, 61)
	p.part(function() -- a nest, and its owner
		p.lump(-4.4, 19.4, 1.4, 0.6, PALE)
	end)
	p.part(function()
		p.lump(-4.5, 20.5, 0.95, 0.75, CANVAS)
		p.lump(-3.7, 21.4, 0.56, 0.54, CANVAS)
		p.poly({ -3.3, 21.5, -2.5, 21.2, -3.3, 21.05 }, GOLD[2])
	end)
	p.line({ -3.75, 21.45, -3.5, 21.45 }, 0.13, INK)
	-- A small boat goes through.
	p.at(5.4, 1.6, 0.26, 2, true, function()
		mast(p, 0, 3, 21, 1.2)
		jib(p, 0.8, 20, 9, 5, 0.8, 5, nil)
		jib(p, -0.8, 18, -8.6, 5, -0.8, 5, RED)
		hull(p, { wood = WOOD, paint = RED, trim = GOLD })
	end)
	foam(p, -13, 13.4, -1.6, 1.4, 63)
	foam(p, 2.4, 8.6, 0.4, 0.7, 65)
end

-- The rock is a capybara who fell asleep a long time ago; the lighthouse came later.
local function lighthouse(c: any)
	local p = pen(c, 266, -7.6, 1.08, 0)
	-- Its light goes round.
	do
		local a, e = p.place(3.4, 26.4)
		for k = 0, 9 do
			local far = 9 + k * 2.6
			c:Shape(
				a,
				e,
				{ 0, 0.5, far, 0.5 + far * 0.14, far, -0.4 + far * 0.02, 0, -0.4 },
				rgb(0xFFF2B0),
				0.07
			)
			c:Shape(
				a,
				e,
				{ 0, 0.5, -far, 0.5 + far * 0.12, -far, -0.4 - far * 0.02, 0, -0.4 },
				rgb(0xFFF2B0),
				0.07
			)
		end
	end
	p.part(function()
		p.oval(8.8, 12, 0.9, 1, ROCK[3])
	end)
	massif(
		p,
		soften({
			-13.6,
			-1.4,
			-13.9,
			2.6,
			-13.2,
			5.6,
			-10.8,
			7.2,
			-8,
			8,
			-5.4,
			9.2,
			-2,
			11.4,
			3.4,
			12.6,
			8.4,
			11.4,
			12,
			8,
			13.6,
			3,
			14,
			-1.4,
		}, 2),
		ROCK
	)
	-- His head lies on the clouds, on the left.
	local head = soften({ -14, -1, -14.6, 2.4, -14, 5.4, -11.4, 7.2, -7.6, 8, -5, 6.6, -4, 3, -4.8, -1 }, 2)
	p.part(function()
		p.lump(-5.8, 8.4, 1, 1.15, ROCK)
		p.poly(head, ROCK[2])
	end)
	p.dot(-5.8, 8.2, 0.5, 0.6, ROCK[3])
	p.flat(soften({ -12.6, 5.4, -10.4, 6.6, -7.4, 7.2, -6, 6, -8.6, 5.2 }, 2), ROCK[1], 0.85)
	p.flat(soften({ -14, -1, -14.4, 1.6, -11, 1.4, -6, 0.8, -4.8, -1 }, 2), ROCK[3], 0.6)
	p.line({ -9.4, 4.7, -8.6, 4.1, -7.6, 4, -6.8, 4.4 }, 0.42, INK) -- the eye, shut
	p.dot(-13.5, 4.6, 0.44, 0.62, INK, 1, 14)
	p.line({ -14.2, 2.2, -12.6, 1.7, -11, 2.1 }, 0.32, INK)
	p.dot(-8.4, 2.6, 1.1, 0.6, rgb(0xFF8E84), 0.8)
	p.part(function() -- a paw
		p.lump(-3.4, 0, 2.4, 1.3, ROCK)
	end)
	p.line({ -4.6, -0.4, -4.6, 0.4 }, 0.2, ROCK[3])
	p.line({ -3.8, -0.4, -3.8, 0.5 }, 0.2, ROCK[3])
	for _, q in
		{
			{ 0, 5.6, 2.6, 5.2 },
			{ 6.6, 7, 9, 6.4 },
			{ 2.4, 2.4, 4.6, 2 },
			{ 9.6, 3, 11.4, 2.6 },
			{ -1, 8.6, 1, 9 },
		}
	do
		p.line(q, 0.22, ROCK[3], 0.85)
	end
	orange(p, -9.6, 9.3, 1.75)
	for _, q in { { 0, 12, 2 }, { 8, 11.6, 1.6 } } do
		p.part(function()
			p.oval(q[1], q[2], q[3], 0.5, LEAF[2])
		end)
		p.dot(q[1], q[2] + 0.16, q[3] * 0.7, 0.18, LEAF[1])
	end
	palm(p, 10.4, 9.6, 6, 2.4, 71)
	-- The keeper's house.
	p.part(function()
		p.box(5.2, 11.6, 8.8, 14.4, 0.1, CANVAS)
		p.poly({ 4.7, 14.2, 9.3, 14.2, 7, 16.6 }, RED[2])
	end)
	window(p, 7.2, 12.8, 0.62)
	-- The tower.
	local function wide(y: number): number
		return 2.5 - 0.9 * ((y - 12) / 12)
	end
	local function ring(y0: number, y1: number, u0: number, u1: number): { number }
		local points = {}
		for k = 0, 8 do
			local u = u0 + (u1 - u0) * k / 8
			table.insert(points, 3.4 + u * wide(y0))
			table.insert(points, y0 - 0.45 * sqrt(max(1 - u * u, 0)))
		end
		for k = 8, 0, -1 do
			local u = u0 + (u1 - u0) * k / 8
			table.insert(points, 3.4 + u * wide(y1))
			table.insert(points, y1 - 0.45 * sqrt(max(1 - u * u, 0)))
		end
		return points
	end
	p.part(function()
		p.poly(ring(11.8, 24, -1, 1), CANVAS[2])
	end)
	for k = 0, 2 do
		p.flat(ring(13.4 + k * 4, 15.4 + k * 4, -1, 1), RED[2])
	end
	p.flat(ring(11.8, 24, if p.Sun < 0 then 0.4 else -1, if p.Sun < 0 then 1 else -0.4), rgb(0x9C3A62), 0.34)
	p.flat(
		ring(11.8, 24, if p.Sun < 0 then -0.84 else 0.5, if p.Sun < 0 then -0.5 else 0.84),
		rgb(0xFFF8DA),
		0.5
	)
	window(p, 3.5, 16.7, 0.5)
	window(p, 3.5, 20.7, 0.46)
	p.part(function()
		p.box(1.2, 23.9, 5.6, 24.8, 0.2, WOOD)
	end)
	p.glow(3.4, 26.4, 7, rgb(0xFFF0A0), 0.85)
	p.part(function()
		p.poly(rounded(2.2, 24.8, 4.6, 27.8, 0.2), GLOW)
		p.poly(soften({ 1.6, 27.7, 2, 28.9, 3.4, 30, 4.8, 28.9, 5.2, 27.7 }, 2), RED[2])
		p.lump(3.4, 30.2, 0.4, 0.4, GOLD)
	end)
	p.dot(3.4, 26.3, 0.8, 1.1, rgb(0xFFFDE8))
	p.line({ 2.7, 24.9, 2.7, 27.6 }, 0.16, WOOD[3])
	p.line({ 4.1, 24.9, 4.1, 27.6 }, 0.16, WOOD[3])
	foam(p, -17, 16.4, -1.4, 1.3, 73)
end

-- ─── In boats ───────────────────────────────────────────────────────────────────────

local function rowboat(c: any, az: number, el: number, size: number, of: Tones, sleepy: boolean?)
	local p = pen(c, az, el, size, 0, 0.15)
	p.part(function() -- the oars on the other side
		p.rod({ -0.6, 1.4, -2.2, 2.6 }, 0.18, PALE[2])
	end)
	capy(p, -1.7, 1, 0.86, false)
	if sleepy then
		p.at(1.6, 1.3, 0.86, -52, false, function()
			capy(p, 0, 0, 1, false, false, true)
		end)
		orange(p, 3.4, 1.7, 0.4)
	else
		capy(p, 1.3, 1, 0.86, false)
	end
	p.part(function()
		p.poly(
			soften(
				{ -3.8, 1.7, -2.4, 1.2, 0, 1, 2.6, 1.2, 4.6, 2, 3.8, 0.4, 2.6, -0.7, -2.4, -0.7, -3.4, 0.2 },
				1
			),
			of[2]
		)
	end)
	p.flat(soften({ -3.2, 0.1, 3.8, 0.4, 2.6, -0.6, -2.4, -0.6 }, 1), of[3])
	p.line({ -3.5, 1.4, -2.4, 1, 0, 0.8, 2.6, 1, 4.2, 1.6 }, 0.26, CANVAS[1])
	p.part(function()
		p.rod({ -1.2, 1.6, -3, -0.7 }, 0.2, PALE[2])
		p.oval(-3.1, -0.8, 0.26, 0.5, PALE[1], -38)
		if not sleepy then
			p.rod({ 1.8, 1.6, 0.2, -0.7 }, 0.2, PALE[2])
			p.oval(0.1, -0.8, 0.26, 0.5, PALE[1], -38)
		end
	end)
	foam(p, -6.4, 4.4, -1, 0.5, az)
end

local function race(c: any)
	-- Small flags over the water: here it ends.
	local p = pen(c, 319.6, -5, 1.15, 0, 0.13)
	for _, x in { 0, 3.4 } do
		p.part(function()
			p.rod({ x, -1, x, 5.4 - x * 0.5 }, 0.26, PALE[2])
		end)
	end
	p.line({ 0, 5.2, 1.7, 4, 3.4, 3.6 }, 0.12, INK)
	for k = 0, 3 do
		local x = 0.5 + k * 0.8
		p.part(function()
			p.poly(
				{ x - 0.3, 4.9 - k * 0.4, x + 0.3, 4.8 - k * 0.4, x, 4.1 - k * 0.4 },
				if k % 2 == 0 then RED[2] else GOLD[2]
			)
		end)
	end
	rowboat(c, 313.6, -4.8, 1.05, GOLD)
	rowboat(c, 304.6, -5.6, 1.1, RED)
	rowboat(c, 295.4, -5.2, 1.1, LEAF)
	rowboat(c, 286.4, -6.2, 1.15, PALE, true)
end

-- A balloon that was a barrel.
local function balloon(c: any, az: number, el: number, size: number, of: Tones, far: number, seed: number)
	local p = pen(c, az, el, size, far, 0.15)
	local function half(y: number): number
		return 2.4 + 0.85 * cos(clamp(y / 3.4, -1, 1) * 1.45)
	end
	local function strip(a: number, b: number, y0: number, y1: number): { number }
		local points = {}
		for k = 0, 6 do
			local u = a + (b - a) * k / 6
			table.insert(points, u * half(y0))
			table.insert(points, y0 - 0.5 * sqrt(max(1 - u * u, 0)))
		end
		for k = 1, 10 do
			local y = y0 + (y1 - y0) * k / 10
			table.insert(points, b * half(y))
			table.insert(points, y - 0.5 * sqrt(max(1 - b * b, 0)))
		end
		for k = 1, 6 do
			local u = b + (a - b) * k / 6
			table.insert(points, u * half(y1))
			table.insert(points, y1 - 0.5 * sqrt(max(1 - u * u, 0)))
		end
		for k = 9, 1, -1 do
			local y = y0 + (y1 - y0) * k / 10
			table.insert(points, a * half(y))
			table.insert(points, y - 0.5 * sqrt(max(1 - a * a, 0)))
		end
		return points
	end
	for _, x in { -1.9, -0.7, 0.7, 1.9 } do
		p.line({ x, -3.4, x * 0.56, -7 }, 0.13, INK)
	end
	p.glow(0, -4.6, 2, rgb(0xFFD860), 0.8)
	p.dot(0, -4.4, 0.4, 0.8, rgb(0xFFF0A0))
	p.part(function()
		p.oval(0, 3.5, 2.5, 0.7, of[1])
		p.poly(strip(-1, 1, -3.4, 3.4), of[2])
	end)
	p.dot(0, 3.55, 2.2, 0.5, of[3])
	local s = p.Sun
	p.flat(strip(min(-s, -s * 0.4), max(-s, -s * 0.4), -3.4, 3.4), of[3])
	p.flat(strip(min(s * 0.4, s * 0.8), max(s * 0.4, s * 0.8), -3, 3), of[1])
	for _, u in { -0.75, -0.42, -0.05, 0.3, 0.62, 0.88 } do
		p.flat(strip(u, u + 0.035, -3.4, 3.4), INK, 0.4)
	end
	for _, y in { -2.6, 0, 2.2 } do
		p.flat(strip(-1, 1, y, y + 0.62), GOLD[2])
		p.flat(strip(-1, 1, y, y + 0.16), GOLD[3])
	end
	capy(p, 0, -7, 0.8, seed % 2 == 0)
	p.part(function()
		p.box(-1.2, -8.6, 1.2, -6.9, 0.2, WOOD)
	end)
	p.line({ -1.2, -7.4, 1.2, -7.4 }, 0.2, GOLD[2])
	p.line({ -1.2, -8.2, 1.2, -8.2 }, 0.2, GOLD[2])
end

-- Three fins come through the clouds. The nearest has come up for air: it is a hat, folded out of paper.
local PAPER: Tones = { rgb(0xD9C6E4), rgb(0xA58FC0), rgb(0x7A6299) }

local function hats(c: any)
	local function hat(p: any, x: number, y: number, s: number)
		local function on(list: { number }): { number }
			local points = {}
			for i = 1, #list, 2 do
				table.insert(points, x + list[i] * s)
				table.insert(points, y + list[i + 1] * s)
			end
			return points
		end
		p.part(function()
			p.poly(on({ -1.7, 0, 1.6, 0, 1.2, 0.7, 1, 2.6, 0.1, 2, -0.7, 1.2, -1.2, 0.7 }), PAPER[2])
		end)
		p.flat(on({ 1, 2.6, 1.2, 0.7, 0.4, 0.7 }), PAPER[3])
		p.flat(on({ -0.7, 1.2, 0.1, 2, 0.1, 0.7, -0.9, 0.7 }), PAPER[1])
		p.line(on({ -1.2, 0.66, 1.1, 0.6 }), 0.16 * s, INK, 0.7)
	end
	for _, q in { { 325.6, -11, 1.1 }, { 319, -12.2, 1.3 } } do
		local p = pen(c, q[1], q[2], q[3], 0)
		hat(p, 0, -0.4, 1)
		foam(p, -3, 2.6, -0.8, 0.6, q[1])
	end
	local p = pen(c, 310.6, -14, 1.55, 0)
	capy(p, 0, -1.2, 1.3, false, false, true)
	hat(p, -0.1, 1.5, 1)
	foam(p, -3.4, 3.4, -1.3, 0.95, 91)
	foam(p, -2.6, 2.8, -2.1, 0.9, 92)
end

local function bottle(c: any)
	local p = pen(c, 174, -13.4, 1.05, 0)
	p.at(0, 0, 1, 24, false, function()
		p.part(function()
			p.poly(
				soften({ -2, -0.9, 1, -0.9, 1.7, -0.4, 2.9, -0.4, 2.9, 0.4, 1.7, 0.4, 1, 0.9, -2, 0.9 }, 1),
				rgb(0x9FE3D4)
			)
			p.box(2.8, -0.34, 3.6, 0.34, 0.1, PALE)
		end)
		p.part(function()
			p.box(-1.3, -0.45, 0.9, 0.45, 0.2, CANVAS)
		end)
		p.line({ -0.2, -0.4, -0.2, 0.4 }, 0.3, RED[2])
		p.line({ -1.6, 0.62, 0.8, 0.62 }, 0.2, rgb(0xF4FFFA))
	end)
	foam(p, -3.4, 2.4, -1.1, 0.8, 95)
end

-- ─── Down below ─────────────────────────────────────────────────────────────────────

-- The clouds are flat and one deep below us: a place on them, x to the right of azimuth 0 and y ahead.
local function onsea(x: number, y: number): (number, number)
	return deg(atan2(x, y)), -deg(atan2(1, sqrt(x * x + y * y)))
end

local function from(az: number, el: number): (number, number)
	local r = 1 / math.tan(rad(-el))
	return r * sin(rad(az)), r * cos(rad(az))
end

-- An outline on them, { x, y, ... } around a place; el near -90 is where azimuths run together.
local function lying(c: any, cx: number, cy: number, points: { number }, colour: Color3, alpha: number?)
	local list = {}
	local first, last = nil, 0
	for i = 1, #points, 2 do
		local a, e = onsea(cx + points[i], cy + points[i + 1])
		if first then
			a = last + (a - last + 180) % 360 - 180
		end
		first, last = true, a
		table.insert(list, a)
		table.insert(list, e)
	end
	c:Fill(list, colour, alpha)
end

local function blob(rx: number, ry: number, wobble: number, seed: number): { number }
	local list = {}
	for k = 0, 47 do
		local a = k / 48 * 2 * pi
		local q = 1 + wobble * (sin(a * 3 + seed) + 0.6 * sin(a * 5 + seed * 2))
		table.insert(list, rx * q * cos(a))
		table.insert(list, ry * q * sin(a))
	end
	return list
end

-- { azimuth, elevation, half width, half depth }: holes in the clouds.
local GAPS = { { 352, -60, 0.33, 0.25 }, { 118, -50, 0.3, 0.2 }, { 232, -54, 0.26, 0.18 } }

local function gaps(c: any)
	for i, g in GAPS do
		local x, y = from(g[1], g[2])
		for k = 0, 3 do
			local s = 1.16 - k * 0.11
			lying(c, x, y, blob(g[3] * s, g[4] * s, 0.06, i), rgb(0xC0607F):Lerp(rgb(0x7E2F5E), k / 3))
		end
		if i == 1 then
			-- An island like a paw, far down, in a small lagoon.
			local function pad(dx: number, dy: number, rx: number, ry: number, more: number, colour: Color3)
				lying(c, x + dx, y + dy, blob(rx + more, ry + more, 0.03, dx * 40), colour)
			end
			for _, q in
				{
					{ 0.042, rgb(0x37A5A0) },
					{ 0.024, rgb(0x74D6C4) },
					{ 0.008, SAND[1] },
					{ -0.004, SAND[2] },
				}
			do
				local more, colour = q[1] :: number, q[2] :: Color3
				pad(0, -0.055, 0.105, 0.075, more, colour)
				pad(-0.125, 0.04, 0.038, 0.048, more, colour)
				pad(-0.048, 0.092, 0.038, 0.05, more, colour)
				pad(0.048, 0.092, 0.038, 0.05, more, colour)
				pad(0.125, 0.04, 0.038, 0.048, more, colour)
			end
			pad(-0.02, -0.05, 0.05, 0.036, 0, LEAF[2])
			pad(-0.03, -0.04, 0.026, 0.018, 0, LEAF[1])
		elseif i == 3 then
			-- Somebody sails there too, far down.
			lying(
				c,
				x - 0.03,
				y,
				{ 0.02, 0.012, -0.13, 0.05, -0.1, 0.01, -0.14, -0.04, 0.02, -0.012 },
				rgb(0xE08A92),
				0.8
			)
			lying(c, x + 0.02, y, blob(0.066, 0.03, 0, 1), INK)
			lying(c, x + 0.02, y, blob(0.054, 0.02, 0, 1), WOOD[1])
			lying(
				c,
				x + 0.005,
				y + 0.004,
				{ -0.012, -0.05, 0.026, -0.04, 0.036, 0, 0.026, 0.04, -0.012, 0.05, 0.004, 0 },
				CANVAS[1]
			)
		elseif i == 2 then
			for _, q in { { -0.08, 0, 0.05, 0.03 }, { 0.06, 0.03, 0.035, 0.022 } } do
				lying(c, x + q[1], y + q[2], blob(q[3] + 0.02, q[4] + 0.02, 0.05, 3), rgb(0x74D6C4))
				lying(c, x + q[1], y + q[2], blob(q[3], q[4], 0.05, 3), SAND[2])
			end
		end
	end
end

-- Billows around the holes.
local function rims(c: any)
	for i, g in GAPS do
		local x, y = from(g[1], g[2])
		local list = {}
		for k = 0, 12 do
			local a = (k + 0.4 * luck(i, k + 50)) / 13 * 2 * pi
			local q = 1.27 + 0.12 * luck(i, k)
			local az, el = onsea(x + g[3] * q * cos(a), y + g[4] * q * sin(a))
			table.insert(list, { az, el, (4.6 + 2.2 * luck(i, k + 30)) * sin(rad(-el)) })
		end
		table.sort(list, function(a, b)
			return a[2] > b[2]
		end)
		for _, q in list do
			wave(c, q[1], q[2], q[3], q[1], seaTones(q[1], q[2]))
		end
	end
end

-- Right under one's feet azimuths run together: there the clouds are round heaps on the plane, seen from above.
local function under(c: any)
	local sx, sy = sin(rad(SUN)), cos(rad(SUN))
	c:Ridge({
		top = function(az)
			return -62 + 1.4 * sin(rad(az * 7)) + sin(rad(az * 3 + 50))
		end,
		low = -90,
		colour = rgb(0xE88A8C),
		below = rgb(0xD0708A),
		fade = 14,
	})
	local SHADES =
		{ { 1.06, 0, 0xA54E78 }, { 1, 0, 0xE0868E }, { 0.86, 0.13, 0xFFC79E }, { 0.54, 0.36, 0xFFECD0 } }
	for ring, q in { { 0.49, 9, 0.1 }, { 0.29, 5, 0.1 } } do
		for k = 0, q[2] - 1 do
			local a = (k + ring * 0.4 + 0.5 * luck(ring, k)) / q[2] * 2 * pi
			local d = q[1] * (0.92 + 0.16 * luck(ring, k + 9))
			local size = q[3] * (0.7 + 0.6 * luck(ring, k + 20))
			local heap = {}
			for i = 0, 5 do -- side by side around the middle, the greatest there
				local b = a + pi / 2 + i * 2.1 + luck(k, i) * 0.8
				local far = if i == 0 then 0 else size * (0.75 + 0.45 * luck(k + 3, i))
				heap[i + 1] = {
					d * cos(a) + far * cos(b),
					d * sin(a) + far * sin(b),
					size * (if i == 0 then 0.95 else 0.45 + 0.3 * luck(k, i + 7)),
				}
			end
			for _, t in SHADES do
				for _, h in heap do
					local r = h[3]
					lying(
						c,
						h[1] + sx * r * t[2],
						h[2] + sy * r * t[2],
						blob(r * t[1], r * t[1], 0.02, k),
						rgb(t[3])
					)
				end
			end
		end
	end
	-- And one exactly there, with bays.
	for _, t in
		{
			{ 0.112, 0, 0xA54E78 },
			{ 0.104, 0, 0xE0868E },
			{ 0.088, 0.012, 0xFFC79E },
			{ 0.052, 0.028, 0xFFECD0 },
		}
	do
		c:Ridge({
			top = function(az)
				local out = t[1] * (1 + 0.07 * sin(rad(az * 5 + 20)) + 0.05 * sin(rad(az * 3)))
					+ t[2] * cos(rad(az - SUN))
				return -deg(atan2(1, out))
			end,
			low = -90,
			colour = rgb(t[3]),
		})
	end
end

local function chart(c: any)
	-- From the paw to the X.
	local x0, y0 = from(356, -53)
	local x1, y1 = from(38, -28)
	local function way(t: number): (number, number)
		return x0 + (x1 - x0) * t + 0.12 * sin(t * 7), y0 + (y1 - y0) * t + 0.16 * sin(t * 6.283)
	end
	local gone, ax, ay = 0, way(0.03)
	local a, e = onsea(ax, ay)
	local dash: { number }? = { a, e }
	for k = 1, 200 do
		local b, f = onsea(way(0.03 + 0.85 * k / 200))
		b = a + (b - a + 180) % 360 - 180
		gone += sqrt(((b - a) * cos(rad(e))) ^ 2 + (f - e) ^ 2)
		a, e = b, f
		if dash then
			table.insert(dash, a)
			table.insert(dash, e)
			if gone > 2.3 then
				c:Line(dash, 1.35, INK, 1)
				c:Line(dash, 0.95, RED[2])
				dash, gone = nil, 0
			end
		elseif gone > 2.4 then
			dash, gone = { a, e }, 0
		end
	end
	local p = pen(c, 38, -28.5, 1.25, 0)
	p.part(function()
		p.rod({ -3.2, -1.6, 3.2, 1.7 }, 1.05, RED[2])
		p.rod({ -2.6, 1.8, 2.8, -1.7 }, 1.05, RED[2])
	end)
	p.line({ -3.1, -1.4, 3.1, 1.85 }, 0.32, RED[1])
	p.line({ -2.5, 1.9, 0, 0.35 }, 0.32, RED[1])
	-- He digs. Beside it.
	p.part(function()
		p.oval(7.6, -1, 2.2, 0.85, NIGHT)
	end)
	foam(p, 9.6, 12.6, -0.6, 0.9, 101)
	capy(p, 6.2, 0, 1.3, false, true)
	p.part(function()
		p.rod({ 7.2, 2.6, 9, -0.2 }, 0.3, PALE[2])
		p.poly(soften({ 8.5, 0.1, 9.3, 0.5, 9.8, -0.7, 9.3, -1.3, 8.6, -0.9 }, 1), rgb(0xE8C8C4))
	end)
	for _, q in { { 10.2, 2, 0.5 }, { 11.2, 3, 0.36 }, { 10.9, 1.4, 0.3 } } do
		p.part(function()
			p.lump(q[1], q[2], q[3], q[3] * 0.85, CLOUD)
		end)
	end
end

local function whale(c: any)
	local p = pen(c, 322, -37, 1.25, 0, 0.12)
	local of = { rgb(0xFFF9EA), rgb(0xFFE2C4), rgb(0xE6A0A4) }
	c:Oval(322, -40.4, 14, 3.6, rgb(0xA9527A), 0.45)
	p.part(function()
		p.poly(
			soften({
				8.6,
				0.6,
				10.6,
				3,
				10,
				5,
				12,
				4.6,
				13,
				3.4,
				14.4,
				4.6,
				15.8,
				4.2,
				14.6,
				2.4,
				12.8,
				1.4,
				10.6,
				-1.6,
				7,
				-2.4,
			}, 2),
			of[2]
		)
		p.poly(
			soften({
				-9.4,
				0.6,
				-8.8,
				4,
				-5,
				5.8,
				0,
				5.6,
				5,
				4,
				9.6,
				1.4,
				9,
				-1.8,
				4,
				-3.4,
				-4,
				-3.8,
				-8.4,
				-2.4,
			}, 3),
			of[2]
		)
	end)
	p.flat(soften({ -9, -0.4, -4, -0.6, 2, -1, 8, -1.4, 4, -3.2, -4, -3.7, -8.2, -2.4 }, 2), of[3])
	p.flat(soften({ -8, 2.6, -5, 4.9, 0, 5, 4.4, 3.4, 0, 3.4, -4.6, 3.2 }, 2), of[1])
	for k = 0, 4 do
		p.line({ -8 + k * 1.7, -1.4 - k * 0.1, -7.2 + k * 1.7, -2.9 - k * 0.1 }, 0.16, of[1], 0.8)
	end
	p.line({ -9, 0.4, -7.4, -0.5, -5.4, -0.2 }, 0.24, INK)
	p.line({ -5.8, 1.6, -5.2, 1.2, -4.5, 1.5 }, 0.26, INK)
	p.dot(-6.6, 0.8, 0.6, 0.34, rgb(0xFF9A8C), 0.8)
	p.part(function()
		p.poly(soften({ -2.4, -1.6, -1, -4.6, 1.6, -5.4, 1.4, -3, 0.6, -1.6 }, 2), of[2])
	end)
	-- He blows a small cloud.
	for _, q in
		{ { -3.4, 7.2, 0.5 }, { -3.6, 8.4, 0.7 }, { -4.8, 9.5, 1 }, { -2.6, 9.6, 1.1 }, { -3.7, 10.4, 1.1 } }
	do
		p.part(function()
			p.lump(q[1], q[2], q[3], q[3] * 0.85, of)
		end)
	end
	foam(p, -11, 11, -3.7, 1.5, 111)
end

-- ─── Above ──────────────────────────────────────────────────────────────────────────

local function stars(c: any)
	for k = 1, 90 do
		local el = deg(math.asin(0.56 + 0.43 * (k - 0.5) / 90))
		local az = k * 137.508
		c:Disc(
			az,
			el,
			0.2 + 0.2 * luck(k, 1) ^ 2,
			rgb(0xFFD98A),
			smooth(33, 50, el) * (0.4 + 0.5 * luck(k, 2))
		)
	end
	for k = 1, 11 do
		local el, az = 42 + 30 * luck(k, 21), k * 137.508 + 60
		if apart(az, 30) > 40 or el < 42 then
			c:Glow(az, el, 2.4, 2.4, rgb(0xFFC97A), 0.4)
			c:Shape(az, el, Brushes.star(4, 1.1 + 0.6 * luck(k, 22), 0.24), rgb(0xFFE6A4), 0.95)
		end
	end
end

local function compass(c: any)
	local az, el = 30, 63
	local gold = rgb(0xFFC87A)
	c:Arc(az, el, 14.6, 0.34, 0, 360, gold, 0.42)
	c:Arc(az, el, 13.2, 0.2, 0, 360, gold, 0.34)
	c:Arc(az, el, 7.6, 0.26, 0, 360, gold, 0.3)
	for k = 0, 31 do
		local a = rad(k * 11.25)
		local r = if k % 4 == 0 then 12 else 12.6
		c:Shape(az, el, {
			r * cos(a) - 0.12 * sin(a),
			r * sin(a) + 0.12 * cos(a),
			13.2 * cos(a) - 0.12 * sin(a),
			13.2 * sin(a) + 0.12 * cos(a),
			13.2 * cos(a) + 0.12 * sin(a),
			13.2 * sin(a) - 0.12 * cos(a),
			r * cos(a) + 0.12 * sin(a),
			r * sin(a) - 0.12 * cos(a),
		}, gold, 0.4)
	end
	for pass = 1, 2 do
		for k = 0, 3 do
			local a = rad(k * 90 + (if pass == 1 then 45 else 0))
			local out = if pass == 1 then 8.6 elseif k == 1 then 17.4 else 12.4
			local q = if pass == 1 then 2 else 2.5
			for s = -1, 1, 2 do
				local b = a + s * pi / 4
				c:Shape(
					az,
					el,
					{ 0, 0, out * cos(a), out * sin(a), q * cos(b), q * sin(b) },
					if s < 0 then rgb(0xFFDC96) else rgb(0xE8845E),
					if pass == 1 then 0.3 else 0.44
				)
			end
		end
	end
	c:Disc(az, el, 1.1, rgb(0xFFDC96), 0.6)
end

local function gull(c: any, az: number, el: number, s: number, turn: number)
	for _, q in { { 1.24, INK, 0.75 }, { 1, CANVAS[1], 1 } } do
		local more = (q[1] :: number) - 1
		for side = -1, 1, 2 do
			local over, under = {}, {}
			for k = 0, 9 do
				local t = k / 9
				local x, y = side * 2.2 * t, 1.1 * sin(pi * t ^ 0.8 * 0.9) - 0.25 * t
				local w = 0.26 * (1 - t) ^ 0.6 + more * 0.5
				table.insert(over, x)
				table.insert(over, y + w)
				table.insert(under, 1, y - w)
				table.insert(under, 1, x)
			end
			c:Shape(
				az,
				el,
				table.move(under, 1, #under, #over + 1, over),
				q[2] :: Color3,
				q[3] :: number,
				turn,
				s
			)
		end
		c:Oval(az, el - 0.02, (0.36 + more * 0.5) * s, (0.3 + more * 0.5) * s, q[2] :: Color3, q[3] :: number)
	end
end

local function kite(c: any)
	-- It belongs to somebody on the ship with the patches.
	local list = {}
	local x0, y0 = 106, 8
	for k = 0, 20 do
		local t = k / 20
		table.insert(list, x0 + (93 - x0) * t ^ 1.5)
		table.insert(list, y0 + (33 - y0) * t ^ 0.86)
	end
	c:Line(list, 0.13, rgb(0xFFF0D0), 0.8)
	local p = pen(c, 92, 36, 1, 0, 0.18)
	p.at(0, 0, 1, 18, false, function()
		local tail = {}
		for k = 0, 12 do
			table.insert(tail, 0.9 * sin(k * 0.8))
			table.insert(tail, -4.6 - k * 0.62)
		end
		p.line(tail, 0.18, CANVAS[1])
		for k = 3, 12, 3 do
			local x, y = tail[k * 2 + 1], tail[k * 2 + 2]
			p.part(function()
				p.poly({ x - 0.8, y + 0.36, x, y, x - 0.8, y - 0.36 }, GOLD[2])
				p.poly({ x + 0.8, y + 0.36, x, y, x + 0.8, y - 0.36 }, RED[2])
			end)
		end
		p.part(function()
			p.poly({ 0, 3.6, 2.8, 0.4, 0, -4.6, -2.8, 0.4 }, CANVAS[2])
		end)
		p.flat({ 0, 3.6, 2.8, 0.4, 0, 0.4 }, GOLD[2])
		p.flat({ 0, 0.4, 0, -4.6, -2.8, 0.4 }, GOLD[2])
		p.flat({ 0, 3.6, -2.8, 0.4, 0, 0.4 }, RED[2])
		p.flat({ 0, 0.4, 0, -4.6, 2.8, 0.4 }, RED[2])
		p.line({ 0, 3.5, 0, -4.5 }, 0.16, INK)
		p.line({ -2.7, 0.4, 2.7, 0.4 }, 0.16, INK)
	end)
end

return {
	Turn = 0,

	Paint = function(c: any, _look: any, _rng: any)
		c:Sweep(air())
		sun(c)
		stars(c)
		compass(c)

		-- ─── Feathers of cloud ──────────────────────────────────────────────────
		for i, f in
			{
				{ 348, 35, 38, 8, 1, 0.85 },
				{ 60, 31, 28, -6, -1, 0.8 },
				{ 76, 50, 40, 12, 1, 0.8 },
				{ 128, 37, 42, 6, 1, 0.9 },
				{ 170, 54, 40, -10, -1, 0.8 },
				{ 196, 34, 34, -4, -1, 0.9 },
				{ 246, 42, 44, 8, 1, 0.9 },
				{ 268, 63, 34, 16, 1, 0.65 },
				{ 296, 32, 32, -8, -1, 0.85 },
				{ 324, 54, 40, 10, 1, 0.8 },
			}
		do
			feather(c, f[1], f[2], f[3], f[4], f[5], i * 3.7, f[6])
		end

		-- ─── Far away ───────────────────────────────────────────────────────────
		for i, t in
			{
				{ 44, 1, 12, 9, 0.5 },
				{ 66, 1, 13, 13, 0.4 },
				{ 98, 1, 15, 15, 0.35 },
				{ 128, 1, 13, 11, 0.4 },
				{ 172, 1, 16, 16, 0.3 },
				{ 208, 1, 14, 13, 0.35 },
				{ 244, 1, 15, 16, 0.3 },
				{ 288, 1, 15, 15, 0.3 },
				{ 322, 1, 14, 13, 0.4 },
				{ 356, 1, 13, 9, 0.5 },
			}
		do
			tower(c, t[1], t[2], t[3], t[4], i * 5.3, t[5])
		end
		sea(c, 0, -1.5)
		galleon(pen(c, 31, -0.9, 0.42, 0.62, 0.12), { hull = RUBY })
		galleon(pen(c, 97, -1, 0.34, 0.7, 0.1), { hull = RUBY })
		galleon(pen(c, 174, -1, 0.42, 0.62, 0.1), { hull = RUBY, stripes = RED })
		galleon(pen(c, 247, -1, 0.4, 0.66, 0.1), { hull = RUBY })
		galleon(pen(c, 292, -1.4, 0.52, 0.55, 0.1), { hull = RUBY, stripes = RED })
		sea(c, -1.5, -6)
		waterfall(c)
		race(c)
		sea(c, -6, -8)
		for _, b in
			{
				{ 70, 25, 0.62, RED, 0.12 },
				{ 206, 22, 0.8, PALE, 0.05 },
				{ 214, 31, 0.5, RED, 0.18 },
				{ 288, 22, 0.8, WOOD, 0.05 },
				{ 325, 18, 0.6, GOLD, 0.15 },
			}
		do
			balloon(c, b[1], b[2], b[3], b[4], b[5], b[1])
		end

		-- ─── Near ───────────────────────────────────────────────────────────────
		kite(c)
		harbour(c)
		anchor(c)
		lighthouse(c)
		treasure(c)
		galleon(pen(c, 346, -8.8, 1.14, 0), { hull = RUBY, stripes = RED, crew = true })
		galleon(pen(c, 113, -8.6, 0.93, 0), { hull = HONEY, patch = true, crew = true, fisher = true })
		local crane = mended(c)
		parrot(crane, -4.6, 31.8, 0.95)
		sea(c, -8, -14)
		hats(c)
		bottle(c)

		-- ─── Below ──────────────────────────────────────────────────────────────
		sea(c, -14, -90)
		under(c)
		gaps(c)
		rims(c)
		glints(c)
		whale(c)
		chart(c)

		for _, g in
			{
				{ 40, 27, 0.8, 8 },
				{ 45, 30, 0.6, -6 },
				{ 140, 28, 0.8, -8 },
				{ 146, 31, 0.6, 10 },
				{ 183, 27, 0.7, 8 },
				{ 256, 29, 0.8, -8 },
				{ 262, 33, 0.6, 6 },
				{ 334, 30, 0.7, 10 },
			}
		do
			gull(c, g[1], g[2], g[3], g[4])
		end
	end,
}
