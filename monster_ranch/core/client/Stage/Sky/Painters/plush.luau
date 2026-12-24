--!native
-- Plush Hills: the sky is a clear blue quilt, padded, every pad lit from the upper left. A few clouds of cotton are sewn on it,
-- two of them nap. Hills of rose and blue pillows at the horizon, a wide stuffed blanket underneath. Calm on purpose: what flies
-- in front of it is rose and butter yellow.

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
		if dy < 0 then -- a flat foot from one end to the other
			local foot = 0.24 / -dy
			far = if math.abs(dx * foot) < 0.86 then foot else math.min(far, foot)
		end
		table.insert(CLOUD, dx * far)
		table.insert(CLOUD, dy * far)
	end
end

-- A cloud of cotton that was sewn on: shadow, body, its lobes one by one lit from the upper left, a seam inside the edge.
local LOBES = { { 0.68, 0.02, 0.32 }, { -0.56, 0.16, 0.36 }, { 0.36, 0.3, 0.36 }, { -0.12, 0.42, 0.4 } }
local function cotton(
	c: any,
	az: number,
	el: number,
	size: number,
	turn: number,
	shade: Color3,
	thread: Color3
)
	local function at(x: number, y: number): (number, number)
		local s, k = sin(rad(turn)) * size, cos(rad(turn)) * size
		return c:At(az, el, x * k - y * s, x * s + y * k)
	end
	local x, y = at(0.05, -0.1)
	c:Shape(x, y, CLOUD, shade, 0.34, turn, size * 1.03)
	c:Shape(az, el, CLOUD, shade:Lerp(WHITE, 0.45), 1, turn, size)
	x, y = at(-0.012, 0.03)
	c:Shape(x, y, CLOUD, shade:Lerp(WHITE, 0.78), 1, turn, size * 0.95)
	for _, lobe in LOBES do
		x, y = at(lobe[1] - lobe[3] * 0.24, lobe[2] + lobe[3] * 0.26)
		c:Glow(x, y, size * lobe[3] * 0.86, size * lobe[3] * 0.8, WHITE, 0.95)
	end
	sew(c, around(c, az, el, CLOUD, size * 0.84, turn), math.max(size * 0.085, 0.5), size * 0.03, thread, 0.9)
end

return {
	Turn = 0.1,

	Paint = function(c: any, look: any, rng: any)
		local ink, rose, butter = look.paint.ink, look.paint.base, look.paint.third
		local low, high, top = look.low, look.high, look.top
		local thread = Color3.fromRGB(255, 251, 242)
		local blue = top:Lerp(WHITE, 0.3)
		c:Sweep({
			{ -90, top:Lerp(WHITE, 0.52) },
			{ -30, top:Lerp(WHITE, 0.62) },
			{ -4, low:Lerp(blue, 0.25) },
			{ 6, low },
			{ 18, low:Lerp(high, 0.55) },
			{ 38, high },
			{ 64, top },
			{ 90, top },
		})

		-- The quilt: large pads, stuffed. Each is lit on its upper left and dim on its lower right; between them a seam.
		local PADS, TALL = 11, 27
		local dim = top:Lerp(ink, 0.34)
		c:Field(10, 88, 1.4, function(az, el)
			local u, v = az / 360 * PADS, (el - 10) / TALL
			local p, q = (u + v) % 1 - 0.5, (v - u) % 1 - 0.5 -- the two families of seams
			local across, up = p - q + 0.16, p + q - 0.22 -- to the right, upwards, from where the light falls on it
			local round = cos(pi * p) * cos(pi * q) -- 0 in the seams, 1 on top
			local fade = math.clamp((el - 12) / 18, 0, 1) * math.clamp((88 - el) / 16, 0, 1)
			local light = math.exp(-(across * across + up * up) * 5.5) * math.min(1, round * 2.4) * 0.42
			local shade = (1 - round) ^ 2.6 * 0.3
			if light > shade then
				return 1, 1, 1, (light - shade) * fade
			end
			return dim.R, dim.G, dim.B, (shade - light) * fade
		end)
		for i = 0, PADS - 1 do
			for _, way in { 1, -1 } do
				local points = {}
				for k = 0, 30 do
					local v = 0.12 + k / 30 * 2.5
					table.insert(points, (i + 0.5 + way * v) / PADS * 360)
					table.insert(points, 10 + v * TALL)
				end
				sew(c, points, 1.3, 0.2, thread, 0.5)
			end
		end
		-- Overhead they come together under one button, butter yellow.
		c:Ridge({
			hang = true,
			low = 82,
			top = function()
				return 82
			end,
			colour = butter:Lerp(ink, 0.16),
			below = butter:Lerp(ink, 0.05),
			fade = 2,
		})
		c:Ridge({
			hang = true,
			low = 82.8,
			top = function()
				return 82.8
			end,
			colour = butter:Lerp(WHITE, 0.4),
			below = butter,
			fade = 3,
		})
		for i = 0, 3 do
			c:Disc(45 + i * 90, 87.4, 0.85, butter:Lerp(ink, 0.6))
		end

		-- Clouds: few, large, each alone.
		for i, row in
			{
				{ 14, 33, 13 },
				{ 78, 22, 8 },
				{ 128, 46, 10 },
				{ 196, 28, 14 },
				{ 252, 50, 8.5 },
				{ 304, 24, 9.5 },
			}
		do
			local az, el, size = row[1], row[2], row[3]
			cotton(
				c,
				az,
				el,
				size,
				rng:Float(-5, 5),
				top:Lerp(ink, 0.12),
				if i % 2 == 0 then rose else blue:Lerp(top, 0.5)
			)
			if i == 1 or i == 4 then
				for side = -1, 1, 2 do
					local x, y = c:At(az, el, side * size * 0.2 - size * 0.05, size * 0.14)
					c:Arc(x, y, size * 0.08, size * 0.034, 195, 345, ink, 0.85)
					x, y = c:At(az, el, side * size * 0.36 - size * 0.05, size * 0.02)
					c:Oval(x, y, size * 0.085, size * 0.06, rose, 0.75)
				end
				local x, y = c:At(az, el, -size * 0.05, size * 0.05)
				c:Arc(x, y, size * 0.05, size * 0.028, 200, 340, ink, 0.85)
			end
		end

		-- Pillows at the horizon, two rows: far ones pale, near ones full. Rose and blue, one in seven yellow.
		for row = 1, 2 do
			local count = if row == 1 then 15 else 10
			for i = 0, count - 1 do
				local tone = if (i * 3 + row) % 7 == 0
					then butter
					elseif (i + row) % 2 == 0 then rose
					else blue:Lerp(top, 0.35)
				tone = tone:Lerp(low, if row == 1 then 0.62 else 0.3)
				local az = (i + row * 0.4 + rng:Float(-0.16, 0.16)) / count * 360
				local wide = 360 / count * rng:Float(0.66, 0.84)
				local tall = rng:Float(7, 10) * (if row == 1 then 0.9 else 1.15)
				local el = if row == 1 then 0.5 else -5
				c:Oval(az, el, wide, tall, tone:Lerp(ink, 0.2))
				local x, y = c:At(az, el, -wide * 0.02, tall * 0.05)
				c:Oval(x, y, wide * 0.96, tall * 0.94, tone)
				c:Glow(x - wide * 0.22, y + tall * 0.42, wide * 0.92, tall * 0.62, WHITE, 0.36)
				local points = {}
				for k = 0, 24 do
					local a = pi * (0.05 + 0.9 * k / 24)
					local px, py = c:At(az, el, cos(a) * wide * 0.88, sin(a) * tall * 0.84)
					table.insert(points, px)
					table.insert(points, py)
				end
				sew(c, points, 1 + 0.2 * row, 0.16 + 0.06 * row, thread, 0.8)
			end
		end

		-- Underneath: one wide blanket, pale, its pads larger the nearer they are.
		local far = top:Lerp(WHITE, 0.6)
		c:Ridge({
			top = function()
				return -11
			end,
			low = -90,
			colour = far:Lerp(low, 0.4),
			below = far,
			fade = 26,
		})
		-- It is stuffed as well: wide pads in rose and blue, no seam of them straight, for somebody lies under it.
		local BED, EDGE, WAVE = 1.25, 2, 0.18 -- a pad in heights of the eye, how many of them, how far a seam wanders
		c:Field(-90, -13, 1.4, function(az, el)
			local away = 1 / math.tan(rad(math.max(-el, 1)))
			local x, z = sin(rad(az)) * away, cos(rad(az)) * away
			local u, v = (x + WAVE * sin(z * 2.1)) / BED + 0.5, (z + WAVE * sin(x * 1.7 + 1)) / BED + 0.5
			local p, q = u % 1 - 0.5, v % 1 - 0.5
			local round = cos(pi * p) * cos(pi * q)
			local fade = math.clamp((-el - 13) / 14, 0, 1)
			local light = math.exp(-((p + 0.14) ^ 2 + (q - 0.16) ^ 2) * 7) * math.min(1, round * 2.4) * 0.62
			local shade = (1 - round) ^ 2.4 * 0.34
			local tone = if (math.floor(u) + math.floor(v)) % 2 == 0
				then rose:Lerp(WHITE, 0.42)
				else blue:Lerp(far, 0.25)
			tone = tone:Lerp(dim, shade):Lerp(WHITE, light * 0.6)
			return tone.R, tone.G, tone.B, 0.86 * fade
		end)
		for i = -EDGE, EDGE + 1 do
			for _, turned in { false, true } do
				local points = {}
				for k = -36, 36 do
					local s, t = (i - 0.5) * BED, k / 36 * (EDGE + 0.5) * BED
					local x = if turned then t else s - WAVE * sin(t * 2.1)
					local z = if turned then s - WAVE * sin(t * 1.7 + 1) else t
					local deep = -math.deg(math.atan2(1, sqrt(x * x + z * z)))
					if deep < -17 then
						table.insert(points, math.deg(math.atan2(x, z)))
						table.insert(points, deep)
					end
				end
				for n = 3, #points, 2 do -- never the long way round
					points[n] += math.round((points[n - 2] - points[n]) / 360) * 360
				end
				if #points >= 4 then
					sew(c, points, 1.8, 0.26, thread, 0.75)
				end
			end
		end
	end,
}
