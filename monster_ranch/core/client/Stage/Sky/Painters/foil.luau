--!native
-- Foil Fair: night over a fair without an end. Garlands of lamps hang from straight above like the roof of a circus,
-- searchlights cross, fireworks stand in the sky, the outline of a far fair runs around, its streets shine underneath.

local Brushes = require(script.Parent.Parent.Brushes)

local WHITE = Color3.new(1, 1, 1)
local WARM = Color3.fromRGB(255, 226, 150)

local sin, cos, rad, pi = math.sin, math.cos, math.rad, math.pi

-- A lamp: a small light with a glow around it.
local function lamp(c: any, az: number, el: number, size: number, colour: Color3)
	c:Glow(az, el, size * 3.4, size * 3.4, colour, 0.5, true)
	c:Disc(az, el, size, colour:Lerp(WHITE, 0.6))
end

-- Lamps along points { az, el }, each `apart` degrees; the colours take turns.
local function string_(
	c: any,
	points: { { number } },
	apart: number,
	size: number,
	colours: { Color3 },
	wire: Color3?
)
	if wire then
		local line = {}
		for _, p in points do
			table.insert(line, p[1])
			table.insert(line, p[2])
		end
		c:Line(line, size * 0.7, wire, 0.9)
	end
	local left, count = 0, 0
	for i = 2, #points do
		local a, b = points[i - 1], points[i]
		local dx, dy = (b[1] - a[1]) * cos(rad((a[2] + b[2]) / 2)), b[2] - a[2]
		local long = math.sqrt(dx * dx + dy * dy)
		local at = left
		while at < long do
			local u = at / long
			count += 1
			lamp(c, a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u, size, colours[count % #colours + 1])
			at += apart
		end
		left = at - long
	end
end

-- A firework that has just opened: rays that bend down a little, thicker and brighter outside.
local function firework(
	c: any,
	rng: any,
	az: number,
	el: number,
	size: number,
	colour: Color3,
	second: Color3
)
	c:Glow(az, el, size * 1.5, size * 1.5, colour, 0.34, true)
	c:Glow(az, el, size * 0.4, size * 0.4, WHITE, 0.6, true)
	local rays = 30
	for i = 1, rays do
		local a = i / rays * 2 * pi
		local reach = size * (0.86 + 0.14 * (i % 2))
		local tone = if i % 2 == 0 then colour else second
		local last
		for k = 3, 10 do
			local t = k / 10
			local x, y = cos(a) * reach * t, sin(a) * reach * t - size * 0.1 * t * t
			local p, q = c:At(az, el, x, y)
			if last then
				c:Line({ last[1], last[2], p, q }, 0.1 + 0.2 * t, tone, 0.25 + 0.75 * t)
			end
			last = { p, q }
		end
		lamp(c, last[1], last[2], 0.2 + 0.012 * size, tone)
	end
	for _ = 1, 14 do
		local a, r = rng:Float(0, 2 * pi), size * rng:Float(0.25, 1.15)
		local p, q = c:At(az, el, cos(a) * r, sin(a) * r)
		c:Disc(p, q, rng:Float(0.08, 0.18), WHITE, 0.9)
	end
end

-- A picture made of lamps: an outline of points, x and y, that hangs in the sky for a moment.
local function drawn(
	c: any,
	az: number,
	el: number,
	points: { number },
	colour: Color3,
	second: Color3,
	more: any?
)
	c:Glow(az, el, 15, 15, colour, 0.36, true)
	for i = 1, #points, 2 do
		local x, y = points[i], points[i + 1]
		for k = 3, 9 do
			local p, q = c:At(az, el, x * k / 10, y * k / 10)
			c:Disc(p, q, 0.05 + 0.012 * k, second, 0.05 * k)
		end
		local p, q = c:At(az, el, x, y)
		lamp(c, p, q, 0.42, if i % 4 == 1 then colour else second)
	end
	for _, at in more or {} do
		local p, q = c:At(az, el, at[1], at[2])
		lamp(c, p, q, at[3], WHITE)
	end
end
-- Points along an outline, evenly.
local function along(outline: { number }, apart: number): { number }
	local out, left = {}, 0
	local count = #outline // 2
	for i = 1, count do
		local j = i % count + 1
		local ax, ay, bx, by = outline[i * 2 - 1], outline[i * 2], outline[j * 2 - 1], outline[j * 2]
		local long = math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2)
		while left < long do
			table.insert(out, ax + (bx - ax) * left / long)
			table.insert(out, ay + (by - ay) * left / long)
			left += apart
		end
		left -= long
	end
	return out
end
-- A pet's head: round, with two pointed ears.
local HEAD = { -8, 9.5, -3.6, 6, 3.6, 6, 8, 9.5, 8.6, 1, 7, -4.5, 3, -7, -3, -7, -7, -4.5, -8.6, 1 }

return {
	Turn = 0.1,

	Paint = function(c: any, look: any, rng: any)
		local gold, pink, silver, cyan =
			look.paint.base, look.paint.second, look.paint.third, look.paint.accent
		local lamps = { gold, pink, cyan }
		local night = look.top
		local violet = look.high
		c:Sweep({
			{ -90, night:Lerp(violet, 0.35) },
			{ -34, night:Lerp(violet, 0.75) },
			{ -9, look.low:Lerp(violet, 0.35) },
			{ 1, look.ground:Lerp(look.low, 0.25) },
			{ 9, look.low },
			{ 30, violet },
			{ 60, night },
			{ 90, night:Lerp(Color3.new(), 0.25) },
		})
		Brushes.stars(c, rng, 420, 14)

		-- Smoke of the last fireworks, lit from below.
		local fbm, way = Brushes.fbm, Brushes.way
		c:Field(-4, 62, 2.4, function(az, el)
			local x, y, z = way(az, el)
			local n = math.clamp(fbm(x * 2.6 + 4, y * 4.4, z * 2.6) * 1.5 - 0.1, 0, 1)
			local low = math.clamp(1 - el / 58, 0, 1)
			return 0.55 + 0.45 * low, 0.2 + 0.24 * low, 0.72 - 0.12 * low, n * 0.5 * low
		end)

		-- Searchlights from behind the fair, in pairs that cross.
		for i = 1, 12 do
			local az = i * 30 + (if i % 2 == 0 then -9 else 9) + rng:Float(-3, 3)
			local turn = (if i % 2 == 0 then -1 else 1) * rng:Float(14, 27)
			local long = rng:Float(48, 66)
			local tone = ({ silver, cyan, pink, gold })[i % 4 + 1]:Lerp(WHITE, 0.35)
			for k = 0, 11 do
				local t, u = k / 12, (k + 1) / 12
				local w, v = 0.5 + 4.4 * t, 0.5 + 4.4 * u
				local fade = 0.34 * (1 - t) ^ 1.3
				c:Shape(
					az,
					1,
					{ -w, t * long, w, t * long, v, u * long, -v, u * long },
					tone,
					fade * 0.55,
					-turn
				)
				c:Shape(
					az,
					1,
					{ -w / 2, t * long, w / 2, t * long, v / 2, u * long, -v / 2, u * long },
					tone,
					fade * 0.5,
					-turn
				)
			end
		end

		-- Fireworks.
		firework(c, rng, 42, 41, 13, pink, WARM)
		drawn(c, 116, 31, along(Brushes.heart(9.5), 1.7), pink, cyan)
		firework(c, rng, 171, 47, 12.5, gold, pink)
		drawn(
			c,
			232,
			33,
			along(HEAD, 1.7),
			gold,
			WARM,
			{
				{ -3.4, 0.6, 0.75 },
				{ 3.4, 0.6, 0.75 },
				{ -1, -3, 0.35 },
				{ 1, -3, 0.35 },
				{ 0, -1.9, 0.4 },
				{ -5.4, -1, 0.22 },
				{ -7.2, -0.8, 0.22 },
				{ -5.4, -2.2, 0.22 },
				{ -7.2, -2.7, 0.22 },
				{ 5.4, -1, 0.22 },
				{ 7.2, -0.8, 0.22 },
				{ 5.4, -2.2, 0.22 },
				{ 7.2, -2.7, 0.22 },
			}
		)
		firework(c, rng, 286, 45, 11, cyan, pink)
		firework(c, rng, 338, 31, 9, pink, gold)
		for i = 1, 7 do
			firework(c, rng, i * 51 + 14, rng:Float(17, 25), rng:Float(3, 4.6), lamps[i % 3 + 1], WARM)
		end

		-- The roof: garlands from the highest point down to a ring, and swags between them.
		local wire = night:Lerp(Color3.new(), 0.3)
		local POLES, RING = 12, 56
		for i = 0, POLES - 1 do
			local az = i * 360 / POLES
			local down, swag = {}, {}
			for k = 0, 14 do
				local t = k / 14
				table.insert(down, { az, 88 - (88 - RING) * (t + 0.22 * sin(pi * t)) })
				table.insert(swag, { az + t * 360 / POLES, RING - 9 * (1 - (2 * t - 1) ^ 2) })
			end
			string_(c, down, 2.5, 0.27, lamps, wire)
			string_(c, swag, 2.1, 0.33, lamps, wire)
			-- A paper lantern where they meet.
			c:Glow(az, RING - 3, 5, 5, lamps[i % 3 + 1], 0.55, true)
			c:Oval(az, RING - 2.6, 1.7, 2, lamps[i % 3 + 1])
			c:Oval(az, RING - 2.6, 0.7, 2, lamps[i % 3 + 1]:Lerp(WHITE, 0.6))
			c:Line({ az, RING - 4.6, az, RING - 6.6 }, 0.35, gold)
		end

		-- The far fair, in three rows. Dark, drawn with lamps.
		local function wheel(az: number, el: number, size: number, dark: Color3, tone: Color3, small: number)
			c:Shape(az, el, {
				-size * 0.55,
				-size * 1.5,
				0,
				0,
				size * 0.55,
				-size * 1.5,
				size * 0.4,
				-size * 1.5,
				0,
				-size * 0.3,
				-size * 0.4,
				-size * 1.5,
			}, dark)
			c:Arc(az, el, size * 0.96, size * 0.09, 0, 360, dark)
			for i = 0, 11 do
				local a = i / 12 * 2 * pi + 0.13
				local p, q = c:At(az, el, cos(a) * size, sin(a) * size)
				c:Line({ az, el, p, q }, size * 0.045, dark)
				for k = 1, 3 do
					local u, v = c:At(az, el, cos(a) * size * k / 4, sin(a) * size * k / 4)
					lamp(c, u, v, small * 0.7, tone)
				end
				c:Disc(p, q - size * 0.07, size * 0.12, lamps[i % 3 + 1])
				c:Oval(p, q - size * 0.03, size * 0.09, size * 0.05, WHITE, 0.7)
			end
			for i = 0, 35 do
				local a = i / 36 * 2 * pi
				local p, q = c:At(az, el, cos(a) * size * 0.96, sin(a) * size * 0.96)
				lamp(c, p, q, small, if i % 2 == 0 then gold else tone)
			end
			lamp(c, az, el, small * 2.4, WHITE)
		end
		local function tent(az: number, wide: number, high: number, one: Color3, two: Color3, dark: Color3)
			local low = -8
			for k = 0, 6 do
				local a, b = -1 + k * 2 / 7, -1 + (k + 1) * 2 / 7
				local tone = (if k % 2 == 0 then one else two):Lerp(dark, 0.3 + 0.3 * math.abs(a + b) / 2)
				c:Shape(az, 0, { a * wide, high * 0.42, 0, high, b * wide, high * 0.42 }, tone)
				c:Shape(az, 0, {
					a * wide * 0.88,
					low,
					a * wide * 0.88,
					high * 0.42,
					b * wide * 0.88,
					high * 0.42,
					b * wide * 0.88,
					low,
				}, tone:Lerp(dark, 0.35))
				c:Oval(az + (a + b) / 2 * wide, high * 0.42, wide / 7, wide / 9, tone:Lerp(WHITE, 0.12))
			end
			c:Line({ az, high, az, high + 1.8 }, 0.2, dark)
			c:Shape(az, high + 1.8, { 0, 0, 1.7, -0.5, 0, -1 }, one)
			local rim = {}
			for k = 0, 10 do
				local t = k / 10 * 2 - 1
				table.insert(rim, { az + t * wide, high * 0.42 - wide * 0.05 })
			end
			string_(c, rim, 0.85, 0.15, { WARM })
		end

		local back, front = violet:Lerp(look.low, 0.35), night:Lerp(violet, 0.35)
		-- Behind: a coaster that runs once around the horizon.
		local rail = c.wave(rng:Int(1, 90), 15, 2, 14.5)
		c:Ridge({
			top = function(az)
				return rail(az)
			end,
			low = -9,
			colour = back,
			below = look.low:Lerp(back, 0.3),
			fade = 13,
			alpha = 0.55,
		})
		for az = 0, 359, 3 do
			c:Line({ az, rail(az), az, -9 }, 0.17, back:Lerp(night, 0.45), 0.8)
			c:Line({ az, rail(az) - 2.5, az + 3, rail(az + 3) - 5.5 }, 0.13, back:Lerp(night, 0.45), 0.6)
		end
		local track = {}
		for az = 0, 360, 1.5 do
			table.insert(track, { az, rail(az) })
		end
		string_(c, track, 1.5, 0.17, { cyan, silver }, night)
		-- Three trains on it.
		for i = 1, 3 do
			for k = 0, 4 do
				local az = i * 118 + 20 + k * 2
				local slope = math.deg(math.atan2(rail(az + 1) - rail(az - 1), 2))
				c:Shape(
					az,
					rail(az) + 0.8,
					{ -0.85, -0.55, 0.85, -0.55, 0.95, 0.3, -0.95, 0.3 },
					pink,
					1,
					slope
				)
				c:Disc(az, rail(az) + 1.55, 0.42, WARM)
			end
		end

		-- The middle: wheels, tents, towers.
		wheel(22, 12, 11, night, cyan, 0.2)
		wheel(146, 9, 7.5, night, pink, 0.17)
		wheel(262, 13, 12.5, night, pink, 0.21)
		for i = 0, 8 do
			local az = i * 40 + 4
			if i % 3 ~= 0 then
				-- A tower with a helter-skelter around it.
				local high = rng:Float(13, 19)
				c:Shape(az, 0, { -1.7, -8, -1.1, high, 1.1, high, 1.7, -8 }, front)
				for k = 0, 6 do
					local y = -1 + k * (high - 1) / 6.4
					local w = 1.9 - 0.7 * y / high
					string_(
						c,
						{ { az - w, y }, { az, y + 0.7 }, { az + w, y + 1.8 } },
						0.7,
						0.14,
						{ lamps[(i + k) % 3 + 1] }
					)
				end
				c:Shape(az, high, { -1.9, 0, 0, 3.4, 1.9, 0 }, lamps[i % 3 + 1])
				lamp(c, az, high + 3.6, 0.34, WHITE)
			end
		end
		tent(64, 9, 11, pink, silver, front)
		tent(100, 6.4, 8, gold, pink, front)
		tent(192, 10.5, 12.5, cyan, silver, front)
		tent(219, 6, 7, pink, gold, front)
		tent(306, 9, 10.5, gold, silver, front)
		tent(334, 6, 7.5, cyan, pink, front)

		-- In front: roofs and little flags, and the light that lies over the streets.
		local roofs = Brushes.bank(rng, 46, -4.5, 1.6)
		c:Ridge({ top = roofs, low = -12, colour = front, below = violet, fade = 7 })
		for i = 0, 71 do
			local az = i * 5
			local top = roofs(az)
			lamp(c, az, top - 0.8, 0.19, lamps[i % 3 + 1])
			if i % 2 == 0 then
				string_(c, {
					{ az, top - 1 },
					{ az + 2.5, top - 3 },
					{ az + 5, top - 3.6 },
					{ az + 7.5, top - 3 },
					{ az + 10, roofs(az + 10) - 1 },
				}, 0.95, 0.12, { WARM, pink, WARM, cyan })
			end
		end
		for row = 1, 3 do
			local el, size = -7.5 - row * 3.6, 1.7 + row * 0.75
			local tops = Brushes.bank(rng, 44 - row * 8, el - size, el + size * 0.5)
			local tone = front:Lerp(look.low, 0.34 - row * 0.07)
			c:Ridge({
				top = tops,
				low = el - 5.5,
				colour = tone,
				below = violet:Lerp(look.low, 0.25),
				fade = 5,
			})
			local count = 40 - row * 6
			for i = 0, count - 1 do
				local az = (i + row * 0.37) * 360 / count
				local top = tops(az)
				if (i + row) % 3 == 0 then
					local one = lamps[(i // 3 + row) % 3 + 1]
					for k = 0, 4 do
						local u, v = (-1 + k * 0.4) * size, (-0.6 + k * 0.4) * size
						c:Shape(
							az,
							top - size * 0.5,
							{ u, 0, 0, size * 1.25, v, 0, v * 0.86, -size * 0.8, u * 0.86, -size * 0.8 },
							(if k % 2 == 0 then one else silver):Lerp(tone, 0.32)
						)
					end
					lamp(c, az, top + size * 0.78, 0.2, WARM)
				else
					lamp(c, az, top - 0.5, 0.15 + row * 0.03, lamps[i % 3 + 1])
					lamp(c, az + 2.4, top - 1.5, 0.12 + row * 0.03, WARM)
				end
			end
		end
		c:Field(-9, 12, 1.6, function(_, el)
			local t = 1 - math.abs(el - 1) / 10
			return 1, 0.56, 0.4, 0.3 * math.clamp(t, 0, 1) ^ 1.4
		end)

		-- Underneath: streets of lamps, in rings around a round place with a merry-go-round.
		for ring = 1, 8 do
			local el = -19 - ring * 7.6
			local count = math.max(8, math.floor(150 * cos(rad(el))))
			local size = 0.14 + ring * 0.035
			for i = 0, count - 1 do
				local az = i / count * 360 + ring * 4
				if i % 2 == 0 then
					c:Disc(az, el, size * 1.5, lamps[(i // 2 + ring) % 3 + 1])
				else
					lamp(c, az, el + rng:Float(-0.5, 0.5), size, WARM)
				end
			end
		end
		for i = 0, 15 do
			local az = i * 22.5 + 6
			for k = 0, 30 do
				local el = -20 - k * 2.05
				if cos(rad(el)) * 22.5 > 2.6 or i % 2 == 0 then
					lamp(c, az + sin(k * 0.5) * 1.5, el, 0.12 + k * 0.006, WARM)
				end
			end
			-- Tents from above: striped rounds.
			for k = 1, 3 do
				local el = -21 - k * 13 - (i % 2) * 4
				local size = 1.3 + 0.75 * k
				local a = az + 11.25
				if cos(rad(el)) * 22.5 > size * 2.2 then
					local tone = lamps[(i + k) % 3 + 1]
					c:Glow(a, el, size * 2, size * 2, tone, 0.35, true)
					for s = 0, 7 do
						local from, to = s / 8 * 2 * pi, (s + 1) / 8 * 2 * pi
						c:Shape(
							a,
							el,
							{ 0, 0, cos(from) * size, sin(from) * size, cos(to) * size, sin(to) * size },
							if s % 2 == 0 then tone else silver:Lerp(violet, 0.15)
						)
					end
					lamp(c, a, el, size * 0.13, WHITE)
				end
			end
		end
		for i = 0, 15 do
			local a, b = i * 22.5, (i + 1) * 22.5
			c:Fill({ a, -90, a, -81, b, -81, b, -90 }, if i % 2 == 0 then pink else gold)
		end
		string_(c, { { 0, -81 }, { 120, -81 }, { 240, -81 }, { 360, -81 } }, 1.7, 0.34, { WHITE, cyan })
	end,
}
