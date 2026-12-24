--!native
-- Dragon Castles: a night out of a book of fairy tales, bright and full. Indigo above, violet, and all around the horizon the
-- last light: rose, coral, gold. Out of a sea of clouds stand needles of rock with castles on them, in three depths of haze,
-- lit windows in all of them; under the clouds, in the dark, the lights of villages.
--
-- Where what stands (azimuth): 2 two needles and a bridge, 47 the highest needle, 95 the great castle with its waterfall, 141 the
-- stone gate, 186 three towers and their rope bridges, 232 the mountain that is a sleeping dragon, 278 the beanstalk to the castle
-- on a cloud, 320 the wizard's leaning tower. Two small dragons fly at 160 and 299. Above 32 only stars: a dragon, a
-- crown and a sword are drawn in them, faintly.
-- There is no moon here, the world has one of its own. So the light comes from above and a little from the left everywhere.
-- Whoever looks twice: one of the three towers at 186 wears a night-cap, and a cat sits on the wall of the great castle.

local Brushes = require(script.Parent.Parent.Brushes)

local sin, cos, rad, floor, clamp, max, min, pi =
	math.sin, math.cos, math.rad, math.floor, math.clamp, math.max, math.min, math.pi

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local WHITE = Color3.new(1, 1, 1)
-- What the air makes of things far away.
local HAZE = rgb(0xE08DBE)
-- Stone of the castles and rock below it: in the light, half, in the shade; and the glow of the horizon on its dark edge.
local WALL = { rgb(0xE2D6FF), rgb(0xAC9BF2), rgb(0x7460CC), rgb(0x3E2D92) }
local ROCK = { rgb(0x9A84EC), rgb(0x6C54C8), rgb(0x47359E), rgb(0x7E4AAC) }
local GRASS = { rgb(0x63CDB4), rgb(0x2F8FA0), rgb(0x23608C) }
local GOLD, SHINE, FLAME = rgb(0xFFC23A), rgb(0xFFF0A8), rgb(0xFF8A3C)
local INK = rgb(0x2A1C70)
-- Roofs: light, half, shade.
local BLUE = { rgb(0x6CCBF4), rgb(0x2F93D8), rgb(0x215CAE) }
local RED = { rgb(0xFF8088), rgb(0xE23F62), rgb(0x9A2468) }
local PLUM = { rgb(0xC58CF6), rgb(0x8E4FD6), rgb(0x5A2CA2) }
local TEAL = { rgb(0x7CE6CC), rgb(0x2FA9A8), rgb(0x1F6C92) }

local function smooth(from: number, to: number, x: number): number
	local u = clamp((x - from) / (to - from), 0, 1)
	return u * u * (3 - 2 * u)
end

-- ─── The air ────────────────────────────────────────────────────────────────────────

-- From below to above. Between them a curve without corners: with the plain ones of the canvas every colour made a band.
local AIR = {
	{ -90, rgb(0x1A1158) },
	{ -40, rgb(0x2C1C7C) },
	{ -14, rgb(0x8A55BE) },
	{ -5, rgb(0xFFAE74) },
	{ 1, rgb(0xFFC777) },
	{ 7, rgb(0xFF9C7C) },
	{ 14, rgb(0xF5709A) },
	{ 22, rgb(0xB250B8) },
	{ 32, rgb(0x6A38B8) },
	{ 46, rgb(0x36259A) },
	{ 64, rgb(0x1F1870) },
	{ 90, rgb(0x17124F) },
}

local function air(): { any }
	local stops = {}
	for i = 1, #AIR - 1 do
		local a, b = AIR[i], AIR[i + 1]
		local o, q = AIR[max(i - 1, 1)], AIR[min(i + 2, #AIR)]
		local long = b[1] - a[1]
		local count = math.ceil(long / 1.5)
		local function curve(name: string, t: number): number
			local v0, v1 = (a[2] :: any)[name], (b[2] :: any)[name]
			-- How steep it is at both ends, never beyond the next colour.
			local m0 = (v1 - (o[2] :: any)[name]) / max(b[1] - o[1], 1) * long
			local m1 = ((q[2] :: any)[name] - v0) / max(q[1] - a[1], 1) * long
			local t2, t3 = t * t, t * t * t
			local v = (2 * t3 - 3 * t2 + 1) * v0
				+ (t3 - 2 * t2 + t) * m0
				+ (3 * t2 - 2 * t3) * v1
				+ (t3 - t2) * m1
			return clamp(v, 0, 1)
		end
		for k = 0, count - 1 do
			local t = k / count
			table.insert(stops, { a[1] + long * t, Color3.new(curve("R", t), curve("G", t), curve("B", t)) })
		end
	end
	table.insert(stops, AIR[#AIR])
	return stops
end

local function stars(c: any, rng: any)
	-- Star dust in one band over the top, so faint that a figure in front of it stays clear.
	c:Field(26, 90, 1.6, function(az, el)
		local x, y, z = Brushes.way(az, el)
		local off = x * 0.62 + z * 0.55 + y * 0.12
		local n = Brushes.fbm(x * 3 + 7, y * 3, z * 3)
		return 0.5, 0.4, 0.96, 0.26 * math.exp(-(off / 0.2) ^ 2) * clamp(0.62 + n, 0, 1) * smooth(26, 44, el)
	end)
	local from = sin(rad(24))
	for _ = 1, 520 do
		local az, el = rng:Float(0, 360), math.deg(math.asin(rng:Float(from, 1)))
		local tint = rng:Float(0, 1)
		local colour = if tint < 0.6 then WHITE elseif tint < 0.82 then rgb(0xB9C8FF) else rgb(0xFFDFB0)
		local fade = smooth(22, 40, el)
		c:Disc(az, el, 0.1 + 0.15 * rng:Float(0, 1) ^ 3, colour, rng:Float(0.35, 0.95) * fade)
	end
	-- The large ones, spread so that no two stand side by side.
	for i = 1, 26 do
		local az = i * 137.5 + rng:Float(-8, 8)
		local el = math.deg(math.asin(from + (0.985 - from) * (i - 0.5) / 26))
		local size, fade = rng:Float(0.8, 1.7), smooth(20, 36, el)
		c:Glow(az, el, size * 1.7, size * 1.7, rgb(0xA79AFF), 0.5 * fade)
		c:Shape(az, el, Brushes.star(4, size, size * 0.17), WHITE, fade)
		c:Disc(az, el, size * 0.26, WHITE, fade)
	end
end

-- Pictures in the stars, so faint that one has to look for them: lines of { x, y, x, y ... }.
local DRAGON = {
	{
		-7.4,
		1.4,
		-10.6,
		1.2,
		-8,
		4.2,
		-7.4,
		1.4,
		-4.6,
		-0.4,
		-1,
		-1.6,
		3,
		-1.2,
		6.4,
		-2.8,
		9.4,
		-1.4,
		11.6,
		-3.6,
	},
	{ -1, -1.6, -2.4, 4.2, 1.8, 8.2, 8, 8.8, 5.6, 5.4, 6, 2.4, 3, -1.2 },
}
local CROWN = { { -4, -2, -5, 3, -2.2, 0.8, 0, 4.4, 2.2, 0.8, 5, 3, 4, -2, -4, -2 } }
local SWORD = { { 0, 7, 0, -1, 0, -4 }, { -2.4, -1.4, 0, -1, 2.4, -1.4 } }

local function signs(c: any, az: number, el: number, picture: { { number } }, size: number, turn: number)
	local co, si = cos(rad(turn)) * size, sin(rad(turn)) * size
	for _, stroke in picture do
		local line = {}
		for i = 1, #stroke, 2 do
			local x, y = stroke[i], stroke[i + 1]
			local a, e = c:At(az, el, x * co - y * si, x * si + y * co)
			table.insert(line, a)
			table.insert(line, e)
		end
		c:Line(line, 0.2, rgb(0xA79AFF), 0.5)
		for i = 1, #line, 2 do
			c:Glow(line[i], line[i + 1], 1.1, 1.1, rgb(0xA79AFF), 0.4)
			c:Disc(line[i], line[i + 1], 0.27, WHITE, 0.95)
		end
	end
end

-- A shooting star: its head at the place, its tail to a side.
local function falling(c: any, az: number, el: number, long: number, turn: number)
	for k = 0, 9 do
		local t, u = k / 10, 1
		local w = 0.26 * (1 - t)
		c:Shape(
			az,
			el,
			{ t * long, w, t * long, -w, u * long, 0 },
			rgb(0xC9BEFF):Lerp(WHITE, 1 - t),
			0.17,
			turn
		)
	end
	c:Glow(az, el, 2.2, 2.2, rgb(0xC9BEFF), 0.6)
	c:Shape(az, el, Brushes.star(4, 1.15, 0.24), WHITE, 1, turn + 45)
end

-- ─── Clouds ─────────────────────────────────────────────────────────────────────────

type Tones = { Color3 } -- from the shade to the light, and the fifth is the edge
local FAIR: Tones = { rgb(0x5A42B4), rgb(0x8066D2), rgb(0xAE94EA), rgb(0xD6C2FC), rgb(0xFFC4B8) }
-- Far away, in the last light.
local FAR: Tones = { rgb(0xC07CC4), rgb(0xE394BE), rgb(0xFFB0AE), rgb(0xFFD0A8), rgb(0xFFE6B0) }
-- Below, and far below: calm, for whoever dives home is seen in front of it.
local SEA: Tones = { rgb(0x35258C), rgb(0x4836A6), rgb(0x6450C2), rgb(0x8A74DC), rgb(0xC490D0) }
local DEEP: Tones = { rgb(0x22176A), rgb(0x2C2080), rgb(0x3A2C98), rgb(0x4C3DB0), rgb(0x7558BC) }

-- Around the feet of the rocks: half in the rose of the horizon.
local ROSE: Tones = { rgb(0x8A5AC6), rgb(0xBC80DA), rgb(0xF0ACDA), rgb(0xFFDCEC), rgb(0xFFCF9E) }

local LX, LY, LZ = -0.36, 0.78, 0.51 -- to the light: right, up, towards us

local function between(one: Tones, two: Tones, share: number): Tones
	local list = {}
	for i = 1, 5 do
		list[i] = one[i]:Lerp(two[i], share)
	end
	return list
end

-- One ball of a cloud, in four flat tones with clean borders. given, slope: its light where it looks aside, and how much more
-- where it looks to the light.
local function ball(c: any, az: number, el: number, r: number, given: number, slope: number, tones: Tones)
	local soft = 0.8 / (r * c.Unit) * slope + 0.012
	local one, two, three, four = tones[1], tones[2], tones[3], tones[4]
	local r1, g1, b1, r2, g2, b2 = one.R, one.G, one.B, two.R, two.G, two.B
	local r3, g3, b3, r4, g4, b4 = three.R, three.G, three.B, four.R, four.G, four.B
	local lx, ly, lz = LX * slope, LY * slope, LZ * slope
	c:Ball(az, el, r, function(x, y, z)
		local t = given + x * lx + y * ly + z * lz
		if t > 0.5 then
			local u = min((t - 0.5) / soft, 1)
			return r3 + (r4 - r3) * u, g3 + (g4 - g3) * u, b3 + (b4 - b3) * u
		elseif t > 0.14 then
			local u = min((t - 0.14) / soft, 1)
			return r2 + (r3 - r2) * u, g2 + (g3 - g2) * u, b2 + (b3 - b2) * u
		end
		local u = clamp((t + 0.2) / soft, 0, 1)
		return r1 + (r2 - r1) * u, g1 + (g2 - g1) * u, b1 + (b2 - b1) * u
	end)
end

-- A mass of cloud: one great ball, and on it many small ones, lit as one body and a little each for itself.
local function mass(
	c: any,
	rng: any,
	az: number,
	el: number,
	big: number,
	tones: Tones,
	gift: number,
	count: number,
	wide: number?
)
	local long = wide or 1
	local list = {}
	for i = 1, count do
		-- Around the edge first, for the outline, then over the front.
		local rim = i <= count * 0.55
		local a = if rim
			then rad(-25 + 230 * (i - 0.5) / (count * 0.55) + rng:Float(-7, 7))
			else rng:Float(0, 2 * pi)
		local out = if rim then rng:Float(0.86, 1) else math.sqrt(rng:Float(0, 1)) * 0.8
		local r = big * rng:Float(0.22, 0.38)
		local reach = big - r * 0.5
		table.insert(
			list,
			{ cos(a) * out * reach * long, sin(a) * out * reach, math.sqrt(max(1 - out * out, 0)) * reach, r }
		)
	end
	table.sort(list, function(p, q)
		return p[3] < q[3]
	end)
	local edge = 0.14 + big * 0.03
	for _, p in list do
		if p[3] < big * 0.6 then
			local a, e = c:At(az, el, p[1] + LX * edge, p[2] + LY * edge * 1.3)
			c:Disc(a, e, p[4] + edge * 0.2, tones[5])
		end
	end
	local cores = if long > 2.2
		then { 1 - long, long - 1, (1 - long) * 0.45, (long - 1) * 0.45, 0 }
		elseif long > 1.15 then { 1 - long, long - 1, 0 }
		else { 0 }
	for _, x in cores do
		local a, e = c:At(az, el, x * big * 0.8, 0)
		ball(c, a, e, big * (if x == 0 then 0.96 else 0.84), gift, 0.9, tones)
	end
	for _, p in list do
		local a, e = c:At(az, el, p[1], p[2])
		local given = gift + 0.62 * (p[1] / long * LX + p[2] * LY + p[3] * LZ) / big
		ball(c, a, e, p[4], given, 0.36 + 0.62 * p[4] / big, tones)
	end
end

-- What covers the foot of something that stands between x0 and x1, in degrees to the side.
local function foot(c: any, rng: any, az: number, el: number, x0: number, x1: number, r: number, tones: Tones)
	local x = x0
	while x < x1 do
		local own = r * (if rng:Float(0, 1) < 0.4 then rng:Float(1.15, 1.5) else rng:Float(0.6, 0.85))
		local a, e = c:At(az, el, x, -own * rng:Float(0.3, 0.6))
		mass(c, rng, a, e, own, tones, 0.04, 11, 1.7)
		x += own * 1.8
	end
end

-- A long low bank far away.
local function heap(c: any, rng: any, az: number, el: number, wide: number, tones: Tones)
	for _, m in { { 0.06, 0.13, 0.17 }, { -0.24, 0.07, 0.13 }, { 0.32, 0.05, 0.12 }, { -0.02, 0.01, 0.15 } } do
		local a, e = c:At(az, el, m[1] * wide, m[2] * wide)
		mass(c, rng, a, e, m[3] * wide * rng:Float(0.85, 1.15), tones, 0.04, 10, 1.5)
	end
end

-- A thin cloud drawn out by the wind, its lower edge in the light of the horizon.
local function ribbon(c: any, rng: any, az: number, el: number, long: number, colour: Color3, glow: Color3)
	local bumps = {}
	for i = 1, 5 do
		bumps[i] = { (i - 3) * 0.32 + rng:Float(-0.1, 0.1), rng:Float(0.28, 0.5), rng:Float(0.5, 1.1) }
	end
	local top, low = {}, {}
	for k = 0, 40 do
		local u = k / 20 - 1
		local y = 0.3
		for _, b in bumps do
			y = max(y, b[3] * math.sqrt(max(1 - ((u - b[1]) / b[2]) ^ 2, 0)))
		end
		local ends = math.sqrt(max(1 - u * u, 0))
		table.insert(top, { u * long / 2, y * ends })
		table.insert(low, 1, { u * long / 2, -0.55 * ends })
	end
	for pass = 1, 2 do
		local points = {}
		for _, list in { top, low } do
			for _, q in list do
				table.insert(points, q[1] + (if pass == 1 then 0.3 else 0))
				table.insert(points, q[2] - (if pass == 1 then 0.4 else 0))
			end
		end
		c:Shape(az, el, points, if pass == 1 then glow else colour, 0.85)
	end
end

-- ─── A pen for one thing ────────────────────────────────────────────────────────────

-- Everything it draws stands on (az, el); x and y are degrees times size. far: 0 near to 1 lost in the haze.
local function pen(c: any, az: number, el: number, size: number, far: number): any
	local p: any = { c = c, Size = size, Far = far }
	function p.tone(colour: Color3): Color3
		return colour:Lerp(HAZE, far)
	end
	function p.shape(points: { number }, colour: Color3, alpha: number?)
		c:Shape(az, el, points, colour:Lerp(HAZE, far), alpha, 0, size)
	end
	function p.box(x0: number, y0: number, x1: number, y1: number, colour: Color3, alpha: number?)
		p.shape({ x0, y0, x1, y0, x1, y1, x0, y1 }, colour, alpha)
	end
	function p.oval(
		x: number,
		y: number,
		rx: number,
		ry: number,
		colour: Color3,
		alpha: number?,
		soft: number?
	)
		local a, e = c:At(az, el, x * size, y * size)
		c:Oval(a, e, rx * size, ry * size, colour:Lerp(HAZE, far), alpha, soft)
	end
	function p.glow(x: number, y: number, r: number, colour: Color3, alpha: number)
		local a, e = c:At(az, el, x * size, y * size)
		c:Glow(a, e, r * size, r * size, colour, alpha)
	end
	function p.line(points: { number }, width: number, colour: Color3, alpha: number?)
		local list = {}
		for i = 1, #points, 2 do
			local a, e = c:At(az, el, points[i] * size, points[i + 1] * size)
			table.insert(list, a)
			table.insert(list, e)
		end
		c:Line(list, width * size, colour:Lerp(HAZE, far), alpha)
	end
	-- Something round and solid: three tones, the light from above.
	function p.lump(x: number, y: number, rx: number, ry: number, tones: { Color3 })
		p.oval(x, y, rx, ry, tones[3])
		p.oval(x - rx * 0.07, y + ry * 0.08, rx * 0.91, ry * 0.9, tones[2])
		p.oval(x - rx * 0.2, y + ry * 0.3, rx * 0.66, ry * 0.58, tones[1])
	end
	-- Something long and round: { x, y, radius, tones } close together. Tone by tone, or every piece would show its edge.
	function p.chain(list: { any })
		for pass = 3, 1, -1 do
			local move, share = ({ 0.3, 0.12, 0 })[pass], ({ 0.5, 0.86, 1 })[pass]
			for _, q in list do
				p.oval(q[1] - q[3] * move, q[2] + q[3] * move * 0.8, q[3] * share, q[3] * share, q[4][pass])
			end
		end
	end
	return p
end

-- ─── Castles ────────────────────────────────────────────────────────────────────────

-- A window with somebody at home. Never smaller than one can see.
local function window(p: any, x: number, y: number, wide: number)
	local w = max(wide, 0.52 / p.Size) / 2
	local far = p.Far
	p.glow(x, y, w * 5.5, FLAME, 0.62 * (1 - far * 0.5))
	if far < 0.4 then
		p.oval(x, y + w * 0.9, w * 1.45, w * 1.45, WALL[4])
		p.box(x - w * 1.45, y - w * 1.5, x + w * 1.45, y + w * 0.9, WALL[4])
	end
	local light = GOLD:Lerp(SHINE, 0.35)
	p.oval(x, y + w * 0.9, w, w, light)
	p.box(x - w, y - w * 1.2, x + w, y + w * 0.9, light)
end

local function banner(p: any, x: number, y: number, size: number, colour: Color3)
	p.line({ x, y, x, y + size * 1.15 }, max(size * 0.12, 0.16 / p.Size), WALL[3])
	local top = y + size * 1.15
	p.shape({
		x,
		top,
		x + size * 0.55,
		top + size * 0.06,
		x + size * 1.3,
		top - size * 0.1,
		x + size * 0.98,
		top - size * 0.3,
		x + size * 1.3,
		top - size * 0.56,
		x + size * 0.5,
		top - size * 0.44,
		x,
		top - size * 0.52,
	}, colour)
end

-- A cone with a belly and a brim, like a hat. w: half of the width.
local function cone(p: any, x: number, y: number, w: number, high: number, tones: { Color3 })
	local function side(from: number, to: number, colour: Color3)
		local points = {}
		for k = 0, 8 do -- the brim, round in front
			local u = from + (to - from) * k / 8
			table.insert(points, x + u * w)
			table.insert(points, y - w * 0.3 * math.sqrt(max(1 - u * u, 0)))
		end
		for pass = 1, 2 do
			for k = 0, 8 do
				local t = if pass == 1 then k / 8 else 1 - k / 8
				-- Wide below, then nearly straight, with a round tip.
				local r = (1 - t) ^ 0.92 * (1 - 0.2 * sin(pi * min(t * 1.5, 1))) + 0.05
				table.insert(points, x + (if pass == 1 then to else from) * w * r)
				table.insert(points, y + high * t)
			end
		end
		p.shape(points, colour)
	end
	side(-1, 1, tones[2])
	side(-1, -0.3, tones[1])
	side(0.42, 1, tones[3])
	p.oval(x, y + high + w * 0.1, max(w * 0.17, 0.2 / p.Size), max(w * 0.17, 0.2 / p.Size), GOLD)
end

-- A soft pointed cap that hangs over to the right, in one cloth or two in turn. Returns where it ends.
local function cap(
	p: any,
	x: number,
	y: number,
	w: number,
	high: number,
	cloth: { any },
	hang: number
): (number, number)
	local list = {}
	for k = 0, 48 do
		local t = k / 48
		table.insert(list, {
			x + hang * high * t * t,
			y + high * (1.25 * t - (0.25 + hang * 0.55) * t * t * t),
			w * ((1 - t) ^ 0.8 * 0.9 + 0.12),
			cloth[floor(t * 6) % #cloth + 1],
		})
	end
	p.chain(list)
	local last = list[#list]
	return last[1], last[2]
end

-- The teeth of a wall from x0 to x1, on y.
local function teeth(p: any, x0: number, x1: number, y: number, size: number)
	local count = max(2, floor((x1 - x0) / size / 1.8 + 0.5))
	local step = (x1 - x0) / (count - 0.42)
	for i = 0, count - 1 do
		local x = x0 + i * step
		local u = (x - x0) / (x1 - x0)
		p.box(
			x,
			y - 0.05,
			x + step * 0.58,
			y + size * 0.75,
			if u < 0.34 then WALL[1] elseif u < 0.66 then WALL[2] else WALL[3]
		)
	end
end

type Tower = {
	x: number,
	y0: number,
	y1: number,
	w: number,
	roof: any?,
	high: number?,
	lit: number?,
	flag: Color3?,
}

-- roof: three tones for a cone, nil for battlements.
local function tower(p: any, t: Tower)
	local x, y0, y1, h = t.x, t.y0, t.y1, t.w / 2
	p.box(x - h, y0, x + h, y1, WALL[2])
	p.box(x - h, y0, x - h * 0.34, y1, WALL[1])
	p.box(x + h * 0.38, y0, x + h, y1, WALL[3])
	if p.Far < 0.3 then -- a few stones that stand out
		for k = 1, floor((y1 - y0) / 1.5) do
			local u = ((k * 0.618) % 1) * 1.3 - 0.75
			local y = y0 + k * 1.5 - 0.6
			p.box(x + u * h, y, x + (u + 0.3) * h, y + 0.26, if u < -0.3 then WALL[2] else WALL[3], 0.6)
		end
	end
	-- The collar carries what is on top.
	local out = h * 1.24
	local y = y1 - h * 0.55
	p.shape({ x - h, y - h * 0.4, x + h, y - h * 0.4, x + out, y, x - out, y }, WALL[4])
	for _, s in { { -1, 1, 2 }, { -1, -0.34, 1 }, { 0.38, 1, 3 } } do
		p.box(x + s[1] * out, y, x + s[2] * out, y1 + 0.04, WALL[s[3]])
	end
	if t.roof then
		cone(p, x, y1, h * 1.42, t.high or h * 3.4, t.roof)
		if t.flag then
			banner(p, x, y1 + (t.high or h * 3.4) + h * 0.2, max(h * 1.1, 1.1 / p.Size), t.flag)
		end
	else
		teeth(p, x - out, x + out, y1, h * 0.42)
		if t.flag then
			banner(p, x, y1, h * 1.7, t.flag)
		end
	end
	local count = t.lit or 1
	for k = 1, count do
		window(p, x - h * 0.02, y0 + (y - y0) * (k - 0.35) / count, h * 0.46)
	end
end

local function wall(p: any, x0: number, x1: number, y0: number, y1: number, lit: number?)
	p.box(x0, y0, x1, y1, WALL[2])
	p.box(x0, y0, x0 + (x1 - x0) * 0.2, y1, WALL[1])
	p.box(x0 + (x1 - x0) * 0.74, y0, x1, y1, WALL[3])
	p.box(x0, y1 - 0.62, x1, y1 - 0.36, WALL[4], 0.55)
	teeth(p, x0, x1, y1, 0.62)
	for k = 1, lit or 0 do
		window(p, x0 + (x1 - x0) * (k - 0.5) / (lit :: number), (y0 + y1) / 2 - 0.1, 0.5)
	end
end

local function gate(p: any, x: number, y: number, w: number)
	p.glow(x, y + w * 0.7, w * 2.4, FLAME, 0.55)
	for _, s in { { 1.3, WALL[4] }, { 1, FLAME }, { 0.68, GOLD } } do
		local r = w * 0.5 * (s[1] :: number)
		p.oval(x, y + w * 0.7, r, r, s[2])
		p.box(x - r, y, x + r, y + w * 0.7, s[2])
	end
	for k = -1, 1 do -- the grating, drawn up half
		p.box(x + k * w * 0.27 - 0.06, y + w * 0.62, x + k * w * 0.27 + 0.06, y + w * 1.2, WALL[4])
	end
end

local function tree(p: any, x: number, y: number, r: number)
	p.box(x - r * 0.13, y - 0.1, x + r * 0.13, y + r * 0.8, INK)
	p.lump(x, y + r * 1.35, r, r * 1.05, GRASS)
end

-- ─── Rock ───────────────────────────────────────────────────────────────────────────

-- One finger of rock with a round head, wider below, lost in the mist where the clouds are.
local function pillar(
	p: any,
	x: number,
	top: number,
	low: number,
	w0: number,
	w1: number,
	seed: number,
	green: boolean
)
	local COUNT = 12
	local function half(t: number): number
		return (w0 + (w1 - w0) * t ^ 1.2) * (1 + 0.09 * sin(t * 9 + seed * 2.3) + 0.05 * sin(t * 21 + seed))
	end
	-- The part between two shares of its width, from a share of its height down to its foot.
	local function strip(a: number, b: number, from: number, colour: Color3, alpha: number?)
		local points = {}
		for k = 0, 8 do
			local u = a + (b - a) * k / 8
			table.insert(points, x + u * half(from))
			local drop = if from == 0 then w0 * 0.75 * (1 - math.sqrt(max(1 - u * u, 0))) else 0
			table.insert(points, top + (low - top) * from - drop)
		end
		for pass = 1, 2 do
			for k = 1, COUNT do
				local t = from + (1 - from) * (if pass == 1 then k else COUNT + 1 - k) / COUNT
				table.insert(points, x + (if pass == 1 then b else a) * half(t))
				table.insert(points, top + (low - top) * t)
			end
		end
		p.shape(points, colour, alpha)
	end
	if green then
		strip(-1.14, 1.1, 0, ROCK[3])
	end
	strip(-1, 1, 0, ROCK[2])
	strip(-1, -0.42, 0, ROCK[1])
	strip(0.22, 1, 0, ROCK[3])
	strip(0.88, 1, 0, ROCK[4])
	if p.Far < 0.3 then
		for k = 1, 3 do -- cracks
			local t = 0.12 + 0.2 * k + 0.06 * sin(seed * k)
			local u = -0.55 + ((k * 0.618 + seed * 0.37) % 1) * 1.1
			local y = top + (low - top) * t
			p.line({ x + u * half(t), y, x + (u + 0.24) * half(t), y - w0 * 0.3 }, 0.2, ROCK[3], 0.75)
		end
	end
	if green then
		p.oval(x, top - w0 * 0.2, w0 * 1.12, w0 * 0.5, GRASS[3])
		p.oval(x - w0 * 0.03, top - w0 * 0.02, w0 * 1.08, w0 * 0.44, GRASS[2])
		p.oval(x - w0 * 0.2, top + w0 * 0.1, w0 * 0.6, w0 * 0.2, GRASS[1])
	end
	for k = 1, 12 do
		strip(-1.04, 1.04, 0.4 + 0.045 * k, rgb(0xB084DC), 0.1)
	end
end

-- A needle: fingers of rock grown together, and the ground on top of them, at y = 0, w to each side.
local function needle(p: any, rng: any, x: number, w: number, y: number, low: number)
	local seed = rng:Float(0, 9)
	pillar(p, x - w * 0.62, y - w * 0.5, low, w * 0.34, w * 0.62, seed, true)
	pillar(p, x + w * 0.66, y - w * 0.8, low, w * 0.34, w * 0.6, seed + 1, true)
	pillar(p, x + w * 0.02, y - 0.1, low, w * 0.86, w * 1.12, seed + 2, false)
	p.oval(x, y - w * 0.16, w * 1.02, w * 0.27, GRASS[3])
	p.oval(x, y - w * 0.07, w * 1.02, w * 0.24, GRASS[2])
	p.oval(x - w * 0.2, y - w * 0.02, w * 0.76, w * 0.16, GRASS[1])
	pillar(p, x - w * 0.34, y - w * 1.5, low, w * 0.3, w * 0.5, seed + 3, true)
	pillar(p, x + w * 0.4, y - w * 2.3, low, w * 0.28, w * 0.46, seed + 4, true)
end

-- A stone bridge with arches from (x0, y0) to (x1, y1), its back a little bent.
local function bridge(p: any, x0: number, y0: number, x1: number, y1: number, bays: number, deep: number)
	local function deck(t: number): number
		return y0 + (y1 - y0) * t + sin(pi * t) * (x1 - x0) * 0.07
	end
	local function side(shift: number, colour: Color3)
		local points = {}
		for k = 0, 24 do
			table.insert(points, x0 + (x1 - x0) * k / 24)
			table.insert(points, deck(k / 24) + shift)
		end
		for k = bays * 16, 0, -1 do
			local t = k / (bays * 16)
			local u = (t * bays) % 1
			local arch = math.sqrt(max(1 - ((u - 0.5) / 0.36) ^ 2, 0))
			table.insert(points, x0 + (x1 - x0) * t + shift * 0.6)
			table.insert(points, deck(t) - 0.8 - (1 - arch) * deep)
		end
		p.shape(points, colour)
	end
	side(0.35, WALL[4])
	side(0, WALL[2])
	for k = 0, 23 do
		local t = k / 24
		local xa, xb = x0 + (x1 - x0) * t, x0 + (x1 - x0) * (t + 0.6 / 24)
		p.box(xa, deck(t) - 0.1, xb, deck(t) + 0.45, WALL[1])
	end
	local points = {}
	for k = 0, 24 do
		table.insert(points, x0 + (x1 - x0) * k / 24)
		table.insert(points, deck(k / 24) - 0.12)
	end
	p.line(points, 0.3, WALL[1])
	for k = 1, bays - 1 do
		local t = k / bays
		local x, y = x0 + (x1 - x0) * t, deck(t) + 0.95
		p.glow(x, y, 1.7, FLAME, 0.7)
		p.oval(x, y, 0.3, 0.34, SHINE)
	end
end

-- A bridge of planks on ropes, hanging.
local function ropes(p: any, x0: number, y0: number, x1: number, y1: number)
	local low, high = {}, {}
	for k = 0, 16 do
		local t = k / 16
		local x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t - sin(pi * t) * (x1 - x0) * 0.13
		table.insert(low, x)
		table.insert(low, y)
		table.insert(high, x)
		table.insert(high, y + 0.95)
		if k > 0 and k < 16 then
			p.line({ x, y, x, y + 0.95 }, 0.16, INK)
		end
		if k % 5 == 3 then
			p.glow(x, y + 1.2, 1.5, FLAME, 0.7)
			p.oval(x, y + 1.15, 0.28, 0.32, SHINE)
		end
	end
	p.line(low, 0.5, INK)
	p.line(low, 0.22, rgb(0xC99AD8))
	p.line(high, 0.18, INK)
end

-- ─── Dragons ────────────────────────────────────────────────────────────────────────

-- A small one, far away, on its way home to the left. Round belly, wings like leaves, a leaf at the end of its tail.
local function flyer(c: any, az: number, el: number, size: number, far: number)
	local p = pen(c, az, el, size, far)
	local dark, half, light = rgb(0x3A2488), rgb(0x5C3FB4), rgb(0x9C64B8)
	local function wing(dx: number, lean: number, colour: Color3)
		local points = {}
		for _, q in
			{
				{ -0.22, 0.05 },
				{ -0.2, 0.5 },
				{ -0.02, 0.95 },
				{ 0.12, 1.12 },
				{ 0.5, 1.14 },
				{ 0.92, 0.98 },
				{ 0.76, 0.78 },
				{ 0.72, 0.6 },
				{ 0.52, 0.6 },
				{ 0.42, 0.34 },
				{ 0.26, 0.34 },
				{ 0.16, 0.02 },
			}
		do
			table.insert(points, q[1] + dx + q[2] * lean)
			table.insert(points, q[2])
		end
		p.shape(points, colour)
	end
	wing(-0.34, -0.1, half)
	-- Tail, belly, neck: one row of discs.
	local under = {}
	for k = 0, 40 do
		local t = k / 40
		local x = 1.18 - 1.98 * t
		local y = 0.16 * sin(t * 6.4 + 2.6) + (if t > 0.7 then (t - 0.7) * 0.9 else 0)
		local r = 0.03 + 0.23 * sin(pi * clamp((t - 0.12) / 0.76, 0, 1)) ^ 1.4 + 0.08 * smooth(0.55, 1, t)
		p.oval(x, y, r, r, dark)
		if t > 0.3 and t < 0.75 then
			table.insert(under, { x, y - r * 0.42, r * 0.5 })
		end
	end
	for _, q in under do
		p.oval(q[1], q[2], q[3], q[3], light)
	end
	p.shape({ 1.1, 0.06, 1.34, 0.34, 1.56, 0.2, 1.5, 0, 1.24, -0.12 }, dark)
	p.oval(-0.88, 0.37, 0.25, 0.23, dark)
	p.oval(-1.1, 0.29, 0.18, 0.14, dark)
	p.shape({ -0.94, 0.5, -0.66, 0.84, -0.72, 0.42 }, dark)
	p.shape({ -0.76, 0.5, -0.42, 0.66, -0.64, 0.32 }, dark)
	p.oval(-0.94, 0.41, 0.065, 0.075, SHINE)
	wing(0, 0.1, dark)
	p.line({ -0.18, 0.1, -0.12, 0.62, 0.2, 1.1, 0.62, 1.16 }, 0.07, rgb(0xB79CEE))
end

local HORN = { rgb(0xFFF0D8), rgb(0xF6C8B4), rgb(0xB57FB0) }

-- The mountain that sleeps, 40 degrees long, with a castle on its back.
local function sleeper(c: any, az: number, el: number)
	local p = pen(c, az, el, 1, 0.1)
	-- The tail, up at the end as if it dreamed of something.
	local tail = {}
	for k = 0, 60 do
		local t = k / 60
		table.insert(tail, { 12 + 9.5 * t, -1 + 1.5 * t + 6.5 * t ^ 2.6, 3.1 - 2.3 * t, ROCK })
	end
	p.chain(tail)
	p.shape({ 21.1, 6.4, 19.1, 8.4, 20.4, 11.2, 22.2, 12.6, 23.5, 10.8, 23.7, 8, 22.1, 6.4 }, ROCK[3])
	p.shape({ 21.1, 6.7, 19.6, 8.5, 20.7, 11, 22.1, 12, 22.2, 8.4 }, ROCK[1])
	-- Plates along the back, behind everything.
	for k = 0, 12 do
		local a = rad(158 - k * 11.6)
		local x, y = 1 + 14 * cos(a), -1 + 10.2 * sin(a)
		local s = 1.5 + 0.7 * sin(pi * k / 12)
		local nx, ny = cos(a), sin(a)
		p.shape({
			x - ny * s * 0.8 - nx,
			y + nx * s * 0.8 - ny,
			x + nx * s * 0.7 - ny * s * 0.35,
			y + ny * s * 0.7 + nx * s * 0.35,
			x + nx * s * 1.1 + ny * s * 0.2,
			y + ny * s * 1.1 - nx * s * 0.2,
			x + ny * s * 0.8 - nx,
			y - nx * s * 0.8 - ny,
		}, if k < 6 then rgb(0xE07AB4) else rgb(0xA8509E))
	end
	p.lump(1, -1, 14.4, 10.6, ROCK)
	local neck = {}
	for k = 0, 30 do
		local t = k / 30
		table.insert(neck, { -4 - 8 * t, 1.6 - 1.6 * t, 6.4 - 2.6 * t, ROCK })
	end
	p.chain(neck)
	for _, m in { { 9.6, 5.6, 2.6 }, { -6.8, 5.2, 2.2 }, { 11.6, 1.9, 1.6 } } do -- moss, and trees on it
		p.oval(m[1], m[2], m[3], m[3] * 0.42, GRASS[3])
		p.oval(m[1] - 0.2, m[2] + 0.2, m[3] * 0.9, m[3] * 0.34, GRASS[2])
	end
	tree(p, 9, 5.8, 1.2)
	tree(p, 11, 4.9, 0.9)
	tree(p, -6.6, 5.4, 1)
	-- The folded wing.
	p.shape({
		-3,
		5.4,
		3,
		7.6,
		9.5,
		4.8,
		13.6,
		-1.6,
		10.4,
		-0.2,
		8,
		-2.8,
		5.6,
		-0.4,
		2.6,
		-2.8,
		1.2,
		0.2,
		-2.2,
		-1,
	}, ROCK[3])
	p.shape(
		{ -2.6, 5, 3, 7, 9, 4.4, 12.4, -0.8, 10.2, 0.6, 7.8, -1.7, 5.4, 0.6, 2.7, -1.7, 1, 1.1, -1.8, 0 },
		ROCK[2]
	)
	for _, q in { { 10.2, 0.4 }, { 7.8, -1.8 }, { 5.4, 0.5 }, { 2.7, -1.8 } } do
		p.line({ 2.6, 6.6, (2.6 + q[1]) / 2 + 0.7, (6.6 + q[2]) / 2 + 0.5, q[1], q[2] }, 0.3, ROCK[1])
	end
	-- The head on the clouds as on a pillow.
	for _, h in { { -10.6, 3.6, 0.9 }, { -12.6, 4.4, 1 } } do
		local horn = {}
		for k = 0, 24 do
			local t = k / 24
			table.insert(
				horn,
				{ h[1] + 4.6 * t ^ 0.8 * h[3], h[2] + 4.2 * t ^ 1.7 * h[3], 0.95 - 0.75 * t, HORN }
			)
		end
		p.chain(horn)
	end
	p.lump(-13.6, 1.4, 5, 4.2, ROCK)
	p.lump(-18, -0.4, 4, 3, ROCK)
	p.lump(-20.2, 1.5, 1, 0.8, ROCK)
	p.oval(-20.4, 1.4, 0.34, 0.28, INK)
	local a, e = c:At(az, el, -14.7, 2.6)
	c:Arc(a, e, 1.5, 0.45, 200, 340, INK)
	p.line({ -21.6, -1.1, -19, -1.6, -16.2, -1.1, -14.6, 0.1 }, 0.36, ROCK[3])
	p.oval(-13, 0.4, 1.2, 0.8, rgb(0xF08AB0), 0.55, 0.7)
	-- What it breathes.
	for k = 0, 4 do
		p.oval(
			-22.4 - k * 0.7,
			2.2 + k * 1.35,
			0.55 + k * 0.24,
			0.5 + k * 0.2,
			rgb(0xFFE3DC),
			0.75 - k * 0.12
		)
	end
	p.oval(0.4, 9, 6.6, 1.1, GRASS[3])
	p.oval(0.2, 9.3, 6.4, 0.95, GRASS[2])
	p.oval(-1, 9.5, 4.6, 0.6, GRASS[1])
end

-- ─── Castles as they stand ──────────────────────────────────────────────────────────

-- Small ones for the distance, by number.
local function hamlet(p: any, kind: number, one: any, two: any)
	if kind == 1 then
		tower(p, { x = -1.7, y0 = 0, y1 = 4.2, w = 1.7, roof = one, high = 3.2 })
		tower(p, { x = 1.8, y0 = 0, y1 = 3, w = 1.7, roof = one, high = 2.8 })
		tower(p, { x = 0.1, y0 = 0, y1 = 6.4, w = 2.2, roof = two, high = 4.4, lit = 2, flag = GOLD })
	elseif kind == 2 then
		tower(p, { x = 1.4, y0 = 0, y1 = 5.6, w = 2, roof = one, high = 4, lit = 2 })
		tower(p, { x = -1, y0 = 0, y1 = 3.8, w = 2.6, flag = RED[2] })
		tower(p, { x = 2.7, y0 = 0, y1 = 2.4, w = 1.5, roof = two, high = 2.6 })
	else
		tower(p, { x = 0, y0 = 0, y1 = 7, w = 2, roof = two, high = 5, lit = 2 })
		wall(p, -2.6, 2.6, 0, 2.2)
		tower(p, { x = -2.7, y0 = 0, y1 = 3.2, w = 1.5, roof = one, high = 2.6 })
		tower(p, { x = 2.7, y0 = 0, y1 = 3.2, w = 1.5, roof = one, high = 2.6 })
	end
end

local function twins(c: any, rng: any)
	local p = pen(c, 0, 6, 1, 0.04)
	needle(p, rng, -10, 6, 0, -17)
	needle(p, rng, 13, 4, 1.6, -17)
	bridge(p, -4.6, 0.6, 9.6, 2.2, 4, 2.6)
	tower(p, { x = -13, y0 = 0, y1 = 6.4, w = 2.3, roof = BLUE, high = 4.4 })
	tower(p, { x = -9.4, y0 = 0, y1 = 11, w = 3.2, roof = RED, high = 6, lit = 2, flag = GOLD })
	tower(p, { x = -6.4, y0 = 0, y1 = 7.6, w = 2.4, roof = BLUE, high = 4.6, lit = 2 })
	wall(p, -14, -5.2, 0, 3.6, 0)
	gate(p, -9.6, 0, 1.9)
	tower(p, { x = -14.6, y0 = -0.3, y1 = 4.6, w = 2, flag = RED[2] })
	tower(p, { x = -4.9, y0 = -0.3, y1 = 4.4, w = 2, roof = RED, high = 3 })
	tower(p, { x = 14.4, y0 = 1.4, y1 = 6.2, w = 2, roof = RED, high = 3.6 })
	tower(p, { x = 12, y0 = 1.4, y1 = 9, w = 2.9, roof = BLUE, high = 5.4, lit = 2, flag = GOLD })
	tree(p, 16.4, 1, 1)
end

local function highest(c: any, rng: any)
	local p = pen(c, 47, 11, 1, 0)
	needle(p, rng, 0, 5, 0, -23)
	-- A stair around the rock, lanterns on it.
	for k = 0, 26 do
		local t = k / 26
		local x, y = 4.8 * sin(t * 7.4 + 1.2) * (1 + t * 0.12), -1.4 - 13 * t
		if cos(t * 7.4 + 1.2) > -0.45 then
			p.box(x - 0.6, y - 0.5, x + 0.6, y + 0.1, WALL[3])
			p.box(x - 0.6, y - 0.12, x + 0.6, y + 0.16, WALL[1])
			if k % 5 == 1 then
				p.glow(x, y + 0.9, 1.8, FLAME, 0.7)
				p.oval(x, y + 0.85, 0.3, 0.34, SHINE)
			end
		end
	end
	tower(p, { x = -2.6, y0 = 0, y1 = 7.2, w = 2, roof = PLUM, high = 4.2 })
	tower(p, { x = 2.7, y0 = 0, y1 = 5.6, w = 2, roof = PLUM, high = 3.8 })
	tower(p, { x = 0.1, y0 = 0, y1 = 12, w = 3, roof = BLUE, high = 6.4, lit = 3, flag = RED[2] })
	tower(p, { x = 1.9, y0 = 7, y1 = 9.6, w = 1.3, roof = BLUE, high = 2.6 })
	wall(p, -3.4, 3.4, 0, 2.8, 0)
	gate(p, 0, 0, 1.6)
	tower(p, { x = -3.8, y0 = -0.3, y1 = 3.7, w = 1.8, roof = BLUE, high = 3 })
	tower(p, { x = 3.8, y0 = -0.3, y1 = 3.4, w = 1.8 })
end

local function great(c: any, rng: any)
	local p = pen(c, 95, 2, 1, 0)
	needle(p, rng, -9.5, 6.4, 0, -12)
	needle(p, rng, 10, 6, -0.6, -12)
	needle(p, rng, 0, 9.5, 0.4, -12)
	-- Behind: the keep and its towers.
	tower(p, { x = -7.6, y0 = 3, y1 = 11, w = 2.6, roof = BLUE, high = 5, lit = 2 })
	tower(p, { x = 7.4, y0 = 3, y1 = 12.4, w = 2.6, roof = BLUE, high = 5, lit = 2, flag = GOLD })
	tower(p, { x = 3.2, y0 = 4, y1 = 16, w = 2.6, roof = RED, high = 6, lit = 1, flag = GOLD })
	tower(p, { x = -2.2, y0 = 4, y1 = 13.6, w = 4, roof = RED, high = 6.6, lit = 1, flag = GOLD })
	wall(p, -6.4, 6.4, 3, 8.6, 4)
	tower(p, { x = -5.2, y0 = 3, y1 = 9.6, w = 2, roof = PLUM, high = 3.8 })
	tower(p, { x = 5.4, y0 = 3, y1 = 9.6, w = 2, roof = PLUM, high = 3.8 })
	-- Before it: the outer wall and the gate.
	wall(p, -12.4, 12.4, 0, 4, 0)
	tower(p, { x = -13, y0 = -0.4, y1 = 6, w = 2.8, roof = RED, high = 4.4 })
	tower(p, { x = 13, y0 = -0.8, y1 = 5.6, w = 2.8, flag = RED[2] })
	tower(p, { x = -2.7, y0 = 0, y1 = 5.8, w = 2.2, roof = BLUE, high = 3.6 })
	tower(p, { x = 2.7, y0 = 0, y1 = 5.8, w = 2.2, roof = BLUE, high = 3.6 })
	gate(p, 0, 0, 2.4)
	window(p, -6.4, 1.5, 0.5)
	window(p, -9.6, 1.5, 0.5)
	window(p, 6.4, 1.5, 0.5)
	-- Somebody watches the moon.
	p.oval(9.3, 5.25, 0.62, 0.85, INK)
	p.oval(9.1, 6.35, 0.52, 0.46, INK)
	p.shape({ 8.62, 6.4, 8.66, 7.2, 9.05, 6.7, 9.2, 6.7, 9.56, 7.2, 9.6, 6.4 }, INK)
	p.line({ 9.8, 4.8, 10.5, 4.9, 10.75, 5.6, 10.5, 6.2 }, 0.26, INK)
	tree(p, -16, -2, 1.5)
	tree(p, 16.2, -3.2, 1.4)
	-- The waterfall under the gate.
	p.shape({ -1.5, -0.6, 1.5, -0.6, 2.1, -9, -2.1, -9 }, rgb(0xB9A8F8))
	p.shape({ -0.9, -0.5, 0.3, -0.5, 0.5, -9, -1.5, -9 }, rgb(0xF2EAFF))
	p.shape({ 0.8, -0.6, 1.1, -0.6, 1.5, -9, 1, -9 }, rgb(0xF2EAFF))
end

-- A gate that wind and water cut into the rock.
local function stonegate(c: any)
	local p = pen(c, 141, 9, 1, 0.06)
	pillar(p, -8.4, -2, -20, 3.4, 5, 2, false)
	pillar(p, 8.6, -2.6, -20, 3.2, 4.8, 5, false)
	local function span(dy: number, reach: number, colour: Color3)
		local points = {
			-reach,
			-5.4,
			-reach - 0.4,
			-2.4,
			-reach + 1.4,
			-0.3,
			reach - 1.4,
			-0.3,
			reach + 0.4,
			-2.4,
			reach,
			-6,
		}
		for k = 0, 12 do
			local a = rad(180 * k / 12)
			table.insert(points, 5.4 * cos(a))
			table.insert(points, -8.6 + dy + 5.2 * sin(a))
		end
		p.shape(points, colour)
	end
	span(0, 11.6, ROCK[3])
	span(0.8, 11.4, ROCK[2])
	p.shape({ -11.4, -3, -10, -0.4, 4, -0.4, -2, -1.9, -6.4, -3.4, -8.6, -7 }, ROCK[1])
	p.oval(0, -0.5, 11.6, 1.3, GRASS[3])
	p.oval(-0.2, -0.1, 11.3, 1.1, GRASS[2])
	p.oval(-2, 0.15, 8, 0.7, GRASS[1])
	tower(p, { x = -2.4, y0 = 0, y1 = 7.6, w = 2.4, roof = TEAL, high = 4.6, lit = 2 })
	tower(p, { x = 1.7, y0 = 0, y1 = 9.6, w = 2.8, roof = TEAL, high = 5.4, lit = 2, flag = RED[2] })
	wall(p, -6.4, 6.4, 0, 3.4, 0)
	tower(p, { x = -7, y0 = -0.3, y1 = 5, w = 2.6, roof = PLUM, high = 4 })
	tower(p, { x = 6.8, y0 = -0.3, y1 = 6, w = 2.4, flag = GOLD })
	gate(p, -0.4, 0, 1.8)
	window(p, -4, 1.3, 0.5)
	window(p, 3.6, 1.3, 0.5)
	tree(p, 9.6, -0.2, 1.2)
	tree(p, -9.8, -0.3, 1)
end

local STRIPES = { TEAL, { rgb(0xFFF6EE), rgb(0xEBDCF6), rgb(0xB49ADC) } }

local function three(c: any, rng: any)
	local p = pen(c, 186, 7, 1, 0.04)
	needle(p, rng, -14, 3.4, 2.4, -18)
	needle(p, rng, 0, 4.4, 0, -18)
	needle(p, rng, 13, 3.4, 5.4, -18)
	ropes(p, -10.8, 2.6, -4, 0.4)
	ropes(p, 4, 0.4, 9.8, 5.6)
	tower(p, { x = -12.2, y0 = 2.2, y1 = 5.4, w = 1.6, roof = RED, high = 2.6 })
	tower(p, { x = -14.4, y0 = 2.2, y1 = 9.4, w = 2.8, roof = BLUE, high = 5, lit = 2, flag = RED[2] })
	tower(p, { x = 14.4, y0 = 5.2, y1 = 9, w = 1.7, roof = BLUE, high = 2.8 })
	tower(p, { x = 12.4, y0 = 5.2, y1 = 12, w = 2.8, roof = RED, high = 5, lit = 2, flag = GOLD })
	-- The one in the middle has gone to bed.
	tower(p, { x = 2.9, y0 = 0, y1 = 3.4, w = 1.8, roof = PLUM, high = 2.8 })
	tower(p, { x = 0, y0 = 0, y1 = 7.2, w = 3.8, lit = 0 })
	gate(p, 0, 0, 1.5)
	for _, x in { -0.85, 0.85 } do
		local a, e = c:At(186, 7, x, 4.5)
		c:Arc(a, e, 0.6, 0.3, 190, 350, INK)
	end
	p.box(-2.5, 7, 2.5, 8, TEAL[3])
	local x, y = cap(p, 0, 9, 2.35, 4.8, STRIPES, 0.95)
	p.box(-2.6, 7, 2.6, 8.1, TEAL[2])
	p.box(-2.6, 7, -0.9, 8.1, TEAL[1])
	p.box(1.1, 7, 2.6, 8.1, TEAL[3])
	p.lump(x + 0.2, y - 0.5, 0.85, 0.85, { SHINE, GOLD, rgb(0xD88A3A) })
	tree(p, -3.2, -0.2, 0.9)
end

local function dragonhill(c: any)
	sleeper(c, 232, -2)
	local p = pen(c, 232, 7.2, 1, 0.06)
	tower(p, { x = -3, y0 = 0, y1 = 5.4, w = 2, roof = RED, high = 3.8 })
	tower(p, { x = 0.4, y0 = 0, y1 = 9, w = 2.8, roof = BLUE, high = 5.2, lit = 2, flag = GOLD })
	tower(p, { x = 3.2, y0 = 0, y1 = 6.4, w = 2, roof = RED, high = 3.8 })
	wall(p, -4, 4.4, 0, 2.8, 0)
	gate(p, 0.2, 0, 1.6)
	tower(p, { x = -4.4, y0 = -0.2, y1 = 3.6, w = 1.8 })
	tower(p, { x = 4.8, y0 = -0.3, y1 = 3.6, w = 1.8, flag = RED[2] })
end

local function beanstalk(c: any, rng: any)
	local LEAF = { rgb(0x86E2A4), rgb(0x36A88E), rgb(0x1E6C80) }
	local p = pen(c, 278, 0, 1, 0.03)
	local function leaf(x: number, y: number, long: number, up: number, side: number)
		-- The vein from the stalk to the tip, and how wide it is on the way; the lower half in the shade.
		local function half(k: number, colour: Color3)
			local points = {}
			for i = 0, 10 do
				local t = i / 10
				table.insert(points, x + side * long * t)
				table.insert(points, y + long * (up * sin(t * 2.2) + k * 0.34 * sin(pi * t ^ 0.8)))
			end
			for i = 9, 1, -1 do
				local t = i / 10
				table.insert(points, x + side * long * t)
				table.insert(points, y + long * up * sin(t * 2.2))
			end
			p.shape(points, colour)
		end
		half(-1, LEAF[3])
		half(1, LEAF[1])
	end
	for pass = 0, 1 do -- two stalks, one around the other
		local list = {}
		for k = 0, 120 do
			local t = k / 120
			local w = t * 13 + pass * pi
			table.insert(list, { 1.2 * sin(w) + 1.6 * sin(t * 3.4), -13 + 28 * t, 0.95 - 0.25 * t, LEAF })
		end
		p.chain(list)
	end
	for _, l in
		{
			{ -5, 3.4, 0.5, -1 },
			{ -2, 3.8, 0.3, 1 },
			{ 1.6, 3.4, 0.4, -1 },
			{ 4.6, 3.6, 0.6, 1 },
			{ 7.6, 3, 0.4, -1 },
			{ 10, 2.8, 0.3, 1 },
		}
	do
		local t = (l[1] + 13) / 28
		leaf(1.6 * sin(t * 3.4) + l[4] * 0.8, l[1], l[2], l[3], l[4])
	end
	-- The cloud it carries, and the castle that needs no rock.
	for _, m in { { -7, 14.6, 2.4 }, { 8, 14.8, 2.4 }, { -3.4, 14.2, 3 }, { 4.2, 14.2, 3 }, { 0.4, 13.6, 3 } } do
		local a, e = c:At(278, 0, m[1], m[2] - 0.6)
		mass(c, rng, a, e, m[3], FAIR, 0.04, 14, 1.2)
	end
	local q = pen(c, 278, 15.4, 1, 0)
	tower(q, { x = -3.4, y0 = 0, y1 = 5.4, w = 2.2, roof = RED, high = 4 })
	tower(q, { x = 3.6, y0 = 0, y1 = 6.4, w = 2.2, roof = RED, high = 4.2 })
	tower(q, { x = 0.2, y0 = 0, y1 = 9, w = 3.2, roof = BLUE, high = 5.6, lit = 2, flag = GOLD })
	wall(q, -5, 5.2, 0, 3, 0)
	gate(q, 0.1, 0, 1.7)
	tower(q, { x = -5.4, y0 = -0.4, y1 = 4, w = 2, flag = RED[2] })
	tower(q, { x = 5.6, y0 = -0.4, y1 = 4, w = 2, roof = PLUM, high = 3 })
	for _, x in { -6.4, -3.6, -1.2, 1.6, 4.2, 6.8 } do
		local a, e = c:At(278, 15.4, x, -0.9)
		mass(c, rng, a, e, 1.25, FAIR, 0.12, 9, 1.4)
	end
end

local function wizard(c: any, rng: any)
	local p = pen(c, 320, 6, 1, 0.02)
	needle(p, rng, 0, 5.4, 0, -17)
	needle(p, rng, 11, 2.6, -3, -17)
	ropes(p, 4.8, -0.2, 9, -2.8)
	tower(p, { x = 11, y0 = -3.2, y1 = 1.6, w = 2, roof = TEAL, high = 3.2, flag = GOLD })
	-- It leans, for it was built by somebody who looked at the stars.
	local rows = { { 0, 0, 2 }, { 0.2, 4, 1.7 }, { 0.8, 8, 1.75 }, { 1.4, 10.4, 2.6 }, { 1.6, 13.2, 2.5 } }
	for _, s in { { -1, 1, 2 }, { -1, -0.34, 1 }, { 0.4, 1, 3 } } do
		local points = {}
		for _, r in rows do
			table.insert(points, r[1] + s[2] * r[3])
			table.insert(points, r[2])
		end
		for i = #rows, 1, -1 do
			table.insert(points, rows[i][1] + s[1] * rows[i][3])
			table.insert(points, rows[i][2])
		end
		p.shape(points, WALL[s[3]])
	end
	p.shape({ -0.9, 8.6, 2.7, 8.6, 3.9, 10.4, -1.2, 10.4 }, WALL[4], 0.5)
	-- A room that hangs on its side, and a spyglass.
	tower(p, { x = -2.6, y0 = 5, y1 = 7.6, w = 2, roof = PLUM, high = 3 })
	p.shape({ -3.4, 5, -1.7, 5, -1.5, 3 }, WALL[4])
	p.line({ 3.6, 11.8, 6.4, 13.6 }, 0.9, INK)
	p.line({ 3.6, 11.9, 6.3, 13.65 }, 0.5, GOLD)
	p.line({ 5.8, 13.3, 6.6, 13.8 }, 1.15, GOLD)
	window(p, 0.5, 11.3, 0.8)
	window(p, 2.4, 11.3, 0.8)
	window(p, 0.5, 6.4, 0.6)
	window(p, 0.1, 3.6, 0.6)
	gate(p, 0, 0, 1.4)
	p.oval(1.6, 13.5, 3.8, 0.75, PLUM[3])
	p.oval(1.5, 13.75, 3.7, 0.6, PLUM[2])
	local x, y = cap(p, 1.6, 14.6, 2.3, 5.6, { PLUM }, 0.5)
	p.oval(x, y, 0.45, 0.45, GOLD)
	for _, q in { { 0.9, 14.9, 0.55 }, { 2.4, 16.2, 0.45 } } do
		local a, e = c:At(320, 6, q[1], q[2])
		c:Shape(a, e, Brushes.star(5, q[3], q[3] * 0.45), GOLD)
	end
	tree(p, -4.2, -0.3, 1.1)
	tree(p, 4, -0.2, 0.9)
end

-- ─── Down there ─────────────────────────────────────────────────────────────────────

-- { azimuth, elevation, size, lights, roofs of its castle if it has one }
local VILLAGES = {
	{ 12, -48, 7, 24, BLUE, RED },
	{ 74, -58, 8, 26, RED, PLUM },
	{ 131, -46, 6.5, 22 },
	{ 176, -62, 8, 26, RED, BLUE },
	{ 228, -49, 7, 24, TEAL, RED },
	{ 290, -60, 8, 26, BLUE, RED },
	{ 338, -72, 7, 20 },
}

local function village(c: any, rng: any, az: number, el: number, size: number, count: number)
	c:Glow(az, el, size * 1.3, size * 1.1, rgb(0x8C48A8), 0.6)
	c:Glow(az, el, size * 0.7, size * 0.55, rgb(0xE07A6A), 0.5)
	local function light(x: number, y: number, r: number)
		local a, e = c:At(az, el, x, y)
		c:Glow(a, e, r * 3.6, r * 3.6, FLAME, 0.6)
		c:Disc(a, e, r, GOLD:Lerp(SHINE, rng:Float(0, 0.8)))
	end
	-- Close together around the middle, then along a lane that winds through and out on both sides.
	local turn, bend = rng:Float(0, pi), rng:Float(0.8, 1.6) * (if rng:Float(0, 1) < 0.5 then -1 else 1)
	local lane = floor(count * 0.45)
	for i = 1, lane do
		local t = (i - 0.5) / lane * 2 - 1
		local along, off = t * size * 0.95, sin(t * 3) * bend
		light(along * cos(turn) - off * sin(turn), along * sin(turn) + off * cos(turn), rng:Float(0.2, 0.3))
	end
	for i = 1, count - lane do
		local a, r = i * 2.4 + turn, size * 0.42 * math.sqrt(i / (count - lane)) * rng:Float(0.8, 1.15)
		light(r * cos(a), r * sin(a) * 0.8, if i == 1 then 0.5 else rng:Float(0.24, 0.38))
	end
end

-- A castle from above: four walls, round roofs at the corners, a lit yard and the keep.
local function fort(c: any, az: number, el: number, size: number, one: any, two: any)
	local function roof(x: number, y: number, r: number, tones: any)
		local a, e = c:At(az, el, x, y)
		c:Disc(a, e, r * 1.18, WALL[4])
		c:Disc(a, e, r, tones[2])
		local half = {}
		for k = 0, 8 do
			local w = rad(60 + 180 * k / 8)
			table.insert(half, r * cos(w))
			table.insert(half, r * sin(w))
		end
		c:Shape(a, e, half, tones[1])
		c:Disc(a, e, max(r * 0.2, 0.2), GOLD)
	end
	c:Glow(az, el, size * 2, size * 2, FLAME, 0.55)
	local turn = az * 1.7 % 90
	local function square(half: number, colour: Color3)
		c:Shape(az, el, { -half, -half, half, -half, half, half, -half, half }, colour, 1, turn)
	end
	square(size * 0.84, WALL[4])
	square(size * 0.76, WALL[1])
	square(size * 0.56, WALL[4])
	square(size * 0.5, rgb(0xE8885C))
	c:Glow(az, el, size * 0.7, size * 0.7, GOLD, 0.8)
	for k = 0, 3 do
		local a = rad(k * 90 + 45 + turn)
		roof(size * 1.06 * cos(a), size * 1.06 * sin(a), size * 0.3, one)
	end
	roof(0, 0, size * 0.36, two)
end

-- Between the near ones: { azimuth, elevation of the ground, size }
local HALFWAY = {
	{ 26, 4, 0.95 },
	{ 70, 7, 0.9 },
	{ 119, 5, 0.95 },
	{ 163, 3, 0.9 },
	{ 208, 9, 0.85 },
	{ 256, 6, 0.9 },
	{ 299, 3, 0.9 },
	{ 341, 8, 0.9 },
}

local function free(az: number, el: number, room: number): boolean
	local x, y, z = Brushes.way(az, el)
	for _, v in VILLAGES do
		local a, b, d = Brushes.way(v[1], v[2])
		if math.deg(math.acos(clamp(x * a + y * b + z * d, -1, 1))) < v[3] * 0.8 + room then
			return false
		end
	end
	return true
end

return {
	Turn = 0.1,

	Paint = function(c: any, _look: any, rng: any)
		c:Sweep(air())
		-- The last light is not the same everywhere: gold here, rose there.
		c:Field(-6, 34, 2, function(az, el)
			local x, y, z = Brushes.way(az, el)
			local n = math.noise(x * 1.7 + 3, y * 2, z * 1.7) * 2
			local a = clamp(math.abs(n), 0, 1) * 0.3 * smooth(34, 12, el)
			if n > 0 then
				return 1, 0.76, 0.4, a
			end
			return 0.96, 0.36, 0.66, a
		end)
		stars(c, rng)
		signs(c, 60, 62, DRAGON, 1, -8)
		signs(c, 236, 66, DRAGON, 0.9, 10)
		signs(c, 330, 56, CROWN, 1, 6)
		signs(c, 190, 49, CROWN, 0.9, -8)
		signs(c, 116, 47, SWORD, 1, 20)
		signs(c, 296, 54, SWORD, 1, -24)
		falling(c, 24, 47, 15, 28)
		falling(c, 148, 56, 13, 150)
		falling(c, 254, 45, 16, 24)

		for i = 0, 11 do
			local el = 9 + (i * 7) % 16
			local warm = smooth(26, 8, el)
			ribbon(
				c,
				rng,
				i * 30 + rng:Float(-8, 8),
				el,
				rng:Float(15, 24),
				rgb(0x9A58C8):Lerp(rgb(0xE07AAE), warm),
				rgb(0xE078B4):Lerp(rgb(0xFFC48A), warm)
			)
		end

		-- ─── Far away ───────────────────────────────────────────────────────────
		for i = 0, 13 do
			heap(c, rng, i * 360 / 14 + rng:Float(-7, 7), -1.5, rng:Float(15, 26), FAR)
		end
		local COLOURS = { BLUE, RED, PLUM, TEAL }
		for i = 0, 15 do
			-- One on each side of those halfway, never behind a near one.
			local az = HALFWAY[i // 2 + 1][1] + (if i % 2 == 0 then -1 else 1) * rng:Float(6, 8.5)
			local size = rng:Float(0.5, 0.75)
			local p = pen(c, az, rng:Float(1.5, 6), size, 0.66)
			needle(p, rng, 0, 3.8, 0, -20)
			hamlet(p, i % 3 + 1, COLOURS[i % 4 + 1], COLOURS[(i + 1) % 4 + 1])
		end
		for i = 0, 17 do
			local az = i * 20 + rng:Float(-5, 5)
			mass(c, rng, az, -3.6, rng:Float(1.8, 2.8), between(FAR, ROSE, 0.3), 0.04, 12, 2)
		end

		-- ─── Halfway ────────────────────────────────────────────────────────────
		for i, m in HALFWAY do
			local p = pen(c, m[1], m[2], m[3], 0.36)
			needle(p, rng, 0, 4, 0, -18)
			hamlet(p, i % 3 + 1, COLOURS[(i + 1) % 4 + 1], COLOURS[i % 4 + 1])
			foot(c, rng, m[1], -4.5, -6, 7, 1.7, between(FAR, ROSE, 0.6))
		end
		flyer(c, 160, 25, 3.6, 0.08)
		flyer(c, 300, 23, 2.7, 0.18)

		-- ─── Near ───────────────────────────────────────────────────────────────
		twins(c, rng)
		highest(c, rng)
		great(c, rng)
		stonegate(c)
		three(c, rng)
		dragonhill(c)
		beanstalk(c, rng)
		wizard(c, rng)

		-- ─── The sea of clouds ──────────────────────────────────────────────────
		c:Ridge({
			top = Brushes.bank(rng, 46, -9, -6.4),
			low = -20,
			colour = rgb(0xE9A8D0),
			below = FAIR[2],
			fade = 9,
		})
		c:Ridge({
			top = function()
				return -17
			end,
			low = -90,
			colour = FAIR[2],
			below = rgb(0x21165F),
			fade = 26,
		})
		-- Dark hills under it.
		c:Field(-90, -34, 2, function(az, el)
			local x, y, z = Brushes.way(az, el)
			local n = Brushes.fbm(x * 3.4 + 2, y * 3.4, z * 3.4 + 6)
			return 0.24, 0.15, 0.6, clamp(n * 1.3 + 0.3, 0, 0.75) * smooth(-34, -48, el)
		end)
		for _, v in VILLAGES do
			village(c, rng, v[1], v[2], v[3], v[4])
			if v[5] then
				fort(c, v[1], v[2], 2.7, v[5], v[6])
			end
		end
		local el, size = -7, 1.7
		while el > -84 do
			local near, under = smooth(-11, -27, el), smooth(-27, -50, el)
			local tones = between(between(between(ROSE, FAIR, smooth(-9, -17, el)), SEA, near), DEEP, under)
			local long = 2.8 - 1.2 * near
			local count = max(3, floor(360 * cos(rad(el)) / (size * long * (1.85 + 0.35 * under))))
			local turn = rng:Float(0, 360)
			for i = 0, count - 1 do
				local a, e =
					c:At(turn + (i + rng:Float(-0.3, 0.3)) * 360 / count, el, 0, rng:Float(-0.5, 0.5) * size)
				local r = size * rng:Float(0.75, 1.25)
				if e > -36 or free(a, e, r * long * 0.7) then
					mass(c, rng, a, e, r, tones, 0.02, 12, long * rng:Float(0.8, 1.2))
				end
			end
			el -= size * (1.15 + 0.15 * under)
			size = min(size * 1.24, 8 - 3 * under)
		end
	end,
}
