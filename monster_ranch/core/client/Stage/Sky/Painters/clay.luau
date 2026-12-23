--!native
-- Clay Canyon: somebody kneaded this sky. Smears of a thumb across the air, clouds rolled up like snails, table hills
-- of pressed slabs, one huge print overhead, and underfoot the grooves of a potter's wheel.

local Brushes = require(script.Parent.Parent.Brushes)

local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

local sin, cos, rad, pi = math.sin, math.cos, math.rad, math.pi

-- An outline of a finger's end: an egg, a little flat at its foot.
local function thumb(size: number): { number }
	local list = {}
	for i = 0, 27 do
		local a = i / 28 * 2 * pi
		table.insert(list, cos(a) * size * (0.74 - 0.06 * sin(a)))
		table.insert(list, sin(a) * size * (if sin(a) > 0 then 1.04 else 0.92))
	end
	return list
end

-- A thumb was here: a lit rim, a dim floor, and the lines of the skin.
local function print(c: any, az: number, el: number, size: number, turn: number, tone: Color3, deep: number)
	local function at(x: number, y: number): (number, number)
		return c:At(az, el, x, y)
	end
	local lx, ly = at(size * 0.05, -size * 0.07)
	c:Shape(lx, ly, thumb(size * 1.1), tone:Lerp(WHITE, 0.55), 0.75 * deep, turn)
	c:Shape(az, el, thumb(size), tone:Lerp(Color3.fromRGB(150, 62, 40), 0.42), 0.62 * deep, turn)
	local mx, my = at(size * 0.05, -size * 0.09)
	c:Shape(mx, my, thumb(size * 0.86), tone:Lerp(Color3.fromRGB(196, 100, 62), 0.3), 0.7 * deep, turn)
	-- Loops around a middle that sits a little low.
	local t = rad(turn)
	for ring = 1, 6 do
		local r = ring / 7
		local points = {}
		for i = 0, 26 do
			local a = i / 26 * 2 * pi
			local x = cos(a) * size * 0.66 * r
			local y = sin(a) * size * 0.92 * r * (if sin(a) > 0 then 1 else 0.8) - size * 0.12 * (1 - r)
			local p, q = at(x * cos(t) - y * sin(t), x * sin(t) + y * cos(t))
			table.insert(points, p)
			table.insert(points, q)
		end
		c:Line(points, size * 0.045, tone:Lerp(Color3.fromRGB(140, 58, 40), 0.4), 0.5 * deep)
	end
end

-- One wipe of the thumb: blunt where it came down, thin where it left; grooves of the skin, a bank of clay below.
local function smear(
	c: any,
	az: number,
	el: number,
	long: number,
	wide: number,
	bend: number,
	turn: number,
	tone: Color3,
	dark: Color3
)
	local function band(from: number, to: number, colour: Color3, alpha: number, start: number, stop: number)
		local points = {}
		for pass = 0, 1 do
			for k = 0, 18 do
				local t = start + (stop - start) * (if pass == 0 then k else 18 - k) / 18
				-- Its width: round at the start, running out at the end.
				local open = math.min(1, math.sqrt(math.max(t, 0) * 9)) * (1 - 0.7 * t ^ 2.5)
				local side = if pass == 0 then to else from
				table.insert(points, (t - 0.5) * long)
				table.insert(points, bend * (1 - (t * 2 - 1) ^ 2) + side * wide * 0.5 * open)
			end
		end
		c:Shape(az, el, points, colour, alpha, turn)
	end
	band(-1.16, -0.8, dark, 0.34, 0, 0.92)
	band(-1, 1, tone, 0.62, 0, 1)
	band(0.72, 1, tone:Lerp(WHITE, 0.6), 0.55, 0.02, 0.9)
	for k = -2, 2 do
		band(
			k * 0.3 - 0.05,
			k * 0.3 + 0.05,
			if k % 2 == 0 then tone:Lerp(WHITE, 0.4) else dark,
			0.3,
			0.05,
			0.86 - 0.05 * k
		)
	end
end

-- A roll of clay, lit from above on the left: shadow, body, light.
local function roll(c: any, points: { number }, thick: number, tone: Color3, ink: Color3)
	c:Line(points, thick * 1.16, tone:Lerp(ink, 0.42))
	c:Line(points, thick, tone:Lerp(ink, 0.12))
	local up, high = {}, {}
	for i = 1, #points, 2 do
		local x, y = c:At(points[i], points[i + 1], -thick * 0.07, thick * 0.12)
		table.insert(up, x)
		table.insert(up, y)
		x, y = c:At(points[i], points[i + 1], -thick * 0.13, thick * 0.24)
		table.insert(high, x)
		table.insert(high, y)
	end
	c:Line(up, thick * 0.66, tone)
	c:Line(high, thick * 0.22, tone:Lerp(WHITE, 0.55), 0.8)
end

-- A cloud that is a snail: a long roll wound up, a foot below, two horns. side = 1 looks to the right.
local function snail(
	c: any,
	az: number,
	el: number,
	size: number,
	side: number,
	tone: Color3,
	foot: Color3,
	ink: Color3,
	turns: number
)
	local function path(list: { number }): { number }
		local out = {}
		for i = 1, #list, 2 do
			local x, y = c:At(az, el, list[i] * size * side, list[i + 1] * size)
			table.insert(out, x)
			table.insert(out, y)
		end
		return out
	end
	roll(
		c,
		path({ -1.35, -0.62, -0.9, -0.74, -0.2, -0.78, 0.5, -0.76, 1, -0.62, 1.32, -0.3, 1.42, 0.02 }),
		size * 0.4,
		foot,
		ink
	)
	-- Horns with a pearl on each.
	for k, horn in { { 1.34, 0.12, 1.26, 0.5 }, { 1.52, 0.1, 1.68, 0.44 } } do
		roll(c, path(horn), size * 0.1, foot, ink)
		local x, y = c:At(az, el, horn[3] * size * side, horn[4] * size)
		c:Disc(x, y, size * 0.1, foot:Lerp(ink, 0.35))
		c:Disc(x, y, size * 0.08, if k == 1 then foot:Lerp(WHITE, 0.3) else foot)
	end
	-- Sleepy.
	local ex, ey = c:At(az, el, 1.42 * size * side, -0.02 * size)
	c:Arc(ex, ey, size * 0.09, size * 0.045, 200, 340, ink, 0.9)
	-- From outside to the middle, so that the inner winding lies on top.
	local coil = {}
	for i = 0, 64 do
		local t = i / 64
		local a = -pi * 0.62 + t * turns * 2 * pi
		local r = 0.86 * (1 - t) ^ 0.8 + 0.03
		table.insert(coil, cos(a) * r - 0.12)
		table.insert(coil, sin(a) * r + 0.12)
	end
	c:Disc(az, el, size * 0.7, tone:Lerp(ink, 0.35))
	roll(c, path(coil), size * 0.34, tone, ink)
end

-- Upper edge of table hills: flat tops, steep sides with a round shoulder.
local function tables(rng: any, count: number, low: number, high: number): ((number) -> number, { any })
	local step = 360 / count
	local list = {}
	for i = 1, count do
		list[i] = {
			(i + rng:Float(-0.28, 0.28)) * step,
			step * rng:Float(0.3, 0.62),
			rng:Float(0.35, 1),
			rng:Float(1.2, 3.4),
		}
	end
	return function(az: number): number
		local best = 0
		for _, hill in list do
			local d = math.abs((az - hill[1] + 180) % 360 - 180)
			local share = math.clamp((hill[2] - d) / hill[4], 0, 1)
			if share > 0 then
				-- A ledge halfway.
				local rise = if share < 0.45
					then sin(share / 0.45 * pi / 2) * 0.55
					else 0.55 + 0.45 * sin((share - 0.45) / 0.55 * pi / 2)
				best = math.max(best, rise * hill[3])
			end
		end
		return low + (high - low) * best + 0.25 * sin(rad(az) * 23) + 0.15 * sin(rad(az) * 51 + 1)
	end,
		list
end

return {
	Turn = 0.2,

	Paint = function(c: any, look: any, rng: any)
		local ink = look.paint.ink
		local base, second, cream, teal =
			look.paint.base, look.paint.second, look.paint.third, look.paint.accent
		local low, high, top = look.low, look.high, look.top
		Brushes.air(c, look, rng, {
			{ -90, base:Lerp(ink, 0.2) },
			{ -30, base:Lerp(look.ground, 0.45) },
			{ -6, look.ground },
			{ 4, low:Lerp(WHITE, 0.25) },
			{ 24, low },
			{ 50, high },
			{ 78, top:Lerp(base, 0.25) },
			{ 90, top:Lerp(base, 0.35) },
		})

		-- The air was spread with a thumb: long flat smears with a ridge of clay pushed to their lower edge.
		for i = 1, 24 do
			local tone = if i % 4 == 0
				then second:Lerp(low, 0.3)
				elseif i % 4 == 1 then low:Lerp(WHITE, 0.5)
				elseif i % 4 == 2 then base:Lerp(low, 0.45)
				else high:Lerp(WHITE, 0.25)
			smear(
				c,
				i * 137.5 % 360,
				18 + 48 * ((i * 0.618) % 1),
				rng:Float(24, 46),
				rng:Float(3.6, 7.5),
				rng:Float(-6, 6),
				rng:Float(-10, 10),
				tone,
				tone:Lerp(ink, 0.3)
			)
		end

		-- Straight up the lid of the pot: one roll wound around and around.
		for ring, el in { 72, 76.5, 81, 85.5 } do
			local tone = (if ring % 2 == 0 then second else base):Lerp(top, 0.45)
			c:Ridge({
				hang = true,
				low = el,
				top = function(az)
					return el + 0.4 * sin(rad(az) * 3 + ring) * (90 - el) / 18
				end,
				colour = tone:Lerp(ink, 0.25),
				below = tone:Lerp(WHITE, 0.28),
				fade = 3.6,
				line = 0.3,
				ink = tone:Lerp(ink, 0.45),
			})
		end

		-- Overhead, where a climber looks: the print of whoever made this.
		print(c, 40, 56, 12, 24, top:Lerp(low, 0.4), 0.9)
		for i = 1, 9 do
			print(
				c,
				i * 40 + rng:Float(-10, 10),
				rng:Float(36, 50),
				rng:Float(3, 5.6),
				rng:Float(-50, 50),
				high:Lerp(low, 0.4),
				0.62
			)
		end

		-- The horizon: slab upon slab, farther ones paler.
		local cloth = { base, second, cream, base:Lerp(second, 0.5), teal }
		local rows = {
			{ count = 9, low = 1, high = 21, haze = 0.62 },
			{ count = 11, low = -2, high = 14, haze = 0.36 },
			{ count = 10, low = -7, high = 7, haze = 0.12 },
		}
		for number, row in rows do
			local edge, hills = tables(rng, row.count, row.low, row.high)
			local bands = 6
			for band = 0, bands do
				local share = band / bands
				local tone = cloth[(band * 2 + number) % #cloth + 1]
				if tone == teal and band % 2 == 0 then
					tone = cream
				end
				tone = tone:Lerp(low, row.haze)
				local wobble = rng:Float(0, 6)
				local function under(az: number): number
					local tip = edge(az)
					-- Slabs lie level; where the hill is lower, the upper ones are not there.
					local level = row.high
						- (row.high - row.low + 9) * share
						+ 0.5 * sin(rad(az) * 6 + wobble)
						+ 0.25 * sin(rad(az) * 17 + band)
					return math.min(tip, level)
				end
				c:Ridge({
					top = under,
					low = -24,
					colour = tone:Lerp(WHITE, 0.14),
					below = tone:Lerp(ink, 0.16),
					fade = (row.high - row.low + 9) / bands * 0.9,
					line = 0.34,
					ink = if band == 0 then tone:Lerp(WHITE, 0.5) else tone:Lerp(ink, 0.3),
				})
			end
			-- Some hills have a face: two thumbs for the eyes, a fingernail for the mouth.
			if number < 3 then
				for index, hill in hills do
					if index % 3 == 1 and hill[2] > 8 then
						local size = math.min(hill[2] * 0.16, 2.6)
						local el = row.low + (row.high - row.low) * hill[3] * 0.8
						local hole = base:Lerp(ink, 0.45):Lerp(low, row.haze * 0.75)
						local lit = cream:Lerp(WHITE, 0.4):Lerp(low, row.haze * 0.5)
						for side = -1, 1, 2 do
							local x, y = c:At(hill[1], el, side * size * 1.7, 0)
							c:Shape(x + size * 0.08, y - size * 0.12, thumb(size * 0.86), lit)
							c:Shape(x, y, thumb(size * 0.78), hole)
							c:Disc(x - size * 0.2, y + size * 0.3, size * 0.2, lit)
						end
						local x, y = c:At(hill[1], el, 0, -size * 0.5)
						c:Arc(x + size * 0.05, y - size * 0.1, size * 1.1, size * 0.36, 205, 335, lit)
						c:Arc(x, y, size * 1.1, size * 0.32, 205, 335, hole)
					end
				end
			end
		end

		-- Underfoot: the wheel. Grooves around the middle, nearer ones wider, prints between them.
		local el, step, band = -9, 1.5, 0
		while el > -84 do
			local tone = (if band % 3 == 0
				then second
				elseif band % 3 == 1 then base
				else cream:Lerp(second, 0.4)):Lerp(look.ground, math.max(0, 0.6 + (el + 9) / 60))
			local lift, turn = step * 0.22 * math.clamp((el + 88) / 50, 0.06, 1), band * 1.9
			c:Ridge({
				top = function(az)
					return el + lift * sin(rad(az) * 2 + turn) + lift * 0.4 * sin(rad(az) * 9 + turn)
				end,
				low = el - step * 2.6,
				colour = tone:Lerp(WHITE, 0.2),
				below = tone:Lerp(ink, 0.2),
				fade = step * 1.15,
				line = math.min(0.2 + step * 0.05, 0.9),
				ink = tone:Lerp(WHITE, 0.5),
			})
			el -= step
			step *= 1.21
			band += 1
		end
		for i, hub in { { -80, cream }, { -83.5, base }, { -87, second } } do
			c:Ridge({
				top = function()
					return hub[1]
				end,
				low = -90,
				colour = hub[2]:Lerp(WHITE, 0.15),
				below = hub[2]:Lerp(ink, 0.25),
				fade = 3,
				line = 0.7,
				ink = hub[2]:Lerp(if i == 2 then ink else WHITE, 0.45),
			})
		end
		for i = 1, 12 do
			print(
				c,
				i * 30 + rng:Float(-9, 9),
				rng:Float(-58, -26),
				rng:Float(3, 6),
				rng:Float(0, 360),
				base:Lerp(second, 0.5),
				0.8
			)
		end

		-- Snails of cloud, each on its way somewhere.
		for i = 1, 9 do
			local size = if i % 3 == 0 then rng:Float(6.2, 8.4) else rng:Float(3, 5.2)
			local tone = if i % 3 == 1
				then cream:Lerp(WHITE, 0.45)
				elseif i % 3 == 2 then second:Lerp(cream, 0.55)
				else base:Lerp(cream, 0.6)
			snail(
				c,
				i * 40 + rng:Float(-8, 8),
				rng:Float(20, 45),
				size,
				if i % 2 == 0 then 1 else -1,
				tone,
				cream:Lerp(WHITE, 0.3),
				ink:Lerp(base, 0.45),
				2.6
			)
		end

		-- And rolls that nobody has wound up yet.
		for i = 1, 10 do
			local az, high2 = i * 36 + rng:Float(-12, 12), rng:Float(24, 60)
			local long, points = rng:Float(5, 11), {}
			local phase, wave = rng:Float(0, 6), rng:Float(0.4, 1.1)
			for k = 0, 12 do
				local t = k / 12
				local x, y = c:At(az, high2, (t - 0.5) * long, wave * sin(t * 7 + phase))
				table.insert(points, x)
				table.insert(points, y)
			end
			roll(
				c,
				points,
				rng:Float(0.9, 1.7),
				if i % 2 == 0 then cream:Lerp(WHITE, 0.4) else second:Lerp(WHITE, 0.4),
				ink:Lerp(base, 0.4)
			)
		end
		if look.top.R + look.top.G + look.top.B < 0.6 then
			-- A zone of the Deep Sky at night: everything a shade deeper.
			c:Field(-90, 90, 6, function()
				return BLACK.R, BLACK.G, 0.05, 0.25
			end)
		end
	end,
}
