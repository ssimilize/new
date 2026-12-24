--!native
-- Painted Forest: a deep blue sky of long brush strokes that run around golden whirls, two of them so high that whoever climbs
-- flies towards them; hills of strokes in rows, flames of dark trees, a river. In one place the picture is not finished yet: bare linen, a few pencil lines, a stroke that has just begun.

local WHITE = Color3.new(1, 1, 1)

local sin, cos, rad, deg, sqrt, atan2, noise, clamp =
	math.sin, math.cos, math.rad, math.deg, math.sqrt, math.atan2, math.noise, math.clamp

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

-- The eyes of the wind: azimuth, elevation, reach, and which way they turn.
local EYES = {
	{ 96, 64, 24, 1 },
	{ 282, 60, 23, -1 },
	{ 26, 38, 15, -1 },
	{ 178, 34, 14, 1 },
	{ 330, 24, 9, 1 },
	{ 132, 22, 8, -1 },
}
local BARE = { 236, 17 } -- the middle of the unfinished place, and its half width

local function off(a: number, b: number): number
	return (a - b + 180) % 360 - 180
end

return {
	Turn = 0.05,

	Paint = function(c: any, look: any, rng: any)
		local green, leaf, red, blue = look.paint.base, look.paint.second, look.paint.third, look.paint.accent
		local linen = rgb(0xEFE3CB)
		local cream, gold = rgb(0xFFF0C0), rgb(0xFFC83A)
		-- The air of this picture, from the horizon up; the hour and the zone of the sky tint it a little.
		local peach, sea = rgb(0xFFD79A):Lerp(look.low, 0.2), rgb(0x6FD0D2):Lerp(look.high, 0.15)
		local azure, cobalt = rgb(0x3F8FE0):Lerp(look.high, 0.1), rgb(0x2A55BE):Lerp(look.top, 0.12)
		c:Sweep({
			{ -90, green:Lerp(blue, 0.3) },
			{ -12, leaf:Lerp(green, 0.4) },
			{ 0, peach },
			{ 12, cream },
			{ 28, sea },
			{ 48, azure },
			{ 90, cobalt },
		})

		-- How much of the picture is there: 0 on the bare linen, 1 where it is done; its edge is made of strokes.
		local function done(az: number, el: number): number
			local x = off(az, BARE[1]) / BARE[2]
			local y = (el - 14) / 31
			return clamp((sqrt(x * x + y * y) - 0.82) * 4 + noise(az * 0.11, el * 0.11, 3.3) * 1.3, 0, 1)
		end
		c:Field(-30, 60, 1.4, function(az, el)
			local weave = 0.012 * (sin(az * 9) + sin(el * 9))
			return linen.R + weave, linen.G + weave, linen.B + weave, 1 - clamp(done(az, el) * 1.6, 0, 1)
		end)

		-- Which way the brush goes at a place, and what colour the air has there.
		local function wind(az: number, el: number): (number, Color3)
			local wx, wy = 1, 0.55 * sin(rad(az * 3)) + 0.5 * noise(az * 0.03, el * 0.05, 1.7)
			local tone: Color3
			local h = clamp((el + noise(az * 0.045, el * 0.08, 5.5) * 17) / 75, 0, 1)
			if h < 0.16 then
				tone = peach:Lerp(cream, h / 0.16)
			elseif h < 0.36 then
				tone = cream:Lerp(sea, (h - 0.16) / 0.2)
			elseif h < 0.62 then
				tone = sea:Lerp(azure, (h - 0.36) / 0.26)
			else
				tone = azure:Lerp(cobalt, (h - 0.62) / 0.38)
			end
			for _, eye in EYES do
				local dx, dy = off(az, eye[1]) * cos(rad(el)), el - eye[2]
				local far = sqrt(dx * dx + dy * dy)
				local pull = math.exp(-(far / eye[3]) ^ 2 * 1.3)
				if pull > 0.02 then
					-- Around, and a little inwards: a spiral.
					local r = math.max(far, 0.5)
					local s = eye[4]
					wx += (-dy * s - dx * 0.24) / r * pull * 7
					wy += (dx * s - dy * 0.24) / r * pull * 7
					local ring = far / eye[3] * 13 - atan2(dy, dx) * s
					local k = 0.5 + 0.5 * sin(ring)
					local light = if far < eye[3] * 0.24
						then gold
						else cream:Lerp(if far > eye[3] * 0.7 then sea else gold, 0.6)
					tone = tone:Lerp(
						if k > 0.5 then light else cobalt:Lerp(azure, 0.35),
						math.min(1, pull * 1.3) * 0.94
					)
				end
			end
			return deg(atan2(wy, wx)), tone
		end

		local seed = 0
		local function dab(
			az: number,
			el: number,
			long: number,
			wide: number,
			turn: number,
			tone: Color3,
			spread: number
		)
			seed += 1
			local n = rng:Float(-spread, spread)
			local colour = tone:Lerp(if n > 0 then WHITE else blue, math.abs(n))
			c:Stroke(az, el, long, wide, turn, colour, 0.95, seed * 0.731)
		end

		-- The air: long strokes, then narrower ones over them. Few and calm: what stands in front of them is painted too.
		for pass, row in { { 1300, 12, 2.9, 0.06 }, { 2100, 8.4, 1.25, 0.12 } } do
			for i = 1, row[1] do
				local el = deg(math.asin(-0.06 + 1.06 * ((i - 0.5) / row[1])))
				local az = (i * 222.4922) % 360
				if rng:Float(0, 1) < done(az, el) + (if pass == 1 then 0.02 else 0) then
					local turn, tone = wind(az, el)
					dab(
						az,
						el,
						row[2] * rng:Float(0.7, 1.25),
						row[3] * rng:Float(0.75, 1.2),
						turn + rng:Float(-7, 7),
						tone,
						row[4]
					)
				end
			end
		end

		-- Sparks of gold that the whirls have thrown off, here and there along the wind.
		for _ = 1, 60 do
			local az, el = rng:Float(0, 360), rng:Float(24, 80)
			if done(az, el) > 0.8 then
				dab(az, el, rng:Float(2.5, 4.5), 0.6, (wind(az, el)), gold, 0.06)
			end
		end

		-- Hills, far ones pale and blue, near ones deep; the strokes run down their backs in rows.
		local HILLS = {
			{ low = 1, high = 13, count = 9, tone = rgb(0x7FA6E0), other = rgb(0xC79AE0) },
			{ low = -4, high = 8, count = 12, tone = rgb(0x5FC08A), other = gold },
			{ low = -11, high = 3, count = 14, tone = rgb(0x4FA85A), other = rgb(0xD0E04A) },
			{ low = -20, high = -7, count = 11, tone = rgb(0x2A8A5E), other = rgb(0xF2A53A) },
		}
		for index, hill in HILLS do
			local top = c.wave(rng:Int(1, 60), hill.count, hill.low, hill.high)
			local under = hill.low - 12
			c:Ridge({
				top = function(az)
					-- Before the bare place the hills run out.
					return if index < 4 and done(az, hill.low + 3) < 0.45 then -40 else top(az)
				end,
				low = under,
				colour = hill.tone,
				below = hill.tone:Lerp(blue, 0.35),
				fade = 9,
			})
			local rows = 7
			for k = 0, rows do
				local down = k * 1.75
				local step = 2.1 + index * 0.35
				for az = rng:Float(0, 2), 359, step do
					local y = top(az) - down
					if index == 4 or done(az, hill.low + 3) > 0.45 then
						local slope = deg(atan2(top(az + 1) - top(az - 1), 2))
						local tone = hill.tone:Lerp(
							hill.other,
							clamp(noise(az * 0.08, k * 0.5, index) + 0.25, 0, 0.75)
						)
						dab(
							az,
							y,
							3.4 + index * 0.5,
							0.95,
							slope
								+ (if index % 2 == 0 then -28 else 24) * clamp(k / 4, 0, 1)
								+ rng:Float(-8, 8),
							tone:Lerp(blue, 0.05 * k),
							0.16
						)
					end
				end
			end
			-- Trees between the hills: dark flames, and round ones in blossom.
			for i = 1, 9 + index * 2 do
				local az = i * 360 / (9 + index * 2) + rng:Float(-10, 10)
				if index < 4 and done(az, 0) < 0.9 then
					continue
				end
				local foot, size = top(az) - 1, (1.4 + 0.9 * index) * rng:Float(0.8, 1.35)
				if (i + index) % 3 == 0 then
					local tone = if i % 2 == 0 then red else gold
					c:Line({ az, foot - 0.5, az + 0.2 * size, foot + size * 1.3 }, 0.24 * size, rgb(0x5A3A4A))
					for k = 1, 26 do
						local a, r = k * 2.39996, size * 1.15 * sqrt(k / 26)
						dab(
							az + cos(a) * r,
							foot + size * 1.9 + sin(a) * r * 0.85,
							size * 0.8,
							size * 0.36,
							deg(a) + 70,
							tone:Lerp(rgb(0x7A2F4F), 0.4 * clamp(0.3 - sin(a) * r / size, 0, 1)),
							0.22
						)
					end
				else
					local tall = size * 3.4
					for k = 0, 21 do
						local t = k / 21
						local w = size * 0.62 * sin(math.pi * (0.12 + 0.88 * t)) ^ 0.8
						local x = (k % 3 - 1) * w * 0.6 + 0.25 * size * sin(t * 5)
						dab(
							az + x,
							foot + tall * t * 0.92,
							size * 1.25,
							size * 0.36,
							90 - (k % 3 - 1) * 17 * (1.2 - t),
							rgb(0x1F4F45):Lerp(leaf, if k % 3 == 0 then 0.45 else 0.08),
							0.12
						)
					end
				end
			end
		end

		-- Underneath: fields in stripes, sewn together by hedges, and a river that winds through all of them.
		local fields = {
			rgb(0x58B04E),
			gold,
			rgb(0x2F8F5E),
			rgb(0xF2A53A),
			rgb(0xA8D84E),
			red:Lerp(gold, 0.4),
			rgb(0x9A7FE0),
		}
		local function patch(x: number, y: number): (number, number)
			-- The nearest of some points on a crooked net: its number, and the direction of its furrows.
			local u, v = x * 4.2 + noise(x * 2, y * 2, 4) * 0.8, y * 4.2 + noise(x * 2, y * 2, 9) * 0.8
			local iu, iv = math.floor(u), math.floor(v)
			return (iu * 3 + iv * 5) % #fields + 1, (iu * 47 + iv * 71) % 180
		end
		local count = 5200
		for i = 1, count do
			local el = -deg(math.asin(0.24 + 0.76 * (i - 0.5) / count))
			local az = (i * 222.4922) % 360
			local far = ((90 + el) / 64) ^ 1.3
			local a = rad(az)
			local x, y = sin(a) * far, cos(a) * far
			local river = math.abs(x + 0.34 * sin(y * 4.4) - 0.08)
			local at, turn = patch(x, y)
			-- Directions on the ground, turned into directions on the canvas.
			local tone
			if river < 0.085 then
				turn = deg(atan2(1, -0.34 * 4.4 * cos(y * 4.4)))
				tone = azure:Lerp(rgb(0xA8ECF2), clamp(0.5 + noise(x * 9, y * 9, 2) * 1.4, 0, 1))
			elseif river < 0.12 then
				turn = deg(atan2(1, -0.34 * 4.4 * cos(y * 4.4)))
				tone = cream
			else
				tone = fields[at]:Lerp(green, 0.42 * clamp(far - 0.55, 0, 1))
			end
			local size = 1 - 0.4 * clamp(far - 0.3, 0, 1)
			dab(az, el, 7.4 * size, 2.1 * size, turn + az, tone, 0.12)
		end
		-- Trees from above, in little heaps.
		for i = 1, 90 do
			local az, el = rng:Float(0, 360), -26 - 56 * rng:Float(0, 1)
			local tone = if i % 4 == 0 then red else rgb(0x1F5F4B)
			for k = 0, 5 do
				local p, q = c:At(az, el, cos(k) * 0.9, sin(k) * 0.9)
				dab(p, q, 1.9, 1, k * 60, tone:Lerp(leaf, 0.12 * (k % 3)), 0.12)
			end
		end

		-- The unfinished place: what will be painted next is drawn with a pencil already.
		local pencil = rgb(0x5B5560)
		local mid = BARE[1]
		local function sketch(points: { number }, width: number?, alpha: number?)
			for go = 0, 1 do
				local list = {}
				for i = 1, #points, 2 do
					local wob = 0.22 * go
					table.insert(list, mid + points[i] + wob * noise(i * 0.7, 2.2) * 2)
					table.insert(list, points[i + 1] + wob * (1 + noise(i * 0.9, 7.1) * 2))
				end
				c:Line(list, width or 0.17, pencil, (alpha or 0.75) * (1 - 0.35 * go))
			end
		end
		local hills = {}
		for k = 0, 24 do
			table.insert(hills, -14 + k * 1.15)
			table.insert(hills, 3 + 3.4 * sin(k * 0.42) + 1.2 * sin(k * 0.9))
		end
		sketch(hills)
		local near = {}
		for k = 0, 24 do
			table.insert(near, -13 + k * 1.1)
			table.insert(near, -2.5 + 2 * sin(k * 0.33 + 2))
		end
		sketch(near)
		-- A cat looks over the hill, drawn in one line; she has no colour yet.
		sketch(
			{ -3.6, 6, -3.9, 9.4, -4.4, 12.6, -2.2, 11.3, 0, 11.7, 2.2, 11.3, 4.4, 12.6, 3.9, 9.4, 3.6, 6 },
			0.24,
			0.9
		)
		for side = -1, 1, 2 do
			c:Oval(mid + side * 1.6, 9.3, 0.32, 0.46, pencil, 0.9)
			sketch({ side * 3.2, 8.2, side * 5.6, 8.7 }, 0.12)
			sketch({ side * 3.2, 7.6, side * 5.6, 7.4 }, 0.12)
		end
		sketch({ -1, 8, -0.5, 7.5, 0, 8, 0.5, 7.5, 1, 8 }, 0.16)
		-- A swirl, as a plan; and lines across, as painters use them to copy.
		local swirl = {}
		for k = 0, 40 do
			local a = k * 0.36
			table.insert(swirl, -5 + cos(a) * (0.6 + k * 0.13))
			table.insert(swirl, 26 + sin(a) * (0.6 + k * 0.13))
		end
		sketch(swirl, 0.15, 0.6)
		for k = -1, 1 do
			c:Line({ mid + k * 7, -9, mid + k * 7, 36 }, 0.07, blue, 0.35)
			c:Line({ mid - 13, 14 + k * 12, mid + 13, 14 + k * 12 }, 0.07, blue, 0.35)
		end
		-- The first strokes are down: her ear is orange, a piece of the swirl is gold.
		for k = 1, 9 do
			dab(mid + 3.3 - k * 0.16, 11.9 - k * 0.34, 1.7, 0.6, 62, rgb(0xF08A3C), 0.16)
		end
		for k = 24, 34 do
			local a = k * 0.36
			dab(
				mid - 5 + cos(a) * (0.6 + k * 0.13),
				26 + sin(a) * (0.6 + k * 0.13),
				2.6,
				0.95,
				deg(a) + 95,
				gold,
				0.18
			)
		end
	end,
}
