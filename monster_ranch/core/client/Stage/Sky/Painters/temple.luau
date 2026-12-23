--!native
-- Temple of the Winds: a clear morning high over the clouds, after a storm. Azure above, gold along the horizon, clouds heaped
-- as high as mountains: a golden edge where the sun is, lavender where it is not. On them long marble temples, a stair that
-- climbs from cloud to cloud to a round temple with a golden roof, arches, lone columns, laurel. On one side the storm goes,
-- with its bolts still in it, because a small round cloud has filled its cheeks and blows it away.
--
-- Where what stands (azimuth): 0 calm, 43 to 70 stair and round temple, 103 the sun, 175 the wind, 190 to 285 the storm, its rainbow
-- beside it. From 300 over 0 to 35 nothing but blue between 15 and 70 up: the things of the world stand in front of that.
-- The light in the picture comes from the real sun (clock and latitude of the look), so this sky does not turn.

local Brushes = require(script.Parent.Parent.Brushes)

local sin, cos, rad, floor, clamp, max, min, pi =
	math.sin, math.cos, math.rad, math.floor, math.clamp, math.max, math.min, math.pi

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local SUN_AZ, SUN_EL = 103, 50

local AZURE, BLUE, PALE = rgb(0x1B63D6), rgb(0x3F8CF0), rgb(0x8CC8F6)
local HORIZON = rgb(0xFFDFA6)
-- A cloud from its edge in the sun to its cold side.
local RIM, LIT, HALF, COLD, DEEP = rgb(0xFFC95E), rgb(0xFFFBF0), rgb(0xD5D8FF), rgb(0xA9B0F6), rgb(0x8089E6)
-- Marble, and what is behind the columns.
local MARBLE, VEIN, DIM, INSIDE = rgb(0xFFFAEE), rgb(0xCFCFFA), rgb(0xA3A5EC), rgb(0x545BC0)
local GOLD, SHINE, BRONZE = rgb(0xFFC22E), rgb(0xFFEE9E), rgb(0xD9861A)
local LEAF, SHADOW, WOOD = rgb(0x5FB04A), rgb(0x2F8060), rgb(0x8C6A5E)
local INK = rgb(0x2E2A5E)

local function smooth(from: number, to: number, x: number): number
	local u = clamp((x - from) / (to - from), 0, 1)
	return u * u * (3 - 2 * u)
end

-- Where the light comes from for something at a place of the sky: to the right, up, towards us (all three together one
-- long). Its side is the true one; that it always comes from above and a little from us is a painter's freedom, or all
-- clouds under the sun would be dark. Far underfoot it is true again, where "up" turns with every step to the side.
local function light(az: number, el: number?): { number }
	local a, e, up = rad(SUN_AZ - az), rad(SUN_EL), rad(el or 0)
	local flat, high = cos(e) * cos(a), sin(e)
	local x = cos(e) * sin(a)
	local free = smooth(-70, -40, el or 0)
	local y = high * cos(up) - flat * sin(up)
	local z = -(flat * cos(up) + high * sin(up))
	y, z = y + (0.62 - y) * free, z + (0.3 - z) * free
	local long = math.sqrt(x * x + y * y + z * z)
	return { x / long, y / long, z / long }
end

-- ─── Clouds ─────────────────────────────────────────────────────────────────────────

type Tones = { Color3 } -- from the cold side to the light, and the fifth is the edge in the sun
local FAIR: Tones = { DEEP, COLD, HALF, LIT, RIM }
-- What lies below, bluer: on the way home everything of marble stands before it.
local SEA: Tones = { rgb(0x4F66DC), rgb(0x6F88F0), rgb(0x94ABFA), rgb(0xC4D2FF), rgb(0xFFCF8A) }
-- Far away: half lost in the gold and the blue behind it.
local FAR: Tones = { rgb(0xA9B8F8), rgb(0xC9CCFB), rgb(0xF3DDEB), rgb(0xFFF3D8), rgb(0xFFD084) }
local STORM: Tones = { rgb(0x211C66), rgb(0x332C90), rgb(0x4B41B8), rgb(0x7063DC), rgb(0xFFB35C) }

local function between(one: Tones, two: Tones, share: number): Tones
	local list = {}
	for i = 1, 5 do
		list[i] = one[i]:Lerp(two[i], share)
	end
	return list
end

-- One ball of a cloud. Its light: given + slope * (how much it looks to the sun), in four flat tones with clean borders.
local function ball(
	c: any,
	az: number,
	el: number,
	r: number,
	given: number,
	slope: number,
	l: { number },
	tones: Tones
)
	local soft = 0.8 / (r * c.Unit) * slope + 0.012
	local one, two, three, four = tones[1], tones[2], tones[3], tones[4]
	local r1, g1, b1, r2, g2, b2 = one.R, one.G, one.B, two.R, two.G, two.B
	local r3, g3, b3, r4, g4, b4 = three.R, three.G, three.B, four.R, four.G, four.B
	local lx, ly, lz = l[1] * slope, l[2] * slope, l[3] * slope
	c:Ball(az, el, r, function(x, y, z)
		local t = given + x * lx + y * ly + z * lz
		if t > 0.46 then
			local u = min((t - 0.46) / soft, 1)
			return r3 + (r4 - r3) * u, g3 + (g4 - g3) * u, b3 + (b4 - b3) * u
		elseif t > 0.12 then
			local u = min((t - 0.12) / soft, 1)
			return r2 + (r3 - r2) * u, g2 + (g3 - g2) * u, b2 + (b3 - b2) * u
		end
		local u = clamp((t + 0.2) / soft, 0, 1)
		return r1 + (r2 - r1) * u, g1 + (g2 - g1) * u, b1 + (b2 - b1) * u
	end)
end

-- A mass of cloud: one great ball, and on it many small ones, as on a cauliflower. They are lit as one body, and a little
-- each for itself. gift: more or less light for all of it; wide: how much wider than high.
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
	local l, long = light(az, el), wide or 1
	local list = {}
	for i = 1, count do
		-- Around the edge first, for the outline, then over the front; nothing underneath.
		local a = if i <= count * 0.55
			then rad(-25 + 230 * (i - 0.5) / (count * 0.55) + rng:Float(-7, 7))
			else rng:Float(0, 2 * pi)
		local out = if i <= count * 0.55 then rng:Float(0.86, 1) else math.sqrt(rng:Float(0, 1)) * 0.8
		local r = big * rng:Float(0.2, 0.36)
		local reach = big - r * 0.5
		table.insert(
			list,
			{ cos(a) * out * reach * long, sin(a) * out * reach, math.sqrt(max(1 - out * out, 0)) * reach, r }
		)
	end
	table.sort(list, function(p, q)
		return p[3] < q[3]
	end)
	local edge = 0.16 + big * 0.035
	local ex, ey = l[1] * edge * 1.3, max(l[2], 0.2) * edge * 1.3
	for _, p in list do
		if p[3] < big * 0.6 then
			local a, e = c:At(az, el, p[1] + ex, p[2] + ey)
			c:Disc(a, e, p[4] + edge * 0.2, tones[5])
		end
	end
	local cores = if long > 2.2
		then { 1 - long, long - 1, (1 - long) * 0.45, (long - 1) * 0.45, 0 }
		elseif long > 1.15 then { 1 - long, long - 1, 0 }
		else { 0 }
	for _, x in cores do
		local a, e = c:At(az, el, x * big * 0.8, 0)
		ball(c, a, e, big * (if x == 0 then 0.96 else 0.84), gift, 0.9, l, tones)
	end
	for _, p in list do
		local a, e = c:At(az, el, p[1], p[2])
		local given = gift + 0.62 * (p[1] / long * l[1] + p[2] * l[2] + p[3] * l[3]) / big
		ball(c, a, e, p[4], given, 0.36 + 0.62 * p[4] / big, l, tones)
	end
end

-- A cloud as high as a mountain: masses behind masses, the highest at the back.
local TOWER = {
	{ 0.02, 0.74, 0.24, 0.03 },
	{ -0.2, 0.52, 0.22, -0.03 },
	{ 0.2, 0.44, 0.23, -0.05 },
	{ -0.02, 0.36, 0.25, -0.02 },
	{ -0.36, 0.2, 0.2, -0.04 },
	{ 0.38, 0.16, 0.19, -0.04 },
	{ -0.14, 0.12, 0.23, -0.06 },
	{ 0.17, 0.08, 0.23, -0.06 },
}
local function tower(
	c: any,
	rng: any,
	az: number,
	el: number,
	wide: number,
	high: number,
	tones: Tones,
	flip: number
)
	for _, m in TOWER do
		local x, y = m[1] * wide * flip + rng:Float(-0.03, 0.03) * wide, m[2] * high
		local a, e = c:At(az, el, x, y)
		mass(c, rng, a, e, m[3] * min(wide, high * 1.3) * rng:Float(0.92, 1.1), tones, m[4] - 0.1, 20)
	end
end

-- A long low bank far away on the horizon.
local function heap(c: any, rng: any, az: number, el: number, wide: number, tones: Tones)
	for _, m in { { 0.06, 0.13, 0.17 }, { -0.24, 0.07, 0.13 }, { 0.32, 0.05, 0.12 }, { -0.02, 0.01, 0.15 } } do
		local a, e = c:At(az, el, m[1] * wide, m[2] * wide)
		mass(c, rng, a, e, m[3] * wide * rng:Float(0.85, 1.15), tones, 0.08, 11, 1.5)
	end
end

-- A cloud that floats: something can stand on it, about at el.
local function raft(c: any, rng: any, az: number, el: number, wide: number)
	for _, m in
		{
			{ -0.36, -0.13, 0.13 },
			{ 0.36, -0.13, 0.13 },
			{ -0.17, -0.12, 0.17 },
			{ 0.18, -0.12, 0.17 },
			{ 0, -0.17, 0.18 },
		}
	do
		local a, e = c:At(az, el, m[1] * wide, m[2] * wide)
		mass(c, rng, a, e, m[3] * wide, FAIR, 0.04, 14)
	end
end

-- What covers the foot of something that stands between x0 and x1, in degrees to the side.
local function foot(c: any, rng: any, az: number, el: number, x0: number, x1: number, r: number)
	local x = x0
	while x < x1 do
		local own = r * (if rng:Float(0, 1) < 0.4 then rng:Float(1.15, 1.5) else rng:Float(0.6, 0.85))
		local a, e = c:At(az, el, x, -own * rng:Float(0.55, 0.8))
		mass(c, rng, a, e, own, FAIR, 0.1, 10, 1.9)
		x += own * 1.9
	end
end

-- ─── What people built up here ──────────────────────────────────────────────────────

-- Everything stands on (az, el) and is drawn in shares of its size.
local function on(c: any, az: number, el: number, size: number, far: number)
	local function shape(points: { number }, colour: Color3)
		c:Shape(az, el, points, colour:Lerp(PALE, far * 0.45), 1, 0, size)
	end
	local function box(x0: number, y0: number, x1: number, y1: number, colour: Color3)
		shape({ x0, y0, x1, y0, x1, y1, x0, y1 }, colour)
	end
	-- A column; dark = the side away from the sun.
	local function column(x: number, y0: number, y1: number, w: number, dark: number)
		box(x - w * 0.72, y0, x + w * 0.72, y0 + w * 0.5, MARBLE)
		shape({ x - w * 0.5, y0, x + w * 0.5, y0, x + w * 0.42, y1, x - w * 0.42, y1 }, MARBLE)
		shape({
			x + dark * w * 0.08,
			y0,
			x + dark * w * 0.5,
			y0,
			x + dark * w * 0.42,
			y1,
			x + dark * w * 0.08,
			y1,
		}, VEIN)
		box(x - w * 0.8, y1 - w * 0.55, x + w * 0.8, y1, MARBLE)
		box(x - w * 0.8, y1 - w * 0.7, x + w * 0.8, y1 - w * 0.5, DIM)
	end
	return shape, box, column
end

-- A long temple, its gable to the sun, its flank in the shade.
local function hall(c: any, az: number, el: number, size: number, long: number, far: number)
	local shape, box, column = on(c, az, el, size, far)
	local s = if light(az)[1] > 0 then -1 else 1 -- the flank runs this way
	local f, e = 0.5, 0.5 + long
	-- Flank: steps, the dark hall, columns, beam, roof. It gets smaller towards its end.
	shape({ s * f, 0, s * (e + 0.06), 0.03, s * (e + 0.06), 0.13, s * f, 0.15 }, DIM)
	shape({ s * f, 0.14, s * e, 0.12, s * e, 0.6, s * f, 0.66 }, INSIDE)
	local count = floor(long * 4.4)
	for i = 1, count do
		local t = i / count
		local x, w = s * (f + (long - 0.05) * t ^ 0.94), 0.085 - 0.015 * t
		shape({ x - w / 2, 0.13, x + w / 2, 0.13, x + w * 0.42, 0.63, x - w * 0.42, 0.63 }, VEIN)
		shape({ x, 0.13, x + s * w / 2, 0.13, x + s * w * 0.42, 0.63, x, 0.63 }, DIM)
	end
	shape({ s * f, 0.62, s * (e + 0.03), 0.57, s * (e + 0.03), 0.68, s * f, 0.75 }, VEIN)
	shape({ s * f, 0.68, s * (e + 0.03), 0.62, s * (e + 0.03), 0.64, s * f, 0.71 }, GOLD)
	shape({ 0, 1.02, s * (e - 0.42), 0.9, s * (e + 0.08), 0.66, s * (f + 0.06), 0.74 }, rgb(0xE9B27A))
	for i = 1, floor(long * 5) do -- rows of tiles
		local t = i / (long * 5 + 0.5)
		local a, b = s * (e - 0.42) * t, s * (f + 0.06 + (e - f + 0.02) * t)
		shape({
			a,
			1.02 - 0.12 * t,
			a + s * 0.03,
			1.02 - 0.12 * t,
			b + s * 0.03,
			0.74 - 0.08 * t,
			b,
			0.74 - 0.08 * t,
		}, rgb(0xC98A72))
	end
	-- The front.
	box(-0.62, -0.02, 0.62, 0.05, VEIN)
	box(-0.62, 0.03, 0.62, 0.06, MARBLE)
	box(-0.57, 0.06, 0.57, 0.1, VEIN)
	box(-0.57, 0.09, 0.57, 0.12, MARBLE)
	box(-0.5, 0.12, 0.5, 0.64, INSIDE)
	box(-0.12, 0.12, 0.12, 0.5, GOLD:Lerp(BRONZE, 0.3))
	for i = 0, 5 do
		column(-0.45 + 0.18 * i, 0.12, 0.64, 0.1, s)
	end
	box(-0.54, 0.63, 0.54, 0.75, MARBLE)
	box(-0.54, 0.66, 0.54, 0.69, GOLD)
	shape({ -0.6, 0.75, 0.6, 0.75, 0, 1.04 }, MARBLE)
	shape({ -0.42, 0.785, 0.42, 0.785, 0, 0.98 }, BLUE)
	c:Disc(az, el + 0.85 * size, 0.055 * size, GOLD)
	for _, p in { { -0.58, 0.79 }, { 0.58, 0.79 }, { 0, 1.09 } } do
		local a, b = c:At(az, el, p[1] * size, p[2] * size)
		c:Disc(a, b, 0.05 * size, GOLD)
	end
end

-- The round temple at the end of the stair, with the golden roof.
local function rotunda(c: any, az: number, el: number, size: number)
	local shape, box, column = on(c, az, el, size, 0)
	local s = if light(az)[1] > 0 then -1 else 1
	local function oval(x: number, y: number, rx: number, ry: number, colour: Color3, alpha: number?)
		local a, e = c:At(az, el, x * size, y * size)
		c:Oval(a, e, rx * size, ry * size, colour, alpha)
	end
	for i = 0, 2 do
		local w, y = 0.74 - i * 0.07, i * 0.07
		oval(0, y, w, 0.09, VEIN)
		box(-w, y, w, y + 0.05, VEIN)
		oval(0, y + 0.06, w, 0.08, MARBLE)
	end
	box(-0.5, 0.2, 0.5, 0.86, INSIDE)
	oval(0, 0.24, 0.5, 0.06, INSIDE)
	c:Glow(az, el + 0.45 * size, 0.42 * size, 0.42 * size, GOLD, 0.9)
	for i = 0, 7 do
		local a = rad(180 * (i + 0.5) / 8)
		column(-cos(a) * 0.53, 0.2 - 0.05 * sin(a), 0.86, 0.1, s)
	end
	oval(0, 0.88, 0.63, 0.07, VEIN)
	box(-0.63, 0.88, 0.63, 0.98, MARBLE)
	shape({ s * 0.2, 0.88, s * 0.63, 0.88, s * 0.63, 0.98, s * 0.2, 0.98 }, VEIN)
	box(-0.63, 0.91, 0.63, 0.94, GOLD)
	-- The roof: a bowl of gold upside down.
	local function cap(from: number, to: number, colour: Color3, high: number)
		local points = {}
		for k = 0, 16 do
			local a = rad(180 - 180 * k / 16)
			table.insert(points, clamp(cos(a), from, to) * 0.66)
			table.insert(points, 0.98 + sin(math.acos(clamp(cos(a), from, to))) * high)
		end
		table.insert(points, to * 0.66)
		table.insert(points, 0.98)
		table.insert(points, from * 0.66)
		table.insert(points, 0.98)
		shape(points, colour)
	end
	cap(-1, 1, GOLD, 0.5)
	cap(if s > 0 then 0.35 else -1, if s > 0 then 1 else -0.35, BRONZE, 0.5)
	for k = -2, 2 do
		local points = {}
		for i = 0, 8 do
			local a = rad(90 * i / 8)
			local x, y = c:At(az, el, k * 0.24 * cos(a) * size, (0.98 + 0.5 * sin(a)) * size)
			table.insert(points, x)
			table.insert(points, y)
		end
		c:Line(points, 0.022 * size, BRONZE:Lerp(GOLD, 0.2))
	end
	oval(-s * 0.3, 1.24, 0.13, 0.08, SHINE)
	box(-0.05, 1.46, 0.05, 1.56, GOLD)
	oval(0, 1.62, 0.09, 0.09, GOLD)
	oval(-s * 0.03, 1.65, 0.035, 0.035, SHINE)
end

-- One flight of the stair, from below (x0, y0, w0) to above.
local function flight(c: any, az: number, el: number, from: { number }, to: { number }, steps: number)
	local lx = light(az)[1]
	for i = steps, 0, -1 do
		local t = i / steps
		local x, y, w =
			from[1] + (to[1] - from[1]) * t, from[2] + (to[2] - from[2]) * t, from[3] + (to[3] - from[3]) * t
		local h = (to[2] - from[2]) / steps
		-- The stone below it, the front of the step, the step.
		c:Shape(az, el, { x - w, y - h * 4, x + w, y - h * 4, x + w, y, x - w, y }, DIM)
		c:Shape(az, el, { x - w, y - h, x + w, y - h, x + w, y, x - w, y }, VEIN)
		c:Shape(az, el, { x - w, y - h * 0.5, x + w, y - h * 0.5, x + w, y, x - w, y }, MARBLE)
		if i % 6 == 0 then
			for side = -1, 1, 2 do
				local px = x + side * w
				c:Shape(az, el, {
					px - w * 0.09,
					y - h,
					px + w * 0.09,
					y - h,
					px + w * 0.09,
					y + w * 0.32,
					px - w * 0.09,
					y + w * 0.32,
				}, if side * lx > 0 then MARBLE else VEIN)
				local a, e = c:At(az, el, px, y + w * 0.4)
				c:Disc(a, e, w * 0.13, GOLD)
			end
		end
	end
end

-- A row of arches from cloud to cloud.
local function arches(c: any, az: number, el: number, size: number, count: number, far: number)
	for i = 0, count - 1 do
		local a = az + i * size * 0.98
		local shape = on(c, a, el, size, far)
		local bay = { -0.5, -0.4, -0.5, 1.1, 0.5, 1.1, 0.5, -0.4, 0.33, -0.4, 0.33, 0.45 }
		local deep = { 0.33, -0.4, 0.24, -0.4, 0.24, 0.45 }
		for k = 0, 10 do
			local w = rad(180 * k / 10)
			table.insert(bay, cos(w) * 0.33)
			table.insert(bay, 0.45 + sin(w) * 0.36)
		end
		for k = 0, 10 do -- how thick the arch is
			local w = rad(180 * k / 10)
			table.insert(deep, -0.09 * (1 - k / 10) + cos(w) * 0.33)
			table.insert(deep, 0.45 + sin(w) * 0.3)
		end
		for k = 10, 0, -1 do
			local w = rad(180 * k / 10)
			table.insert(deep, cos(w) * 0.33)
			table.insert(deep, 0.45 + sin(w) * 0.36)
		end
		for _, v in { -0.33, 0.45, -0.33, -0.4 } do
			table.insert(bay, v)
		end
		shape(deep, DIM)
		shape(bay, MARBLE)
		shape({ -0.5, 0.92, 0.5, 0.92, 0.5, 0.98, -0.5, 0.98 }, VEIN)
		shape({ -0.52, 1.08, 0.52, 1.08, 0.52, 1.18, -0.52, 1.18 }, MARBLE)
		shape({ 0.37, -0.4, 0.5, -0.4, 0.5, 0.92, 0.37, 0.92 }, VEIN)
	end
end

-- A column that carries nothing. broken = it does not even end well.
local function lone(c: any, az: number, el: number, size: number, broken: boolean, far: number)
	local shape, box, column = on(c, az, el, size, far)
	local s = if light(az)[1] > 0 then -1 else 1
	box(-0.2, -0.05, 0.2, 0.06, VEIN)
	if broken then
		shape({ -0.11, 0, 0.11, 0, 0.1, 0.72, 0.03, 0.62, -0.04, 0.78, -0.1, 0.68 }, MARBLE)
		shape(
			if s > 0
				then { 0.02, 0, 0.11, 0, 0.1, 0.72, 0.03, 0.62 }
				else { -0.02, 0, -0.11, 0, -0.1, 0.68, -0.04, 0.78 },
			VEIN
		)
	else
		column(0, 0.05, 1.05, 0.2, s)
		box(-0.18, 1.04, 0.18, 1.1, GOLD)
	end
end

local function laurel(c: any, az: number, el: number, size: number, far: number)
	local lx = light(az)[1]
	local function ball(x: number, y: number, r: number, colour: Color3)
		local a, e = c:At(az, el, x * size, y * size)
		c:Disc(a, e, r * size, colour:Lerp(PALE, far * 0.4))
	end
	local a, e = c:At(az, el, 0, size * 0.5)
	c:Line({ az, el, a, e }, size * 0.13, WOOD)
	local balls = {
		{ -0.27, 0.62, 0.27 },
		{ 0.27, 0.6, 0.27 },
		{ 0, 0.72, 0.33 },
		{ -0.12, 1, 0.26 },
		{ 0.14, 0.95, 0.25 },
	}
	for _, b in balls do
		ball(b[1], b[2], b[3], SHADOW)
	end
	for _, b in balls do
		ball(b[1] + lx * 0.05, b[2] + 0.05, b[3] * 0.82, LEAF)
	end
	for _, b in balls do
		ball(b[1] + lx * 0.1, b[2] + 0.1, b[3] * 0.4, rgb(0xA8DB5C))
	end
end

-- ─── Weather ────────────────────────────────────────────────────────────────────────

local BOLT = { 0.16, 1, -0.34, 0.02, -0.02, 0.06, -0.2, -1, 0.36, 0.26, 0.06, 0.24, 0.42, 1 }

-- A thing of gold, not a flash.
local function bolt(c: any, az: number, el: number, size: number, turn: number)
	c:Glow(az, el, size * 0.95, size * 1.3, rgb(0xC58BFF), 0.6)
	local fat = {}
	for i = 1, #BOLT, 2 do
		local x, y = BOLT[i] - 0.03, BOLT[i + 1]
		fat[i], fat[i + 1] = x * 1.22 + 0.03, y * 1.1
	end
	c:Shape(az, el, fat, rgb(0x241B66), 1, turn, size)
	c:Shape(az, el, BOLT, GOLD, 1, turn, size)
	c:Shape(az, el, { 0.29, 1, 0.42, 1, 0.06, 0.24, -0.07, 0.22 }, BRONZE, 1, turn, size)
	c:Shape(az, el, { 0.36, 0.26, 0.2, 0.25, -0.12, -0.55, -0.2, -1 }, BRONZE, 1, turn, size)
	c:Shape(az, el, { 0.16, 1, 0.22, 1, -0.25, 0.05, -0.34, 0.02 }, SHINE, 1, turn, size)
end

-- A breath of wind: a line that swells, runs out and rolls itself up.
local function breath(
	c: any,
	az: number,
	el: number,
	long: number,
	bend: number,
	curl: number,
	thick: number,
	colour: Color3,
	alpha: number
)
	local spine = {}
	for k = 0, 16 do
		local t = k / 16
		table.insert(spine, { long * t, bend * sin(t * pi * 1.5) })
	end
	local last = spine[#spine]
	local r0 = math.abs(curl)
	local up = if curl > 0 then 1 else -1
	for k = 1, 26 do
		local t = k / 26
		local a = -pi / 2 + t * pi * 2.6
		local r = r0 * (1 - 0.72 * t)
		table.insert(spine, { last[1] + cos(a) * r, last[2] + up * (r0 + sin(a) * r - r0 * 0.0) })
	end
	local points, back = {}, {}
	local n = #spine
	for i, p in spine do
		local q, o = spine[min(i + 1, n)], spine[max(i - 1, 1)]
		local dx, dy = q[1] - o[1], q[2] - o[2]
		local d = max(math.sqrt(dx * dx + dy * dy), 1e-6)
		local w = thick * (0.15 + 0.85 * sin(pi * min((i - 1) / (n - 1) * 0.9 + 0.08, 1)))
		table.insert(points, p[1] - dy / d * w)
		table.insert(points, p[2] + dx / d * w)
		table.insert(back, { p[1] + dy / d * w, p[2] - dx / d * w })
	end
	for i = n, 1, -1 do
		table.insert(points, back[i][1])
		table.insert(points, back[i][2])
	end
	c:Shape(az, el, points, colour, alpha)
end

-- The small cloud that did it. It blows to the right.
local function wind(c: any, az: number, el: number, size: number)
	local function ball(
		x: number,
		y: number,
		rx: number,
		ry: number,
		colour: Color3,
		alpha: number?,
		soft: number?,
		turn: number?
	)
		local a, e = c:At(az, el, x * size, y * size)
		c:Oval(a, e, rx * size, ry * size, colour, alpha, soft, turn)
	end
	local body = {
		{ -0.78, -0.12, 0.42 },
		{ -0.62, 0.42, 0.44 },
		{ -0.12, 0.72, 0.46 },
		{ 0.4, 0.5, 0.4 },
		{ -0.5, -0.52, 0.36 },
		{ 0.02, -0.6, 0.36 },
		{ 0, 0, 0.8 },
	}
	for _, b in body do
		ball(b[1] - 0.05, b[2] + 0.05, b[3] + 0.02, b[3] + 0.02, RIM)
	end
	for _, b in body do
		ball(b[1], b[2], b[3], b[3], COLD)
	end
	for _, b in body do
		ball(b[1] - 0.05, b[2] + 0.07, b[3] * 0.93, b[3] * 0.92, HALF)
	end
	for _, b in body do
		if b[2] > -0.3 then
			ball(b[1] - 0.09, b[2] + 0.13, b[3] * 0.84, b[3] * 0.82, LIT)
		end
	end
	ball(0.12, -0.06, 0.62, 0.6, LIT)
	-- Cheeks full of air, the mouth between them.
	ball(-0.17, -0.24, 0.37, 0.35, HALF)
	ball(-0.18, -0.21, 0.35, 0.33, rgb(0xFFF3EE))
	ball(-0.2, -0.2, 0.2, 0.17, rgb(0xFF9FB4), 0.9, 0.6)
	ball(0.56, -0.18, 0.27, 0.29, HALF)
	ball(0.55, -0.15, 0.25, 0.27, rgb(0xFFF3EE))
	ball(0.58, -0.14, 0.15, 0.14, rgb(0xFF9FB4), 0.9, 0.6)
	ball(0.29, -0.3, 0.13, 0.15, rgb(0xF08FAE))
	ball(0.31, -0.3, 0.075, 0.095, INK)
	-- Eyes that mean it.
	for _, x in { 0.06, 0.52 } do
		ball(x, 0.2, 0.085, 0.13, INK)
		ball(x - 0.025, 0.25, 0.035, 0.045, Color3.new(1, 1, 1))
	end
	for _, x in { 0.05, 0.53 } do
		local a, e = c:At(az, el, x * size, 0.3 * size)
		c:Arc(a, e, 0.19 * size, 0.06 * size, 50, 125, INK)
	end
end

return {
	Turn = 0,

	Paint = function(c: any, _: any, rng: any)
		c:Sweep({
			{ -90, rgb(0x6F86EA) },
			{ -12, rgb(0xFFE9C4) },
			{ -2, rgb(0xFFCF85) },
			{ 3, HORIZON },
			{ 8.5, rgb(0xD9EBFF) },
			{ 16, rgb(0x74BAF9) },
			{ 29, BLUE },
			{ 50, AZURE },
			{ 90, AZURE },
		})
		do
			local sx, sy, sz = Brushes.way(SUN_AZ, SUN_EL)
			c:Field(4, 90, 1.4, function(az, el)
				local x, y, z = Brushes.way(az, el)
				local off = math.deg(math.acos(clamp(x * sx + y * sy + z * sz, -1, 1)))
				if off > 46 then
					return 0.45, 0.76, 1, 0
				end
				-- By way of a pale blue to white, or it turns grey.
				local pale, white = smooth(34, 9, off), smooth(13, 3, off)
				return 0.4 + 0.32 * pale + 0.28 * white,
					0.72 + 0.2 * pale + 0.06 * white,
					1 - 0.12 * white,
					0.62 * (1 - off / 46) ^ 1.3 + 0.36 * white
			end)
		end
		c:Glow(SUN_AZ, 1, 75, 19, rgb(0xFFC860), 0.8)

		-- ─── The rainbow, and the storm that leaves ─────────────────────────────
		local BANDS =
			{ rgb(0xFF5A6E), rgb(0xFF9F45), rgb(0xFFE05A), rgb(0x6FDC7C), rgb(0x4FC3FF), rgb(0x9A7BFF) }
		for i, colour in BANDS do -- it comes out from behind the highest cloud
			c:Arc(250, -8, 47.6 - i * 1.25, 1.3, 100, -4, colour, 0.88)
		end
		tower(c, rng, 212, -5, 44, 38, STORM, 1)
		tower(c, rng, 264, -5, 38, 29, STORM, -1)
		tower(c, rng, 238, -6, 50, 44, STORM, -1)
		bolt(c, 213, 14, 8, 8)
		bolt(c, 238, 17, 10, -6)
		bolt(c, 262, 11, 7, 10)

		-- ─── Clouds as high as mountains ────────────────────────────────────────
		for i = 0, 11 do
			heap(c, rng, i * 30 + rng:Float(-8, 8), 0.5, rng:Float(15, 30), FAR)
		end
		tower(c, rng, 142, -7, 48, 54, FAIR, 1)
		tower(c, rng, 88, -7, 34, 25, FAIR, 1)
		tower(c, rng, 182, -7, 32, 17, FAIR, 1)
		tower(c, rng, 338, -6, 40, 13, FAIR, 1)
		tower(c, rng, 14, -6, 30, 11, FAIR, -1)

		-- ─── The stair, from cloud to cloud ─────────────────────────────────────
		raft(c, rng, 64, 27, 22)
		rotunda(c, 64, 26, 9)
		flight(c, 54, 14, { -8, 0, 1.9 }, { 8, 12.6, 1.4 }, 26)
		raft(c, rng, 43, 13.5, 15)
		flight(c, 54, 3, { 9, 0, 2.5 }, { -8, 11, 1.9 }, 22)
		raft(c, rng, 66, 3, 18)
		flight(c, 54, -6, { -8, 0, 3.3 }, { 9, 9, 2.5 }, 18)

		-- ─── Temples ────────────────────────────────────────────────────────────
		hall(c, 139, 22, 10, 1.4, 0)
		foot(c, rng, 139, 22, -6, 18, 1.9)
		hall(c, 92, 12, 7, 1.6, 0)
		foot(c, rng, 92, 12, -13, 4, 1.4)
		hall(c, 343, 4, 9.5, 1.8, 0.08)
		foot(c, rng, 343, 4, -20, 6, 1.8)
		hall(c, 122, 6, 6, 1.3, 0.1)
		foot(c, rng, 122, 6, -4, 10, 1.3)
		arches(c, 304, 1, 5, 5, 0.12)
		foot(c, rng, 304, -0.5, -3, 23, 1.8)
		lone(c, 6, 3, 10, false, 0)
		lone(c, 10, 2.5, 9, false, 0)
		lone(c, 14, 2, 8, true, 0)
		laurel(c, 21, 1.5, 6.5, 0)
		foot(c, rng, 14, 2.4, -10, 9, 1.8)
		laurel(c, 108, 1, 5.5, 0)
		foot(c, rng, 108, 1.4, -3, 3, 1.7)
		laurel(c, 78, 5, 5, 0)
		foot(c, rng, 78, 5.2, -2, 2, 1.2)

		wind(c, 175, 28, 10)
		breath(c, 179.5, 25, 17, 1.8, 3, 0.85, LIT, 0.95)
		breath(c, 179.5, 24, 12, -1.6, -2.4, 0.6, LIT, 0.9)

		-- High up it only draws lines.
		for _, b in
			{
				{ 118, 72, 26, 1.6, 2.4 },
				{ 196, 60, 30, -2, -2.6 },
				{ 226, 68, 22, 1.4, 2 },
				{ 252, 57, 20, 1.5, 2.2 },
			}
		do
			breath(c, b[1], b[2], b[3], b[4], b[5], 0.35, PALE, 0.75)
		end

		-- ─── Underneath: clouds down to the feet, the near ones larger ───────────
		c:Ridge({
			top = Brushes.bank(rng, 46, -4.5, -2.6),
			low = -14,
			colour = rgb(0xFFE3C6),
			below = COLD,
			fade = 9,
		})
		c:Ridge({
			top = function()
				return -13
			end,
			low = -90,
			colour = COLD,
			below = rgb(0x5F7BE8),
			fade = 34,
		})
		do
			local el, size = -4.4, 1.5
			while el > -88 do
				-- Those far away are long banks in the gold, those below us single heaps.
				local near = smooth(-4, -24, el)
				local tones, long = between(FAR, SEA, near), 3.4 - 1.9 * near
				local count = max(3, floor(360 * cos(rad(el)) / (size * long * 1.85)))
				local turn = rng:Float(0, 360)
				for i = 0, count - 1 do
					local a, e = c:At(
						turn + (i + rng:Float(-0.3, 0.3)) * 360 / count,
						el,
						0,
						rng:Float(-0.5, 0.5) * size
					)
					local r = size * rng:Float(0.75, 1.25)
					mass(
						c,
						rng,
						a,
						e,
						r,
						tones,
						0.02 + 0.08 * smooth(-40, -70, el),
						11,
						long * rng:Float(0.8, 1.2)
					)
				end
				el -= size * 1.15
				size = min(size * 1.27, 12)
			end
		end
	end,
}
