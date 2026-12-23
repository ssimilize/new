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
-- Painted round and whole; the dark grid of the lamps comes over them. put(points, colour) in shares of half a screen's
-- width: x from -1 to 1, y from -0.75 to 0.75.

local INK, MOUTH, TONGUE = rgb(0x1A0B3E), rgb(0x8A1450), rgb(0xFF8FB4)

type Put = ({ number }, Color3) -> ()

local function oval(
	put: Put,
	x: number,
	y: number,
	w: number,
	h: number,
	colour: Color3,
	from: number?,
	to: number?
)
	local points = {}
	local a, b = from or 0, to or 360
	for i = 0, 27 do
		local angle = rad(a + (b - a) * i / (if to then 27 else 28))
		table.insert(points, x + cos(angle) * w)
		table.insert(points, y + sin(angle) * h)
	end
	put(points, colour)
end

local function eye(put: Put, x: number, y: number, size: number, iris: Color3)
	oval(put, x, y, size, size * 1.22, INK)
	oval(put, x, y - size * 0.34, size * 0.74, size * 0.72, iris)
	oval(put, x, y - size * 0.06, size * 0.56, size * 0.62, INK)
	oval(put, x - size * 0.26, y + size * 0.5, size * 0.4, size * 0.44, WHITE)
	oval(put, x + size * 0.36, y - size * 0.42, size * 0.18, size * 0.2, WHITE)
end

local function face(put: Put, y: number, apart: number, iris: Color3, blush: Color3, wink: boolean?)
	for side = -1, 1, 2 do
		if wink and side == 1 then
			oval(put, side * apart, y, 0.15, 0.15, INK, 0, 180)
			oval(put, side * apart, y - 0.05, 0.11, 0.12, rgb(0x9A6BFF), 0, 180)
		else
			eye(put, side * apart, y, 0.16, iris)
		end
		oval(put, side * (apart + 0.2), y - 0.25, 0.11, 0.065, blush)
	end
	oval(put, 0, y - 0.19, 0.16, 0.27, MOUTH, 180, 360)
	oval(put, 0, y - 0.37, 0.095, 0.075, TONGUE)
end

local function kitten(put: Put)
	local fur, light = rgb(0xFF5CB4), rgb(0xFFC2E4)
	for side = -1, 1, 2 do
		put(
			{ side * 0.7, 0, side * 0.68, 0.56, side * 0.62, 0.64, side * 0.55, 0.62, side * 0.12, 0.36 },
			fur
		)
		put({ side * 0.6, 0.1, side * 0.58, 0.46, side * 0.54, 0.5, side * 0.27, 0.34 }, light)
	end
	oval(put, 0, -0.1, 0.8, 0.59, fur)
	oval(put, 0, -0.36, 0.38, 0.27, light)
	face(put, 0.04, 0.36, rgb(0x2F8BFF), rgb(0xFFD9EE))
end

local function bunny(put: Put)
	local fur, light = rgb(0x38D8FF), rgb(0xC4F6FF)
	for side = -1, 1, 2 do
		oval(put, side * 0.28, 0.42, 0.15, 0.31, fur)
		oval(put, side * 0.28, 0.4, 0.075, 0.23, rgb(0xFF9AD2))
	end
	oval(put, 0, -0.24, 0.68, 0.47, fur)
	oval(put, 0, -0.45, 0.36, 0.22, light)
	face(put, -0.12, 0.3, rgb(0xFF2E9A), rgb(0xFFA8DA))
end

local function heart(put: Put)
	local function one(size: number, colour: Color3)
		local points = {}
		for i = 0, 39 do
			local a = rad(i * 9)
			table.insert(points, sin(a) ^ 3 * 0.6 * size)
			table.insert(
				points,
				(13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a)) / 17 * 0.6 * size + 0.05
			)
		end
		put(points, colour)
	end
	one(1, rgb(0xFF2E7A))
	one(0.74, rgb(0xFF6FB6))
	oval(put, -0.25, 0.27, 0.11, 0.08, WHITE)
end

local function dragon(put: Put)
	local skin, light = rgb(0x9A6BFF), rgb(0xD8C6FF)
	for side = -1, 1, 2 do
		put({ side * 0.2, 0.36, side * 0.44, 0.68, side * 0.5, 0.3 }, GOLD)
		put(
			{ side * 0.6, 0.12, side * 0.97, 0.3, side * 0.86, 0.02, side * 0.96, -0.16, side * 0.6, -0.2 },
			rgb(0xFF5CB4)
		)
	end
	oval(put, 0, -0.08, 0.74, 0.56, skin)
	oval(put, 0, -0.36, 0.42, 0.26, light)
	face(put, 0.06, 0.32, rgb(0xFFB02E), rgb(0xFF9AD2), true)
end

local COLS, ROWS = 32, 24
local function screen(c: any, az: number, el: number, wide: number, picture: (Put) -> (), frame: Color3)
	local cell = wide / COLS
	local hw, hh = wide / 2, cell * ROWS / 2
	c:Glow(az, el, wide * 1.15, hh * 2.5, frame, 0.5, true)
	local ew, eh = hw + cell * 1.4, hh + cell * 1.4
	c:Shape(az, el, { -ew, -eh, ew, -eh, ew, eh, -ew, eh }, BLACK)
	c:Shape(az, el, { -hw, -hh, hw, -hh, hw, hh, -hw, hh }, frame:Lerp(NIGHT, 0.78))
	for i = 0, 8 do -- rays behind the star, cut off at the edge
		local points = { 0, 0 }
		for _, a in { i * 40, i * 40 + 20 } do
			local x, y = cos(rad(a)), sin(rad(a))
			local far = math.min(hw / math.max(math.abs(x), 1e-6), hh / math.max(math.abs(y), 1e-6))
			table.insert(points, x * far)
			table.insert(points, y * far)
		end
		c:Shape(az, el, points, frame:Lerp(NIGHT, 0.56))
	end
	picture(function(points, colour)
		local list = table.create(#points, 0)
		for i, p in points do
			list[i] = p * hw
		end
		c:Shape(az, el, list, colour)
	end)
	local w = cell * 0.09
	for i = 0, COLS do
		local x = -hw + i * cell
		c:Shape(az, el, { x - w, -hh, x + w, -hh, x + w, hh, x - w, hh }, BLACK, 0.8)
	end
	for i = 0, ROWS do
		local y = -hh + i * cell
		c:Shape(az, el, { -hw, y - w, hw, y - w, hw, y + w, -hw, y + w }, BLACK, 0.8)
	end
	local line = {}
	for _, p in { { -ew, -eh }, { ew, -eh }, { ew, eh }, { -ew, eh }, { -ew, -eh } } do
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
		-- They float: each hangs in two beams of its own. Near the middle of a wall and low: the lid of the sky is half as
		-- sharp, and across its edge the fine grid of a screen would show a cut.
		for i, spot in
			{
				{ 21, 29, 31, kitten },
				{ 100, 26, 20, heart },
				{ 159, 30, 28, kitten },
				{ 202, 29, 31, dragon },
				{ 272, 27, 20, heart },
				{ 337, 30, 28, bunny },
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
				-- On the way home one looks straight into it: calm there, or nobody finds the flyer.
				local calm = 1 - 0.55 * math.clamp((-14 - el) / 26, 0, 1)
				local lean = 24 * sin(rad(az * 4) + el * 0.24 + 1)
				if size < 0.24 then
					c:Oval(az, e, s, s * 1.8, colour:Lerp(WHITE, 0.3), 0.35 + 0.65 * wave, nil, lean)
				else
					c:Glow(az, e, s * 5, s * 6, colour, (0.2 + 0.42 * wave) * calm)
					c:Oval(az, e, s * 0.95, s * 2.9, colour, (0.55 + 0.45 * wave) * calm, nil, lean)
					c:Oval(
						az,
						e,
						s * 0.42,
						s * 2.3,
						colour:Lerp(WHITE, 0.8),
						(0.4 + 0.6 * wave) * calm * calm,
						nil,
						lean
					)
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
