--!native
-- Lost Halls: no sky at all, but the inside of a building without end. One stands in the middle of a hall as wide as a town: under
-- it a pool, over it a ceiling with rows of lamps. To one side opening behind opening, to the other pillars behind pillars, each
-- paler, until all drowns in butter-coloured haze.
--
-- Everything is a real room and drawn from afar to near. A place is told by a wall one looks at: `base` is the azimuth
-- straight ahead, t how far to the right, y how far up, z how far away. The wall across is 1 away.
--
-- Where what stands (azimuth): 77 opening behind opening, 116 an opening, 134 the door to the sky, 167 the great opening, 195 the hall of the sock,
-- 225 the stair into the ceiling, 257 pillars without end. From 300 over 0 to 35 a pale wall, three pale openings and one row of lamps: the things of the
-- world stand in front of that. The light comes from the lamps, so this sky does not turn.

local sin, cos, rad, deg, abs, sqrt, floor, ceil, clamp, max, min, exp, noise =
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
	math.exp,
	math.noise

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

-- The four sides of the hall.
local QUIET, OPEN, BUSY, LONG = 347, 77, 167, 257
local POOL, EDGE, ROOF = -0.14, -0.115, 0.95 -- the water, its cream edge and the ceiling, seen from the eye

local HAZE, PALE = rgb(0xFFF3C8), rgb(0xFFD976) -- PALE is deep enough for cream doors to stand out before it
-- Wallpaper: what faces us, what we see from the side, and the undersides.
local PAPER, STRIPE, SIGN = rgb(0xFFE173), rgb(0xFFD95F), rgb(0xFFEB9A)
local SIDE, SIDELONG = rgb(0xFBC552), rgb(0xF6B947)
local UNDER, DEEP = rgb(0xF2A73C), rgb(0xD9822B)
local CREAM, WARM = rgb(0xFFF6DA), rgb(0xFFDD9C)
local CEILING, JOINT = rgb(0xFFDF82), rgb(0xFFCB62)
local LAMP = rgb(0xFFFDF2)
local WELL, TILE = rgb(0x1A8F98), rgb(0x9ADFD4)
local RASPBERRY, WINE, INK = rgb(0xF0437A), rgb(0xC22A5C), rgb(0x5A3420)
local WHITE = Color3.new(1, 1, 1)

local function smooth(from: number, to: number, x: number): number
	local u = clamp((x - from) / (to - from), 0, 1)
	return u * u * (3 - 2 * u)
end

-- How quiet it has to be there, 0 to 1.
local function calm(az: number): number
	return smooth(68, 50, abs((az - 347.5 + 180) % 360 - 180))
end

-- A colour as it looks from here: the further, the more haze.
local function far(colour: Color3, base: number, t: number, z: number): Color3
	local away = sqrt(t * t + z * z)
	local seen = colour:Lerp(HAZE, 1 - exp(-0.17 * max(away - 1, 0)))
	local quiet = calm(base + deg(math.atan2(t, z)))
	return if quiet > 0 then seen:Lerp(PALE, (0.7 + 0.95 * max(0.75 - seen.G, 0)) * quiet) else seen
end

-- A flat piece with corners { t, y, z, ... }. Straight edges are bows on this picture, so they are walked.
local function piece(c: any, base: number, corners: { number }, colour: Color3, alpha: number?)
	local points = {}
	local count = #corners
	local last: number? = nil
	for i = 1, count, 3 do
		local j = i % count + 3
		j = if j > count then 1 else j
		local t0, y0, z0, t1, y1, z1 =
			corners[i], corners[i + 1], corners[i + 2], corners[j], corners[j + 1], corners[j + 2]
		local a0, a1 = deg(math.atan2(t0, z0)), deg(math.atan2(t1, z1))
		local turn = abs((a1 - a0 + 180) % 360 - 180)
		local steps = clamp(ceil(turn / 5), 1, 24)
		for k = 0, steps - 1 do
			local u = k / steps
			local t, y, z = t0 + (t1 - t0) * u, y0 + (y1 - y0) * u, z0 + (z1 - z0) * u
			local a = deg(math.atan2(t, z))
			if last then
				a = last + (a - last + 180) % 360 - 180
			end
			last = a
			table.insert(points, base + a)
			table.insert(points, deg(math.atan2(y, sqrt(t * t + z * z))))
		end
	end
	c:Fill(points, colour, alpha)
end

local function face(
	c: any,
	base: number,
	t0: number,
	t1: number,
	y0: number,
	y1: number,
	z: number,
	colour: Color3,
	alpha: number?
)
	piece(c, base, { t0, y0, z, t1, y0, z, t1, y1, z, t0, y1, z }, colour, alpha)
end

local function level(
	c: any,
	base: number,
	t0: number,
	t1: number,
	y: number,
	z0: number,
	z1: number,
	colour: Color3,
	alpha: number?
)
	piece(c, base, { t0, y, z0, t1, y, z0, t1, y, z1, t0, y, z1 }, colour, alpha)
end

local function flank(
	c: any,
	base: number,
	t: number,
	y0: number,
	y1: number,
	z0: number,
	z1: number,
	colour: Color3,
	alpha: number?
)
	piece(c, base, { t, y0, z0, t, y0, z1, t, y1, z1, t, y1, z0 }, colour, alpha)
end

-- A lamp in a ceiling, long towards the depth, with the light around it.
local function lamp(c: any, base: number, t: number, y: number, z: number, wide: number, long: number)
	local flat = sqrt(t * t + z * z)
	local away = sqrt(flat * flat + y * y)
	local clear = exp(-0.12 * max(flat - 1, 0))
	local size = deg((long + 0.13) / away)
	c:Glow(base + deg(math.atan2(t, z)), deg(math.atan2(y, flat)), size * 1.25, size, LAMP, 0.95 * clear)
	local e = 0.009
	level(c, base, t - wide - e, t + wide + e, y, z - long - e, z + long + e, far(rgb(0xFFD27A), base, t, z))
	level(c, base, t - wide, t + wide, y, z - long, z + long, LAMP)
end

-- ─── Walls ──────────────────────────────────────────────────────────────────────────

type Hole = { number } -- from, to, upper edge

-- A wall across, papered, with holes down to the floor. step: how wide a stripe is.
local function wall(
	c: any,
	base: number,
	t0: number,
	t1: number,
	low: number,
	top: number,
	z: number,
	step: number,
	holes: { Hole },
	signs: boolean
)
	local t, k = t0, 0
	while t < t1 - 0.0001 do
		-- Far to the side the stripes are thin anyway: fewer of them, or they shimmer.
		local to = min(t + step * (1 + max(abs(t) - 1.6, 0) * 0.8), t1)
		local foot = low
		for _, hole in holes do
			if t > hole[1] - 0.001 and t < hole[2] - 0.001 then
				foot, to = hole[3], min(to, hole[2])
			elseif t < hole[1] then
				to = min(to, hole[1])
			end
		end
		local mid = (t + to) / 2
		face(
			c,
			base,
			t,
			min(to + 0.005, t1),
			foot,
			top,
			z,
			far(if k % 2 == 0 then PAPER else STRIPE, base, mid, z)
		)
		if signs and k % 2 == 0 and abs(mid) < 2.2 and to - t > step * 0.8 then
			local colour = far(SIGN, base, mid, z)
			local w, h = step * 0.2, step * 0.36
			local y = low + 0.14 + (k // 2 % 2) * 0.06
			while y < top - 0.1 do
				if y - h > foot + 0.04 then
					piece(c, base, { mid - w, y, z, mid, y - h, z, mid + w, y, z, mid, y + h, z }, colour)
				end
				y += 0.12
			end
		end
		k += 1
		t = to
	end
	-- Skirting board and cornice.
	local h = min(0.05, (top - low) * 0.06)
	local from = t0
	local function board(a: number, b: number)
		if b - a > 0.001 then
			local cuts = max(1, ceil((b - a) / 0.5))
			for i = 0, cuts - 1 do
				local p, q = a + (b - a) * i / cuts, a + (b - a) * (i + 1) / cuts
				local mid = (p + q) / 2
				face(c, base, p, q, low, low + h, z, far(CREAM, base, mid, z))
				face(c, base, p, q, low + h, low + h * 1.22, z, far(UNDER, base, mid, z), 0.45)
			end
		end
	end
	for _, hole in holes do
		board(from, hole[1])
		from = hole[2]
	end
	board(from, t1)
	local cuts = max(1, ceil((t1 - t0) / 0.5))
	for i = 0, cuts - 1 do
		local p, q = t0 + (t1 - t0) * i / cuts, t0 + (t1 - t0) * (i + 1) / cuts
		local mid = (p + q) / 2
		face(c, base, p, q, top - h, top, z, far(CREAM, base, mid, z))
		face(c, base, p, q, top - h * 1.7, top - h, z, far(UNDER, base, mid, z), 0.4)
	end
end

-- How thick a wall is, seen through its hole: before the wall itself.
local function reveal(c: any, base: number, hole: Hole, low: number, z: number, thick: number)
	local a, b, top = hole[1], hole[2], hole[3]
	flank(c, base, a, low, top, z, z + thick, far(UNDER, base, a, z))
	flank(c, base, b, low, top, z, z + thick, far(UNDER, base, b, z))
	level(c, base, a, b, top, z, z + thick, far(DEEP, base, (a + b) / 2, z):Lerp(UNDER, 0.4))
end

-- The cream frame around a hole.
local function frame(c: any, base: number, hole: Hole, low: number, z: number, w: number)
	local a, b, top = hole[1], hole[2], hole[3]
	local cream, warm = far(CREAM, base, (a + b) / 2, z), far(WARM, base, (a + b) / 2, z)
	local e = w * 0.2
	face(c, base, a - w - e, b + w + e, top + w, top + w + e, z, warm)
	for _, side in { { a - w - e, a - w }, { b + w, b + w + e } } do
		face(c, base, side[1], side[2], low, top + w + e, z, warm)
	end
	face(c, base, a - w, a, low, top + w, z, cream)
	face(c, base, b, b + w, low, top + w, z, cream)
	face(c, base, a, b, top, top + w, z, cream)
	face(c, base, a, b, top, top + w * 0.22, z, warm)
end

type Room = {
	z: number, -- where it begins: the wall in front of it
	hole: Hole, -- the opening in that wall
	l: number, -- the room behind: left, right, ceiling
	r: number,
	roof: number,
	lamps: { number }?, -- rows of lamps: t
	doors: { { number } }?, -- openings in its flanks: side, from z, to z, upper edge
	dark: number?,
}

-- Rooms behind rooms, seen through the first hole. The wall with that hole is painted by whoever calls.
local function rooms(c: any, base: number, low: number, list: { Room }, last: number, ground: Color3?)
	local final = list[#list]
	face(c, base, final.l, final.r, low, final.roof, last, far(HAZE, base, 0, last))
	for i = #list, 1, -1 do
		local room = list[i]
		local z0, z1 = room.z, if list[i + 1] then list[i + 1].z else last
		local dark = room.dark or 0
		local function tone(colour: Color3, t: number, z: number): Color3
			return far(colour:Lerp(DEEP, 0.72 * dark), base, t, z)
		end
		local cuts = max(2, floor((z1 - z0) / (0.1 * z0) + 0.5))
		if ground then -- all of it once, or the water shines through between the slices
			level(c, base, room.l, room.r, low, z0, z1, tone(ground, 0, (z0 + z1) / 2))
		end
		for k = cuts, 1, -1 do
			local p, q = z0 + (z1 - z0) * (k - 1) / cuts, z0 + (z1 - z0) * k / cuts
			local mid = (p + q) / 2
			q += 0.012 * q -- a little under the next one, or what is behind shines through
			level(c, base, room.l, room.r, room.roof, p, q, tone(CEILING, 0, mid))
			if ground then
				level(c, base, room.l, room.r, low, p, q, tone(ground, 0, mid))
			end
			for _, t in { room.l, room.r } do
				flank(c, base, t, low, room.roof, p, q, tone(if k % 2 == 0 then SIDE else SIDELONG, t, mid))
				flank(c, base, t, low, low + 0.04, p, q, tone(CREAM, t, mid))
				flank(c, base, t, room.roof - 0.03, room.roof, p, q, tone(CREAM, t, mid))
			end
		end
		for _, door in room.doors or {} do
			local t = if door[1] < 0 then room.l else room.r
			local mid = (door[2] + door[3]) / 2
			flank(c, base, t, low, door[4] + 0.03, door[2] - 0.03, door[3] + 0.03, tone(CREAM, t, mid))
			flank(c, base, t, low, door[4], door[2], door[3], tone(PAPER, t, mid + 1))
			flank(c, base, t, low, door[4], door[3] - (door[3] - door[2]) * 0.3, door[3], tone(UNDER, t, mid))
		end
		for _, t in room.lamps or {} do
			local z = z1 - 0.3
			while z > z0 + 0.15 do
				lamp(c, base, t, room.roof - 0.002, z, 0.045, 0.1)
				z -= 0.45
			end
		end
		if i > 1 then
			local before = list[i - 1]
			reveal(c, base, room.hole, low, z0, 0.1)
			wall(c, base, before.l, before.r, low, before.roof, z0, 0.08, { room.hole }, false)
			frame(c, base, room.hole, low, z0, 0.035)
			if before.dark then
				face(c, base, before.l, before.r, low, before.roof, z0, DEEP, 0.5 * before.dark)
			end
		end
	end
	reveal(c, base, list[1].hole, low, list[1].z, 0.09)
end

-- A square pillar in the pool.
local function pillar(c: any, base: number, t: number, z: number, w: number)
	local s = if t > 0 then -1 else 1 -- the flank that is seen
	local x = t + s * w
	flank(c, base, x, POOL, ROOF, z - w, z + w, far(UNDER, base, t, z))
	face(c, base, t - w, t + w, POOL, ROOF, z - w, far(PAPER, base, t, z))
	face(c, base, t - w * 0.4, t + w * 0.4, POOL, ROOF, z - w, far(SIGN, base, t, z), 0.7)
	for _, b in { { POOL, POOL + 0.07 }, { ROOF - 0.07, ROOF } } do
		local o = w * 1.18
		flank(c, base, t + s * o, b[1], b[2], z - o, z + o, far(WARM, base, t, z))
		face(c, base, t - o, t + o, b[1], b[2], z - o, far(CREAM, base, t, z))
	end
end

-- ─── The pool ───────────────────────────────────────────────────────────────────────

-- Where something on the water stands that is seen at (az, el), as t and z of the quiet side.
local function afloat(az: number, el: number, y: number): (number, number)
	local flat, a = y / math.tan(rad(el)), rad(az - QUIET)
	return flat * sin(a), flat * cos(a)
end

local function pool(c: any)
	-- Tiles at the bottom; the water bends their joints.
	local bed = -0.2
	local function line(from: number, to: number, count: number, at: (number) -> (number, number))
		local pa, pe, last = nil, nil, nil
		for k = 0, count do
			local t, z = at(from + (to - from) * k / count)
			t += 0.006 * sin(z * 26 + t * 11)
			z += 0.006 * sin(t * 24 + z * 13)
			local flat = sqrt(t * t + z * z)
			local a, e = deg(math.atan2(t, z)), deg(math.atan2(bed, flat))
			a = if last then last + (a - last + 180) % 360 - 180 else a
			if last and e < -13 and e > -84 then
				c:Line(
					{ QUIET + pa, pe, QUIET + a, e },
					0.42 * min(1, 0.2 / flat) + 0.12,
					rgb(0x1C939A):Lerp(rgb(0x36C0BB), smooth(-48, -15, e))
				)
			end
			pa, pe, last = a, e, a
		end
	end
	for i = -8, 7 do
		local own = (i + 0.5) * 0.1
		line(-0.85, 0.85, 36, function(u)
			return own, u
		end)
		line(-0.85, 0.85, 36, function(u)
			return u, own
		end)
	end
	-- The light that swims in it: bows that meet, larger the nearer they are.
	c:Field(-90, -7, 0.72, function(az, el)
		local a = rad(az)
		local flat = min(1 / math.tan(rad(-el)), 9) ^ 0.62 * 3.1
		local x, z = sin(a) * flat, cos(a) * flat
		local bend = noise(x * 0.8 + 7, z * 0.8, 2.5) * 1.3
		local one = abs(noise(x * 1.15 + bend, z * 1.15 - bend, 0.4))
		local two = abs(noise(x * 1.5 - bend + 20, z * 1.5 + bend, 5.4))
		local light = smooth(0.2, 0, one) + 0.55 * smooth(0.18, 0, two)
		return 0.42, 0.9, 0.86, light * 0.2 * smooth(-7, -16, el)
	end)
end

-- What stands at the water stands in it once more, on its head.
local function mirror(
	c: any,
	base: number,
	t0: number,
	t1: number,
	high: number,
	z: number,
	colour: Color3,
	alpha: number
)
	face(c, base, t0, t1, POOL - high * 0.45, POOL, z, colour, alpha)
	face(c, base, t0, t1, POOL - high, POOL - high * 0.45, z, colour, alpha * 0.5)
end

-- The cream edge of the pool along a wall.
local function brim(c: any, base: number, t0: number, t1: number)
	local cuts = ceil((t1 - t0) / 0.12)
	for i = 0, cuts - 1 do
		local p, q = t0 + (t1 - t0) * i / cuts, t0 + (t1 - t0) * (i + 1) / cuts
		local mid = (p + q) / 2
		q += 0.006
		face(
			c,
			base,
			p,
			q,
			POOL,
			EDGE + 0.004,
			0.92,
			far(if i % 2 == 0 then WARM else rgb(0xFFE6B4), base, mid, 1)
		)
		level(c, base, p, q, EDGE, 0.92, 1.01, far(CREAM, base, mid, 1))
	end
	face(c, base, t0, t1, POOL - 0.012, POOL, 0.92, rgb(0x2BB1B0), 0.55)
end

-- An island of tiles, with steps on the side towards the eye.
local function island(c: any, az: number, el: number, w: number, high: number)
	local t, z = afloat(az, el, POOL)
	local function box(
		tw: number,
		zw: number,
		y0: number,
		y1: number,
		top: Color3,
		one: Color3,
		two: Color3,
		alpha: number?
	)
		level(c, QUIET, t - tw, t + tw, y1, z - zw, z + zw, top, alpha)
		local sz, st = if z > 0 then z - zw else z + zw, if t > 0 then t - tw else t + tw
		if abs(z) > zw then
			face(c, QUIET, t - tw, t + tw, y0, y1, sz, one, alpha)
		end
		if abs(t) > tw then
			flank(c, QUIET, st, y0, y1, z - zw, z + zw, two, alpha)
		end
	end
	local a, e = c:At(az, el, 0, 0)
	c:Oval(a, e - 0.5, deg(w * 2 / 0.6), deg(w * 0.7 / 0.6), WELL, 0.3, 0.8)
	box(w * 1.75, w * 1.75, POOL - 0.02, POOL - 0.012, TILE, TILE, TILE, 0.3)
	box(w * 1.38, w * 1.38, POOL - 0.01, POOL - 0.004, TILE, TILE, TILE, 0.6)
	box(w, w, POOL, POOL + high, rgb(0xFBE8B8), WARM, rgb(0xF8C878))
	for k = -1, 1, 2 do -- joints
		local o, d = k * w * 0.34, w * 0.035
		level(c, QUIET, t + o - d, t + o + d, POOL + high, z - w, z + w, rgb(0xF6D79A))
		level(c, QUIET, t - w, t + w, POOL + high, z + o - d, z + o + d, rgb(0xF6D79A))
	end
end

local function ring(c: any, az: number, el: number, size: number)
	local flat = 0.36
	local function part(from: number, to: number, r0: number, r1: number, lift: number, colour: Color3)
		local points, count = {}, 14
		for k = 0, count do
			local a = rad(from + (to - from) * k / count)
			table.insert(points, cos(a) * r1)
			table.insert(points, sin(a) * r1 * flat + lift)
		end
		for k = count, 0, -1 do
			local a = rad(from + (to - from) * k / count)
			table.insert(points, cos(a) * r0)
			table.insert(points, sin(a) * r0 * flat + lift)
		end
		c:Shape(az, el, points, colour, 1, 0, size)
	end
	c:Oval(az, el - size * 0.24, size * 1.15, size * 0.5, WELL, 0.45, 0.5)
	for i = 0, 7 do
		local from = i * 45 + 8
		part(from, from + 45.5, 0.42, 1, -0.13, if i % 2 == 0 then WINE else rgb(0xF2C98A))
	end
	for i = 0, 7 do
		local from = i * 45 + 8
		part(from, from + 45.5, 0.46, 0.98, 0, if i % 2 == 0 then RASPBERRY else CREAM)
	end
	part(100, 165, 0.7, 0.8, 0.03, rgb(0xFFD0DC))
end

local function duck(c: any, az: number, el: number, size: number)
	local function oval(
		x: number,
		y: number,
		rx: number,
		ry: number,
		colour: Color3,
		alpha: number?,
		turn: number?
	)
		c:Oval(az + x * size / cos(rad(el)), el + y * size, rx * size, ry * size, colour, alpha, nil, turn)
	end
	c:Oval(az, el - 0.35 * size, size * 1.3, size * 0.4, WELL, 0.5, 0.5)
	oval(0, 0, 1, 0.58, UNDER)
	c:Shape(az, el, { -0.7, 0.2, -1.25, 0.62, -0.95, -0.12 }, UNDER, 1, 0, size)
	oval(0.02, 0.1, 0.92, 0.5, rgb(0xFFD53A))
	oval(-0.15, 0.12, 0.5, 0.26, UNDER, 0.8, -12)
	oval(-0.13, 0.17, 0.46, 0.24, rgb(0xFFE36B), 1, -12)
	oval(0.5, 0.86, 0.56, 0.54, UNDER)
	oval(0.49, 0.91, 0.52, 0.5, rgb(0xFFD53A))
	oval(1.05, 0.78, 0.3, 0.15, rgb(0xF07A2A))
	oval(0.66, 1.02, 0.1, 0.13, INK)
	oval(0.69, 1.07, 0.04, 0.05, WHITE)
end

-- ─── The jokes ──────────────────────────────────────────────────────────────────────

-- Behind one door there is a sky. Painted before the wall, which cuts it out.
local function heaven(c: any, hole: Hole)
	local a, b, top = hole[1], hole[2], hole[3]
	for i = 0, 11 do
		local colour = rgb(0xC4ECFF):Lerp(rgb(0x3B9FF0), i / 11)
		face(c, BUSY, a - 0.02, b + 0.05, EDGE + (top - EDGE) * i / 12, top + 0.02, 1.02, colour)
	end
	local mid = (a + b) / 2
	local az, el = BUSY + deg(math.atan2(mid, 1)), deg(math.atan2(0.08, sqrt(1 + mid * mid)))
	for pass, colour in { rgb(0xCBE6FF), WHITE } do
		for _, p in
			{ { -2.4, -1, 1.5 }, { -0.6, 0.1, 2 }, { 1.4, -0.3, 1.8 }, { 3, -1.1, 1.3 }, { 0.3, -1.2, 1.8 } }
		do
			c:Disc(
				az + p[1] - (pass - 1) * 0.15,
				el + p[2] + (pass - 1) * 0.4,
				p[3] * (if pass == 1 then 1 else 0.88),
				colour
			)
		end
	end
end

-- Its door stands open into the hall.
local function leaf(c: any, t: number, top: number)
	local z0, z1 = 0.83, 1
	flank(c, BUSY, t, EDGE, top, z0, z1, rgb(0xFFEFC4))
	for _, p in { { 0.08, 0.46 }, { 0.54, 0.92 } } do
		local y0, y1 = EDGE + (top - EDGE) * p[1], EDGE + (top - EDGE) * p[2]
		flank(c, BUSY, t, y0, y1, z0 + 0.03, z1 - 0.03, rgb(0xF6C76C))
		flank(c, BUSY, t, y0 + 0.01, y1, z0 + 0.03, z1 - 0.036, rgb(0xFFDF98))
	end
	c:Disc(BUSY + deg(math.atan2(t, z0 + 0.018)), 5.2, 0.45, UNDER)
end

-- Somebody looks around the corner: a sock, and shy. Painted before the wall, too.
local function sock(c: any, az: number, el: number, size: number)
	-- The leg comes up from the floor behind the edge of the door, bends at the heel, and the foot looks out.
	local spine = {}
	for k = 0, 40 do
		local u = k / 40
		local v = 1 - u
		local a, b, d = v * v * v, 3 * v * v * u, 3 * v * u * u
		table.insert(spine, {
			-2.35 * a - 2.35 * b - 2.1 * d,
			-5 * a - 1.9 * b + 0.85 * d,
			0.84 + 0.18 * smooth(0.55, 1, u),
		})
	end
	local function ribbon(from: number, to: number, share0: number, share1: number, colour: Color3)
		local points, back = {}, {}
		for k = from, to do
			local p, q, o = spine[k], spine[min(k + 1, #spine)], spine[max(k - 1, 1)]
			local dx, dy = q[1] - o[1], q[2] - o[2]
			local d = sqrt(dx * dx + dy * dy)
			local nx, ny = -dy / d * p[3], dx / d * p[3]
			table.insert(points, p[1] - nx * share0)
			table.insert(points, p[2] - ny * share0)
			table.insert(back, { p[1] - nx * share1, p[2] - ny * share1 })
		end
		for i = #back, 1, -1 do
			table.insert(points, back[i][1])
			table.insert(points, back[i][2])
		end
		c:Shape(az, el, points, colour, 1, 0, size)
	end
	local function oval(
		x: number,
		y: number,
		rx: number,
		ry: number,
		colour: Color3,
		alpha: number?,
		soft: number?
	)
		local a, e = c:At(az, el, x * size, y * size)
		c:Oval(a, e, rx * size, ry * size, colour, alpha, soft)
	end
	-- Its shadow on the wall behind it, soft: three times, each a little wider.
	for i = 3, 1, -1 do
		local grow = 0.1 * i - 0.12
		local points = {}
		for side = -1, 1, 2 do
			for k = 1, 41 do
				local at = if side < 0 then k else 42 - k
				local o, q = spine[max(at - 1, 1)], spine[min(at + 1, 41)]
				local dx, dy = q[1] - o[1], q[2] - o[2]
				local d = sqrt(dx * dx + dy * dy)
				local r = (spine[at][3] + grow) * -side
				table.insert(points, spine[at][1] - dy / d * r + 0.75)
				table.insert(points, max(spine[at][2] + dx / d * r - 0.6, -4.6))
			end
			if side < 0 then -- round the toe
				for k = 1, 11 do
					local a = rad(66 - 15 * k)
					table.insert(points, cos(a) * (1.02 + grow) + 0.75)
					table.insert(points, sin(a) * (1.02 + grow) - 0.6)
				end
			end
		end
		c:Shape(az, el, points, rgb(0x9C4E1C), 0.15, 0, size)
	end
	oval(0, 0.05, 1.02, 1.02, WINE)
	oval(-0.06, 0.12, 0.95, 0.95, RASPBERRY)
	for i = 0, 9 do
		local from, to = 1 + i * 4, 5 + i * 4
		local cream = i % 2 == 0 and i < 9
		ribbon(from, to, -1, 1, if cream then CREAM else RASPBERRY)
		ribbon(from, to, 0.55, 1, if cream then rgb(0xF3CB8C) else WINE)
	end
	oval(-0.02, 0.1, 0.92, 0.88, RASPBERRY)
	oval(-0.3, 0.66, 0.36, 0.2, rgb(0xFF7DA3))
	for _, x in { -0.3, 0.42 } do
		oval(x, 0.2, 0.34, 0.4, WHITE)
		oval(x + 0.08, 0.16, 0.2, 0.26, INK)
		oval(x + 0.02, 0.28, 0.08, 0.1, WHITE)
	end
	oval(-0.58, -0.26, 0.2, 0.13, rgb(0xFF9DB9))
	oval(0.66, -0.26, 0.18, 0.13, rgb(0xFF9DB9))
	local a, e = c:At(az, el, 0.06 * size, -0.2 * size)
	c:Arc(a, e, 0.17 * size, 0.08 * size, 200, 340, INK)
end

-- A stair along the wall, up into the ceiling and on.
local function stair(c: any)
	local l, r = -0.96, -0.7
	local z0, z1, count = 0.98, 1.72, 15
	local h, d = (ROOF - POOL) / count, (z1 - z0) / count
	-- The hole it goes into.
	level(c, LONG, l - 0.02, r + 0.03, ROOF, 1.36, 1.86, CREAM)
	level(c, LONG, l, r + 0.01, ROOF, 1.39, 1.83, UNDER)
	face(c, LONG, l, r + 0.01, ROOF, ROOF + 0.2, 1.83, rgb(0xF9C863))
	for k = count + 1, 0, -1 do
		local y, z = POOL + h * (k + 1), z0 + d * k
		local slab = max(y - 0.2, POOL)
		flank(c, LONG, r, max(slab - h, POOL), y, z, z + d * 1.02, UNDER)
		flank(c, LONG, r, y - 0.05, y, z, z + d * 1.02, rgb(0xFFD88C))
		face(c, LONG, l, r, y - h, y, z, rgb(0xFFE9B6))
		face(c, LONG, l, r, y - h * 0.32, y, z, CREAM)
	end
end

-- ─── The hall ───────────────────────────────────────────────────────────────────────

-- The ceiling: joints of its tiles and the rows of lamps, all of it running along the hall.
local function ceiling(c: any)
	local function line(points: { { number } }, wide: number)
		local list, away, last = {}, {}, nil
		for i, p in points do
			local a = deg(math.atan2(p[1], p[2]))
			a = if last then last + (a - last + 180) % 360 - 180 else a
			last = a
			local flat = sqrt(p[1] * p[1] + p[2] * p[2])
			list[i], away[i] = { QUIET + a, deg(math.atan2(ROOF, flat)) }, flat
		end
		for i = 1, #list - 1 do
			local one, two, p = list[i], list[i + 1], points[i]
			local up = one[2]
			if up < 66 then
				local d = sqrt(away[i] ^ 2 + ROOF ^ 2)
				local colour = far(JOINT, QUIET, p[1], p[2]):Lerp(rgb(0xFFEAAE), smooth(42, 66, up))
				c:Line({ one[1], one[2], two[1], two[2] }, wide / d, colour)
			end
		end
	end
	for i = -5, 4 do -- along
		local z, points = (i + 0.5) * 0.2, {}
		for k = -28, 28 do
			local t = k / 28
			table.insert(points, { t * (0.6 + 5.5 * t * t), z })
		end
		line(points, 0.55)
	end
	for i = -16, 12 do -- across
		local t, points = i * 0.24, {}
		for k = -6, 6 do
			table.insert(points, { t, k / 6 })
		end
		line(points, 0.55)
	end
	for _, z in { -0.62, 0.62 } do
		for i = -26, 9 do
			lamp(c, OPEN, -z, ROOF - 0.002, i * 0.48 + 0.24, 0.045, 0.13)
		end
	end
end

return {
	Turn = 0,

	Paint = function(c: any, _: any, _: any)
		c:Sweep({
			{ -90, WELL },
			{ -52, rgb(0x1E9AA2) },
			{ -26, rgb(0x2AB5B2) },
			{ -11, rgb(0x3CC8C2) },
			{ -3.4, rgb(0x86DDD5) },
			{ -0.6, HAZE },
			{ 1, HAZE },
			{ 16, rgb(0xFFEFB4) },
			{ 32, rgb(0xFFE694) },
			{ 52, rgb(0xFFE084) },
			{ 74, rgb(0xFFEDB4) },
			{ 90, rgb(0xFFF3CC) },
		})
		ceiling(c)

		pool(c)

		-- ─── Opening behind opening ─────────────────────────────────────────────
		local WIDE: Hole = { -0.62, 0.62, 0.7 }
		rooms(c, OPEN, POOL, {
			{
				z = 2,
				hole = WIDE,
				l = -0.8,
				r = 0.8,
				roof = 0.82,
				lamps = { -0.35, 0.35 },
				doors = { { -1, 2.3, 2.6, 0.4 } },
			},
			{ z = 3, hole = { -0.35, 0.55, 0.6 }, l = -0.7, r = 0.8, roof = 0.8, lamps = { 0.1 } },
			{ z = 4.6, hole = { -0.35, 0.45, 0.62 }, l = -0.9, r = 0.6, roof = 0.8, lamps = { 0.05 } },
			{ z = 7, hole = { -0.5, 0.35, 0.6 }, l = -0.9, r = 0.6, roof = 0.8 },
			{ z = 11, hole = { -0.4, 0.45, 0.6 }, l = -0.9, r = 0.6, roof = 0.8 },
		}, 18)
		wall(c, OPEN, -1, 1, POOL, ROOF, 2, 0.08, { WIDE }, true)
		frame(c, OPEN, WIDE, POOL, 2, 0.045)

		-- ─── The busy side ──────────────────────────────────────────────────────
		local GREAT: Hole, SOCK: Hole = { -0.27, 0.27, 0.6 }, { 0.38, 0.74, 0.42 }
		local HEAVEN: Hole, NARROW: Hole = { -0.76, -0.54, 0.36 }, { -1.5, -1.02, 0.66 }
		local ground = rgb(0xFFE3A0)
		-- First of all, for the tail of the sock lies where the great opening is.
		rooms(c, BUSY, EDGE, {
			{ z = 1, hole = SOCK, l = 0.3, r = 1.1, roof = 0.5, dark = 1 },
			{ z = 1.5, hole = { 0.94, 1.2, 0.34 }, l = 0.5, r = 1.4, roof = 0.5, dark = 0.6 },
		}, 2.2, ground)
		sock(c, 196.4, 10.4, 3.4)
		rooms(c, BUSY, EDGE, {
			{
				z = 1,
				hole = GREAT,
				l = -0.45,
				r = 0.4,
				roof = 0.72,
				lamps = { 0 },
				doors = { { 1, 1.35, 1.6, 0.25 } },
			},
			{ z = 1.9, hole = { -0.24, 0.3, 0.56 }, l = -0.5, r = 0.5, roof = 0.75, lamps = { 0.05 } },
			{ z = 3.1, hole = { -0.34, 0.2, 0.6 }, l = -0.6, r = 0.5, roof = 0.8, lamps = { -0.1 } },
			{ z = 5, hole = { -0.25, 0.35, 0.6 }, l = -0.6, r = 0.6, roof = 0.8 },
			{ z = 8.5, hole = { -0.35, 0.3, 0.6 }, l = -0.6, r = 0.6, roof = 0.8 },
		}, 14, ground)
		rooms(c, BUSY, EDGE, {
			{ z = 1, hole = NARROW, l = -1.9, r = -0.9, roof = 0.75, lamps = { -1.6 } },
			{ z = 1.7, hole = { -2.0, -1.4, 0.55 }, l = -3.1, r = -1.2, roof = 0.75, lamps = { -2.2 } },
			{ z = 2.7, hole = { -3.2, -2.3, 0.6 }, l = -5, r = -2, roof = 0.8 },
		}, 5, ground)
		heaven(c, HEAVEN)
		-- Along the pillars it goes on: an opening, and one more.
		local GAPS: { Hole } = { { 2.3, 2.9, 0.6 }, { 3.7, 4.4, 0.6 }, { 5.6, 6.6, 0.6 } }
		for _, hole in GAPS do
			rooms(
				c,
				BUSY,
				EDGE,
				{ { z = 1, hole = hole, l = hole[1] - 0.3, r = hole[2] + 1, roof = 0.75 } },
				1.6,
				ground
			)
		end
		local holes = { NARROW, HEAVEN, GREAT, SOCK, GAPS[1], GAPS[2], GAPS[3] }
		wall(c, BUSY, -2, 12, EDGE, ROOF, 1, 0.05, holes, true)
		for _, hole in holes do
			frame(c, BUSY, hole, EDGE, 1, 0.035)
		end
		-- The light comes from above: towards the water the paper gets warmer.
		c:Field(-6, 42, 1.4, function(az, el)
			local off = (az - BUSY + 180) % 360 - 180
			if abs(off) > 84 then
				return 0.93, 0.6, 0.2, 0
			end
			local t, y = math.tan(rad(off)), math.tan(rad(el)) / cos(rad(off))
			for _, hole in holes do
				if t > hole[1] - 0.06 and t < hole[2] + 0.06 and y < hole[3] + 0.06 then
					return 0.93, 0.6, 0.2, 0
				end
			end
			if t < -2 or y > ROOF - 0.06 or y < EDGE + 0.03 then
				return 0.93, 0.6, 0.2, 0
			end
			return 0.95, 0.62, 0.2, 0.3 * (1 - y / ROOF) ^ 1.6 / (1 + max(abs(t) - 1, 0))
		end)
		leaf(c, HEAVEN[1] - 0.02, HEAVEN[3])
		brim(c, BUSY, -2, 7)
		for k = 0, 4 do -- steps from the great opening down into the water
			local y, z = EDGE - 0.012 * k, 0.92 - 0.075 * k
			local top, front = CREAM, rgb(0xF8CE84)
			if k > 1 then -- under water
				local deep = (k - 2) / 3.2
				top, front = rgb(0x8FDED4):Lerp(rgb(0x3CC6C0), deep), rgb(0x57C9C2):Lerp(rgb(0x33BDB9), deep)
			end
			level(c, BUSY, -0.3, 0.3, y - 0.008, z - 0.075, z, top)
			face(c, BUSY, -0.3, 0.3, y - 0.02, y - 0.008, z - 0.075, front)
		end

		-- ─── The quiet side ─────────────────────────────────────────────────────
		-- Three great openings, all of it pale. The middle one last: the rooms of the others reach behind it.
		local LEFT: Hole, MIDDLE: Hole, RIGHT: Hole =
			{ -1, -0.5, 0.56 }, { -0.24, 0.4, 0.68 }, { 0.68, 0.98, 0.46 }
		local pale = rgb(0xFFE29A)
		rooms(c, QUIET, EDGE, {
			{ z = 1, hole = LEFT, l = -1.5, r = -0.42, roof = 0.72 },
			{ z = 1.6, hole = { -1.5, -0.98, 0.56 }, l = -2.4, r = -0.8, roof = 0.76, lamps = { -1.7 } },
			{ z = 2.6, hole = { -2.3, -1.65, 0.6 }, l = -3.6, r = -1.4, roof = 0.8 },
			{ z = 4, hole = { -3.4, -2.6, 0.62 }, l = -5, r = -2.2, roof = 0.8 },
		}, 6.5, pale)
		rooms(c, QUIET, EDGE, {
			{ z = 1, hole = RIGHT, l = 0.6, r = 1.5, roof = 0.6 },
			{ z = 1.5, hole = { 1.12, 1.42, 0.44 }, l = 0.9, r = 2, roof = 0.66 },
			{ z = 2.3, hole = { 1.72, 2.15, 0.5 }, l = 1.4, r = 3, roof = 0.7 },
		}, 4, pale)
		rooms(c, QUIET, EDGE, {
			{ z = 1, hole = MIDDLE, l = -0.4, r = 0.56, roof = 0.8, lamps = { 0.08 } },
			{ z = 1.8, hole = { -0.2, 0.42, 0.62 }, l = -0.6, r = 0.6, roof = 0.8, lamps = { 0.05 } },
			{ z = 2.9, hole = { -0.36, 0.26, 0.62 }, l = -0.6, r = 0.7, roof = 0.8, lamps = { 0.05 } },
			{ z = 4.6, hole = { -0.3, 0.42, 0.6 }, l = -0.7, r = 0.7, roof = 0.8 },
			{ z = 7.5, hole = { -0.4, 0.3, 0.6 }, l = -0.7, r = 0.7, roof = 0.8 },
		}, 12, pale)
		local quiet = { { -4.6, -3.6, 0.6 }, { -3, -2.2, 0.6 }, LEFT, MIDDLE, RIGHT } :: { Hole }
		for i = 1, 2 do
			local hole = quiet[i]
			local room = { z = 1, hole = hole, l = hole[1] - 0.3, r = hole[2] + 0.3, roof = 0.7 }
			rooms(c, QUIET, EDGE, { room }, 1.7, ground)
		end
		wall(c, QUIET, -12, 2, EDGE, ROOF, 1, 0.1, quiet, false)
		for i, hole in quiet do
			frame(c, QUIET, hole, EDGE, 1, if i < 3 then 0.025 else 0.04)
		end
		-- A row of small square windows over them, and over the edge of the ceiling a second cornice.
		for i = -7, 7 do
			local t, w = i * 0.17 + 0.085, 0.036
			face(c, QUIET, t - w - 0.014, t + w + 0.014, 0.771, 0.871, 1, far(CREAM, QUIET, t, 1))
			face(c, QUIET, t - w, t + w, 0.785, 0.857, 1, far(UNDER, QUIET, t, 1))
			face(c, QUIET, t - w, t + w, 0.785, 0.845, 1, far(WARM, QUIET, t, 1))
		end
		for i = -8, 7 do
			local t = i * 0.25
			local mid = t + 0.125
			level(c, QUIET, t, t + 0.254, ROOF, 0.84, 0.9, far(CREAM, QUIET, mid, 0.9))
			level(c, QUIET, t, t + 0.254, ROOF, 0.822, 0.84, far(UNDER, QUIET, mid, 0.9), 0.6)
		end
		brim(c, QUIET, -7, 2)

		-- ─── Pillars without end ────────────────────────────────────────────────
		for i = 9, 0, -1 do
			for side = -1, 1, 2 do
				if side > 0 or i > 0 then
					local z = 1.4 + i * 0.85
					mirror(
						c,
						LONG,
						side * 0.6 - 0.09,
						side * 0.6 + 0.09,
						0.3,
						z,
						far(WARM, LONG, 0.6, z),
						0.35
					)
					pillar(c, LONG, side * 0.6, z, 0.085)
				end
			end
		end
		stair(c)
		c:Glow(LONG, 1.5, 17, 9, HAZE, 0.75)
		c:Glow(OPEN, 2, 12, 7, HAZE, 0.5)

		-- ─── What swims ─────────────────────────────────────────────────────────
		island(c, 98, -13, 0.055, 0.012)
		island(c, 214, -14, 0.06, 0.012)
		island(c, 273, -9, 0.075, 0.014)
		island(c, 20, -12.5, 0.055, 0.012)
		island(c, 146, -21, 0.034, 0.009)
		ring(c, 114, -17, 2.4)
		ring(c, 242, -13, 2)
		ring(c, 330, -14, 1.9)
		duck(c, 186, -15, 1.5)
	end,
}
