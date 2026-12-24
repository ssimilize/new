--!native
-- Sugar Kingdom: the sky is mint ice cream with chips of chocolate in it, and it melts into peaches and cream at the horizon. Under
-- it a land that was baked, whipped and poured, around a lake of milk chocolate.
--
-- Where what stands (azimuth): 2 the royal castle (its roofs are cones that somebody put down the wrong way round), 47 the custard
-- mountains, 93 the cliff of layer cake with the chocolate falls, 140 the doughnut that is a big wheel, 186 the wood of lollipops
-- and the wafer bridge, 232 the cupcake that is a fortress, 278 the harbour of sundaes, 322 the rolled cake and the macaroons.
-- Above 34 only ice cream and chips, below -18 the lake (its bays reach up to -9: under the cake, the bridge and the harbour).
-- The light comes from above and a little from the left everywhere. White is cream and nothing else.
-- Whoever looks twice: somebody has left the spoon standing in the highest mountain (47), and on the cake (93) a mouse with a fork
-- has just claimed it for herself.

local Brushes = require(script.Parent.Parent.Brushes)

local sin, cos, rad, deg, abs, sqrt, floor, ceil, clamp, max, min, pi =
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
	math.pi

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

type Tones = { Color3 } -- in the light, half, in the shade

local CUSTARD: Tones = { rgb(0xFFEC9C), rgb(0xFFD15C), rgb(0xEFA23C) }
local CARAMEL: Tones = { rgb(0xE79A48), rgb(0xB55E22), rgb(0x8A4018) }
local WAFFLE: Tones = { rgb(0xFFDA92), rgb(0xF0B25C), rgb(0xCB8038) }
local BISCUIT: Tones = { rgb(0xFFE6B4), rgb(0xF5C987), rgb(0xD79A58) }
local GINGER: Tones = { rgb(0xE8A25C), rgb(0xCB7A3A), rgb(0x9C5426) }
local SPONGE: Tones = { rgb(0xFFDF9A), rgb(0xF7C46C), rgb(0xD9954A) }
local CREAM: Tones = { rgb(0xFFFCF2), rgb(0xFFEFD9), rgb(0xEBC7A4) }
local BERRY: Tones = { rgb(0xFFB6C6), rgb(0xFF86A2), rgb(0xDB5478) }
local JAM: Tones = { rgb(0xFF7C80), rgb(0xE8384C), rgb(0xAE2038) }
local CHOCOLATE: Tones = { rgb(0xB06A40), rgb(0x7E4226), rgb(0x582A1A) }
local PISTACHIO: Tones = { rgb(0xC8EBAE), rgb(0x93D09A), rgb(0x57A680) }
local MINT: Tones = { rgb(0xBDF0DA), rgb(0x74D2B4), rgb(0x3C9F88) }
local STEEL: Tones = { rgb(0xF2FBF6), rgb(0xB4D2CB), rgb(0x769E9A) }

local INK = rgb(0x6B3322)
local DEEP, SHALLOW = rgb(0x7E4229), rgb(0xBA7246) -- the lake
-- What the air makes of things far away: paler and mintier.
local HAZE = rgb(0xC9E9D3)
local GOLD = rgb(0xFFC94A)

local function smooth(from: number, to: number, x: number): number
	local u = clamp((x - from) / (to - from), 0, 1)
	return u * u * (3 - 2 * u)
end

-- The same number for the same place, 0 to 1: what is drawn twice (edge, colour) must not roll dice.
local function luck(a: number, b: number): number
	local v = sin(a * 12.9898 + b * 78.233) * 43758.5453
	return v - floor(v)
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

-- Outline of a box with round corners.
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

-- Corners rounded off, for lumps of chocolate.
local function soften(points: { number }, times: number): { number }
	for _ = 1, times do
		local list, n = {}, #points
		for i = 1, n, 2 do
			local j = i % n + 2
			if j > n then
				j = 1
			end
			local x0, y0, x1, y1 = points[i], points[i + 1], points[j], points[j + 1]
			table.insert(list, x0 * 0.76 + x1 * 0.24)
			table.insert(list, y0 * 0.76 + y1 * 0.24)
			table.insert(list, x0 * 0.24 + x1 * 0.76)
			table.insert(list, y0 * 0.24 + y1 * 0.76)
		end
		points = list
	end
	return points
end

-- ─── The air ────────────────────────────────────────────────────────────────────────

local AIR = {
	{ -90, rgb(0x7A3F28) },
	{ -18, rgb(0xF3D3A8) },
	{ -4, rgb(0xFFE0BE) },
	{ 3, rgb(0xFFDDBC) },
	{ 9, rgb(0xFFE4C8) },
	{ 15, rgb(0xFBEBD0) },
	{ 21, rgb(0xCFEBD0) },
	{ 28, rgb(0x8ED6BC) },
	{ 36, rgb(0x5CC0A4) },
	{ 48, rgb(0x40B197) },
	{ 66, rgb(0x2FA68C) },
	{ 90, rgb(0x2A9A83) },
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

-- Where the scoop went through: { azimuth, elevation, how far around, from, to } and five broad ribs that wind inwards. Soft, for
-- the picture overhead is coarse and thin lines would fray in it.
local SCOOPS = {
	{ 18, 55, 15, 250, 60 },
	{ 80, 47, 11, 100, 280 },
	{ 128, 63, 13, 340, 170 },
	{ 178, 47, 12, 205, 30 },
	{ 232, 57, 15, 300, 110 },
	{ 284, 46, 11, 80, 255 },
	{ 330, 61, 12, 170, -20 },
}

local function scoops(c: any)
	local list = {}
	for _, s in SCOOPS do
		local a, e = rad(s[1]), rad(s[2])
		local nx, ny, nz = Brushes.way(s[1], s[2])
		table.insert(list, {
			nx,
			ny,
			nz,
			cos(a),
			sin(a), -- to the right
			-sin(a) * sin(e),
			cos(e),
			cos(a) * sin(e), -- up
			s[3],
			s[4],
			s[5],
		})
	end
	c:Field(28, 78, 0.9, function(az, el)
		local x, y, z = Brushes.way(az, el)
		for _, s in list do
			if x * s[1] + y * s[2] + z * s[3] > 0.93 then
				local right = (x * s[4] + z * s[5]) * 57.3
				local up = (x * s[6] + y * s[7] + z * s[8]) * 57.3 / 0.72
				local way = s[11] - s[10]
				local turned = (deg(math.atan2(up, right)) - s[10]) % 360
				if way < 0 then
					turned = 360 - turned
				end
				local t = turned / abs(way)
				if t < 1 then
					local off = sqrt(right * right + up * up) - s[9] * (1 - 0.35 * t)
					local reach = 5.2 * sin(pi * t) ^ 0.5
					if abs(off) < reach then
						local u = off / reach
						local rib = sin(u * 3 * pi) * (1 - u * u) * smooth(0, 0.2, t) * smooth(1, 0.75, t)
						if rib > 0 then
							return 0.55, 0.9, 0.79, 0.3 * rib
						end
						return 0.05, 0.45, 0.37, -0.26 * rib
					end
				end
			end
		end
		return 0.3, 0.7, 0.6, 0
	end)
end

-- One chip: a broken piece with a lit side, and the dent it sits in. High up its edge is a little soft, or it would fray.
local function chip(c: any, az: number, el: number, r: number, turn: number, seed: number, fade: number)
	local DARK, LIT, SHINE = rgb(0x46211A), rgb(0x744028), rgb(0xD6A079)
	local feather = smooth(38, 50, el) * 0.24
	local n = 5 + floor(luck(seed, 1) * 2.4)
	local long = 0.66 + 0.3 * luck(seed, 2)
	local co, si = cos(rad(turn)), sin(rad(turn))
	local raw = {}
	for i = 0, n - 1 do
		local a = (i + (luck(seed, i + 3) - 0.5) * 0.7) / n * 2 * pi
		local q = 0.85 + 0.4 * luck(seed, i + 11)
		local x, y = q * cos(a), q * sin(a) * long
		table.insert(raw, x * co - y * si)
		table.insert(raw, x * si + y * co)
	end
	local points = soften(raw, 1)
	-- What of it looks up: cut along a line that leans.
	local lit = {}
	local function off(i: number): number
		return points[i + 1] * 0.9 - points[i] * 0.44 - 0.02
	end
	for i = 1, #points, 2 do
		local j = if i + 2 > #points then 1 else i + 2
		local di, dj = off(i), off(j)
		if di > 0 then
			table.insert(lit, points[i] * 0.86)
			table.insert(lit, points[i + 1] * 0.86)
		end
		if di * dj < 0 then
			local t = di / (di - dj)
			table.insert(lit, (points[i] + (points[j] - points[i]) * t) * 0.86)
			table.insert(lit, (points[i + 1] + (points[j + 1] - points[i + 1]) * t) * 0.86)
		end
	end
	local function part(
		list: { number },
		dx: number,
		dy: number,
		share: number,
		colour: Color3,
		alpha: number
	)
		local a, e = c:At(az, el, dx * r, dy * r)
		if feather > 0.02 then
			for k = 0, 3 do
				c:Shape(a, e, list, colour, alpha * (0.3 + 0.1 * k), 0, share * r + feather * (1 - k * 0.55))
			end
		end
		c:Shape(a, e, list, colour, alpha, 0, share * r - feather * 0.8)
	end
	part(points, 0.12, -0.2, 1.16, rgb(0x1F8A74), 0.5 * fade)
	part(points, -0.07, 0.12, 1.08, rgb(0xA6EDD4), 0.4 * fade)
	part(points, 0, 0, 1, DARK, fade)
	if #lit > 5 then
		part(lit, 0, 0, 1, LIT, fade)
	end
	local a, e = c:At(az, el, -0.3 * r, 0.42 * r)
	c:Oval(a, e, r * 0.24, max(r * 0.09, 0.1), SHINE, 0.95 * fade, nil, 22)
end

local function icecream(c: any, rng: any)
	-- Creamy, not flat: broad waves a breath lighter and darker.
	c:Field(16, 90, 2.4, function(az, el)
		local x, y, z = Brushes.way(az, el)
		local n = math.noise(x * 1.9 + 4, y * 4.4 + math.noise(x * 2, z * 2, 5) * 1.6, z * 1.9)
		local a = clamp(n * n * 5, 0, 1) * 0.15 * smooth(32, 56, el)
		local u = clamp(n * 2 + 0.5, 0, 1)
		return 0.09 + 0.35 * u, 0.5 + 0.36 * u, 0.42 + 0.32 * u, a
	end)
	scoops(c)
	-- Spread by the golden angle, so that no two lie side by side; few of them low down.
	local from = sin(rad(21))
	for i = 1, 70 do
		local u = ((i - 0.5) / 70) ^ 0.86
		local el = deg(math.asin(from + (0.992 - from) * u))
		local size = 0.6 + 1.2 * luck(i, 5) ^ 1.6
		if luck(i, 6) > 0.84 then
			size = 2.3
		end
		local low = smooth(19, 38, el)
		chip(
			c,
			i * 137.508 + rng:Float(-5, 5),
			el + rng:Float(-1.4, 1.4),
			size * (0.55 + 0.45 * low),
			rng:Float(0, 360),
			i,
			0.45 + 0.55 * low
		)
	end
end

-- ─── A pen for one thing ────────────────────────────────────────────────────────────

-- Everything it draws stands on (az, el); x and y are degrees times size. far: 0 near to 1 lost in the haze. What stands in
-- p.part(fn) is drawn twice: first all of it a little larger and dark, which is its edge, then in colours.
local function pen(c: any, az: number, el: number, size: number, far: number, edge: number?): any
	local dark = false
	local grow = (edge or 0.2) / size
	local p: any = { c = c, Size = size, Far = far }
	local function tone(colour: Color3): Color3
		if far <= 0.4 then
			return colour:Lerp(HAZE, far)
		end
		-- So far away that only light and dark are left, in mint: brown and mint mixed would be mud.
		local light = 0.3 * colour.R + 0.59 * colour.G + 0.11 * colour.B
		-- Red and mint would be grey.
		local red = clamp((colour.R - colour.G) * 1.5, 0, 1)
		return colour:Lerp(
			rgb(0x8AD3B8):Lerp(rgb(0xF8FBE6), smooth(0.2, 0.95, light)),
			far + (1 - far) * 0.75 * red
		)
	end
	local ink = tone(INK)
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
	function p.part(fn: () -> ())
		dark = true
		fn()
		dark = false
		fn()
	end
	function p.oval(x: number, y: number, rx: number, ry: number, colour: Color3, turn: number?)
		if dark then
			oval(x, y, rx + grow, ry + grow, ink, 1, turn)
		else
			oval(x, y, rx, ry, tone(colour), 1, turn)
		end
	end
	function p.poly(points: { number }, colour: Color3)
		if dark then
			local ring = table.clone(points)
			table.insert(ring, points[1])
			table.insert(ring, points[2])
			line(ring, grow * 2, ink)
		else
			c:Shape(az, el, points, tone(colour), 1, 0, size)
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
			oval(x, y, rx, ry, tone(colour), alpha, turn)
		end
	end
	function p.flat(points: { number }, colour: Color3, alpha: number?)
		if not dark then
			c:Shape(az, el, points, tone(colour), alpha, 0, size)
		end
	end
	function p.line(points: { number }, width: number, colour: Color3, alpha: number?)
		if not dark then
			line(points, width, tone(colour), alpha)
		end
	end
	-- A line with an edge of its own.
	function p.rod(points: { number }, width: number, colour: Color3)
		if dark then
			line(points, width + grow * 2, ink)
		else
			line(points, width, tone(colour))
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
		if not dark then
			local a, e = c:At(az, el, x * size, y * size)
			c:Arc(a, e, r * size, width * size, from, to, tone(colour), alpha)
		end
	end
	function p.lump(x: number, y: number, rx: number, ry: number, of: Tones)
		p.oval(x, y, rx, ry, of[3])
		p.dot(x - rx * 0.07, y + ry * 0.08, rx * 0.91, ry * 0.9, of[2])
		p.dot(x - rx * 0.26, y + ry * 0.34, rx * 0.54, ry * 0.46, of[1])
	end
	function p.box(x0: number, y0: number, x1: number, y1: number, r: number, of: Tones)
		p.poly(rounded(x0, y0, x1, y1, r), of[3])
		local w, h = x1 - x0, y1 - y0
		p.flat(rounded(x0, y0 + h * 0.08, x1 - w * 0.16, y1, r), of[2])
		local s = min(w, h) * 0.12
		p.flat(rounded(x0 + s, y1 - s - h * 0.18, x1 - w * 0.26, y1 - s, min(r, h * 0.09)), of[1])
	end
	-- Something turned: half its width at a height is R(h). The part of it between two shares of its width.
	local function strip(
		x: number,
		y: number,
		R: (number) -> number,
		h0: number,
		h1: number,
		tilt: number,
		a: number,
		b: number,
		colour: Color3
	)
		local points = {}
		local function add(u: number, h: number)
			local r = R(h)
			table.insert(points, x + u * r)
			table.insert(points, y + h - tilt * r * sqrt(max(1 - u * u, 0)))
		end
		for k = 0, 9 do
			add(a + (b - a) * k / 9, h0)
		end
		for k = 1, 11 do
			add(b, h0 + (h1 - h0) * k / 11)
		end
		for k = 1, 8 do
			add(b + (a - b) * k / 9, h1)
		end
		for k = 11, 1, -1 do
			add(a, h0 + (h1 - h0) * k / 11)
		end
		p.poly(points, colour)
	end
	function p.lathe(
		x: number,
		y: number,
		R: (number) -> number,
		h0: number,
		h1: number,
		of: Tones,
		tilt: number
	)
		strip(x, y, R, h0, h1, tilt, -1, 1, of[3])
		if not dark then
			strip(x, y, R, h0, h1, tilt, -1, 0.74, of[2]:Lerp(of[3], 0.5))
			strip(x, y, R, h0, h1, tilt, -1, 0.44, of[2])
			strip(x, y, R, h0, h1, tilt, -0.86, -0.4, of[1])
		end
	end
	function p.strip(
		x: number,
		y: number,
		R: (number) -> number,
		h0: number,
		h1: number,
		tilt: number,
		a: number,
		b: number,
		colour: Color3
	)
		if not dark then
			strip(x, y, R, h0, h1, tilt, a, b, colour)
		end
	end
	-- What was poured over it: from its top, a flat dome, down to an edge that runs in fingers.
	function p.glaze(
		x: number,
		y: number,
		R: (number) -> number,
		h: number,
		of: Tones,
		tilt: number,
		dome: number,
		deep: number,
		count: number,
		seed: number
	)
		local fingers = {}
		for i = 1, count do
			fingers[i] = {
				-1 + 2 * (i - 0.5 + (luck(seed, i) - 0.5) * 0.5) / count,
				(0.62 + 0.3 * luck(seed, i + 20)) / count,
				deep * (0.35 + 0.95 * luck(seed, i + 40)),
			}
		end
		local function sheet(from: number, to: number, more: number, colour: Color3, wide: number)
			local points = {}
			local steps = ceil((to - from) * 34)
			for k = 0, steps do
				local u = from + (to - from) * k / steps
				local d = deep * 0.3
				for _, f in fingers do
					local v = (u - f[1]) / f[2]
					if v * v < 1 then
						d = max(d, deep * 0.3 + f[3] * (1 - v * v) ^ 0.36)
					end
				end
				local r = R(h - d - more)
				table.insert(points, x + u * r * wide)
				table.insert(points, y + h - d - more - tilt * r * sqrt(max(1 - u * u, 0)))
			end
			local r = R(h)
			for k = 0, 16 do
				local u = to + (from - to) * k / 16
				table.insert(points, x + u * r * wide)
				table.insert(points, y + h + dome * r * sqrt(max(1 - u * u, 0)))
			end
			p.poly(points, colour)
		end
		if dark then
			sheet(-1, 1, 0, of[2], 1.03)
			return
		end
		sheet(-0.98, 0.98, deep * 0.12, of[3], 1)
		sheet(-1, 1, 0, of[2], 1.03)
		sheet(0.6, 1, 0, of[2]:Lerp(of[3], 0.75), 1.03)
		for _, f in fingers do
			if f[1] < 0.55 then
				local d = f[3] * 0.92
				local r0, r1 = R(h - deep * 0.3), R(h - deep * 0.3 - d)
				local u = f[1] - f[2] * 0.4
				local sink = sqrt(max(1 - u * u, 0)) * tilt
				line({
					x + u * r0,
					y + h - deep * 0.25 - sink * r0,
					x + u * r1,
					y + h - deep * 0.3 - d * 0.8 - sink * r1,
				}, min(f[2] * r0 * 0.3, 0.6), tone(of[1]), 0.9)
			end
		end
		local r = R(h)
		oval(x - r * 0.25, y + h + dome * r * 0.32, r * 0.55, dome * r * 0.36, tone(of[1]))
	end
	-- The lines of a waffle, wound around it both ways.
	function p.net(
		x: number,
		y: number,
		R: (number) -> number,
		h0: number,
		h1: number,
		tilt: number,
		count: number,
		twist: number,
		width: number,
		colour: Color3
	)
		if dark then
			return
		end
		for way = -1, 1, 2 do
			for i = 0, count - 1 do
				local start = i / count * 2 * pi
				local list = {}
				for k = 0, 10 do
					local t = k / 10
					local w = (start + way * twist * t + pi) % (2 * pi) - pi
					if abs(w) < 1.5 then
						local h = h0 + (h1 - h0) * t
						local r = R(h)
						table.insert(list, x + r * sin(w))
						table.insert(list, y + h - tilt * r * cos(w))
					else
						if #list > 2 then
							line(list, width, tone(colour))
						end
						list = {}
					end
				end
				if #list > 2 then
					line(list, width, tone(colour))
				end
			end
		end
	end
	return p
end

-- ─── Out of the kitchen ─────────────────────────────────────────────────────────────

local function cherry(p: any, x: number, y: number, r: number)
	p.part(function()
		p.rod({ x, y + r * 0.7, x + r * 0.3, y + r * 1.7, x + r * 1, y + r * 2.4 }, r * 0.22, rgb(0x7A8A3C))
		p.lump(x, y, r, r * 0.95, JAM)
	end)
	p.dot(x - r * 0.4, y + r * 0.42, r * 0.2, r * 0.15, CREAM[1], 1, 30)
end

-- Whipped, out of the bag: rings that get smaller, each with its folds, and a tip.
local function whipped(p: any, x: number, y: number, r: number, rings: number, of: Tones?)
	local tones = of or CREAM
	local step = r * 0.5
	p.part(function()
		for i = 0, rings - 1 do
			local w = r * (1 - i / (rings + 0.25)) ^ 0.85
			p.lump(x, y + i * step, w, step * 0.78, tones)
			for k = -1, 1 do
				local dx = k * w * 0.52
				p.line({
					x + dx - w * 0.16,
					y + i * step + step * 0.42,
					x + dx + w * 0.05,
					y + i * step - step * 0.05,
					x + dx + w * 0.1,
					y + i * step - step * 0.5,
				}, w * 0.09, tones[3], 0.85)
			end
		end
		local top = y + (rings - 0.45) * step
		p.poly({
			x - r * 0.2,
			top - step * 0.1,
			x + r * 0.2,
			top - step * 0.1,
			x + r * 0.13,
			top + step * 0.35,
			x + r * 0.16,
			top + step * 0.8,
			x - r * 0.06,
			top + step * 0.4,
		}, tones[2])
	end)
end

local function scoop(p: any, x: number, y: number, r: number, of: Tones)
	p.part(function()
		for k = -3, 3 do
			p.oval(
				x + k * r * 0.3,
				y - r * 0.02 * (9 - k * k) / 3,
				r * 0.24,
				r * 0.2,
				of[if k > 1 then 3 else 2]
			)
		end
		p.lump(x, y + r * 0.42, r * 0.97, r * 0.84, of)
	end)
end

-- A cone, the wrong way round: { x, y } the middle of its rim.
local function cone(p: any, x: number, y: number, w: number, high: number)
	local function R(h: number): number
		return w * (1 - h / high) ^ 0.92 + 0.1
	end
	p.part(function()
		p.lathe(x, y, R, 0, high, WAFFLE, 0.24)
		p.net(x, y, R, 0.1, high * 0.94, 0.24, 9, 2, max(w * 0.075, 0.13 / p.Size), rgb(0xBE7434))
	end)
end

local function pennant(p: any, x: number, y: number, s: number, colour: Color3)
	p.part(function()
		p.rod({ x, y, x, y + s * 1.7 }, max(s * 0.14, 0.17 / p.Size), CREAM[2])
		p.poly({ x, y + s * 1.7, x + s * 1.5, y + s * 1.22, x, y + s * 0.74 }, colour)
	end)
end

local function window(p: any, x: number, y: number, w: number)
	p.dot(x, y + w * 0.5, w * 0.82, w * 0.82, CREAM[1])
	p.flat({
		x - w * 0.82,
		y - w * 0.86,
		x + w * 0.82,
		y - w * 0.86,
		x + w * 0.82,
		y + w * 0.5,
		x - w * 0.82,
		y + w * 0.5,
	}, CREAM[1])
	p.dot(x, y + w * 0.5, w * 0.5, w * 0.5, rgb(0xE8842C))
	p.flat({
		x - w * 0.5,
		y - w * 0.55,
		x + w * 0.5,
		y - w * 0.55,
		x + w * 0.5,
		y + w * 0.5,
		x - w * 0.5,
		y + w * 0.5,
	}, rgb(0xE8842C))
	p.dot(x, y + w * 0.36, w * 0.4, w * 0.44, rgb(0xFFD35A))
	p.flat({
		x - w * 0.4,
		y - w * 0.45,
		x + w * 0.4,
		y - w * 0.45,
		x + w * 0.4,
		y + w * 0.36,
		x - w * 0.4,
		y + w * 0.36,
	}, rgb(0xFFD35A))
end

-- A door that is a bar of chocolate, in a frame of icing.
local function door(p: any, x: number, y: number, w: number, high: number)
	for i, q in { { 0.62, CREAM[1] }, { 0.46, CHOCOLATE[2] } } do
		local r = w * (q[1] :: number)
		p.dot(x, y + high - w * 0.5, r, r, q[2])
		p.flat({ x - r, y, x + r, y, x + r, y + high - w * 0.5, x - r, y + high - w * 0.5 }, q[2])
		if i == 2 then
			for row = 0, max(1, floor((high - w * 0.5) / (w * 0.42)) - 1) do
				for k = -1, 1, 2 do
					local cx, cy = x + k * w * 0.22, y + (row + 0.55) * w * 0.44
					p.flat(
						rounded(cx - w * 0.16, cy - w * 0.15, cx + w * 0.16, cy + w * 0.16, w * 0.05),
						CHOCOLATE[1]
					)
				end
			end
		end
	end
end

-- A tower of biscuit; its roof a cone, and what was in the cone runs down the wall.
local function tower(
	p: any,
	x: number,
	y0: number,
	y1: number,
	w: number,
	high: number,
	of: Tones,
	lit: number?,
	flag: Color3?,
	wall: Tones?
)
	local h = w / 2
	local function R(t: number): number
		return h * (1 + 0.1 * smooth(0.3, 0, t / (y1 - y0)))
	end
	p.part(function()
		p.lathe(x, y0, R, 0, y1 - y0, wall or BISCUIT, 0.2)
		if p.Far < 0.4 then
			for k = 1, floor((y1 - y0) / 1.3) do -- the holes of a biscuit
				local y = y0 + k * 1.3 - 0.5
				for i = 0, 1 do
					local u = -0.6 + 0.8 * i + (k % 2) * 0.35
					p.dot(x + u * h, y, 0.13, 0.13, (wall or BISCUIT)[3], 0.85)
				end
			end
		end
		p.glaze(x, y0, R, y1 - y0, of, 0.2, 0.1, h * 1.3, 4, x * 3.7 + y1)
	end)
	scoop(p, x, y1 + h * 0.15, h * 1.42, of)
	cone(p, x, y1 + h * 0.95, h * 1.12, high)
	if flag then
		pennant(p, x, y1 + h * 0.95 + high - 0.1, max(h * 0.7, 1 / p.Size), flag)
	end
	for k = 1, lit or 1 do
		window(
			p,
			x - h * 0.1,
			y0 + (y1 - y0 - h * 1.5) * (k - 0.35) / (lit or 1),
			max(h * 0.52, 0.55 / p.Size)
		)
	end
end

local function pudding(
	p: any,
	x: number,
	y: number,
	r: number,
	high: number,
	of: Tones,
	top: Tones,
	seed: number
)
	local R = curve({
		-1,
		r * 1.03,
		0,
		r,
		high * 0.12,
		r * 0.985,
		high * 0.6,
		r * 0.8,
		high * 0.9,
		r * 0.67,
		high,
		r * 0.61,
	})
	p.part(function()
		p.lathe(x, y, R, 0, high, of, 0.13)
		p.glaze(x, y, R, high, top, 0.13, 0.2, high * 0.3, 7, seed)
	end)
	-- It shines, as a pudding does.
	p.line({
		x - R(high * 0.42) * 0.8,
		y + high * 0.42,
		x - R(high * 0.2) * 0.84,
		y + high * 0.2,
	}, r * 0.055, CREAM[1], 0.85)
	p.dot(x - R(high * 0.1) * 0.84, y + high * 0.11, r * 0.032, r * 0.032, CREAM[1], 0.85)
end

local function cupcake(p: any, x: number, y: number, r: number, paper: Tones, icing: Tones, rings: number)
	local high = r * 0.92
	local R = curve({ 0, r * 0.74, high, r })
	p.part(function()
		p.lathe(x, y, R, 0, high, paper, 0.12)
		for k = 0, 8 do -- folds of the paper
			local a, b = sin(rad(-90 + k * 20)), sin(rad(-81 + k * 20))
			p.strip(x, y, R, 0, high, 0.12, a, b, if k > 5 then paper[2] else CREAM[if k > 4 then 3 else 2])
		end
	end)
	whipped(p, x, y + high + r * 0.2, r * 1.14, rings, icing)
end

-- A disc with arms that turn.
local function swirl(p: any, x: number, y: number, r: number, of: Tones, arms: number, turn: number)
	p.oval(x, y, r, r, of[2])
	for i = 0, arms - 1 do
		local points = {}
		for pass = 0, 1 do
			for k = 0, 12 do
				local t = if pass == 0 then k / 12 else 1 - k / 12
				local a = rad(turn + (i + pass * 0.5) * 360 / arms + 150 * t ^ 0.8)
				table.insert(points, x + r * t * cos(a))
				table.insert(points, y + r * t * sin(a))
			end
		end
		p.flat(points, CREAM[2])
	end
	p.arc(x, y, r * 0.9, r * 0.2, -88, 28, of[3], 0.5)
	p.arc(x, y, r * 0.78, r * 0.13, 112, 164, CREAM[1], 0.9)
end

-- A stick of sugar with stripes, from below to above; a hook on it if it is a cane.
local function cane(p: any, x: number, y: number, high: number, w: number, hook: number?, of: Tones?)
	local list = { x, y, x, y + high }
	local r = hook or 0
	if hook then
		for k = 1, 10 do
			local a = rad(180 - 20 * k)
			table.insert(list, x + abs(r) * 1 * (if r > 0 then 1 else -1) * (1 + cos(a)))
			table.insert(list, y + high + abs(r) * sin(a))
		end
	end
	local tones = of or JAM
	p.part(function()
		p.rod(list, w, CREAM[2])
		-- The stripes: short slanted strokes along the way.
		local gone, step = w * 0.6, w * 1.5
		local walked = 0
		for i = 1, #list - 3, 2 do
			local x0, y0, x1, y1 = list[i], list[i + 1], list[i + 2], list[i + 3]
			local dx, dy = x1 - x0, y1 - y0
			local long = sqrt(dx * dx + dy * dy)
			while gone < walked + long do
				local t = (gone - walked) / long
				local cx, cy = x0 + dx * t, y0 + dy * t
				local ux, uy = dx / long, dy / long
				local s = w * 0.36
				p.line({
					cx - uy * s - ux * s * 0.7,
					cy + ux * s - uy * s * 0.7,
					cx + uy * s + ux * s * 0.7,
					cy - ux * s + uy * s * 0.7,
				}, w * 0.42, tones[2])
				gone += step
			end
			walked += long
		end
	end)
end

local function lollipop(
	p: any,
	x: number,
	y: number,
	high: number,
	r: number,
	of: Tones,
	arms: number,
	plain: boolean?
)
	if plain then
		p.part(function()
			p.rod({ x, y, x, y + high }, r * 0.17, CREAM[2])
		end)
	else
		cane(p, x, y, high, r * 0.24, nil, of)
	end
	p.part(function()
		swirl(p, x, y + high + r * 0.8, r, of, arms, x * 31)
	end)
end

local function gingerhouse(p: any, x: number, y: number, w: number, icing: Tones)
	local h = w / 2
	p.part(function()
		p.box(x + h * 0.36, y + w * 0.7, x + h * 0.66, y + w * 1.42, 0.05, CHOCOLATE)
		p.box(x - h, y, x + h, y + w * 0.72, w * 0.05, GINGER)
		p.poly({ x - h, y + w * 0.66, x + h, y + w * 0.66, x, y + w * 1.32 }, GINGER[2])
	end)
	p.part(function()
		-- The icing on the roof, thick.
		p.rod({ x - h * 1.18, y + w * 0.6, x, y + w * 1.36, x + h * 1.18, y + w * 0.6 }, w * 0.17, icing[2])
		for k = 0, 3 do
			for s = -1, 1, 2 do
				p.oval(x + s * h * (0.26 + k * 0.3), y + w * (1.1 - k * 0.19), w * 0.075, w * 0.12, icing[2])
			end
		end
	end)
	p.line({ x - h * 1.1, y + w * 0.67, x - h * 0.1, y + w * 1.33 }, w * 0.05, icing[1])
	door(p, x - h * 0.3, y, w * 0.32, w * 0.5)
	window(p, x + h * 0.46, y + w * 0.32, w * 0.19)
	p.dot(x, y + w * 0.92, w * 0.09, w * 0.09, JAM[2])
end

-- Spun sugar: puffs in rows, the front ones over the back ones, and threads that curl.
local SPUN: Tones = { rgb(0xFFE9DC), rgb(0xFFB3C6), rgb(0xE9859F) }

local function spun(c: any, az: number, el: number, size: number, seed: number, far: number, long: number)
	local MILK = rgb(0xFFE9DA)
	local ink = rgb(0xD0607F):Lerp(MILK, far)
	local tones = { SPUN[1]:Lerp(MILK, far), SPUN[2]:Lerp(MILK, far), SPUN[3]:Lerp(MILK, far) }
	local rows: { { { number } } } = if seed % 3 == 1
		then {
			{ { 0.3, 0.6, 0.44 }, { -0.2, 0.44, 0.36 }, { 0.7, 0.3, 0.32 } },
			{ { -0.6, 0.16, 0.36 }, { 0.92, 0, 0.28 }, { 0.18, 0.2, 0.44 }, { -0.98, -0.06, 0.24 } },
			{ { -0.36, -0.14, 0.38 }, { 0.6, -0.14, 0.34 }, { 0.12, -0.24, 0.36 } },
		}
		elseif seed % 3 == 2 then {
			{ { -0.36, 0.52, 0.4 }, { 0.14, 0.7, 0.36 }, { 0.5, 0.36, 0.34 } },
			{ { -0.84, 0.08, 0.32 }, { 0.8, 0.02, 0.34 }, { -0.12, 0.2, 0.48 } },
			{ { -0.46, -0.12, 0.38 }, { 0.36, -0.14, 0.42 }, { -0.06, -0.24, 0.34 } },
		}
		else {
			{ { 0, 0.62, 0.42 }, { -0.42, 0.42, 0.38 }, { 0.44, 0.4, 0.36 } },
			{ { -0.74, 0.06, 0.34 }, { 0.78, 0.04, 0.32 }, { 0.12, 0.24, 0.46 } },
			{ { -0.38, -0.08, 0.4 }, { 0.42, -0.12, 0.37 }, { 0.02, -0.22, 0.36 } },
		}
	local function pass(
		list: any,
		grow: number,
		dx: number,
		dy: number,
		share: number,
		colour: Color3,
		alpha: number?
	)
		for i, q in list do
			local r = q[3] * size * (0.88 + 0.24 * luck(seed, i + q[1] * 9))
			local a, e = c:At(az, el, (q[1] * long + dx * q[3]) * size, (q[2] + dy * q[3]) * size)
			c:Disc(a, e, r * share + grow, colour, alpha)
		end
	end
	for _, list in rows do
		pass(list, 0.18, 0, 0, 1, ink)
	end
	for _, list in rows do
		pass(list, 0, 0, 0, 1, tones[3])
		pass(list, 0, -0.07, 0.1, 0.9, tones[2])
		pass(list, 0, -0.24, 0.34, 0.5, tones[1])
		for i, q in list do
			local a, e = c:At(az, el, q[1] * long * size, q[2] * size)
			local r, w = q[3] * size, 200 + 60 * luck(seed, i)
			c:Arc(a, e, r * 0.62, max(size * 0.03, 0.12), w, w + 95, tones[3], 0.8)
			c:Arc(a, e, r * 0.36, max(size * 0.025, 0.12), w - 30, w + 60, tones[3], 0.6)
		end
	end
end

-- On its wooden stick.
local function floss(c: any, az: number, el: number, size: number, seed: number, far: number, lean: number)
	local p = pen(c, az, el, size, far, 0.18)
	p.part(function()
		p.rod({ 0, -0.2, lean, -1.75 }, 0.13, BISCUIT[2])
	end)
	p.line({ -0.03, -0.2, lean - 0.03, -1.72 }, 0.05, BISCUIT[1])
	spun(c, az, el, size, seed, far, 0.92)
end

-- ─── What stands on the land ────────────────────────────────────────────────────────

-- The feet of things: a soft shade on the ground, and cream around them.
local function foot(p: any, x0: number, x1: number, y: number, r: number)
	local x, i = x0, 0
	p.part(function()
		x, i = x0, 0
		while x < x1 do
			i += 1
			local s = r * (0.65 + 0.7 * luck(x0 * 1.7 + 3, i))
			p.lump(x, y - s * 0.2, s * 1.25, s * 0.85, CREAM)
			x += s * 1.7
		end
	end)
end

-- Near things are this much larger than they were drawn.
local NEAR, GROUND = 1.15, -8

-- What a thing takes from the light on the ground.
local function shade(c: any, az: number, x: number, wide: number)
	c:Oval(az + x + wide * 0.06, GROUND - 1.9, wide, 1.7, rgb(0x4E9C78), 0.5, 0.7)
end

local function castle(c: any)
	shade(c, 2, 0, 21)
	local p = pen(c, 2, GROUND, 1.26, 0)
	-- Behind.
	tower(p, -7, 3, 13.4, 3, 6, BERRY, 2, JAM[2])
	tower(p, 7.2, 3, 12, 3, 5.6, CHOCOLATE, 2, GOLD)
	tower(p, 0.2, 4, 17, 5, 8, BERRY, 1, JAM[2])
	tower(p, -3.7, 3, 11.4, 2.5, 4.8, CREAM, 1)
	tower(p, 4, 3, 13.2, 2.5, 5, PISTACHIO, 1)
	-- The wall is a waffle.
	p.part(function()
		p.box(-10, 1, 10, 7.4, 0.3, WAFFLE)
	end)
	for row = 0, 3 do
		for k = 0, 14 do
			local x, y = -9.3 + k * 1.28, 1.4 + row * 1.4
			p.flat(rounded(x - 0.42, y, x + 0.42, y + 0.95, 0.16), WAFFLE[3], if x > 6.6 then 0.9 else 0.75)
			p.line({ x - 0.3, y + 0.14, x + 0.3, y + 0.14 }, 0.16, WAFFLE[1], 0.9)
		end
	end
	p.part(function() -- battlements out of the bag
		for k = 0, 9 do
			p.lump(-9.2 + k * 2.04, 7.6, 1.02, 0.78, CREAM)
		end
	end)
	tower(p, -10.6, 0, 8.6, 4, 6, CHOCOLATE, 1, GOLD)
	tower(p, 10.6, 0, 8, 4, 5.8, BERRY, 1, JAM[2])
	-- The gate: two short towers and a door.
	tower(p, -3, 0.4, 7.6, 2.4, 3.8, BERRY, 1)
	tower(p, 3, 0.4, 7.6, 2.4, 3.8, BERRY, 1)
	door(p, 0, 0.6, 3.4, 5)
	foot(p, -13.4, -2, 0.1, 1.05)
	foot(p, 2.6, 13.6, 0.1, 1.05)
end

local function mountains(c: any)
	shade(c, 47, 0, 23)
	local p = pen(c, 47, GROUND, NEAR, 0)
	-- Somebody will come back for it.
	p.part(function()
		local list = {}
		for k = 0, 16 do
			local t = k / 16
			table.insert(
				list,
				{ 4.4 + 5.2 * t, 17 + 9.6 * t, 0.42 + 0.2 * t ^ 2 + 0.42 * smooth(0.6, 0.95, t) }
			)
		end
		for pass = 3, 1, -1 do
			for _, q in list do
				if pass == 3 then
					p.oval(q[1], q[2], q[3], q[3], STEEL[3])
				else
					p.dot(
						q[1] - q[3] * 0.16 * (3 - pass),
						q[2] + q[3] * 0.12 * (3 - pass),
						q[3] * (if pass == 2 then 0.8 else 0.34),
						q[3] * (if pass == 2 then 0.8 else 0.34),
						STEEL[pass]
					)
				end
			end
		end
	end)
	pudding(p, 2.4, -0.6, 11.4, 17, CUSTARD, CARAMEL, 3)
	p.dot(4.3, 17.6, 1.5, 0.5, CARAMEL[3])
	p.dot(4.3, 17.7, 0.9, 0.28, STEEL[2])
	pudding(p, -12, -1.2, 7.2, 10, CUSTARD, CREAM, 8)
	whipped(p, -12, 9.4, 3.6, 3)
	cherry(p, -12, 14.6, 1.1)
	pudding(p, 13.6, -1.4, 5, 6.8, BERRY, CHOCOLATE, 12)
	foot(p, -18, -5, -1.4, 0.9)
	foot(p, 7, 18, -1.6, 0.8)
end

local function mouse(p: any, x: number, y: number, s: number)
	local FUR: Tones = { rgb(0xE8D2C0), rgb(0xBFA08E), rgb(0x8A6A5E) }
	p.part(function()
		p.rod(
			{ x - 0.5 * s, y + 0.2 * s, x - 1.3 * s, y + 0.3 * s, x - 1.6 * s, y + 0.9 * s },
			0.16 * s,
			BERRY[2]
		)
		p.lump(x, y + 0.7 * s, 0.62 * s, 0.76 * s, FUR)
		p.lump(x - 0.42 * s, y + 2.1 * s, 0.44 * s, 0.44 * s, FUR)
		p.lump(x + 0.4 * s, y + 2.15 * s, 0.44 * s, 0.44 * s, FUR)
		p.lump(x + 0.08 * s, y + 1.6 * s, 0.58 * s, 0.5 * s, FUR)
		p.oval(x + 0.62 * s, y + 1.5 * s, 0.13 * s, 0.12 * s, BERRY[3])
	end)
	p.dot(x - 0.42 * s, y + 2.1 * s, 0.24 * s, 0.26 * s, BERRY[2])
	p.dot(x + 0.4 * s, y + 2.15 * s, 0.24 * s, 0.26 * s, BERRY[2])
	p.dot(x + 0.26 * s, y + 1.7 * s, 0.1 * s, 0.13 * s, INK)
	p.part(function() -- the fork, held like a banner
		p.rod({ x + 0.95 * s, y - 0.1 * s, x + 0.95 * s, y + 3 * s }, 0.17 * s, STEEL[2])
		p.rod({
			x + 0.58 * s,
			y + 3.9 * s,
			x + 0.62 * s,
			y + 3.1 * s,
			x + 1.28 * s,
			y + 3.1 * s,
			x + 1.32 * s,
			y + 3.9 * s,
		}, 0.17 * s, STEEL[2])
		p.rod({ x + 0.95 * s, y + 3 * s, x + 0.95 * s, y + 3.95 * s }, 0.17 * s, STEEL[2])
	end)
	p.part(function()
		p.rod({ x + 0.3 * s, y + 1 * s, x + 0.9 * s, y + 1.15 * s }, 0.24 * s, FUR[2])
	end)
end

local function strawberry(p: any, x: number, y: number, s: number)
	p.part(function()
		p.poly(
			soften({
				x - s,
				y + s * 0.1,
				x - s * 0.75,
				y + s * 0.95,
				x,
				y + s * 1.9,
				x + s * 0.75,
				y + s * 0.95,
				x + s,
				y + s * 0.1,
				x,
				y - s * 0.3,
			}, 2),
			JAM[3]
		)
		p.flat(
			soften({
				x - s,
				y + s * 0.15,
				x - s * 0.75,
				y + s * 0.95,
				x - s * 0.1,
				y + s * 1.85,
				x + s * 0.5,
				y + s * 0.95,
				x + s * 0.62,
				y + s * 0.1,
				x,
				y - s * 0.15,
			}, 2),
			JAM[2]
		)
	end)
	p.dot(x - s * 0.4, y + s * 0.8, s * 0.2, s * 0.3, JAM[1], 1, -20)
	for _, q in { { -0.1, 0.3 }, { 0.3, 0.7 }, { 0, 1.1 }, { -0.55, 0.35 }, { 0.6, 0.25 } } do
		p.dot(x + q[1] * s, y + q[2] * s, s * 0.08, s * 0.11, GOLD)
	end
end

-- A block of layer cake, its corner towards us: to the right of the edge it lies in the shade.
local LAYERS = {
	{ "sponge", 0.3 },
	{ "cream", 0.1 },
	{ "jam", 0.1 },
	{ "sponge", 0.24 },
	{ "cream", 0.1 },
	{ "sponge", 0.16 },
}

local function block(
	p: any,
	x0: number,
	x1: number,
	y0: number,
	y1: number,
	corner: number,
	icing: Tones,
	seed: number
)
	local edge = x0 + (x1 - x0) * corner
	local high = y1 - y0
	p.part(function()
		p.poly({ x0 + 0.2, y0, x1 - 0.2, y0, x1 - 0.2, y1, x0 + 0.2, y1 }, SPONGE[2])
		local y = y0
		for i, l in LAYERS do
			local h = high * (l[2] :: number)
			local of = if l[1] == "sponge" then SPONGE elseif l[1] == "jam" then JAM else CREAM
			local out = if l[1] == "sponge" then 0 else 0.22
			p.poly(rounded(x0 - out, y, x1 + out, y + h, min(h * 0.45, 0.5)), of[3])
			p.flat(rounded(x0 - out, y, edge, y + h, min(h * 0.45, 0.5)), of[2])
			p.flat({ edge - 0.6, y, edge, y, edge, y + h, edge - 0.6, y + h }, of[2])
			p.line({ x0 + 0.3, y + h * 0.84, edge - 0.3, y + h * 0.84 }, min(h * 0.16, 0.34), of[1])
			if l[1] == "sponge" then -- its crumb
				for k = 1, floor((x1 - x0) * h * 0.42) do
					local u, v = luck(seed + i, k), luck(seed + i, k + 60)
					local x = x0 + 0.5 + (x1 - x0 - 1) * u
					p.dot(
						x,
						y + h * (0.16 + 0.55 * v),
						0.24,
						0.15,
						if x > edge then GINGER[2] else SPONGE[3],
						0.75
					)
				end
			end
			y += h
		end
	end)
	-- The icing on top runs over the edge.
	p.part(function()
		local points = { x0 - 0.4, y1 + 0.9, x1 + 0.4, y1 + 0.9 }
		for k = 60, 0, -1 do
			local u = k / 60
			local v = u * (x1 - x0) / 2.3
			local i = floor(v)
			local f = (v - i) * 2 - 1
			table.insert(points, x0 - 0.4 + u * (x1 - x0 + 0.8))
			table.insert(points, y1 - 0.25 - (0.5 + 1.6 * luck(seed, i)) * max(1 - f * f, 0) ^ 0.45)
		end
		p.poly(soften(points, 1), icing[2])
	end)
	p.line({ x0 + 0.3, y1 + 0.5, edge - 0.6, y1 + 0.5 }, 0.42, icing[1])
	p.line({ edge + 0.4, y1 + 0.35, x1 - 0.3, y1 + 0.35 }, 0.7, icing[3], 0.7)
end

-- Chocolate that falls from (x, y) to y0, broad.
local function falls(p: any, x: number, y: number, y0: number, w: number)
	-- Over the edge and down, wider where it lands; its sides are never straight.
	local function side(s: number, t: number, share: number): number
		return x
			+ s
				* share
				* w
				* (0.4 + 0.2 * t ^ 1.6 + 0.022 * sin(t * 9 + s * 2) + 0.12 * smooth(0.12, 0, t))
	end
	local function sheet(share: number, colour: Color3, from: number, to: number)
		local points = {}
		for k = 0, 16 do
			local t = from + (to - from) * k / 16
			table.insert(points, side(1, t, share))
			table.insert(points, y + (y0 - y) * t)
		end
		for k = 16, 0, -1 do
			local t = from + (to - from) * k / 16
			table.insert(points, side(-1, t, share))
			table.insert(points, y + (y0 - y) * t)
		end
		p.poly(points, colour)
	end
	p.part(function()
		sheet(1, CHOCOLATE[2], 0, 1)
		p.oval(x, y + 0.1, w * 0.53, 0.95, CHOCOLATE[2])
	end)
	p.dot(x - w * 0.05, y + 0.32, w * 0.42, 0.5, CHOCOLATE[1])
	-- Strands: from (share of the width) to (share), how far down.
	for i, q in
		{
			{ -0.9, -0.62, 1 },
			{ -0.42, -0.3, 0.66 },
			{ -0.12, 0.12, 0.94 },
			{ 0.32, 0.4, 0.5 },
			{ 0.74, 1, 1 },
		}
	do
		local points = {}
		for pass = 1, 2 do
			for k = 0, 14 do
				local t = 0.07 + (q[3] - 0.07) * (if pass == 1 then k / 14 else 1 - k / 14)
				local middle, half =
					(q[1] + q[2]) / 2,
					(q[2] - q[1]) / 2 * (1 - 0.75 * max(t / q[3] - 0.5, 0) * (if q[3] < 1 then 1.9 else 0.4))
				local u = middle + (if pass == 1 then half else -half)
				table.insert(points, x + (side(1, t, 1) - x) * u)
				table.insert(points, y + (y0 - y) * t)
			end
		end
		p.flat(points, if i == 5 then CHOCOLATE[3] elseif i % 2 == 1 then CHOCOLATE[1] else rgb(0xD08C5A))
	end
end

local function cake(c: any)
	shade(c, 93, 0, 22)
	local p = pen(c, 93, GROUND, NEAR, 0)
	block(p, 5, 16, -1, 10.4, 0.7, CREAM, 5)
	block(p, -15.4, 7, -1.4, 16, 0.86, BERRY, 2)
	falls(p, -3.6, 17, -2.6, 8.4)
	for i, x in { -13.4, -9.6, 1.6, 5.2 } do
		whipped(p, x, 17.2, 1.35, 2)
		strawberry(p, x, 18.4, if i == 2 then 1.15 else 0.95)
	end
	mouse(p, 11, 11.2, 1.25)
	cherry(p, 14.7, 11.8, 0.8)
	-- Where it lands it foams.
	foot(p, -10, 2.6, -2.4, 1.35)
	foot(p, -8.6, 1, -3.4, 0.95)
	for _, d in { { -9.4, 0.6, 0.42 }, { -8.6, 2.1, 0.28 }, { 2.4, 0.4, 0.4 }, { 1.7, 1.9, 0.26 } } do
		p.part(function()
			p.oval(d[1], d[2], d[3], d[3] * 1.1, CHOCOLATE[1])
		end)
	end
	foot(p, -16.6, -10.4, -1.8, 0.8)
	foot(p, 4, 17, -1.4, 0.8)
end

local function wheel(c: any)
	shade(c, 140, 0, 21)
	local p = pen(c, 140, GROUND, NEAR, 0)
	gingerhouse(p, 12.4, -0.8, 5, CREAM)
	gingerhouse(p, -13.2, -0.8, 4.2, BERRY)
	local x, y, r = 0, 12.4, 8.4
	-- The far legs, the wheel, the cups on it, the near legs.
	p.part(function()
		p.rod({ x + 1, y, x + 5, -0.4 }, 0.9, WAFFLE[3])
		p.rod({ x + 1, y, x - 3.6, -0.4 }, 0.9, WAFFLE[3])
	end)
	local PAPER = { JAM, CUSTARD, MINT, CREAM }
	p.part(function()
		local function ring(out: number, inside: number, colour: Color3, wave: number?)
			local points = {}
			for k = 0, 72 do
				local a = k / 72 * 2 * pi
				local q = out + (wave or 0) * (sin(a * 9 + 1) + 0.6 * sin(a * 5))
				table.insert(points, x + q * cos(a))
				table.insert(points, y + q * sin(a))
			end
			for k = 72, 0, -1 do
				local a = k / 72 * 2 * pi
				local q = inside - (wave or 0) * 0.6 * sin(a * 6)
				table.insert(points, x + q * cos(a))
				table.insert(points, y + q * sin(a))
			end
			p.poly(points, colour)
		end
		ring(r, r * 0.3, GINGER[2])
		p.arc(x, y, r * 0.95, r * 0.07, 70, 215, WAFFLE[1])
		p.arc(x, y, r * 0.95, r * 0.08, -100, 30, GINGER[3])
		ring(r * 0.86, r * 0.4, BERRY[2], r * 0.018)
		p.arc(x, y, r * 0.76, r * 0.07, 95, 178, BERRY[1])
		p.arc(x, y, r * 0.5, r * 0.09, 20, 170, BERRY[3], 0.6)
		p.arc(x, y, r * 0.82, r * 0.07, -80, 10, BERRY[3], 0.55)
	end)
	local SPRINKLE = { CREAM[1], CUSTARD[2], JAM[2], CHOCOLATE[2], MINT[2] }
	for k = 0, 33 do
		local a = k * 2.399 + 0.4
		local q = r * (0.5 + 0.28 * luck(k, 3))
		local w = luck(k, 9) * pi
		local cx, cy = x + q * cos(a), y + q * sin(a)
		p.line(
			{ cx - 0.38 * cos(w), cy - 0.38 * sin(w), cx + 0.38 * cos(w), cy + 0.38 * sin(w) },
			0.34,
			SPRINKLE[k % 5 + 1]
		)
	end
	for k = 0, 7 do
		local a = rad(k * 45 + 14)
		local cx, cy = x + r * 1.03 * cos(a), y + r * 1.03 * sin(a)
		p.part(function() -- a cup that hangs
			p.rod({ cx, cy, cx, cy - 1 }, 0.16, CHOCOLATE[3])
			p.poly(
				{ cx - 1, cy - 0.9, cx + 1, cy - 0.9, cx + 0.72, cy - 2.2, cx - 0.72, cy - 2.2 },
				PAPER[k % 4 + 1][2]
			)
			p.flat(
				{ cx + 0.4, cy - 0.9, cx + 1, cy - 0.9, cx + 0.72, cy - 2.2, cx + 0.3, cy - 2.2 },
				PAPER[k % 4 + 1][3]
			)
			p.oval(cx, cy - 0.85, 0.94, 0.42, CREAM[2])
		end)
		p.dot(cx - 0.25, cy - 0.72, 0.4, 0.16, CREAM[1])
	end
	p.part(function()
		p.rod({ x, y, x + 6.6, -1 }, 1.05, WAFFLE[2])
		p.rod({ x, y, x - 6.6, -1 }, 1.05, WAFFLE[2])
	end)
	p.line({ x - 0.2, y, x - 6.7, -1 }, 0.35, WAFFLE[1])
	p.line({ x + 0.3, y - 0.2, x + 6.7, -1 }, 0.35, WAFFLE[1])
	p.part(function()
		p.lump(x, y, 1.35, 1.35, CHOCOLATE)
	end)
	p.part(function() -- a platform of biscuit
		p.box(-8.6, -2.2, 8.6, -0.7, 0.6, BISCUIT)
	end)
	foot(p, -16, -8, -1.4, 0.8)
	foot(p, 8.4, 16.4, -1.4, 0.8)
end

local function wood(c: any)
	local q = pen(c, 186, -5, 1.1, 0.24)
	lollipop(q, -15.6, 0, 9, 2.8, CUSTARD, 6)
	lollipop(q, -1.8, 0, 13.4, 3, PISTACHIO, 6)
	lollipop(q, 8.4, 0, 9, 2.8, JAM, 6)
	lollipop(q, 17.4, 0, 8.4, 2.5, BERRY, 6)
	shade(c, 186, -13, 9)
	shade(c, 186, 14, 10)
	local p = pen(c, 186, GROUND, NEAR, 0)
	-- A brook of chocolate comes down between them.
	for _, q in { { 1.25, CREAM[2] }, { 1, SHALLOW } } do
		local left, right = {}, {}
		for k = 0, 14 do
			local t = k / 14
			local middle = 1.2 * sin(t * 5.2) * (1 - t * 0.4)
			local half = 0.5 + 4.2 * t ^ 1.5 + (if q[1] == 1 then 0 else 0.55 * (1 - t))
			table.insert(right, middle + half)
			table.insert(right, 2 - 7 * t)
			table.insert(left, 1, 2 - 7 * t)
			table.insert(left, 1, middle - half)
		end
		table.move(left, 1, #left, #right + 1, right)
		p.flat(right, q[2] :: Color3)
	end
	p.line({ 0.7, -0.4, 0.2, -1.6, -0.6, -2.6 }, 0.4, rgb(0xD39A6A), 0.8)
	p.line({ 2, -2.6, 1.6, -3.4 }, 0.4, rgb(0xD39A6A), 0.7)
	lollipop(p, -10.6, -1, 13.4, 4.7, JAM, 7)
	lollipop(p, 11.8, -1, 14.8, 5, BERRY, 7)
	lollipop(p, 4.6, -0.6, 9.4, 3.3, CUSTARD, 6)
	cane(p, -5.6, -0.8, 7.6, 1, 1.5)
	cane(p, 17.8, -1.2, 7, 1, -1.5)
	lollipop(p, -16.2, -1.4, 6, 2.7, MINT, 6)
	-- The bridge: wafers with cream between them.
	local function deck(t: number): number
		return -2.2 + 4.3 * sin(pi * t)
	end
	p.part(function()
		local points = {}
		for k = 0, 24 do
			table.insert(points, -9.4 + 18.4 * k / 24)
			table.insert(points, deck(k / 24) + 0.7)
		end
		for k = 24, 0, -1 do
			table.insert(points, -9.4 + 18.4 * k / 24)
			table.insert(points, deck(k / 24) * 1 - 0.8)
		end
		p.poly(points, WAFFLE[3])
	end)
	for row, q2 in { { 0.35, 0.55, WAFFLE[2] }, { 0, 0.26, CREAM[1] }, { -0.42, 0.45, WAFFLE[2] } } do
		local points = {}
		for k = 0, 24 do
			table.insert(points, -9.3 + 18.2 * k / 24)
			table.insert(points, deck(k / 24) + (q2[1] :: number))
		end
		p.line(points, q2[2], q2[3])
		if row ~= 2 then
			for k = 1, 22 do
				local t = k / 23
				local x, y = -9.3 + 18.2 * t, deck(t) + (q2[1] :: number)
				p.line({ x, y + 0.2, x, y - 0.2 }, 0.14, WAFFLE[3])
			end
		end
	end
	for _, s in { 0.06, 0.28, 0.5, 0.72, 0.94 } do
		local x, y = -9.4 + 18.4 * s, deck(s) + 0.6
		p.part(function()
			p.rod({ x, y, x, y + 1.5 }, 0.42, CHOCOLATE[2])
			p.lump(x, y + 1.9, 0.6, 0.55, JAM)
		end)
	end
	foot(p, -19, -8.6, -2, 0.8)
	foot(p, 8.6, 20, -2, 0.8)
end

local function fortress(c: any)
	shade(c, 232, 0, 22)
	local p = pen(c, 232, GROUND, NEAR, 0)
	cupcake(p, -13, -0.6, 4.6, CUSTARD, CHOCOLATE, 3)
	cherry(p, -13, 10.5, 0.85)
	cupcake(p, 13.4, -0.8, 4.2, MINT, BERRY, 3)
	cherry(p, 13.4, 9.4, 0.8)
	cupcake(p, 0, -0.8, 10, JAM, CREAM, 3)
	cherry(p, 0.1, 25.4, 2)
	-- Hundreds and thousands.
	local SPRINKLE = { JAM[2], CUSTARD[3], MINT[3], BERRY[2], CHOCOLATE[2] }
	for k = 1, 30 do
		local t = luck(k, 4)
		local x = (luck(k, 7) * 2 - 1) * 9.4 * (1 - t * 0.8)
		local y, w = 10 + t * 9, luck(k, 8) * pi
		p.line(
			{ x - 0.42 * cos(w), y - 0.42 * sin(w), x + 0.42 * cos(w), y + 0.42 * sin(w) },
			0.36,
			SPRINKLE[k % 5 + 1]
		)
	end
	door(p, 0, -1.6, 3.6, 5.6)
	window(p, -4.6, 3, 1.25)
	window(p, 4.6, 3, 1.25)
	foot(p, -17, -2, -1.6, 0.95)
	foot(p, 2.4, 18, -1.6, 0.95)
end

-- Glass is a pale wall with what is in it; nothing shines through.
-- Where the lake begins: it has bays, one for each that needs it.
local BAYS = {
	{ 2, -1.6, 13 },
	{ 47, -1, 15 },
	{ 93, 6, 8 },
	{ 140, -1.8, 14 },
	{ 186, 5.8, 6.5 },
	{ 232, -1.4, 14 },
	{ 278, 8.4, 20 },
	{ 322, -1.6, 12 },
}

local function shore(az: number): number
	local a = rad(az)
	local el = -17.4 + 0.5 * sin(5 * a + 1) + 0.35 * sin(13 * a)
	for _, b in BAYS do
		local d = ((az - b[1] + 180) % 360 - 180) / b[3]
		el += b[2] * math.exp(-d * d * d * d)
	end
	return el
end

local GLASS: Tones = { rgb(0xF4FFF8), rgb(0xCDEBDD), rgb(0x96C6B8) }

local function harbour(c: any)
	local p = pen(c, 278, GROUND, NEAR, 0)
	-- The tall one: three flavours, a straw, a wafer.
	do
		local x, high = -9, 15
		local R = curve({ -1, 2.9, 0, 3, high, 4.4, high + 2, 4.6 })
		p.part(function()
			p.rod({ x + 1, 12, x + 3.4, 24.4, x + 6.2, 25.6 }, 1, CREAM[1])
			for k = 0, 6 do
				local t = k / 6
				p.line({ x + 1.4 + 1.8 * t, 15 + 9.2 * t, x + 2.2 + 1.8 * t, 14.9 + 9.2 * t }, 0.5, JAM[2])
			end
			p.line({ x + 4.6, 24.5, x + 4.4, 25.3 }, 0.5, JAM[2])
		end)
		p.part(function()
			p.lathe(x, -0.6, R, 0, high, GLASS, 0.14)
			p.oval(x, -0.7, 3.8, 0.8, GLASS[2])
		end)
		local function inside(h: number): number
			return R(h) - 0.5
		end
		for _, l in { { 0.8, 4.6, JAM }, { 4.6, 8.8, CUSTARD }, { 8.8, 12, CHOCOLATE }, { 12, 14.6, BERRY } } do
			p.lathe(x, -0.6, inside, l[1], l[2], l[3], 0.14)
		end
		p.line({ x - 2.7, 2.2, x - 3.4, 11.4 }, 0.42, GLASS[1], 0.95)
		whipped(p, x, 15.2, 4.3, 3)
		cherry(p, x - 0.3, 21.2, 1.15)
	end
	-- The coupe: a foot, a bowl, three scoops and sauce.
	do
		local x = 6
		scoop(p, x - 3.4, 9.6, 3.6, BERRY)
		scoop(p, x + 3.6, 9.4, 3.5, PISTACHIO)
		p.part(function() -- a fan of wafer behind
			local points = { x + 3, 10 }
			for k = 0, 6 do
				local a = rad(30 + 60 * k / 6)
				table.insert(points, x + 3 + 10 * cos(a))
				table.insert(points, 10 + 9.4 * sin(a))
			end
			p.poly(points, WAFFLE[2])
			for k = 1, 5 do
				local a = rad(30 + 10 * k)
				p.line({ x + 3, 10, x + 3 + 9.6 * cos(a), 10 + 9 * sin(a) }, 0.22, WAFFLE[3])
			end
		end)
		scoop(p, x + 3.6, 9.4, 3.5, PISTACHIO)
		scoop(p, x, 12, 3.9, CREAM)
		local function dome(h: number): number
			return 3.75 * sqrt(max(1 - (h / 3.4) ^ 2, 0.02))
		end
		p.part(function()
			p.glaze(x, 13.6, dome, 2, CHOCOLATE, 0.1, 0.45, 2.4, 5, 4)
		end)
		cherry(p, x, 18.3, 1.2)
		local R = curve({ 0, 1.1, 1.6, 4, 4, 6.4, 6.2, 7.3 })
		p.part(function()
			p.oval(x, -0.8, 4, 0.95, GLASS[3])
			p.dot(x - 0.3, -0.6, 3.6, 0.7, GLASS[2])
			p.lathe(x, -0.6, curve({ 0, 1.7, 1, 0.7, 3, 0.6, 5, 1.2 }), 0, 5, GLASS, 0.1)
			p.lathe(x, 4, R, 0, 6.2, GLASS, 0.12)
		end)
		p.line({ x - 5.6, 8.9, x - 4.4, 7, x - 2.8, 5.7 }, 0.5, GLASS[1])
		p.line({ x - 7.1, 10.2, x + 7.1, 10.2 }, 0.4, GLASS[1])
	end
	-- The pier.
	p.part(function()
		for k = 0, 6 do
			p.rod({ -14 + k * 5, -2, -14 + k * 5, -5.6 }, 0.8, CHOCOLATE[2])
		end
		p.box(-17, -3, 18, -1.3, 0.3, WAFFLE)
	end)
	for k = 0, 21 do
		p.line({ -16.2 + k * 1.6, -2.9, -16.2 + k * 1.6, -1.6 }, 0.17, WAFFLE[3])
	end
end

local function macaroon(p: any, x: number, y: number, r: number, of: Tones)
	p.part(function()
		p.lump(x, y + r * 0.3, r, r * 0.34, of)
		p.box(x - r * 0.94, y + r * 0.3, x + r * 0.94, y + r * 0.56, r * 0.1, CREAM)
		p.lump(x, y + r * 0.74, r, r * 0.42, of)
		for k = -4, 4 do
			p.oval(x + k * r * 0.22, y + r * 0.6, r * 0.12, r * 0.08, of[2])
		end
	end)
end

local function roll(c: any)
	shade(c, 322, 0, 23)
	local p = pen(c, 322, GROUND, NEAR, 0)
	for i, q in
		{
			{ -14, 3.7, BERRY },
			{ -13.6, 3.6, PISTACHIO },
			{ -14.2, 3.4, CUSTARD },
			{ -13.8, 3.2, CHOCOLATE },
			{ -14, 2.9, BERRY },
		}
	do
		macaroon(p, q[1], -1.2 + (i - 1) * 3.4, q[2], q[3])
	end
	for i, q in { { 16, 3, CUSTARD }, { 16.4, 2.8, BERRY }, { 15.9, 2.6, MINT } } do
		macaroon(p, q[1], -1.2 + (i - 1) * 2.9, q[2], q[3])
	end
	-- The roll lies on its side; we look at its end.
	local x, y, r = -2, 6.6, 7.8
	p.part(function()
		p.poly({ x, y - r, x + 11, y - r * 0.8, x + 11, y + r * 0.82, x, y + r }, SPONGE[3])
		p.oval(x + 11, y + 0.1, r * 0.42, r * 0.81, SPONGE[3])
		p.oval(x, y, r, r, SPONGE[2])
	end)
	p.part(function()
		local points = {
			x - r * 0.2,
			y + r * 0.96,
			x + r * 0.3,
			y + r * 1.03,
			x + 11,
			y + r * 0.86,
			x + 13.4,
			y + r * 0.6,
		}
		for k = 40, 0, -1 do
			local t = k / 40
			local v = t * 4.6
			local f = (v % 1) * 2 - 1
			table.insert(points, x + r * 0.5 + t * (12.4 - r * 0.42))
			table.insert(
				points,
				y + r * (0.62 - 0.12 * t) - 3.4 * luck(floor(v), 8) * max(1 - f * f, 0) ^ 0.4
			)
		end
		p.poly(points, CHOCOLATE[2])
	end)
	p.line({ x + 3, y + r * 0.88, x + 11, y + r * 0.72 }, 0.7, CHOCOLATE[1])
	for k = 1, 26 do -- the crumb of its side, and light on it
		local u, v = luck(k, 21), luck(k, 22)
		p.dot(x + 6.6 + u * 7, y + r * (0.32 - 1 * v) * (1 - 0.12 * u), 0.3, 0.18, GINGER[2], 0.8)
	end
	p.line({ x + 8.2, y + 1.4, x + 13.6, y + 1 }, 1.1, SPONGE[2], 0.55)
	p.part(function()
		p.oval(x, y, r, r, SPONGE[2])
		p.dot(x - 0.1, y + 0.1, r * 0.93, r * 0.93, SPONGE[1])
	end)
	for pass = 1, 2 do
		local list = {}
		for k = 0, 90 do
			local t = k / 90
			local a = rad(-50 + 900 * t)
			local q = r * (0.05 + 0.83 * t)
			table.insert(list, x + q * cos(a))
			table.insert(list, y + q * sin(a))
		end
		p.line(list, if pass == 1 then 1.05 else 0.5, if pass == 1 then CREAM[1] else JAM[2])
	end
	whipped(p, x + 4.6, y + r * 1.02, 1.5, 2)
	strawberry(p, x + 4.6, y + r * 1.18, 1)
	whipped(p, x + 9, y + r * 0.92, 1.3, 2)
	strawberry(p, x + 9, y + r * 1.06, 0.85)
	foot(p, -18.4, -8, -1.7, 0.8)
	foot(p, -6, 19, -1.5, 0.85)
end

-- ─── The land ───────────────────────────────────────────────────────────────────────

-- Small things, by number, for the distance and between the great ones.
local function small(c: any, kind: number, az: number, el: number, size: number, far: number)
	local p = pen(c, az, el, size, far, 0.17)
	if kind == 1 then
		pudding(p, 0, -1, 6, 8.6, CUSTARD, CARAMEL, az)
	elseif kind == 2 then
		cupcake(p, 0, -1, 4.8, JAM, CREAM, 3)
		cherry(p, 0, 10.4, 0.95)
	elseif kind == 3 then
		tower(p, -2.6, -1, 5, 2.8, 4.6, BERRY, 1)
		tower(p, 2.8, -1, 4, 2.8, 4.2, CHOCOLATE, 1)
		tower(p, 0, -1, 8, 3.4, 5.6, CREAM, 1, JAM[2])
	elseif kind == 4 then
		lollipop(p, -3, -1, 6.6, 2.5, BERRY, 6)
		lollipop(p, 2.8, -1, 8.4, 2.9, JAM, 6)
		lollipop(p, 0, -1, 4.4, 2, CUSTARD, 6)
	elseif kind == 5 then
		pudding(p, 0, -1, 7, 8, CUSTARD, CREAM, az)
		whipped(p, 0, 7.4, 3, 3)
	elseif kind == 6 then
		gingerhouse(p, -2.6, -1, 5.2, CREAM)
		gingerhouse(p, 3, -1, 4.2, BERRY)
	end
end

local FAR = {
	{ 3, 24, 1, 0.62 },
	{ 1, 33, 1.5, 0.7 },
	{ 5, 66, 1, 0.8 },
	{ 2, 75, 1.5, 0.66 },
	{ 1, 111, 1, 0.75 },
	{ 3, 121, 1.5, 0.75 },
	{ 5, 157, 1.5, 0.8 },
	{ 1, 167, 0.5, 0.66 },
	{ 3, 205, 1.2, 0.72 },
	{ 1, 214, 1.5, 0.85 },
	{ 2, 251, 1.4, 0.7 },
	{ 1, 260, 1, 0.8 },
	{ 5, 296, 1, 0.78 },
	{ 3, 305, 1.5, 0.7 },
	{ 1, 341, 1.4, 0.9 },
	{ 2, 349, 0.5, 0.6 },
}
local HALFWAY = {
	{ 6, 25, -3.4, 0.8 },
	{ 4, 70, -3.6, 0.95 },
	{ 2, 116, -3.8, 0.85 },
	{ 1, 162, -3.6, 0.9 },
	{ 6, 209, -3.4, 0.85 },
	{ 4, 256, -3.8, 0.95 },
	{ 1, 299, -3.8, 0.85 },
	{ 6, 344, -3.4, 0.75 },
}

-- Hills of icing: a light edge, and deeper below.
local function hills(
	c: any,
	rng: any,
	count: number,
	low: number,
	high: number,
	foot0: number,
	light: Color3,
	colour: Color3,
	below: Color3
)
	local top = Brushes.bank(rng, count, low, high)
	c:Ridge({ top = top, low = foot0, colour = light, below = colour, fade = 1.6 })
	c:Ridge({
		top = function(az)
			return top(az - 0.5) - 0.7
		end,
		low = foot0,
		colour = colour,
		below = below,
		fade = 6,
	})
end

-- ─── The lake ───────────────────────────────────────────────────────────────────────

local LAKE = curve({ -90, 0, -60, 0.24, -36, 0.66, -20, 1 })

local function lake(el: number): Color3
	return DEEP:Lerp(SHALLOW, clamp(LAKE(el), 0, 1))
end

-- The lake is flat and one deep below us: a place on it, x to the right of azimuth 0 and y ahead.
local function onlake(x: number, y: number): (number, number)
	return deg(math.atan2(x, y)), -deg(math.atan2(1, sqrt(x * x + y * y)))
end

-- A ribbon of cream on it that winds around (az, away), from its edge inwards.
local function ribbon(
	c: any,
	az: number,
	away: number,
	r: number,
	from: number,
	turns: number,
	wide: number,
	cream: number,
	inner: number
)
	local cx, cy = away * sin(rad(az)), away * cos(rad(az))
	local steps = ceil(abs(turns) * 30)
	local points, last = {}, az
	for pass = 1, 2 do
		for k = 0, steps do
			local t = if pass == 1 then k / steps else 1 - k / steps
			local a = rad(from + 360 * turns * t)
			local q = r * (1 - (1 - inner) * t)
				+ (if pass == 1 then 1 else -1) * wide * sin(pi * min(t * 1.02, 1)) ^ 0.7 * (1 - 0.4 * t)
			local x, e = onlake(cx + q * cos(a), cy + q * sin(a))
			x = last + (x - last + 180) % 360 - 180
			last = x
			table.insert(points, x)
			table.insert(points, e)
		end
	end
	local _, el = onlake(cx, cy)
	c:Fill(points, lake(el):Lerp(rgb(0xFFE3BC), cream))
end

-- Light on it, flat and far out.
local function glints(c: any)
	for k = 1, 46 do
		local az = k * 137.508 + 20
		local el = -20.4 - 11 * luck(k, 31) ^ 1.4
		if el < shore(az) - 2.4 then
			local long = 1.4 + 2.6 * luck(k, 32)
			local colour = lake(el):Lerp(rgb(0xFFD9A8), 0.34)
			c:Oval(az, el, long, 0.16, colour)
			c:Oval(az + long * 0.5, el - 0.55, long * 0.5, 0.12, colour)
		end
	end
end

local function swirls(c: any)
	-- { azimuth, how far, size, first angle, which way }
	for _, s in
		{
			{ 18, 1.35, 0.4, 20, 1 },
			{ 66, 1.75, 0.5, 200, -1 },
			{ 108, 1.2, 0.36, 90, 1 },
			{ 150, 1.7, 0.5, 300, 1 },
			{ 196, 1.3, 0.4, 140, -1 },
			{ 243, 1.8, 0.52, 40, 1 },
			{ 287, 1.25, 0.38, 240, -1 },
			{ 333, 1.75, 0.5, 120, 1 },
		}
	do
		local calm = if s[2] < 1.5 then 0.8 else 1
		for k = 0, 1 do
			ribbon(c, s[1], s[2], s[3] * 1.22, s[4] + 180 * k, s[5] * 0.5, s[3] * 0.045, 0.16 * calm, 0.95)
			ribbon(c, s[1], s[2], s[3], s[4] + 180 * k, s[5] * 1.15, s[3] * 0.115, 0.24 * calm, 0.1)
			ribbon(
				c,
				s[1],
				s[2],
				s[3],
				s[4] + 180 * k + 6 * s[5],
				s[5] * 1.1,
				s[3] * 0.062,
				0.56 * calm,
				0.12
			)
		end
	end
	-- Right below us one great slow one, hardly to be seen.
	for k = 0, 2 do
		for i = 1, 5 do
			ribbon(c, 0, 0.0001, 0.74, k * 120 + i * 0.6, 0.62, 0.056 - i * 0.008, 0.05 * i, 0.2)
		end
	end
end

-- Something round and flat that swims: seen from above the more the steeper we look.
local function float(c: any, kind: string, az: number, el: number, r: number)
	local flat = sin(rad(-el))
	local dim = smooth(-42, -66, el) * 0.24
	local p = pen(c, az, el, 1, 0, 0.2)
	local function calm(of: Tones): Tones
		return { of[1]:Lerp(DEEP, dim), of[2]:Lerp(DEEP, dim), of[3]:Lerp(DEEP, dim) }
	end
	local thick = r * (if kind == "marshmallow" then 0.75 else 0.24) * cos(rad(-el))
	-- The cream around it, and the wave it makes.
	c:Oval(az, el - thick * 0.6, r * 1.5, r * 1.42 * flat, lake(el):Lerp(rgb(0xFFE3BC), 0.16))
	local cream = calm(CREAM)
	p.part(function()
		local count = ceil(r * 5)
		for k = 0, count - 1 do
			local a = k / count * 2 * pi
			local s = r * (0.17 + 0.09 * luck(az, k))
			p.oval(r * 1.05 * cos(a), -thick + r * 1.05 * flat * sin(a), s * 1.2, s * 0.85, cream[2])
			p.dot(
				r * 1.05 * cos(a) - s * 0.2,
				-thick + r * 1.05 * flat * sin(a) + s * 0.24,
				s * 0.75,
				s * 0.46,
				cream[1]
			)
		end
	end)
	local of =
		calm(if kind == "marshmallow" then { rgb(0xFFF3EA), rgb(0xFFD9DC), rgb(0xEFA9B4) } else BISCUIT)
	local function side(colour: Color3, from: number, to: number)
		local points = {}
		for k = 0, 20 do
			local u = from + (to - from) * k / 20
			table.insert(points, u * r)
			table.insert(points, -thick - r * flat * sqrt(max(1 - u * u, 0)))
		end
		table.insert(points, to * r)
		table.insert(points, 0)
		table.insert(points, from * r)
		table.insert(points, 0)
		p.poly(points, colour)
	end
	p.part(function()
		side(of[2], -1, 1)
		p.oval(0, 0, r, r * flat, of[2])
	end)
	side(of[3], 0.1, 1)
	p.dot(0, 0, r, r * flat, of[1])
	if kind == "marshmallow" then
		p.dot(r * 0.12, -r * flat * 0.12, r * 0.8, r * 0.78 * flat, of[2], 0.6)
		p.dot(-r * 0.05, r * flat * 0.05, r * 0.76, r * 0.74 * flat, of[1])
		return
	end
	p.dot(r * 0.04, -r * flat * 0.05, r * 0.86, r * 0.84 * flat, of[2])
	if kind == "biscuit" then
		for k = 0, 12 do
			local a, q = k * 2.399, r * 0.72 * sqrt((k + 0.4) / 13)
			p.dot(q * cos(a), q * sin(a) * flat, r * 0.06, r * 0.06 * flat, of[3])
		end
		for k = 0, 23 do
			local a = k / 24 * 2 * pi
			p.dot(r * 0.93 * cos(a), r * 0.93 * sin(a) * flat, r * 0.05, r * 0.05 * flat, of[3], 0.8)
		end
	else
		local dark = calm(CHOCOLATE)
		for k = 0, 8 do
			local a, q = k * 2.399 + 1, r * 0.72 * sqrt((k + 0.5) / 9)
			local s = r * (0.1 + 0.07 * luck(az, k))
			p.dot(q * cos(a), q * sin(a) * flat, s, s * 0.9 * flat, dark[3])
			p.dot(
				q * cos(a) - s * 0.25,
				q * sin(a) * flat + s * 0.25 * flat,
				s * 0.6,
				s * 0.45 * flat,
				dark[2]
			)
		end
	end
end

local function boat(c: any, az: number, el: number, size: number, sail: Tones, way: number)
	local p = pen(c, az, el, size, 0, 0.2)
	c:Oval(az, el - 0.2 * size, 4.6 * size, 0.95 * size, lake(el):Lerp(rgb(0xFFE3BC), 0.3))
	c:Oval(az, el - 0.35 * size, 3.7 * size, 0.7 * size, lake(el):Lerp(CHOCOLATE[3], 0.5))
	p.part(function()
		p.rod({ 0, 0.8, 0, 6.8 }, 0.28, GINGER[2])
	end)
	for side, tones in { [1] = sail, [-1] = CREAM } do
		p.part(function()
			local s, long, high = side * way, if side == 1 then 3.2 else 2, if side == 1 then 6.4 else 5
			local points = { s * 0.3, 1.8 }
			for k = 0, 8 do -- its belly
				local t = k / 8
				table.insert(points, s * (0.3 + (long * (1 - t)) + 0.5 * sin(pi * t)))
				table.insert(points, 1.8 + (high - 1.8) * t)
			end
			p.poly(points, tones[2])
			p.flat({ s * 0.3, 1.8, s * (0.3 + long * 0.42), 1.8, s * 0.36, high }, tones[1])
		end)
	end
	p.part(function()
		p.poly(soften({ -3.4, 1.4, 3.4, 1.4, 2.4, -0.3, -2.4, -0.3 }, 1), WAFFLE[2])
	end)
	for k = -2, 2 do
		p.line({ k * 1.1 - 0.4, 1.2, k * 1.1 + 0.3, -0.15 }, 0.16, WAFFLE[3])
		p.line({ k * 1.1 + 0.4, 1.2, k * 1.1 - 0.3, -0.15 }, 0.16, WAFFLE[3])
	end
	p.line({ -3.1, 1.32, 3.1, 1.32 }, 0.42, CREAM[1])
end

local function chocolate(c: any)
	-- A beach of crumbs, then the lake.
	c:Ridge({
		top = function(az)
			return max(shore(az) + 2.3 + 0.5 * sin(rad(az * 9)), shore(az + 1.4) + 1.2, shore(az - 1.4) + 1.2)
		end,
		low = -24,
		colour = BISCUIT[1],
		below = BISCUIT[2],
		fade = 2.4,
	})
	c:Ridge({ top = shore, low = -90, colour = SHALLOW, fade = 1 })
	c:Field(-90, -20, 1.6, function(_, el)
		local q = lake(el)
		return q.R, q.G, q.B, 1
	end)
	-- Broad lazy shades in it.
	c:Field(-90, -21, 1.6, function(az, el)
		local away = 1 / math.tan(rad(clamp(-el, 1, 89.9)))
		local x, y = away * sin(rad(az)), away * cos(rad(az))
		local n = math.noise(x * 1.3 + 4, y * 1.3 + math.noise(x, y, 3) * 1.5, 1.7)
		local a = clamp(abs(n) * 0.5, 0, 0.2) * smooth(-21, -26, el)
		if n > 0 then
			return 0.86, 0.58, 0.36, a
		end
		return 0.36, 0.17, 0.11, a
	end)
end

-- The rim: cream in a row where the lake begins.
local function rim(c: any, seed: number)
	local list = {}
	local az, i = 0, 0
	while az < 360 do
		i += 1
		local r = 0.7 + 0.7 * luck(i, seed)
		table.insert(list, { az, shore(az), r })
		local steep = (shore(az + 0.4) - shore(az - 0.4)) / 0.8
		az += r * 1.7 / sqrt(1 + steep * steep)
	end
	for pass = 1, 4 do
		for _, q in list do
			local a, el, r = q[1], q[2], q[3]
			if abs(a - 186) < 4.4 or abs(a - 93) < 4.4 then
				continue -- there it flows
			elseif pass == 1 then
				c:Oval(a, el - r * 0.5, r * 1.7, r * 1, rgb(0x8A4A2C))
			elseif pass == 2 then
				c:Oval(a, el, r * 1.42, r * 0.95, CREAM[3])
			elseif pass == 3 then
				c:Oval(a - 0.1, el + 0.12, r * 1.3, r * 0.82, CREAM[2])
			else
				c:Oval(a - 0.3, el + 0.3, r * 0.85, r * 0.42, CREAM[1])
			end
		end
	end
end

-- Small things in front, on the icing and the crumbs.
local function gumdrop(p: any, x: number, y: number, r: number, of: Tones)
	local R = curve({ 0, r, r * 0.7, r * 0.86, r * 1.25, r * 0.45, r * 1.4, r * 0.1 })
	p.part(function()
		p.lathe(x, y, R, 0, r * 1.4, of, 0.2)
	end)
	for k = 1, 9 do
		p.dot(x + (luck(k, x) - 0.5) * r * 1.2, y + r * (0.05 + 0.95 * luck(k, r)), 0.12, 0.12, CREAM[1], 0.8)
	end
end

local function garden(c: any)
	local function at(az: number, el: number, size: number?): any
		return pen(c, az, el, size or 1, 0, 0.2)
	end
	-- Biscuits to step on, from the gate of the castle down to the beach.
	for k, x in { 0.3, 1.6, 1.2, -0.6, -2.2 } do
		local y, r = -9.6 - k * 1.35, 0.95 + k * 0.17
		local p = at(2 + x, y)
		p.part(function()
			p.oval(0, -0.2, r, r * 0.4, BISCUIT[3])
			p.oval(0, 0, r, r * 0.4, BISCUIT[2])
		end)
		p.dot(-0.1, 0.05, r * 0.7, r * 0.22, BISCUIT[1])
	end
	for i, g in
		{
			{ 22, -11.6, 1.5, PISTACHIO },
			{ 24.6, -12.2, 1.1, BERRY },
			{ 69, -12, 1.4, CUSTARD },
			{ 71.6, -11.4, 1.1, JAM },
			{ 113.6, -11.6, 1.2, MINT },
			{ 116.4, -12.2, 1.6, BERRY },
			{ 163, -12, 1.4, CUSTARD },
			{ 165.4, -12.6, 1, JAM },
			{ 208.8, -11.8, 1.5, BERRY },
			{ 211.4, -12.5, 1.1, MINT },
			{ 254, -12.2, 1.4, JAM },
			{ 303, -12, 1.4, PISTACHIO },
			{ 344, -12, 1.5, JAM },
			{ 346.6, -12.6, 1.1, CUSTARD },
		}
	do
		c:Oval(g[1] + 0.3, g[2] - 0.2, g[3] * 1.5, g[3] * 0.5, rgb(0x4E9C78), 0.55, 0.6)
		gumdrop(at(g[1], g[2]), 0, 0, g[3], g[4])
		if i % 4 == 1 then
			cane(at(g[1] - 3.2, g[2] - 0.6), 0, 0, 3, 0.5, 0.75)
		end
	end
	-- Hundreds and thousands instead of flowers.
	local COLOURS = { JAM[2], CUSTARD[1], BERRY[2], CREAM[1], CHOCOLATE[2] }
	for k = 1, 110 do
		local az = k * 137.508
		local el = -9.6 - 5 * luck(k, 2)
		if el > shore(az) + 3.4 then
			local w = luck(k, 5) * pi
			local dx, dy = 0.42 * cos(w), 0.24 * sin(w)
			c:Line({ az - dx + 0.1, el - dy - 0.14, az + dx + 0.1, el + dy - 0.14 }, 0.32, rgb(0x5FAE86), 0.8)
			c:Line({ az - dx, el - dy, az + dx, el + dy }, 0.3, COLOURS[k % 5 + 1])
		end
	end
end

return {
	Turn = 0,

	Paint = function(c: any, _look: any, rng: any)
		c:Sweep(air())
		icecream(c, rng)

		-- ─── Clouds of spun sugar ───────────────────────────────────────────────
		for i, s in
			{
				{ 16, 9, 4.6, 0.35 },
				{ 67, 13, 6.2, 0.14 },
				{ 101, 21.5, 3.6, 0.3 },
				{ 120, 8, 4.6, 0.35 },
				{ 159, 17, 5.8, 0.14 },
				{ 199, 9, 4.4, 0.35 },
				{ 214, 5, 4, 0.4 },
				{ 254, 12.5, 6.2, 0.14 },
				{ 288, 21.5, 3.6, 0.3 },
				{ 311, 8, 4.6, 0.35 },
				{ 341, 16, 6, 0.14 },
			}
		do
			spun(c, s[1], s[2], s[3], i, s[4], 1.5)
		end

		-- ─── Far away ───────────────────────────────────────────────────────────
		for _, f in FAR do
			small(c, f[1], f[2], f[3], 0.85, f[4])
		end
		hills(c, rng, 26, -2.6, 0.6, -10, rgb(0xEFF8E0), rgb(0xD3EFD4), rgb(0xBFE4C6))
		for _, h in HALFWAY do
			small(c, h[1], h[2], h[3], h[4], 0.2)
		end
		hills(c, rng, 22, -6.6, -3.4, -14, rgb(0xE2F5C8), rgb(0xB8E3B2), rgb(0x9AD2A6))
		floss(c, 24.5, 21, 4.4, 21, 0, -0.5)
		floss(c, 118.5, 21, 4.4, 22, 0, 0.5)
		floss(c, 209, 21, 4.4, 23, 0, -0.4)
		floss(c, 301, 21, 4.4, 24, 0, 0.5)

		-- ─── Near ───────────────────────────────────────────────────────────────
		hills(c, rng, 18, -10.4, -7.4, -24, rgb(0xD2EEAC), rgb(0x9FD89C), rgb(0x74BE90))
		chocolate(c)
		glints(c)
		swirls(c)
		rim(c, 4)
		castle(c)
		mountains(c)
		cake(c)
		wheel(c)
		wood(c)
		fortress(c)
		harbour(c)
		roll(c)
		garden(c)

		-- ─── On the lake ────────────────────────────────────────────────────────
		for _, f in
			{
				{ "marshmallow", 24, -31, 3.6 },
				{ "marshmallow", 31, -36, 2.6 },
				{ "biscuit", 84, -35, 5 },
				{ "chips", 128, -27, 3.6 },
				{ "marshmallow", 172, -34, 3.4 },
				{ "biscuit", 216, -28, 3.8 },
				{ "chips", 262, -37, 5 },
				{ "marshmallow", 312, -29, 3.2 },
				{ "marshmallow", 319, -34, 2.6 },
				{ "chips", 2, -50, 5 },
				{ "biscuit", 128, -53, 5 },
				{ "marshmallow", 238, -52, 4 },
			}
		do
			float(c, f[1], f[2], f[3], f[4])
		end
		-- Islands somebody lives on.
		local p = pen(c, 84.6, -34.4, 0.62, 0)
		gingerhouse(p, 1.4, 0, 5, CREAM)
		lollipop(p, -4, -0.6, 5, 2, JAM, 6)
		p = pen(c, 216.4, -27.6, 0.5, 0)
		lollipop(p, 0.6, 0, 7.4, 2.7, BERRY, 6)
		lollipop(p, -3, -0.4, 4.4, 1.9, MINT, 6)
		boat(c, 52, -26, 1, BERRY, 1)
		boat(c, 152, -28, 1.05, CUSTARD, -1)
		boat(c, 268, -19.5, 0.85, JAM, 1)
		boat(c, 292, -22.5, 1, CUSTARD, -1)
		boat(c, 350, -29, 1.1, MINT, -1)
	end,
}
