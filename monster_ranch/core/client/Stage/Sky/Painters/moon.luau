--!native
-- The Moon: no air. The milky way, a planet that sleeps in its rings, the stars as pets with a whale over everybody, and
-- the whole world small underneath, with one light on: the ranch.

local Brushes = require(script.Parent.Parent.Brushes)

local WHITE = Color3.new(1, 1, 1)

-- Stars joined by lines: a cat, a toad, a kite and an egg, in degrees.
local FIGURES = {
	{ -8, -5, -9, 4, -6, 9, -3, 5, 3, 5, 6, 9, 9, 4, 8, -5, 3, -8, -3, -8, -8, -5 },
	{ -9, -2, -8, 3, -5, 6, -3, 3, 3, 3, 5, 6, 8, 3, 9, -2, 5, -6, -5, -6, -9, -2 },
	{ 0, 9, 6, 1, 0, -9, -6, 1, 0, 9, 0, -9, 3, -13, -1, -16, 3, -19 },
	{ 0, 8, 4, 4, 6, -2, 4, -7, 0, -9, -4, -7, -6, -2, -4, 4, 0, 8 },
}

-- Straight overhead, where a climb looks: back, tail, belly, head of a whale, and what she blows.
local WHALE = {
	{
		-15,
		1,
		-12,
		6,
		-5,
		8.5,
		3,
		7,
		9,
		3,
		13,
		4,
		15,
		9,
		18,
		6.5,
		21,
		8,
		19,
		2.5,
		14.5,
		0.5,
		9,
		-4,
		1,
		-7,
		-8,
		-7,
		-14,
		-4,
		-15,
		1,
	},
	{ -7, 10.5, -7.6, 13.5, -10.5, 15, -12, 13.4 },
	{ -7, 10.5, -6.2, 13.5, -3.4, 15, -2, 13.4 },
	{ -1, -3, 3, -9.5, 6, -6 },
	{ -14.2, -2, -11, -3.4, -8, -2.6 },
}

return {
	Turn = 0.05,

	Paint = function(c: any, look: any, rng: any)
		local way, fbm = Brushes.way, Brushes.fbm
		c:Sweep({
			{ -90, look.ground },
			{ -20, look.ground },
			{ 4, look.low },
			{ 30, look.high },
			{ 70, look.top },
			{ 90, look.top },
		})

		-- The milky way: a leaning band of glowing dust with dark lanes.
		local nx, ny, nz = 0.52, 0.72, 0.46
		c:Field(-60, 90, 1.4, function(az, el)
			local x, y, z = way(az, el)
			local d = x * nx + y * ny + z * nz
			local dust = fbm(x * 2.2, y * 2.2, z * 2.2)
			local band = math.exp(-((d + dust * 0.1) / 0.2) ^ 2)
			local lane = math.clamp(fbm(x * 5 + 3, y * 5, z * 5) * 1.6 + 0.4, 0, 1)
			local tint = math.clamp(fbm(x * 1.4 + 8, y * 1.4, z * 1.4) + 0.5, 0, 1)
			local cloud = math.clamp(fbm(x * 1.7 - 4, y * 1.7 + 2, z * 1.7) * 1.3 - 0.15, 0, 1)
			local a = band * (0.2 + 0.5 * lane) + cloud * 0.34 * (1 - band)
			return 0.36 + 0.42 * tint, 0.3 + 0.28 * lane, 0.78 + 0.2 * (1 - tint), a
		end)

		for i = 1, 1250 do
			local el = math.deg(math.asin(rng:Float(-0.8, 1)))
			local az = rng:Float(0, 360)
			local x, y, z = way(az, el)
			local near = math.exp(-((x * nx + y * ny + z * nz) / 0.25) ^ 2)
			if rng:Chance(0.35 + 0.65 * near) then
				local tint = rng:Float(0, 1)
				local colour = if tint < 0.6
					then WHITE
					elseif tint < 0.85 then Color3.fromRGB(170, 205, 255)
					else Color3.fromRGB(255, 226, 170)
				c:Disc(az, el, 0.07 + 0.13 * rng:Float(0, 1) ^ 3, colour, rng:Float(0.35, 1))
			end
			if i % 46 == 0 and el > -20 then
				c:Glow(az, el, 1.7, 1.7, Color3.fromRGB(150, 185, 255), 0.5)
				c:Shape(az, el, Brushes.star(4, rng:Float(0.9, 1.7), 0.16), WHITE)
			end
		end

		-- Pets in the stars.
		for index, figure in FIGURES do
			local az, el = index * 90 - 62, 30 + (index % 2) * 14
			local points = {}
			for i = 1, #figure, 2 do
				local a, e = c:At(az, el, figure[i], figure[i + 1])
				table.insert(points, a)
				table.insert(points, e)
			end
			c:Line(points, 0.16, look.paint.third, 0.6)
			for i = 1, #points, 2 do
				c:Glow(points[i], points[i + 1], 0.95, 0.95, look.paint.accent, 0.8)
				c:Disc(points[i], points[i + 1], 0.24, WHITE)
			end
			if index <= 2 then
				for side = -1, 1, 2 do
					local a, e = c:At(az, el, side * 3.6, -0.5)
					c:Disc(a, e, 0.42, look.paint.accent)
				end
			end
		end

		do
			local az, el = 28, 63
			for _, figure in WHALE do
				local points = {}
				for i = 1, #figure, 2 do
					local a, e = c:At(az, el, figure[i], figure[i + 1])
					table.insert(points, a)
					table.insert(points, e)
				end
				c:Line(points, 0.2, look.paint.third, 0.75)
				for i = 1, #points, 2 do
					c:Glow(points[i], points[i + 1], 1.3, 1.3, look.paint.accent, 0.85)
					c:Disc(points[i], points[i + 1], 0.32, WHITE)
				end
			end
			local a, e = c:At(az, el, -9.5, 0.6)
			c:Glow(a, e, 2, 2, look.paint.accent, 0.8)
			c:Disc(a, e, 0.75, look.paint.accent)
		end

		-- A spiral of far stars.
		do
			local az, el = 246, 40
			c:Glow(az, el, 7, 4, Color3.fromRGB(190, 160, 255), 0.55)
			c:Glow(az, el, 2.4, 1.8, Color3.fromRGB(255, 240, 220), 0.9)
			for i = 1, 260 do
				local arm, t = i % 2, rng:Float(0.1, 1)
				local turn = arm * math.pi + t * 5.4 + rng:Float(-0.25, 0.25)
				local a, e =
					c:At(az, el, math.cos(turn) * t * 7.4, math.sin(turn) * t * 4 + math.cos(turn) * t * 1.6)
				c:Disc(a, e, 0.13, WHITE, 0.4 + 0.5 * (1 - t))
			end
		end

		-- The planet with rings. The back half of the rings first.
		do
			local az, el, size = 38, 21, 10.5
			local gold, dark = Color3.fromRGB(255, 196, 120), Color3.fromRGB(214, 92, 122)
			local function ring(from: number, to: number)
				for _, band in
					{
						{ 2.16, 1.86, 0.85, gold },
						{ 1.78, 1.5, 0.6, dark:Lerp(gold, 0.5) },
						{ 1.44, 1.32, 0.4, gold },
					}
				do
					local points = {}
					for pass = 1, 2 do
						for k = 0, 36 do
							local a = math.rad(from + (to - from) * (if pass == 1 then k else 36 - k) / 36)
							table.insert(points, math.cos(a) * band[pass] * size)
							table.insert(points, math.sin(a) * band[pass] * size * 0.27)
						end
					end
					c:Shape(az, el, points, band[4], band[3], 17)
				end
			end
			c:Glow(az, el, size * 1.7, size * 1.7, dark, 0.4)
			ring(0, 180)
			c:Ball(az, el, size, function(x, y, z)
				local lat = y * 0.956 - x * 0.292
				local wave = math.sin(lat * 11 + math.noise(lat * 3, x * 1.7, 4.4) * 2.4)
				local tone = gold:Lerp(dark, wave * 0.42 + 0.46)
				local light = math.clamp((x * -0.55 + y * 0.55 + z * 0.63) * 1.25 + 0.12, 0.07, 1.15)
				return tone.R * light, tone.G * light, tone.B * light
			end)
			ring(180, 360)
			-- Asleep, cheeks and all. The rings are its hammock.
			local ink = Color3.fromRGB(92, 32, 66)
			for _, x in { -4.6, 1.4 } do
				local lid = {}
				for k = 0, 8 do
					local t = k / 8 * 2 - 1
					local a, e = c:At(az, el, x + t * 1.7, 2.2 + t * t * 1.1)
					table.insert(lid, a)
					table.insert(lid, e)
				end
				c:Line(lid, 0.34, ink)
			end
			for _, x in { -6.6, 3.6 } do
				local a, e = c:At(az, el, x, 0.4)
				c:Glow(a, e, 2.2, 1.6, Color3.fromRGB(255, 120, 150), 0.8)
			end
			local a, e = c:At(az, el, -1.6, 0.5)
			c:Disc(a, e, 0.75, ink)
			for i = 1, 3 do -- what it says
				local z = 0.9 + 0.55 * i
				local x, y = 6 + 4.6 * i, 5 + 4.8 * i
				local line = {}
				for _, p in { { -z, z }, { z, z }, { -z, -z }, { z, -z } } do
					local pa, pe = c:At(az, el, x + p[1], y + p[2])
					table.insert(line, pa)
					table.insert(line, pe)
				end
				c:Line(line, 0.3, WHITE, 0.95 - 0.15 * i)
			end
		end

		-- Two small moons.
		for _, moon in { { 141, 15, 2.6, look.paint.third }, { 318, 52, 1.7, look.paint.accent } } do
			local tone = (moon[4] :: any):Lerp(WHITE, 0.35)
			c:Ball(moon[1], moon[2], moon[3], function(x, y, z)
				local light = math.clamp((x * -0.6 + y * 0.5 + z * 0.62) * 1.3 + 0.08, 0.06, 1)
				light *= 1 - 0.25 * math.clamp(math.noise(x * 3, y * 3, z * 3) * 3, 0, 1)
				return tone.R * light, tone.G * light, tone.B * light
			end)
		end

		-- A comet.
		do
			local az, el = 196, 24
			for i, wide in { 1.5, 1, 0.5 } do
				c:Shape(
					az,
					el,
					{ 0, wide, 18 + i * 3, 0.25, 18 + i * 3, -0.25, 0, -wide },
					Color3.fromRGB(160, 215, 255),
					0.2,
					24
				)
			end
			c:Glow(az, el, 3.4, 3.4, Color3.fromRGB(190, 230, 255), 0.9)
			c:Disc(az, el, 1.5, WHITE)
			for _, x in { -0.6, 0.35 } do
				local a, e = c:At(az, el, x, 0.15)
				c:Disc(a, e, 0.24, look.ground)
			end
		end

		-- Home: the whole world under the feet, in its own colours, with a rim of air.
		local size = math.sin(math.rad(44))
		c:Field(-90, -36, 0.7, function(az, el)
			local far = 90 + el
			local r = math.sin(math.rad(far)) / size
			if far >= 44 then
				local air = math.clamp(1 - (far - 44) / 9, 0, 1)
				return 0.45, 0.82, 1, air ^ 2.4 * 0.8
			end
			local a = math.rad(az)
			local x, y = math.sin(a) * r, math.cos(a) * r
			local z = math.sqrt(math.max(1 - r * r, 0))
			local land = math.clamp(fbm(x * 1.9 + 2, y * 1.9 + 7, z * 1.9) * 9 + 0.4, 0, 1)
			local white = math.clamp(fbm(x * 2.8 - 9, y * 4.4, z * 2.8 + 3) * 4 - 0.3, 0, 1) * 0.92
			local rim = r ^ 6
			local light = 0.62 + 0.46 * z
			local red, green, blue = 0.13 + 0.36 * land, 0.5 + 0.32 * land, 0.98 - 0.62 * land
			red, green, blue = red + (1 - red) * white, green + (1 - green) * white, blue + (1 - blue) * white
			return red * light + (0.55 - red * light) * rim,
				green * light + (0.88 - green * light) * rim,
				blue * light + (1 - blue * light) * rim,
				1
		end)
		-- Somebody left the light on at the ranch.
		do
			local az, el = 0, -58
			local warm = Color3.fromRGB(255, 214, 110)
			c:Glow(az, el, 9, 9, warm, 0.55)
			c:Glow(az, el, 3.6, 3.6, warm, 0.9)
			c:Shape(az, el, { -1.5, -1.2, 1.5, -1.2, 1.5, 0.5, 2, 0.5, 0, 2.3, -2, 0.5, -1.5, 0.5 }, WHITE)
			c:Shape(az, el, { -0.45, -1.2, 0.45, -1.2, 0.45, 0.1, -0.45, 0.1 }, Color3.fromRGB(240, 120, 60))
		end
	end,
}
