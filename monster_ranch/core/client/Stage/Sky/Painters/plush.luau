--!native
-- Plush Hills: the sky is a blanket. Quilted air with a button in its middle, felt clouds sewn on, stars on strings,
-- hills that are pillows, and a needle that is still at work.

local Brushes = require(script.Parent.Parent.Brushes)

local WHITE = Color3.new(1, 1, 1)

local sin, cos, rad, pi, sqrt = math.sin, math.cos, math.rad, math.pi, math.sqrt

-- Stitches along a line of points { az, el, ... }: `long` degrees each, a gap of the same size.
local function sew(c: any, points: { number }, long: number, wide: number, colour: Color3, alpha: number?)
	local rest, on, from = long, true, { points[1], points[2] }
	local dash = { from[1], from[2] }
	for i = 3, #points, 2 do
		local ax, ay = points[i - 2], points[i - 1]
		local bx, by = points[i], points[i + 1]
		local shrink = math.max(cos(rad((ay + by) / 2)), 0.05)
		local size = sqrt(((bx - ax) * shrink) ^ 2 + (by - ay) ^ 2)
		local at = 0
		while size - at > rest do
			at += rest
			local u = at / size
			local x, y = ax + (bx - ax) * u, ay + (by - ay) * u
			if on then
				table.insert(dash, x)
				table.insert(dash, y)
				c:Line(dash, wide, colour, alpha)
			end
			dash = { x, y }
			on = not on
			rest = long * (if on then 1 else 0.8)
		end
		rest -= size - at
		if on then
			table.insert(dash, bx)
			table.insert(dash, by)
		end
	end
end

-- The edge of an outline { x, y, ... } around a middle as points on the sky, pulled inwards by `share`.
local function around(
	c: any,
	az: number,
	el: number,
	outline: { number },
	size: number,
	turn: number
): { number }
	local out = {}
	local s, k = sin(rad(turn)) * size, cos(rad(turn)) * size
	for i = 1, #outline + 2, 2 do
		local n = (i - 1) % #outline + 1
		local x, y = c:At(az, el, outline[n] * k - outline[n + 1] * s, outline[n] * s + outline[n + 1] * k)
		table.insert(out, x)
		table.insert(out, y)
	end
	return out
end

-- A piece of felt sewn on: shadow, cloth, a lit edge above, a seam inside.
local function felt(
	c: any,
	az: number,
	el: number,
	outline: { number },
	size: number,
	turn: number,
	cloth: Color3,
	ink: Color3,
	thread: Color3
)
	local sx, sy = c:At(az, el, size * 0.05, -size * 0.08)
	c:Shape(sx, sy, outline, cloth:Lerp(ink, 0.3), 0.55, turn, size * 1.02)
	c:Shape(az, el, outline, cloth:Lerp(ink, 0.12), 1, turn, size)
	local ux, uy = c:At(az, el, -size * 0.015, size * 0.03)
	c:Shape(ux, uy, outline, cloth, 1, turn, size * 0.94)
	sew(
		c,
		around(c, az, el, outline, size * 0.82, turn),
		math.max(size * 0.13, 0.5),
		math.max(size * 0.035, 0.16),
		thread
	)
end

-- A cloud as an outline from -1 to 1, flat below.
local CLOUD = {}
do
	local bumps = { { 0.68, 0.02, 0.32 }, { 0.36, 0.3, 0.36 }, { -0.12, 0.42, 0.4 }, { -0.56, 0.16, 0.36 } }
	for i = 0, 47 do
		local a = i / 48 * 2 * pi
		local dx, dy = cos(a), sin(a)
		local far = 0.1
		for _, b in bumps do
			-- The farthest point of this ball along the ray.
			local along = b[1] * dx + b[2] * dy
			local off = b[1] * b[1] + b[2] * b[2] - along * along
			if b[3] * b[3] > off then
				far = math.max(far, along + sqrt(b[3] * b[3] - off))
			end
		end
		local y = dy * far
		table.insert(CLOUD, dx * far)
		table.insert(CLOUD, math.max(y, -0.24))
	end
end

local function button(c: any, az: number, el: number, size: number, tone: Color3, ink: Color3, thread: Color3)
	local x, y = c:At(az, el, size * 0.08, -size * 0.12)
	c:Disc(x, y, size, tone:Lerp(ink, 0.5), 0.5)
	c:Disc(az, el, size, tone:Lerp(ink, 0.2))
	x, y = c:At(az, el, -size * 0.03, size * 0.05)
	c:Disc(x, y, size * 0.92, tone:Lerp(WHITE, 0.25))
	c:Disc(az, el, size * 0.72, tone:Lerp(ink, 0.14))
	c:Disc(x, y, size * 0.66, tone)
	local holes = {}
	for i = 0, 3 do
		local a = rad(45 + i * 90)
		holes[i + 1] = { c:At(az, el, cos(a) * size * 0.27, sin(a) * size * 0.27) }
		c:Disc(holes[i + 1][1], holes[i + 1][2], size * 0.11, tone:Lerp(ink, 0.65))
	end
	for i = 1, 2 do
		c:Line({ holes[i][1], holes[i][2], holes[i + 2][1], holes[i + 2][2] }, size * 0.1, thread)
	end
end

return {
	Turn = 0.1,

	Paint = function(c: any, look: any, rng: any)
		local ink = look.paint.ink
		local pink, mint, sun, lilac = look.paint.base, look.paint.second, look.paint.third, look.paint.accent
		local low, high, top = look.low, look.high, look.top
		local cloths = { pink, mint, sun, lilac, high:Lerp(top, 0.5) }
		local thread = Color3.fromRGB(255, 250, 238)
		Brushes.air(c, look, rng, {
			{ -90, pink:Lerp(WHITE, 0.3) },
			{ -20, look.ground },
			{ 4, look.ground:Lerp(WHITE, 0.3) },
			{ 22, low },
			{ 46, high },
			{ 70, top },
			{ 90, top:Lerp(lilac, 0.35) },
		})

		-- The blanket: long pillows of air that run up to the button, a valley and a seam between them.
		local FOLDS = 14
		local function valley(az: number, el: number): number
			-- 0 in a seam, 1 on a pillow. Diamonds: two families of lines that cross.
			local u, v = az / 360 * FOLDS, (el - 14) / 21
			local a, b = math.abs((u + v) % 1 - 0.5) * 2, math.abs((u - v) % 1 - 0.5) * 2
			return 1 - math.max(a, b)
		end
		c:Field(12, 80, 1.5, function(az, el)
			local far = valley(az, el)
			local fade = math.clamp((el - 14) / 16, 0, 1) * math.clamp((80 - el) / 8, 0, 1)
			if far < 0.32 then
				local tone = top:Lerp(ink, 0.3)
				return tone.R, tone.G, tone.B, (1 - far / 0.32) ^ 1.6 * 0.34 * fade
			end
			return 1, 1, 1, math.clamp((far - 0.42) * 1.2, 0, 1) * 0.3 * fade
		end)
		for i = 0, FOLDS - 1 do
			for _, way in { 1, -1 } do
				local points = {}
				for k = 0, 24 do
					local v = 0.35 + k / 24 * 2.75
					table.insert(points, (i + 0.5 + way * v) / FOLDS * 360)
					table.insert(points, 14 + v * 21)
				end
				sew(c, points, 1.15, 0.26, thread, 0.85)
			end
		end
		-- Little buttons where the seams cross.
		for row = 1, 2 do
			for i = 0, FOLDS - 1 do
				local az, el = (i + (if row == 1 then 0.5 else 0)) / FOLDS * 360, 14 + (row - 1) * 10.5 + 21
				if row == 1 or i % 2 == 0 then
					button(
						c,
						az + (if row == 1 then 0 else 0),
						el,
						1.05,
						cloths[(i + row) % 4 + 1]:Lerp(WHITE, 0.15),
						ink,
						thread
					)
				end
			end
		end

		-- And the great button overhead that holds it all.
		local rim = sun
		for i, ring in
			{
				{ 75, rim:Lerp(ink, 0.3), rim:Lerp(ink, 0.1) },
				{ 75.8, rim:Lerp(WHITE, 0.5), rim },
				{ 79.5, rim:Lerp(ink, 0.22), rim:Lerp(ink, 0.05) },
				{ 80.3, rim:Lerp(WHITE, 0.12), rim:Lerp(WHITE, 0.3) },
			}
		do
			c:Ridge({
				hang = true,
				low = ring[1],
				top = function()
					return ring[1]
				end,
				colour = ring[2],
				below = ring[3],
				fade = 2 + i,
			})
		end
		for i = 0, 3 do
			c:Disc(45 + i * 90, 86, 1.25, rim:Lerp(ink, 0.7))
		end
		for i = 0, 1 do
			local points = {}
			for k = -5, 5 do
				local far = k / 5 * 4
				table.insert(points, 45 + i * 90 + (if far < 0 then 180 else 0))
				table.insert(points, 90 - math.max(math.abs(far), 0.1))
			end
			for k = 1, #points - 3, 2 do
				if points[k] == points[k + 2] then
					c:Line({ points[k], points[k + 1], points[k + 2], points[k + 3] }, 1.1, thread)
				end
			end
		end

		-- A knitted rainbow: every band a row of loops.
		for i, tone in { pink, Color3.fromRGB(255, 190, 140), sun, mint, high:Lerp(top, 0.7), lilac } do
			local r = 38 - i * 2.1
			c:Arc(250, -8, r, 2.15, 10, 170, tone:Lerp(low, 0.12), 1)
			for a = 14, 166, 2.7 do
				local s, k = sin(rad(a)), cos(rad(a))
				local x, y = c:At(250, -8, k * r, s * r)
				c:Oval(x, y, 0.92, 0.42, tone:Lerp(WHITE, 0.42), 0.8, 0, a + 62)
			end
		end

		-- Pillows on the horizon: far ones pale, near ones with cloth you can feel.
		for row = 1, 4 do
			local near = row / 4
			local count = 17 - row * 2
			local lift = 11 - row * 4.6
			for i = 0, count - 1 do
				local tone = cloths[(i * 2 + row) % #cloths + 1]:Lerp(low, 0.62 * (1 - near))
				local az = (i + row * 0.37 + rng:Float(-0.2, 0.2)) / count * 360
				local wide = 360 / count * rng:Float(0.62, 0.86)
				local tall = rng:Float(6, 10.5) * (0.8 + 0.3 * near)
				local el = lift - 7
				c:Oval(az, el, wide, tall, tone:Lerp(ink, 0.16))
				local x, y = c:At(az, el, -0.3, 0.45)
				c:Oval(x, y, wide * 0.97, tall * 0.95, tone)
				c:Glow(x - wide * 0.25, y + tall * 0.55, wide * 0.7, tall * 0.6, WHITE, 0.38)
				-- Its print: dots, stripes or nothing.
				if (i + row) % 3 == 0 then
					for k = 0, 10 do
						local px, py =
							((k * 0.618) % 1 * 2 - 1) * wide * 0.7, (k % 4) / 4 * tall * 0.6 + tall * 0.18
						if (px / wide) ^ 2 + (py / tall) ^ 2 < 0.72 then
							local dx, dy = c:At(az, el, px, py)
							c:Disc(dx, dy, 0.42 + 0.35 * near, WHITE, 0.6)
						end
					end
				end
				-- Seams: along the edge, and one over the top.
				local points, over = {}, {}
				for k = 0, 24 do
					local a = pi * (0.04 + 0.92 * k / 24)
					local px, py = c:At(az, el, cos(a) * wide * 0.9, sin(a) * tall * 0.86)
					table.insert(points, px)
					table.insert(points, py)
					local t = k / 24
					px, py = c:At(az, el, sin(t * 2.2) * wide * 0.3 - wide * 0.12, tall * 0.93 * (1 - t))
					table.insert(over, px)
					table.insert(over, py)
				end
				sew(c, points, 0.8 + 0.35 * near, 0.17 + 0.12 * near, thread, 0.5 + 0.5 * near)
				if (i + row) % 3 == 1 then
					sew(c, over, 0.8 + 0.35 * near, 0.17 + 0.12 * near, thread, 0.5 + 0.5 * near)
				end
			end
		end

		-- Underneath: cushions all the way down.
		local el, size, row = -13, 4, 0
		while el > -80 do
			local round = math.max(cos(rad(el)), 0.12)
			local count = math.max(5, math.floor(360 * round / (size * 2.15)))
			for i = 0, count - 1 do
				local az = (i + (row % 2) * 0.5) / count * 360
				local tone = cloths[(i * 3 + row * 2 + (i // 4)) % #cloths + 1]:Lerp(WHITE, 0.16)
				local across, tall = 180 * round / count * 1.12, size * 0.95
				c:Oval(az, el - tall * 0.14, across, tall, tone:Lerp(ink, 0.26))
				c:Oval(az, el, across * 0.98, tall * 0.95, tone:Lerp(ink, 0.05))
				c:Oval(az, el + tall * 0.12, across * 0.84, tall * 0.72, tone:Lerp(WHITE, 0.16), 1, 0.35)
				local points = {}
				for k = 0, 20 do
					local a = k / 20 * 2 * pi
					local px, py = c:At(az, el, cos(a) * across * 0.8, sin(a) * tall * 0.78)
					table.insert(points, px)
					table.insert(points, py)
				end
				sew(c, points, size * 0.24, size * 0.06, thread, 0.9)
				if (i + row) % 3 == 0 then
					button(c, az, el, size * 0.24, cloths[(i + row) % 4 + 1], ink, thread)
				end
			end
			el -= size * 1.45
			size *= 1.2
			row += 1
		end
		for i, ring in { { -80, lilac }, { -83, pink:Lerp(WHITE, 0.3) }, { -87, sun } } do
			c:Ridge({
				top = function()
					return ring[1]
				end,
				low = -90,
				colour = ring[2]:Lerp(WHITE, 0.2),
				below = ring[2]:Lerp(ink, 0.15),
				fade = 4,
				line = 0.5,
				ink = if i == 1 then ring[2]:Lerp(ink, 0.3) else thread,
			})
		end

		-- Felt clouds, and what hangs from them on strings.
		for i = 1, 10 do
			local az, el2 = i * 36 + rng:Float(-9, 9), 15 + 22 * ((i * 0.618) % 1)
			local wide = if i % 3 == 0 then rng:Float(9.5, 12) else rng:Float(5, 8)
			for k = 1, 1 + i % 3 do
				local x = (k - (2 + i % 3) / 2) * wide * 0.5
				local ax, ay = c:At(az, el2, x, -wide * 0.2)
				local long = wide * (0.42 + 0.22 * ((i + k) % 3))
				local bx, by = c:At(az, el2, x, -wide * 0.2 - long)
				c:Line({ ax, ay, bx, by }, 0.16, ink:Lerp(low, 0.35))
				local tone = cloths[(i + k * 2) % 4 + 1]
				if (i + k) % 4 == 0 then
					c:Disc(bx, by, wide * 0.15, tone:Lerp(WHITE, 0.2))
					local cx, cy = c:At(bx, by, wide * 0.07, wide * 0.05)
					c:Disc(cx, cy, wide * 0.13, low:Lerp(high, 0.6))
				elseif (i + k) % 4 == 2 then
					felt(c, bx, by, Brushes.heart(1), wide * 0.13, rng:Float(-12, 12), tone, ink, thread)
				else
					local star = Brushes.star(5, 1, 0.56)
					felt(
						c,
						bx,
						by,
						star,
						wide * 0.17,
						rng:Float(-14, 14),
						if i % 2 == 0 then sun else tone,
						ink,
						thread
					)
				end
			end
			felt(
				c,
				az,
				el2,
				CLOUD,
				wide,
				rng:Float(-5, 5),
				if i % 4 == 1 then pink:Lerp(WHITE, 0.6) else Color3.fromRGB(255, 253, 248),
				ink:Lerp(high, 0.35),
				if i % 2 == 0 then pink else lilac
			)
			-- Some of them nap.
			if i % 3 == 0 then
				for side = -1, 1, 2 do
					local x, y = c:At(az, el2, side * wide * 0.2 - wide * 0.05, wide * 0.16)
					c:Arc(x, y, wide * 0.075, wide * 0.032, 195, 345, ink)
					x, y = c:At(az, el2, side * wide * 0.36 - wide * 0.05, wide * 0.05)
					c:Oval(x, y, wide * 0.08, wide * 0.055, pink, 0.8)
				end
				local x, y = c:At(az, el2, -wide * 0.05, wide * 0.08)
				c:Arc(x, y, wide * 0.05, wide * 0.028, 200, 340, ink)
			end
		end

		-- The needle: it goes in and out of the sky, and pulls a long red thread behind it.
		local seam, red = {}, pink:Lerp(Color3.fromRGB(226, 66, 104), 0.6)
		for k = 0, 90 do
			local t = k / 90
			table.insert(seam, 88 + t * 128)
			table.insert(seam, 40 + 9 * sin(t * 9) + 3 * sin(t * 23))
		end
		sew(c, seam, 2.3, 0.6, red:Lerp(ink, 0.25))
		sew(c, seam, 2.3, 0.44, red)
		local ex, ey = seam[#seam - 1], seam[#seam]
		local tipx, tipy = c:At(ex, ey, 11, 4.4)
		local steel = Color3.fromRGB(226, 232, 246)
		c:Line({ ex, ey, tipx, tipy }, 1.05, steel:Lerp(ink, 0.35))
		c:Line({ ex, ey, tipx, tipy }, 0.75, steel)
		local px, py = c:At(tipx, tipy, 1.9, 0.76)
		c:Line({ tipx, tipy, px, py }, 0.4, steel)
		local hx, hy = c:At(ex, ey, 0.9, 0.36)
		c:Oval(hx, hy, 1.1, 0.34, ink, 0.9, 0, 21)
	end,
}
