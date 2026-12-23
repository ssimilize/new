--!native
-- Foil Fair: the night is the inside of one enormous balloon. Its panels run together overhead and in a knot underfoot, each
-- shines along one side, their welded seams are pinched. A thin rose glow lies on the horizon, before it stands one far
-- fair, small and dark, with few lamps. Calm on purpose: what flies in front of it is gold and pink.

local Brushes = require(script.Parent.Parent.Brushes)

local WHITE = Color3.new(1, 1, 1)
local WARM = Color3.fromRGB(255, 226, 150)

local sin, cos, rad, pi, clamp = math.sin, math.cos, math.rad, math.pi, math.clamp

local PANELS = 9
local WIDE = 360 / PANELS -- of a panel

-- A lamp: a small light with a glow around it.
local function lamp(c: any, az: number, el: number, size: number, colour: Color3, glow: number?)
	c:Glow(az, el, size * 3.6, size * 3.6, colour, glow or 0.4, true)
	c:Disc(az, el, size, colour:Lerp(WHITE, 0.5))
end

-- Lamps along points { az, el }, each `apart` degrees.
local function string_(c: any, points: { { number } }, apart: number, size: number, colour: Color3)
	local left = 0
	for i = 2, #points do
		local a, b = points[i - 1], points[i]
		local dx, dy = (b[1] - a[1]) * cos(rad((a[2] + b[2]) / 2)), b[2] - a[2]
		local long = math.sqrt(dx * dx + dy * dy)
		local at = left
		while at < long do
			local u = at / long
			lamp(c, a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u, size, colour)
			at += apart
		end
		left = at - long
	end
end

-- A firework that has nearly gone out: thin rays that bend down, a light on the end of each.
local function firework(c: any, az: number, el: number, size: number, colour: Color3, second: Color3)
	c:Glow(az, el, size * 1.5, size * 1.5, colour, 0.2, true)
	local rays = 22
	for i = 1, rays do
		local a = i / rays * 2 * pi
		local reach = size * (if i % 2 == 0 then 1 else 0.7)
		local tone = if i % 2 == 0 then colour else second
		local last
		for k = 4, 10 do
			local t = k / 10
			local p, q = c:At(az, el, cos(a) * reach * t, sin(a) * reach * t - size * 0.12 * t * t)
			if last then
				c:Line({ last[1], last[2], p, q }, 0.08 + 0.16 * t, tone, 0.6 * t * t)
			end
			last = { p, q }
		end
		lamp(c, last[1], last[2], 0.22, tone, 0.3)
	end
end

return {
	Turn = 0.1,

	Paint = function(c: any, look: any, rng: any)
		local gold, pink = look.paint.base, look.paint.second
		local night, blue, low = look.top, look.high, look.low
		c:Sweep({
			{ -90, night:Lerp(blue, 0.5) },
			{ -50, night:Lerp(blue, 0.7) },
			{ -14, blue },
			{ -2, low:Lerp(pink, 0.18) },
			{ 1.5, low:Lerp(pink, 0.5) },
			{ 5, low:Lerp(pink, 0.24) },
			{ 11, low:Lerp(blue, 0.35) },
			{ 26, blue },
			{ 52, night },
			{ 90, night },
		})

		-- The panels: tight and glossy, light along the side that looks to the lamp, dark where they are welded.
		local bright = low:Lerp(WHITE, 0.3)
		local r, g, b = bright.R, bright.G, bright.B
		c:Field(-88, 88, 1.6, function(az, el)
			local u = (az % WIDE) / WIDE
			-- Wrinkles run from the seam into the panel.
			local pinch = 0.05 * sin(el * 1.7 + 3 * sin(el * 0.31)) * math.exp(-u * 7)
			local long = math.exp(-((u - 0.27 + pinch) / 0.11) ^ 2)
			local edge = math.exp(-((u - 0.86) / 0.06) ^ 2) * 0.35
			local calm = clamp((math.abs(el) - 4) / 26, 0, 1) * clamp((88 - math.abs(el)) / 20, 0, 1)
			return r, g, b, (long + edge) * calm * (if el > 0 then 0.4 else 0.26)
		end)
		local dark = night:Lerp(Color3.new(), 0.35)
		for i = 0, PANELS - 1 do
			for _, side in { 1, -1 } do
				-- Straight and tight; near the horizon it is lost in the light.
				local last
				for k = 0, 24 do
					local el = (15 + k / 24 * 74) * side
					local thin = math.max(0.12, cos(rad(el)))
					local here = { i * WIDE, el, i * WIDE + 0.62 / thin, el }
					if last then
						local much = clamp(k / 9, 0, 1)
						c:Line({ last[1], last[2], here[1], here[2] }, 0.7, dark, 0.5 * much)
						c:Line({ last[3], last[4], here[3], here[4] }, 0.3, bright, 0.55 * much)
					end
					last = here
				end
			end
			-- Folds: short, thin, always from the seam into the panel.
			for k = 1, 6 do
				local el = 26 + k * 8 + rng:Float(-2, 2)
				for _, side in { -1, 1 } do
					local grow = rng:Float(2, 4)
					local points = {}
					for n = 0, 5 do
						local x, y = c:At(i * WIDE, el, side * grow * n / 5, -1.1 * (n / 5) ^ 2)
						table.insert(points, x)
						table.insert(points, y)
					end
					c:Line(points, 0.24, if side > 0 then bright else dark, 0.24)
				end
			end
		end
		Brushes.stars(c, rng, 90, 20)

		-- Where all panels meet: overhead a patch, underfoot the knot, ringed with lamps.
		c:Disc(0, 90, 5.5, dark, 0.8)
		c:Disc(0, 90, 4.6, blue:Lerp(low, 0.5))
		c:Disc(0, -90, 7, dark, 0.8)
		c:Disc(0, -90, 6, gold:Lerp(night, 0.35))
		c:Disc(0, -90, 3.4, gold:Lerp(night, 0.6))
		string_(c, { { 0, -80 }, { 120, -80 }, { 240, -80 }, { 360, -80 } }, 2.4, 0.3, WARM)

		-- One firework, one more far behind it.
		firework(c, 78, 40, 10, gold, WARM)
		firework(c, 292, 33, 6.5, pink, WARM)
		firework(c, 158, 52, 8, gold, pink)
		firework(c, 226, 40, 7, WARM, gold)
		firework(c, 350, 56, 6, pink, gold)

		-- The far fair: one dark edge, a wheel, two tents, a tower.
		local front = night:Lerp(low, 0.16)
		local steel = front:Lerp(low, 0.5):Lerp(WHITE, 0.12)
		local function wheel(az: number, el: number, size: number)
			c:Shape(az, el, {
				-size * 0.5,
				-size * 1.4,
				-size * 0.06,
				0,
				size * 0.06,
				0,
				size * 0.5,
				-size * 1.4,
				size * 0.38,
				-size * 1.4,
				0,
				-size * 0.25,
				-size * 0.38,
				-size * 1.4,
			}, steel)
			c:Arc(az, el, size, size * 0.1, 0, 360, steel)
			c:Arc(az, el, size * 1.02, size * 0.035, 0, 360, steel:Lerp(gold, 0.6))
			for i = 0, 7 do
				local a = i / 8 * 2 * pi + 0.2
				local p, q = c:At(az, el, cos(a) * size, sin(a) * size)
				c:Line({ az, el, p, q }, size * 0.045, steel)
				c:Oval(
					p,
					q - size * 0.06,
					size * 0.17,
					size * 0.15,
					front:Lerp(if i % 2 == 0 then gold else pink, 0.8)
				)
				lamp(c, p, q + size * 0.08, 0.2, WARM)
			end
			lamp(c, az, el, 0.4, WARM)
		end
		local function tent(az: number, wide: number, high: number, one: Color3)
			-- Blown up as well: a round roof in fat panels, a round body.
			c:Oval(az, 0, wide * 0.86, high * 0.62, front)
			for k = -2, 2 do
				local x = k / 2.5 * wide
				c:Shape(az, high * 0.42, {
					x - wide * 0.2,
					0,
					x - wide * 0.14,
					high * (0.3 - 0.06 * math.abs(k)),
					0,
					high * 0.66,
					x + wide * 0.14,
					high * (0.3 - 0.06 * math.abs(k)),
					x + wide * 0.2,
					0,
				}, if k % 2 == 0 then front:Lerp(one, 0.72) else front:Lerp(WHITE, 0.45))
				c:Oval(az + x, high * 0.42, wide * 0.2, wide * 0.1, front:Lerp(one, 0.45))
			end
			lamp(c, az, high * 1.12, 0.26, WARM)
		end
		wheel(24, 10, 9)
		tent(52, 6, 7, pink)
		tent(148, 8, 9, gold)
		wheel(196, 7, 6)
		tent(262, 7, 8, pink)
		tent(334, 5.4, 6.4, gold)
		local roofs = Brushes.bank(rng, 26, -5, 1.4)
		c:Ridge({
			top = roofs,
			low = -20,
			colour = front,
			below = blue,
			fade = 14,
		})
		for i = 0, 35 do
			local az = i * 10 + rng:Float(-2, 2)
			lamp(c, az, roofs(az) - 1, 0.17, if i % 5 == 0 then pink else WARM, 0.3)
		end
		-- The light over its streets.
		c:Field(-8, 9, 1.6, function(_, el)
			return pink.R, pink.G, pink.B, 0.16 * clamp(1 - math.abs(el - 1) / 8, 0, 1) ^ 1.6
		end)

		-- Underneath: three round streets, far away.
		for ring = 1, 3 do
			local el = -22 - ring * 13
			local street = {}
			for k = 0, 24 do
				table.insert(street, { k * 15, el + 1.2 * sin(k * 15 / 180 * pi * 3 + ring) })
			end
			string_(c, street, 6 + 2 * ring, 0.3 + 0.08 * ring, if ring == 2 then gold else WARM)
		end
	end,
}
