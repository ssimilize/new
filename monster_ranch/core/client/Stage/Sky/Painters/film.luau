--!native
-- Film City: the whole sky is a title card of 1930. Rings on one side, art deco rays on the other, a skyline that dances,
-- stars and clouds that hang on strings, the countdown of the reel, and a strip of film that got away.

local Brushes = require(script.Parent.Parent.Brushes)

local sin, cos, rad, floor, clamp, exp = math.sin, math.cos, math.rad, math.floor, math.clamp, math.exp

local RINGS = { 24, 36 } -- where the title card has its middle: azimuth, elevation
local FAN = { 204, -9 } -- and the rays
local COUNT = { 292, 37 } -- the countdown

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
		local rx, ry, rz = Brushes.way(RINGS[1], RINGS[2])
		local fx, fy, fz = Brushes.way(FAN[1], FAN[2])
		local ux, uy, uz = 0, 1, 0
		local along = fx * ux + fy * uy + fz * uz
		ux, uy, uz = ux - fx * along, uy - fy * along, uz - fz * along
		local long = math.sqrt(ux * ux + uy * uy + uz * uz)
		ux, uy, uz = ux / long, uy / long, uz / long
		local sx, sy, sz = fy * uz - fz * uy, fz * ux - fx * uz, fx * uy - fy * ux
		c:Sweep({ { -90, haze }, { 0, haze }, { 90, look.top } })
		c:Field(-24, 90, 0.7, function(az, el)
			local x, y, z = Brushes.way(az, el)
			local far = math.deg(math.acos(clamp(x * rx + y * ry + z * rz, -1, 1)))
			-- Each ring is light at its inner edge and falls into the dark of the next.
			local step = far / 9.5
			local share = step - floor(step)
			local ring = (1 - share) ^ 1.3 * smooth(0, 0.11, share)
			local light = exp(-(far / 46) ^ 2)
			local tone = 0.03 + light * 0.5 + ring * (0.07 + 0.36 * light)
			-- The rays, wide and narrow in turn, brightest at their foot.
			local a = math.atan2(x * sx + y * sy + z * sz, x * ux + y * uy + z * uz)
			local d = math.deg(math.acos(clamp(x * fx + y * fy + z * fz, -1, 1)))
			local wave = sin(a * 13) + 0.45 * sin(a * 26 + 1.2)
			local ray = 0.05
				+ (0.16 + 0.42 * exp(-d / 30)) * smooth(-0.22, 0.22, wave)
				+ 0.4 * exp(-(d / 17) ^ 2)
			tone += (ray - tone) * smooth(58, 82, far)
			-- Lamplight of the city along the horizon.
			tone += (0.62 - tone) * 0.55 * exp(-((el + 4) / 10) ^ 2)
			local colour = look.top:Lerp(paper, clamp(tone, 0, 1))
			return colour.R, colour.G, colour.B, 1
		end)
		for i = 1, 5 do
			c:Arc(RINGS[1], RINGS[2], i * 9.5, 0.26, 0, 360, ink, 0.75)
		end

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

		-- ─── The countdown ──────────────────────────────────────────────────────
		do
			local az, el = COUNT[1], COUNT[2]
			local plate = {}
			for k = 0, 47 do
				local a = k / 48 * 2 * math.pi
				local n = (math.abs(cos(a)) ^ 5 + math.abs(sin(a)) ^ 5) ^ (-1 / 5)
				table.insert(plate, cos(a) * 17.5 * n)
				table.insert(plate, sin(a) * 13.6 * n)
			end
			c:Shape(az, el, plate, paper, 1, 4, 1.045)
			c:Shape(az, el, plate, ink, 1, 4, 1.02)
			c:Shape(az, el, plate, mid:Lerp(paper, 0.45), 1, 4)
			-- The hand has wiped a third of it.
			local wedge = { 0, 0 }
			for k = 0, 16 do
				local a = rad(94 - k * 7.2)
				table.insert(wedge, cos(a) * 12.6)
				table.insert(wedge, sin(a) * 12.6)
			end
			c:Shape(az, el, wedge, mid:Lerp(ink, 0.25), 0.7)
			c:Shape(az, el, { -17, -0.16, 17, -0.16, 17, 0.16, -17, 0.16 }, ink, 1, 4)
			c:Shape(az, el, { -0.16, -13, 0.16, -13, 0.16, 13, -0.16, 13 }, ink, 1, 4)
			c:Arc(az, el, 11.6, 0.5, 0, 360, paper)
			c:Arc(az, el, 9.7, 0.5, 0, 360, paper)
			for _, pass in { { 2.9, paper }, { 2.2, ink } } do
				local a, e = c:At(az, el, 0, 2.9)
				c:Arc(a, e, 2.7, pass[1], -78, 165, pass[2])
				a, e = c:At(az, el, 0, -2.9)
				c:Arc(a, e, 3.1, pass[1], -165, 82, pass[2])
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
			local az, el, size = i * 51.4 + rng:Float(-9, 9), rng:Float(17, 30), rng:Float(4.6, 8)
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
			local el, size = rng:Float(26, 70), rng:Float(0.9, 2.9)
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
		-- Steam out of the streets, then the reel on which all of this is wound.
		Brushes.sea(c, rng, -10, haze:Lerp(paper, 0.4), haze:Lerp(mid, 0.6))
		for i = 1, 16 do
			-- Roofs that look out of it, with a chimney or a water tank, and curls in the steam.
			local az, el, size = i * 22.5 + rng:Float(-6, 6), rng:Float(-41, -17), rng:Float(2.6, 4.6)
			size *= 1 + (-17 - el) / 24
			if i % 2 == 0 then
				local at, points = house(rng, size * 1.5, size * 2.6)
				local lean = rng:Float(-9, 9)
				c:Shape(az, el - size * 0.35, points, paper, 0.9, lean, 1.05)
				c:Shape(az, el - size * 0.35, points, ink, 1, lean)
				for side = -1, 1 do
					local x, y = at(side * size * 0.42, size * 1.05)
					local a, e = c:At(az, el - size * 0.35, x - y * sin(rad(lean)), y)
					c:Shape(a, e, { -0.13, -0.2, 0.13, -0.2, 0.13, 0.2, -0.13, 0.2 }, paper, 0.95, lean, size)
				end
				Brushes.cloud(c, az, el - size * 0.45, size * 1.7, Brushes.puffs(rng, 5), {
					body = haze:Lerp(paper, 0.4),
					shade = haze:Lerp(mid, 0.6),
				})
			else
				local curl = {}
				for k = 0, 22 do
					local t = k / 22
					local a, e = c:At(
						az,
						el,
						size * (0.75 * (1 - t * 0.85) * cos(t * 9 + 2.4)),
						size * (0.6 * (1 - t * 0.85) * sin(t * 9 + 2.4))
					)
					table.insert(curl, a)
					table.insert(curl, e)
				end
				c:Line(curl, size * 0.075, ink:Lerp(mid, 0.25), 0.85)
			end
		end
		c:Field(-90, -57, 0.35, function(az, el)
			local far, a = 90 + el, rad(az)
			if far > 31.5 then
				return 0, 0, 0, 0
			end
			local tone = 0.13 + 0.1 * smooth(-0.3, 0.3, sin(far * 3.1))
			if far > 28.5 or far < 3 then
				tone = 0.9
			elseif far > 27 or (far > 7.5 and far < 8.4) then
				tone = 0.03
			elseif far < 7.5 then
				tone = 0.6
			end
			-- Five holes.
			local turn = (a / (2 * math.pi) * 5 + 0.5) % 1 - 0.5
			local w = turn / 5 * 2 * math.pi
			local hx, hy = far * cos(w) - 17.6, far * sin(w)
			local hole = math.sqrt(hx * hx + hy * hy)
			if hole < 6.4 then
				tone = 0.78
			elseif hole < 7.2 then
				tone = 0.03
			end
			local colour = look.top:Lerp(paper, tone)
			return colour.R, colour.G, colour.B, 1
		end)
	end,
}
