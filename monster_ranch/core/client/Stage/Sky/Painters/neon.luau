--!native
-- Neon Stage: a night city that is one stage show. Everything is dark, so that light is the only colour: towers drawn with
-- lines of light, screens as big as quarters with pets on them, beams that meet overhead in a ring of lamps, and all the
-- way down the crowd: thousands of light sticks that make one wave.
-- Light is painted, for it has to glow where there is no bloom: a wide soft colour, a narrow strong one, a white core.

local Brushes = require(script.Parent.Parent.Brushes)

local sin, cos, rad, floor, clamp, noise = math.sin, math.cos, math.rad, math.floor, math.clamp, math.noise

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local WHITE = Color3.new(1, 1, 1)
local BLACK, NIGHT, INDIGO, VIOLET = rgb(0x05041A), rgb(0x0A0830), rgb(0x1A1160), rgb(0x4A22B8)
local PINK, CYAN, PURPLE, GOLD = rgb(0xFF2E9A), rgb(0x25E7FF), rgb(0x8A5BFF), rgb(0xFFD84A)
local SHOW = { PINK, CYAN, PURPLE, CYAN, PINK, GOLD }

local function smooth(from: number, to: number, x: number): number
	local u = clamp((x - from) / (to - from), 0, 1)
	return u * u * (3 - 2 * u)
end

-- A line of light through points { az, el, ... }.
local function tube(c: any, points: { number }, size: number, colour: Color3, share: number?)
	local s = share or 1
	c:Line(points, size * 5.5, colour, 0.1 * s)
	c:Line(points, size * 3, colour, 0.24 * s)
	c:Line(points, size * 1.5, colour, 0.95 * s)
	c:Line(points, size * 0.6, colour:Lerp(WHITE, 0.82), s)
end

local function lamp(c: any, az: number, el: number, size: number, colour: Color3)
	c:Glow(az, el, size * 4, size * 4, colour, 0.6, true)
	c:Disc(az, el, size, colour:Lerp(WHITE, 0.35))
	c:Disc(az, el, size * 0.55, WHITE)
end

-- A beam from a point, `turn` degrees to the side of straight up, that loses itself in the smoke.
local function beam(
	c: any,
	az: number,
	el: number,
	turn: number,
	long: number,
	wide: number,
	colour: Color3,
	s: number
)
	local STEPS = 16
	for k = 0, STEPS - 1 do
		local t, u = k / STEPS, (k + 1) / STEPS
		local a, b = 0.35 + wide * t, 0.35 + wide * u
		local fade = (1 - t) ^ 1.15 * s
		for _, layer in { { 1, 0.16, 0 }, { 0.62, 0.22, 0.12 }, { 0.24, 0.42, 0.62 } } do
			local w = layer[1]
			c:Shape(
				az,
				el,
				{ -a * w, t * long, a * w, t * long, b * w, u * long, -b * w, u * long },
				colour:Lerp(WHITE, layer[3]),
				layer[2] * fade,
				-turn
			)
		end
	end
	lamp(c, az, el, 0.55, colour)
end

-- ─── Pictures for the screens ───────────────────────────────────────────────────────
-- fn(x, y) -> colour? for the middle of a cell: x from -1 to 1, y from -0.8 to 0.8.

local function inside(x: number, y: number, cx: number, cy: number, w: number, h: number): boolean
	return ((x - cx) / w) ^ 2 + ((y - cy) / h) ^ 2 < 1
end

local DARK, MOUTH, TONGUE = rgb(0x1A0B3E), rgb(0x7A0E4A), rgb(0xFF7FA8)

-- Two round eyes with a light in them, cheeks, and a mouth wide open.
local function face(x: number, y: number, low: number, apart: number, blush: Color3, wink: boolean?): Color3?
	for side = -1, 1, 2 do
		local ex = side * apart
		if side == 1 and wink then
			if inside(x, y, ex, low + 0.02, 0.17, 0.15) and not inside(x, y, ex, low - 0.08, 0.17, 0.15) then
				return DARK
			end
		elseif inside(x, y, ex, low, 0.16, 0.23) then
			return if inside(x, y, ex, low + 0.1, 0.07, 0.07) then WHITE else DARK
		end
		if inside(x, y, side * (apart + 0.2), low - 0.25, 0.13, 0.085) then
			return blush
		end
	end
	if y < low - 0.16 and inside(x, y, 0, low - 0.18, 0.17, 0.27) then
		return if inside(x, y, 0, low - 0.42, 0.13, 0.12) then TONGUE else MOUTH
	end
	return nil
end

local function kitten(x: number, y: number): Color3?
	local fur, light = rgb(0xFF5CB4), rgb(0xFFB4DE)
	for side = -1, 1, 2 do
		local ax = x * side
		-- An ear: a triangle that leans out.
		if y > 0.2 and y < 0.76 and ax > 0.26 + (y - 0.2) * 0.42 and ax < 0.74 - (y - 0.2) * 0.12 then
			return if y < 0.6
					and ax > 0.4 + (y - 0.2) * 0.42
					and ax < 0.62 - (y - 0.2) * 0.12
				then light
				else fur
		end
	end
	if inside(x, y, 0, -0.1, 0.78, 0.62) then
		return face(x, y, 0.02, 0.36, rgb(0xFFD0EA))
			or (if inside(x, y, 0, -0.3, 0.36, 0.3) then light else fur)
	end
	return nil
end

local function bunny(x: number, y: number): Color3?
	local fur, light = rgb(0x38D8FF), rgb(0xC4F6FF)
	for side = -1, 1, 2 do
		if inside(x, y, side * 0.27, 0.46, 0.15, 0.36) then
			return if inside(x, y, side * 0.27, 0.44, 0.07, 0.25) then rgb(0xFF9AD2) else fur
		end
	end
	if inside(x, y, 0, -0.26, 0.64, 0.5) then
		-- Sunglasses in the shape of stars would be too much. Round ones, then.
		for side = -1, 1, 2 do
			if inside(x, y, side * 0.27, -0.12, 0.23, 0.19) then
				return if x * 0.8 + y > side * 0.27 * 0.8 - 0.02 then rgb(0xFF2E9A) else rgb(0xB01470)
			end
		end
		if math.abs(y + 0.08) < 0.05 then
			return DARK
		end
		if y < -0.4 and inside(x, y, 0, -0.38, 0.2, 0.17) then
			return MOUTH
		end
		return if inside(x, y, 0, -0.46, 0.38, 0.26) then light else fur
	end
	return nil
end

local function heart(x: number, y: number): Color3?
	local u, v = x * 1.35, y * 1.5 + 0.1
	local form = (u * u + v * v - 0.62) ^ 3 - 1.1 * u * u * v * v * v
	if form < 0 then
		return if inside(x, y, -0.32, 0.26, 0.13, 0.13)
			then WHITE
			else rgb(0xFF2E7A):Lerp(rgb(0xFF8AD0), clamp(y + 0.3, 0, 1))
	end
	return nil
end

local function dragon(x: number, y: number): Color3?
	local skin, light = rgb(0x9A6BFF), rgb(0xD8C6FF)
	for side = -1, 1, 2 do
		local ax = x * side
		if y > 0.36 and y < 0.76 and math.abs(ax - 0.34 - (y - 0.36) * 0.3) < 0.13 * (0.78 - y) / 0.42 then
			return GOLD
		end
		if inside(ax, y, 0.84, 0.02, 0.17, 0.26) and not inside(ax, y, 0.95, 0.2, 0.17, 0.2) then
			return rgb(0xFF5CB4)
		end
	end
	if inside(x, y, 0, -0.08, 0.72, 0.58) then
		return face(x, y, 0.06, 0.32, rgb(0xFF9AD2), true)
			or (if inside(x, y, 0, -0.34, 0.42, 0.28) then light else skin)
	end
	return nil
end

local COLS, ROWS = 32, 24
local function screen(
	c: any,
	az: number,
	el: number,
	wide: number,
	picture: (number, number) -> Color3?,
	frame: Color3
)
	local cell = wide / COLS
	local high = cell * ROWS
	c:Glow(az, el, wide * 1.15, high * 1.25, frame, 0.5, true)
	local hw, hh = wide / 2 + cell * 1.4, high / 2 + cell * 1.4
	c:Shape(az, el, { -hw, -hh, hw, -hh, hw, hh, -hw, hh }, BLACK)
	for row = 1, ROWS do
		for col = 1, COLS do
			local x, y = (col - 0.5) * cell - wide / 2, high / 2 - (row - 0.5) * cell
			local a, e = c:At(az, el, x, y)
			local colour = picture(x / wide * 2, y / wide * 2)
			if colour then
				c:Shape(a, e, { -0.44, -0.44, 0.44, -0.44, 0.44, 0.44, -0.44, 0.44 }, colour, 1, 0, cell)
			else
				-- Behind the star: rays that turn around it.
				local ray = sin(math.atan2(y, x) * 9) > 0
				c:Shape(
					a,
					e,
					{ -0.4, -0.4, 0.4, -0.4, 0.4, 0.4, -0.4, 0.4 },
					frame:Lerp(NIGHT, if ray then 0.62 else 0.84),
					1,
					0,
					cell
				)
			end
		end
	end
	local line = {}
	for _, p in { { -hw, -hh }, { hw, -hh }, { hw, hh }, { -hw, hh }, { -hw, -hh } } do
		local a, e = c:At(az, el, p[1], p[2])
		table.insert(line, a)
		table.insert(line, e)
	end
	tube(c, line, 0.2, frame)
end

-- A tower that is one meter of sound: bars of light, the upper ones pink.
local function meter(c: any, az: number, wide: number, high: number, level: number)
	local half = wide / 2
	c:Shape(az, 0, { -half, -9, half, -9, half, high + 0.6, -half, high + 0.6 }, BLACK)
	local columns = 3
	for col = 1, columns do
		local x = (col - 2) * wide * 0.31
		local reach = high * level * (1 - 0.22 * ((col * 7) % 3))
		local y = -2
		while y < high do
			local t = y / high
			local colour = if t < 0.5 then CYAN elseif t < 0.78 then PURPLE else PINK
			local on = y < reach
			local w = wide * 0.13
			if on then
				c:Glow(az + x, y, w * 2.6, 1, colour, 0.4)
			end
			c:Shape(
				az + x,
				y,
				{ -w, -0.24, w, -0.24, w, 0.24, -w, 0.24 },
				if on then colour:Lerp(WHITE, 0.3) else rgb(0x2A1A78)
			)
			y += 0.86
		end
	end
end

-- A house in the shape of a microphone, with its rings of light.
local function mic(c: any, az: number, size: number, colour: Color3)
	c:Shape(
		az,
		0,
		{ -0.3 * size, -9, 0.3 * size, -9, 0.5 * size, 2.3 * size, -0.5 * size, 2.3 * size },
		BLACK
	)
	c:Disc(az, 3 * size, 0.95 * size, rgb(0x120A40))
	for k = -2, 2 do
		local w = math.sqrt(math.max(0, 0.9 - (k * 0.3) ^ 2)) * 0.95 * size
		tube(c, { az - w, (3 + k * 0.3) * size, az + w, (3 + k * 0.3) * size }, 0.1, colour)
	end
	c:Arc(az, 3 * size, 0.97 * size, 0.16, 0, 360, colour)
	tube(c, { az - 0.62 * size, 2.22 * size, az + 0.62 * size, 2.22 * size }, 0.22, GOLD)
	tube(c, { az - 0.42 * size, 1.4 * size, az - 0.33 * size, 0.2 * size }, 0.1, colour)
	tube(c, { az + 0.42 * size, 1.4 * size, az + 0.33 * size, 0.2 * size }, 0.1, colour)
end

return {
	Turn = 0.1,

	Paint = function(c: any, _look: any, rng: any)
		c:Sweep({
			{ -90, BLACK },
			{ -30, NIGHT },
			{ -9, rgb(0x2A1070) },
			{ -1, rgb(0xC02AA8) },
			{ 4, rgb(0x8A1FB0) },
			{ 14, rgb(0x3A1796) },
			{ 32, INDIGO },
			{ 58, NIGHT },
			{ 90, BLACK },
		})
		Brushes.stars(c, rng, 160, 30)

		-- Smoke over the city, lit from below, pink here and blue there.
		c:Field(-3, 74, 2.2, function(az, el)
			local x, y, z = Brushes.way(az, el)
			local n = clamp(Brushes.fbm(x * 2.3 + 4, y * 4.2, z * 2.3) * 1.5 - 0.06, 0, 1)
			local low = clamp(1 - el / 70, 0, 1)
			local colour = PINK:Lerp(rgb(0x2C6BFF), smooth(-0.25, 0.25, noise(x * 1.3, y, z * 1.3 + 8)))
			return colour.R, colour.G, colour.B, n * 0.42 * low ^ 1.4
		end)

		-- ─── Beams: eight pairs that cross, and between them fans ───────────────────────
		for i = 0, 7 do
			local az = i * 45 + 8
			local one = SHOW[i % 4 + 1]
			local two = SHOW[(i + 1) % 4 + 1]
			beam(c, az - 5, 2, 17, 86, 5.6, one, 1)
			beam(c, az + 5, 2, -17, 86, 5.6, two, 1)
		end
		for i = 0, 3 do
			local az = i * 90 + 31
			for k = -3, 3 do
				beam(
					c,
					az + k * 0.5,
					4,
					k * 11,
					46 - math.abs(k) * 4,
					1.5,
					if k % 2 == 0 then CYAN else PINK,
					0.75
				)
			end
		end

		-- ─── Overhead: the ring of lamps in which the beams meet ────────────────────────
		for _, ring in { { 61, 40, 0.5, PINK }, { 73, 24, 0.62, CYAN } } do
			local el, count, size, colour = ring[1], ring[2], ring[3], ring[4]
			for _, off in { -1.3, 1.3 } do
				local line = {}
				for az = 0, 360, 4 do
					table.insert(line, az)
					table.insert(line, el + off)
				end
				c:Line(line, 0.75, BLACK)
				tube(c, line, 0.13, colour)
			end
			for i = 0, count - 1 do
				local az = i * 360 / count
				local step = 180 / count
				c:Line({ az, el - 1.3, az + step, el + 1.3, az + step * 2, el - 1.3 }, 0.3, VIOLET)
				lamp(c, az, el, size, if i % 2 == 0 then GOLD else colour)
			end
		end
		do -- a star in the middle, the sign of the show
			local line = {}
			for i = 0, 10 do
				local r = if i % 2 == 0 then 9.5 else 4.6
				local a, b = i * 36, (i + 1) * 36
				local q = if i % 2 == 0 then 4.6 else 9.5
				if i < 10 then
					for k = 0, 5 do -- a straight line, told by its angle
						local t = k / 6
						local x = r * cos(rad(a)) * (1 - t) + q * cos(rad(b)) * t
						local y = r * sin(rad(a)) * (1 - t) + q * sin(rad(b)) * t
						local at = math.deg(math.atan2(y, x)) % 360
						if #line > 0 and at < line[#line - 1] - 1 then
							at += 360
						end
						table.insert(line, at)
						table.insert(line, 90 - math.sqrt(x * x + y * y))
					end
				else
					table.insert(line, 360)
					table.insert(line, 90 - r)
				end
			end
			c:Field(68, 90, 1, function(_, el)
				return 1, 0.75, 0.35, 0.5 * smooth(72, 89, el)
			end)
			tube(c, line, 0.36, GOLD)
		end

		-- ─── The city, in three rows, each darker and drawn with more light ─────────────
		for row = 1, 3 do
			local count = ({ 44, 30, 18 })[row]
			local body = ({ rgb(0x3A1890), rgb(0x1E1060), rgb(0x0C0730) })[row]
			for i = 0, count - 1 do
				local az = (i + rng:Float(-0.28, 0.28)) * 360 / count
				local wide = ({ 3.1, 4, 5 })[row] * rng:Float(0.75, 1.15)
				local high = ({ 15, 13, 9 })[row] * rng:Float(0.5, 1.35)
				if row < 3 and i % 6 == 0 then
					high *= 1.7
				end
				local top = high - 3
				local tone = SHOW[rng:Int(1, #SHOW)]
				local kind = rng:Int(1, 4)
				local half = wide / 2
				local shape = if kind == 1
					then { -half, -9, half, -9, half, top, -half, top }
					elseif kind == 2 then {
						-half,
						-9,
						half,
						-9,
						half,
						top - half,
						0,
						top + half * 0.8,
						-half,
						top - half,
					}
					elseif kind == 3 then {
						-half,
						-9,
						half,
						-9,
						half,
						top - wide,
						half * 0.55,
						top - wide,
						half * 0.55,
						top,
						-half * 0.55,
						top,
						-half * 0.55,
						top - wide,
						-half,
						top - wide,
					}
					else {
						-half,
						-9,
						half,
						-9,
						half,
						top - half * 0.7,
						half * 0.5,
						top,
						-half * 0.5,
						top,
						-half,
						top - half * 0.7,
					}
				c:Shape(az, 0, shape, body)
				-- Rows of windows, only some awake.
				local step = 0.62 + row * 0.12
				for y = -1, top - half - 0.6, step do
					for x = -half + 0.5, half - 0.5, step do
						if rng:Float(0, 1) < 0.34 then
							local w = if rng:Float(0, 1) < 0.7 then rgb(0xFFC98A) else tone
							c:Oval(az + x, y, 0.13 + row * 0.03, 0.17 + row * 0.03, w, 0.55 + 0.15 * row)
						end
					end
				end
				if row >= 2 then
					-- The edge as one line of light.
					local line = {}
					for k = 3, #shape - 1, 2 do
						table.insert(line, az + shape[k])
						table.insert(line, shape[k + 1])
					end
					table.insert(line, az - half)
					table.insert(line, -9)
					tube(c, line, 0.1 + 0.03 * row, tone, if row == 2 then 0.75 else 1)
				end
				if i % 5 == 2 then
					lamp(c, az, top + half + 0.9, 0.24, PINK)
				end
			end
			-- Air between the rows.
			c:Field(-10, 13, 0.8, function(az, el)
				local x, y, z = Brushes.way(az, el)
				local n = Brushes.fbm(x * 4 + row * 5, y * 8, z * 4)
				return 0.78, 0.16, 0.72, smooth(7 - row, -4, el + n * 4) * (0.62 - row * 0.1)
			end)
		end

		for i = 0, 5 do
			meter(c, i * 60 + 21, 5.2, 19 + 5 * (i % 3), 0.62 + 0.13 * (i % 4))
		end
		for i = 0, 2 do
			mic(c, i * 120 + 70, 5.4, if i % 2 == 0 then CYAN else PINK)
		end

		-- ─── The screens: our pets are the stars ─────────────────────────────────────────
		-- They float: each hangs in two beams of its own.
		for i, spot in
			{
				{ 40, 33, 31, kitten },
				{ 100, 26, 20, heart },
				{ 152, 34, 28, bunny },
				{ 216, 31, 31, dragon },
				{ 272, 27, 20, heart },
				{ 326, 34, 28, kitten },
			} :: { any }
		do
			local az, el, wide = spot[1], spot[2], spot[3]
			local frame = if i % 2 == 0 then CYAN else PINK
			for _, side in { -1, 1 } do
				beam(c, az + side * wide * 0.3, 1, side * 4, 40, 2.4, frame, 0.8)
			end
			screen(c, az, el, wide, spot[4], frame)
		end

		-- ─── The crowd: light sticks all the way down, larger and fewer the nearer ───────
		c:Ridge({
			top = function(az)
				return -7 + 0.5 * sin(rad(az * 9))
			end,
			low = -90,
			colour = rgb(0x1B0C52),
			below = BLACK,
			fade = 34,
		})
		local el, size = -7.4, 0.13
		while el > -84 do
			local count = floor(360 * cos(rad(el)) / (size * 5.4))
			for i = 0, count - 1 do
				local az = (i + rng:Float(-0.35, 0.35)) * 360 / math.max(count, 1)
				local e = el + rng:Float(-0.5, 0.5) * size * 3
				-- One wave runs through all of them: its crest is bright, its colour changes from block to block.
				local wave = 0.5 + 0.5 * sin(rad(az * 4) + el * 0.24)
				local block = noise(cos(rad(az)) * 2.6 + 3, sin(rad(az)) * 2.6, el * 0.045)
				local colour = if block < -0.12
					then PINK
					elseif block < 0.16 then CYAN
					elseif block < 0.3 then PURPLE
					else GOLD
				local s = size * (0.7 + 0.6 * wave)
				local lean = 24 * sin(rad(az * 4) + el * 0.24 + 1)
				if size < 0.24 then
					c:Oval(az, e, s, s * 1.8, colour:Lerp(WHITE, 0.3), 0.35 + 0.65 * wave, nil, lean)
				else
					c:Glow(az, e, s * 5, s * 6, colour, 0.2 + 0.42 * wave)
					c:Oval(az, e, s * 0.95, s * 2.9, colour, 0.55 + 0.45 * wave, nil, lean)
					c:Oval(az, e, s * 0.42, s * 2.3, colour:Lerp(WHITE, 0.8), 0.4 + 0.6 * wave, nil, lean)
				end
			end
			el -= size * 6.4
			size *= 1.068
		end

		-- Paper in the air: what the show has thrown.
		for _ = 1, 260 do
			local az, e = rng:Float(0, 360), rng:Float(10, 76)
			local s = rng:Float(0.16, 0.5)
			c:Shape(
				az,
				e,
				{ -1, -0.45, 1, -0.45, 1, 0.45, -1, 0.45 },
				SHOW[rng:Int(1, #SHOW)]:Lerp(WHITE, 0.25),
				rng:Float(0.6, 1),
				rng:Float(0, 180),
				s
			)
		end
	end,
}
