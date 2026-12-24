--!native
-- Pixel Land: a clear morning inside an old game. Everything is made of squares, 256 of them around the horizon.
--
-- Where what stands (azimuth): 0 the castle of the final boss (he is at home: a slipper looks out of the door), 33 to 62 platforms with
-- ladders and a rope bridge, the hero yawns on the left one, 40 the sun, 72 three hearts, 94 the desert in flower pots, 119 the airship
-- made of patches, right of it a slime that has been to the edge three times, 160 a cloud that is still loading, 170 the land of ice,
-- 214 the rainbow one can walk on, over it the square moon, 257 the city with a night of its own, over it two bats with a
-- cable, 294 the lava, where somebody roasts marshmallows, 318 a hole in the picture and the cat that mends it. Below -16 the sea, and from -45 down
-- the map of all levels, seen from above, as flat as a floor.
-- Whoever looks twice: the night of the city has a cord to pull, and the sea snake on the map has taken a level for an egg.
--
-- How: the scenery is written into one grid of letters (GRID, half squares, because faces need them), a letter is a colour. What hangs
-- higher than 25 degrees has a small grid of its own that looks straight at the player (hang), so that its squares stay squares up there.

local sin, cos, tan, rad, abs, sqrt, floor, ceil, max, min, pi =
	math.sin,
	math.cos,
	math.tan,
	math.rad,
	math.abs,
	math.sqrt,
	math.floor,
	math.ceil,
	math.max,
	math.min,
	math.pi
local readu8, writeu8, writeu32, copy, fill =
	buffer.readu8, buffer.writeu8, buffer.writeu32, buffer.copy, buffer.fill
local byte = string.byte

-- All colours there are.
local PAL: { [string]: number } = {
	["1"] = 0x2AA6F2, -- the air, from above
	["2"] = 0x4FB8F6,
	["3"] = 0x7ACDF9,
	["4"] = 0xA2E1FC,
	["5"] = 0xC8F6FF,
	["6"] = 0xA3BFF4, -- mountains
	["7"] = 0x7F9FE8,
	["8"] = 0x93E8A8, -- hills
	["9"] = 0x62CE94,
	w = 0xFFFFFF,
	k = 0x1A1433,
	f = 0x2FAE62, -- woods
	F = 0x1A7A55,
	l = 0xB0F25C, -- grass
	g = 0x4CC94A,
	G = 0x2A8F3C,
	b = 0xC67B3E, -- earth, wood
	B = 0x8A4A2C,
	y = 0xFFCC1A,
	Y = 0xE08A00,
	u = 0xFFF3B0,
	r = 0xF0404A,
	R = 0xA8234C,
	p = 0xFF9EC0,
	v = 0xA070F0, -- the boss
	V = 0x7A3FC8,
	D = 0x45208A,
	n = 0xDDE3F5, -- stone
	m = 0xA3AED2,
	M = 0x626C9C,
	s = 0xFFE08A, -- sand
	S = 0xF2B65A,
	o = 0xFF7A1A, -- lava
	q = 0x6A3E58,
	Q = 0x40253F,
	z = 0x1C2460, -- night
	Z = 0x34439A,
	a = 0x2F86E8, -- sea
	A = 0x56ABF6,
	c = 0x1FB8B0,
}
local COLOUR: { number } = table.create(256, 0)
for letter, hex in PAL do
	COLOUR[byte(letter) + 1] = 0xFF000000 + hex % 256 * 65536 + hex // 256 % 256 * 256 + hex // 65536
end

local ROUND = 512 -- half squares around
local HALF = 360 / ROUND
local UP, DEEP = 72, 36 -- half squares of the scenery over and under the horizon

-- The same number for the same place, 0 to 1.
local function luck(a: number, b: number): number
	local v = sin(a * 12.9898 + b * 78.233) * 43758.5453
	return v - floor(v)
end

-- ─── A small picture ────────────────────────────────────────────────────────────────

-- x to the right, y up, both from 0. A letter is a colour, 0 is a hole.
type Sheet = { w: number, h: number, b: buffer }

local function sheet(w: number, h: number): Sheet
	return { w = w, h = h, b = buffer.create(w * h) }
end

local function dot(s: Sheet, x: number, y: number, letter: string)
	if x >= 0 and y >= 0 and x < s.w and y < s.h then
		writeu8(s.b, y * s.w + x, if letter == "." then 0 else byte(letter))
	end
end

local function rect(s: Sheet, x0: number, y0: number, x1: number, y1: number, letter: string)
	for y = y0, y1 do
		for x = x0, x1 do
			dot(s, x, y, letter)
		end
	end
end

local function oval(s: Sheet, cx: number, cy: number, rx: number, ry: number, letter: string)
	for y = floor(cy - ry), ceil(cy + ry) do
		for x = floor(cx - rx), ceil(cx + rx) do
			if ((x + 0.5 - cx) / rx) ^ 2 + ((y + 0.5 - cy) / ry) ^ 2 <= 1 then
				dot(s, x, y, letter)
			end
		end
	end
end

-- Every square that has a colour may get another one.
local function tint(s: Sheet, fn: (number, number, string) -> string?)
	for y = 0, s.h - 1 do
		for x = 0, s.w - 1 do
			local old = readu8(s.b, y * s.w + x)
			if old ~= 0 then
				local new = fn(x, y, string.char(old))
				if new then
					dot(s, x, y, new)
				end
			end
		end
	end
end

-- A picture in letters, its lower left corner on (x, y).
local function rows(s: Sheet, x: number, y: number, list: { string }, flip: boolean?)
	for i, row in list do
		for j = 1, #row do
			local letter = string.sub(row, j, j)
			if letter ~= "." then
				dot(s, x + (if flip then #row - j else j - 1), y + #list - i, letter)
			end
		end
	end
end

local function drawn(list: { string }, flip: boolean?): Sheet
	local w = 0
	for _, row in list do
		w = max(w, #row)
	end
	local s = sheet(w, #list)
	rows(s, 0, 0, list, flip)
	return s
end

-- A dark line, one square wide, around everything.
local function rim(s: Sheet, letter: string)
	local w, h = s.w, s.h
	local old = buffer.create(w * h)
	copy(old, 0, s.b, 0, w * h)
	for y = 0, h - 1 do
		for x = 0, w - 1 do
			local at = y * w + x
			if
				readu8(old, at) == 0
				and (
					(x > 0 and readu8(old, at - 1) ~= 0)
					or (x < w - 1 and readu8(old, at + 1) ~= 0)
					or (y > 0 and readu8(old, at - w) ~= 0)
					or (y < h - 1 and readu8(old, at + w) ~= 0)
				)
			then
				dot(s, x, y, letter)
			end
		end
	end
end

-- ─── Three ways to show it ──────────────────────────────────────────────────────────

local GRID = buffer.create(0)

-- While we rest, another sky may be painted (a draft, a card): what is ours is put back afterwards.
local function rest(c: any)
	local mine = GRID
	c.Pause()
	GRID = mine
end

-- Into the scenery: x and y in half squares from azimuth 0 and the horizon; size 2 = whole squares, 1 = half ones.
local function put(s: Sheet, x: number, y: number, size: number)
	local w = s.w
	for j = 0, s.h * size - 1 do
		local row = y + j + DEEP
		if row >= 0 and row < UP + DEEP then
			for i = 0, w * size - 1 do
				local letter = readu8(s.b, j // size * w + i // size)
				if letter ~= 0 then
					writeu8(GRID, row * ROUND + (x + i) % ROUND, letter)
				end
			end
		end
	end
end

-- One whole square of the scenery.
local function cell(x: number, y: number, letter: string)
	local row, value = y * 2 + DEEP, byte(letter)
	if row < 0 or row >= UP + DEEP then
		return
	end
	local at = row * ROUND + x * 2 % ROUND
	writeu8(GRID, at, value)
	writeu8(GRID, at + 1, value)
	writeu8(GRID, at + ROUND, value)
	writeu8(GRID, at + ROUND + 1, value)
end

local function area(x0: number, y0: number, x1: number, y1: number, letter: string)
	for y = y0, y1 do
		for x = x0, x1 do
			cell(x, y, letter)
		end
	end
end

-- The way of every column of a canvas, by its width.
local ROUNDS: { [number]: { { number } } } = {}

local function round(wide: number): ({ number }, { number })
	local have = ROUNDS[wide]
	if not have then
		have = { table.create(wide, 0), table.create(wide, 0) }
		for x = 1, wide do
			local a = (x - 0.5) / wide * 2 * pi
			have[1][x], have[2][x] = sin(a), cos(a)
		end
		ROUNDS[wide] = have
	end
	return have[1], have[2]
end

-- Facing the player, its middle at (az, el); size in degrees a square.
local function hang(c: any, s: Sheet, az: number, el: number, size: number?)
	local wide, tall, unit, px = c.Wide, c.Tall, c.Unit, c:Pixels()
	local sine, cosine = round(wide)
	local step = tan(rad(size or HALF * 2))
	local w, h, b = s.w, s.h, s.b
	local reach = math.deg(math.atan(sqrt(w * w + h * h) / 2 * step))
	local a, e = rad(az), rad(el)
	local sa, ca, se, ce = sin(a), cos(a), sin(e), cos(e)
	for y = max(0, floor((90 - el - reach) * unit)), min(tall - 1, ceil((90 - el + reach) * unit)) do
		local lat = rad(90 - (y + 0.5) / unit)
		local dy, flat = sin(lat), cos(lat)
		-- How far to the side anything of it can be in this row.
		local half = if flat > 0.03 then min(180, reach / flat * 1.15 + 1) else 180
		for x = floor((az - half) * unit), min(floor((az - half) * unit) + wide - 1, ceil((az + half) * unit)) do
			local i = x % wide
			local dx, dz = sine[i + 1] * flat, -cosine[i + 1] * flat
			local ahead = dx * sa * ce + dy * se - dz * ca * ce
			if ahead > 0.1 then
				local u = floor((dx * ca + dz * sa) / ahead / step + w / 2)
				if u >= 0 and u < w then
					local v = floor((-dx * sa * se + dy * ce + dz * ca * se) / ahead / step + h / 2)
					if v >= 0 and v < h then
						local letter = readu8(b, v * w + u)
						if letter ~= 0 then
							writeu32(px, (y * wide + i) * 4, COLOUR[letter + 1])
						end
					end
				end
			end
		end
	end
	c.Pause()
end

-- The scenery itself.
local function show(c: any)
	local wide, tall, unit, px = c.Wide, c.Tall, c.Unit, c:Pixels()
	local line = buffer.create(wide * 4)
	local last, runs = -1, {}
	for y = floor((90 - UP * HALF) * unit), min(tall - 1, ceil((90 + DEEP * HALF) * unit)) do
		local row = floor((90 - (y + 0.5) / unit) / HALF) + DEEP
		if row >= 0 and row < UP + DEEP then
			if row ~= last then
				last = row
				table.clear(runs)
				local from = -1
				for x = 0, wide - 1 do
					local letter = readu8(GRID, row * ROUND + x * ROUND // wide)
					if letter ~= 0 then
						writeu32(line, x * 4, COLOUR[letter + 1])
						if from < 0 then
							from = x
						end
					elseif from >= 0 then
						table.insert(runs, from)
						table.insert(runs, x - from)
						from = -1
					end
				end
				if from >= 0 then
					table.insert(runs, from)
					table.insert(runs, wide - from)
				end
			end
			for i = 1, #runs, 2 do
				copy(px, (y * wide + runs[i]) * 4, line, runs[i] * 4, runs[i + 1] * 4)
			end
		end
	end
	c.Pause()
end

-- ─── Air and water ──────────────────────────────────────────────────────────────────

local BANDS = { { 50, "1" }, { 36, "2" }, { 23, "3" }, { 11, "4" }, { -12, "5" }, { -90, "a" } }

-- Flat bands; where two meet, four rows in which one is sown into the other.
local function air(c: any)
	local wide, tall, unit, px = c.Wide, c.Tall, c.Unit, c:Pixels()
	local square = HALF * 2
	for y = 0, tall - 1 do
		local el = 90 - (y + 0.5) / unit
		local index = 1
		while el < BANDS[index][1] :: number do
			index += 1
		end
		local letter = BANDS[index][2] :: string
		local start = y * wide * 4
		writeu32(px, start, COLOUR[byte(letter) + 1])
		local have = 4
		while have < wide * 4 do
			local more = min(have, wide * 4 - have)
			copy(px, start + have, px, start, more)
			have += more
		end
		for i = 1, 4 do
			local border = BANDS[i][1] :: number
			local row = floor((el - border) / square)
			if row >= -2 and row <= 1 then
				local other = COLOUR[byte(BANDS[if row >= 0 then i + 1 else i][2] :: string) + 1]
				-- Fewer squares in a ring the higher it is.
				local count = floor(ROUND / 8 * cos(rad(border)) + 0.5) * 4
				for x = 0, wide - 1 do
					local k = x * count // wide
					local on
					if row == 1 or row == -2 then
						on = k % 4 == 0
					else
						on = k % 2 == 1
					end
					if on then
						writeu32(px, start + x * 4, other)
					end
				end
			end
		end
	end
	c.Pause()
end

local WAVES = {
	{ "ww....", "..www.", ".....w" },
	{ "...ww.", ".ww..w" },
	{ "AAAA..", "..AAAA" },
	{ "..AAAAA", "AAAA..." },
	{ "ww" },
}

-- Between the coast and the map: streaks in the second tone and white steps.
local function sea(c: any)
	for i = 0, 63 do
		local el = -20 - 26 * luck(i, 1)
		hang(c, drawn(WAVES[1 + i % #WAVES], luck(i, 2) > 0.5), i * 137.5 + 9 * luck(i, 3), el)
	end
end

-- ─── Far away ───────────────────────────────────────────────────────────────────────

-- { middle, height, how steep }
local PEAKS = {
	{ 6, 13, 0.8 },
	{ 19, 10, 1 },
	{ 31, 14, 0.9 },
	{ 45, 11, 0.8 },
	{ 57, 15, 1 },
	{ 70, 11, 0.8 },
	{ 83, 13, 0.9 },
	{ 96, 10, 0.8 },
	{ 109, 14, 1 },
	{ 122, 12, 0.8 },
	{ 135, 15, 0.9 },
	{ 149, 10, 0.8 },
	{ 163, 13, 1 },
	{ 180, 12, 0.8 },
	{ 199, 13, 0.9 },
	{ 214, 9, 0.7 },
	{ 228, 14, 0.9 },
	{ 241, 11, 0.8 },
	{ 251, 15, 1 },
}

local function mountains()
	for x = 0, 255 do
		local top, mine, side = -9, 0, 0
		for i, p in PEAKS do
			local d = (x - p[1] + 128) % 256 - 128
			local h = floor(p[2] + 3 - abs(d) * p[3])
			if h > top then
				top, mine, side = h, i, d
			end
		end
		local peak = PEAKS[mine]
		local snow = peak[2] - 2 - (if x % 3 == 0 then 1 elseif x % 3 == 1 then 0 else -1)
		for y = -2, top do
			local lit = side < 0 or (side == 0 and y % 2 == 0)
			local letter
			if y >= snow then
				letter = if lit then "w" else "5"
			elseif y < 3 and (x + y) % 2 == 0 then
				letter = "4" -- mist
			elseif lit then
				letter = if side > -2 - (top - y) % 3 and y < snow - 1 then "7" else "6"
			else
				letter = "7"
			end
			cell(x, y, letter)
		end
	end
end

local YAWN = {
	"FF........FF",
	"..FF....FF..",
	"............",
	"....FFFF....",
	"pp.FRRRRF.pp",
	"pp.FRRRRF.pp",
	"...FRppRF...",
	"....FFFF....",
}
local SOON = {
	"F..F....F..F",
	".FF......FF.",
	"............",
	"pp...FF...pp",
	"pp..FRRF..pp",
	".....FF.....",
}
local SLEEPS = {
	"F..F....F..F",
	".FF......FF.",
	"pp...FF...pp",
	"pp........pp",
}

-- { middle, half its width, height, light, shade, face?, height of the face }
local HILLS: { { any } } = {
	{ 21, 9, 8, "8", "9" },
	{ 38, 11, 9, "8", "9" },
	{ 52, 11, 14, "8", "9", YAWN, 17 },
	{ 65, 9, 7, "s", "S" },
	{ 79, 9, 8, "s", "S" },
	{ 91, 9, 8, "8", "9" },
	{ 110, 10, 13, "8", "9", SOON, 17 },
	{ 100, 8, 9, "8", "9" },
	{ 121, 9, 8, "5", "4" },
	{ 134, 10, 9, "5", "4" },
	{ 152, 12, 8, "8", "9", SLEEPS, 6 },
	{ 166, 8, 7, "8", "9" },
	{ 200, 10, 8, "q", "Q" },
	{ 224, 9, 7, "q", "Q" },
	{ 231, 11, 15, "8", "9", YAWN, 19 },
	{ 246, 10, 9, "8", "9" },
}

local function hills()
	for _, h in HILLS do
		local middle, half, high = h[1], h[2], h[3]
		for d = -half, half do
			local top = floor(high * sqrt(max(0, 1 - (d / (half + 0.5)) ^ 2)) + 0.5)
			for y = -3, top do
				-- Light from the left; a strip of shade on the right that ends in teeth.
				local shade = d > half * 0.45 + (y % 2) + (top - y) * 0.12
				local tuft = (d * 3 + y * 5) % 17 == 0 and top - y > 1
				cell(middle + d, y, if shade or tuft then h[5] else h[4])
			end
		end
		if h[6] then
			put(drawn(h[6]), middle * 2 - 8, h[7], 1)
		end
	end
end

-- A round tree, r squares from the middle to the edge.
local function tree(r: number, light: string, body: string, shade: string): Sheet
	local wide = ceil(r * 2)
	local s = sheet(wide + 2, wide + 4)
	local middle = (wide + 2) / 2
	rect(s, floor(middle - 0.5), 1, floor(middle - 0.5) + (if wide % 2 == 0 and r > 2 then 1 else 0), 3, "B")
	oval(s, middle, 3 + r, r, r, shade)
	oval(s, middle - 0.5, 3.5 + r, r - 0.4, r - 0.4, body)
	oval(s, middle - r * 0.35, 3 + r * 1.35, r * 0.42, r * 0.42, light)
	return s
end

-- Where there is wood: from, to.
local WOODS = { { 14, 46 }, { 84, 106 }, { 238, 244 } }

local function woods()
	-- What closes the picture behind the platforms, down to the water.
	for x = 0, 255 do
		for y = -11, -1 do
			cell(x, y, if y < -5 and (x + y) % 2 == 0 or y < -7 then "F" else "f")
		end
	end
	for index, w in WOODS do
		local x = w[1]
		while x < w[2] do
			local r = 2 + floor(luck(x, index) * 3) / 2
			local t = tree(r, "9", "f", "F")
			put(t, x * 2, -4 + floor(luck(x, 7) * 2) * 2, 2)
			x += floor(r * 2) - 1
		end
	end
end

-- ─── Near ground ────────────────────────────────────────────────────────────────────

-- { from, to, height, what }: the way of the player, from left to right. Where nothing stands it is a gorge.
local GROUND: { { any } } = {
	{ -18, 17, -2, "grass" },
	{ 18, 23, -4, "grass" },
	{ 24, 31, -3, "grass" },
	{ 39, 47, -2, "grass" },
	{ 48, 55, -4, "grass" },
	{ 56, 78, -2, "sand" },
	{ 86, 105, -3, "grass" },
	{ 106, 136, -2, "ice" },
	{ 137, 141, -4, "grass" },
	{ 162, 168, -4, "grass" },
	{ 169, 197, -2, "city" },
	{ 198, 227, -2, "lava" },
	{ 228, 237, -4, "grass" },
}
local KINDS = {
	grass = { "l", "g", "G", "b", "B", "S" },
	sand = { "u", "s", "s", "S", "b", "s" },
	ice = { "w", "w", "5", "4", "3", "5" },
	city = { "m", "M", "M", "Z", "z", "M" },
	lava = { "o", "Q", "q", "q", "Q", "M" },
}

local function shoreOf(x: number): number
	return -10 - floor(luck(x // 5, 3) * 2)
end

local function ground()
	local tops, kinds = {}, {}
	for _, g in GROUND do
		for x = g[1], g[2] do
			tops[x % 256], kinds[x % 256] = g[3], KINDS[g[4]]
		end
	end
	for x = 0, 255 do
		local top, kind = tops[x], kinds[x]
		local low = shoreOf(x)
		if top then
			for y = low, top do
				local d = top - y
				local letter
				if d == 0 then
					letter = kind[1]
				elseif d == 1 then
					letter = kind[2]
				elseif d == 2 then
					letter = if x % 4 < 2 then kind[2] else kind[3]
				elseif d == 3 and x % 4 < 2 then
					letter = kind[3]
				else
					-- Stones in it, and dark towards the water.
					local n = (x * 5 + y * 11) % 37
					letter = if n < 4 or y == low
						then kind[5]
						elseif n == 20 or n == 25 then kind[6]
						else kind[4]
				end
				-- The edge of a step.
				local left, right = tops[(x - 1) % 256] or -12, tops[(x + 1) % 256] or -12
				if d > 1 and (y > left or y > right) then
					letter = kind[5]
				end
				cell(x, y, letter)
			end
		end
		-- Surf: white, then the light tone, sown into the deep one.
		local rough = floor(luck(x // 3, 5) * 2)
		for y = low - 1, -17, -1 do
			local d = low - 1 - y
			if d == rough then
				cell(x, y, "w")
			elseif y > -14 or (y > -16 and (x + y) % 2 == 0) or (y == -16 and x % 4 == 0) then
				cell(x, y, "A")
			else
				cell(x, y, "a")
			end
		end
	end
end

local GROWS = {
	grass = {
		{ "l.l", ".l." },
		{ "..l", "l.g", "lgg" },
		{ ".p.", "pyp", ".p.", ".G." },
		{ ".w.", "wyw", ".w.", ".G." },
		{ "r.", "G." },
		{ ".mm.", "mnmM" },
	},
	sand = { { "S.S", ".S." }, { ".bb", "bSb" } },
	ice = { { ".5.", "5w5", ".5." }, { "ww", "55" } },
	lava = { { "o" }, { ".o", "oy" }, { ".Q.", "QqQ" } },
}

-- Half squares of life on the first row of every land.
local function growth()
	for i, g in GROUND do
		local list = (GROWS :: any)[g[4]]
		if list then
			local x = g[1] * 2 + 1
			while x < g[2] * 2 - 3 do
				put(drawn(list[1 + floor(luck(x, i) * #list)]), x, g[3] * 2 + 2, 1)
				x += 4 + floor(luck(x, i + 20) * 8)
			end
		end
	end
end

-- A small piece of land in the air: grass on top, its underside a staircase.
local function floating(x: number, y: number, wide: number, high: number)
	for i = 0, wide - 1 do
		local deep = high - max(0, 2 - min(i, wide - 1 - i))
		for d = 0, deep do
			local letter = if d == 0
				then "l"
				elseif d == 1 then (if i % 4 < 2 then "g" else "G")
				elseif d == deep then "B"
				elseif (i * 5 + d * 7) % 11 == 0 then "S"
				else "b"
			cell(x + i, y - d, letter)
		end
	end
end

local function ladder(x: number, low: number, high: number)
	for y = low, high do
		cell(x, y, "S")
		cell(x + 2, y, "b")
		if y % 2 == 0 then
			cell(x + 1, y, "S")
		end
	end
end

local function bridge(x0: number, x1: number, y: number)
	for x = x0, x1 do
		local u = (x - x0) / (x1 - x0) * 2 - 1
		local at = y - floor((1 - u * u) * 2 + 0.5)
		cell(x, at, if x % 2 == 0 then "S" else "b")
		cell(x, at - 1, "B")
		if x % 2 == 0 then
			cell(x, at + 1, "u")
		end
		cell(x, at + 2, "u")
	end
end

-- Stripes that run.
local function falls(x0: number, x1: number, top: number)
	for x = x0, x1 do
		for y = -11, top do
			local n = (y * 2 + x * 5) % 9
			cell(x, y, if x == x0 or x == x1 then "3" elseif n < 3 then "w" elseif n < 5 then "5" else "A")
		end
		cell(x, top, "w")
		cell(x, -11, "w")
	end
	for x = x0 - 1, x1 + 1 do
		cell(x, -12, "w")
		cell(x, -13, if x % 2 == 0 then "w" else "5")
	end
end

-- ─── The castle ─────────────────────────────────────────────────────────────────────

local SLIPPER = {
	"..........kkk.kkk...",
	".........kwpkkwpk...",
	"..vwv....kwpkkwpk...",
	"..wvw....kwpkkwpk...",
	"..vwv...kkwwwwwwkk..",
	"..wvw.kkppwwwwwwwwk.",
	".kvwvkppppwkwwwkwwk.",
	"kppppppppwwkwwwkwwwk",
	"kppppppppwpwwkwwpwwk",
	"kRRpppppppwwwwwwwwwk",
	"kuuuuuuuuuuuuuuuuuuk",
	".kkkkkkkkkkkkkkkkkk.",
}

-- A tower with battlements and a pointed roof of steps, a window and a flag.
local function tower(s: Sheet, x: number, wide: number, high: number, flag: string)
	rect(s, x, 1, x + wide - 1, high, "n")
	rect(s, x + wide - 2, 1, x + wide - 1, high, "m")
	rect(s, x - 1, high - 1, x + wide, high, "m")
	rect(s, x - 1, high, x + wide - 2, high, "n")
	local y, a, b = high + 1, x - 1, x + wide
	while a <= b do
		rect(s, a, y, b, y + 1, "V")
		dot(s, a, y, "v")
		dot(s, a, y + 1, "v")
		dot(s, b, y, "D")
		dot(s, b, y + 1, "D")
		y += 2
		a += 1
		b -= 1
	end
	local middle = x + wide // 2
	rect(s, middle, y, middle, y + 3, "u")
	rect(s, middle + 1, y + 2, middle + 3, y + 3, flag)
	dot(s, middle + 4, y + 3, flag)
	dot(s, middle + 1, y + 1, flag)
end

local function castle()
	local s = sheet(39, 34)
	tower(s, 9, 5, 14, "p")
	tower(s, 24, 5, 13, "y")
	tower(s, 16, 7, 16, "r")
	-- The house in front of them.
	rect(s, 5, 1, 33, 11, "n")
	rect(s, 5, 10, 33, 10, "m")
	for x = 5, 33 do
		if x // 2 % 2 == 0 then
			dot(s, x, 12, "n")
		end
	end
	tower(s, 2, 5, 9, "y")
	tower(s, 32, 5, 10, "p")
	-- Bricks.
	tint(s, function(x, y, old)
		local n = (x * 7 + y * 13) % 29
		return if old == "n" and n < 2 then "m" elseif old == "m" and n < 3 then "M" else nil
	end)
	-- The door: far too large for anybody but him.
	for x = 12, 26 do
		for y = 1, 11 do
			local d = sqrt(((x - 19) / 6.6) ^ 2 + (max(0, y - 5) / 6.4) ^ 2)
			if d <= 1 then
				local inside = sqrt(((x - 19) / 5.4) ^ 2 + (max(0, y - 5) / 5.2) ^ 2) <= 1
				dot(s, x, y, if inside then "D" else "Y")
			end
		end
	end
	rect(s, 14, 1, 24, 1, "V")
	-- Windows with light in them.
	for _, w in { { 4, 5 }, { 34, 6 }, { 11, 12 }, { 26, 11 }, { 19, 14 }, { 8, 6 }, { 29, 6 } } do
		rect(s, w[1], w[2], w[1], w[2] + 1, "y")
	end
	rim(s, "k")
	put(s, -39, -4, 2)

	-- What makes it a home: a doormat, flowers under the windows, his washing on a line.
	put(drawn({ ".pppppppppppppppp.", "pRRRRRRRRRRRRRRRRp" }), -8, -4, 1)
	put(drawn(SLIPPER), -8, -2, 1)
	for _, x in { -24, 18 } do
		put(drawn({ "r.y.p", "rgygp", "BbbbB" }), x, 5, 1)
	end
	put(
		drawn({
			"u......................u",
			"uuu..................uuu",
			"..uuuuu..........uuuuu..",
			"...rrr.uuuuuuuuuu.wwww..",
			"...rrr..pp..cc..c.wuuw..",
			"..rrrrr.pp..cc.cc.wwww..",
			"..rrrrr.ppp.ccc.........",
			".rrrrrr.................",
		}),
		-28,
		26,
		1
	)
end

-- ─── Those who live here ────────────────────────────────────────────────────────────

-- He has waited for you for a while: eyes shut, one hand before his mouth.
local HERO = {
	"....kkkkkk.....",
	"...kccccwck....",
	"..kcccccccck...",
	"..kccuuuuuck...",
	".kccukuuukuk...",
	".kccuukukuuk...",
	".kccupkRkpuk...",
	"..kccukRkukk...",
	"..kkrrrkkuuk...",
	".krrrrrrrcck...",
	"krkkbbbbbkk....",
	"kk.kbbbbbk.....",
	"...kYYyYYk.....",
	"...kbbkbbk.....",
	"...kkkkkkk.....",
}
local SLIME = {
	"...kkkkkkkk...",
	"..kcwwccccck..",
	".kcwwccccccck.",
	".kcwcccccccck.",
	"kcccckccckccck",
	"kcccckccckccFk",
	"kccpccckccpcFk",
	"kcccccccccccFk",
	"kccccccccccFFk",
	".kFFFFFFFFFFk.",
	"..kkkkkkkkkk..",
}
local LOOKS = { -- over the edge
	"....kkkkkkk...",
	"...kcwwccccck.",
	"..kcwwcccccccck",
	"..kcwcccccccccck",
	".kccccccwwcwwcck",
	".kccccccwkcwkcFk",
	".kcccccccccccFk",
	".kccccccckkkcFk",
	".kFcccccccccFFk",
	".kFFFFFFFFFFFk.",
	"..kkkkkkkkkkk..",
}
local BAT = {
	"kk..........kk",
	"kvkk.k..k.kkvk",
	"kvvvkvkkvkvvvk",
	".kvvvvvvvvvvk.",
	"..kvywvvywvk..",
	"..kvykvvykvk..",
	"...kvvvvvvk...",
	"....kvwwvk....",
	".....kkkk.....",
}
local BATDOWN = {
	".....k..k.....",
	"....kvkkvk....",
	"..kkvvvvvvkk..",
	".kvvywvvywvvk.",
	"kvvvykvvykvvvk",
	"kvvkvvvvvvkvvk",
	"kvk.kvwwvk.kvk",
	"kk...kkkk...kk",
}

local COIN = {
	"..YYY..",
	".YuuyY.",
	"YuyyyyY",
	"YuysyyY",
	"YuysyyY",
	"YuysyyY",
	"YuyyyyY",
	".YyyyY.",
	"..YYY..",
}

local function platforms()
	falls(33, 36, -3)
	floating(23, 7, 9, 3)
	floating(39, 7, 8, 3)
	bridge(32, 38, 7)
	ladder(43, -1, 7)
	ladder(25, -2, 6)
	put(drawn(HERO), 54, 16, 1)
	for i = 0, 2 do
		put(drawn(COIN), 64 + i * 8, if i == 1 then 25 else 22, 1)
	end
	put(tree(1.5, "l", "g", "G"), 86, 14, 2)
	-- A flower, and a fence for nobody.
	put(drawn({ ".w.w.", "wwyww", ".wyw.", "..g..", "g.g..", ".gg.." }), 100, -6, 1)
	put(drawn({ "u..u..u..u", "uuuuuuuuuu", "u..u..u..u", "uuuuuuuuuu", "u..u..u..u" }), 37, -6, 1)

	-- The slime's place.
	falls(80, 84, -3)
	floating(80, 5, 28, 3)
	put(drawn(SLIME), 162, 12, 1)
	put(drawn(SLIME, true), 180, 12, 1)
	put(drawn(LOOKS), 201, 12, 1)
	put(tree(1.5, "l", "g", "G"), 196, -6, 2)
	-- Neighbours of the final boss. They like him.
	local s = sheet(11, 12)
	rect(s, 2, 1, 8, 4, "u")
	rect(s, 8, 1, 8, 4, "s")
	for i = 0, 4 do
		rect(s, 1 + i, 5 + i, 9 - i, 5 + i, "r")
		dot(s, 9 - i, 5 + i, "R")
	end
	rect(s, 7, 8, 8, 10, "m")
	rect(s, 3, 1, 4, 3, "b")
	rect(s, 6, 2, 7, 3, "3")
	rim(s, "k")
	put(s, 455, -8, 2)
	put(drawn({ "..w.", ".ww.", "ww..", ".w..", "..w." }), 470, 12, 1)
end

-- ─── Lands ──────────────────────────────────────────────────────────────────────────

local function cactus(high: number, flower: boolean): Sheet
	local s = sheet(13, high + 9)
	-- The pot.
	rect(s, 3, 1, 9, 4, "o")
	rect(s, 8, 1, 9, 4, "b")
	rect(s, 2, 4, 10, 5, "o")
	rect(s, 9, 4, 10, 5, "b")
	-- The plant.
	rect(s, 5, 6, 7, 6 + high, "g")
	rect(s, 5, 6, 5, 6 + high, "l")
	rect(s, 7, 6, 7, 6 + high, "G")
	rect(s, 1, 9, 4, 10, "g")
	rect(s, 1, 9, 2, 12, "g")
	rect(s, 1, 10, 1, 12, "l")
	rect(s, 8, 8, 11, 9, "g")
	rect(s, 10, 8, 11, 12, "g")
	rect(s, 11, 8, 11, 12, "G")
	if flower then
		rows(s, 5, 6 + high, { ".p.", "pyp" })
	end
	rim(s, "k")
	return s
end

local CALM = { "kk....kk", "kk....kk", "........", "p.k..k.p", "...kk..." }

local function desert()
	-- A pyramid of steps, far away.
	for y = -1, 12 do
		for x = -14 + y, 14 - y do
			cell(71 + x, y, if x > 1 then "S" elseif y % 2 == 0 and x % 4 == 0 then "S" else "u")
		end
	end
	put(cactus(9, true), 56 * 2, -4, 2)
	put(drawn(CALM), 56 * 2 + 9, 13, 1)
	-- Her sister is round and has just had her flower done.
	local s = sheet(11, 16)
	rect(s, 3, 1, 7, 3, "c")
	rect(s, 7, 1, 7, 3, "F")
	rect(s, 2, 3, 8, 4, "c")
	rect(s, 8, 3, 8, 4, "F")
	dot(s, 4, 2, "w")
	dot(s, 6, 2, "w")
	oval(s, 5.5, 8, 4.4, 3.8, "g")
	tint(s, function(x, y, old)
		if old ~= "g" then
			return nil
		end
		return if x < 3
			then "l"
			elseif x > 7 then "G"
			elseif x % 2 == 1 and (y == 6 or y == 11) then "G"
			else nil
	end)
	rows(s, 4, 12, { "p.p", "pyp" })
	rim(s, "k")
	put(s, 69 * 2, -4, 2)
	put(drawn(CALM), 69 * 2 + 7, 10, 1)
end

local function fir(high: number): Sheet
	local s = sheet(11, high * 3 + 6)
	rect(s, 5, 1, 5, 3, "B")
	for i = 0, high - 1 do
		local half = 4 - i * 3 // high
		for k = 0, 2 do
			local w = max(0, half - k)
			rect(s, 5 - w, 4 + i * 3 + k, 5 + w, 4 + i * 3 + k, if k == 0 then "F" else "f")
			if k == 0 then
				rect(s, 5 - w, 4 + i * 3, 5 - w + 1, 4 + i * 3, "w")
				dot(s, 5 + w - 1, 4 + i * 3, "w")
			end
		end
	end
	dot(s, 5, 4 + high * 3, "w")
	return s
end

local function ice()
	put(fir(2), 208, -4, 2)
	put(fir(3), 266, -4, 2)
	-- A house of snow, somebody is at home.
	local s = sheet(15, 9)
	oval(s, 7.5, 1, 6.4, 6.6, "w")
	rect(s, 0, 0, 14, 0, ".")
	tint(s, function(x, y)
		return if x > 10 then "4" elseif y % 3 == 0 or (x + y // 3 * 2) % 5 == 0 then "5" else nil
	end)
	rect(s, 5, 1, 8, 4, "3")
	rect(s, 6, 1, 7, 3, "y")
	rim(s, "M")
	put(s, 214, -4, 2)
	-- The snowman: he has had better mornings. His hat slides, a puddle grows.
	local m = sheet(19, 17)
	rect(m, 1, 1, 17, 1, "A")
	rect(m, 3, 2, 14, 2, "A")
	rect(m, 4, 2, 7, 2, "5")
	oval(m, 8.5, 5, 5, 3.8, "w")
	oval(m, 9.5, 10, 3.6, 3, "w")
	tint(m, function(x, y, old)
		return if old == "w" and x > 10 + (if y > 7 then 1 else 1) then "4" else nil
	end)
	-- Drips, buttons, scarf.
	dot(m, 5, 3, "4")
	dot(m, 7, 3, "4")
	dot(m, 8, 5, "k")
	dot(m, 8, 3, "k")
	rect(m, 7, 7, 12, 7, "r")
	rect(m, 12, 4, 12, 7, "r")
	-- Arms of twigs, one hangs down.
	rect(m, 2, 6, 3, 6, "B")
	dot(m, 1, 7, "B")
	rect(m, 14, 5, 14, 5, "B")
	dot(m, 15, 4, "B")
	dot(m, 15, 3, "B")
	-- The hat.
	rect(m, 8, 13, 14, 13, "Z")
	rect(m, 10, 14, 13, 15, "Z")
	rect(m, 10, 14, 13, 14, "r")
	rim(m, "k")
	put(m, 240, -4, 2)
	put(
		drawn({
			"k.k......k.k",
			".k........k.",
			"k.k......k.k",
			"....ooooo...",
			"......ooo...",
			"...kkk..o...",
			"..k...k.....",
			"........o...",
		}),
		252,
		13,
		1
	)
	for x = 107, 135, 4 do
		cell(x, -6, "w")
		cell(x, -7, "5")
	end
end

local SNAIL = {
	"..kkkkk....w.w",
	".kpprppk...k.k",
	"kpprrrppk.kuuk",
	"kprrprrpkkkuuk",
	"kpprrppruuuuuk",
	".kpppppuuuuuk.",
	"kuuuuuuuuuuk..",
	"kkkkkkkkkkk...",
}

local function rainbow()
	falls(147, 151, -4)
	local bands = { "r", "o", "y", "g", "A", "v" }
	for x = 136, 168 do
		for y = -6, 15 do
			local d = sqrt((x + 0.5 - 152.5) ^ 2 + ((y + 6.5) * 0.82) ^ 2)
			local i = floor(16.6 - d) + 1
			if i >= 1 and i <= 6 and d <= 16.6 then
				cell(x, y, bands[i])
			end
		end
	end
	put(drawn(SNAIL), 296, 22, 1)
	-- It begins and ends in a cloud.
	for _, x in { 133, 160 } do
		local s = sheet(14, 8)
		oval(s, 4, 3, 3, 2.4, "w")
		oval(s, 8, 4, 3.4, 3.2, "w")
		oval(s, 11, 2.8, 2.4, 2, "w")
		rect(s, 2, 1, 12, 2, "4")
		put(s, x * 2 - 4, -12, 2)
	end
end

local function city()
	-- A square of night, cut out of the morning.
	-- Its upper edge is straight for the eye: further from its middle it has to come down.
	for x = 169, 197 do
		local top = math.deg(math.atan(tan(rad(31)) * cos(rad((x - 183) * HALF * 2)))) / (HALF * 2)
		area(x, -1, x, floor(top + 0.5), "z")
	end
	for i = 0, 26 do
		cell(170 + floor(luck(i, 1) * 27), 7 + floor(luck(i, 2) * 13), if i % 4 == 0 then "w" else "Z")
	end
	put(drawn({ "..uuu.", ".uu...", "uu....", "uu....", "uu...u", ".uuuuu", "..uuu." }), 187 * 2, 28, 2)
	-- Far houses, then near ones: { from, wide, high }
	for _, h in
		{ { 170, 4, 9 }, { 175, 5, 12 }, { 181, 3, 8 }, { 185, 5, 11 }, { 191, 4, 13 }, { 195, 3, 8 } }
	do
		area(h[1], -1, h[1] + h[2] - 1, h[3], "Z")
		for y = 1, h[3] - 1, 2 do
			for x = h[1] + 1, h[1] + h[2] - 2, 2 do
				if luck(x, y) > 0.45 then
					cell(x, y, "7")
				end
			end
		end
	end
	for i, h in { { 169, 5, 5 }, { 174, 4, 8 }, { 179, 6, 6 }, { 186, 4, 9 }, { 190, 5, 5 }, { 195, 3, 6 } } do
		area(h[1], -1, h[1] + h[2] - 1, h[3], "k")
		for y = 0, h[3] - 1, 2 do
			for x = h[1] + 1, h[1] + h[2] - 1, 2 do
				if luck(x * 3, y + i) > 0.3 then
					cell(
						x,
						y,
						if luck(x, y * 7) > 0.75 then "p" elseif luck(x, y * 5) > 0.5 then "u" else "y"
					)
				end
			end
		end
	end
	cell(176, 9, "k")
	cell(176, 10, "k")
	cell(176, 11, "r")
	-- A sign over the roofs; a cat on a roof.
	put(drawn({ ".pp.pp.", "pr.p..p", "p.....p", ".p...p.", "..p.p..", "...p..." }), 360, 15, 1)
	put(drawn({ "k...k...", "kkkkk..k", "kykyk...k", "kkkkk..k.", ".kkkkkk..", ".kkkkkk.." }), 378, 20, 1)
	-- The cord: whoever pulls it has day again.
	for y = 27, 41 do
		put(drawn({ "u" }), 344, y, 1)
	end
	put(drawn({ ".r.", "rrr", "rpr", "rrr", ".r." }), 343, 22, 1)
end

-- Somebody small with horns, on a stone, in no hurry at all.
local ROASTS = {
	"..k....k............",
	".kuk..kuk...........",
	".kukkkkuk...........",
	".krrrrrrrk........ww",
	"krrrrrrrrrk......wwuw",
	"krkkrrkkrrk.....Bwuuw",
	"krrrrrrrrrk....B..ww.",
	"krpkrrkprrk...B......",
	".krrkkrrrk...B.......",
	"..kccccckrrkB........",
	"..krrrrrkkkB.........",
	"kkkrrrrrk............",
	"krkrrkrrkk...........",
	".kkkkkkkkk...........",
}

local function lava()
	-- The mountain.
	for y = -1, 14 do
		local half = floor(3 + (14 - y) * 0.8)
		for x = -half, half do
			local letter = if x > half * 0.3 + y % 2 then "Q" else "q"
			cell(209 + x, y, letter)
		end
	end
	for x = -2, 2 do
		cell(209 + x, 14, if x % 2 == 0 then "y" else "o")
		for y = 13 - floor(luck(x, 9) * 4), 13 do
			cell(209 + x, y, "o")
		end
	end
	for _, q in { { 207, 16 }, { 210, 17 }, { 212, 15 } } do
		cell(q[1], q[2], "o")
	end
	for y = -2, 12 do
		local x = 209 + floor(sin(y * 0.7) * 1.4)
		cell(x, y, "o")
		cell(x + 1, y, if y % 3 == 0 then "u" else "y")
		cell(x + 2, y, "o")
	end
	-- Puffs over it, as round as squares allow.
	local s = sheet(13, 11)
	oval(s, 5, 3, 3, 2.6, "m")
	oval(s, 8, 6, 3.4, 3, "m")
	oval(s, 7.4, 6.6, 2.4, 2, "n")
	oval(s, 4.6, 3.4, 1.9, 1.6, "n")
	put(s, 206 * 2, 36, 2)
	-- A pool and its falls.
	for x = 212, 222 do
		for y = shoreOf(x), -2 do
			local n = (y * 2 + x * 5) % 9
			cell(x, y, if y == -2 or n < 2 then "y" elseif n < 5 then "o" else "r")
		end
	end
	for _, q in { { 213, -1 }, { 217, 0 }, { 221, -1 } } do
		cell(q[1], q[2], "o")
	end
	-- Whoever sits there.
	area(202, -1, 206, 0, "M")
	area(203, 1, 205, 1, "m")
	put(drawn(ROASTS), 403, 4, 1)
end

-- ─── In the air ─────────────────────────────────────────────────────────────────────

-- { ovals: x, y, rx, ry }
local PUFFS = {
	{ { 5, 4, 4, 3 }, { 10, 6, 5, 5 }, { 16, 5, 4.4, 4 }, { 20, 3.4, 3, 2.4 } },
	{ { 4, 3, 3, 2.4 }, { 8, 4.6, 4, 3.6 }, { 13, 3.4, 3.6, 2.6 } },
	{ { 4, 3, 3, 2 }, { 9, 4, 3.4, 3 }, { 15, 6, 5, 5 }, { 21, 4, 4, 3.4 }, { 25, 2.6, 2.4, 1.8 } },
	{ { 3, 2.4, 2.4, 1.6 }, { 6.4, 3, 2.6, 2.2 } },
}

-- Light above, body, shade below with teeth.
local function cloud(kind: number, light: string, body: string, shade: string): Sheet
	local wide, high = 0, 0
	for _, p in PUFFS[kind] do
		wide, high = max(wide, ceil(p[1] + p[3]) + 1), max(high, ceil(p[2] + p[4]) + 1)
	end
	local s = sheet(wide, high)
	for _, p in PUFFS[kind] do
		oval(s, p[1], p[2], p[3], p[4], light)
	end
	for _, p in PUFFS[kind] do
		oval(s, p[1] + 0.7, p[2] - 1, p[3], p[4], body)
	end
	rect(s, 0, 0, wide - 1, 0, ".")
	-- Its underside is no ruler: bumps, and round at both ends.
	local from, to = wide, 0
	for x = 0, wide - 1 do
		if readu8(s.b, wide + x) ~= 0 then
			from, to = min(from, x), max(to, x)
		end
	end
	tint(s, function(x, y)
		local gap = min(x - from, to - x)
		if y == 1 and (gap < 3 or x % 7 > 4) or y == 2 and gap < 1 then
			return "."
		end
		return if y <= 2 or (y == 3 and x % 4 < 2) then shade else nil
	end)
	return s
end

-- { azimuth, elevation, kind }: three layers, the highest nearly as blue as the air.
local HIGH = {
	{ 22, 70, 1 },
	{ 112, 70, 1 },
	{ 206, 74, 1 },
	{ 250, 68, 3 },
	{ 304, 67, 2 },
	{ 338, 72, 1 },
}
local MIDDLE = {
	{ 12, 44, 2 },
	{ 122, 48, 1 },
	{ 198, 44, 1 },
	{ 262, 46, 1 },
	{ 352, 53, 3 },
	{ 55, 55, 2 },
	{ 232, 50, 4 },
}
local LOW = {
	{ 20, 27, 4 },
	{ 92, 29, 1 },
	{ 186, 27, 1 },
	{ 206, 33, 2 },
	{ 246, 37, 2 },
	{ 342, 33, 4 },
	{ 68, 25, 2 },
}

local HEART = {
	".RR...RR.",
	"RrrR.RrrR",
	"RrwrRrrrR",
	"RrwrrrrrR",
	"RrrrrrrrR",
	".RrrrrrR.",
	"..RrrrR..",
	"...RrR...",
	"....R....",
}

local function sunrise(c: any)
	local s = sheet(27, 27)
	-- Rays in steps, long and short by turns.
	for x = 0, 26 do
		for y = 0, 26 do
			local dx, dy = abs(x - 13), abs(y - 13)
			local long, off = max(dx, dy), min(dx, dy)
			if long >= 9 and long <= 12 and off <= 1 - (long - 9) // 2 then
				dot(s, x, y, "u")
			end
			if dx == dy and long >= 9 and long <= 11 or (dx == dy + 1 or dy == dx + 1) and long == 9 then
				dot(s, x, y, "u")
			end
		end
	end
	rect(s, 6, 6, 20, 20, "y")
	rect(s, 6, 6, 20, 7, "Y")
	rect(s, 19, 6, 20, 20, "Y")
	rect(s, 6, 19, 19, 20, "u")
	rect(s, 6, 8, 7, 20, "u")
	for _, q in { { 6, 6 }, { 20, 6 }, { 6, 20 }, { 20, 20 } } do
		dot(s, q[1], q[2], ".")
	end
	rows(s, 9, 9, {
		"kk.....kk",
		"wk.....wk",
		"kk.....kk",
		".........",
		"oo.....oo",
		"ook...koo",
		"...kkk...",
	})
	hang(c, s, 40, 37, 0.95)
end

local function airship(c: any)
	local s = sheet(56, 44)
	oval(s, 28, 28, 25, 13, "p")
	local cloths = { "r", "u", "c", "p", "y", "w", "g", "S" }
	tint(s, function(x, y)
		local i, j = (x + y // 7 * 3) // 8, y // 7
		local letter = cloths[1 + (i * 3 + j * 5) % #cloths]
		-- Patterns: stripes, dots, plain; and the thread between them.
		if (x + j * 3) % 8 == 0 or y % 7 == 0 then
			return if (x + y) % 2 == 0 then "k" else letter
		end
		local n = (i + j * 2) % 3
		if n == 0 and (x + y) % 4 == 0 then
			return "w"
		elseif n == 1 and x % 3 == 0 and y % 3 == 0 then
			return "k"
		end
		return letter
	end)
	-- The tail.
	rect(s, 1, 24, 6, 34, "r")
	rect(s, 1, 28, 8, 29, "u")
	-- The basket on its ropes.
	for _, x in { 20, 27, 34 } do
		rect(s, x, 8, x, 15, "B")
	end
	rect(s, 17, 3, 38, 9, "b")
	rect(s, 17, 9, 38, 10, "S")
	rect(s, 17, 3, 38, 4, "B")
	for x = 20, 35, 5 do
		rect(s, x, 6, x + 1, 7, "y")
	end
	rect(s, 12, 5, 16, 6, "M")
	rect(s, 11, 1, 11, 10, "n")
	rim(s, "k")
	hang(c, s, 119, 35, HALF)
end

local PLANE = {
	"w.............",
	"www...........",
	".wwww.........",
	".55wwwww......",
	"..55wwwwwww...",
	"..555wwwwwwwww",
	"...4555wwww...",
	"...44555......",
	"....44........",
}

local CAT = {
	"............kk.kk...",
	"............kSkSk...",
	"...kk......kSSSSSk..",
	"..kSk......kSkSkSk..",
	"..kSk......kSSpSSk..",
	"...kSk....kkwwwwkkk.",
	"...kSk..kkSSSSSkSSSk",
	"....kSkkSSbSbSSSkkk.",
	"....kkSSSSbSbSSSk...",
	".....kSSSSSSSSSSk...",
	".....kSSSkkkSSSk....",
	".....kkkkk.kkkkk....",
}

-- The picture is broken here: one sees what it is drawn on. The cat has done a third of it already.
local function hole(c: any)
	local s = sheet(44, 34)
	for x = 0, 43 do
		for y = 0, 33 do
			local edge = 0.86 + 0.16 * luck(x // 4, y // 4)
			local d = max(abs(x - 21.5) / 21.5, abs(y - 16.5) / 16.5)
			local far = sqrt((x - 21.5) ^ 2 / 540 + (y - 16.5) ^ 2 / 330)
			if d < edge and far < 1.05 then
				dot(s, x, y, if x % 6 == 0 or y % 6 == 0 then "7" else "z")
			end
		end
	end
	rim(s, "w")
	-- Fresh paint.
	for x = 24, 43 do
		for y = 20 - floor(luck(x // 2, 2) * 5), 33 do
			if readu8(s.b, y * s.w + x) ~= 0 then
				dot(s, x, y, if x % 7 == 0 then "4" else "3")
			end
		end
	end
	hang(c, s, 318, 45, HALF)
	-- She stands on a plank that hangs from nothing.
	local t = sheet(40, 40)
	rect(t, 3, 4, 3, 39, "u")
	rect(t, 31, 4, 31, 39, "u")
	rect(t, 1, 2, 33, 3, "S")
	rect(t, 1, 1, 33, 1, "B")
	rows(t, 5, 4, CAT)
	-- The roller on its stick, and a bucket.
	rect(t, 24, 10, 24, 20, "B")
	rect(t, 24, 20, 28, 20, "M")
	rect(t, 28, 20, 28, 23, "M")
	rect(t, 24, 23, 33, 26, "k")
	rect(t, 25, 24, 32, 25, "2")
	rows(t, 25, 4, { "nnnnn", "k222k", "kmmmk", "kmmmk", "kkkkk" })
	hang(c, t, 323, 40, HALF)
end

local function loading(c: any)
	local whole = cloud(1, "w", "5", "4")
	local s = sheet(whole.w + 5, whole.h + 8)
	local mx, my = whole.w // 2, whole.h // 2
	for y = 0, whole.h - 1 do
		for x = 0, whole.w - 1 do
			local letter = readu8(whole.b, y * whole.w + x)
			if letter ~= 0 and not (x >= mx and y >= my) then
				dot(
					s,
					x + (if x >= mx then 2 else 0),
					y + 5 + (if y >= my then 2 else 0),
					string.char(letter)
				)
			end
		end
	end
	rim(s, "7")
	-- Where the fourth piece will be.
	local x0, y0, x1, y1 = mx + 2, my + 7, whole.w + 2, whole.h + 6
	for x = x0, x1 do
		if (x - x0) % 3 < 2 then
			dot(s, x, y0, "w")
			dot(s, x, y1, "w")
		end
	end
	for y = y0, y1 do
		if (y - y0) % 3 < 2 then
			dot(s, x0, y, "w")
			dot(s, x1, y, "w")
		end
	end
	-- How far it is.
	rect(s, 3, 0, 22, 3, "w")
	rect(s, 4, 1, 21, 2, "2")
	for x = 4, 15, 3 do
		rect(s, x, 1, x + 1, 2, "y")
	end
	hang(c, s, 160, 41, 1.05)
end

local function ceiling(c: any)
	for _, q in HIGH do
		hang(c, cloud(q[3], "4", "2", "2"), q[1], q[2])
	end
	for _, q in MIDDLE do
		hang(c, cloud(q[3], "5", "4", "3"), q[1], q[2])
	end
	for _, q in LOW do
		hang(c, cloud(q[3], "w", "5", "4"), q[1], q[2])
	end
end

local function flying(c: any)
	-- An arc of coins for whoever jumps high enough.
	local coin = drawn(COIN)
	for i = -3, 3 do
		hang(c, coin, 76 + i * 7, 60 - i * i * 0.6, HALF * 1.2)
	end
	-- Birds of five squares.
	local bird, low = drawn({ "w...w", ".w.w.", "..w.." }), drawn({ "ww.ww", "..w.." })
	for i, q in
		{
			{ 276, 57 },
			{ 284, 60 },
			{ 268, 60 },
			{ 294, 63 },
			{ 260, 63 },
			{ 8, 58 },
			{ 15, 61 },
			{ 1, 62 },
			{ 186, 55 },
			{ 193, 58 },
			{ 356, 45 },
			{ 222, 38 },
		}
	do
		hang(c, if i % 3 == 0 then low else bird, q[1], q[2], 0.95)
	end
	-- What glitters high up.
	local spark = drawn({ ".3.", "353", ".3." })
	for i = 1, 16 do
		hang(c, spark, i * 137.5, 58 + 28 * luck(i, 4), 0.95)
	end
	-- A paper plane and where it has been.
	hang(c, drawn(PLANE), 60, 66, 0.95)
	for i = 1, 9 do
		hang(c, drawn({ "4" }), 60 - i * 7, 65 - 3 * sin(i * 0.8), 0.95)
	end
	-- The moon has not gone to bed yet; it is asleep all the same.
	local m = sheet(13, 13)
	rect(m, 0, 1, 12, 11, "5")
	rect(m, 1, 0, 11, 12, "5")
	rect(m, 10, 1, 12, 11, "4")
	rect(m, 1, 0, 11, 1, "4")
	rect(m, 2, 9, 3, 10, "4")
	rect(m, 8, 2, 9, 2, "4")
	rows(m, 2, 4, { "2.2...2.2", ".2.....2.", "....2....", "...222..." })
	hang(c, m, 214, 57, 1.1)
	-- A constellation: an arrow, and it is right.
	local s = sheet(15, 21)
	for y = 1, 19, 2 do
		dot(s, 7, y, "3")
	end
	for i = 2, 5, 1 do
		dot(s, 7 - i, 19 - i, "3")
		dot(s, 7 + i, 19 - i, "3")
	end
	for _, q in { { 7, 1 }, { 7, 7 }, { 7, 13 }, { 7, 19 }, { 1, 13 }, { 13, 13 }, { 4, 16 }, { 10, 16 } } do
		rect(s, q[1] - 1, q[2], q[1] + 1, q[2], "5")
		rect(s, q[1], q[2] - 1, q[1], q[2] + 1, "5")
		dot(s, q[1], q[2], "w")
	end
	hang(c, s, 165, 66, 1.1)
	-- Three hearts, one of them half empty.
	for i = 0, 2 do
		local h = drawn(HEART)
		if i == 2 then
			tint(h, function(x, _, old)
				return if x > 4 and old ~= "R" then "4" else nil
			end)
		end
		hang(c, h, 64 + i * 9.4, 41, HALF * 1.2)
	end
	-- Two bats and what they were told to bring.
	local b = sheet(56, 26)
	for x = 9, 46 do
		local u = (x - 27.5) / 18.5
		rect(b, x, floor(2 + 10 * u * u), x, floor(3 + 10 * u * u), "k")
	end
	rows(b, 0, 14, BAT)
	rows(b, 42, 15, BATDOWN)
	rect(b, 46, 6, 49, 12, "k")
	rect(b, 47, 7, 48, 11, "r")
	rect(b, 46, 3, 46, 5, "n")
	rect(b, 49, 3, 49, 5, "n")
	hang(c, b, 271, 43, HALF)
end

-- ─── Below ──────────────────────────────────────────────────────────────────────────

local FLAG = { "krr.", "krrr", "krr.", "k...", "k..." }

-- An island in the ring between coast and map, seen from the side; its flag says that one has been there.
local function islet(kind: number): Sheet
	local s = sheet(17, 16)
	oval(s, 8.5, 5, 7.6, 3, "B")
	oval(s, 8.5, 5.6, 7.6, 2.8, "b")
	oval(s, 8.5, 6.4, 7.6, 2.6, if kind == 3 then "4" else "G")
	oval(s, 8.5, 6.8, 7.4, 2.4, if kind == 1 then "s" elseif kind == 3 then "w" else "g")
	rows(s, 10, 7, FLAG)
	if kind == 0 then
		rows(s, 3, 7, { ".ff.", "f9ff", "ffFF", ".FF.", ".B.." })
	elseif kind == 1 then
		rows(s, 2, 7, { "gg.gg", "..g..", "gg.gg", "..B..", "..B.." })
	elseif kind == 2 then
		rows(s, 3, 7, { "..r..", ".rrr.", "rrrrr", ".uuu.", ".uku." })
	else
		rows(s, 3, 7, { "..w..", ".w5w.", ".F5F.", "FFFFF", "..B.." })
	end
	for x = 0, 16 do
		if readu8(s.b, 2 * 17 + x) ~= 0 then
			dot(s, x, 1, if x % 4 < 2 then "w" else "A")
		elseif readu8(s.b, 3 * 17 + x) ~= 0 then
			dot(s, x, 2, "w")
		end
	end
	return s
end

local ISLETS = {
	{ 24, -31, 0 },
	{ 72, -33, 1 },
	{ 120, -30, 2 },
	{ 168, -33, 3 },
	{ 216, -31, 0 },
	{ 262, -33, 1 },
	{ 306, -30, 2 },
	{ 346, -34, 3 },
}

local MAP = 34 -- squares from the point under the feet to 45 degrees

local function island(
	s: Sheet,
	cx: number,
	cy: number,
	rx: number,
	ry: number,
	seed: number,
	inner: string,
	spots: string
)
	local function far(x: number, y: number): number
		local dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
		local a = math.atan2(dy, dx)
		return sqrt(dx * dx + dy * dy) + 0.11 * sin(a * 3 + seed) + 0.07 * sin(a * 5 + seed * 2.3)
	end
	for y = floor(cy - ry * 1.5), ceil(cy + ry * 1.5) do
		for x = floor(cx - rx * 1.5), ceil(cx + rx * 1.5) do
			local d = far(x, y)
			if d < 1 then
				dot(s, x, y, if d > 0.74 then "s" elseif luck(x, y + seed) > 0.84 then spots else inner)
			elseif far(x, y + 1) < 1 then
				dot(s, x, y, "b")
			elseif far(x, y + 2) < 1 then
				dot(s, x, y, "w")
			elseif d < 1.24 then
				dot(s, x, y, "A")
			end
		end
	end
end

-- Dots from one place to the next, bent a little.
local function way(s: Sheet, x0: number, y0: number, x1: number, y1: number, bend: number)
	local long = sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2)
	local count = floor(long / 2.6)
	for i = 0, count do
		local t = i / count
		local off = sin(t * pi) * bend
		dot(
			s,
			floor(x0 + (x1 - x0) * t - (y1 - y0) / long * off),
			floor(y0 + (y1 - y0) * t + (x1 - x0) / long * off),
			"u"
		)
	end
end

local function level(s: Sheet, x: number, y: number)
	rows(s, x - 2, y - 1, { ".kkk.", "krrrk", "kryrk", "krrrk", ".kkk." })
end

local function floorOf(): Sheet
	local side = MAP * 2 + 1
	local s = sheet(side, side)
	rect(s, 0, 0, side - 1, side - 1, "a")
	for i = 0, 40 do
		local x, y = floor(luck(i, 1) * side), floor(luck(i, 2) * side)
		rows(s, x, y, WAVES[1 + i % #WAVES], luck(i, 3) > 0.5)
	end
	-- The great one in the middle, with a lake and a small castle; around it sand, ice, fire, a wood and a heart.
	island(s, 35, 36, 11, 9, 1, "g", "G")
	island(s, 13, 47, 8, 6, 2.4, "s", "S")
	island(s, 38, 58, 8, 5, 4, "w", "5")
	island(s, 58, 44, 7, 7, 5.2, "q", "Q")
	island(s, 13, 23, 8, 7, 3.1, "f", "F")
	island(s, 38, 12, 9, 6, 0.4, "g", "l")

	way(s, 13, 47, 34, 40, 3)
	way(s, 38, 57, 36, 42, -3)
	way(s, 57, 44, 42, 37, -3)
	way(s, 14, 22, 29, 33, 3)
	way(s, 38, 12, 36, 30, 3)
	way(s, 13, 47, 14, 24, 5)
	way(s, 14, 48, 36, 59, 4)
	way(s, 40, 58, 58, 46, 4)

	-- What is on them.
	oval(s, 40, 33, 3.4, 2.2, "A")
	rows(s, 39, 33, { "ww" })
	rows(s, 28, 38, { "r.....r", "v..r..v", "V.vvv.V", "nnVVVnn", "nmnnnmn", "nnnYnnn", "nmnYnmn" })
	for _, q in
		{
			{ 27, 33 },
			{ 30, 31 },
			{ 33, 30 },
			{ 41, 39 },
			{ 43, 36 },
			{ 9, 25 },
			{ 12, 27 },
			{ 17, 26 },
			{ 9, 20 },
			{ 44, 13 },
			{ 32, 12 },
		}
	do
		rows(s, q[1], q[2], { ".9f.", "9fff", "ffFF", ".FF.", ".B.." })
	end
	rows(s, 7, 47, { "...u...", "..usS..", ".uussS.", "uusssSS" })
	rows(s, 34, 58, { "..w..", ".w54.", "w5544" })
	rows(s, 55, 45, { ".oyo..", ".QoQQ.", "qQoQQQ", "qqoyQQQ" })
	rows(s, 34, 12, { ".rr.", "rrrr", "uuuu", "ukuu" })
	level(s, 13, 44)
	level(s, 40, 56)
	level(s, 58, 41)
	level(s, 14, 20)
	level(s, 39, 10)
	level(s, 36, 35)
	for _, q in { { 15, 47 }, { 42, 59 }, { 61, 42 }, { 16, 22 }, { 42, 12 }, { 38, 37 } } do
		rows(s, q[1], q[2], { "nrr.", "nrrr", "nrr.", "n...", "n..." })
	end

	-- The sea snake, in squares: up and down through the water around her egg.
	local body =
		{ { 50, 27 }, { 53, 29 }, { 56, 28 }, { 58, 25 }, { 58, 21 }, { 56, 18 }, { 53, 16 }, { 50, 17 } }
	for i, q in body do
		rows(s, q[1] - 1, q[2] - 1, {
			"kkkkk",
			"k" .. (if i % 2 == 0 then "lll" else "ggg") .. "k",
			"k" .. (if i % 2 == 0 then "lgg" else "gGG") .. "k",
			"k" .. (if i % 2 == 0 then "ggg" else "GGG") .. "k",
			"kkkkk",
		})
	end
	rows(s, 45, 25, {
		"..y.y..",
		".kkkkk.",
		"klllllk",
		"kwklwkk",
		"kgggggk",
		"kgpppgk",
		".kkkkk.",
	})
	level(s, 53, 22)
	return s
end

local function below(c: any)
	local wide, tall, unit, px = c.Wide, c.Tall, c.Unit, c:Pixels()
	local s = floorOf()
	local sine, cosine = round(wide)
	for y = floor(135 * unit), tall - 1 do
		local out = 1 / tan(rad((y + 0.5) / unit - 90)) * MAP
		for x = 0, wide - 1 do
			local i, j = floor(MAP + 0.5 + sine[x + 1] * out), floor(MAP + 0.5 + cosine[x + 1] * out)
			writeu32(px, (y * wide + x) * 4, COLOUR[readu8(s.b, j * s.w + i) + 1])
		end
		if y % 32 == 0 then
			c.Pause()
		end
	end
	sea(c)
	local step = drawn({ "u" })
	for i, q in ISLETS do
		local r = ISLETS[i % #ISLETS + 1]
		local turn = (r[1] - q[1]) % 360
		for k = 1, 11 do
			local t = k / 12
			hang(c, step, q[1] + turn * t, q[2] + (r[2] - q[2]) * t - 7 * sin(t * pi))
		end
	end
	for _, q in ISLETS do
		hang(c, islet(q[3]), q[1], q[2])
	end
end

return {
	Turn = 0,

	Paint = function(c: any, _look: any, _rng: any)
		GRID = buffer.create(ROUND * (UP + DEEP))
		fill(GRID, 0, 0)

		air(c)
		ceiling(c)
		sunrise(c)

		mountains()
		hills()
		rest(c)
		woods()
		city()
		rainbow()
		ground()
		growth()
		rest(c)
		platforms()
		desert()
		ice()
		lava()
		castle()
		show(c)

		airship(c)
		loading(c)
		hole(c)
		flying(c)
		below(c)
	end,
}
