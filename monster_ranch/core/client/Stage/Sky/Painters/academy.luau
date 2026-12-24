--!native
-- Star Academy: a school of magic in a green night. Petrol green above, pale lime where the sky meets the land, and over all of it
-- northern lights: sheets of mint and lime that hang in folds, with a hem of rose.
--
-- Where what stands (azimuth): 330 the moon with a hat on its horn (33 high), 20 the school (from the glass house at 353 to the
-- observatory at 57), 82 the lake with the paper boats and three garlands of candles, 120 the village with the hat shop, 158 the
-- stadium of clouds and the tents of those who watch, 205 the cauldron that has boiled over, 222 the stairs that turn, 245 the dark
-- forest, 287 the houses that float and the ring of old stones, 313 the owl on his tower, 327 the pumpkins, 336 the cat.
-- Above 36: an owl (24, 60), a hat (104, 52), a key (172, 50) and a frog with a crown (250, 54) in the stars. Below: the pond that
-- mirrors the moon (330, -37), the labyrinth (14, -47), four villages (74, 150, 206 and 272) between the clouds.
-- All light comes from the moon: whatever stands to its right is bright on the left side, and the other way round. Warm light is
-- somebody at home.
-- Whoever looks twice: one pupil flies backwards, one has lost his hat and nearly his broom, the ghost is afraid of a mouse, and
-- the cat has been turned into a teapot as far as the middle.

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

local STONE: Tones = { rgb(0xB9E0B4), rgb(0x669E8C), rgb(0x35696C) }
local PLUM: Tones = { rgb(0xA673CC), rgb(0x70429E), rgb(0x452A70) }
local WINE: Tones = { rgb(0xEE6E80), rgb(0xB8355C), rgb(0x78244E) }
local TEAL: Tones = { rgb(0x5CCDB0), rgb(0x1E8E82), rgb(0x125C62) }
local GOLD: Tones = { rgb(0xFFF2B0), rgb(0xFFCB4E), rgb(0xD88C32) }
local WOOD: Tones = { rgb(0xDDA468), rgb(0xA86A40), rgb(0x693E38) }
local CREAM: Tones = { rgb(0xFFFCEC), rgb(0xFBEBC4), rgb(0xC9B794) }
local PLASTER: Tones = { rgb(0xF0E6B6), rgb(0xBDB78E), rgb(0x748668) }
local CAT: Tones = { rgb(0xFFCB8C), rgb(0xF4A457), rgb(0xBC6A3C) }
local BUNNY: Tones = { rgb(0xFFFFFF), rgb(0xF4EADF), rgb(0xB9B6BC) }
local OWL: Tones = { rgb(0xD2A070), rgb(0x9A6440), rgb(0x633C32) }
local LEAF: Tones = { rgb(0x84D68C), rgb(0x34A07A), rgb(0x17665E) }
local DARK: Tones = { rgb(0x2C8472), rgb(0x175A56), rgb(0x0D3E43) } -- trees near by
local ROCK: Tones = { rgb(0x9FD0A6), rgb(0x568C80), rgb(0x2C5C60) }
local IRON: Tones = { rgb(0x5F9793), rgb(0x2B5A62), rgb(0x153843) }
local FOAM: Tones = { rgb(0xEBFFA6), rgb(0xA6EE5E), rgb(0x5BBF4E), rgb(0x25803F) }
local CLOUD: Tones = { rgb(0xE6FAC8), rgb(0xA9E2B0), rgb(0x5CB292), rgb(0x2A7A6E) }

local INK = rgb(0x0A2A33)
local GLOW = rgb(0xFFDA66)
local EMBER = rgb(0xF0903A)
local LIME = rgb(0xD6F4A6)
local WHITE = Color3.new(1, 1, 1)

local MOON, MOONUP = 330, 33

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

-- A soft hill of 1 around a place.
local function bump(az: number, at: number, wide: number, flat: number?): number
	return exp(-(apart(az, at) / wide) ^ (flat or 2))
end

-- On which side of a thing the moon stands: -1 left, 1 right.
local function moonward(az: number): number
	return if (az - MOON) % 360 < 180 then -1 else 1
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

-- Two rows of points, the second one walked back.
local function join(over: { number }, under: { number }): { number }
	local list = table.clone(over)
	for i = #under - 1, 1, -2 do
		table.insert(list, under[i])
		table.insert(list, under[i + 1])
	end
	return list
end

-- ─── The air ────────────────────────────────────────────────────────────────────────

local AIR = {
	{ -90, rgb(0x0E4A48) },
	{ -40, rgb(0x155C54) },
	{ -14, rgb(0x4CA47C) },
	{ -4, rgb(0xCDF0A2) },
	{ 2, LIME },
	{ 7, rgb(0xB4E69C) },
	{ 13, rgb(0x7CCB90) },
	{ 20, rgb(0x46A680) },
	{ 29, rgb(0x20806C) },
	{ 40, rgb(0x11625A) },
	{ 56, rgb(0x0B4C4A) },
	{ 90, rgb(0x083F40) },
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

local STARS = { rgb(0xFFF6D8), rgb(0xFFE3A2), rgb(0xE8FFD8), rgb(0xFFCF8C) }

local function stars(c: any)
	local from = sin(rad(9))
	for k = 1, 2300 do
		local up = from + (1 - from) * luck(k, 1)
		local el = deg(math.asin(up))
		local r = 0.075 + 0.15 * luck(k, 2) ^ 5
		c:Disc(
			360 * luck(k, 3),
			el,
			r,
			STARS[1 + k % 4],
			min(smooth(8, 30, el) * (0.35 + 0.65 * luck(k, 4)) * (if el > 60 then 1.3 else 1), 1)
		)
	end
	for k = 1, 24 do
		local el = deg(math.asin(0.42 + 0.55 * (k - 0.5) / 24))
		local az = k * 137.508 + 20
		if apart(az, MOON) < 20 and el < 48 then
			continue
		end
		local size = 0.9 + 0.7 * luck(k, 7)
		c:Glow(az, el, size * 1.9, size * 1.9, rgb(0xFFE7A8), 0.5)
		c:Shape(az, el, Brushes.star(4, size, size * 0.2), rgb(0xFFF6D8))
	end
end

-- Northern lights as they are: sheets of light that stand upright high over the land, along winding lines. A step of such a line
-- lights up one column of the sky, from its hem to its top; where the sheet is seen from the side there are more steps in a
-- column, so the folds become bright by themselves.
local COLS, ROWS = 512, 128
local CELL = 360 / COLS

type Sheet = {
	from: { number }, -- x to the right, y ahead, the hem flies 1 high
	to: { number },
	bend: number, -- how far its middle is pushed to the left of its way
	folds: number,
	deep: number,
	tall: number,
	strong: number,
	seed: number,
}

local SHEETS: { Sheet } = {
	{
		from = { -2.9, 1 },
		to = { 2.5, 1.2 },
		bend = 0.5,
		folds = 6,
		deep = 0.21,
		tall = 2.9,
		strong = 1.15,
		seed = 3,
	},
	{
		from = { 1.9, 1.5 },
		to = { 1, -3 },
		bend = -0.45,
		folds = 6,
		deep = 0.2,
		tall = 2.7,
		strong = 1.05,
		seed = 11,
	},
	{
		from = { 1.4, -2 },
		to = { -3, -0.7 },
		bend = -0.3,
		folds = 6,
		deep = 0.22,
		tall = 2.9,
		strong = 1.1,
		seed = 23,
	},
	{
		from = { -1.9, -1.5 },
		to = { 1.5, 0.3 },
		bend = 0.34,
		folds = 5,
		deep = 0.15,
		tall = 2,
		strong = 0.8,
		seed = 37,
	},
}

local function lights(c: any)
	local much, rose, height =
		table.create(COLS * ROWS, 0), table.create(COLS * ROWS, 0), table.create(COLS * ROWS, 0)
	for _, s in SHEETS do
		local x0, y0, x1, y1 = s.from[1], s.from[2], s.to[1], s.to[2]
		local long = sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2)
		local ux, uy = (x1 - x0) / long, (y1 - y0) / long
		local bx, by
		local count = 2600
		for i = 0, count do
			local t = i / count
			local turn = t * s.folds * 2 * pi + s.seed
			local wide = s.deep * (0.6 + 0.6 * math.noise(t * 5, s.seed, 0.3))
			local side = s.bend * long * 0.5 * sin(pi * t)
				+ wide * sin(turn)
				+ wide * 0.35 * sin(turn * 2.7 + 1)
			local along = t * long + wide * 0.9 * sin(turn * 2 + 0.6)
			local x, y = x0 + ux * along - uy * side, y0 + uy * along + ux * side
			if bx then
				local r = max(sqrt(x * x + y * y), 0.2)
				local step = sqrt((x - bx) ^ 2 + (y - by) ^ 2)
				-- Fine rays, and slow swells in the whole sheet.
				local ray = 0.7
					+ 0.85 * math.noise(t * 95, s.seed, 0.5)
					+ 0.75 * math.noise(t * 11, s.seed, 7.5)
				local light = s.strong
					* max(ray, 0.06)
					* min(step / (r * rad(CELL)), 5)
					* smooth(0, 0.12, t)
					* smooth(1, 0.88, t)
				local tall = s.tall * (1 + 0.4 * math.noise(t * 40, s.seed, 3.5))
				local hem, top = deg(math.atan(1 / r)), deg(math.atan(tall / r))
				local column = deg(atan2(x, y)) % 360 / CELL
				local c0 = floor(column)
				local w1 = column - c0
				for row = max(0, floor((hem - 2.4) / CELL)), min(ROWS - 1, ceil(top / CELL)) do
					local el = (row + 0.5) * CELL
					local u = (el - hem) / (top - hem)
					local v, red
					if u < 0 then
						v = 0.75 * exp(-((hem - el) / 0.8) ^ 2)
						red = v * min(light, 1)
					else
						v = max(1 - u, 0) ^ 1.5 * (0.72 + 0.28 * exp(-(u / 0.16) ^ 2))
						red = v * exp(-((el - hem) / 1.3) ^ 2)
					end
					v *= light
					red *= light
					local at = row * COLS + c0 % COLS + 1
					local next = row * COLS + (c0 + 1) % COLS + 1
					much[at] += v * (1 - w1)
					much[next] += v * w1
					rose[at] += red * (1 - w1)
					rose[next] += red * w1
					height[at] += v * (1 - w1) * u
					height[next] += v * w1 * u
				end
			end
			bx, by = x, y
			if i % 100 == 0 then
				c.Pause()
			end
		end
	end
	c:Field(4, 89, 0.7, function(az, el)
		local row = clamp(el / CELL - 0.5, 0, ROWS - 1.001)
		local r0 = floor(row)
		local v = row - r0
		local col = floor(az / CELL + 0.5) % COLS
		local a, b = r0 * COLS + col + 1, (r0 + 1) * COLS + col + 1
		local m = much[a] * (1 - v) + much[b] * v
		if m < 0.004 then
			return 0.5, 1, 0.7, 0
		end
		local red = clamp((rose[a] * (1 - v) + rose[b] * v) / m * 1.5 - 0.1, 0, 1)
			* smooth(0.2, 0.75, m)
			* 0.85
		local up = clamp((height[a] * (1 - v) + height[b] * v) / m * 1.5, 0, 1)
		-- Lime at the foot, mint, and jade where it ends.
		local r = 0.80 + (0.30 - 0.80) * up
		local g = 1 + (0.90 - 1) * up
		local bl = 0.56 + (0.70 - 0.56) * up
		return r + (1 - r) * red,
			g + (0.52 - g) * red,
			bl + (0.67 - bl) * red,
			min(0.74 * (1 - exp(-m * 0.95)) + 0.3 * red, 0.82) * smooth(88, 74, el)
	end)
end

-- What the night makes of things far away.
local function hazeAt(az: number): Color3
	return rgb(0xB2E39C):Lerp(rgb(0xE2F5AC), bump(az, MOON, 55))
end

-- ─── A pen for one thing ────────────────────────────────────────────────────────────

-- Everything it draws stands on (az, el); x and y are degrees times size. far: 0 near to 1 lost in the haze. What stands in
-- p.part(fn) is drawn twice: first all of it a little larger and dark, which is its edge, then in colours. p.at(...) moves, turns,
-- shrinks and mirrors whatever fn draws. p.Sun: the side of the light, as the thing itself sees it.
local function pen(c: any, az: number, el: number, size: number, far: number, edge: number?): any
	local dark = false
	local thick = edge or 0.15
	local lit = moonward(az)
	local ox, oy, k, co, si, flip = 0, 0, size, 1, 0, 1
	local turned = 0
	local p: any = { c = c, Far = far, Sun = lit, Scale = size }
	local haze = hazeAt(az)
	local function tone(colour: Color3): Color3
		if far <= 0.35 then
			return colour:Lerp(haze, far * 1.1)
		end
		-- So far away that only light and dark are left, in green.
		local light = 0.3 * colour.R + 0.59 * colour.G + 0.11 * colour.B
		local pale = rgb(0x3F9A7C):Lerp(rgb(0xD9F5B4), smooth(0.15, 0.95, light))
		return pale:Lerp(haze, (far - 0.35) * 0.95)
	end
	local ink = if far > 0.35
		then rgb(0x3A9478):Lerp(haze, (far - 0.35) * 0.95)
		else INK:Lerp(haze, far * 1.1)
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
		if not dark and (far <= 0.35 or width > 0.3) then
			c:Line(walk(points, false), width * k, tone(colour), alpha)
		end
	end
	-- What shines by itself: the haze takes little of it.
	function p.lamp(x: number, y: number, rx: number, ry: number, colour: Color3, alpha: number?)
		if not dark then
			oval(x, y, rx * k, ry * k, colour:Lerp(haze, far * 0.35), alpha)
		end
	end
	function p.lit(points: { number }, colour: Color3, alpha: number?)
		if not dark then
			c:Fill(walk(points, true), colour:Lerp(haze, far * 0.35), alpha)
		end
	end
	function p.beam(points: { number }, width: number, colour: Color3, alpha: number?)
		if not dark then
			c:Line(walk(points, false), width * k, colour, alpha)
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
		p.dot(x + p.Sun * rx * 0.28, y + ry * 0.34, rx * 0.52, ry * 0.44, of[1], 1, turn)
	end
	-- Many round things as one: { x, y, r, ... }, in the tones light, body, shade (and edge). flat: how much lower than wide;
	-- choosy: which share of the largest one must have to shine.
	function p.heap(list: { number }, of: Tones, flat: number?, choosy: number?)
		local f = flat or 1
		local most = 0
		for i = 3, #list, 3 do
			most = max(most, list[i])
		end
		for pass, q in { { 1.05, 0, 0 }, { 0.88, 0.09, 0.12 }, { 0.5, 0.26, 0.38 } } do
			if pass == 1 then
				local rim = if of[4] then tone(of[4]) else ink
				for i = 1, #list, 3 do
					oval(list[i], list[i + 1], list[i + 2] * k + thick, list[i + 2] * k * f + thick, rim)
				end
			end
			for i = 1, #list, 3 do
				local r = list[i + 2]
				if pass == 3 and r < most * (choosy or 0.72) then
					continue -- only the large ones shine, or it looks like peas
				end
				p.dot(
					list[i] + p.Sun * q[2] * r,
					list[i + 1] + q[3] * r * f,
					r * (if pass == 1 then 1 else q[1]),
					r * f * (if pass == 1 then 1 else q[1]),
					of[4 - pass]
				)
			end
		end
	end
	return p
end

-- ─── Moon ───────────────────────────────────────────────────────────────────────────

-- Between two round lines, from horn to horn; it opens to the right.
local function crescent(r: number, share: number, shrink: number?): { number }
	local out, inside = {}, {}
	local far = r * share -- the middle of the bite
	local bite = r * 0.86
	local x = (far * far + r * r - bite * bite) / (2 * far)
	local a0 = math.acos(x / r)
	local b0 = atan2(sqrt(r * r - x * x), x - far)
	local thin = shrink or 0
	for i = 0, 40 do
		local t = i / 40
		local a = a0 + (2 * pi - 2 * a0) * t
		local b = b0 + (2 * pi - 2 * b0) * t
		local w = thin * sin(pi * t) ^ 0.6
		table.insert(out, (r - w) * cos(a))
		table.insert(out, (r - w) * sin(a))
		table.insert(inside, far + (bite + w) * cos(b))
		table.insert(inside, (bite + w) * sin(b))
	end
	return join(out, inside)
end

-- Of a pointed hat: brim at y = 0, its middle at 0, so wide and high, its tip bent to a side.
local function hat(p: any, x: number, y: number, s: number, turn: number, of: Tones, bend: number)
	p.at(x, y, s, turn, false, function()
		local left, right = {}, {}
		for i = 0, 10 do
			local t = i / 10
			local cx = bend * t ^ 2.2
			local cy = 0.15 + 3.3 * t - 0.5 * abs(bend) * t ^ 3
			local r = 1.25 * (1 - t) ^ 0.9 + 0.1
			table.insert(left, cx - r)
			table.insert(left, cy)
			table.insert(right, cx + r)
			table.insert(right, cy)
		end
		local shade = {}
		for i = 1, #right, 2 do
			table.insert(shade, right[i] * 0.45 + left[i] * 0.55)
			table.insert(shade, right[i + 1])
		end
		p.part(function()
			p.oval(0, 0, 2.3, 0.62, of[2])
			p.poly(join(left, right), of[2])
		end)
		p.flat(if p.Sun < 0 then join(shade, right) else join(left, shade), of[3])
		p.line({ -1.1, 0.62, 0, 0.42, 1.1, 0.62 }, 0.42, GOLD[2])
		p.dot(p.Sun * 1.2, 0.02, 0.8, 0.2, of[1])
	end)
end

local function moon(c: any)
	local mx, my, mz = Brushes.way(MOON, MOONUP)
	c:Field(-2, 80, 0.9, function(az, el)
		local x, y, z = Brushes.way(az, el)
		local d = deg(math.acos(clamp(x * mx + y * my + z * mz, -1, 1)))
		return 0.92, 1, 0.66, 0.6 * exp(-(d / 11.5) ^ 2) + 0.26 * exp(-(d / 27) ^ 2)
	end)
	c:Disc(MOON, MOONUP, 8.7, rgb(0x5FB08A), 0.32)
	local p = pen(c, MOON, MOONUP, 1, 0, 0.12)
	p.at(0, 0, 1, 24, false, function()
		p.lit(crescent(9.1, 0.42), rgb(0xE9C66A))
		p.lit(crescent(9.1, 0.42, 0.28), rgb(0xFFF0AE))
		p.lit(crescent(9.1, 0.42, 1.1), rgb(0xFFFBDC))
		for _, q in
			{
				{ -6.4, 3.4, 0.75 },
				{ -7.2, 0.8, 0.45 },
				{ -4.4, -5.8, 0.8 },
				{ -2, -7.4, 0.5 },
				{ -3.4, 6.6, 0.5 },
			}
		do
			p.lamp(q[1], q[2], q[3], q[3] * 0.9, rgb(0xF2DC92))
			p.lamp(q[1] + 0.1, q[2] - 0.12, q[3] * 0.78, q[3] * 0.68, rgb(0xFFF1B6))
		end
		-- It sleeps as well.
		p.beam({ -5.7, -1.1, -5.3, -1.6, -4.6, -1.75, -3.9, -1.5 }, 0.26, rgb(0xA6763C))
		p.beam({ -4.4, -4, -3.7, -4.35, -3, -4.1 }, 0.24, rgb(0xA6763C))
		p.lamp(-5.5, -3.1, 0.75, 0.5, rgb(0xFFC29A), 0.8)
	end)
	local x, y = 9.1 * cos(rad(24 + 52)), 9.1 * sin(rad(24 + 52))
	hat(p, x + 0.1, y - 0.7, 1.35, -24, PLUM, 1.7)
end

-- ─── Lands ──────────────────────────────────────────────────────────────────────────

-- Where the near land ends against the air.
local function ground(az: number): number
	return -8.2
		+ 0.7 * sin(rad(az * 5 + 20))
		+ 0.4 * sin(rad(az * 11 + 80))
		+ 6 * bump(az, 20, 23, 4)
		- 1.6 * bump(az, 82, 19, 4)
		+ 1.4 * bump(az, 120, 15)
		- 3 * bump(az, 206, 20, 4)
		+ 1.6 * bump(az, 245, 16, 4)
		+ 1.2 * bump(az, 337, 8)
end

-- A mountain: one side in the light, snow at the top.
local function mountain(c: any, az: number, el: number, wide: number, high: number, far: number, seed: number)
	local p = pen(c, az, el, 1, far, 0.08)
	local left, right, spine = {}, {}, {}
	for i = 0, 9 do
		local t = i / 9
		local r = wide * ((1 - t) ^ 1.25 * 0.9 + 0.1 * (1 - t))
		local y = high * t
		table.insert(left, -r + (luck(seed, i) - 0.5) * wide * 0.1 * (1 - t))
		table.insert(left, y)
		table.insert(right, r + (luck(seed, i + 20) - 0.5) * wide * 0.1 * (1 - t))
		table.insert(right, y)
		table.insert(spine, (luck(seed, i + 40) - 0.5) * wide * 0.34 * (1 - t) ^ 0.7)
		table.insert(spine, y)
	end
	p.poly(join(left, right), ROCK[2])
	p.flat(if p.Sun < 0 then join(left, spine) else join(spine, right), ROCK[1])
	-- Snow, with a torn edge.
	local cap = {}
	for i = 6, 9 do
		table.insert(cap, left[i * 2 + 1])
		table.insert(cap, left[i * 2 + 2])
	end
	for i = 9, 6, -1 do
		table.insert(cap, right[i * 2 + 1])
		table.insert(cap, right[i * 2 + 2])
	end
	for k = 5, 1, -1 do
		table.insert(cap, left[13] + (right[13] - left[13]) * k / 6)
		table.insert(cap, left[14] - (if k % 2 == 1 then high * 0.13 * (0.5 + luck(seed, k + 60)) else 0))
	end
	p.flat(cap, WHITE, 0.55)
end

-- A fir, its light side towards the moon.
local FIR = { 0, 1, 0.13, 0.7, 0.07, 0.7, 0.22, 0.42, 0.12, 0.42, 0.31, 0.1, 0.05, 0.1, 0.05, 0 }
local function fir(c: any, az: number, el: number, high: number, of: Tones, lean: number)
	local whole, half = {}, {}
	local lit = moonward(az)
	for i = 1, #FIR, 2 do
		table.insert(whole, FIR[i] * high + lean * high * FIR[i + 1] ^ 2)
		table.insert(whole, FIR[i + 1] * high)
	end
	for i = #FIR - 1, 1, -2 do
		table.insert(whole, -FIR[i] * high + lean * high * FIR[i + 1] ^ 2)
		table.insert(whole, FIR[i + 1] * high)
	end
	for i = 1, 11, 2 do
		table.insert(half, lit * FIR[i] * high * 0.94 + lean * high * FIR[i + 1] ^ 2)
		table.insert(half, FIR[i + 1] * high)
	end
	table.insert(half, 0)
	table.insert(half, 0.16 * high)
	c:Shape(az, el, whole, of[3])
	c:Shape(az, el, half, of[2])
end

local function lands(c: any)
	for i, m in
		{
			{ 344, 12, 8 },
			{ 58, 14, 10 },
			{ 72, 17, 15 },
			{ 92, 13, 10 },
			{ 106, 15, 13 },
			{ 132, 16, 12 },
			{ 146, 14, 9 },
			{ 176, 18, 15 },
			{ 192, 15, 12 },
			{ 214, 16, 10 },
			{ 228, 18, 16 },
			{ 262, 16, 12 },
			{ 278, 14, 9 },
			{ 300, 17, 11 },
			{ 318, 13, 8 },
		}
	do
		mountain(c, m[1], -2, m[2], m[3] + 2, 0.86 - 0.14 * (i % 2), i * 3.7)
	end
	for k = 0, 11 do -- mist at their feet
		c:Glow(k * 30 + 12, -1.5, 26, 5, LIME, 0.75)
	end
	local function row(
		top: (number) -> number,
		low: number,
		colour: Color3,
		below: Color3,
		fade: number,
		rim: Color3
	)
		c:Ridge({ top = top, low = low, colour = colour, below = below, fade = fade, line = 0.16, ink = rim })
	end
	local function hills(base: number, high: number, seed: number): (number) -> number
		return function(az)
			return base
				+ high * sin(rad(az * 4 + seed * 50))
				+ high * 0.6 * sin(rad(az * 7 + seed * 90))
				+ high * 0.3 * sin(rad(az * 17 + seed * 20))
		end
	end
	for i, q in
		{
			{ 0.6, 1.3, 1, 0x86CC94, 0xBDE8A4, 0xC8EFAE, 2.2, 88 },
			{ -2.6, 1.2, 2, 0x55AB86, 0x92D498, 0x9DDCA0, 3, 74 },
			{ -5.6, 1, 3, 0x338972, 0x5FB288, 0x7CC896, 4.2, 58 },
		}
	do
		local top = hills(q[1], q[2], q[3])
		local colour = rgb(q[4])
		local shade = colour:Lerp(rgb(0x1A6660), 0.3)
		for k = 1, q[8] do
			local az = k * 137.508 + i * 31
			if math.noise(az * 0.07, i * 3.3) > -0.12 then
				local h = q[7] * (0.6 + 0.6 * luck(k, i))
				fir(c, az, top(az) - 0.3, h, { colour, colour, shade }, 0)
			end
		end
		row(top, q[1] - 9, colour, rgb(q[5]), 6, rgb(q[6]))
	end
end

-- ─── What houses are made of ────────────────────────────────────────────────────────

-- A pointed window: so far to each side of x, up from y.
local function arch(x: number, y: number, w: number, h: number): { number }
	return {
		x - w,
		y,
		x + w,
		y,
		x + w,
		y + h - w * 1.3,
		x + w * 0.72,
		y + h - w * 0.5,
		x,
		y + h,
		x - w * 0.72,
		y + h - w * 0.5,
		x - w,
		y + h - w * 1.3,
	}
end

-- A window with light behind it. Small ones are only a spark.
local function pane(p: any, x: number, y: number, w: number, h: number, frame: Color3?)
	local pixels = w * p.Scale * p.c.Unit
	if pixels < 0.9 then
		p.lamp(x, y + h / 2, w * 1.1, h * 0.55, GLOW)
		return
	end
	p.flat(arch(x, y - w * 0.35, w * 1.45, h + w * 0.85), frame or STONE[1])
	p.lit(arch(x, y, w, h), EMBER)
	p.lit(arch(x, y + w * 0.12, w * 0.78, h - w * 0.36), GLOW)
	if pixels > 2 then
		p.lit(arch(x, y + w * 0.12, w * 0.42, h * 0.5), rgb(0xFFF6C4))
		p.line({ x, y, x, y + h - w * 0.2 }, w * 0.17, INK, 0.8)
		p.line({ x - w, y + h * 0.5, x + w, y + h * 0.5 }, w * 0.17, INK, 0.8)
	end
end

local function star(p: any, x: number, y: number, r: number, turn: number?)
	local points = Brushes.star(5, r, r * 0.48)
	p.at(x, y, 1, turn or 0, false, function()
		p.part(function()
			p.poly(points, GOLD[2])
		end)
		p.lit(points, rgb(0xFFE48A))
	end)
end

-- A pointed roof whose tip bends to a side, on a round tower that is w wide at its eaves.
local function roof(
	p: any,
	x: number,
	y: number,
	w: number,
	high: number,
	lean: number,
	of: Tones,
	plain: boolean?
)
	local half = w / 2
	local function at(t: number, side: number): (number, number)
		local r = ((1 - t) ^ 0.95 * (1 - 0.27 * sin(pi * min(t * 1.5, 1))) + 0.035) * half
		return x + lean * t ^ 2.3 + side * r, y + high * (t - 0.05 * t ^ 6 * abs(lean) / 2)
	end
	local function eaves(list: { number }, from: number, to: number)
		for k = 0, 6 do
			local u = from + (to - from) * k / 6
			table.insert(list, x + u * half * 1.035)
			table.insert(list, y - w * 0.09 * sqrt(max(1 - u * u, 0)))
		end
	end
	local function slice(from: number, to: number): { number }
		local list = {}
		eaves(list, from, to)
		for k = 1, 12 do
			local ax, ay = at(k / 12, to)
			table.insert(list, ax)
			table.insert(list, ay)
		end
		for k = 12, 1, -1 do
			local ax, ay = at(k / 12, from)
			table.insert(list, ax)
			table.insert(list, ay)
		end
		return list
	end
	p.part(function()
		p.poly(slice(-1, 1), of[2])
	end)
	local s = p.Sun
	p.flat(if s < 0 then slice(-1, -0.42) else slice(0.42, 1), of[1])
	p.flat(if s < 0 then slice(0.38, 1) else slice(-1, -0.38), of[3])
	if not plain and w * p.Scale > 2.2 then
		for k = 1, 4 do -- rows of tiles
			local t = 0.02 + k * 0.17
			local list = {}
			for i = -4, 4 do
				local u = i / 4
				local ax, ay = at(t, u * 0.94)
				table.insert(list, ax)
				table.insert(list, ay - w * 0.075 * (1 - t) * sqrt(1 - u * u * 0.9))
			end
			p.line(list, max(0.1 / p.Scale, w * 0.025), of[3], 0.75)
		end
	end
	local tx, ty = at(1, 0)
	if not plain then
		star(p, tx, ty + w * 0.1, max(w * 0.13, 0.42 / p.Scale), 10)
	end
end

type Tower = {
	x: number,
	y0: number,
	y1: number,
	w: number,
	of: Tones?, -- the roof; without one it ends in a parapet
	high: number?,
	lean: number?,
	rows: number?,
	cols: number?,
	seed: number?,
}

local function tower(p: any, t: Tower)
	local x, y0, y1, w = t.x, t.y0, t.y1, t.w
	local tall = y1 - y0
	local seed = t.seed or x
	-- Wider at the foot; from and to are shares of the width.
	local function wall(from: number, to: number): { number }
		return {
			x + from * w * 1.16,
			y0,
			x + to * w * 1.16,
			y0,
			x + to * w,
			y0 + tall * 0.24,
			x + to * w * 0.95,
			y1,
			x + from * w * 0.95,
			y1,
			x + from * w,
			y0 + tall * 0.24,
		}
	end
	p.part(function()
		p.poly(wall(-0.5, 0.5), STONE[2])
	end)
	local s = p.Sun
	p.flat(if s < 0 then wall(-0.5, -0.24) else wall(0.24, 0.5), STONE[1])
	p.flat(if s < 0 then wall(0.2, 0.5) else wall(-0.5, -0.2), STONE[3])
	if p.Far < 0.3 then
		for k = 1, floor(tall * 1.1) do -- stones that stand out
			local u = luck(seed, k) * 0.7 - 0.38
			local y = y0 + tall * luck(seed, k + 40)
			local long = 0.13 * w
			p.flat(
				{ x + u * w, y, x + u * w + long, y, x + u * w + long, y + 0.34, x + u * w, y + 0.34 },
				if u * s > 0.05 then STONE[1] else STONE[3],
				0.5
			)
		end
	end
	local rows, cols = t.rows or 2, t.cols or 1
	local pw = min(w * 0.12, 0.62) * (if cols == 1 then 1.25 else 1)
	for r = 1, rows do
		local y = y0 + tall * (r - 0.45) / (rows + 0.25)
		for k = 1, cols do
			local u = if cols == 1 then 0.1 * (r % 2 * 2 - 1) else (k - (cols + 1) / 2) * 0.62 / (cols - 1)
			if luck(seed + r, k + 90) > 0.1 then
				pane(p, x + u * w, y, pw, min(tall / rows * 0.55, pw * 3.4))
			end
		end
		p.glow(x, y + pw, w * 0.75, rgb(0xFFC860), 0.34)
	end
	-- What carries the roof.
	local out = 0.63
	p.part(function()
		p.poly({
			x - w * 0.47,
			y1 - w * 0.32,
			x + w * 0.47,
			y1 - w * 0.32,
			x + w * out,
			y1 - w * 0.08,
			x + w * out,
			y1 + w * 0.13,
			x - w * out,
			y1 + w * 0.13,
			x - w * out,
			y1 - w * 0.08,
		}, STONE[2])
	end)
	p.flat({
		x - w * out,
		y1 - w * 0.06,
		x + w * out,
		y1 - w * 0.06,
		x + w * out,
		y1 + w * 0.13,
		x - w * out,
		y1 + w * 0.13,
	}, STONE[1], 0.6)
	if t.of then
		roof(p, x, y1 + w * 0.13, w * 1.5, t.high or w * 2, t.lean or 0, t.of)
	else
		p.part(function()
			for k = -2, 2 do
				local a = x + k * w * 0.27
				p.poly(
					{
						a - w * 0.08,
						y1 + w * 0.1,
						a + w * 0.08,
						y1 + w * 0.1,
						a + w * 0.08,
						y1 + w * 0.34,
						a - w * 0.08,
						y1 + w * 0.34,
					},
					STONE[1]
				)
			end
		end)
	end
end

-- A long house seen from its side, tall windows all along.
local function hall(
	p: any,
	x0: number,
	x1: number,
	y0: number,
	y1: number,
	high: number,
	of: Tones,
	count: number
)
	p.part(function()
		p.poly({ x0, y0, x1, y0, x1, y1, x0, y1 }, STONE[2])
	end)
	p.flat({ x0, y0, x1, y0, x1, y0 + (y1 - y0) * 0.14, x0, y0 + (y1 - y0) * 0.14 }, STONE[3])
	local step = (x1 - x0) / count
	local h = (y1 - y0) * 0.72
	for k = 1, count do
		local x = x0 + (k - 0.5) * step
		pane(p, x, y0 + (y1 - y0) * 0.17, step * 0.24, h)
		p.flat(
			{ x - step * 0.56, y0, x - step * 0.42, y0, x - step * 0.45, y1, x - step * 0.53, y1 },
			STONE[1]
		)
	end
	p.glow((x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) * 0.6, rgb(0xFFC860), 0.28)
	local o = 0.6
	local function face(from: number, to: number): { number }
		local a, b = x0 - o, x1 + o
		local c, d = x0 + high * 0.35, x1 - high * 0.35
		return {
			a + (b - a) * from,
			y1 - 0.25,
			a + (b - a) * to,
			y1 - 0.25,
			c + (d - c) * to,
			y1 + high,
			c + (d - c) * from,
			y1 + high,
		}
	end
	p.part(function()
		p.poly(face(0, 1), of[2])
	end)
	p.flat(if p.Sun < 0 then face(0, 0.14) else face(0.86, 1), of[1])
	p.flat(if p.Sun < 0 then face(0.72, 1) else face(0, 0.28), of[3], 0.8)
	for k = 1, 3 do
		local y = y1 - 0.25 + (high + 0.25) * k / 4
		local inset = (high * 0.35 + o) * k / 4
		p.line({ x0 - o + inset, y, x1 + o - inset, y }, 0.13, of[3], 0.7)
	end
	for k = 1, max(floor(count / 2), 1) do -- windows in the roof
		local x = x0 + (x1 - x0) * (k - 0.5) / max(floor(count / 2), 1)
		local y = y1 + high * 0.22
		p.part(function()
			p.poly({ x - 0.75, y, x + 0.75, y, x + 0.75, y + 1.1, x, y + 2.2, x - 0.75, y + 1.1 }, of[1])
		end)
		p.lit(arch(x, y + 0.15, 0.36, 1.25), GLOW)
	end
end

-- From one tower to the next, on arches. Lanterns stand on it.
local function bridge(
	p: any,
	x0: number,
	y0: number,
	x1: number,
	y1: number,
	arches: number,
	deep: number,
	lamps: number
)
	local points = {}
	local function deck(t: number): (number, number)
		return x0 + (x1 - x0) * t, y0 + (y1 - y0) * t + 0.5 * sin(pi * t)
	end
	for k = 0, 8 do
		local x, y = deck(k / 8)
		table.insert(points, x)
		table.insert(points, y)
	end
	for k = arches, 1, -1 do
		local pier = 0.1 / arches
		local a, b = (k - 1) / arches + pier, k / arches - pier
		local ex, ey = deck(k / arches)
		table.insert(points, ex)
		table.insert(points, ey - deep)
		for i = 0, 8 do
			local w = pi * i / 8
			local t = (a + b) / 2 + (b - a) / 2 * cos(w)
			local x, y = deck(t)
			table.insert(points, x)
			table.insert(points, y - deep + (deep - 0.75) * sin(w) ^ 0.75)
		end
	end
	local x, y = deck(0)
	table.insert(points, x)
	table.insert(points, y - deep)
	p.part(function()
		p.poly(points, STONE[2])
	end)
	local top = {}
	for k = 0, 8 do
		local a, b = deck(k / 8)
		table.insert(top, a)
		table.insert(top, b - 0.05)
	end
	p.line(top, 0.34, STONE[1])
	for k = 1, lamps do
		local a, b = deck((k - 0.5) / lamps)
		p.line({ a, b, a, b + 1 }, 0.14, INK)
		p.glow(a, b + 1.2, 1.5, GLOW, 0.6)
		p.lamp(a, b + 1.25, 0.28, 0.34, rgb(0xFFF0A8))
	end
end

-- A small crooked house. smoke: from its chimney.
local function house(
	p: any,
	x: number,
	y: number,
	s: number,
	high: number,
	lean: number,
	of: Tones,
	smoke: boolean?
)
	p.at(x, y, s, 0, false, function()
		local h = high
		local function wall(from: number, to: number): { number }
			return { from * 3.4, -0.4, to * 3.4, -0.4, to * 4 + lean * 0.4, h, from * 4 + lean * 0.4, h }
		end
		if smoke then
			local cx = 1.3 + lean * 0.6
			p.part(function()
				p.poly(
					{ cx - 0.35, h + 1, cx + 0.35, h + 1, cx + 0.45, h + 3.6, cx - 0.3, h + 3.6 },
					STONE[3]
				)
			end)
			for k = 0, 5 do
				local r = 0.35 + k * 0.17
				p.dot(
					cx + 0.35 * sin(k * 1.3) + k * 0.22,
					h + 4.2 + k * 0.95,
					r,
					r * 0.9,
					CLOUD[1],
					0.62 - k * 0.08
				)
			end
		end
		p.part(function()
			p.poly(wall(-0.5, 0.5), PLASTER[2])
		end)
		p.flat(if p.Sun < 0 then wall(-0.5, -0.3) else wall(0.3, 0.5), PLASTER[1])
		p.flat(if p.Sun < 0 then wall(0.22, 0.5) else wall(-0.5, -0.22), PLASTER[3])
		p.glow(0, h * 0.4, 3.4, rgb(0xFFC860), 0.4)
		p.line({ -1.7, h * 0.5, 1.9, h * 0.52 }, 0.2, WOOD[3])
		pane(p, -0.8 + lean * 0.12, 0.7, 0.42, 1.25, WOOD[1])
		pane(p, 0.95 + lean * 0.12, 0.7, 0.42, 1.25, WOOD[1])
		if h > 3.6 then
			pane(p, lean * 0.3, h * 0.6, 0.45, 1.3, WOOD[1])
		end
		roof(p, lean * 0.4, h, 5.6, 4.6, lean * 1.4, of, true)
	end)
end

local function lantern(p: any, x: number, y: number, s: number)
	p.glow(x, y, s * 5, rgb(0xFFE08A), 0.6)
	p.part(function()
		p.poly(rounded(x - 0.5 * s, y - 0.7 * s, x + 0.5 * s, y + 0.6 * s, 0.2 * s), GOLD[2])
		p.poly({ x - 0.7 * s, y + 0.6 * s, x + 0.7 * s, y + 0.6 * s, x, y + 1.2 * s }, WOOD[3])
	end)
	p.lamp(x, y - 0.05 * s, 0.3 * s, 0.42 * s, rgb(0xFFF9D8))
end

-- A tree like a ball of wool, in three tones.
local function tree(p: any, x: number, y: number, r: number, of: Tones, seed: number)
	p.part(function()
		p.poly(
			{ x - r * 0.16, y - 0.2, x + r * 0.16, y - 0.2, x + r * 0.1, y + r, x - r * 0.1, y + r },
			WOOD[3]
		)
	end)
	p.heap({
		x - r * 0.55,
		y + r * 1.05,
		r * (0.55 + 0.1 * luck(seed, 1)),
		x + r * 0.58,
		y + r * 1.1,
		r * (0.52 + 0.12 * luck(seed, 2)),
		x + r * 0.05,
		y + r * 1.6,
		r * 0.72,
	}, of)
end

-- ─── Who learns here ────────────────────────────────────────────────────────────────

local function broom(p: any)
	p.part(function()
		p.poly({ -3, -0.42, -6.1, 0.5, -6.6, -0.5, -6.3, -1.6, -3, -0.98 }, GOLD[2])
	end)
	p.line({ -3.2, -0.6, -6.3, -0.1 }, 0.2, GOLD[1])
	p.line({ -3.2, -0.8, -6.3, -1 }, 0.2, GOLD[3])
	p.part(function()
		p.rod({ -3.2, -0.7, 0, -0.75, 3, -0.45, 4.6, 0.1 }, 0.44, WOOD[2])
	end)
	p.part(function()
		p.rod({ -3.1, -0.3, -3.2, -1.1 }, 0.5, WINE[2])
	end)
end

type Pupil = { bunny: boolean?, cloak: Tones, hat: Tones?, wide: boolean?, sit: boolean?, bare: boolean? }

-- A kitten or a bunny who looks to the right; (0, 0) is where he sits, his head 1.4 round. The hat goes down to his eyes.
local function pupil(p: any, of: Pupil)
	local fur = if of.bunny then BUNNY else CAT
	p.part(function()
		if of.sit then
			p.poly(soften({ -1, 2, 1, 2, 1.5, 0, 1.9, -1.6, -1.9, -1.6, -1.5, 0 }, 1), of.cloak[2])
		else -- the cloak flies behind him
			p.poly(
				soften(
					{ -0.8, 1.9, 0.9, 1.9, 1.5, -0.6, -1, -0.8, -2.8, 0.3, -4.2, -0.1, -3.6, 1.1, -2, 1.4 },
					1
				),
				of.cloak[2]
			)
		end
	end)
	if of.sit then
		p.flat({ 0.3, 1.8, 0.9, 1.8, 1.7, -1.5, 0.6, -1.5 }, if p.Sun > 0 then of.cloak[1] else of.cloak[3])
		p.line({ -1.7, -1.4, 0, -1.55, 1.7, -1.4 }, 0.26, GOLD[2])
	else
		p.flat({ -0.8, 1.2, -2.6, 0.9, -3.9, 0.4, -2.8, 0.45, -1, -0.5 }, of.cloak[3])
	end
	p.part(function()
		p.oval(1.6, 0.35, 0.5, 0.42, fur[2])
		if not of.sit then
			p.oval(0.7, -1.2, 0.42, 0.55, fur[3])
		end
		if of.bunny then
			p.poly(soften({ -0.9, 3, -0.2, 3.6, -2.4, 4.6, -3.6, 4.1, -3.2, 3.4 }, 2), fur[2])
			p.poly(soften({ -1, 2.5, -0.6, 3.2, -3, 3.2, -3.8, 2.3, -3.1, 2 }, 2), fur[3])
		else
			p.poly({ -1.4, 2.9, -2.2, 4.6, -0.3, 3.9 }, fur[2])
			p.poly({ 1.5, 2.9, 2.1, 4.4, 0.6, 3.9 }, fur[2])
		end
	end)
	p.part(function()
		p.oval(0.2, 2.6, 1.55, 1.35, fur[2])
	end)
	p.dot(p.Sun * 0.5 + 0.2, 3, 0.8, 0.6, fur[1], 0.8)
	p.dot(1, 2.05, 0.75, 0.55, BUNNY[1])
	p.dot(0.75, 2.75, 0.3, if of.wide then 0.46 else 0.38, INK)
	p.dot(1.5, 2.75, 0.24, if of.wide then 0.46 else 0.38, INK)
	p.dot(0.84, 2.92, 0.11, 0.13, WHITE)
	p.dot(1.42, 2.28, 0.18, 0.14, WINE[1])
	p.dot(0.1, 2.15, 0.32, 0.22, rgb(0xFF9A86), 0.8)
	if not of.bare then
		hat(p, 0, 3.4, 1.05, 8, of.hat or of.cloak, -1.5)
	end
end

local function flyer(
	c: any,
	az: number,
	el: number,
	s: number,
	turn: number,
	mirror: boolean,
	of: Pupil,
	back: boolean?
)
	local p = pen(c, az, el, s, 0, 0.13)
	p.at(0, 0, 1, turn, mirror, function()
		broom(p)
		p.at(0, 0, 1, 0, back or false, function()
			pupil(p, of)
		end)
		for k = 0, 5 do -- a wake of sparks
			p.lamp(
				-7.4 - k * 1.1,
				-0.7 + 0.9 * sin(k * 2.1),
				0.26 - k * 0.025,
				0.26 - k * 0.025,
				GLOW,
				1 - k * 0.12
			)
		end
	end)
end

-- He holds on with both paws, his hat is already on its way.
local function hanging(c: any, az: number, el: number, s: number)
	local p = pen(c, az, el, s, 0, 0.13)
	p.at(0, 0, 1, 12, false, function()
		broom(p)
	end)
	p.at(0.2, -5.2, 1, -10, false, function()
		p.part(function()
			p.rod({ -0.5, 1.4, -0.8, 4.6 }, 0.75, PLUM[2])
			p.rod({ 0.8, 1.4, 1.1, 4.8 }, 0.75, PLUM[2])
		end)
		p.part(function()
			p.rod({ -0.6, -1.4, -1, -3 }, 0.6, CAT[3])
			p.rod({ 0.5, -1.4, 1, -2.8 }, 0.6, CAT[2])
		end)
		p.at(0, 0, 1, 0, false, function()
			pupil(p, { cloak = PLUM, wide = true, bare = true, sit = true })
		end)
		p.part(function()
			p.oval(-0.8, 4.9, 0.5, 0.45, CAT[2])
			p.oval(1.2, 5, 0.5, 0.45, CAT[2])
		end)
	end)
	hat(p, -3.4, -10.2, 1.05, -150, PLUM, -1.5)
	p.beam({ -2.2, -5.4, -2.7, -7 }, 0.16, CREAM[1], 0.8)
	p.beam({ -4, -5.8, -4.2, -7.2 }, 0.16, CREAM[1], 0.8)
end

-- An open book that flies, seen from the front. beat: how high its wings are.
local function book(
	c: any,
	az: number,
	el: number,
	s: number,
	turn: number,
	beat: number,
	of: Tones,
	far: number
)
	local p = pen(c, az, el, s, far, 0.1)
	p.at(0, 0, 1, turn, false, function()
		p.part(function()
			for side = -1, 1, 2 do
				p.poly(
					{ 0, -0.3, side * 1.7, beat - 0.1, side * 1.9, beat + 1, side * 0.1, 0.8 },
					of[if side == p.Sun then 2 else 3]
				)
			end
		end)
		for side = -1, 1, 2 do
			p.flat(
				{
					0,
					0.05,
					side * 0.8,
					0.45 + beat * 0.6,
					side * 1.62,
					beat + 0.18,
					side * 1.74,
					beat + 0.9,
					side * 0.86,
					1.15 + beat * 0.6,
					0,
					0.78,
				},
				CREAM[if side == p.Sun then 1 else 2]
			)
		end
	end)
end

-- They fly like geese, the largest in front.
local function wedge(c: any, az: number, el: number, s: number, way: number, count: number, far: number)
	local cloth = { WINE, PLUM, TEAL, WOOD }
	for i = count, 1, -1 do
		local row = i // 2
		local side = if i % 2 == 0 then 1 else -1
		local a, e = c:At(az, el, -way * row * 3.1 * s, side * row * 1.7 * s - row * 0.35 * s)
		book(c, a, e, s * (1 - row * 0.05), way * -8, 0.25 + 0.75 * luck(i, az), cloth[i % 4 + 1], far)
	end
end

-- ─── The school ─────────────────────────────────────────────────────────────────────

local function clock(p: any, x: number, y: number, r: number)
	p.glow(x, y, r * 2.6, rgb(0xFFE08A), 0.5)
	p.part(function()
		p.oval(x, y, r, r, GOLD[2])
	end)
	p.lamp(x, y, r * 0.8, r * 0.8, rgb(0xFFF6C8))
	for k = 0, 11 do
		local a = rad(k * 30)
		local s = if k % 3 == 0 then 0.13 else 0.07
		p.dot(x + r * 0.63 * cos(a), y + r * 0.63 * sin(a), r * s, r * s, WINE[2])
	end
	p.line({ x, y, x - r * 0.2, y + r * 0.5 }, r * 0.13, INK)
	p.line({ x, y, x + r * 0.36, y - r * 0.12 }, r * 0.16, INK)
	p.dot(x, y, r * 0.12, r * 0.12, INK)
end

-- Panes in ribs of gold, and inside it is always summer.
local function glasshouse(p: any, x: number, y: number, s: number)
	p.at(x, y, s, 0, false, function()
		local SHELL = {
			-7,
			0,
			7,
			0,
			7,
			3.4,
			6.3,
			5.6,
			4.6,
			7.5,
			2.4,
			8.6,
			0,
			9,
			-2.4,
			8.6,
			-4.6,
			7.5,
			-6.3,
			5.6,
			-7,
			3.4,
		}
		p.glow(0, 4, 13, rgb(0xE4FF9A), 0.6)
		p.part(function()
			p.poly(SHELL, rgb(0xA8E08C))
			p.poly({ -1.5, 8.6, 1.5, 8.6, 1.2, 10.6, 0, 11.4, -1.2, 10.6 }, rgb(0xC6F0A0))
		end)
		p.lit({ -6.6, 0.3, 6.6, 0.3, 6.5, 3.4, 4.2, 6.9, 0, 8.3, -4.2, 6.9, -6.5, 3.4 }, rgb(0xE9FFB0))
		p.glow(0, 2.6, 6, WHITE, 0.4)
		-- What grows there: large leaves, a flower that looks, a plant with a mouth.
		for i, q in
			{
				{ -5.2, 3.4, -0.5 },
				{ -3.6, 5.4, 0.35 },
				{ -1.4, 4, -0.4 },
				{ 1.2, 6.2, 0.3 },
				{ 3.4, 4.4, -0.3 },
				{ 5.2, 3.6, 0.5 },
			}
		do
			p.line({ q[1], 0.3, q[1] + q[3], q[2] * 0.5, q[1] + q[3] * 2.4, q[2] }, 0.24, TEAL[3])
			for k = 1, 3 do
				local h = q[2] * (0.25 + 0.2 * k)
				p.dot(q[1] + q[3] * k * 0.6 + 0.65, h, 0.75, 0.3, LEAF[2], 1, 32)
				p.dot(q[1] + q[3] * k * 0.6 - 0.65, h + 0.3, 0.75, 0.3, TEAL[2], 1, -32)
			end
			if i % 2 == 0 then
				local fx, fy = q[1] + q[3] * 2.4, q[2]
				for k = 0, 5 do
					p.dot(fx + 0.62 * cos(k * 1.047), fy + 0.62 * sin(k * 1.047), 0.42, 0.42, WINE[1])
				end
				p.dot(fx, fy, 0.42, 0.42, GOLD[2])
			else
				p.dot(q[1] + q[3] * 2.4, q[2], 0.6, 0.72, PLUM[1])
			end
		end
		for _, q in
			{
				{ -7, 3.4, 7, 3.4 },
				{ -4.6, 0, -4.6, 7.4 },
				{ -2.3, 0, -2.3, 8.5 },
				{ 0, 0, 0, 8.9 },
				{ 2.3, 0, 2.3, 8.5 },
				{ 4.6, 0, 4.6, 7.4 },
			}
		do
			p.line(q, 0.2, CREAM[1])
		end
		p.line({ -6.3, 5.6, -3, 6.2, 0, 6.4, 3, 6.2, 6.3, 5.6 }, 0.2, CREAM[1])
		p.flat({ p.Sun * 5.6, 3.8, p.Sun * 4.9, 3.8, p.Sun * 3, 7.2, p.Sun * 3.9, 7 }, WHITE, 0.7)
		p.part(function()
			p.poly({ -7.6, -0.6, 7.6, -0.6, 7.6, 0.5, -7.6, 0.5 }, STONE[2])
		end)
		p.flat({ -7.6, 0.2, 7.6, 0.2, 7.6, 0.5, -7.6, 0.5 }, STONE[1])
		p.part(function()
			p.poly(arch(0, -0.4, 1.1, 3), WOOD[2])
		end)
		star(p, 0, 11.7, 0.7, 0)
	end)
end

-- A dome that is open, and a telescope that has found something interesting: whoever looks at it.
local function observatory(p: any, x: number, y: number, s: number)
	p.at(x, y, s, 0, false, function()
		p.part(function()
			p.poly({ -5, -1, 5, -1, 4.7, 5.4, -4.7, 5.4 }, STONE[2])
		end)
		local d = p.Sun
		p.flat({ d * 5, -1, d * 2.6, -1, d * 2.5, 5.4, d * 4.7, 5.4 }, STONE[1])
		p.flat({ -d * 5, -1, -d * 2, -1, -d * 1.9, 5.4, -d * 4.7, 5.4 }, STONE[3])
		for k = -1, 1 do
			pane(p, k * 2.9, 1.2, 0.6, 2.4)
		end
		p.glow(0, 2.4, 5, rgb(0xFFC860), 0.3)
		local dome, light = {}, {}
		for i = 0, 16 do
			local a = pi * i / 16
			table.insert(dome, 5.3 * cos(a))
			table.insert(dome, 5.6 + 5.2 * sin(a))
		end
		for i = 0, 8 do
			local a = pi * (0.55 + 0.4 * i / 8)
			table.insert(light, -d * 4.9 * cos(a))
			table.insert(light, 5.9 + 4.7 * sin(a))
		end
		for i = 8, 0, -1 do
			local a = pi * (0.55 + 0.4 * i / 8)
			table.insert(light, -d * 3.4 * cos(a))
			table.insert(light, 5.9 + 4.4 * sin(a))
		end
		p.part(function()
			p.poly(dome, TEAL[2])
		end)
		p.flat(light, TEAL[1])
		p.flat({ -d * 5.2, 5.7, -d * 3, 5.7, -d * 2.4, 9.6, -d * 4, 8.8 }, TEAL[3], 0.8)
		p.flat({ -1.9, 5.6, 1.9, 5.6, 1.5, 10.6, 0, 10.9, -1.5, 10.6 }, INK)
		p.lit({ -1.5, 5.6, 1.5, 5.6, 1.1, 10.3, 0, 10.6, -1.1, 10.3 }, EMBER, 0.9)
		p.part(function()
			p.poly({ -5.6, 5.2, 5.6, 5.2, 5.6, 6, -5.6, 6 }, GOLD[2])
		end)
		-- The tube comes towards us: ring behind ring, the glass in front.
		p.part(function()
			p.lump(-0.8, 8.9, 1.6, 1.6, GOLD)
			p.lump(0.1, 8.5, 2.2, 2.2, WOOD)
			p.lump(1.1, 8, 2.9, 2.9, GOLD)
		end)
		p.dot(1.2, 7.95, 2.35, 2.35, INK)
		p.lamp(1.2, 7.95, 2, 2, rgb(0x3FB8A4))
		p.lamp(1.35, 7.8, 1.4, 1.4, rgb(0x9CF4C4))
		p.dot(1.45, 7.75, 0.72, 0.8, INK) -- somebody's eye, very large
		p.lamp(1.05, 8.5, 0.5, 0.5, WHITE)
		p.lamp(2.1, 7.1, 0.24, 0.24, WHITE)
		star(p, -0.8, 11.5, 0.7, 0)
	end)
end

local function school(c: any)
	-- Behind it, already in the haze: older towers of the same school.
	local b = pen(c, 20, -2, 1, 0.42, 0.1)
	for i, t in
		{
			{ -21, 3, 14, 3.4, 8, -1.4 },
			{ -12.6, 6, 21, 3.4, 9, 1.4 },
			{ -5.4, 10, 26, 3, 8.6, -1.6 },
			{ 7.6, 10, 27.5, 3.2, 8, 1.8 },
			{ 14.6, 6, 21.5, 3.4, 9, -1.2 },
			{ 21.6, 0, 16, 3, 8, 1.6 },
			{ 29.4, -4, 10, 3, 7, 1.4 },
		}
	do
		tower(
			b,
			{
				x = t[1],
				y0 = t[2],
				y1 = t[3],
				w = t[4],
				of = PLUM,
				high = t[5],
				lean = t[6],
				rows = 4,
				cols = 2,
				seed = i,
			}
		)
	end
	bridge(b, -20, 9, -13.4, 11, 2, 2.4, 0)
	bridge(b, 15.8, 12, 21, 9.6, 2, 2.4, 0)

	local p = pen(c, 20, -2, 1, 0)
	for _, t in
		{
			{ -20.5, -4.6, 2.2 },
			{ -13, -2, 2 },
			{ 14, -2, 2 },
			{ 21.6, -4.6, 2.3 },
			{ 29.6, -7, 2.4 },
			{ -33, -7, 2 },
		}
	do
		tree(p, t[1], t[2], t[3], LEAF, t[1])
	end
	-- Bridges first, the towers stand in front of their ends.
	bridge(p, 18.6, 5.6, 27.6, 4.6, 3, 2.8, 2)
	bridge(p, -8, 9.4, 0, 12.6, 3, 2.6, 2)
	bridge(p, 3, 13.6, 11, 11.2, 3, 2.6, 2)
	bridge(p, -16, 5.4, -9.6, 6, 2, 2.2, 1)
	tower(p, { x = -16.6, y0 = -2.4, y1 = 9, w = 3.8, of = WINE, high = 8.4, lean = -2, rows = 3, cols = 1 })
	tower(p, { x = 17.4, y0 = -3, y1 = 9.6, w = 3.8, of = WINE, high = 8.6, lean = 1.6, rows = 3, cols = 1 })
	tower(p, { x = 1, y0 = 2, y1 = 21.4, w = 7, of = PLUM, high = 14, lean = 3.2, rows = 5, cols = 3 })
	-- A little one that hangs on its side.
	p.part(function()
		p.poly({ 4.4, 14.4, 6.8, 17.4, 4.4, 17.4 }, STONE[3])
	end)
	tower(p, { x = 5.7, y0 = 17, y1 = 21, w = 2.3, of = WINE, high = 5.6, lean = 1.4, rows = 1, cols = 1 })
	clock(p, 0.9, 17, 2.1)
	tower(p, { x = -9.6, y0 = -1, y1 = 15.4, w = 5, of = TEAL, high = 10.6, lean = -2.6, rows = 5, cols = 2 })
	tower(p, { x = 11, y0 = -1, y1 = 17, w = 5.2, of = TEAL, high = 11.6, lean = 2.4, rows = 5, cols = 2 })
	hall(p, -7.4, 8.8, -1, 6, 4.6, WINE, 6)
	-- The gate, with stairs in front of it.
	p.part(function()
		p.poly({ -2.6, -1, 4, -1, 4, 7.4, 0.7, 13, -2.6, 7.4 }, STONE[2])
	end)
	p.flat(
		if p.Sun < 0 then { -2.6, -1, -1.6, -1, -1.6, 9.1, -2.6, 7.4 } else { 3, -1, 4, -1, 4, 7.4, 3, 9.1 },
		STONE[1]
	)
	p.part(function()
		p.poly({ -3.3, 6.9, 0.7, 13.8, 4.7, 6.9, 4, 6.5, 0.7, 12, -2.6, 6.5 }, PLUM[2])
	end)
	-- A round window, a star in it.
	p.glow(0.7, 7.6, 4.4, rgb(0xFFD070), 0.6)
	p.dot(0.7, 7.6, 1.75, 1.75, STONE[1])
	p.lamp(0.7, 7.6, 1.45, 1.45, EMBER)
	p.lamp(0.7, 7.6, 1.3, 1.3, GLOW)
	for k = 0, 5 do
		local a = rad(k * 60 + 30)
		p.lamp(0.7 + 0.8 * cos(a), 7.6 + 0.8 * sin(a), 0.32, 0.32, if k % 2 == 0 then WINE[1] else TEAL[1])
	end
	p.lamp(0.7, 7.6, 0.34, 0.34, rgb(0xFFFBE0))
	p.glow(0.7, 1.4, 5, rgb(0xFFC860), 0.6)
	p.flat(arch(0.7, -1, 1.9, 5.6), STONE[1])
	p.lit(arch(0.7, -1, 1.55, 5.1), EMBER)
	p.lit(arch(0.7, -1, 1.2, 4.5), GLOW)
	p.lit(arch(0.7, -1, 0.7, 3.2), rgb(0xFFF6C4))
	for k = 0, 4 do
		local w = 2.6 + k * 0.7
		local y = -1.2 - k * 0.62
		p.part(function()
			p.poly({ 0.7 - w, y - 0.62, 0.7 + w, y - 0.62, 0.7 + w, y, 0.7 - w, y }, STONE[2])
		end)
		p.flat({ 0.7 - w, y - 0.24, 0.7 + w, y - 0.24, 0.7 + w, y, 0.7 - w, y }, STONE[1])
		p.flat({ -0.5, y - 0.6, 1.9, y - 0.6, 1.9, y, -0.5, y }, WINE[if k % 2 == 0 then 2 else 3])
	end
	lantern(p, -3.6, 1, 0.7)
	lantern(p, 5, 1, 0.7)
	tower(p, { x = 28.2, y0 = -6.4, y1 = 9.6, w = 4.4, of = PLUM, high = 10, lean = 2.6, rows = 5, cols = 2 })
	glasshouse(p, -26.4, -6.2, 0.92)
	observatory(p, 37.2, -6.6, 0.98)
	for _, t in
		{
			{ -17.4, -4.6, 1.5 },
			{ -11, -3.4, 1.3 },
			{ 12.8, -3.2, 1.3 },
			{ 20.6, -5.2, 1.6 },
			{ 31.4, -7.4, 1.4 },
			{ -35.6, -7.4, 1.7 },
			{ 43.6, -7.6, 1.6 },
		}
	do
		tree(p, t[1], t[2], t[3], DARK, t[1] + 3)
	end
	-- The way down from the gate, with lamps.
	local way = {}
	for k = 0, 16 do
		local t = k / 16
		table.insert(way, 0.7 + 5.5 * sin(t * 5.4) * t)
		table.insert(way, -4.2 - 8.5 * t ^ 1.2)
	end
	for k = 1, 15 do
		p.line(
			{ way[k * 2 - 1], way[k * 2], way[k * 2 + 1], way[k * 2 + 2] },
			1 + k * 0.1,
			rgb(0x9FCF96),
			0.6
		)
	end
	for k = 3, 15, 4 do
		for side = -1, 1, 2 do
			local x, y = way[k * 2 + 1] + side * (1.2 + k * 0.07), way[k * 2 + 2]
			p.line({ x, y, x, y + 1.5 }, 0.2, INK)
			lantern(p, x, y + 1.9, 0.5)
		end
	end
end

-- ─── The lake ───────────────────────────────────────────────────────────────────────

local LAKE, SHORE = 82, -9.6

local function candle(c: any, az: number, el: number, s: number)
	local p = pen(c, az, el, s, 0, 0.09)
	p.glow(0, 1.5, 3.6, rgb(0xFFDC7A), 0.6)
	p.part(function()
		p.poly({ -0.4, -1.5, 0.4, -1.5, 0.42, 0.7, -0.42, 0.7 }, CREAM[2])
	end)
	p.flat({ 0.08, -1.5, 0.4, -1.5, 0.42, 0.7, 0.08, 0.7 }, CREAM[3])
	p.dot(-0.2, 0.3, 0.2, 0.6, CREAM[1])
	p.lamp(0, 1.45, 0.36, 0.72, rgb(0xFFB03C))
	p.lamp(0, 1.32, 0.2, 0.44, rgb(0xFFFBE0))
end

local function boat(c: any, az: number, el: number, s: number, turn: number, of: Tones)
	local p = pen(c, az, el, s, 0, 0.12)
	p.dot(0, -0.9, 2.5, 0.42, TEAL[3], 0.6)
	p.glow(0, -2, 2.4, rgb(0xFFD070), 0.55)
	p.at(0, 0, 1, turn, false, function()
		p.part(function()
			p.poly({ -1.1, 0, 1.1, 0, 0, 2.5 }, of[1])
			p.poly({ -2.7, 1.1, 0, 0.35, 2.7, 1.1, 1.5, -0.8, -1.5, -0.8 }, of[2])
		end)
		p.flat({ 0, 0.2, 0, 2.4, 1, 0.1 }, of[3])
		p.flat({ 0, 0.35, 2.7, 1.1, 1.5, -0.8, 0.3, -0.8 }, of[3], 0.8)
		p.flat({ -2.5, 1, 0, 0.32, -0.3, 0, -2.2, 0.6 }, of[1])
	end)
	lantern(p, 1.7, 1.7, 0.42)
end

local function lake(c: any)
	-- Pale where it mirrors the horizon, petrol near by.
	local function wide(el: number): number
		return max(
			19 * sqrt(clamp((SHORE - el) / 0.9, 0, 1)) * sqrt(clamp((el + 22.2) / 8, 0, 1))
				+ 0.7 * sin(el * 1.3) * clamp((SHORE - el) / 2, 0, 1),
			0
		)
	end
	local function shore(more: number, up: number): { number }
		local rim = {}
		for pass = 1, -1, -2 do
			for k = 0, 40 do
				local el = SHORE - 12.6 * ((if pass == 1 then k else 40 - k) / 40) ^ 1.6
				table.insert(rim, LAKE + pass * (wide(el) + more))
				table.insert(rim, el + up)
			end
		end
		return rim
	end
	c:Fill(shore(1.1, 0.35), rgb(0x124F50))
	c:Fill(shore(0.7, 0.3), rgb(0x9FD79A))
	for k = 0, 62 do
		local el = SHORE - k * 0.2
		local t = k / 62
		local colour =
			rgb(0xC9F0A4):Lerp(rgb(0x55B793), smooth(0, 0.4, t)):Lerp(rgb(0x1B7C74), smooth(0.25, 1, t))
		local a, b = wide(el), wide(el - 0.24)
		c:Fill({ LAKE - b, el - 0.24, LAKE + b, el - 0.24, LAKE + a, el, LAKE - a, el }, colour)
	end
	for k = 1, 46 do -- still water has long lines
		local el = SHORE - 0.8 - 11 * luck(k, 5) ^ 1.3
		local w = wide(el)
		local az = LAKE + (luck(k, 6) * 2 - 1) * w * 0.8
		c:Oval(
			az,
			el,
			min(1 + 2.4 * luck(k, 7), max(w - abs(az - LAKE), 0.2)),
			0.11,
			if k % 3 == 0 then LIME else rgb(0x8ADDB0),
			0.7
		)
	end
	local rows = {}
	for row = 0, 2 do
		for k = 0, 8 do
			local t = k / 8
			local az = LAKE - 15 + 30 * t + row * 1.5 - 1.5
			local el = 0.6 + row * 4.6 - 3 * sin(pi * t) * (1 - row * 0.12) + row * 0.6 * sin(k * 2)
			table.insert(rows, { az, el, 0.86 - row * 0.08 })
		end
	end
	for i, q in rows do -- first what they are in the water
		local el = SHORE - 1.2 - 0.6 * (q[2] + 2.4) - 0.3 * (i % 3)
		c:Glow(q[1], el, 0.8, 1.9, rgb(0xFFD468), 0.75)
		c:Oval(q[1], el, 0.24, 0.8, rgb(0xFFF0B0), 0.8)
	end
	for _, q in rows do
		candle(c, q[1], q[2], q[3])
	end
	boat(c, 73, -12.6, 0.62, 4, CREAM)
	boat(c, 91, -13, 0.66, -5, WINE)
	boat(c, 81, -15.4, 0.95, 5, CREAM)
	boat(c, 94.5, -17.6, 1.1, -4, GOLD)
	boat(c, 70.6, -17.4, 1, 6, TEAL)
	-- A frog in his crown sits in the largest.
	local p = pen(c, 94.5, -16.2, 0.8, 0, 0.11)
	p.part(function()
		p.lump(-1.3, 0.6, 1, 0.8, { FOAM[1], FOAM[2], FOAM[3] })
		p.oval(-1.7, 1.3, 0.36, 0.36, FOAM[2])
		p.oval(-0.9, 1.3, 0.36, 0.36, FOAM[2])
	end)
	p.dot(-1.68, 1.36, 0.17, 0.2, INK)
	p.dot(-0.88, 1.36, 0.17, 0.2, INK)
	p.part(function()
		p.poly({ -1.8, 1.7, -0.8, 1.7, -0.6, 2.7, -1, 2.2, -1.3, 2.8, -1.6, 2.2, -2, 2.7 }, GOLD[2])
	end)
	for k = 0, 9 do -- rushes on both shores
		local side = if k % 2 == 0 then -1 else 1
		local el = -13 - k * 0.85
		local az = LAKE + side * (wide(el) + 0.7)
		for j = -1, 1 do
			c:Line({ az + j * 0.45, el - 0.4, az + j * 0.75, el + 1.7 + 0.5 * luck(k, j) }, 0.2, DARK[2])
		end
		c:Oval(az, el + 1.9, 0.22, 0.55, WOOD[3])
	end
end

-- ─── The village ────────────────────────────────────────────────────────────────────

local function village(c: any)
	local b = pen(c, 120, -5.4, 0.72, 0.22, 0.12)
	for i, q in
		{
			{ -19, 0, 4.4, 1, PLUM },
			{ -12.4, 0.8, 5.4, -1, TEAL },
			{ -5, 1.4, 4.6, 1, WINE },
			{ 2.6, 1.4, 6, -1.2, PLUM },
			{ 9.6, 1, 4.8, 1.2, TEAL },
			{ 17, 0.2, 5.4, -1, WINE },
		} :: { any }
	do
		house(b, q[1], q[2], 1.12, q[3], q[4], q[5], i % 2 == 0)
	end
	local p = pen(c, 120, -8.6, 1, 0)
	house(p, -13, -0.4, 1.15, 4.6, -1.4, TEAL, true)
	house(p, -7, 0.3, 1.2, 6.6, 1.2, WINE)
	house(p, 6.4, 0.2, 1.25, 5.4, -1.2, PLUM, true)
	house(p, 12.4, -0.6, 1.15, 4, 1.4, TEAL)
	-- The hat shop: its roof says what it sells.
	p.at(-0.4, -0.4, 1.2, 0, false, function()
		p.part(function()
			p.poly({ -2.6, -0.4, 2.6, -0.4, 2.9, 4.4, -2.9, 4.4 }, PLASTER[2])
		end)
		p.flat(
			if p.Sun < 0
				then { -2.6, -0.4, -1.7, -0.4, -1.8, 4.4, -2.9, 4.4 }
				else { 1.7, -0.4, 2.6, -0.4, 2.9, 4.4, 1.8, 4.4 },
			PLASTER[1]
		)
		p.glow(0, 2, 4.4, rgb(0xFFC860), 0.55)
		p.flat({ -2, 0.7, 2, 0.7, 2, 3.2, -2, 3.2 }, WOOD[2])
		p.lit({ -1.75, 0.9, 1.75, 0.9, 1.75, 3, -1.75, 3 }, GLOW)
		for k = -1, 1 do
			p.flat(
				{ k * 1.1 - 0.42, 1.1, k * 1.1 + 0.42, 1.1, k * 1.1 + 0.1, 2.4 },
				({ WINE[2], PLUM[2], TEAL[2] })[k + 2]
			)
		end
		hat(p, 0, 4.8, 2.1, 0, PLUM, 1.9)
	end)
	-- Lamps, a hedge, and a string of lights from roof to roof.
	for _, x in { -10, -3.9, 3.2, 9.6, 15.6 } do
		p.part(function()
			p.rod({ x, -1.6, x, 1.4 }, 0.26, IRON[2])
		end)
		lantern(p, x, 2, 0.62)
	end
	for i = 1, 3 do
		local x0, x1 = ({ -12, -6, 1 })[i], ({ -6.4, 0, 7 })[i]
		for k = 1, 5 do
			local t = k / 6
			local x, y = x0 + (x1 - x0) * t, 5.4 - 5 * t * (1 - t)
			p.glow(x, y, 0.8, GLOW, 0.6)
			p.lamp(x, y, 0.2, 0.24, if k % 2 == 0 then rgb(0xFFF0A8) else rgb(0xFF9A7A))
		end
	end
	for k = 0, 9 do
		tree(
			p,
			-18 + k * 4 + luck(k, 3) * 1.6,
			-2.4 - luck(k, 4),
			0.9 + 0.5 * luck(k, 5),
			if k % 2 == 0 then DARK else LEAF,
			k
		)
	end
end

-- ─── The stadium of clouds ──────────────────────────────────────────────────────────

local function stadium(c: any)
	local p = pen(c, 158, 0, 1, 0.1, 0.13)
	local function ring(from: number, to: number, rx: number, ry: number, y: number, r: number, seed: number)
		local list = {}
		local count = floor(abs(to - from) / 360 * 6.3 * rx / (r * 1.05))
		for k = 0, count do
			local a = rad(from + (to - from) * k / count)
			table.insert(list, rx * cos(a))
			table.insert(list, y + ry * sin(a) + (luck(seed, k) - 0.5) * r * 0.5)
			table.insert(list, r * (0.8 + 0.45 * luck(seed, k + 30)))
		end
		p.heap(list, CLOUD, 0.85)
	end
	local function crowd(
		rx: number,
		ry: number,
		y: number,
		from: number,
		to: number,
		count: number,
		seed: number
	)
		for k = 0, count do
			local a = rad(from + (to - from) * k / count)
			local x, h = rx * cos(a), y + ry * sin(a) + 0.2 * (k % 2)
			local of = ({ WINE, PLUM, GOLD, TEAL })[1 + floor(luck(seed, k) * 4)]
			p.part(function()
				p.oval(x, h, 0.5, 0.52, if k % 3 == 0 then BUNNY[2] else CAT[2])
				p.poly({ x - 0.62, h + 0.32, x + 0.62, h + 0.32, x + 0.3 * (k % 3 - 1), h + 1.7 }, of[2])
			end)
		end
	end
	ring(12, 168, 16.4, 4.4, 1.6, 1.7, 1)
	for _, x in { -14, -7, 0, 7, 14 } do -- pennants behind
		local y = 6.6 - x * x * 0.012
		p.part(function()
			p.rod({ x, y - 2, x, y + 3.4 }, 0.2, WOOD[2])
			p.poly({ x, y + 3.4, x + 2.8, y + 2.7, x, y + 1.9 }, (if x % 2 == 0 then WINE else GOLD)[2])
		end)
	end
	crowd(14.6, 4, 2.2, 18, 162, 21, 2)
	ring(8, 172, 14, 3.4, 0.6, 1.3, 3)
	crowd(12.6, 3, 1.1, 14, 166, 18, 4)
	p.dot(0, -1.6, 16.4, 4.6, CLOUD[2]:Lerp(CLOUD[3], 0.5))
	p.dot(0, 0.1, 13, 2.6, rgb(0x2F8F78))
	p.dot(0, -0.1, 12.2, 2.2, rgb(0x5FC08C))
	p.dot(0, -0.2, 7.6, 1.36, rgb(0x2F8F78))
	p.dot(0, -0.24, 7, 1.16, rgb(0x86DA98))
	p.glow(0, 0, 9, rgb(0xFFF0A0), 0.35)
	ring(184, 356, 16.8, 3.4, -1, 2.3, 5)
	ring(176, 364, 16, 4.2, -3.2, 2.7, 6)
	ring(196, 344, 12.4, 3.2, -6, 2.4, 7)
	ring(214, 326, 7, 1.6, -9.4, 1.7, 8)
	-- The way of the race: hoops of light, high above it.
	local hoops = {
		{ -15, 10.5, 1.5, 2.6, 24 },
		{ -7, 15.5, 1.9, 2.8, 12 },
		{ 2.6, 17.4, 2.4, 2.8, 0 },
		{ 11.4, 14.2, 1.7, 2.8, -20 },
		{ 16.4, 8.6, 1.3, 2.4, -34 },
	}
	local line = {}
	local way = curve({ -21, 6, -15, 10.5, -7, 15.5, 2.6, 17.4, 11.4, 14.2, 16.4, 8.6, 18, 5 })
	for x = -20, 17, 0.9 do
		if floor(x / 0.9) % 2 == 0 then
			table.insert(line, { x, way(x) })
		end
	end
	for _, q in line do
		p.lamp(q[1], q[2], 0.17, 0.17, rgb(0xFFF6C4), 0.9)
	end
	local function hoop(q: { number }, from: number, to: number)
		local list = {}
		for k = 0, 24 do
			local a = rad(from + (to - from) * k / 24)
			local x, y = q[3] * cos(a), q[4] * sin(a)
			local t = rad(q[5])
			table.insert(list, q[1] + x * cos(t) - y * sin(t))
			table.insert(list, q[2] + x * sin(t) + y * cos(t))
		end
		p.beam(list, 0.62, rgb(0xE89A34))
		p.beam(list, 0.42, GLOW)
		p.beam(list, 0.16, rgb(0xFFFBDC))
	end
	for _, q in hoops do
		p.glow(q[1], q[2], q[4] * 1.9, rgb(0xFFE27A), 0.6)
		hoop(q, 0, 360)
	end
	flyer(c, 158 - 10.6, 13.6, 0.52, 30, false, { cloak = WINE })
	flyer(c, 158 + 3.4, 17.3, 0.56, 0, false, { bunny = true, cloak = TEAL, hat = PLUM })
	hoop(hoops[3], 95, 265)
	flyer(c, 158 + 14.4, 11.4, 0.52, -36, false, { cloak = PLUM, hat = WINE })
end

-- ─── The cauldron ───────────────────────────────────────────────────────────────────

local function cauldron(c: any)
	local AT = 205
	local p = pen(c, AT, -9, 1, 0)
	-- Houses of the valley, up to their roofs in it.
	house(p, -15.6, -3.2, 0.95, 4, -1, WINE)
	house(p, 14.6, -3.4, 1, 4.4, 1.2, PLUM)
	house(p, 19.4, -2.6, 0.8, 4, -1, TEAL)
	local back = {}
	for k = 0, 13 do
		table.insert(back, -21 + k * 3.2)
		table.insert(back, -2 + 1.2 * luck(k, 11))
		table.insert(back, 1.6 + 0.9 * luck(k, 12))
	end
	p.heap(back, FOAM, 0.8)
	p.at(-1, 0.4, 1, 9, false, function()
		p.part(function()
			p.poly({ -5.4, -1.8, -4.2, -1.8, -3.4, 1, -5.6, 1 }, IRON[3])
			p.poly({ 4.2, -1.8, 5.4, -1.8, 5.6, 1, 3.4, 1 }, IRON[3])
			p.poly(
				soften({ -5.8, 10.6, 5.8, 10.6, 8, 7, 7.6, 2.6, 4, -0.6, -4, -0.6, -7.6, 2.6, -8, 7 }, 2),
				IRON[2]
			)
		end)
		local d = p.Sun
		p.flat(
			soften({ d * 5.4, 10.2, d * 7.6, 7, d * 7.2, 2.8, d * 4.6, 0.6, d * 5.6, 3.6, d * 5.8, 7 }, 2),
			IRON[1]
		)
		p.flat(
			soften({ -d * 5.6, 10.2, -d * 7.8, 7, -d * 7.4, 2.8, -d * 3.8, -0.4, 0, -0.4, -d * 4.2, 3 }, 2),
			IRON[3]
		)
		star(p, -0.6, 4.6, 1.5, 6) -- a sign: here one cooks with care
		p.part(function()
			p.poly(soften({ -6.8, 10, 6.8, 10, 7, 11, 6.6, 11.8, -6.6, 11.8, -7, 11 }, 1), IRON[1])
		end)
		p.flat({ -6.4, 10.1, 6.4, 10.1, 6.6, 10.7, -6.6, 10.7 }, IRON[2])
	end)
	p.glow(0, 14, 13, rgb(0xD9FF7A), 0.55)
	p.heap({
		-6.6,
		12.2,
		1.7,
		-3.6,
		13.6,
		2.4,
		0,
		14.8,
		2.9,
		3.4,
		13.4,
		2.4,
		6,
		12,
		1.8,
		-1.6,
		12.4,
		2.2,
		2,
		12,
		2.2,
	}, FOAM)
	-- It runs down on both sides.
	p.heap({
		6.8,
		11.2,
		1.9,
		8,
		9.2,
		2.1,
		7,
		8.2,
		1.1,
		8.8,
		6.6,
		2,
		7.6,
		5.4,
		1.2,
		9.4,
		3.8,
		2.5,
		7.8,
		2.4,
		1.4,
		10.4,
		0.6,
		3.2,
		7.6,
		0,
		2,
	}, FOAM)
	p.heap(
		{
			-7.4,
			11,
			1.6,
			-8.4,
			9,
			1.5,
			-7.6,
			7.8,
			0.9,
			-8.8,
			6.6,
			1.9,
			-9.8,
			4,
			1.7,
			-8.6,
			2.8,
			1.5,
			-10.6,
			0.8,
			2.9,
			-8,
			0,
			1.9,
		},
		FOAM
	)
	p.heap({ -2.6, 10.6, 1.1, -2.9, 8.8, 0.9, -2.8, 7.4, 0.7 }, FOAM)
	-- The ladle, and whoever has read the recipe upside down.
	for pass, q in { { -3.4, 2.1, 15 }, { -6.2, 2.7, 12 }, { -9.6, 3.2, 10 }, { -13.6, 3.8, 9 } } do
		local list = {}
		local reach = 24 - pass * 1.6
		p.flat(
			soften({ -reach, q[1], reach, q[1], reach + 1, q[1] - 5, -reach - 1, q[1] - 5 }, 1),
			FOAM[2]:Lerp(FOAM[3], 0.5)
		)
		for k = 0, q[3] do
			table.insert(list, -reach + 2 * reach * k / q[3] + (luck(pass, k) - 0.5) * 2)
			table.insert(list, q[1] + (luck(pass, k + 30) - 0.5) * 1.6)
			table.insert(list, q[2] * (0.6 + 0.7 * luck(pass, k + 60)))
		end
		for k = 1, q[3] do -- small ones in between
			table.insert(list, -reach + 2 * reach * (k - 0.5) / q[3])
			table.insert(list, q[1] + q[2] * 0.5 + (luck(pass, k + 70) - 0.5) * 1.6)
			table.insert(list, q[2] * (0.28 + 0.25 * luck(pass, k + 80)))
		end
		p.heap(list, FOAM, 0.78)
		if pass == 2 then
			p.at(-12.6, -3.2, 0.95, -7, false, function() -- a hat makes a good boat
				p.part(function()
					p.rod({ 2, 1.4, 3.8, -1.2 }, 0.36, WOOD[2])
					p.oval(3.9, -1.4, 0.6, 0.5, WOOD[1])
				end)
				p.at(0, 0.6, 0.92, 0, false, function()
					pupil(p, { cloak = WINE, bare = true, wide = true, sit = true })
				end)
				hat(p, 0, -0.6, 1.5, 180, PLUM, 1.2)
			end)
			p.at(15.4, 2.2, 0.74, 8, true, function() -- and one waits on the roof for help
				pupil(p, { bunny = true, cloak = TEAL, hat = PLUM, wide = true, sit = true })
			end)
		end
	end
	for k = 1, 22 do -- bubbles
		local x, y = -20 + 40 * luck(k, 31), -1 + 26 * luck(k, 32) ^ 1.4
		local r = 0.3 + 0.95 * luck(k, 33) ^ 2
		p.lamp(x, y, r, r, rgb(0x7CD85A), 0.55)
		p.lamp(x, y, r * 0.82, r * 0.82, rgb(0xD6FF9A), 0.55)
		p.lamp(x + p.Sun * r * 0.35, y + r * 0.38, r * 0.24, r * 0.24, WHITE, 0.95)
	end
	-- One heap looks back.
	p.dot(6.2, -9.4, 0.62, 0.78, WHITE)
	p.dot(8, -9.4, 0.62, 0.78, WHITE)
	p.dot(6.4, -9.3, 0.32, 0.42, INK)
	p.dot(8.2, -9.3, 0.32, 0.42, INK)
	p.line({ 6.5, -10.7, 7.1, -11, 7.8, -10.7 }, 0.24, INK)
end

-- ─── The dark forest ────────────────────────────────────────────────────────────────

local function eyes(p: any, x: number, y: number, r: number, colour: Color3, look: number)
	p.glow(x, y, r * 4, colour, 0.35)
	for side = -1, 1, 2 do
		p.lamp(x + side * r * 1.05, y, r * 0.8, r, colour)
		p.dot(x + side * r * 1.05 + look * r * 0.25, y, r * 0.26, r * 0.62, INK)
	end
end

local function forest(c: any)
	local DEEP: Tones = { rgb(0x2B7F6C), rgb(0x18595A), rgb(0x0E4249) }
	local NIGHT: Tones = { rgb(0x1C625C), rgb(0x114A4C), rgb(0x0A343C) }
	local b = pen(c, 245, -8, 1, 0.2, 0.12)
	for pass = 0, 1 do
		local list = {}
		for k = 0, 11 do
			local x = -20 + k * 3.7
			local top = 11.4 - (x / 9.4) ^ 2 + 3.4 * (luck(k, 51) - 0.5)
			table.insert(list, x)
			table.insert(list, top - pass * 4)
			table.insert(list, 2.7 + 1 * luck(k, 52))
		end
		b.heap(list, DEEP)
	end
	local p = pen(c, 245, -8, 1, 0)
	p.flat(soften({ -19, -1, 19, -1, 18.6, 5.6, 10, 9, 0, 10, -10, 9, -18.6, 5.6 }, 1), rgb(0x08303A))
	-- Who lives there.
	for i, q in
		{
			{ -15.4, 3.4, 0.4, 1 },
			{ -11, 6.4, 0.5, 1 },
			{ -7.6, 3, 0.34, 1 },
			{ -4.6, 7, 0.36, 0 },
			{ 0.6, 6.4, 0.5, 0 },
			{ 4.9, 4, 0.36, -1 },
			{ 8, 7, 0.4, -1 },
			{ 11.4, 4.6, 0.52, -1 },
			{ 15.6, 3, 0.36, -1 },
		}
	do
		eyes(p, q[1], q[2], q[3], if i % 3 == 0 then rgb(0xFFC25A) else rgb(0xD8FF8A), q[4])
	end
	-- Trunks that have been growing crooked for a long time.
	for i, q in
		{
			{ -17, 1.5, 9 },
			{ -9.4, -1.6, 10.6 },
			{ -2, 1.4, 11 },
			{ 6.4, -1.4, 10.4 },
			{ 13.4, 1.6, 9.4 },
			{ 19, -1, 8 },
		}
	do
		local x, lean, high = q[1], q[2], q[3]
		local left, right = {}, {}
		for k = 0, 8 do
			local t = k / 8
			local cx = x + lean * sin(t * 3.4) * 0.8 + lean * t * 0.4
			local w = 1.15 * (1 - t) ^ 2 + 0.55 + (if k == 0 then 0.8 else 0)
			table.insert(left, cx - w)
			table.insert(left, -1.6 + (high + 1.6) * t)
			table.insert(right, cx + w)
			table.insert(right, -1.6 + (high + 1.6) * t)
		end
		p.part(function()
			p.poly(join(left, right), rgb(0x2B4A4A))
			p.rod(
				{
					x + lean * 0.7,
					high * 0.5,
					x + lean * 0.7 + 2.4,
					high * 0.66,
					x + 3.1 + lean * 0.7,
					high * 0.9,
				},
				0.5,
				rgb(0x2B4A4A)
			)
			p.rod(
				{
					x + lean * 0.8,
					high * 0.62,
					x + lean * 0.8 - 2,
					high * 0.8,
					x - 3 + lean * 0.8,
					high * 0.84,
				},
				0.45,
				rgb(0x2B4A4A)
			)
		end)
		local edge = {}
		for k = 1, 17, 2 do
			table.insert(edge, (if p.Sun < 0 then left else right)[k] - p.Sun * 0.3)
			table.insert(edge, left[k + 1])
		end
		p.line(edge, 0.3, rgb(0x5C9A84), 0.9)
		if i % 2 == 0 then
			local lx, ly = x + 2.4 + lean * 0.7, high * 0.66
			p.line({ lx, ly, lx, ly - 2 }, 0.13, INK)
			lantern(p, lx, ly - 2.9, 0.72)
		end
		p.heap({
			x + lean - 2.6,
			high + 0.6,
			2.2,
			x + lean + 2.7,
			high + 0.5,
			2.3,
			x + lean - 0.9,
			high + 2.4,
			2.5,
			x + lean + 1.4,
			high + 2.5,
			2.1,
			x + lean,
			high + 0.2,
			2.1,
		}, if i % 2 == 0 then DEEP else NIGHT)
	end
	for k = 0, 13 do
		tree(
			p,
			-20 + k * 3.1,
			-2.6 - 0.8 * luck(k, 61),
			0.7 + 0.6 * luck(k, 62),
			if k % 3 == 0 then DARK else DEEP,
			k
		)
	end
	for _, q in { { -13.6, -2.2, 0.7 }, { -12.6, -2.6, 0.5 }, { 10.4, -2.4, 0.8 }, { 11.8, -2.8, 0.5 } } do -- lamps that grow by themselves
		p.glow(q[1], q[2] + q[3], q[3] * 3.4, rgb(0xFF9AA8), 0.5)
		p.part(function()
			p.poly(
				{
					q[1] - 0.22 * q[3],
					q[2] - 0.5,
					q[1] + 0.22 * q[3],
					q[2] - 0.5,
					q[1] + 0.2 * q[3],
					q[2] + q[3],
					q[1] - 0.2 * q[3],
					q[2] + q[3],
				},
				CREAM[2]
			)
			p.oval(q[1], q[2] + q[3], q[3], q[3] * 0.62, WINE[1])
		end)
		p.lamp(q[1] - 0.3 * q[3], q[2] + q[3] * 1.15, q[3] * 0.22, q[3] * 0.16, CREAM[1])
		p.lamp(q[1] + 0.35 * q[3], q[2] + q[3] * 1.05, q[3] * 0.18, q[3] * 0.14, CREAM[1])
	end

	-- The ghost has slippers and a candle, and there is a mouse.
	local g = pen(c, 243, -11.6, 1.15, 0, 0.14)
	g.glow(1.4, 2.6, 7, rgb(0xFFE79A), 0.6)
	g.part(function()
		g.oval(-1.1, -1.9, 0.75, 0.42, WINE[2])
		g.oval(0.7, -1.9, 0.75, 0.42, WINE[2])
	end)
	g.dot(-0.6, -1.7, 0.24, 0.24, WHITE)
	g.dot(1.2, -1.7, 0.24, 0.24, WHITE)
	g.part(function()
		g.poly(
			soften(
				{
					-1.8,
					3.6,
					-0.9,
					5,
					0.9,
					5,
					1.8,
					3.6,
					2.1,
					0.4,
					2.5,
					-1.3,
					1.5,
					-0.8,
					0.8,
					-1.5,
					0,
					-0.8,
					-0.8,
					-1.5,
					-1.5,
					-0.8,
					-2.7,
					-1.4,
					-2.1,
					0.6,
				},
				2,
				0.2
			),
			rgb(0xF0FFF0)
		)
		g.rod({ 1.5, 2.2, 2.9, 2.5 }, 0.8, rgb(0xF0FFF0))
		g.rod({ -1.6, 2.2, -2.9, 3.6 }, 0.75, rgb(0xDDF6E2))
	end)
	g.flat(
		soften(
			{
				0.7 * -g.Sun,
				4.6,
				1.5 * -g.Sun,
				3.4,
				1.9 * -g.Sun,
				0.4,
				2.1 * -g.Sun,
				-0.8,
				1.1 * -g.Sun,
				-0.7,
				0.9 * -g.Sun,
				2,
			},
			1
		),
		rgb(0xB4E0C8),
		0.8
	)
	g.dot(0, 3.5, 0.4, 0.55, INK)
	g.dot(1.2, 3.5, 0.36, 0.55, INK)
	g.dot(0.12, 3.75, 0.13, 0.17, WHITE)
	g.dot(1.3, 3.75, 0.12, 0.17, WHITE)
	g.dot(0.65, 2.45, 0.34, 0.5, INK)
	g.dot(-0.5, 2.8, 0.34, 0.22, rgb(0xFFB0A8), 0.8)
	g.part(function()
		g.poly({ 2.7, 2.7, 3.3, 2.7, 3.3, 4, 2.7, 4 }, CREAM[2])
		g.oval(3, 2.6, 0.75, 0.25, GOLD[2])
	end)
	g.glow(3, 4.8, 2.6, rgb(0xFFDC7A), 0.7)
	g.lamp(3, 4.7, 0.32, 0.68, rgb(0xFFB03C))
	g.lamp(3, 4.55, 0.18, 0.4, rgb(0xFFFBE0))
	g.at(6.4, -1.4, 0.62, 0, true, function()
		g.part(function()
			g.rod({ -1.2, 0, -2.4, -0.2, -3, 0.6 }, 0.28, WINE[1])
			g.lump(0, 0.3, 1.2, 0.95, { rgb(0xE0D2DC), rgb(0xB9A7C4), rgb(0x7E7092) })
			g.oval(0.5, 1.6, 0.6, 0.62, rgb(0xB9A7C4))
			g.oval(1.1, 0.7, 0.9, 0.66, rgb(0xB9A7C4))
		end)
		g.dot(0.52, 1.6, 0.36, 0.38, WINE[1])
		g.dot(1.4, 0.9, 0.16, 0.2, INK)
		g.dot(1.98, 0.62, 0.17, 0.15, WINE[2])
	end)
end

-- ─── Houses that float ──────────────────────────────────────────────────────────────

local function isle(p: any, x: number, y: number, w: number, seed: number)
	local over, under, face = {}, {}, {}
	for k = 0, 12 do
		local u = k / 6 - 1
		local d = (1 - abs(u) ^ 1.5) * w * 0.95 * (0.72 + 0.5 * luck(seed, k)) + 0.2
		table.insert(over, x + u * w)
		table.insert(over, y)
		table.insert(under, x + u * w * 0.98)
		table.insert(under, y - d)
		if (u * p.Sun) >= 0 then
			table.insert(face, x + u * w * 0.96)
			table.insert(face, y - d * 0.86)
		end
	end
	p.part(function()
		p.poly(join(over, under), ROCK[2])
	end)
	table.insert(face, x + p.Sun * w * 0.2)
	table.insert(face, y)
	if #face >= 6 then
		p.flat(face, ROCK[1], 0.75)
	end
	for k = 1, 4 do
		local a = x + (luck(seed, k + 20) - 0.5) * w * 1.1
		local b = y - w * (0.2 + 0.3 * luck(seed, k + 24))
		p.line({ a - w * 0.12, b, a, b - w * 0.1, a + w * 0.13, b - w * 0.03 }, 0.16, ROCK[3], 0.9)
	end
	local grass = {}
	for k = 0, 6 do
		local u = k / 3 - 1
		table.insert(grass, x + u * w * 0.86)
		table.insert(grass, y + 0.1)
		table.insert(grass, w * (0.2 + 0.05 * luck(seed, k + 40)))
	end
	p.heap(grass, LEAF, 0.62)
end

-- Steps with a red carpet, from one place to a higher one.
local function stairs(p: any, x0: number, y0: number, x1: number, y1: number, count: number)
	local dx, dy = (x1 - x0) / count, (y1 - y0) / count
	p.part(function()
		for k = 0, count - 1 do
			local x, y = x0 + dx * k, y0 + dy * k
			p.poly(
				{ x, y - 0.75, x + dx * 1.12, y - 0.75, x + dx * 1.12, y + dy, x, y + dy },
				STONE[if k % 2 == 0 then 2 else 3]
			)
		end
	end)
	for k = 0, count - 1 do
		local x, y = x0 + dx * k, y0 + dy * (k + 1)
		p.line({ x, y - 0.08, x + dx, y - 0.08 }, 0.2, STONE[1])
		p.line({ x + dx * 0.18, y - 0.1, x + dx * 0.85, y - 0.1 }, 0.3, WINE[2])
	end
end

local function floating(c: any)
	-- Far ones first.
	for i, q in { { 262, 17, 0.55 }, { 66, 21, 0.5 }, { 188, 22, 0.6 }, { 140, 24, 0.45 } } do
		local f = pen(c, q[1], q[2], q[3], 0.5, 0.09)
		isle(f, 0, 0, 6, i * 7)
		tower(f, { x = -2, y0 = 0.6, y1 = 7, w = 3, of = PLUM, high = 6, lean = 1.4, rows = 2, cols = 1 })
		tower(f, { x = 2, y0 = 0.6, y1 = 4, w = 2.6, of = PLUM, high = 5, lean = -1.2, rows = 1, cols = 1 })
	end
	local p = pen(c, 287, 6, 1, 0)
	stairs(p, -8.4, -1.6, -1.6, 5.2, 8)
	stairs(p, 5, 6.6, 11.4, 1.2, 8)
	isle(p, -13, -2.6, 5.4, 3)
	house(p, -14.4, -1.4, 1.1, 5.2, -1.5, WINE, true)
	tree(p, -10, -1.8, 1.4, LEAF, 5)
	isle(p, 2, 5.6, 4.6, 9)
	tower(p, { x = 1.4, y0 = 6.4, y1 = 14.4, w = 4, of = TEAL, high = 9, lean = 2.6, rows = 3, cols = 2 })
	tree(p, 5, 6.2, 1, DARK, 6)
	isle(p, 14.4, -0.6, 4.6, 14)
	house(p, 15, 0.5, 1, 3.6, 1.3, PLUM)
	lantern(p, 11.4, 2, 0.6)
	-- These stairs lead to a door, and the door leads nowhere.
	stairs(p, -17.6, 5.6, -23.4, 12.4, 7)
	p.part(function()
		p.poly(arch(-25, 11.8, 1.5, 4.6), WOOD[1])
	end)
	p.flat(arch(-25, 11.8, 1.1, 4), rgb(0x0B4C4A))
	p.lamp(-25.3, 14.2, 0.2, 0.2, WHITE)
	p.lamp(-24.7, 13.2, 0.14, 0.14, WHITE)
	p.part(function()
		p.poly({ -23.8, 11.8, -22.4, 11.2, -22.4, 14.6, -23.8, 15 }, WOOD[2])
	end)
	for _, q in { { -7, 9.4, 0.7 }, { 9, 9.6, 0.5 }, { -20, 0, 0.6 }, { 8, -3, 0.7 } } do -- stones that came along
		p.part(function()
			p.poly(
				soften(
					{
						q[1] - q[3],
						q[2],
						q[1] + q[3],
						q[2] + 0.2,
						q[1] + q[3] * 0.4,
						q[2] - q[3] * 1.4,
						q[1] - q[3] * 0.5,
						q[2] - q[3],
					},
					1
				),
				ROCK[2]
			)
		end)
	end

	-- A staircase that has begun to turn while somebody was on it.
	local t = pen(c, 222, 13.6, 0.92, 0, 0.13)
	for side = -1, 1, 2 do
		local list = {}
		for k = 0, 8 do
			local a = rad((if side < 0 then 190 else 10) + k * 9)
			table.insert(list, 5.2 * cos(a))
			table.insert(list, 3 + side * 3.4 + 1.9 * sin(a))
		end
		t.beam(list, 0.24, CREAM[1], 0.75)
	end
	local steps = {}
	for k = 0, 11 do
		local a = rad(k * 42 + 30)
		table.insert(steps, { 2.7 * cos(a), -3.6 + k * 1.2, sin(a), k })
	end
	local function step(q: { number })
		t.part(function()
			t.poly(rounded(q[1] - 1.9, q[2] - 0.62, q[1] + 1.9, q[2] + 0.3, 0.3), STONE[2])
		end)
		t.dot(q[1], q[2] + 0.22, 1.7, 0.3, STONE[1])
		t.dot(q[1], q[2] + 0.26, 0.95, 0.24, WINE[2])
	end
	for _, q in steps do
		if q[3] > 0 then
			step(q)
		end
	end
	t.part(function()
		t.rod({ 0, -4.6, 0, 10.6 }, 0.7, GOLD[2])
	end)
	star(t, 0, 11.4, 1, 0)
	local last
	for _, q in steps do
		if q[3] <= 0 then
			step(q)
			if q[4] < 9 then
				last = q
			end
		end
	end
	t.at(last[1], last[2] + 1.7, 0.84, -8, false, function()
		pupil(t, { bunny = true, cloak = WINE, hat = PLUM, wide = true, sit = true })
	end)
end

-- ─── The owl, the cat ───────────────────────────────────────────────────────────────

local function owl(c: any)
	local p = pen(c, 313, -9, 1, 0)
	tower(p, { x = 0, y0 = -1.4, y1 = 13, w = 5, rows = 4, cols = 2 })
	tree(p, -4.6, -1.4, 1.8, LEAF, 1)
	tree(p, 4.4, -1.6, 1.4, DARK, 2)
	p.part(function() -- books for a nest
		p.poly({ -3.4, 14.2, 3.2, 14.2, 3.2, 15.2, -3.4, 15.2 }, WINE[2])
		p.poly({ -2.8, 15.2, 3.6, 15.2, 3.6, 16, -2.8, 16 }, TEAL[2])
	end)
	p.flat({ 2.2, 14.4, 3.1, 14.4, 3.1, 15, 2.2, 15 }, CREAM[1])
	p.flat({ -2.7, 15.35, -1.9, 15.35, -1.9, 15.85, -2.7, 15.85 }, CREAM[1])
	p.at(0.2, 15.6, 1.08, -5, false, function()
		p.part(function()
			p.lump(0, 3.3, 3.2, 3.5, OWL)
			p.oval(-2.8, 3, 1.1, 2.6, OWL[3], 8)
			p.oval(2.8, 3, 1.1, 2.6, OWL[3], -8)
			p.poly({ -2.5, 7.8, -3.1, 10, -0.9, 9 }, OWL[2])
			p.poly({ 2.5, 7.8, 3.1, 10, 0.9, 9 }, OWL[2])
			p.oval(0, 7, 3, 2.35, OWL[2])
		end)
		p.dot(0, 2.7, 2, 2.5, CREAM[2])
		for row = 0, 2 do
			for k = -1, 1 do
				local x, y = k * 1 + (row % 2) * 0.5 - 0.25, 4 - row * 1.1
				p.line({ x - 0.36, y, x, y - 0.36, x + 0.36, y }, 0.22, OWL[2])
			end
		end
		p.dot(-1.25, 6.9, 1.35, 1.35, CREAM[2])
		p.dot(1.25, 6.9, 1.35, 1.35, CREAM[2])
		p.line({ -1.95, 7.2, -1.3, 6.75, -0.6, 7.1 }, 0.28, INK)
		p.line({ 1.95, 7.2, 1.3, 6.75, 0.6, 7.1 }, 0.28, INK)
		p.part(function()
			p.poly({ -0.42, 6.3, 0.42, 6.3, 0, 5.3 }, GOLD[2])
		end)
		-- Spectacles, halfway down his beak: two small squares.
		for side = -1, 1, 2 do
			p.line(
				{ side * 0.4, 6.1, side * 1.9, 6.2, side * 1.8, 5.1, side * 0.6, 5.1, side * 0.4, 6.1 },
				0.24,
				GOLD[2]
			)
			p.line({ side * 0.7, 5.8, side * 1.1, 5.4 }, 0.16, WHITE)
		end
		hat(p, 0.7, 8.9, 1.15, -13, PLUM, 1.7)
	end)
	-- What he breathes out.
	p.lamp(3.4, 21, 0.3, 0.3, rgb(0xE8FFE0), 0.9)
	p.lamp(5.4, 22, 1.55, 1.55, rgb(0xC6F7D4), 0.5)
	p.lamp(5.4, 22, 1.35, 1.35, rgb(0x6FC9A6), 0.4)
	p.lamp(4.9, 22.6, 0.4, 0.3, WHITE, 0.95)
end

local function cat(c: any)
	local p = pen(c, 336, -8.4, 1.12, 0)
	p.part(function() -- a pillar somebody has taken for a table
		p.poly({ -3.6, -2.4, 3.6, -2.4, 3.2, -0.6, -3.2, -0.6 }, STONE[2])
		p.poly({ -4.4, -0.6, 4.4, -0.6, 4.4, 0.2, -4.4, 0.2 }, STONE[1])
	end)
	local china: Tones = { rgb(0xFFFFFF), rgb(0xF4F0DA), rgb(0xBFC9B8) }
	p.part(function() -- the handle was his tail
		p.rod({ 2.9, 1.6, 4.6, 1.5, 5.5, 2.8, 5, 4.4, 3.4, 4.6 }, 0.75, CAT[2])
	end)
	for _, q in { { 4.6, 1.55 }, { 5.45, 2.7 }, { 5.1, 4.2 } } do
		p.dot(q[1], q[2], 0.36, 0.36, CAT[3])
	end
	p.part(function()
		p.poly(
			soften({ -2.4, 2, -4, 3, -5, 5.4, -5.8, 5.6, -5.5, 6.3, -4.3, 6.2, -3.4, 4.6, -2.2, 4.2 }, 1),
			china[2]
		)
		p.lump(0.3, 2.9, 3.4, 2.8, china)
	end)
	p.flat({ -1.9, 0.6, 2.5, 0.6, 2, 0.2, -1.4, 0.2 }, TEAL[2])
	p.line({ -2.7, 1.5, -1.2, 1, 0.5, 0.9, 2.2, 1.1, 3.2, 1.6 }, 0.3, TEAL[2])
	for _, q in { { -1.6, 2.4 }, { 0.4, 2 }, { 2.3, 2.6 } } do
		p.flat(
			{
				q[1],
				q[2] + 0.62,
				q[1] + 0.2,
				q[2] + 0.2,
				q[1] + 0.62,
				q[2],
				q[1] + 0.2,
				q[2] - 0.2,
				q[1],
				q[2] - 0.62,
				q[1] - 0.2,
				q[2] - 0.2,
				q[1] - 0.62,
				q[2],
				q[1] - 0.2,
				q[2] + 0.2,
			},
			TEAL[2]
		)
	end
	-- From here up he is still a cat: fur, with a torn edge.
	p.flat(
		{
			-2.8,
			4.3,
			-2,
			3.4,
			-1.2,
			4,
			-0.3,
			3.2,
			0.6,
			3.9,
			1.5,
			3.3,
			2.3,
			4.1,
			3.1,
			3.8,
			2.6,
			4.9,
			1.2,
			5.7,
			-0.8,
			5.7,
			-2.2,
			5,
		},
		CAT[2]
	)
	p.part(function()
		p.poly({ -2.2, 7.6, -2.7, 10.4, -0.3, 9.4 }, CAT[2])
		p.poly({ 2.6, 7.6, 3.1, 10.4, 0.7, 9.4 }, CAT[2])
		p.oval(0.2, 7.2, 2.75, 2.2, CAT[2])
	end)
	p.flat({ -1.9, 8.6, -2.3, 9.7, -1, 9.2 }, WINE[1])
	p.flat({ 2.3, 8.6, 2.7, 9.7, 1.4, 9.2 }, WINE[1])
	p.dot(0.2 + p.Sun * 0.9, 7.9, 1.3, 0.9, CAT[1], 0.75)
	for k = -1, 1 do
		p.line({ 0.2 + k * 0.62, 9.1, 0.2 + k * 0.5, 8.3 }, 0.26, CAT[3])
	end
	p.dot(-0.3, 6.3, 0.75, 0.6, WHITE)
	p.dot(0.7, 6.3, 0.75, 0.6, WHITE)
	-- He is not amused.
	for side = -1, 1, 2 do
		local x = 0.2 + side * 1.2
		p.dot(x, 7.2, 0.6, 0.62, rgb(0xE8FF9A))
		p.dot(x, 7.1, 0.24, 0.5, INK)
		p.flat({ x - 0.75, 7.35, x + 0.75, 7.35, x + 0.75, 8, x - 0.75, 8 }, CAT[2])
		p.line({ x - 0.68, 7.36, x + 0.68, 7.36 }, 0.22, INK)
	end
	p.dot(0.2, 6.6, 0.26, 0.2, WINE[2])
	p.line({ -0.5, 5.85, 0.2, 6.1, 0.9, 5.85 }, 0.2, INK)
	for side = -1, 1, 2 do
		p.line({ 0.2 + side * 1.7, 6.5, 0.2 + side * 3.5, 6.8 }, 0.13, WHITE, 0.9)
		p.line({ 0.2 + side * 1.7, 6.2, 0.2 + side * 3.4, 6 }, 0.13, WHITE, 0.9)
	end
	p.part(function() -- and he wears the lid
		p.poly(soften({ -1.7, 9, 2.1, 9, 1.4, 10.2, 0.2, 10.6, -1, 10.2 }, 1), china[2])
		p.lump(0.2, 11, 0.6, 0.55, { TEAL[1], TEAL[2], TEAL[3] })
	end)
	p.line({ -1.4, 9.2, 0.2, 9, 1.8, 9.2 }, 0.26, TEAL[2])
	for k = 0, 5 do -- steam from the spout
		local r = 0.4 + 0.16 * k
		p.lamp(-5.9 - 0.3 * k + 0.45 * sin(k * 1.4), 7.2 + k * 0.95, r, r * 0.9, WHITE, 0.6 - k * 0.09)
	end
end

-- ─── Above ──────────────────────────────────────────────────────────────────────────

local SIGNS = {
	{ -- an owl
		az = 24,
		el = 60,
		size = 1.35,
		lines = {
			{
				-5.4,
				8.8,
				-2.8,
				6.9,
				0,
				6.3,
				2.8,
				6.9,
				5.4,
				8.8,
				5.3,
				3.6,
				5.8,
				-1,
				4.2,
				-5.2,
				0,
				-7.4,
				-4.2,
				-5.2,
				-5.8,
				-1,
				-5.3,
				3.6,
				-5.4,
				8.8,
			},
			{ -0.4, 4, -1.4, 2.3, -3.4, 2.3, -4.4, 4, -3.4, 5.7, -1.4, 5.7, -0.4, 4 },
			{ 0.4, 4, 1.4, 2.3, 3.4, 2.3, 4.4, 4, 3.4, 5.7, 1.4, 5.7, 0.4, 4 },
			{ -0.8, 2.2, 0, 0.6, 0.8, 2.2 },
			{ -5.3, 3.6, -3.4, -0.6, -4.2, -5.2 },
			{ 5.3, 3.6, 3.4, -0.6, 4.2, -5.2 },
			{ -8.4, -8.6, -3, -7.8, 0, -7.4, 4, -7.8, 8.6, -7 },
		},
		eyes = { -2.4, 4, 2.4, 4 },
	},
	{ -- a hat
		az = 104,
		el = 52,
		size = 1.25,
		lines = {
			{
				-7.4,
				-3,
				-3.4,
				-4.4,
				0.6,
				-4.6,
				4.4,
				-4,
				7.4,
				-2.4,
				3,
				-1.8,
				1.8,
				2.4,
				3.8,
				6.4,
				-0.4,
				4.6,
				-2.8,
				0.6,
				-3.4,
				-2.6,
				-7.4,
				-3,
			},
			{ -3.4, -2.6, 0, -2.9, 3, -1.8 },
		},
	},
	{ -- a key
		az = 172,
		el = 50,
		size = 1.15,
		lines = {
			{ -8, 0, -6.8, 2.6, -4.2, 3.2, -2, 1.6, -1.6, 0, -2, -1.6, -4.2, -3.2, -6.8, -2.6, -8, 0 },
			{ -1.6, 0, 3, 0, 5.6, 0, 8.2, 0, 8.2, -3 },
			{ 5.6, 0, 5.6, -2.4 },
		},
	},
	{ -- a frog with a crown
		az = 250,
		el = 54,
		size = 1.3,
		lines = {
			{
				-3.6,
				3.4,
				-3,
				5.4,
				-1.4,
				4.4,
				1.4,
				4.4,
				3,
				5.4,
				3.6,
				3.4,
				4.6,
				0.6,
				3,
				-2.6,
				0,
				-3.6,
				-3,
				-2.6,
				-4.6,
				0.6,
				-3.6,
				3.4,
			},
			{ -4.6, 0.6, -7, -1.6, -5.4, -4.6, -7.6, -4.8 },
			{ 4.6, 0.6, 7, -1.6, 5.4, -4.6, 7.6, -4.8 },
			{ -1.8, 5, -2.4, 8, -0.8, 6.6, 0, 8.6, 0.8, 6.6, 2.4, 8, 1.8, 5 },
			{ -2.4, 1, 0, 0, 2.4, 1 },
		},
	},
} :: { any }

local function signs(c: any)
	local gold = rgb(0xFFDF94)
	for _, s in SIGNS do
		c:Glow(s.az, s.el, 13 * s.size, 12 * s.size, rgb(0x0A4A4A), 0.5)
		for _, stroke in s.lines do
			local line = {}
			for i = 1, #stroke, 2 do
				local a, e = c:At(s.az, s.el, stroke[i] * s.size, stroke[i + 1] * s.size)
				table.insert(line, a)
				table.insert(line, e)
			end
			c:Line(line, 0.3, gold, 0.62)
			for i = 1, #line, 2 do
				c:Glow(line[i], line[i + 1], 1.3, 1.3, gold, 0.4)
				c:Disc(line[i], line[i + 1], 0.34, rgb(0xFFF8DC))
			end
		end
		for i = 1, #(s.eyes or {}), 2 do
			local a, e = c:At(s.az, s.el, s.eyes[i] * s.size, s.eyes[i + 1] * s.size)
			c:Glow(a, e, 3, 3, gold, 0.6)
			c:Shape(a, e, Brushes.star(4, 1.7, 0.42), rgb(0xFFF8DC))
		end
	end
end

-- A shooting star: its head at the place, its tail to a side.
local function falling(c: any, az: number, el: number, long: number, turn: number)
	for k = 0, 9 do
		local t = k / 10
		local w = 0.42 * (1 - t)
		c:Shape(az, el, { t * long, w, t * long, -w, long, 0 }, rgb(0xFFE9A8):Lerp(WHITE, 1 - t), 0.2, turn)
	end
	c:Glow(az, el, 3.2, 3.2, rgb(0xFFEFB4), 0.7)
	c:Shape(az, el, Brushes.star(5, 1.35, 0.6), rgb(0xFFF9DC), 1, turn + 20)
end

-- ─── Below ──────────────────────────────────────────────────────────────────────────

-- The land as it lies: a place on it, and from there x to the right, y away, h up; all in degrees as seen at that place.
local function plane(az: number, el: number): (number, number, number?) -> (number, number)
	local far = 1 / math.tan(rad(-el))
	local unit = rad(1) * sqrt(1 + far * far)
	return function(x: number, y: number, h: number?): (number, number)
		local side, ahead = x * unit, far + y * unit
		return az + deg(atan2(side, ahead)),
			-deg(atan2(1 - (h or 0) * unit, sqrt(side * side + ahead * ahead)))
	end
end

local function laid(c: any, at: any, points: { number }, colour: Color3, alpha: number?, h: number?)
	local list = {}
	for i = 1, #points, 2 do
		local a, e = at(points[i], points[i + 1], h)
		table.insert(list, a)
		table.insert(list, e)
	end
	c:Fill(list, colour, alpha)
end

local function band(r: number, wide: number, from: number, to: number): { number }
	local list = {}
	local count = clamp(ceil(abs(to - from) * r / 60), 6, 60)
	for pass = 0, 1 do
		for i = 0, count do
			local a = rad(from + (to - from) * (if pass == 0 then i else count - i) / count)
			local q = r + (if pass == 0 then wide / 2 else -wide / 2)
			table.insert(list, q * cos(a))
			table.insert(list, q * sin(a))
		end
	end
	return list
end

-- What stays free of clouds: a place, and how far around it.
local OPEN = {
	{ 330, -37, 15 },
	{ 14, -47, 19 },
	{ 74, -38, 9 },
	{ 150, -40, 10 },
	{ 206, -50, 10 },
	{ 272, -40, 10 },
}

local function free(az: number, el: number): number
	local x, y, z = Brushes.way(az, el)
	local best = 99
	for _, o in OPEN do
		local a, b, d = Brushes.way(o[1], o[2])
		best = min(best, deg(math.acos(clamp(x * a + y * b + z * d, -1, 1))) - o[3])
	end
	return best
end

local function woods(c: any)
	-- Meadows and the dark between them.
	c:Field(-90, -15, 1.2, function(az, el)
		local x, y, z = Brushes.way(az, el)
		local n = Brushes.fbm(x * 5 + 3, y * 5, z * 5)
		local t = smooth(-0.25, 0.45, n)
		local deep = smooth(-20, -70, el)
		return 0.07 + 0.22 * t * (1 - deep * 0.6),
			0.36 + 0.26 * t * (1 - deep * 0.5),
			0.35 + 0.12 * t,
			smooth(-15, -21, el)
	end)
	-- Tops of trees, from far to near: three balls each, a light side.
	for k = 1, 1100 do
		local el = -deg(math.asin(0.29 + 0.68 * (k - 0.5 + 12 * (luck(k, 4) - 0.5)) / 1100))
		local az = k * 137.508 + (luck(k, 5) - 0.5) * 9
		local x, y, z = Brushes.way(az, el)
		local thick = Brushes.fbm(x * 5 + 3, y * 5, z * 5)
		if thick > 0.12 + 0.3 * luck(k, 6) then
			continue
		end
		local deep = smooth(-14, -60, el)
		local tint = luck(k, 2)
		if tint > 0.72 and el > -58 then
			local h = 3.2 + 3 * smooth(-16, -50, el) + luck(k, 7)
			fir(
				c,
				az,
				el - 1,
				h,
				{ LEAF[1], rgb(0x349474):Lerp(rgb(0x1E6E60), deep), rgb(0x14585A):Lerp(rgb(0x0C4146), deep) },
				0
			)
			continue
		end
		local r = 0.9 + 1.3 * smooth(-14, -50, el) + 0.6 * luck(k, 1)
		local shade = rgb(0x175F58):Lerp(rgb(0x0C4246), deep)
		local body =
			rgb(0x2F8F70):Lerp(rgb(0x1A665C), deep):Lerp(rgb(0x4DAE74), tint * 0.5 * (1 - deep * 0.5))
		local light = rgb(0x74CC88):Lerp(rgb(0x35906E), deep)
		local s = moonward(az)
		for pass = 1, 2 do
			for b = 0, 2 do
				local w = rad(90 + b * 120 + 60 * luck(k, 8))
				local q = r * (0.62 + 0.18 * luck(k, b + 9))
				local a, e = c:At(
					az,
					el,
					0.62 * r * cos(w) + (pass - 1) * s * 0.14 * r,
					0.5 * r * sin(w) + (pass - 1) * 0.2 * r
				)
				c:Oval(
					a,
					e,
					q * (if pass == 1 then 1.12 else 0.82),
					q * (if pass == 1 then 1 else 0.7),
					if pass == 1 then shade else body
				)
			end
		end
		local a, e = c:At(az, el, s * r * 0.42, r * 0.62)
		c:Oval(a, e, r * 0.36, r * 0.24, light)
	end
end

local function labyrinth(c: any)
	local at = plane(14, -47)
	laid(c, at, band(9.5, 19, 0, 360), rgb(0x9CCB86))
	laid(c, at, band(7.5, 15, 0, 360), rgb(0xBFE59A), 0.7)
	local walls = {}
	for i, q in
		{ { 3.4, 60, 330 }, { 6.8, 115, 405 }, { 10.2, -20, 250 }, { 13.6, 100, 440 }, { 17, 285, 620 } }
	do
		table.insert(walls, band(q[1], 1.5, q[2], q[3]))
		for k = 0, i do -- walls across
			local a = rad(q[2] + (q[3] - q[2]) * (k + 0.5 + 0.3 * luck(i, k)) / (i + 1.4))
			if i < 5 and k % 2 == 0 then
				local x0, y0, x1, y1 =
					q[1] * cos(a), q[1] * sin(a), (q[1] + 3.4) * cos(a), (q[1] + 3.4) * sin(a)
				local nx, ny = -sin(a) * 0.75, cos(a) * 0.75
				table.insert(
					walls,
					{ x0 + nx, y0 + ny, x1 + nx, y1 + ny, x1 - nx, y1 - ny, x0 - nx, y0 - ny }
				)
			end
		end
	end
	for _, h in { 0, 0.4, 0.8, 1.2 } do
		for _, w in walls do
			laid(c, at, w, if h == 0 then rgb(0x0B3F42) else rgb(0x14605A), 1, h)
		end
	end
	for _, w in walls do
		laid(c, at, w, rgb(0x46B07A), 1, 1.6)
	end
	-- In the middle a star made of light, for whoever finds it.
	local a, e = at(0, 0)
	c:Glow(a, e, 6, 5, rgb(0xFFE08A), 0.8)
	local gold = Brushes.star(5, 1.7, 0.8)
	laid(c, at, gold, rgb(0xFFC94A), 1, 0.4)
	laid(c, at, gold, rgb(0xFFF3B4), 1, 0.9)
	-- And the broom that went in there, some time ago.
	local bx, by = at(-6.6, -8.4, 1.8)
	local p = pen(c, bx, by, 0.92, 0, 0.22)
	p.at(0.6, 0, 1, 24, false, function()
		broom(p)
	end)
	for _, q in { { 4.6, -16.6 }, { -1.6, -17.4 }, { 11.8, 1.4 }, { -8.6, 8.2 }, { 5, 8.4 } } do
		local x, y = at(q[1], q[2], 2)
		c:Glow(x, y, 2.6, 2.6, rgb(0xFFD76A), 0.8)
		c:Disc(x, y, 0.42, rgb(0xFFF6CC))
	end
end

local function pond(c: any)
	local at = plane(330, -37)
	laid(c, at, band(7, 14, 0, 360), rgb(0x0F4C4C))
	for k = 0, 27 do -- stones around it
		local w = rad(k * 360 / 28)
		local x, y = at(13.6 * cos(w), 13.6 * sin(w))
		local r = 0.85 + 0.4 * luck(k, 9)
		c:Oval(x, y - 0.2, r + 0.2, r * 0.7 + 0.2, INK)
		c:Oval(x, y, r, r * 0.7, ROCK[2])
		c:Oval(x, y + 0.2, r * 0.7, r * 0.36, ROCK[1])
	end
	laid(c, at, band(6.35, 12.7, 0, 360), rgb(0x1E8278))
	laid(c, at, band(5.6, 11.2, 0, 360), rgb(0x2B9C88))
	local x, y = at(0, 0)
	c:Glow(x, y, 10, 7, rgb(0xD8F6A6), 0.65)
	-- The moon, upside down, with its hat.
	local function mirrored(points: { number }, size: number, dx: number, dy: number): { number }
		local list = {}
		local co, si = cos(rad(24)), sin(rad(24))
		for i = 1, #points, 2 do
			local px, py = points[i] * size, points[i + 1] * size
			table.insert(list, dx + px * co - py * si)
			table.insert(list, dy - (px * si + py * co) * 1.25)
		end
		return list
	end
	laid(c, at, mirrored(crescent(9.1, 0.42), 0.8, 0, -0.4), rgb(0xFFF0AE))
	laid(c, at, mirrored(crescent(9.1, 0.42, 1), 0.8, 0, -0.4), rgb(0xFFFBDC))
	laid(c, at, { 0.4, -9.2, 4.2, -8.2, 3.7, -9.4, 4.6, -11.4, 2.2, -10 }, rgb(0x70429E), 0.9)
	for k = 1, 7 do -- lines of still water
		local w = 10.6 * sqrt(1 - ((k - 4) / 4.4) ^ 2)
		local yy = (k - 4) * 2.9
		laid(
			c,
			at,
			{ -w * 0.8, yy, w * 0.5, yy, w * 0.5, yy + 0.32, -w * 0.8, yy + 0.32 },
			rgb(0x2B9C88),
			0.75
		)
	end
	for _, q in
		{ { -8.8, 4, 1.7 }, { -9.6, 0.6, 1.2 }, { 9, 4.6, 1.8 }, { 8.4, -4.2, 1.4 }, { -6.6, -7.4, 1.6 } }
	do
		laid(
			c,
			at,
			(function()
				local list = { q[1], q[2] }
				for k = 0, 14 do
					local w = rad(30 + k * 21.4)
					table.insert(list, q[1] + q[3] * cos(w))
					table.insert(list, q[2] + q[3] * sin(w))
				end
				return list
			end)(),
			rgb(0x7FD67E)
		)
	end
	local fx, fy = at(9, 5, 0.5)
	c:Disc(fx, fy, 0.75, WINE[1])
	c:Disc(fx, fy + 0.2, 0.36, CREAM[1])
end

local function hamlet(c: any, az: number, el: number, seed: number, far: number)
	c:Glow(az, el, 11, 8, rgb(0xFFCB6A), 0.6)
	local cloth = { WINE, PLUM, TEAL }
	local spots = {
		{ -4.6, 2.6 },
		{ 0.4, 3.4 },
		{ 5, 2 },
		{ -6.4, -0.8 },
		{ -1.6, -0.6 },
		{ 3.6, -1.6 },
		{ -3.4, -4 },
		{ 1.4, -4.6 },
	}
	local p = pen(c, az, el, 0.62, far, 0.15)
	for i, q in spots do
		house(
			p,
			q[1] * 1.7 + luck(seed, i),
			q[2] * 1.5,
			0.86,
			2.6 + 1.6 * luck(seed, i + 9),
			1.2 * (if i % 2 == 0 then 1 else -1),
			cloth[(i + seed) % 3 + 1],
			i == 2
		)
	end
end

-- The clouds from the horizon to the feet: { elevation, half the width of a billow }.
local BANKS = { { -21, 2.6 }, { -26, 3.1 }, { -32, 3.7 }, { -39, 4.3 }, { -47, 5 }, { -56, 5.6 }, { -65, 6 } }

local function clouds(c: any)
	for i, row in BANKS do
		local el, r = row[1], row[2]
		local deep = smooth(-20, -62, el)
		local count = floor(360 * cos(rad(el)) / (r * 3) + 0.5)
		for k = 0, count - 1 do
			local much = luck(i * 9.1, k)
			local az = (k + 0.5 * (i % 2) + (much - 0.5) * 0.6) * 360 / count
			local e = el + 1.6 * sin(rad(az * 3 + i * 70)) + (luck(i, k + 40) - 0.5) * r * 0.5
			local room = free(az, e)
			if room < r * 1.3 or (much < 0.17 and i > 1) then
				if room > 3 and i < 6 then -- firs look out where there is none
					for j = -1, 1, 2 do
						fir(
							c,
							az + j * r * 0.9 / cos(rad(e)),
							e - r * 0.9,
							r * (1.1 + 0.4 * luck(k, j + 3)),
							{ DARK[1], rgb(0x2A8A70), rgb(0x0F4B4B) },
							0
						)
					end
				end
				continue
			end
			local silver = bump(az, MOON, 50)
			local of = {
				rgb(0xD2F4BC):Lerp(rgb(0x7CCB9E), deep):Lerp(rgb(0xF6FCCB), silver * 0.6),
				rgb(0xA2E0B0):Lerp(rgb(0x55B490), deep):Lerp(rgb(0xB4E6A8), silver * 0.4),
				rgb(0x55AE90):Lerp(rgb(0x2A8274), deep),
				rgb(0x237064):Lerp(rgb(0x0F4C4E), deep),
			}
			if luck(i, k + 80) > 0.35 then
				fir(
					c,
					az + 2,
					e + r * 0.1,
					r * (1.3 + 0.5 * much),
					{ DARK[1], rgb(0x2A8A70), rgb(0x0F4B4B) },
					0
				)
			end
			local p = pen(c, az, e, r, 0, 0.16)
			for tier = 0, 1 do -- high ones behind, a row of lower ones in front
				local puffs = {}
				local last = if tier == 0 then 2 else 4
				for j = 0, last do
					local u = j / last * 2 - 1
					local q = i * 7 + j + tier * 20
					table.insert(puffs, u * (if tier == 0 then 0.85 else 1.75) + (luck(q, k) - 0.5) * 0.35)
					table.insert(
						puffs,
						(if tier == 0 then 0.5 else -0.08) + (luck(q, k + 3) - 0.5) * 0.2 - 0.14 * u * u
					)
					table.insert(
						puffs,
						(if tier == 0 then 0.8 else 0.78) * (0.8 + 0.5 * luck(q, k + 6)) * (1 - 0.34 * u * u)
					)
				end
				p.heap(puffs, of, 0.72, 0.93)
			end
		end
	end
	-- Straight down it is only mist, and one sees the lights through it.
	c:Field(-90, -58, 1.2, function(az, el)
		local x, y, z = Brushes.way(az, el)
		local n = Brushes.fbm(x * 3.2 + 4, y * 3.2, z * 3.2)
		local m = Brushes.fbm(x * 7 + 1, y * 7, z * 7 + 9)
		local t = clamp(0.5 + n * 0.8 + m * 0.25, 0, 1)
		return 0.18 + 0.32 * t, 0.52 + 0.28 * t, 0.46 + 0.18 * t, smooth(-62, -78, el) * (0.55 + 0.45 * t)
	end)
end

local function sparks(c: any)
	for k = 1, 150 do -- glow-worms over the land
		local az = k * 137.508
		local el = -4 - 15 * luck(k, 71)
		c:Glow(az, el, 0.85, 0.85, rgb(0xF6FF9A), 0.55)
		c:Disc(az, el, 0.13, rgb(0xFFFFE0), 0.95)
	end
end

-- ─── The meadow ─────────────────────────────────────────────────────────────────────

local function road(az: number): number
	return -14.6 + 1.1 * sin(rad(az * 3 + 40)) + 0.6 * sin(rad(az * 8))
end

-- Where a tree would stand in front of something.
local function taken(az: number, el: number): boolean
	return apart(az, 82) < 23
		or apart(az, 205) < 27
		or (apart(az, 21) < 9 and el > -19)
		or (apart(az, 243) < 12 and el > -18)
		or apart(az, 330) < 16
		or (apart(az, 288) < 9 and el < -11)
		or (apart(az, 158) < 21 and el > -16.4)
		or abs(el - road(az)) < 1.1
end

local function meadow(c: any)
	c:Field(-22, -8, 0.9, function(az, el)
		if el > ground(az) - 0.6 then
			return 0.4, 0.8, 0.5, 0
		end
		local x, y, z = Brushes.way(az, el)
		local n = Brushes.fbm(x * 9 + 2, y * 26, z * 9)
		return 0.36, 0.74, 0.5, 0.42 * smooth(-0.1, 0.6, n) * smooth(-22, -17, el)
	end)
	-- One road goes round everything, and there are lamps on it.
	for pass = 1, 3 do
		for az = 104, 416, 2 do
			if apart(az, 205) > 24 then
				local w = ({ 1.9, 1.4, 0.6 })[pass]
				c:Line(
					{ az, road(az), az + 2, road(az + 2) },
					w,
					({ rgb(0x145652), rgb(0x62AE80), rgb(0x9AD494) })[pass],
					if pass == 3 then 0.45 else 1
				)
			end
		end
	end
	for k = 0, 39 do
		local az = 107 + k * 7.9
		if apart(az, 205) > 26 and apart(az, 21) > 8 then
			local p = pen(c, az, road(az) + (if k % 2 == 0 then 0.9 else -1), 1, 0, 0.12)
			p.part(function()
				p.rod({ 0, -0.3, 0, 1.9 }, 0.16, IRON[2])
			end)
			lantern(p, 0, 2.4, 0.46)
		end
	end
	local spots = {}
	for k = 1, 210 do
		local az, el = k * 137.508 % 360, -10 - 9 * luck(k, 91)
		if el < ground(az) - 1 and not taken(az, el) and math.noise(az * 0.09, el * 0.2, 4.4) > -0.12 then
			table.insert(spots, { el, az, luck(k, 92), luck(k, 93) })
		end
	end
	table.sort(spots, function(a, b)
		return a[1] > b[1]
	end)
	for i, q in spots do
		local size = 0.62 + 0.09 * (-10 - q[1])
		if q[3] > 0.7 then
			fir(c, q[2], q[1], 3.4 * size + q[4], { LEAF[1], LEAF[2], DARK[2] }, 0)
		else
			local p = pen(c, q[2], q[1], size, 0, 0.13)
			tree(p, 0, 0, 0.95 + 0.5 * q[4], if q[3] > 0.3 then LEAF else DARK, i)
		end
	end
end

local function pumpkin(p: any, x: number, y: number, r: number)
	local ORANGE: Tones = { rgb(0xFFC06A), rgb(0xF28A3A), rgb(0xB9532E) }
	p.part(function()
		p.oval(x - r * 0.62, y, r * 0.62, r * 0.78, ORANGE[if p.Sun < 0 then 2 else 3])
		p.oval(x + r * 0.62, y, r * 0.62, r * 0.78, ORANGE[if p.Sun > 0 then 2 else 3])
		p.oval(x, y - r * 0.03, r * 0.56, r * 0.86, ORANGE[2])
		p.rod({ x, y + r * 0.8, x + r * 0.2, y + r * 1.15 }, r * 0.22, LEAF[3])
	end)
	p.dot(x + p.Sun * r * 0.62, y + r * 0.26, r * 0.26, r * 0.3, ORANGE[1])
	p.dot(x + p.Sun * r * 0.12, y + r * 0.4, r * 0.2, r * 0.26, ORANGE[1])
end

local function tent(p: any, x: number, y: number, s: number, of: Tones)
	p.at(x, y, s, 0, false, function()
		p.glow(0, 1, 3.6, rgb(0xFFC860), 0.55)
		p.part(function()
			p.rod({ 0, 3.4, 0, 5 }, 0.16, WOOD[2])
			p.poly({ 0, 5, 1.5, 4.6, 0, 4.2 }, of[1])
			p.poly({ -2.4, 0, 2.4, 0, 2.1, 1.9, 0, 3.7, -2.1, 1.9 }, CREAM[2])
		end)
		for k = -1, 1 do
			p.flat(
				{
					k * 1.6 - 0.36,
					0,
					k * 1.6 + 0.36,
					0,
					k * 1.36 + 0.3,
					1.9,
					0.06,
					3.6,
					-0.06,
					3.6,
					k * 1.36 - 0.3,
					1.9,
				},
				of[2]
			)
		end
		p.part(function()
			p.poly(
				{
					-2.5,
					1.9,
					-2,
					1.4,
					-1.4,
					1.8,
					-0.7,
					1.4,
					0,
					1.8,
					0.7,
					1.4,
					1.4,
					1.8,
					2,
					1.4,
					2.5,
					1.9,
					2.2,
					2.2,
					-2.2,
					2.2,
				},
				of[2]
			)
		end)
		p.lit({ -0.5, 0, 0.5, 0, 0, 1.6 }, GLOW)
	end)
end

local function garden(c: any)
	-- Whoever has come to see the race sleeps here.
	local p = pen(c, 158, -13.4, 1, 0, 0.13)
	for i, q in
		{
			{ -16, 0.8, 0.8 },
			{ -9.6, 1.5, 0.72 },
			{ 8.4, 1.4, 0.76 },
			{ 15.4, 0.7, 0.8 },
			{ -12.4, -2.2, 1 },
			{ -3.4, -1, 0.92 },
			{ 4.6, -2, 1.04 },
			{ 12, -2.4, 1 },
		}
	do
		tent(p, q[1], q[2], q[3], ({ WINE, PLUM, TEAL })[i % 3 + 1])
	end
	p.glow(0.6, -3.4, 4, rgb(0xFFB050), 0.7) -- a fire, and two who wait for the soup
	p.part(function()
		p.rod({ -0.6, -4, 1.8, -3.6 }, 0.34, WOOD[3])
		p.rod({ -0.6, -3.6, 1.8, -4 }, 0.34, WOOD[3])
	end)
	p.lit({ -0.3, -3.7, 1.5, -3.7, 1.2, -2.6, 0.8, -2.9, 0.6, -1.7, 0.2, -2.7, -0.1, -2.5 }, EMBER)
	p.lit({ 0.1, -3.7, 1.1, -3.7, 0.6, -2.4 }, GLOW)
	p.at(-2.2, -3.2, 0.5, 0, false, function()
		pupil(p, { cloak = PLUM, sit = true })
	end)
	p.at(3.4, -3.2, 0.5, 0, true, function()
		pupil(p, { bunny = true, cloak = WINE, sit = true })
	end)

	-- Pumpkins; the largest has been let.
	local g = pen(c, 327, -15, 1, 0, 0.14)
	for _, q in
		{ { -9, 1.6, 0.9 }, { -5.4, 2.4, 0.8 }, { 8.4, 2, 0.8 }, { 11.4, 0.4, 1.1 }, { -11.4, -0.6, 1.1 } }
	do
		pumpkin(g, q[1], q[2], q[3])
	end
	g.glow(0, 0.4, 6, rgb(0xFFC860), 0.5)
	pumpkin(g, 0, 0.4, 3)
	pane(g, -1.6, 0.2, 0.42, 1.2, WOOD[2])
	pane(g, 1.6, 0.2, 0.42, 1.2, WOOD[2])
	g.part(function()
		g.poly(arch(0, -2, 0.7, 2.4), WOOD[2])
		g.poly({ 1.2, 2.6, 1.9, 2.4, 1.9, 4.2, 1.2, 4.2 }, STONE[3])
	end)
	for k = 0, 3 do
		g.dot(1.7 + 0.3 * k, 4.9 + k * 0.7, 0.35 + 0.13 * k, 0.32 + 0.12 * k, CLOUD[1], 0.6 - k * 0.1)
	end
	for _, q in { { -5.4, -1.8, 1.4 }, { 5.2, -1.4, 1.2 }, { 8.4, -2.6, 1.5 }, { -9, -3.2, 1.2 } } do
		pumpkin(g, q[1], q[2], q[3])
	end

	-- Old stones, and somebody who tries out in the middle what the book says.
	local s = pen(c, 288, -13.8, 1.05, 0, 0.14)
	s.dot(0, -0.6, 7, 1.7, rgb(0x7FE0A0), 0.35)
	s.glow(0, 0.6, 8, rgb(0xC8FFA0), 0.6)
	for pass = 1, 2 do
		for k = 0, 8 do
			local a = rad(k * 40 + 10)
			if (sin(a) > 0) == (pass == 1) then
				local x, y = 7.4 * cos(a), -0.8 + 1.9 * sin(a)
				local h = 3.9 + 0.5 * luck(k, 17) - 0.7 * sin(a)
				local tilt = (luck(k, 18) - 0.5) * 0.5
				s.part(function()
					s.poly(
						{ x - 0.85, y, x + 0.85, y, x + 0.7 + tilt, y + h, x - 0.7 + tilt, y + h - 0.1 },
						ROCK[2]
					)
				end)
				s.flat(
					{
						x + s.Sun * 0.7,
						y + 0.1,
						x + s.Sun * 0.25,
						y + 0.1,
						x + s.Sun * 0.2 + tilt,
						y + h,
						x + s.Sun * 0.55 + tilt,
						y + h - 0.2,
					},
					ROCK[1]
				)
			end
		end
		for k = 0, 2 do -- some still carry their roof
			local x, y = ({ -4.4, 0.6, -5.4 })[k + 1], ({ 4.4, 4.5, 3 })[k + 1]
			if (k < 2) == (pass == 1) then
				s.part(function()
					s.poly({ x - 2.1, y, x + 2.1, y + 0.1, x + 2, y + 1.1, x - 2, y + 1 }, ROCK[2])
				end)
				s.flat({ x - 2, y + 0.7, x + 2, y + 0.75, x + 1.9, y + 1.1, x - 1.9, y + 1 }, ROCK[1])
			end
		end
		if pass == 1 then
			s.at(-0.6, 0.3, 0.86, 0, false, function()
				pupil(s, { cloak = WINE, hat = PLUM, sit = true, wide = true })
				s.part(function()
					s.rod({ 1.7, 0.4, 3.2, 2.4 }, 0.26, WOOD[2])
				end)
			end)
			for k = 0, 9 do
				local a = k * 0.7
				s.lamp(
					2 + 0.36 * k * cos(a),
					2.6 + 0.34 * k + 0.2 * k * sin(a),
					0.24,
					0.24,
					if k % 2 == 0 then GLOW else rgb(0xFFB0C0)
				)
			end
			star(s, 1.9, 2.5, 0.6, 12)
		end
	end

	-- Below the school: walls, and hedges that somebody has cut into shape.
	local w = pen(c, 20, -10.4, 1, 0, 0.13)
	for side = -1, 1, 2 do
		for k = 0, 3 do
			local x, y = side * (6.4 + k * 6.2), -0.2 - k * 0.34
			local x1 = x + side * 5.4
			w.part(function()
				w.poly({ x, y - 1.5, x1, y - 1.8, x1, y - 0.3, x, y }, STONE[2])
			end)
			w.line({ x, y - 0.1, x1, y - 0.4 }, 0.34, STONE[1])
			w.line({ x, y - 0.9, x1, y - 1.1 }, 0.12, STONE[3])
			w.part(function()
				w.poly(
					{
						x1 - 0.1,
						y - 1.9,
						x1 + side * 0.9,
						y - 1.9,
						x1 + side * 0.9,
						y + 0.5,
						x1 - 0.1,
						y + 0.5,
					},
					STONE[1]
				)
			end)
			lantern(w, x1 + side * 0.4, y + 1.3, 0.5)
			local mx = x + side * 2.6
			if k % 2 == 0 then -- a ball on a ball
				w.heap({ mx, y + 1.1, 1.2 }, LEAF)
				w.heap({ mx, y + 2.8, 0.8 }, LEAF)
			else
				w.part(function()
					w.poly(
						{ mx - 1.2, y + 0.1, mx + 1.2, y + 0.1, mx + 0.1, y + 4, mx - 0.1, y + 4 },
						LEAF[2]
					)
				end)
				w.flat(
					if w.Sun < 0
						then { mx - 1.1, y + 0.2, mx - 0.3, y + 0.2, mx, y + 3.8 }
						else { mx + 1.1, y + 0.2, mx + 0.3, y + 0.2, mx, y + 3.8 },
					LEAF[1]
				)
				w.line({ mx - 0.85, y + 1.2, mx + 0.85, y + 1.6 }, 0.2, DARK[2])
				w.line({ mx - 0.5, y + 2.2, mx + 0.5, y + 2.5 }, 0.2, DARK[2])
			end
		end
	end
end

return {
	Turn = 0,

	Paint = function(c: any, _look: any, _rng: any)
		c:Sweep(air())
		stars(c)
		lights(c)
		signs(c)
		falling(c, 66, 45, 17, 24)
		falling(c, 208, 40, 12, 150)
		moon(c)

		lands(c)
		c:Ridge({
			top = ground,
			low = -26,
			colour = rgb(0x2A8A6A),
			below = rgb(0x176258),
			fade = 9,
			line = 0.3,
			ink = rgb(0x7FD48C),
		})
		woods(c)
		meadow(c)

		wedge(c, 350, 47, 0.8, -1, 7, 0.3)
		wedge(c, 232, 34, 0.75, 1, 7, 0.3)

		floating(c)
		village(c)
		cauldron(c)
		forest(c)
		stadium(c)
		school(c)
		lake(c)
		owl(c)
		cat(c)
		garden(c)
		sparks(c)

		labyrinth(c)
		pond(c)
		clouds(c)
		hamlet(c, 74, -38, 1, 0)
		hamlet(c, 150, -40, 2, 0)
		hamlet(c, 206, -50, 3, 0)
		hamlet(c, 272, -40, 4, 0)

		wedge(c, 98, 27, 1.05, 1, 9, 0)
		flyer(c, 66, 30, 0.8, 14, false, { cloak = WINE, hat = PLUM })
		flyer(c, 80, 20, 0.8, 4, false, { bunny = true, cloak = TEAL }, true)
		hanging(c, 128, 31, 0.8)
		flyer(c, 349, 22, 0.66, -10, true, { bunny = true, cloak = WINE })
	end,
}
