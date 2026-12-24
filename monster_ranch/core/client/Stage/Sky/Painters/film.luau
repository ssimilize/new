--!native
-- Film City: night at the pictures, 1930. The dome is the title card itself: dark rings one behind the other, each with a lit
-- edge, and in the middle, straight overhead, the moon winks. A skyline that dances, stars and clouds that hang on strings, a
-- strip of film that got away; underneath the streets of the city at night, wound like a reel.

local Brushes = require(script.Parent.Parent.Brushes)

local sin, cos, rad, floor, clamp, exp = math.sin, math.cos, math.rad, math.floor, math.clamp, math.exp

local MOON = 13 -- degrees from its middle to its edge
local RING = 9.5 -- from one ring of the card to the next

local function smooth(from: number, to: number, x: number): number
	local u = clamp((x - from) / (to - from), 0, 1)
	return u * u * (3 - 2 * u)
end

-- A house of the skyline: steps up to a needle, bent like rubber. at(x, y) maps the straight house to the crooked one.
local function house(rng: any, wide: number, tall: number): (any, { number })
	local bend, belly = rng:Float(-0.2, 0.2), rng:Float(0.02, 0.09)
	local function at(x: number, y: number): (number, number)
		local up = y / tall
		return x * (1 + belly * sin(up * math.pi)) + bend * tall * up * up, y
	end
	local steps = rng:Int(2, 4)
	local right = {}
	local w, y = wide / 2, 0
	for i = 1, steps do
		local to = tall * (0.52 + 0.4 * (i - 1) / steps + 0.1 * i / steps)
		for k = 0, 3 do
			table.insert(right, { w, y + (to - y) * k / 3 })
		end
		y = to
		w *= rng:Float(0.58, 0.76)
	end
	if rng:Chance(0.6) then
		table.insert(right, { w * 0.5, y })
		table.insert(right, { w * 0.12, tall * 1.12 })
		table.insert(right, { w * 0.05, tall * 1.3 })
	else
		for k = 0, 4 do
			local a = k / 5 * math.pi / 2
			table.insert(right, { w * 0.95 * cos(a), y + w * 0.95 * sin(a) })
		end
	end
	local points = {}
	for _, p in right do
		local px, py = at(p[1], p[2])
		table.insert(points, px)
		table.insert(points, py)
	end
	for i = #right, 1, -1 do
		local px, py = at(-right[i][1], right[i][2])
		table.insert(points, px)
		table.insert(points, py)
	end
	return at, points
end

return {
	Turn = 0.06,

	Paint = function(c: any, look: any, rng: any)
		local ink = look.paint.ink:Lerp(look.top, 0.35)
		local paper = look.paint.third
		local mid = look.high:Lerp(look.low, 0.5)
		local haze = look.ground

		-- ─── The card ───────────────────────────────────────────────────────────
		c:Sweep({ { -90, haze }, { 0, haze }, { 90, look.top } })
		-- The moon's face, seen from below; +y is where its forehead is. Tone of a spot, or nothing outside.
		local function moon(x: number, y: number): number?
			local far = math.sqrt(x * x + y * y)
			if far > MOON + 0.55 then
				return nil
			elseif far > MOON - 0.25 then
				return 0.02
			end
			-- Its shaded side.
			local tone = 0.97 - 0.3 * smooth(MOON * 0.7, MOON * 1.05, math.sqrt((x + 3) ^ 2 + (y - 3) ^ 2))
			for side = -1, 1, 2 do
				local ex, ey = (x - side * 4.1) / 2.3, (y - 2.6) / 3.7
				if side < 0 then
					local eye = ex * ex + ey * ey
					if eye < 1.22 then
						tone = if eye < 1 then 1 else 0.02
						local px, py = (x + 3.8) / 1.45, (y - 1.8) / 2.5
						-- A pie eye: the slice that is missing looks up.
						local slice = math.atan2(py, px)
						if px * px + py * py < 1 and not (slice > 0.35 and slice < 1.15) then
							tone = 0.02
						end
					end
				else
					-- The other one winks.
					local lid = y - (1.6 + 1.5 * math.sqrt(math.max(0, 1 - ((x - 4.2) / 2.9) ^ 2)))
					if math.abs(x - 4.2) < 2.9 and math.abs(lid) < 0.36 then
						tone = 0.02
					end
				end
				local cx, cy = x - side * 7.6, y + 2.4
				if cx * cx + cy * cy < 3.2 then
					tone = 0.66
				end
			end
			local nose = (x / 1.5) ^ 2 + ((y + 0.6) / 1.05) ^ 2
			if nose < 1 then
				tone = if nose > 0.62 then 0.02 else 0.55
			end
			-- A grin that goes up on the side that winks, open.
			local bow = -4.2 + 0.06 * x * x + 0.05 * x
			local low = -7.8 + 0.155 * x * x
			if math.abs(x) < 6 and y < bow and y > low then
				tone = if y < low + 1.3 and math.abs(x) < 3 then 0.6 else 0.03
			elseif math.abs(x) < 6.8 and math.abs(y - bow) < 0.32 then
				tone = 0.02
			end
			return tone
		end
		c:Field(-24, 90, 0.35, function(az, el)
			local far, a = 90 - el, rad(az)
			local face = far < MOON + 1 and moon(far * sin(a), -far * cos(a)) or nil
			local tone
			if face then
				tone = face
			else
				-- Each ring is light at its inner edge and falls into the dark of the next.
				local out = far - MOON
				local step = out / RING
				local share = step - floor(step)
				local light = exp(-(out / 34) ^ 2)
				tone = 0.035 + (1 - share) ^ 1.7 * smooth(0, 0.05, share) * (0.05 + 0.62 * light)
				-- Rays behind it, wide and narrow in turn.
				local wave = sin(a * 12) + 0.45 * sin(a * 24 + 1.2)
				tone *= 0.72 + 0.5 * smooth(-0.15, 0.15, wave)
			end
			-- Lamplight of the city along the horizon.
			tone += (0.6 - tone) * 0.75 * exp(-((el + 4) / 9) ^ 2)
			local colour = look.top:Lerp(paper, clamp(tone, 0, 1))
			return colour.R, colour.G, colour.B, 1
		end)

		-- ─── Lamps that search the sky ──────────────────────────────────────────
		for i = 1, 7 do
			local az, turn = i * 51 + rng:Float(-12, 12), rng:Float(-26, 26)
			for _, long in { 5, 6, 7, 8 } do
				local beam = {}
				for k = 0, long do
					table.insert(beam, -(0.3 + k * 0.8))
					table.insert(beam, k * 8)
				end
				for k = long, 0, -1 do
					table.insert(beam, 0.3 + k * 0.8)
					table.insert(beam, k * 8)
				end
				c:Shape(az, -6, beam, paper, 0.045, turn)
			end
		end

		-- ─── The strip of film that got away ────────────────────────────────────
		do
			local function edge(u: number, side: number): (number, number)
				local x = 118 + u * 74
				local y = 41 + 11 * sin(u * 5.4 + 0.5) + side * (4.3 + 0.9 * sin(u * 9))
				return x + side * 1.8 * cos(u * 5.4), y
			end
			local function band(
				from: number,
				to: number,
				low: number,
				high: number,
				colour: Color3,
				parts: number
			)
				local list = {}
				for k = 0, parts do
					local x, y = edge(from + (to - from) * k / parts, high)
					table.insert(list, x)
					table.insert(list, y)
				end
				for k = parts, 0, -1 do
					local x, y = edge(from + (to - from) * k / parts, low)
					table.insert(list, x)
					table.insert(list, y)
				end
				c:Fill(list, colour)
			end
			band(-0.004, 1.004, -1.1, 1.1, paper, 60)
			band(0, 1, -1, 1, ink, 60)
			for i = 0, 43 do
				local u = (i + 0.28) / 44
				band(u, u + 0.011, 0.75, 0.9, paper, 1)
				band(u, u + 0.011, -0.9, -0.75, paper, 1)
			end
			for i = 0, 8 do
				local u = (i + 0.09) / 9
				band(u, u + 0.092, -0.6, 0.6, mid:Lerp(paper, 0.3 + 0.35 * (i % 2)), 5)
				-- A pet jumps, picture by picture.
				local x, low = edge(u + 0.046, -0.52)
				local y = low + 1 + 2.3 * sin((i % 5) / 4 * math.pi)
				c:Oval(x, y, 1.15, 0.95, ink)
				c:Disc(x + 0.5, y + 0.9, 0.72, ink)
				for side = -1, 1, 2 do
					c:Shape(x + 0.5 + side * 0.4, y + 1.35, { -0.3, 0, 0.3, 0, side * 0.12, 0.75 }, ink)
				end
				c:Disc(x + 0.75, y + 1, 0.16, paper)
			end
		end

		-- ─── What hangs from the ceiling ────────────────────────────────────────
		-- Up there they are lost in the dark.
		local function hang(az: number, el: number)
			for k = 1, 4 do
				local from = el + (79 - el) * (k - 1) / 4
				c:Line({ az, from, az, el + (79 - el) * k / 4 }, 0.13, paper, 0.62 - 0.14 * k)
			end
		end
		for i = 1, 7 do
			local az, el, size = i * 51.4 + rng:Float(-9, 9), rng:Float(19, 32), rng:Float(4.6, 8)
			for side = -1, 1, 2 do
				hang(az + side * size * 0.5, el + 1)
			end
			Brushes.cloud(c, az, el, size, Brushes.puffs(rng, 5), {
				body = look.low:Lerp(paper, 0.55),
				shade = mid,
				ink = ink,
				line = 0.32,
			})
			-- A curl, as the draughtsmen drew them.
			local curl = {}
			for k = 0, 22 do
				local t = k / 22
				local a, e = c:At(
					az,
					el,
					size * (0.1 + 0.3 * (1 - t * 0.8) * cos(t * 8 + 2.6)),
					size * (0.34 + 0.24 * (1 - t * 0.8) * sin(t * 8 + 2.6))
				)
				table.insert(curl, a)
				table.insert(curl, e)
			end
			c:Line(curl, 0.24, ink)
		end
		for i = 1, 30 do
			local az = i * 12 + rng:Float(-3, 3)
			local el, size = rng:Float(26, 64), rng:Float(0.9, 2.9)
			hang(az, el)
			c:Glow(az, el, size * 2.4, size * 2.4, paper, 0.4)
			local turn = rng:Float(-14, 14)
			c:Shape(az, el, Brushes.star(5, size * 1.2, size * 0.56), ink, 1, turn)
			c:Shape(az, el, Brushes.star(5, size, size * 0.46), paper, 1, turn)
			if size > 1.7 then
				for side = -1, 1, 2 do
					local a, e = c:At(az, el, side * size * 0.19, size * 0.08)
					c:Oval(a, e, size * 0.08, size * 0.15, ink)
				end
			end
		end

		-- ─── The town ───────────────────────────────────────────────────────────
		-- Far houses are only steps in the haze.
		for layer = 1, 2 do
			local tops, at = {}, 0
			while at < 360 do
				local wide = rng:Float(2.6, 6.5)
				table.insert(tops, { at, rng:Float(0.25, 1) ^ 1.4, wide })
				at += wide
			end
			local count = #tops
			c:Ridge({
				top = function(az)
					az %= 360
					local low, high = 1, count
					while low < high do
						local half = (low + high + 1) // 2
						if tops[half][1] <= az then
							low = half
						else
							high = half - 1
						end
					end
					local one = tops[low]
					local u = math.abs((az - one[1]) / one[3] * 2 - 1)
					local step = if u < 0.12 then 1.25 elseif u < 0.45 then 1 elseif u < 0.8 then 0.8 else 0.62
					return -4 + (17 - layer * 4) * one[2] * step
				end,
				low = -22,
				colour = look.low:Lerp(ink, 0.12 + 0.24 * layer),
				below = haze,
				fade = 16,
			})
		end
		-- The near ones dance, and some look up.
		local row = {}
		for i = 1, 26 do
			row[i] = {
				az = i * 360 / 26 + rng:Float(-3.4, 3.4),
				wide = rng:Float(6, 10.5),
				tall = rng:Float(13, 27),
				face = i % 3 == 0,
			}
		end
		for _, one in row do
			local at, points = house(rng, one.wide, one.tall)
			local az, el = one.az, -12
			local lean = rng:Float(-5, 5)
			c:Shape(az, el - 0.2, points, paper, 0.9, lean, 1.035)
			c:Shape(az, el, points, ink:Lerp(mid, 0.1), 1, lean)
			local cs, sn = cos(rad(lean)), sin(rad(lean))
			local function spot(x: number, y: number): (number, number)
				local px, py = at(x, y)
				return c:At(az, el, px * cs - py * sn, px * sn + py * cs)
			end
			local columns = floor(one.wide / 1.75)
			for r = 0, floor(one.tall * 0.5 / 2.3) do
				for k = 1, columns do
					local y = 5 + r * 2.3
					if rng:Chance(0.6) and not (one.face and y > one.tall * 0.27) then
						local a, e = spot((k - (columns + 1) / 2) * 1.55, y)
						c:Shape(
							a,
							e,
							{ -0.42, -0.62, 0.42, -0.62, 0.42, 0.62, -0.42, 0.62 },
							paper,
							0.88,
							lean
						)
					end
				end
			end
			if one.face then
				local size = one.wide * 0.15
				for side = -1, 1, 2 do
					local a, e = spot(side * size * 1.12, one.tall * 0.42)
					c:Oval(a, e, size, size * 1.5, paper)
					c:Oval(a, e + size * 0.35, size * 0.58, size * 0.95, ink)
					c:Shape(a, e + size * 0.35, { 0, 0, size * 0.2, size, size * 0.75, size * 0.55 }, paper)
				end
				local a, e = spot(0, one.tall * 0.42 - size * 1.7)
				c:Arc(a, e + size * 0.8, size * 1.15, size * 0.3, 205, 335, paper)
			end
		end

		-- ─── Underneath ─────────────────────────────────────────────────────────
		-- The city from above: blocks in the dark, streets around and outwards, lamps along them, windows, a few cars.
		c:Field(-90, -10, 0.35, function(az, el)
			local far, a = 90 + el, (az % 360) / 360
			local row = floor(far / 9.5)
			local inner = far / 9.5 - row
			local tone
			if row == 0 then
				-- The square in the middle, with a fountain of light.
				tone = 0.2 + 0.75 * exp(-(far / 2.6) ^ 2) + (if inner > 0.88 then 0.35 else 0)
			else
				local blocks = 5 * 2 ^ math.min(3, row // 2 + 1)
				local along = a * blocks
				local column = floor(along)
				along -= column
				-- Degrees to the next street outwards.
				local wide = 2 * math.pi * far / blocks
				local side = math.min(along, 1 - along) * wide
				local round = math.min(inner, 1 - inner) * 9.5
				local street = math.min(side, round)
				local x, y = (along - 0.5) * wide, inner * 9.5
				if street < 0.8 then
					tone = 0.17
					-- Two lamps a block on the kerb, and the light they throw.
					local lamp = if round < side
						then ((along * 2) % 1 - 0.5) * wide / 2
						else ((inner * 2) % 1 - 0.5) * 9.5 / 2
					tone += 0.8 * exp(-(lamp * lamp + (street - 0.45) ^ 2) / 0.3)
				else
					-- Whoever looks straight down at towers sees them lean away: first a wall with its windows, then the roof.
					local seed = (row * 37 + column * 101) % 17
					local wall = 0.8 + 7.9 * (0.3 + 0.12 * (seed % 4))
					local edge = 0.8 + 0.3
					if y < wall then
						tone = 0.05
						local wx, wy = (x + 40) / 1.25, (y - 0.8) / 1.35
						local lit = (floor(wx) * 7 + floor(wy) * 13 + seed * 5) % 5 < 3
						if
							math.abs(wx % 1 - 0.5) < 0.3
							and math.abs(wy % 1 - 0.5) < 0.32
							and side > 1.2
							and wall - y > 0.5
						then
							tone = if lit then 0.86 else 0.16
						end
					else
						tone = 0.2 + 0.07 * (seed % 3)
						-- A water tank, or a hatch.
						local tx, ty = x - (seed % 5 - 2) * 0.6, y - (wall + 8.7) / 2
						local tank = tx * tx + ty * ty
						if seed % 3 == 0 and tank < 1.7 then
							tone = if tank > 1 then 0.03 else 0.5
						end
						if y - wall < 0.4 then
							tone = 0.72
						end
					end
					if street < edge then
						tone = 0.42 -- the rim of the block, as everything here has one
					end
				end
			end
			-- Far streets sink into the steam.
			local colour = look.top:Lerp(paper, clamp(tone, 0, 1)):Lerp(haze, smooth(-34, -14, el))
			return colour.R, colour.G, colour.B, 1
		end)
		-- Steam between the last roofs and the houses on the horizon.
		c:Ridge({
			top = Brushes.bank(rng, 34, -17, -13),
			low = -40,
			colour = haze:Lerp(paper, 0.22),
			below = haze:Lerp(ink, 0.3),
			fade = 9,
			alpha = 0.75,
		})
	end,
}
