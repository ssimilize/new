--!native
-- Fluff Peaks: the inside of a very large coat. Overhead it turns in one wide whorl, like the crown of a head; clouds are curls
-- of fleece, the hills at the horizon are flocks that lie down, and underneath is more of the same, dusk blue. Morning light comes
-- from low on the left. Calm on purpose: what flies in front of it is cream, caramel and ginger.

local Brushes = require(script.Parent.Parent.Brushes)

local sin, cos, rad, clamp, min = math.sin, math.cos, math.rad, math.clamp, math.min
local sqrt, atan2, exp = math.sqrt, math.atan2, math.exp
local WHITE = Color3.new(1, 1, 1)

-- One curl of fleece: a ball whose wool winds to its middle, lit from the upper left.
local function curl(
	c: any,
	az: number,
	el: number,
	radius: number,
	light: Color3,
	shade: Color3,
	turn: number,
	hand: number
)
	c:Ball(az, el, radius, function(u, v, w)
		local r = sqrt(u * u + v * v)
		local wind = cos(atan2(v, u) * hand + r * 9.5 + turn)
		local k =
			clamp(0.56 - 0.34 * u + 0.42 * v + 0.12 * w + wind * 0.13 * min(1, r * 4) * (1.15 - r), 0, 1)
		return shade.R + (light.R - shade.R) * k,
			shade.G + (light.G - shade.G) * k,
			shade.B + (light.B - shade.B) * k
	end)
end

-- Wool that stands off the upper edge of a curl, so that nothing here ends in a line.
local LOCK = { -0.5, -0.35, -0.42, 0.3, -0.12, 0.8, 0.3, 1.1, 0.36, 0.4, 0.5, -0.35 }
local function fuzz(
	c: any,
	az: number,
	el: number,
	radius: number,
	light: Color3,
	shade: Color3,
	seed: number
)
	local count = math.max(9, math.floor(radius * 2.4 + 6))
	for i = 0, count do
		local a = rad(-14 + 208 * i / count) + 0.09 * sin(i * 5.3 + seed)
		local x, y = c:At(az, el, cos(a) * radius * 0.96, sin(a) * radius * 0.96)
		local k = clamp(0.6 - 0.34 * cos(a) + 0.36 * sin(a), 0, 1)
		local lean = math.deg(a) - 90 + 26 * sin(i * 2.7 + seed)
		c:Shape(x, y, LOCK, shade:Lerp(light, k), 1, lean, radius * (0.2 + 0.05 * sin(i * 3.9 + seed)))
	end
end

-- A cloud: curls side by side on a flat foot, { x, y, radius } from -1 to 1, far ones first.
local FLEECE = {
	{ 0.05, 0.36, 0.4 },
	{ -0.42, 0.24, 0.34 },
	{ 0.5, 0.22, 0.32 },
	{ -0.78, 0.04, 0.24 },
	{ 0.84, 0.02, 0.22 },
	{ -0.2, 0.06, 0.36 },
	{ 0.28, 0.04, 0.34 },
	{ -0.54, -0.04, 0.26 },
	{ 0.62, -0.05, 0.25 },
}

return {
	Turn = 0.1,

	Paint = function(c: any, look: any, rng: any)
		local paint = look.paint
		local lilac, rose, ink = paint.second, paint.third, paint.ink
		local low, high, top = look.low, look.high, look.top
		-- In the Deep Sky it is night, and down is not white.
		local day = clamp(look.ground.G * 1.6 - 0.55, 0.12, 1)
		local cream = low:Lerp(WHITE, 0.72 * day)
		local dusk = lilac:Lerp(ink, 0.2):Lerp(top, 0.25)

		c:Sweep({
			{ -90, dusk },
			{ -24, dusk:Lerp(lilac, 0.4) },
			{ -5, low:Lerp(rose, 0.3) },
			{ 5, low:Lerp(rose, 0.12) },
			{ 17, low:Lerp(high, 0.45) },
			{ 36, high },
			{ 62, top },
			{ 90, top:Lerp(ink, 0.1) },
		})

		-- The whorl overhead: seven soft arms, and finer strands in them.
		local deep, pale = top:Lerp(ink, 0.3), top:Lerp(WHITE, 0.6 * day)
		c:Field(20, 90, 1.2, function(az, el)
			local away = 90 - el
			local x, y, z = Brushes.way(az, el)
			local bend = Brushes.fbm(x * 1.6 + 5, y * 1.6, z * 1.6)
			local a = rad(az) + away * 0.034 + bend * 0.5
			local arm = cos(a * 7)
			local hair = cos(a * 28 + bend * 3) * clamp((away - 10) / 26, 0, 1)
			local k = arm * 0.7 + hair * 0.3
			local fade = clamp((el - 20) / 22, 0, 1) * clamp(away / 7, 0.25, 1)
			if k > 0 then
				return pale.R, pale.G, pale.B, k * 0.42 * fade
			end
			return deep.R, deep.G, deep.B, -k * 0.24 * fade
		end)
		if day < 0.6 then
			Brushes.stars(c, rng, 260, 8)
		end

		-- Clouds: few and large, each alone.
		for i, row in
			{
				{ 20, 34, 13 },
				{ 84, 21, 8 },
				{ 134, 45, 10.5 },
				{ 201, 29, 14 },
				{ 258, 48, 9 },
				{ 312, 23, 9.5 },
			}
		do
			local light, shade = cream:Lerp(WHITE, 0.3 * day), lilac:Lerp(high, 0.35):Lerp(rose, 0.18)
			local size, turn = row[3], rng:Float(-7, 7)
			local s, k = sin(rad(turn)) * size, cos(rad(turn)) * size
			for n, p in FLEECE do
				local x, y = p[1] * (if i % 2 == 0 then -1 else 1), p[2]
				local az, el = c:At(row[1], row[2], x * k - y * s, x * s + y * k)
				fuzz(c, az, el, p[3] * size, light, shade, n)
				curl(c, az, el, p[3] * size, light, shade, n * 2.1, if n % 2 == 0 then 1 else -1)
			end
		end

		-- The peaks: wool that was piled up, cream where the sun comes first, blue at the foot.
		for i, row in
			{
				{ 48, 15, 25 },
				{ 70, 11, 16 },
				{ 116, 13, 20 },
				{ 165, 15, 27 },
				{ 188, 10, 15 },
				{ 232, 14, 22 },
				{ 290, 15, 26 },
				{ 336, 12, 18 },
			}
		do
			local wide, tall = row[2], row[3]
			for level = 0, 6 do
				local up = level / 6
				local half = wide * (1 - up) ^ 0.8
				local count = math.max(1, math.floor(half / wide * 5 + 0.5))
				local light = cream:Lerp(WHITE, 0.4 * up * day):Lerp(rose, 0.16 * (1 - up))
				local shade = lilac:Lerp(low, 0.3 + 0.2 * up):Lerp(high, 0.25)
				for k = 0, count - 1 do
					local x = if count == 1 then 0 else (k / (count - 1) * 2 - 1) * half * 0.82
					local size = wide * (0.32 - 0.1 * up) * (1 + 0.12 * sin(k * 3 + level + i))
					local az, el = c:At(row[1], -4, x + 0.8 * sin(level * 2 + i), up * tall)
					fuzz(c, az, el, size, light, shade, k + level)
					curl(
						c,
						az,
						el,
						size,
						light,
						shade,
						k * 1.7 + level,
						if (k + level) % 2 == 0 then 1 else -1
					)
				end
			end
		end

		-- Flocks at the horizon, three rows: the far one lies in the light, the near one in its own shade.
		for row = 1, 3 do
			local count = ({ 34, 26, 19 })[row]
			local light = cream:Lerp(rose, 0.1 * row)
			local shade = low:Lerp(rose, 0.5):Lerp(dusk, 0.3 * row - 0.12)
			for i = 0, count - 1 do
				local az = (i + 0.5 * (row % 2) + rng:Float(-0.2, 0.2)) / count * 360
				local size = 360 / count * rng:Float(0.62, 0.86)
				local hill = 2.6 * sin(rad(az * 3 + row * 70)) + 1.6 * sin(rad(az * 7 + row * 40))
				local el = ({ 0.5, -4.5, -11.5 })[row] + hill
				fuzz(c, az, el, size, light, shade, i)
				curl(c, az, el, size, light, shade, rng:Float(0, 6), if i % 2 == 0 then 1 else -1)
			end
		end

		-- Underneath: a floor of curls, larger the nearer they are.
		local bright = lilac:Lerp(WHITE, 0.42 * day):Lerp(rose, 0.12)
		c:Field(-90, -9, 0.75, function(az, el)
			local away = 1 / math.tan(rad(math.max(-el, 1)))
			local x, z = sin(rad(az)) * away * 1.15, cos(rad(az)) * away * 1.15
			local p, q = math.floor(x), math.floor(z)
			-- Each curl gives its light by how near it is: no seam between two of them, wool runs into wool.
			local k, whole, best, second = 0, 0, 9, 9
			for i = p - 1, p + 1 do
				for j = q - 1, q + 1 do
					local n = i * 12.9 + j * 78.2
					local dx = x - i - 0.5 - 0.4 * sin(n * 1.7)
					local dz = z - j - 0.5 - 0.4 * sin(n * 2.9 + 1)
					local far = sqrt(dx * dx + dz * dz)
					if far < best then
						second, best = best, far
					elseif far < second then
						second = far
					end
					local wind = cos(atan2(dz, dx) * (if sin(n) > 0 then 1 else -1) + far * 15 + n)
					local own = 0.44
						+ 0.34 * (1 - far)
						+ 0.26 * wind * min(1, far * 5)
						+ 0.22 * (dx * 0.6 - dz * 0.8)
					local weight = exp(-14 * far)
					k += own * weight
					whole += weight
				end
			end
			k = k / whole * (0.62 + 0.38 * (1 - exp(-(second - best) * 7)))
			k = clamp(k, 0, 1)
			local r, g, b =
				dusk.R + (bright.R - dusk.R) * k,
				dusk.G + (bright.G - dusk.G) * k,
				dusk.B + (bright.B - dusk.B) * k
			return r, g, b, clamp((-el - 9) / 13, 0, 1)
		end)
	end,
}
