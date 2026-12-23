--!native
--!optimize 2
--[[
	Signs: what the eight sky rules of the Deep Sky paint over the sky of the world whose art a zone borrows. First the
	whole picture is pulled into the colours of the rule, then comes the one thing by which a child knows the rule.

		Signs[rule].Tones    three colours, dark to light, that the art is pulled into, and by how much
		Signs[rule].Paint(canvas, look, rng)

	  night     eyes in the dark, and a moon in a nightcap
	  mirror    a still lake to all sides; what stands on it looks different in the water
	  thick     honey runs down from above, bees dive in bubbles
	  storm     towers of cloud that blow with full cheeks, and lightning
	  endless   arrows and lines that all run to one white hole overhead
	  twins     one half warm, one half cold, and everything there twice
	  planet    a ball of a planet under the feet, others around it with houses on all sides
	  tide      waves up to half the sky, all rolling one way, under a moon that pulls
]]

local Brushes = require(script.Parent.Brushes)

local sin, cos, rad, floor, min, max, clamp =
	math.sin, math.cos, math.rad, math.floor, math.min, math.max, math.clamp
local readu8, writeu8 = buffer.readu8, buffer.writeu8

local WHITE = Color3.new(1, 1, 1)

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

-- Every pixel by its lightness into a row of three colours, `share` of the way.
local function tone(c: any, dark: Color3, middle: Color3, light: Color3, share: number)
	local px = c:Pixels()
	local reds, greens, blues = table.create(256, 0), table.create(256, 0), table.create(256, 0)
	for i = 0, 255 do
		local u = i / 255
		local colour = if u < 0.5 then dark:Lerp(middle, u * 2) else middle:Lerp(light, u * 2 - 1)
		reds[i + 1], greens[i + 1], blues[i + 1] = colour.R * 255, colour.G * 255, colour.B * 255
	end
	local keep = 1 - share
	for y = 0, c.Tall - 1 do
		for at = y * c.Wide * 4, (y + 1) * c.Wide * 4 - 4, 4 do
			local r, g, b = readu8(px, at), readu8(px, at + 1), readu8(px, at + 2)
			local i = floor(r * 0.3 + g * 0.55 + b * 0.15) + 1
			writeu8(px, at, floor(r * keep + reds[i] * share + 0.5))
			writeu8(px, at + 1, floor(g * keep + greens[i] * share + 0.5))
			writeu8(px, at + 2, floor(b * keep + blues[i] * share + 0.5))
		end
		if y % 6 == 0 then
			c.Pause()
		end
	end
end

-- A closed outline from a function of the angle.
local function round(count: number, fn: (number) -> (number, number)): { number }
	local list = {}
	for i = 0, count - 1 do
		local x, y = fn(i / count * 2 * math.pi)
		table.insert(list, x)
		table.insert(list, y)
	end
	return list
end

local function line(
	c: any,
	az: number,
	el: number,
	points: { number },
	width: number,
	colour: Color3,
	alpha: number?
)
	local list = {}
	for i = 1, #points, 2 do
		local a, e = c:At(az, el, points[i], points[i + 1])
		table.insert(list, a)
		table.insert(list, e)
	end
	c:Line(list, width, colour, alpha)
end

local function dot(
	c: any,
	az: number,
	el: number,
	x: number,
	y: number,
	r: number,
	colour: Color3,
	alpha: number?
)
	local a, e = c:At(az, el, x, y)
	c:Disc(a, e, r, colour, alpha)
end

-- What stands straight overhead, where outlines cannot go: fn gets degrees from the top, y towards azimuth 0.
local function overhead(
	c: any,
	reach: number,
	fn: (number, number, number) -> (number, number, number, number)
)
	c:Field(90 - reach, 90, 0.5, function(az, el)
		local far, way = 90 - el, rad(az)
		return fn(sin(way) * far, cos(way) * far, far)
	end)
end

-- A small round face: two eyes and a mouth. mood: smile, sleep, kiss, oh
local function face(c: any, az: number, el: number, size: number, ink: Color3, mood: string, turn: number?)
	local t = (turn or 0) * size
	for side = -1, 1, 2 do
		local x = side * size * 0.36 + t
		if mood == "sleep" then
			line(c, az, el, {
				x - size * 0.15,
				size * 0.1,
				x - size * 0.06,
				size * 0.02,
				x + size * 0.06,
				size * 0.02,
				x + size * 0.15,
				size * 0.1,
			}, size * 0.07, ink)
		else
			dot(c, az, el, x, size * 0.12, size * 0.125, ink)
			dot(c, az, el, x - size * 0.04, size * 0.165, size * 0.045, WHITE)
		end
		dot(c, az, el, x + side * size * 0.17, -size * 0.12, size * 0.11, rgb(0xFF6F8E), 0.5)
	end
	if mood == "smile" or mood == "sleep" then
		local points = {}
		for i = 0, 8 do
			local a = rad(210 + i * 15)
			table.insert(points, t + cos(a) * size * 0.2)
			table.insert(points, sin(a) * size * 0.17 - size * 0.05)
		end
		line(c, az, el, points, size * 0.07, ink)
	else
		dot(c, az, el, t, -size * 0.2, size * (if mood == "oh" then 0.13 else 0.08), ink)
	end
end

local Signs: { [string]: any } = {}

-- ─── Night Sky ───────────────────────────────────────────────────────────────────

Signs.night = {
	Tones = { rgb(0x010207), rgb(0x0B1230), rgb(0x2C4378), 0.82 },
	Paint = function(c: any, _look: any, rng: any)
		-- The dark comes up from below.
		c:Field(-90, 24, 2, function(_, el)
			return 0.004, 0.006, 0.02, clamp((24 - el) / 60, 0, 1) * 0.9
		end)

		-- The moon has gone to bed.
		local az, el, size = 52, 36, 9
		c:Glow(az, el, 30, 26, rgb(0x5C74C9), 0.34)
		c:Disc(az, el, size, rgb(0xFFE9AE))
		dot(c, az, el, size * 0.34, size * 0.16, size * 0.86, rgb(0x0B1230))
		line(c, az, el, { -6.6, 0.4, -5.6, -0.3, -4.4, 0 }, 0.5, rgb(0x5A4326))
		line(c, az, el, { -6.2, -3, -5.3, -3.5, -4.5, -3.2 }, 0.5, rgb(0x5A4326))
		dot(c, az, el, -6.3, -1.7, 0.9, rgb(0xFF9A7A), 0.7)
		local cap =
			{ -8.6, 3.2, -5.5, 8.6, 1, 13, 8, 10, 11, 4, 9.6, 3.6, 6.4, 7.4, 2.4, 8, -1.4, 5.6, -3.2, 3.4 }
		c:Shape(az, el, cap, rgb(0x7C5CE0))
		line(c, az, el, { -4.6, 7.8, -1.2, 4.6 }, 1.1, rgb(0xB9A6FF))
		line(c, az, el, { 0.6, 11.8, 2.2, 7.8 }, 1.1, rgb(0xB9A6FF))
		line(c, az, el, { -8.6, 3, -3, 3 }, 1.7, rgb(0xF3ECFF))
		dot(c, az, el, 10.6, 2.6, 1.7, rgb(0xF3ECFF))
		for i = 1, 3 do
			local s, x, y = 0.8 + i * 0.45, -9 - i * 3.6, 2 + i * 3.4
			line(
				c,
				az,
				el,
				{ x - s, y + s, x + s, y + s, x - s, y - s, x + s, y - s },
				0.36,
				rgb(0xC9D4FF),
				0.9
			)
		end

		-- Who is awake: pairs of eyes, most of them small and far away, one very large.
		local glow = { rgb(0xFFD65C), rgb(0x9CFFB4), rgb(0xFF9BC4), rgb(0x8FE3FF), rgb(0xFFF3C0) }
		local function pair(a: number, e: number, r: number, colour: Color3, how: number)
			c:Glow(a, e, r * 5.5, r * 3.6, colour, 0.22)
			for side = -1, 1, 2 do
				local x, y = c:At(a, e, side * r * 1.5, 0)
				if how == 2 and side == 1 then -- winks
					line(c, x, y, { -r, 0, 0, -r * 0.35, r, 0 }, r * 0.36, colour)
				else
					c:Oval(x, y, r, r * (if how == 1 then 0.62 else 1.1), colour)
					c:Oval(x, y, r * 0.3, r * (if how == 1 then 0.6 else 0.95), rgb(0x05060F))
					dot(c, x, y, -r * 0.34, r * 0.4, r * 0.17, WHITE)
				end
			end
		end
		for i = 1, 30 do
			local e = rng:Float(-30, 26)
			pair(i * 12 + rng:Float(-4, 4), e, rng:Float(0.7, 2.1), glow[rng:Int(1, 5)], rng:Int(1, 5))
		end
		pair(214, 14, 5.4, glow[1], 3)
		pair(318, -14, 3.4, glow[4], 1)
		pair(118, 56, 3.8, glow[2], 3)
		pair(288, 62, 2.6, glow[3], 2)
		pair(4, 66, 1.8, glow[5], 4)

		-- Fireflies.
		for _ = 1, 70 do
			local a, e = rng:Float(0, 360), rng:Float(-50, 40)
			c:Glow(a, e, 1.5, 1.5, rgb(0xFFE27A), 0.6)
			c:Disc(a, e, 0.2, rgb(0xFFF9D8))
		end
	end,
}

-- ─── Upside Down ─────────────────────────────────────────────────────────────────

-- Whoever stands on the water, and what the water says about it.
-- Corners made round: three points between every two.
local function soft(points: { number }): { number }
	local list, count = {}, #points // 2
	local function at(i: number, k: number): number
		return points[(i % count) * 2 + k]
	end
	for i = 0, count - 1 do
		for step = 0, 3 do
			local f = step / 4
			for k = 1, 2 do
				local a, p, q, z = at(i - 1, k), at(i, k), at(i + 1, k), at(i + 2, k)
				table.insert(
					list,
					p
						+ f
							* ((q - a) / 2 + f * (a - p * 2.5 + q * 2 - z / 2 + f * ((z - a) / 2 + (p - q) * 1.5)))
				)
			end
		end
	end
	return list
end

local DUCK = soft({
	-7,
	1,
	-5,
	4,
	-1,
	4.2,
	1.4,
	5.4,
	1.2,
	8.4,
	2.8,
	10.6,
	5.2,
	10.6,
	6.7,
	8.6,
	6.4,
	6,
	5.4,
	4.6,
	6.4,
	2.6,
	5.4,
	0,
	-4.6,
	0,
})
local SWAN = soft({
	-9,
	5.4,
	-6.4,
	7.2,
	-2,
	6.4,
	1.6,
	5.6,
	4.4,
	7.4,
	4.2,
	11.6,
	2.4,
	15.6,
	3.6,
	19.2,
	6.4,
	20.2,
	8.6,
	18.6,
	8.2,
	16.8,
	6.2,
	17,
	5.6,
	15.4,
	7.4,
	11.2,
	7.4,
	5,
	5.6,
	1,
	3,
	0,
	-5,
	0,
})

local function flipped(points: { number }): { number }
	local list = {}
	for i = #points - 1, 1, -2 do
		table.insert(list, points[i])
		table.insert(list, -points[i + 1])
	end
	return list
end

Signs.mirror = {
	Tones = { rgb(0x3A1F78), rgb(0xB98BEA), rgb(0xFFF2FA), 0.62 },
	Paint = function(c: any, _look: any, rng: any)
		-- Everything above the line once more below it, darker, bluer and with a ripple.
		local px, wide, tall = c:Pixels(), c.Wide, c.Tall
		local half = tall // 2
		for y = half, tall - 1 do
			local deep = (y - half) / half
			local shift = floor(sin(deep * 160 + sin(deep * 31) * 3) * (0.4 + deep * 5) * c.Unit * 0.35) * 4
			local from = (tall - 1 - y) * wide * 4
			for x = 0, wide - 1 do
				local at = (y * wide + x) * 4
				local source = from + (x * 4 + shift) % (wide * 4)
				writeu8(px, at, floor(readu8(px, source) * 0.36 + 10))
				writeu8(px, at + 1, floor(readu8(px, source + 1) * 0.62 + 34))
				writeu8(px, at + 2, floor(readu8(px, source + 2) * 0.72 + 58))
			end
			if y % 6 == 0 then
				c.Pause()
			end
		end
		-- The line itself, and light on the water.
		c:Field(-5, 5, 0.6, function(_, el)
			local a = math.exp(-(el / 1.5) ^ 2)
			return 1, 0.98, 1, a * 0.95
		end)
		for i = 1, 130 do
			local el = -rng:Float(0.02, 1) ^ 1.7 * 60 - 1
			local long = rng:Float(2, 7) * (1 - el / 40)
			local a = rng:Float(0, 360)
			c:Oval(a, el, long, 0.13 - el * 0.006, WHITE, rng:Float(0.2, 0.55))
			if i % 26 == 0 then
				c:Shape(a, el, Brushes.star(4, 2.6, 0.3), WHITE)
			end
		end

		-- Overhead there is water too, and somebody who looks down through it.
		overhead(c, 34, function(x, y, far)
			local wave = sin(far * 1.05 - 0.6)
			local ring = clamp(wave * 3 - 1.7, 0, 1) * clamp((34 - far) / 14, 0, 1)
			local fish = clamp((1 - (x / 7) ^ 2 - (y / 3.6) ^ 2) * 5, 0, 1)
			local tail = if x > 5.4 and x < 11 and math.abs(y) < (x - 5) * 0.62 then 1 else 0
			local body = max(fish, tail)
			if body > 0 then
				local eye = (x + 4) ^ 2 + (y - 0.9) ^ 2
				if eye < 0.8 then
					return 0.16, 0.1, 0.3, 1
				end
				local scale = 0.12 * sin(x * 2.2) * sin(y * 2.6)
				return 1, 0.52 + scale, 0.24 + scale, body * 0.92
			end
			return 0.8, 0.86, 1, max(ring * 0.7, clamp((18 - far) / 18, 0, 1) * 0.25)
		end)

		-- A duck looks into the water and sees a swan. A cat sees a tiger.
		for _, at in { { 24, 1.35 }, { 204, 1 } } do
			local az, size = at[1], at[2]
			c:Shape(az, 0, DUCK, rgb(0xFFD23F), 1, 0, size)
			c:Shape(az, 0, { 6.2, 8.8, 9.6, 8, 6.2, 7.4 }, rgb(0xFF7A3D), 1, 0, size)
			c:Shape(az, 0, { -3.8, 3, -0.6, 3.4, 1.6, 2, -1, 0.9 }, rgb(0xF2A81E), 1, 0, size)
			dot(c, az, 0, 4.6 * size, 8.8 * size, 0.5 * size, rgb(0x2A1C4A))
			c:Shape(az, 0, flipped(SWAN), WHITE, 0.94, 0, size)
			c:Shape(az, 0, { 8, -18.6, 11.2, -17.4, 8.2, -17 }, rgb(0xFF7A3D), 1, 0, size)
			c:Shape(az, 0, { -7, -5, -2.4, -5.4, 2.4, -3.6, -2, -1.8 }, rgb(0xD9D2F5), 1, 0, size)
			dot(c, az, 0, 6.4 * size, -18.6 * size, 0.42 * size, rgb(0x2A1C4A))
		end
		for _, az in { 112, 296 } do
			for _, up in { 1, -1 } do
				local ink = rgb(0x2A1C4A)
				local fur = if up == 1 then rgb(0xF7F0FF) else rgb(0xFF9A3D)
				c:Oval(az, up * 6.3, 9.6, 7.2, fur)
				for side = -1, 1, 2 do
					local a, e = c:At(az, up * 10.5, side * 6, 0)
					c:Shape(a, e, { -2.9, 0, side * 1.1, up * 6, 2.9, 0 }, fur)
					local x, y = c:At(az, up * 7.5, side * 3.6, 0)
					c:Oval(x, y, 1.05, 1.4, ink)
					dot(c, x, y, -0.35, up * 0.5, 0.36, WHITE)
					line(c, az, up * 5.1, { side * 4.5, 0, side * 11.1, up }, 0.3, ink)
					if up == -1 then
						line(c, az, -6.6, { side * 9, 0, side * 6.3, 0.3 }, 0.9, ink)
						line(c, az, -9.3, { side * 8.4, 0, side * 6, 0.3 }, 0.9, ink)
					end
				end
				if up == -1 then
					for k = -1, 1 do
						line(c, az, -10.5, { k * 2.1, 0, k * 1.8, -2.5 }, 0.9, ink)
					end
				end
				line(c, az, up * 5, { -1.5, -up * 0.6, 0, 0.4 * up, 1.5, -up * 0.6 }, 0.4, ink)
			end
		end
	end,
}

-- ─── Heavy Air ───────────────────────────────────────────────────────────────────

Signs.thick = {
	Tones = { rgb(0x8A3405), rgb(0xF59A16), rgb(0xFFEBA0), 0.74 },
	Paint = function(c: any, _look: any, rng: any)
		-- Light that sinks into it.
		c:Glow(150, 34, 60, 44, rgb(0xFFF3B8), 0.55)
		c:Field(-90, 10, 2, function(_, el)
			return 0.42, 0.13, 0, clamp((6 - el) / 80, 0, 1) * 0.85
		end)

		-- Three curtains of honey, the nearest last.
		for pass = 1, 3 do
			local drops = {}
			local count = 10 + pass * 3
			for i = 1, count do
				table.insert(drops, {
					az = (i + rng:Float(-0.35, 0.35)) * 360 / count,
					wide = rng:Float(3, 5.5) + pass * 0.7,
					low = rng:Float(6, 40) + (3 - pass) * 9,
				})
			end
			local rest = 56 - pass * 3 + 8
			local function edge(az: number): number
				local low = rest + 3 * sin(rad(az * 3 + pass * 50))
				for _, drop in drops do
					local d = (az - drop.az + 180) % 360 - 180
					local reach = drop.wide * 2.6
					if math.abs(d) < reach then
						local u = math.abs(d) / drop.wide
						-- A round end below, a wide soft foot above.
						if u < 1 then
							low = min(low, drop.low + drop.wide * 0.9 * (1 - math.sqrt(1 - u * u)))
						else
							local k = (u - 1) / 1.6
							low = min(low, rest - (rest - drop.low - drop.wide * 0.9) * (1 - k) ^ 5)
						end
					end
				end
				return low
			end
			local body = rgb(0xE07C08):Lerp(rgb(0xFFB62E), pass / 3)
			c:Ridge({
				top = edge,
				low = 90,
				hang = true,
				colour = body:Lerp(rgb(0xFFF0A0), 0.35),
				below = body:Lerp(rgb(0xA84A00), 0.25),
				fade = 7,
				line = 0.35,
				ink = rgb(0xB04E00),
				alpha = 0.62 + pass * 0.12,
			})
			for _, drop in drops do
				local low = drop.low + drop.wide * 0.9
				line(
					c,
					drop.az - drop.wide * 0.45,
					low,
					{ 0, 0, 0, (rest - low) * 0.55 },
					drop.wide * 0.2,
					rgb(0xFFFBE0),
					0.75
				)
				dot(c, drop.az - drop.wide * 0.4, low, 0, -1.6, drop.wide * 0.12, rgb(0xFFFBE0), 0.8)
			end
		end

		-- Where it all comes from: the spoon somebody holds over the world.
		overhead(c, 24, function(_, _, far)
			local groove = sin(far * 1.5)
			local wood = 0.72 + 0.28 * groove
			if far < 3.2 then
				return 0.42, 0.2, 0.06, 1
			end
			return 0.86 * wood,
				0.5 * wood,
				0.2 * wood,
				clamp((22 - far) * 0.9, 0, 1) * (if groove < -0.4 then 0.75 else 1)
		end)

		-- Slow bubbles.
		local function bubble(az: number, el: number, r: number)
			c:Disc(az, el, r, rgb(0xFFF6CC), 0.26)
			c:Arc(az, el, r * 0.95, r * 0.1, 0, 360, rgb(0xFFF8DA), 0.85)
			c:Arc(az, el, r * 0.7, r * 0.15, 105, 165, WHITE, 0.95)
			dot(c, az, el, r * 0.45, -r * 0.5, r * 0.09, WHITE, 0.9)
		end
		for _ = 1, 60 do
			local el = rng:Float(-60, 34)
			bubble(rng:Float(0, 360), el, rng:Float(0.5, 2) * (1 + max(0, -el) / 40))
		end
		-- Bees with an air bubble around the head: they have to dive here.
		for i = 1, 7 do
			local az, el, s = i * 51 + rng:Float(-9, 9), rng:Float(-12, 24), rng:Float(1.5, 2.7)
			local way = if i % 2 == 0 then 1 else -1
			for k = -1, 1, 2 do
				local a, e = c:At(az, el, k * s * 0.35 - way * s * 0.2, s * 1.05)
				c:Oval(a, e, s * 0.42, s * 0.75, WHITE, 0.7, 0, k * -24)
			end
			c:Oval(az, el, s * 1.35, s * 0.95, rgb(0x3A1A00))
			c:Oval(az, el, s * 1.22, s * 0.83, rgb(0xFFD93B))
			for k = -1, 1 do
				line(
					c,
					az,
					el,
					{ k * s * 0.5 - way * s * 0.25, s * 0.66, k * s * 0.5 - way * s * 0.25, -s * 0.66 },
					s * 0.22,
					rgb(0x3A1A00)
				)
			end
			local a, e = c:At(az, el, way * s * 1.25, s * 0.2)
			c:Disc(a, e, s * 0.74, rgb(0x3A1A00))
			c:Disc(a, e, s * 0.64, rgb(0xFFE36B))
			for k = -1, 1, 2 do
				dot(c, a, e, k * s * 0.24 + way * s * 0.1, s * 0.08, s * 0.13, rgb(0x3A1A00))
				dot(c, a, e, k * s * 0.24 + way * s * 0.06, s * 0.13, s * 0.045, WHITE)
			end
			dot(c, a, e, way * s * 0.1, -s * 0.25, s * 0.09, rgb(0x3A1A00))
			bubble(a, e, s * 1.15)
		end
	end,
}

-- ─── Storm Season ────────────────────────────────────────────────────────────────

local function bolt(c: any, rng: any, az: number, from: number, to: number, wide: number)
	local x, points = 0, { 0, 0 }
	local steps = 9
	local down = from - to
	for i = 1, steps do
		x += rng:Float(-1, 1) * down * 0.09 + (if i % 2 == 0 then 1 else -1) * down * 0.05
		table.insert(points, x)
		table.insert(points, -down * i / steps)
		if i > 2 and i < 8 and rng:Chance(0.6) then
			local side = if rng:Chance(0.5) then 1 else -1
			local a, b = x, -down * i / steps
			local twig = { a, b }
			for _ = 1, 3 do
				a += side * rng:Float(1, 3)
				b -= rng:Float(1.4, 3.4)
				table.insert(twig, a)
				table.insert(twig, b)
			end
			line(c, az, from, twig, wide * 0.42, rgb(0xFFF6B0), 0.95)
		end
	end
	line(c, az, from, points, wide * 5, rgb(0xB79BFF), 0.2)
	line(c, az, from, points, wide * 2.4, rgb(0xFFE24A), 0.75)
	line(c, az, from, points, wide, WHITE)
end

Signs.storm = {
	Tones = { rgb(0x0E0D26), rgb(0x47417A), rgb(0xB9A9DA), 0.86 },
	Paint = function(c: any, _look: any, rng: any)
		-- A strip of sick yellow light under the lid of cloud.
		c:Field(-30, 30, 1.5, function(az, el)
			local a = math.exp(-((el - 1 - 2 * sin(rad(az * 2))) / 7) ^ 2)
			return 0.98, 0.86, 0.36, a * 0.75
		end)
		c:Ridge({
			top = Brushes.bank(rng, 22, 62, 40),
			low = 90,
			hang = true,
			colour = rgb(0x6A5F9C),
			below = rgb(0x17142F),
			fade = 14,
		})
		c:Ridge({
			top = Brushes.bank(rng, 16, 72, 52),
			low = 90,
			hang = true,
			colour = rgb(0x4B4379),
			below = rgb(0x0C0B1E),
			fade = 16,
		})
		Brushes.sea(c, rng, -12, rgb(0x7A6FA8), rgb(0x221E45))
		-- The eye of the storm. It is an eye.
		overhead(c, 20, function(x, y, far)
			local lid = 9.5 - (x / 17) ^ 2 * 9.5 -- half as high as it is wide
			local inside = clamp((lid - math.abs(y)) * 1.2, 0, 1)
			if inside <= 0 then
				return 0.04, 0.03, 0.1, clamp((lid + 2.4 - math.abs(y)) * 0.8, 0, 1)
			end
			local spark = (x + 2.6) ^ 2 + (y - 2.8) ^ 2
			if spark < 2.4 then
				return 1, 1, 1, 1
			elseif far < 3.6 then
				return 0.06, 0.04, 0.12, 1
			elseif far < 7.8 then
				local ray = 0.12 * sin(math.atan2(y, x) * 14)
				return 1, 0.8 + ray, 0.22 + ray, 1
			end
			return 0.9, 0.86, 1, inside
		end)

		-- Big ones with full cheeks: they blow all this.
		local style = {
			body = rgb(0x5D548E),
			shade = rgb(0x2B264F),
			light = rgb(0x8B80BC),
			ink = rgb(0x14112B),
			line = 0.5,
		}
		for i = 1, 4 do
			local az, el, wide = i * 90 - 52 + rng:Float(-8, 8), 13 + (i % 2) * 6, 15 + (i % 2) * 3
			local way = if i % 2 == 0 then 1 else -1
			bolt(c, rng, az - way * wide * 0.5, el, -26, 0.75)
			bolt(c, rng, az + way * wide * 0.2, el, -20, 0.5)
			Brushes.cloud(c, az, el, wide, Brushes.puffs(rng, 6), style)
			local a, e = c:At(az, el, way * wide * 0.32, wide * 0.24)
			local s = wide * 0.24
			for side = -1, 1, 2 do
				c:Glow(a + side * s * 0.95, e - s * 0.4, s * 0.8, s * 0.7, rgb(0xFF8FB0), 0.6)
				dot(c, a, e, side * s * 0.55, s * 0.2, s * 0.24, rgb(0xFFF3B0))
				dot(c, a, e, side * s * 0.55 + way * s * 0.08, s * 0.16, s * 0.12, rgb(0x14112B))
				line(
					c,
					a,
					e,
					{ side * s * 0.95, s * 0.72, side * s * 0.25, s * 0.45 },
					s * 0.13,
					rgb(0x14112B)
				)
			end
			dot(c, a, e, way * s * 0.25, -s * 0.55, s * 0.26, rgb(0x14112B))
			dot(c, a, e, way * s * 0.25, -s * 0.55, s * 0.13, rgb(0x6A3557))
			for k = -1, 1 do -- its breath
				local points = {}
				for q = 0, 12 do
					table.insert(points, way * (s * 0.8 + q * wide * 0.07))
					table.insert(points, -s * 0.55 + k * s * (0.25 + q * 0.07) + sin(q * 0.9 + k) * s * 0.12)
				end
				line(c, a, e, points, 0.5, rgb(0xD9D0F5), 0.75)
			end
		end
		bolt(c, rng, 6, 44, -8, 0.9)
		bolt(c, rng, 186, 48, -12, 1)
		for _ = 1, 520 do
			local az, el, long = rng:Float(0, 360), rng:Float(-60, 40), rng:Float(1.4, 3.8)
			line(c, az, el, { 0, 0, -long * 0.34, -long }, 0.13, rgb(0xCFE0FF), rng:Float(0.2, 0.55))
		end
	end,
}

-- ─── No Ceiling ──────────────────────────────────────────────────────────────────

Signs.endless = {
	Tones = { rgb(0x2A0A5E), rgb(0xE0338F), rgb(0xFFD9A8), 0.8 },
	Paint = function(c: any, _look: any, rng: any)
		-- Rings that grow narrower, up to a white hole.
		c:Field(-20, 90, 1, function(_, el)
			local u = clamp((el + 10) / 100, 0, 1)
			local ring = (sin(u ^ 2.4 * 46) + 1) / 2
			local light = u ^ 3
			return 0.95 - 0.55 * ring * (1 - light) + light * 0.1,
				0.2 + 0.72 * light + 0.12 * ring,
				0.72 + 0.28 * light,
				0.25 + 0.7 * u
		end)
		c:Field(62, 90, 1, function(_, el)
			return 1, 1, 0.94, clamp((el - 66) / 12, 0, 1)
		end)
		-- Everything runs there.
		local tints = { WHITE, rgb(0xFFE36B), rgb(0x7DF0FF), rgb(0xFFB1E4) }
		for _ = 1, 300 do
			local az, el = rng:Float(0, 360), rng:Float(-55, 66)
			local long = rng:Float(4, 20)
			c:Line(
				{ az, el, az, min(el + long, 80) },
				rng:Float(0.1, 0.42),
				tints[rng:Int(1, 4)],
				rng:Float(0.35, 0.9)
			)
			if el + long < 70 then
				c:Disc(az, el + long, 0.42, WHITE)
			end
		end
		-- Arrows, larger below: as on a road.
		for column = 0, 5 do
			for row = 0, 5 do
				local el = -14 + row * 13 + (column % 2) * 6
				local s = 7.4 - row * 0.85
				if el < 62 then
					local arrow =
						{ -s, -s * 0.5, 0, s * 0.55, s, -s * 0.5, s, s * 0.05, 0, s * 1.1, -s, s * 0.05 }
					c:Shape(column * 60 + 20, el - 0.5, arrow, rgb(0x5A0E6E), 0.55, 0, 1.12)
					c:Shape(column * 60 + 20, el, arrow, if row % 2 == 0 then rgb(0xFFF06B) else WHITE, 0.95)
				end
			end
		end
		-- One who has been climbing for a very long time.
		local az, el = 170, 30
		c:Oval(az, el, 2.9, 2.2, rgb(0x2A0A5E))
		c:Oval(az, el, 2.6, 1.9, rgb(0x9CFF8A))
		for i = 0, 5 do
			c:Oval(az - 4 + i * 0.4, el - 2.4 - i * 1.5, 0.9, 0.9, rgb(0x9CFF8A):Lerp(rgb(0x2FA36B), i / 5))
		end
		face(c, az, el, 2.6, rgb(0x2A0A5E), "oh")
	end,
}

-- ─── Twin Planks ─────────────────────────────────────────────────────────────────

Signs.twins = {
	Tones = { rgb(0x161433), rgb(0x8C86B4), rgb(0xFFFFFF), 0.9 },
	Paint = function(c: any, _look: any, rng: any)
		-- One quarter of it, four times, each the mirror of the next; then warm, cold, warm, cold.
		local px, wide, tall = c:Pixels(), c.Wide, c.Tall
		local quarter = wide // 4
		for y = 0, tall - 1 do
			local row = y * wide
			for x = 0, quarter - 1 do
				local v = readu8(px, (row + x) * 4 + 1) / 255
				local warmR, warmG, warmB =
					floor(70 + 185 * v ^ 0.6), floor(22 + 190 * v ^ 1.3), floor(74 + 110 * v ^ 1.1)
				local coldR, coldG, coldB =
					floor(6 + 170 * v ^ 1.9), floor(48 + 200 * v ^ 0.9), floor(92 + 163 * v ^ 0.65)
				for half = 0, 1 do
					local to = (row + half * 2 * quarter + x) * 4
					writeu8(px, to, warmR)
					writeu8(px, to + 1, warmG)
					writeu8(px, to + 2, warmB)
					to = (row + (half + 1) * 2 * quarter - 1 - x) * 4
					writeu8(px, to, coldR)
					writeu8(px, to + 1, coldG)
					writeu8(px, to + 2, coldB)
				end
			end
			if y % 6 == 0 then
				c.Pause()
			end
		end
		-- Where they meet the seam glows.
		c:Field(-88, 88, 1, function(az, el)
			local d = ((az + 45) % 90 - 45) * cos(rad(el))
			return 1, 0.96, 0.8, math.exp(-(d / 1.6) ^ 2) * 0.85 * clamp((88 - math.abs(el)) / 20, 0, 1)
		end)
		for seam = 0, 270, 90 do
			for i = 1, 22 do
				c:Shape(seam + rng:Float(-2, 2), -58 + i * 5, Brushes.star(4, rng:Float(0.8, 2), 0.2), WHITE)
			end
		end

		local warm, cold = rgb(0xFF8A6B), rgb(0x5CD8E8)
		local ink = rgb(0x2A1C4A)
		-- Two moons, cheek to cheek on every seam.
		for _, at in
			{ { 0, 30, 9, "smile" }, { 90, 40, 8, "sleep" }, { 180, 22, 8, "kiss" }, { 270, 34, 9, "oh" } } :: { any }
		do
			local az, el, r = at[1], at[2], at[3]
			c:Glow(az, el, r * 3.4, r * 2.6, rgb(0xFFF3C8), 0.6)
			for side = -1, 1, 2 do
				local a, e = c:At(az, el, side * r * 0.94, 0)
				local colour = if (side == 1) == (az % 180 == 0) then warm else cold
				c:Disc(a, e, r * 1.04, ink)
				c:Disc(a, e, r * 0.98, colour)
				dot(c, a, e, -r * 0.16, r * 0.2, r * 0.7, colour:Lerp(WHITE, 0.4))
				face(c, a, e, r, ink, at[4], side * -0.2)
			end
		end
		-- And everybody else in pairs, one the other way round.
		local shoal = {
			{ 26, 4, 3.6 },
			{ 34, 52, 4.4 },
			{ 24, -24, 4.4 },
			{ 62, 14, 4 },
			{ 14, 58, 3 },
			{ 40, -44, 4.6 },
		}
		for index, at in shoal do
			for turn = 0, 3 do
				if (index + turn // 2) % 3 == 0 then
					continue
				end
				local side = if turn % 2 == 0 then 1 else -1
				local az, el, r = turn // 2 * 180 + side * at[1], at[2], at[3]
				local colour = if side == 1 then warm else cold
				local fish = round(20, function(a)
					return cos(a) * r * 1.3, sin(a) * r * 0.75
				end)
				local tail =
					{ side * r * 1, 0, side * r * 2, r * 0.8, side * r * 1.7, 0, side * r * 2, -r * 0.8 }
				c:Shape(az, el, tail, ink, 1, 0, 1.14)
				c:Shape(az, el, fish, ink, 1, 0, 1.13)
				c:Shape(az, el, tail, colour)
				c:Shape(az, el, fish, colour:Lerp(WHITE, 0.25))
				dot(c, az, el, -side * r * 0.65, r * 0.16, r * 0.17, ink)
				dot(c, az, el, -side * r * 0.7, r * 0.22, r * 0.06, WHITE)
				line(c, az, el, { -side * r * 1.1, -r * 0.14, -side * r * 0.75, -r * 0.24 }, r * 0.09, ink)
			end
		end
	end,
}

-- ─── Tiny Planet ─────────────────────────────────────────────────────────────────

-- A house, a tree or a flag that stands at (x, y) away from a ball, its foot towards the middle.
local function stand(
	c: any,
	az: number,
	el: number,
	r: number,
	angle: number,
	size: number,
	what: number,
	wall: Color3
)
	local up = rad(angle)
	local a, e = c:At(az, el, cos(up) * r, sin(up) * r)
	local turn = angle - 90
	if what == 1 then
		c:Shape(a, e, { -0.8, -0.3, 0.8, -0.3, 0.8, 1.3, -0.8, 1.3 }, wall, 1, turn, size)
		c:Shape(a, e, { -1.15, 1.15, 1.15, 1.15, 0, 2.5 }, rgb(0xFF5D6C), 1, turn, size)
		c:Shape(a, e, { -0.28, -0.2, 0.28, -0.2, 0.28, 0.7, -0.28, 0.7 }, rgb(0x8A4B2E), 1, turn, size)
	elseif what == 2 then
		c:Shape(a, e, { -0.18, -0.3, 0.18, -0.3, 0.18, 1.2, -0.18, 1.2 }, rgb(0x8A5A3A), 1, turn, size)
		local x, y = c:At(a, e, cos(up) * size * 1.9, sin(up) * size * 1.9)
		c:Disc(x, y, size * 0.95, rgb(0x2FA36B))
		dot(c, x, y, -size * 0.24, size * 0.26, size * 0.55, rgb(0x6EDB7C))
	else
		c:Shape(a, e, { -0.1, -0.3, 0.1, -0.3, 0.1, 2.6, -0.1, 2.6 }, WHITE, 1, turn, size)
		c:Shape(a, e, { 0.1, 2.6, 1.5, 2.1, 0.1, 1.6 }, rgb(0xFFD23F), 1, turn, size)
	end
end

Signs.planet = {
	Tones = { rgb(0x0A2A5C), rgb(0x36B8C4), rgb(0xFFF6CF), 0.78 },
	Paint = function(c: any, _look: any, rng: any)
		-- The one under the feet: so small that its edge is near, with everything standing outwards.
		local edge = -30
		c:Field(edge - 1, edge + 16, 1, function(_, el)
			return 0.75, 1, 0.95, clamp(1 - (el - edge) / 15, 0, 1) ^ 2 * 0.8
		end)
		c:Ridge({
			top = function()
				return edge
			end,
			low = -90,
			colour = rgb(0x8BE36A),
			below = rgb(0x2E9E63),
			fade = 34,
			line = 0.5,
			ink = rgb(0xD9FF9C),
		})
		for _ = 1, 9 do -- ponds
			local az, el = rng:Float(0, 360), rng:Float(-74, -44)
			c:Oval(az, el, rng:Float(5, 9), rng:Float(3, 5), rgb(0xFFF1B8), 1, 0, rng:Float(-20, 20))
			c:Oval(az, el, rng:Float(4, 5), rng:Float(2.2, 3), rgb(0x3FB4FF))
		end
		-- A road once around, with a small car behind its own back.
		c:Ridge({
			top = function(az)
				return edge - 7 + 1.4 * sin(rad(az * 3))
			end,
			low = edge - 9.6,
			colour = rgb(0xFFE9B8),
			below = rgb(0xFFE9B8),
			fade = 1,
		})
		local walls = { rgb(0xFFF6E3), rgb(0xFFD0DE), rgb(0xCFE8FF), rgb(0xFFE08A) }
		for i = 1, 40 do
			local what = if i % 4 == 0 then 1 elseif i % 9 == 0 then 3 else 2
			local size = (if what == 1 then 3.2 else 2.3) * rng:Float(0.8, 1.2)
			stand(c, i * 9 + rng:Float(-2, 2), edge - 0.4, 0, 90, size, what, walls[i % 4 + 1])
		end

		-- And the others: each one somebody's whole world.
		for index, at in
			{
				{ 26, 20, 9 },
				{ 88, 42, 6.4 },
				{ 128, 10, 5.4 },
				{ 176, 26, 10 },
				{ 236, 46, 5.4 },
				{ 262, 12, 7.4 },
				{ 322, 34, 7.8 },
			}
		do
			local az, el, r = at[1], at[2], at[3]
			local base = ({ rgb(0xFF9EC4), rgb(0xFFC94D), rgb(0x9FE86B), rgb(0xC3A2FF) })[index % 4 + 1]
			local dark = base:Lerp(rgb(0x0A2A5C), 0.55)
			c:Glow(az, el, r * 2.1, r * 2.1, base, 0.4)
			local count = 5 + index % 3
			for k = 0, count - 1 do
				stand(
					c,
					az,
					el,
					r,
					k * 360 / count + index * 31,
					r * 0.24,
					(k + index) % 3 + 1,
					walls[(k + index) % 4 + 1]
				)
			end
			c:Ball(az, el, r, function(x, y, z)
				local light = clamp((x * -0.5 + y * 0.55 + z * 0.6) * 1.2 + 0.15, 0, 1)
				local spot = clamp(math.noise(x * 2 + index, y * 2, z * 2) * 7, 0, 1) * 0.35
				local tint = dark:Lerp(base:Lerp(WHITE, spot), light)
				return tint.R, tint.G, tint.B
			end)
			face(c, az, el, r * 0.8, rgb(0x2A1C4A), if index % 3 == 0 then "sleep" else "smile")
		end
	end,
}

-- ─── Tide ────────────────────────────────────────────────────────────────────────

-- One wave after the other, slow up its back and steep down its front.
local function rolling(count: number, low: number, high: number, phase: number): (number) -> number
	return function(az: number): number
		local u = (az / 360 * count + phase) % 1
		local back, front = u / 0.72, (1 - u) / 0.28
		local rise = if u < 0.72 then back * back * (3 - 2 * back) * 0.45 + back ^ 3 * 0.55 else front ^ 2.6
		return low + (high - low) * rise
	end
end

Signs.tide = {
	Tones = { rgb(0x04263F), rgb(0x1C8FA0), rgb(0xD6FFF0), 0.86 },
	Paint = function(c: any, _look: any, rng: any)
		-- The moon that does it, and its light on the water.
		local az, el, r = 62, 38, 15
		c:Glow(az, el, r * 3, r * 2.8, rgb(0xE8FFF4), 0.55)
		c:Ball(az, el, r, function(x, y, z)
			local light = 0.72 + 0.28 * clamp(x * -0.4 + y * 0.5 + z * 0.6, 0, 1)
			local spot = clamp(math.noise(x * 2.4 + 3, y * 2.4, z * 2.4) * 5, 0, 1) * 0.12
			return light - spot, light * 0.99 - spot * 0.6, light * 0.9 - spot * 0.4
		end)
		face(c, az, el, r * 0.8, rgb(0x1B4F66), "kiss")

		-- Waves, each row nearer and higher; the crests curl over.
		local rows = {
			{ 11, 2, 25, 0.1, rgb(0x3FB3BC), rgb(0x1C8496) },
			{ 9, -7, 21, 0.62, rgb(0x239AAC), rgb(0x0F6580) },
			{ 7, -18, 14, 0.3, rgb(0x137E98), rgb(0x0A4C6B) },
			{ 7, -34, -6, 0.8, rgb(0x0E6485), rgb(0x063552) },
		}
		for index, row in rows do
			local count, low, high = row[1], row[2], row[3]
			local top = rolling(count, low, high, row[4])
			c:Ridge({
				top = top,
				low = -90,
				colour = row[5],
				below = row[6],
				fade = 20,
				line = 0.9,
				ink = rgb(0xEFFFFA),
			})
			-- Two lines of light along the back.
			for k = 1, 2 do
				local points = {}
				for q = 0, 360, 2 do
					table.insert(points, q)
					table.insert(points, top(q) - 3.2 * k - index * 0.5)
				end
				c:Line(points, 0.34, rgb(0xB8FFF0), 0.42 / k)
			end
			for i = 0, count - 1 do
				local a = ((i + 0.72 - row[4]) / count * 360) % 360
				local s = (high - low) * 0.24
				-- The curl: claws of foam to the right.
				for q = 0, 7 do
					local t = q / 7
					local turn = rad(150 - 210 * t)
					local x, y =
						c:At(a, high, s * 0.75 + cos(turn) * s * 0.85, -s * 0.35 + sin(turn) * s * 0.75)
					c:Disc(x, y, s * (0.34 - 0.2 * t), rgb(0xF4FFFC))
					if q > 1 then
						dot(c, x, y, s * 0.16, -s * (0.3 + 0.1 * (q % 2)), s * 0.09, rgb(0xF4FFFC))
					end
				end
				for _ = 1, 7 do
					local x, y = c:At(a, high, rng:Float(-0.4, 2.4) * s, rng:Float(0.1, 1.4) * s)
					c:Disc(x, y, rng:Float(0.16, 0.5), WHITE, 0.9)
				end
			end
			-- Paper boats.
			if index == 1 or index == 3 then
				for i = 1, 3 do
					local a = i * 120 + index * 31
					local s = 2 + index * 0.7
					local e = top(a) + s * 0.2
					local lean = if index == 1 then 14 else 10
					c:Shape(a, e, { -2.2, 1, 2.2, 1, 1.3, -0.6, -1.3, -0.6 }, rgb(0xFF6F61), 1, lean, s)
					c:Shape(a, e, { -1.1, 1, 1.1, 1, 0, 3 }, WHITE, 1, lean, s)
					c:Shape(a, e, { 0, 1, 1.1, 1, 0, 3 }, rgb(0xD8F2F0), 1, lean, s)
				end
			end
		end
		-- Straight below it goes round in a circle, and somebody has lost a duck there.
		c:Field(-90, -38, 0.6, function(turned, up)
			local far = 90 + up
			local arm = sin(rad(turned * 3) + far * 0.34)
			local foam = clamp(arm * 5 - 3.6, 0, 1)
			local deep = clamp(far / 52, 0, 1)
			return 0.02 + 0.1 * deep + 0.75 * foam,
				0.16 + 0.3 * deep + 0.5 * foam,
				0.26 + 0.3 * deep + 0.42 * foam,
				clamp((-40 - up) / 8, 0, 1)
		end)
		c:Shape(20, -58, DUCK, rgb(0xFFD23F), 1, 0, 0.9)
		c:Shape(20, -58, { 6.2, 8.8, 9.6, 8, 6.2, 7.4 }, rgb(0xFF7A3D), 1, 0, 0.9)
		dot(c, 20, -58, 4.1, 7.9, 0.5, rgb(0x2A1C4A))
	end,
}

for _, sign in Signs do
	local paint = sign.Paint
	sign.Paint = function(c: any, look: any, rng: any)
		local tones = sign.Tones
		tone(c, tones[1], tones[2], tones[3], tones[4])
		paint(c, look, rng)
	end
end

return Signs
