--!native
-- Comic City: the sky is a printed page. Slanted panels with white gutters and black frames, each with a background of its
-- own: rays, dots, speed lines, a bang. In front of them the skyline, three rows of ink and flat colour with dots for shade,
-- and underneath clouds with a drawn line. Everything has an outline; nothing is soft.

local Brushes = require(script.Parent.Parent.Brushes)

local sin, cos, rad, floor, clamp = math.sin, math.cos, math.rad, math.floor, math.clamp

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local INK, PAPER = rgb(0x15122E), rgb(0xFFFBEE)
local RED, CYAN, YELLOW, PINK, BLUE =
	rgb(0xFF3B3F), rgb(0x1BB4FF), rgb(0xFFD21F), rgb(0xFF4FA3), rgb(0x1B5FE0)
local ORANGE, MINT, VIOLET = rgb(0xFF8A1F), rgb(0x3FE0B4), rgb(0x7A4BF0)

-- Letters as strokes, 0 to 1 wide, 0 to 1.4 high.
local LETTERS: { [string]: { { number } } } = {
	P = { { 0, 0, 0, 1.4, 0.55, 1.4, 0.85, 1.22, 0.85, 0.88, 0.55, 0.68, 0, 0.68 } },
	O = { { 0.45, 1.4, 0.1, 1.2, 0, 0.7, 0.1, 0.2, 0.45, 0, 0.8, 0.2, 0.9, 0.7, 0.8, 1.2, 0.45, 1.4 } },
	W = { { 0, 1.4, 0.28, 0, 0.55, 0.95, 0.82, 0, 1.1, 1.4 } },
	Z = { { 0, 1.4, 0.85, 1.4, 0, 0, 0.88, 0 } },
	A = { { 0, 0, 0.45, 1.4, 0.9, 0 }, { 0.18, 0.5, 0.72, 0.5 } },
	B = {
		{ 0, 0, 0, 1.4, 0.5, 1.4, 0.78, 1.22, 0.76, 0.9, 0.5, 0.76, 0, 0.76 },
		{ 0.5, 0.76, 0.86, 0.56, 0.86, 0.2, 0.55, 0, 0, 0 },
	},
	M = { { 0, 0, 0.08, 1.4, 0.52, 0.5, 0.96, 1.4, 1.04, 0 } },
	["!"] = { { 0.12, 1.4, 0.12, 0.5 }, { 0.12, 0.06, 0.12, 0 } },
}
local WIDE: { [string]: number } = { W = 1.1, M = 1.04, ["!"] = 0.24 }

-- A bang: a star with uneven points, one more behind it, and a word on it.
local function bang(
	c: any,
	rng: any,
	az: number,
	el: number,
	size: number,
	word: string,
	one: Color3,
	two: Color3,
	lean: number
)
	local function burst(points: number, out: number, inner: number, colour: Color3)
		local list = {}
		for i = 0, points * 2 - 1 do
			local a = i / points * math.pi + 0.2
			local r = if i % 2 == 0 then out * rng:Float(0.86, 1.14) else inner
			table.insert(list, cos(a) * r * 1.32)
			table.insert(list, sin(a) * r)
		end
		local fat = {}
		for i = 1, #list, 2 do
			local r = math.sqrt(list[i] ^ 2 + list[i + 1] ^ 2)
			fat[i], fat[i + 1] =
				list[i] * (1 + size * 0.045 / r * 1.6), list[i + 1] * (1 + size * 0.045 / r * 1.6)
		end
		c:Shape(az, el, fat, INK, 1, lean)
		c:Shape(az, el, list, colour, 1, lean)
	end
	burst(13, size, size * 0.66, two)
	burst(11, size * 0.76, size * 0.5, one)
	local long = 0
	for i = 1, #word do
		long += (WIDE[string.sub(word, i, i)] or 0.88) + 0.3
	end
	long -= 0.3
	local k = size * 1.16 / math.max(long, 2)
	local ca, sa = cos(rad(lean)), sin(rad(lean))
	for _, layer in { { 0.62, INK, 0.06, -0.08 }, { 0.62, INK, 0, 0 }, { 0.36, PAPER, 0, 0 } } :: { any } do
		local x = -long / 2
		for i = 1, #word do
			local letter = string.sub(word, i, i)
			for _, stroke in LETTERS[letter] do
				local points = {}
				for n = 1, #stroke, 2 do
					local px, py = (x + stroke[n] + layer[3]) * k, (stroke[n + 1] - 0.7 + layer[4]) * k
					local a, e = c:At(az, el, px * ca - py * sa, px * sa + py * ca)
					table.insert(points, a)
					table.insert(points, e)
				end
				c:Line(points, layer[1] * k, layer[2])
			end
			x += (WIDE[letter] or 0.88) + 0.3
		end
	end
end

return {
	Turn = 0,

	Paint = function(c: any, _: any, rng: any)
		c:Sweep({ { -90, rgb(0x2C7BE8) }, { -20, rgb(0x62C4FF) }, { 0, PAPER }, { 90, PAPER } })

		-- Dots in rows, every second row shifted, as print has them. size(az, el) = radius as a share of the step, 0 to 0.7.
		local function dots(
			from: number,
			to: number,
			low: number,
			high: number,
			step: number,
			colour: Color3,
			size: (number, number) -> number
		)
			local row = 0
			for el = low, high, step * 0.86 do
				row += 1
				local wide = step / math.max(cos(rad(el)), 0.12)
				for az = from + (row % 2) * wide / 2, to, wide do
					local r = size(az, el)
					if r > 0.06 then
						c:Disc(az, el, r * step, colour)
					end
				end
			end
		end

		-- ─── The panels ────────────────────────────────────────────────────────────────
		-- { from, till, low, high, slant, kind, one, two }: slant = how far its sides lean, in degrees at the top.
		local PANELS = {
			{ -34, 40, -6, 47, 5, "rays", YELLOW, ORANGE },
			{ 44, 92, -6, 40, -4, "dots", CYAN, BLUE },
			{ 96, 160, -6, 48, 4, "speed", PINK, RED },
			{ 164, 214, -6, 39, -4, "dots", YELLOW, ORANGE },
			{ 218, 280, -6, 46, 4, "rays", CYAN, BLUE },
			{ 284, 322, -6, 41, -4, "dots", MINT, CYAN },
			-- The row above.
			{ -20, 66, 51, 74, 6, "dots", CYAN, BLUE },
			{ 74, 152, 52, 74, -6, "rays", YELLOW, ORANGE },
			{ 160, 246, 43, 74, 6, "dots", PINK, VIOLET },
			{ 254, 332, 50, 74, -6, "speed", YELLOW, ORANGE },
		}
		for _, p in PANELS :: { any } do
			local from, till, low, high, slant, kind, one, two =
				p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8]
			local middle, half = (from + till) / 2, (till - from) / 2
			local mid = (low + high) / 2
			local function inside(az: number, el: number): boolean
				local x = (az - middle + 180) % 360 - 180
				return el > low and el < high and math.abs(x - slant * (el - mid) / (high - low)) < half
			end
			local fx, fy = middle + half * 0.2, low + (high - low) * 0.32 -- where the rays meet
			local count = if kind == "speed" then 70 else 26
			c:Field(low - 0.5, high + 0.5, 0.35, function(az, el)
				if not inside(az, el) then
					return 0, 0, 0, 0
				end
				local out = one
				if kind == "rays" or kind == "speed" then
					local x = ((az - fx + 180) % 360 - 180) * cos(rad((el + fy) / 2))
					local a = math.atan2(el - fy, x) / (2 * math.pi) * count
					local cell = floor(a)
					if kind == "rays" then
						if cell % 2 == 0 then
							out = two
						end
					else
						-- Lines that rush to one spot, each of its own length.
						local own = math.noise(cell * 3.7, 0.5) * 0.5 + 0.5
						local far = math.sqrt(x * x + (el - fy) ^ 2)
						local thin = math.abs(a - cell - 0.5) * 2
						if thin < clamp((far - 8 - own * 14) / 18, 0, 1) * 0.75 then
							out = if cell % 3 == 0 then PAPER else two
						end
					end
				end
				return out.R, out.G, out.B, 1
			end)
			if kind == "dots" then
				dots(from - 6, till + 6, low, high, 1.9, two, function(az, el)
					return if inside(az, el) then 0.62 * clamp((el - low) / (high - low) * 1.15, 0, 1) else 0
				end)
			end
			-- The frame, drawn with a thick pen.
			local line = {}
			for k = 0, 10 do
				table.insert(line, middle - half + slant * (k / 10 - 0.5))
				table.insert(line, low + (high - low) * k / 10)
			end
			for k = 0, 24 do
				table.insert(line, middle - half + slant * 0.5 + half * 2 * k / 24)
				table.insert(line, high)
			end
			for k = 10, 0, -1 do
				table.insert(line, middle + half + slant * (k / 10 - 0.5))
				table.insert(line, low + (high - low) * k / 10)
			end
			for k = 24, 0, -1 do
				table.insert(line, middle - half - slant * 0.5 + half * 2 * k / 24)
				table.insert(line, low)
			end
			c:Line(line, 0.85, INK)
		end
		-- The lid of the sky: one round panel.
		c:Field(75.5, 90, 1, function()
			return YELLOW.R, YELLOW.G, YELLOW.B, 1
		end)
		for i = 0, 11 do
			c:Shape(0, 90, {
				0,
				0,
				14.4 * cos(rad(i * 30)),
				14.4 * sin(rad(i * 30)),
				14.4 * cos(rad(i * 30 + 15)),
				14.4 * sin(rad(i * 30 + 15)),
			}, ORANGE)
		end
		local lid = {}
		for i = 0, 72 do
			table.insert(lid, i * 5)
			table.insert(lid, 75.5)
		end
		c:Line(lid, 0.85, INK)

		-- ─── Bangs ─────────────────────────────────────────────────────────────────────
		bang(c, rng, 68, 29, 10, "POW!", RED, YELLOW, 8)
		bang(c, rng, 189, 28, 9.5, "ZAP!", BLUE, PAPER, -9)
		bang(c, rng, 303, 31, 8.6, "WOW!", VIOLET, YELLOW, 7)
		bang(c, rng, 22, 61, 9, "BAM!", RED, YELLOW, -8)
		bang(c, rng, 204, 58, 11, "ZOOM", ORANGE, PAPER, 8)

		-- ─── The skyline ───────────────────────────────────────────────────────────────
		for row = 1, 3 do
			local count = ({ 40, 26, 16 })[row]
			local tones = ({
				{ rgb(0x8FD4FF), rgb(0x9DC4FF), rgb(0xA8E4F4) },
				{ rgb(0x4A7DF0), rgb(0x7A5BEB), rgb(0x2FA4E8) },
				{ rgb(0x27266B), rgb(0x3A2378), rgb(0x1B3A80) },
			})[row]
			local dot = ({ rgb(0x6FB6F5), rgb(0x2C4FC4), rgb(0x15122E) })[row]
			local light = ({ rgb(0xE9FAFF), rgb(0xFFF0A8), YELLOW })[row]
			for i = 0, count - 1 do
				local az = (i + rng:Float(-0.25, 0.25)) * 360 / count
				local wide = ({ 4.2, 6, 8 })[row] * rng:Float(0.8, 1.25)
				local top = ({ 16, 11, 5.5 })[row] * rng:Float(0.55, 1.35)
				if i % 7 == 0 then
					top *= 1.45
				end
				-- Nobody builds in front of a bang.
				for _, free in { 68, 189, 303 } do
					if math.abs((az - free + 180) % 360 - 180) < 13 then
						top = math.min(top, 15 - row)
					end
				end
				local half, kind = wide / 2, rng:Int(1, 4)
				local shape = if kind == 1
					then { -half, -12, half, -12, half, top, -half, top }
					elseif kind == 2 then {
						-half,
						-12,
						half,
						-12,
						half,
						top - half * 0.7,
						-half * 0.2,
						top,
						-half,
						top - half * 0.2,
					}
					elseif kind == 3 then {
						-half,
						-12,
						half,
						-12,
						half,
						top - half,
						half * 0.62,
						top - half,
						half * 0.62,
						top - half * 0.4,
						half * 0.2,
						top - half * 0.4,
						0,
						top + half * 0.6,
						-half * 0.2,
						top - half * 0.4,
						-half * 0.62,
						top - half * 0.4,
						-half * 0.62,
						top - half,
						-half,
						top - half,
					}
					else {
						-half,
						-12,
						half,
						-12,
						half,
						top - 1,
						half * 0.7,
						top,
						-half * 0.7,
						top,
						-half,
						top - 1,
					}
				local pen = 0.2 + 0.12 * row
				local round = {}
				for k = 3, #shape - 1, 2 do
					local a, e = c:At(az, 0, shape[k], shape[k + 1])
					table.insert(round, a)
					table.insert(round, e)
				end
				local a, e = c:At(az, 0, shape[1], shape[2])
				table.insert(round, a)
				table.insert(round, e)
				c:Shape(az, 0, shape, tones[i % #tones + 1])
				-- One side of it in the shade: dots, the larger the nearer to the edge.
				local step = 0.62 + 0.16 * row
				local reach = top - half * (if kind == 3 then 1.05 elseif kind == 2 then 0.75 else 0.25)
				local line = 0
				for y = -10, reach - step * 0.6, step * 0.86 do
					line += 1
					for x = (line % 2) * step / 2, half - step * 0.45, step do
						c:Disc(az + x, y, step * 0.56 * (x / half) ^ 0.7, dot)
					end
				end
				-- Windows, as if with a stamp.
				local w = 0.42 + row * 0.14
				for y = -6, reach - w * 2, w * 3.4 do
					for x = -half + w * 1.7, -half * 0.05, w * 2.6 do
						if rng:Float(0, 1) < 0.72 then
							c:Shape(az + x, y, { -w * 0.6, -w, w * 0.6, -w, w * 0.6, w, -w * 0.6, w }, light)
						end
					end
				end
				c:Line(round, pen, INK)
			end
		end

		-- ─── Underneath: clouds with a pen line, as far as one can see ───────────────────
		c:Ridge({
			top = Brushes.bank(rng, 40, -7, -2.5),
			low = -90,
			colour = INK,
			below = INK,
			fade = 1,
		})
		c:Ridge({
			top = Brushes.bank(rng, 40, -8, -3.6),
			low = -90,
			colour = PAPER,
			below = rgb(0x8FD8FF),
			fade = 60,
		})
		dots(0, 360, -86, -16, 2.1, rgb(0x57BDF5), function(_, el)
			return 0.6 * clamp((-el - 14) / 60, 0, 1)
		end)
		local el, size = -13, 5
		while el > -80 do
			local count = floor(360 * cos(rad(el)) / (size * 2.5))
			for i = 0, count - 1 do
				Brushes.cloud(
					c,
					(i + rng:Float(-0.3, 0.3)) * 360 / math.max(count, 1),
					el + rng:Float(-0.35, 0.35) * size,
					size * rng:Float(0.8, 1.3),
					Brushes.puffs(rng, rng:Int(4, 6)),
					{ body = PAPER, shade = rgb(0xBFE8FF), ink = INK, line = 0.16 + size * 0.022 }
				)
			end
			el -= size * 1.5
			size *= 1.32
		end
	end,
}
