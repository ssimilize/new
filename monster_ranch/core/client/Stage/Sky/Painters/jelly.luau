--!native
-- Jelly Lagoon: the inside of a sweet. Goo hangs from straight above and drips, bubbles with little things in them hang
-- in pink light, puddings stand on the horizon and wobble, underneath a sea so smooth that it shines.

local Brushes = require(script.Parent.Parent.Brushes)

local WHITE = Color3.new(1, 1, 1)
local sin, cos, rad, sqrt, abs, pi = math.sin, math.cos, math.rad, math.sqrt, math.abs, math.pi

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local function apart(a: number, b: number): number
	return (a - b + 180) % 360 - 180
end

-- The lower edge of a curtain: drips { az, half width, length }, with a round end and a wide shoulder.
local function curtain(base: (number) -> number, drips: { { number } }): (number) -> number
	return function(az: number): number
		local low = base(az)
		local deepest = 0
		for _, drip in drips do
			local d = apart(az, drip[1])
			local u = abs(d) / drip[2]
			local down = 0
			if u < 1 then
				down = drip[3] * (0.62 + 0.38 * sqrt(1 - u * u)) * (1 - 0.18 * u)
			end
			if u < 3.2 then
				-- The shoulder: goo that has not decided yet.
				local s = 1 - u / 3.2
				down = math.max(down * (if u < 1 then 1 else 0), drip[3] * 0.62 * s * s * s * 1.25)
			end
			deepest = math.max(deepest, down)
		end
		return low - deepest
	end
end

local function bubble(
	c: any,
	az: number,
	el: number,
	r: number,
	tone: Color3,
	second: Color3,
	inside: (() -> ())?
)
	c:Glow(az, el, r * 1.25, r * 1.25, WHITE, 0.14, true)
	c:Disc(az, el, r, tone, 0.2)
	c:Glow(az, el - r * 0.35, r * 0.75, r * 0.6, second, 0.34)
	if inside then
		inside()
	end
	-- The skin: thick below, thin above, in two colours like oil on water.
	c:Arc(az, el, r * 0.965, r * 0.07, 0, 360, WHITE, 0.55)
	c:Arc(az, el, r * 0.9, r * 0.12, 205, 335, second, 0.6)
	c:Arc(az, el, r * 0.9, r * 0.07, 340, 390, tone, 0.8)
	c:Arc(az, el, r * 0.76, r * 0.15, 112, 160, WHITE, 0.95)
	local a, e = c:At(az, el, -r * 0.2, r * 0.77)
	c:Disc(a, e, r * 0.075, WHITE, 0.95)
	a, e = c:At(az, el, r * 0.5, -r * 0.52)
	c:Oval(a, e, r * 0.12, r * 0.06, WHITE, 0.6, 0.3, 45)
end

-- A pudding with a caramel hat, seen from the side: wide degrees across its foot.
local function pudding(
	c: any,
	az: number,
	low: number,
	wide: number,
	body: Color3,
	hat: Color3,
	face: Color3?
)
	local w, h = wide / 2, wide * 0.62
	local light, dark = body:Lerp(WHITE, 0.38), body:Lerp(rgb(0x5B1E66), 0.2)
	local function outline(grow: number): { number }
		local list = {}
		for i = 0, 40 do
			local t = i / 40
			local x, y
			if t < 0.3 then
				local k = t / 0.3
				x, y = -w + 0.26 * w * k ^ 0.8, h * 0.88 * k
			elseif t < 0.7 then
				local k = (t - 0.3) / 0.4 * pi
				x, y = -cos(k) * w * 0.74, h * 0.88 + sin(k) * h * 0.2
			else
				local k = (1 - t) / 0.3
				x, y = w - 0.26 * w * k ^ 0.8, h * 0.88 * k
			end
			table.insert(list, x * (1 + grow))
			table.insert(list, y * (1 + grow))
		end
		return list
	end
	c:Shape(az, low, outline(0.03), dark)
	c:Shape(az, low, outline(0), body)
	local a, e = c:At(az, low, w * 0.1, h * 0.22)
	c:Glow(a, e, w * 0.85, h * 0.4, light, 0.75)
	-- The caramel runs down in four tongues.
	local list = {}
	for i = 0, 20 do
		local k = i / 20 * pi
		table.insert(list, -cos(k) * w * 0.765)
		table.insert(list, h * 0.88 + sin(k) * h * 0.215)
	end
	for i = 0, 28 do
		local u = i / 28
		local x = w * 0.77 * (1 - 2 * u)
		table.insert(list, x)
		table.insert(list, h * (0.8 - 0.17 * abs(sin(u * pi * 4)) ^ 0.7 - 0.05 * sin(u * 9)))
	end
	c:Shape(az, low, list, hat)
	a, e = c:At(az, low, -w * 0.38, h * 0.95)
	c:Oval(a, e, w * 0.22, h * 0.045, WHITE, 0.9, 0.1, -8)
	a, e = c:At(az, low, -w * 0.7, h * 0.42)
	c:Oval(a, e, w * 0.05, h * 0.18, WHITE, 0.8, 0.1, -12)
	if face then
		for side = -1, 1, 2 do
			a, e = c:At(az, low, side * w * 0.26, h * 0.42)
			c:Oval(a, e, w * 0.075, w * 0.1, face)
			local p, q = c:At(a, e, -w * 0.02, w * 0.035)
			c:Disc(p, q, w * 0.03, WHITE)
			a, e = c:At(az, low, side * w * 0.46, h * 0.28)
			c:Oval(a, e, w * 0.09, w * 0.055, rgb(0xFF6FA8), 0.8)
		end
		c:Arc(az, low + h * 0.36, w * 0.1, w * 0.035, 200, 340, face)
	end
end

return {
	Turn = 0.03,

	Paint = function(c: any, look: any, rng: any)
		local teal, pink, lime, gold = look.paint.base, look.paint.second, look.paint.third, look.paint.accent
		local ink = look.paint.ink
		local peach = look.low
		Brushes.air(c, look, rng, {
			{ -90, teal:Lerp(rgb(0x1B62C8), 0.45) },
			{ -14, teal },
			{ -1, peach },
			{ 13, look.high:Lerp(peach, 0.35) },
			{ 34, look.high },
			{ 58, look.top },
			{ 90, look.top },
		})

		-- Light swims in the air like in thick syrup.
		c:Field(2, 70, 2, function(az, el)
			local x, y, z = Brushes.way(az, el)
			local swirl = Brushes.fbm(x * 1.6 + 3, y * 2.6, z * 1.6)
			local a = math.clamp(sin(swirl * 7 + el * 0.09) * 0.5 + 0.1, 0, 1) * 0.3
			return 1, 0.93, 0.9, a
		end)

		-- Far drips from the horizon of the ceiling, pale.
		local far, near = {}, {}
		for i = 0, 25 do
			far[i + 1] = { i * 14.1 + rng:Float(-4, 4), rng:Float(1.6, 3.4), rng:Float(5, 19) }
		end
		for i = 0, 12 do
			near[i + 1] = { i * 27.7 + rng:Float(-7, 7), rng:Float(3, 5.4), rng:Float(9, 29) }
		end
		local wave = c.wave(7, 5, 52, 58)
		local back = curtain(wave, far)
		local violet = look.top:Lerp(pink, 0.42)
		c:Ridge({
			top = back,
			low = 90,
			hang = true,
			colour = violet:Lerp(WHITE, 0.3),
			below = violet,
			fade = 9,
			alpha = 0.85,
		})
		for _, drip in far do
			local tip = back(drip[1])
			c:Line(
				{ drip[1] - drip[2] * 0.4, tip + 2.2, drip[1] - drip[2] * 0.42, tip + drip[3] * 0.5 },
				0.45,
				WHITE,
				0.55
			)
		end

		local base = c.wave(3, 4, 60, 67)
		local front = curtain(base, near)
		local goo, deep = pink, pink:Lerp(ink, 0.22)
		-- Its rim is the brightest: light collects in the ends of clear things.
		c:Ridge({
			top = front,
			low = 90,
			hang = true,
			colour = goo:Lerp(WHITE, 0.62),
			below = goo,
			fade = 3.4,
		})
		c:Ridge({
			top = function(az)
				return front(az) + 3.1
			end,
			low = 90,
			hang = true,
			colour = goo,
			below = deep,
			fade = 22,
		})
		for index, drip in near do
			local az, tip = drip[1], front(drip[1])
			local w = drip[2]
			-- A heavy round end.
			local r = w * 0.92 * cos(rad(tip + 2))
			c:Disc(az, tip + r * 0.75, r, goo:Lerp(WHITE, 0.5))
			c:Disc(az, tip + r * 0.8, r * 0.84, goo)
			c:Oval(az, tip + r * 1.6, r * 0.66, r * 0.9, goo)
			-- cos: a degree of azimuth is short up there
			local function side(el: number, share: number): number
				return az + w * share * (if el > 55 then 0.9 else 1)
			end
			local top = math.min(tip + drip[3] * 0.85, 66)
			c:Line(
				{ side(tip, -0.45), tip + r * 1.9, side(top, -0.5), (tip + top) / 2, side(top, -0.62), top },
				1,
				WHITE,
				0.92
			)
			c:Oval(side(tip, -0.42), tip + r * 0.95, r * 0.2, r * 0.32, WHITE, 0.95, 0.1, -20)
			c:Line({ side(tip, 0.5), tip + r * 1.8, side(top, 0.56), (tip + top) / 2 }, 0.55, gold, 0.75)
			c:Glow(az, tip + r * 0.45, r * 0.7, r * 0.55, gold, 0.75)
			-- What has just let go.
			if index % 2 == 0 then
				local el = tip - rng:Float(6, 11)
				if el > 12 then
					local r = 1.15 + w * 0.1
					c:Shape(az, el, { -r * 0.86, 0.4 * r, 0, 2.5 * r, r * 0.86, 0.4 * r }, goo)
					c:Disc(az, el, r, goo)
					c:Glow(az, el - r * 0.3, r * 0.6, r * 0.5, gold, 0.8)
					c:Oval(az - r * 0.4, el + r * 0.3, r * 0.2, r * 0.36, WHITE, 0.95, 0.1, -20)
				end
			end
		end
		-- Shine on the ceiling itself: long white bows overhead.
		for i = 1, 16 do
			local az, el = i * 22.5 + rng:Float(-6, 6), rng:Float(70, 83)
			c:Stroke(az, el, rng:Float(5, 11), 1, rng:Float(-24, 24), goo:Lerp(WHITE, 0.55), 0.55, i)
			c:Disc(az + 9, el - 2.6, rng:Float(0.4, 0.9), WHITE, 0.7)
		end

		-- Puddings on the horizon, the far ones pale.
		for i = 0, 15 do
			local tone = ({ pink, lime, teal, gold })[i % 4 + 1]
			pudding(
				c,
				i * 22.5 + rng:Float(-5, 5),
				-3,
				rng:Float(11, 19),
				tone:Lerp(WHITE, 0.34):Lerp(rgb(0xF3B4F0), 0.45),
				tone:Lerp(pink, 0.5):Lerp(rgb(0xF3B4F0), 0.4)
			)
		end
		c:Field(-6, 14, 2, function(_, el)
			return 1, 0.93, 0.8, math.clamp(1 - abs(el + 1) / 11, 0, 1) * 0.55
		end)
		for i, at in
			{
				{ 24, 23, teal, pink },
				{ 92, 17, gold, rgb(0xB4502E) },
				{ 148, 27, lime, pink },
				{ 226, 20, pink, rgb(0x7B2BA8) },
				{ 292, 25, teal, gold },
				{ 334, 14, gold, pink },
			}
		do
			pudding(
				c,
				at[1] :: number,
				-5,
				at[2] :: number,
				(at[3] :: any):Lerp(peach, 0.14),
				(at[4] :: any):Lerp(peach, 0.08),
				if i % 2 == 1 then ink else nil
			)
		end

		-- The sea: rows of smooth waves, each with light on its back.
		local tones =
			{ teal:Lerp(WHITE, 0.42), teal, teal:Lerp(rgb(0x1B8FE0), 0.4), teal:Lerp(rgb(0x1B62C8), 0.55) }
		local el, size = -3, 1
		for row = 1, 7 do
			local count = math.floor(44 / row ^ 0.55)
			local phase, lift = rng:Float(0, 6), 0.9 * size
			local tone = tones[math.min(4, 1 + row // 2)]
			local function top(az: number): number
				local a = rad(az) * count
				return el + lift * (abs(sin(a / 2 + phase)) ^ 0.75) + 0.3 * lift * sin(rad(az) * 5 + row)
			end
			c:Ridge({
				top = top,
				low = -90,
				colour = tone:Lerp(WHITE, 0.5),
				below = tone:Lerp(tones[math.min(4, 2 + row // 2)], 0.5),
				fade = 4 * size,
			})
			for k = 0, count - 1 do
				local az = math.deg((pi * (2 * k + 1) - 2 * phase) / count)
				if (k * 7 + row) % 3 ~= 0 then
					local e = top(az) - 0.75 * size
					c:Oval(az - 60 / count, e, 72 / count, 0.26 * size, WHITE, 0.85, 0.2)
				end
			end
			el -= 3.2 * size
			size *= 1.42
		end
		-- Wide mirrors of light under the feet.
		for i = 1, 26 do
			local az, down = i * 137.5, -rng:Float(34, 86)
			c:Glow(az, down, rng:Float(5, 12), rng:Float(1.4, 3), rgb(0xD8FFF4), 0.5)
		end
		for i = 1, 9 do
			local az, down = i * 40 + rng:Float(-9, 9), -rng:Float(26, 60)
			local tone = ({ pink, gold, lime })[i % 3 + 1]
			c:Glow(az, down - 1.4, 5, 2.4, ink, 0.28)
			c:Ball(az, down, rng:Float(1.6, 3), function(x, y, z)
				local light = 0.62 + 0.42 * y + 0.2 * z
				local spot = math.clamp((x * -0.5 + y * 0.6 + z * 0.62 - 0.93) * 30, 0, 1)
				return tone.R * light + spot, tone.G * light + spot, tone.B * light + spot
			end)
		end

		-- Bubbles. In the big ones somebody lives.
		for _ = 1, 64 do
			local az, up = rng:Float(0, 360), rng:Float(3, 50)
			local r = 0.35 + 1.5 * rng:Float(0, 1) ^ 3
			c:Disc(az, up, r, WHITE, 0.16)
			c:Arc(az, up, r * 0.94, r * 0.12, 0, 360, WHITE, 0.6)
			c:Arc(az, up, r * 0.66, r * 0.2, 110, 160, WHITE, 0.95)
		end
		local homes: { any } = {
			{ 58, 24, 8.2, teal, pink, "fish" },
			{ 119, 34, 6.4, gold, pink, "star" },
			{ 182, 22, 9, pink, teal, "house" },
			{ 262, 30, 7.4, lime, gold, "sock" },
			{ 316, 19, 5.4, teal, gold, "fish" },
			{ 12, 37, 5.8, pink, lime, "heart" },
		}
		for _, home in homes do
			local az, up, r = home[1], home[2], home[3]
			bubble(c, az, up, r, home[4], home[5], function()
				local s = r * 0.42
				if home[6] == "fish" then
					local a, e = c:At(az, up, s * 1.05, 0)
					c:Shape(
						a,
						e,
						{ -s * 0.2, 0, s * 0.6, s * 0.62, s * 0.45, 0, s * 0.6, -s * 0.62 },
						gold:Lerp(pink, 0.4)
					)
					c:Oval(az, up, s * 1.12, s * 0.76, gold)
					a, e = c:At(az, up, -s * 0.1, -s * 0.3)
					c:Oval(a, e, s * 0.7, s * 0.32, gold:Lerp(WHITE, 0.45), 0.8, 0.4)
					a, e = c:At(az, up, -s * 0.52, s * 0.14)
					c:Arc(a, e, s * 0.2, s * 0.1, 200, 340, ink) -- asleep
					a, e = c:At(az, up, -s * 0.4, -s * 0.2)
					c:Disc(a, e, s * 0.13, pink, 0.8)
				elseif home[6] == "star" then
					c:Shape(az, up, Brushes.star(5, s * 1.35, s * 0.72), gold)
					for side = -1, 1, 2 do
						local a, e = c:At(az, up, side * s * 0.3, s * 0.05)
						c:Oval(a, e, s * 0.1, s * 0.17, ink)
					end
					c:Arc(az, up - s * 0.12, s * 0.2, s * 0.08, 200, 340, ink)
				elseif home[6] == "heart" then
					c:Shape(az, up, Brushes.heart(s * 1.05), pink)
					local a, e = c:At(az, up, -s * 0.5, s * 0.42)
					c:Oval(a, e, s * 0.16, s * 0.28, WHITE, 0.9, 0.1, -35)
				elseif home[6] == "sock" then
					local sock = {
						-s * 0.5,
						s,
						s * 0.25,
						s,
						s * 0.25,
						-s * 0.05,
						s * 1.05,
						-s * 0.4,
						s * 1.1,
						-s * 0.85,
						s * 0.7,
						-s,
						-s * 0.2,
						-s * 0.85,
						-s * 0.5,
						-s * 0.3,
					}
					c:Shape(az, up, sock, WHITE)
					for k = 0, 2 do
						local y = s * (0.78 - k * 0.36)
						c:Shape(
							az,
							up,
							{ -s * 0.5, y, s * 0.25, y, s * 0.25, y - s * 0.17, -s * 0.5, y - s * 0.17 },
							if k == 1 then teal else pink
						)
					end
				else
					local w = s * 0.8
					c:Shape(az, up, { -w, -w, -w, w * 0.35, w, w * 0.35, w, -w }, WHITE)
					c:Shape(az, up, { -w * 1.3, w * 0.3, 0, w * 1.5, w * 1.3, w * 0.3 }, pink)
					c:Shape(
						az,
						up,
						{ -w * 0.22, -w, -w * 0.22, -w * 0.25, w * 0.22, -w * 0.25, w * 0.22, -w },
						ink
					)
					for side = -1, 1, 2 do
						local a, e = c:At(az, up, side * w * 0.58, -w * 0.12)
						c:Disc(a, e, w * 0.2, gold)
					end
				end
			end)
		end
	end,
}
