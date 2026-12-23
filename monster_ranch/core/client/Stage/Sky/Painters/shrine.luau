--!native
-- Blossom Shrine: the evening of a festival, painted like the background of a hand-drawn film. No ink: that belongs to what
-- stands in front. Deep blue above, rose and gold along the horizon, clouds as high as mountains with a lit side and a cold
-- one, gates and roofs on far hills, and hundreds of paper lanterns that somebody let go down there.

local Brushes = require(script.Parent.Parent.Brushes)

local sin, cos, rad, floor, clamp, exp, noise =
	math.sin, math.cos, math.rad, math.floor, math.clamp, math.exp, math.noise

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local WHITE = Color3.new(1, 1, 1)
local NIGHT, DEEP = rgb(0x1A2370), rgb(0x2B3FA6)
local VIOLET, ROSE, PEACH = rgb(0x8A62CF), rgb(0xFF86AE), rgb(0xFFCFA0)
-- A cloud from its cold side to its edge in the light.
local COLD, HALF, WARM, EDGE = rgb(0x6A5FC4), rgb(0xB578D2), rgb(0xFF9FBE), rgb(0xFFE6CE)
local FLAME, GOLD, PAPER = rgb(0xFF7A2E), rgb(0xFFC04A), rgb(0xFFF0C4)
local LACQUER = rgb(0xE23A34)

local function smooth(from: number, to: number, x: number): number
	local u = clamp((x - from) / (to - from), 0, 1)
	return u * u * (3 - 2 * u)
end

-- One dome of a cloud: many balls with one light on all of them, so that it reads as one body.
local function dome(
	c: any,
	rng: any,
	az: number,
	el: number,
	x: number,
	y: number,
	w: number,
	h: number,
	far: number
)
	local puffs = {}
	local count = clamp(floor(w * 1.1), 12, 34)
	for i = 1, count do
		-- Along the edge first, for the outline; the rest fills it.
		local a = rad(rng:Float(-8, 188))
		local out = if i < count * 0.6 then rng:Float(0.82, 1) else rng:Float(0.1, 0.72)
		local r = w * (if out > 0.8 then rng:Float(0.1, 0.19) else rng:Float(0.2, 0.3))
		table.insert(
			puffs,
			{ x + cos(a) * (w * 0.5 - r * 0.5) * out, y + math.max(sin(a), 0) * (h - r) * out, r }
		)
	end
	table.insert(puffs, { x, y + h * 0.1, w * 0.36 })
	for index, pass in
		{
			{ 0.02, -0.06, 1, COLD },
			{ -0.1, 0.12, 0.95, HALF },
			{ -0.18, 0.26, 0.88, WARM },
			{ -0.26, 0.42, 0.7, EDGE },
		}
	do
		local colour = (pass[4] :: Color3):Lerp(VIOLET, far * 0.55):Lerp(PEACH, far * 0.1)
		for _, p in puffs do
			local up = (p[2] - y) / h
			local side = (p[1] - x) / w -- -0.5 where the light comes from
			-- Each tone reaches less far down, and less far round to the cold side.
			if index == 1 or up - side * 0.35 > 0.02 + (index - 2) * 0.23 then
				local a, e = c:At(az, el, p[1] + pass[1] * p[3], p[2] + pass[2] * p[3])
				c:Disc(a, e, p[3] * pass[3], colour)
			end
		end
	end
end

-- A cloud that towers: domes behind domes, the highest at the back, a flat veil of rain light at its foot.
local function tower(c: any, rng: any, az: number, el: number, wide: number, high: number, far: number)
	local lean = rng:Float(-0.12, 0.12)
	dome(c, rng, az, el, wide * lean, high * 0.42, wide * 0.52, high * 0.58, far)
	dome(c, rng, az, el, wide * (lean - 0.2), high * 0.3, wide * 0.44, high * 0.42, far)
	dome(c, rng, az, el, wide * (lean + 0.22), high * 0.2, wide * 0.5, high * 0.45, far)
	dome(c, rng, az, el, -wide * 0.3, 0, wide * 0.5, high * 0.36, far)
	dome(c, rng, az, el, wide * 0.34, -high * 0.02, wide * 0.42, high * 0.28, far)
	dome(c, rng, az, el, wide * 0.03, -high * 0.06, wide * 0.56, high * 0.32, far)
	c:Glow(az, el - wide * 0.04, wide * 0.85, wide * 0.26, ROSE:Lerp(PEACH, 0.45), 0.9)
end

-- A paper lantern in the sky: rounded box, the flame at its foot.
local BOX = { -0.62, -0.8, 0.62, -0.8, 0.8, 0.2, 0.66, 0.86, 0.3, 1, -0.3, 1, -0.66, 0.86, -0.8, 0.2 }
local function lantern(c: any, az: number, el: number, size: number, turn: number, far: number)
	local body = FLAME:Lerp(ROSE, far * 0.4)
	c:Glow(az, el, size * 4.4, size * 4.4, FLAME, 0.34 * (1 - far * 0.4))
	if size < 0.42 then
		c:Oval(az, el, size * 0.72, size, GOLD:Lerp(body, 0.35))
		c:Disc(az, el - size * 0.3, size * 0.45, PAPER)
		return
	end
	c:Shape(az, el, BOX, body, 1, turn, size)
	c:Shape(az, el, BOX, GOLD, 0.75, turn, size * 0.82)
	local a, e = c:At(az, el, 0, -size * 0.36)
	c:Oval(a, e, size * 0.5, size * 0.42, PAPER, 0.95, 0.7)
	if size > 0.95 then
		for k = -1, 1 do
			local x, y = c:At(az, el, k * size * 0.36, -size * 0.7)
			local u, v = c:At(az, el, k * size * 0.42, size * 0.86)
			c:Line({ x, y, u, v }, size * 0.05, body, 0.6)
		end
		c:Arc(az, el, size * 0.98, size * 0.09, 40, 140, LACQUER, 0.8)
	end
end

-- A gate on a far hill, in outline.
local function gate(c: any, az: number, el: number, size: number, colour: Color3)
	for _, part in
		{
			{ -0.52, 0, -0.38, 0, -0.34, 1, -0.44, 1 },
			{ 0.52, 0, 0.38, 0, 0.34, 1, 0.44, 1 },
			{ -0.6, 0.66, 0.6, 0.66, 0.6, 0.76, -0.6, 0.76 },
			{ -0.78, 1.16, -0.66, 0.96, 0, 0.92, 0.66, 0.96, 0.78, 1.16, 0.4, 1.09, 0, 1.07, -0.4, 1.09 },
		}
	do
		c:Shape(az, el, part, colour, 1, 0, size)
	end
end

-- A tower of roofs with light in its windows.
local function roofs(c: any, az: number, el: number, size: number, floors: number, colour: Color3)
	for i = 0, floors - 1 do
		local y, w = i * 0.62, 1 - i * 0.11
		local function at(points: { number }, tint: Color3)
			local moved = {}
			for k = 1, #points, 2 do
				moved[k], moved[k + 1] = points[k] * w * size, (points[k + 1] + y) * size
			end
			c:Shape(az, el, moved, tint)
		end
		at({ -0.42, 0, 0.42, 0, 0.42, 0.42, -0.42, 0.42 }, colour)
		at({ -0.3, 0.1, -0.06, 0.1, -0.06, 0.32, -0.3, 0.32 }, GOLD)
		at({ 0.06, 0.1, 0.3, 0.1, 0.3, 0.32, 0.06, 0.32 }, GOLD)
		at(
			{ -0.86, 0.5, -0.5, 0.36, 0.5, 0.36, 0.86, 0.5, 0.4, 0.5, 0.22, 0.66, -0.22, 0.66, -0.4, 0.5 },
			colour
		)
	end
	c:Line({ az, el + floors * 0.62 * size, az, el + (floors * 0.62 + 0.55) * size }, 0.07 * size, colour)
end

-- One petal, thrown by the wind.
local PETAL = { 0, -1, 0.5, -0.45, 0.62, 0.3, 0.26, 0.92, 0, 0.66, -0.26, 0.92, -0.62, 0.3, -0.5, -0.45 }

return {
	Turn = 0.1,

	Paint = function(c: any, look: any, rng: any)
		c:Sweep({
			{ -90, rgb(0x5B4BB0) },
			{ -42, rgb(0xA66BC4) },
			{ -10, rgb(0xFF9CB0) },
			{ 1, PEACH },
			{ 10, ROSE:Lerp(PEACH, 0.25) },
			{ 25, VIOLET },
			{ 46, DEEP },
			{ 74, NIGHT },
			{ 90, NIGHT },
		})

		-- ─── Stars, and the river they swim in ──────────────────────────────────
		local nx, ny, nz = Brushes.way(118, 40) -- the river goes round this pole
		c:Field(16, 90, 0.8, function(az, el)
			local x, y, z = Brushes.way(az, el)
			local off = math.deg(math.asin(clamp(x * nx + y * ny + z * nz, -1, 1)))
			local n = Brushes.fbm(x * 3.2 + 7, y * 3.2, z * 3.2)
			local band = exp(-((off + n * 9) / 13) ^ 2)
			local dark = smooth(0.1, 0.5, noise(x * 5 + 3, y * 5, z * 5)) * exp(-((off - 2) / 6) ^ 2)
			local light = band * (0.42 + 0.3 * n) * (1 - 0.6 * dark) * smooth(16, 42, el)
			local colour = rgb(0x7FA0FF):Lerp(rgb(0xFFB3E6), clamp(0.5 + n, 0, 1))
			return colour.R, colour.G, colour.B, clamp(light, 0, 0.62)
		end)
		Brushes.stars(c, rng, floor(520 * math.max(look.stars, 0.2) / 0.35), 24)

		-- ─── The clouds as high as mountains ────────────────────────────────────
		for i = 1, 7 do -- those behind, already lost in the violet
			tower(c, rng, i * 51.4 + rng:Float(-9, 9), 1, rng:Float(15, 22), rng:Float(13, 20), 0.8)
		end
		for i = 0, 3 do
			tower(c, rng, 28 + i * 90 + rng:Float(-12, 12), -3, rng:Float(34, 42), rng:Float(42, 56), 0)
		end
		for i = 0, 3 do
			tower(c, rng, 74 + i * 90 + rng:Float(-8, 8), -3, rng:Float(24, 30), rng:Float(20, 28), 0.25)
		end

		-- Long torn veils high up, lit from below.
		for i = 1, 14 do
			local az, el, long = i * 25.7 + rng:Float(-8, 8), rng:Float(38, 66), rng:Float(9, 21)
			local bend, tilt = rng:Float(-3, 3), rng:Float(-14, 14)
			for strand = 0, 2 do
				local points = {}
				local thick = rng:Float(0.35, 0.95)
				for side = 1, -1, -2 do
					for k = 0, 14 do
						local t = if side == 1 then k / 14 else 1 - k / 14
						local w = sin(t * math.pi) ^ 0.8
						table.insert(points, (t - 0.5) * long * (1 - strand * 0.2) + strand * 1.6)
						table.insert(points, bend * w + side * thick * w - strand * 1.7)
					end
				end
				c:Shape(az, el, points, HALF:Lerp(WARM, 0.25 + 0.25 * strand), 0.34, tilt)
			end
		end

		-- ─── Far hills ──────────────────────────────────────────────────────────
		local function hills(seed: number, low: number, high: number, sharp: number): (number) -> number
			return function(az)
				local a = rad(az)
				local x, y = cos(a), sin(a)
				local n = noise(x * sharp + seed, y * sharp, seed)
					+ 0.5 * noise(x * sharp * 2.3, y * sharp * 2.3 + seed, 4)
				local ridge = 1 - math.abs(noise(x * sharp * 1.4, y * sharp * 1.4, seed + 9)) * 2
				return low + (high - low) * clamp(0.42 + n * 0.55 + ridge * 0.22, 0, 1)
			end
		end
		local tops = {}
		for layer = 1, 3 do
			local near = layer / 3
			local top = hills(layer * 3.7, -4 - near * 3, 12 - near * 5, 2.1 + layer * 0.5)
			tops[layer] = top
			c:Ridge({
				top = top,
				low = -17,
				colour = VIOLET:Lerp(rgb(0x3B2E8C), near * 0.85):Lerp(ROSE, 0.24 * (1 - near)),
			})
			-- Who lives on them.
			for i = 1, 6 do
				local az = i * 60 + layer * 23 + rng:Float(-14, 14)
				local dark = rgb(0x4A2F94):Lerp(rgb(0x2C1E66), near)
				if (i + layer) % 3 == 0 then
					roofs(c, az, top(az) - 0.6, 1.5 + near * 1.5, rng:Int(3, 5), dark)
				else
					for k = 0, 2 do
						local a = az + k * (1.3 + near * 1.6)
						gate(
							c,
							a,
							top(a) - 0.4,
							(1.9 + near * 1.7) * (1 - k * 0.18),
							LACQUER:Lerp(dark, 0.32 - near * 0.2)
						)
					end
				end
				for k = 1, 4 do
					local a = az - 3 - k * 1.4 * (0.8 + near) + rng:Float(-0.4, 0.4)
					local size = (0.8 + near) * rng:Float(0.8, 1.3)
					c:Disc(a, top(a) + size * 0.7, size, rgb(0xD95C9E):Lerp(VIOLET, 0.4 - near * 0.3))
					c:Disc(
						a - size * 0.25,
						top(a) + size * 0.95,
						size * 0.62,
						rgb(0xFF9CC4):Lerp(VIOLET, 0.35 - near * 0.3)
					)
				end
			end
			local mist = ROSE:Lerp(PEACH, 0.45)
			c:Field(-18, 9, 0.6, function(az, el)
				local x, y, z = Brushes.way(az, el)
				local n = Brushes.fbm(x * 4 + layer * 5, y * 9, z * 4)
				return mist.R, mist.G, mist.B, smooth(5.5 - near * 4, -7 - near * 3, el + n * 5) * 0.95
			end)
		end

		-- ─── Underneath: evening mist, colder the deeper, and in it the people on their way to the feast ─────────
		do
			local el, size = -10, 1.3
			while el > -76 do
				local deep = smooth(-12, -62, el)
				c:Ridge({
					top = Brushes.bank(
						rng,
						math.max(7, floor(360 * cos(rad(el)) / (size * 3.1))),
						el - size * 1.2,
						el + size * 0.7
					),
					low = math.max(el - size * 3.4, -90),
					colour = rgb(0xFFA9BC):Lerp(rgb(0x7C6AE0), deep),
					below = rgb(0xB074D2):Lerp(rgb(0x3A3098), deep),
					fade = size * 2.6,
				})
				el -= size * 1.55
				size *= 1.24
			end
		end
		-- Each carries a lamp: processions that wind up from the depth to the horizon.
		for line = 1, 7 do
			local from, sway = line * 51.4 + rng:Float(-10, 10), rng:Float(20, 34)
			for k = 0, 64 do
				local t = k / 64
				local el = -76 + 64 * t ^ 0.75
				local az = from + sway * sin(t * 6.5 + line) + 26 * t
				local size = (0.62 - 0.44 * t) * rng:Float(0.8, 1.2)
				local a, e = c:At(az, el, rng:Float(-0.5, 0.5) * size, rng:Float(-0.5, 0.5) * size)
				c:Glow(a, e, size * 4.6, size * 3.4, FLAME, 0.42)
				c:Oval(a, e, size, size * 0.86, GOLD)
				c:Disc(a, e, size * 0.55, PAPER)
				if k % 13 == 6 then
					gate(c, a, e - size * 1.6, size * 6.4, LACQUER)
				end
			end
		end

		-- ─── The lanterns ───────────────────────────────────────────────────────
		-- They rise from five places, in long bows that the wind has bent; the higher, the further away.
		for stream = 0, 5 do
			local foot, lean = stream * 60 + rng:Float(-14, 14), rng:Float(-30, 30)
			for i = 1, 46 do
				local t = (i + rng:Float(-0.5, 0.5)) / 46
				local wide = 5 + 17 * t
				local az = foot + lean * t * t + 7 * sin(t * 5 + stream) + rng:Float(-wide, wide)
				local el = 3 + 62 * t ^ 0.9
				local size = (0.16 + 0.7 * rng:Float(0, 1) ^ 3.2) * (1.35 - 0.7 * t)
				lantern(c, az, el, size, rng:Float(-14, 14), 0.25 + 0.5 * t)
			end
		end
		for i = 1, 16 do -- and some that are close
			lantern(
				c,
				i * 22.5 + rng:Float(-8, 8),
				rng:Float(12, 58),
				rng:Float(1.05, 2),
				rng:Float(-16, 16),
				0
			)
		end

		-- ─── Wind, drawn with petals ────────────────────────────────────────────
		for gust = 1, 7 do
			local az, el = gust * 51.4 + rng:Float(-10, 10), rng:Float(16, 52)
			local long, swing, turn = rng:Float(26, 44), rng:Float(3, 7), rng:Float(-26, 26)
			local function way(t: number): (number, number)
				local x, y = (t - 0.5) * long, swing * sin(t * 4.4 + gust)
				local ct, st = cos(rad(turn)), sin(rad(turn))
				return c:At(az, el, x * ct - y * st, x * st + y * ct)
			end
			for i = 1, 62 do
				local t = rng:Float(0, 1)
				local a, e = way(t)
				local off = rng:Float(-1, 1)
				off = off * math.abs(off) * 3.4
				local size = rng:Float(0.16, 0.5) * (0.5 + sin(t * math.pi))
				a, e = c:At(a, e, off * 0.4, off)
				c:Shape(
					a,
					e,
					PETAL,
					(if i % 3 == 0 then rgb(0xFFE3EE) else rgb(0xFFA3C8)),
					0.92,
					rng:Float(0, 360),
					size
				)
			end
		end
	end,
}
