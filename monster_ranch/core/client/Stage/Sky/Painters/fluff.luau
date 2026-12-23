--!native
-- Fluff Peaks: morning in a bed as large as the sky. Soft banks with golden rims, animals of cloud that sleep on them,
-- feathers for cirrus, and mountains of down that breathe out mist.

local Brushes = require(script.Parent.Parent.Brushes)

local sin, cos, rad, clamp, exp = math.sin, math.cos, math.rad, math.clamp, math.exp
local WHITE = Color3.new(1, 1, 1)

-- Sleepers, as circles { x, y, radius, flatness } from -1 to 1: bodies first, then what lies in front (a head, a paw).
local SLEEPERS = {
	{ -- a cat, rolled up, tail over her nose
		body = { { 0.1, 0.34, 0.62, 0.62 }, { 0.5, 0.26, 0.42, 0.68 }, { -0.1, 0.12, 0.85, 0.26 } },
		head = { { -0.52, 0.27, 0.31, 0.86 } },
		ears = { { -0.72, 0.46, 12 }, { -0.36, 0.5, -16 } },
		eyes = { -0.52, 0.27, 0.13 },
	},
	{ -- a bear on his belly
		body = { { 0.22, 0.36, 0.66, 0.66 }, { 0.62, 0.16, 0.34, 0.6 }, { 0, 0.1, 0.95, 0.2 } },
		head = { { -0.56, 0.24, 0.36, 0.84 }, { -0.8, 0.5, 0.12 }, { -0.33, 0.53, 0.12 } },
		eyes = { -0.58, 0.26, 0.15 },
		muzzle = { -0.6, 0.12, 0.15 },
	},
	{ -- a whale
		body = {
			{ -0.1, 0.24, 0.74, 0.56 },
			{ 0.42, 0.2, 0.42, 0.5 },
			{ 0.74, 0.34, 0.16 },
			{ 0.9, 0.56, 0.19, 0.7 },
			{ 0.68, 0.58, 0.16, 0.7 },
		},
		head = {},
		eyes = { -0.48, 0.36, 0.12 },
	},
	{ -- a rabbit, ears laid back
		body = { { 0.16, 0.32, 0.56, 0.72 }, { 0.68, 0.24, 0.17 }, { 0, 0.1, 0.85, 0.22 } },
		head = { { -0.46, 0.3, 0.32, 0.86 }, { -0.12, 0.62, 0.3, 0.34 }, { -0.02, 0.5, 0.32, 0.3 } },
		eyes = { -0.5, 0.29, 0.13 },
	},
}

return {
	Turn = 0.1,

	Paint = function(c: any, look: any, rng: any)
		local paint = look.paint
		local ink = paint.ink:Lerp(look.high, 0.25)
		local rose = paint.third
		local lilac = paint.second
		local gold = look.sun:Lerp(Color3.fromRGB(255, 214, 140), 0.55):Lerp(look.low, 0.15)
		-- In the Deep Sky it is night, and down is not white.
		local day = clamp(look.ground.G * 1.6 - 0.55, 0.12, 1)
		local white = look.ground:Lerp(WHITE, 0.75 * day)

		c:Sweep({
			{ -90, look.ground:Lerp(lilac, 0.35) },
			{ -30, look.ground:Lerp(rose, 0.25) },
			{ -6, look.ground },
			{ 4, gold:Lerp(look.low, 0.4) },
			{ 17, look.low:Lerp(rose, 0.5) },
			{ 38, look.high:Lerp(lilac, 0.5) },
			{ 70, look.top },
			{ 90, look.top },
		})

		-- Down that floats very high: soft drifts, combed from one side to the other.
		c:Field(12, 90, 1.4, function(az, el)
			local x, y, z = Brushes.way(az, el)
			local n = Brushes.fbm(x * 1.7 + 3, y * 3.4, z * 1.7 + (x + z) * 0.8)
			local a = clamp(n * 1.5 + 0.12, 0, 1) * clamp((el - 12) / 20, 0, 1) * 0.5
			return 1, 0.95, 0.97, a
		end)

		-- ─── Feathers for cirrus ────────────────────────────────────────────────
		local function feather(
			az: number,
			el: number,
			long: number,
			turn: number,
			bend: number,
			alpha: number
		)
			local cs, sn = cos(rad(turn)), sin(rad(turn))
			local function spot(x: number, y: number): (number, number)
				local by = y + bend * (x * x / long - long * 0.12)
				return c:At(az, el, x * cs - by * sn, x * sn + by * cs)
			end
			local count = 24
			for side = -1, 1, 2 do
				for k = 0, count do
					local u = k / count
					local reach = long * 0.2 * sin(math.pi * (0.1 + 0.84 * u)) ^ 0.75 * (1.15 - 0.5 * u)
					if (k * 7 + side) % 11 < 2 then
						reach *= 0.62
					end
					local x = (u - 0.42) * long
					local list = {}
					for _, p in
						{
							{ x - 0.028 * long, 0 },
							{ x + 0.04 * long, side * reach * 0.6 },
							{ x + 0.1 * long, side * reach },
							{ x + 0.062 * long, side * reach * 0.5 },
							{ x + 0.028 * long, 0 },
						}
					do
						local a, e = spot(p[1], p[2])
						table.insert(list, a)
						table.insert(list, e)
					end
					c:Fill(list, white:Lerp(if side > 0 then rose else lilac, 0.12 + 0.3 * (1 - u)), alpha)
				end
			end
			local quill = {}
			for k = 0, 12 do
				local a, e = spot((k / 12 * 1.14 - 0.6) * long, 0)
				table.insert(quill, a)
				table.insert(quill, e)
			end
			c:Line(quill, long * 0.013, gold:Lerp(rose, 0.35), alpha)
		end
		for i = 1, 11 do
			feather(
				i * 360 / 11 + rng:Float(-6, 6),
				if i % 2 == 0 then rng:Float(60, 68) else rng:Float(50, 56),
				rng:Float(13, 22),
				rng:Float(-32, 32) + (if i % 2 == 0 then 180 else 0),
				rng:Float(-0.5, 0.5),
				rng:Float(0.72, 0.95)
			)
		end

		-- ─── Mountains of fur ───────────────────────────────────────────────────
		-- Rows of locks from the foot to the top, each over the one below; the sun comes from the left. Some have a face.
		local function peak(az: number, wide: number, tall: number, nap: boolean)
			local top, seed = rng:Float(-0.2, 0.2), rng:Float(0, 9)
			local rows = 11
			local a0, e0 = c:At(az, -9, 0, 0)
			c:Shape(
				a0,
				e0,
				{ -wide, 0, -wide * 0.4, tall * 0.55, top * wide, tall, wide * 0.4, tall * 0.55, wide, 0 },
				lilac:Lerp(rose, 0.25)
			)
			for row = 0, rows do
				local v = 1 - row / rows
				local half = wide * (0.13 + 0.87 * (1 - v ^ 1.15) ^ 0.72)
				local count = math.max(3, math.floor(half / wide * 11 + 0.5))
				for k = 0, count do
					local u = k / count * 2 - 1
					local x = top * wide * v + u * half + sin(k * 3.1 + row * 1.7 + seed) * wide * 0.03
					local y = v * tall * (1 - 0.2 * u * u) + sin(k * 2.3 + row) * tall * 0.012
					local a, e = c:At(az, -9, x, y)
					local size = wide * (0.15 + 0.05 * (1 - v)) * (1 + 0.15 * sin(k * 5 + row))
					local light = clamp(0.62 - u * 0.62 + 0.22 * v, 0, 1)
					local colour = lilac:Lerp(rose, 0.25):Lerp(look.low:Lerp(WHITE, 0.72 * day), light)
					local lean = u * 34 + sin(k * 4 + seed) * 9
					local lock = {
						-0.62,
						0.35,
						-0.3,
						0.75,
						0.3,
						0.75,
						0.62,
						0.35,
						0.5,
						-0.3,
						0.12,
						-1.05,
						-0.35,
						-0.45,
					}
					c:Shape(a, e, lock, colour:Lerp(lilac, 0.5), 1, lean, size * 1.1)
					c:Shape(a, e + size * 0.07, lock, colour, 1, lean, size)
				end
			end
			if nap then
				for side = -1, 1, 2 do
					local a, e = c:At(az, -9, (top * 0.5 + side * 0.24) * wide, tall * 0.5)
					c:Arc(a, e, wide * 0.11, wide * 0.032, 200, 340, ink)
					a, e = c:At(az, -9, (top * 0.5 + side * 0.4) * wide, tall * 0.41)
					c:Oval(
						a,
						e,
						wide * 0.09,
						wide * 0.055,
						Color3.fromRGB(255, 150, 150):Lerp(look.low, 0.2),
						0.7,
						0.5
					)
				end
				local a, e = c:At(az, -9, top * 0.5 * wide, tall * 0.41)
				c:Oval(a, e, wide * 0.045, wide * 0.055, ink)
			end
		end
		for i = 1, 11 do
			peak(
				i * 360 / 11 + rng:Float(-6, 6),
				rng:Float(13, 18),
				if i % 2 == 0 then rng:Float(25, 30) else rng:Float(14, 19),
				i % 2 == 0
			)
		end
		c:Ridge({
			top = Brushes.bank(rng, 30, -7, 1.5),
			low = -20,
			colour = look.low:Lerp(WHITE, 0.55),
			below = look.ground,
			fade = 9,
			line = 0.3,
			ink = gold:Lerp(WHITE, 0.3),
		})

		-- ─── Who sleeps up there ────────────────────────────────────────────────
		local function sleeper(kind: any, az: number, el: number, wide: number, flip: number, coat: Color3)
			local function pass(
				list: any,
				colour: Color3,
				grow: number,
				dx: number,
				dy: number,
				share: number
			)
				for _, p in list do
					local flat = p[4] or 1
					local a, e =
						c:At(az, el, (p[1] * flip + dx * p[3]) * wide, (p[2] + dy * p[3] * flat) * wide)
					c:Oval(a, e, p[3] * wide * share + grow, p[3] * wide * flat * share + grow, colour)
				end
			end
			local shade = coat:Lerp(ink, 0.24)
			for _, list in { kind.body, kind.head } do
				if list == kind.head then
					for _, ear in kind.ears or {} do
						local a, e = c:At(az, el, ear[1] * flip * wide, ear[2] * wide)
						for _, layer in
							{
								{ 1.12, gold:Lerp(WHITE, 0.25) },
								{ 1, coat },
								{ 0.55, rose:Lerp(Color3.fromRGB(255, 140, 150), 0.4) },
							}
						do
							c:Shape(
								a,
								e,
								{ -0.13, -0.08, 0.13, -0.08, 0.03, 0.2, -0.03, 0.2 },
								layer[2],
								1,
								ear[3] * flip,
								wide * layer[1]
							)
						end
					end
				end
				pass(list, gold:Lerp(WHITE, 0.25), wide * 0.018, 0, 0, 1)
				pass(list, shade, 0, 0, 0, 1)
				pass(list, coat, 0, -0.05, 0.1, 0.9)
				pass(list, coat:Lerp(white, 0.5), 0, -0.13, 0.24, 0.62)
			end
			local eyes = kind.eyes
			for side = -1, 1, 2 do
				if side == -1 or #kind.head > 0 then
					local a, e = c:At(az, el, (eyes[1] * flip + side * eyes[3]) * wide, eyes[2] * wide)
					c:Arc(a, e, wide * 0.065, wide * 0.022, 195, 345, ink)
					a, e = c:At(
						az,
						el,
						(eyes[1] * flip + side * eyes[3] * 1.45) * wide,
						(eyes[2] - 0.085) * wide
					)
					c:Oval(
						a,
						e,
						wide * 0.055,
						wide * 0.035,
						Color3.fromRGB(255, 150, 150):Lerp(look.low, 0.2),
						0.7,
						0.5
					)
				end
			end
			local a, e = c:At(az, el, eyes[1] * flip * wide, (eyes[2] - 0.075) * wide)
			if kind.muzzle then
				c:Oval(a, e - wide * 0.02, wide * 0.12, wide * 0.085, white)
			end
			if #kind.head > 0 then
				c:Oval(a, e, wide * 0.032, wide * 0.024, ink)
			else
				-- Her smile, and a breath of down.
				c:Arc(a, e - wide * 0.02, wide * 0.2, wide * 0.02, 200, 300, ink)
			end
			-- She lies on a bank of her own.
			local bank = {}
			for k = 0, 10 do
				local x = k / 10 * 2 - 1
				table.insert(
					bank,
					{ x * 0.98, 0.02 * sin(k * 2.2), 0.07 + 0.1 * cos(x * 1.5) + 0.03 * sin(k * 4) }
				)
			end
			table.insert(bank, { 0, -0.12, 1.08, 0.14 })
			Brushes.cloud(c, az, el - wide * 0.06, wide * 1.06, bank, {
				body = white:Lerp(rose, 0.1),
				shade = lilac:Lerp(rose, 0.4),
				light = white,
				ink = gold:Lerp(WHITE, 0.25),
				line = 0.28,
			})
			for k = 1, 3 do
				local size = wide * (0.022 + 0.014 * k)
				local x = (eyes[1] - 0.12 - k * 0.07) * flip * wide
				local za, ze = c:At(az, el, x, (eyes[2] + 0.32 + k * 0.1) * wide)
				c:Shape(za, ze, {
					-1,
					1,
					1,
					1,
					1,
					0.62,
					-0.35,
					-0.62,
					1,
					-0.62,
					1,
					-1,
					-1,
					-1,
					-1,
					-0.62,
					0.35,
					0.62,
					-1,
					0.62,
				}, ink, 0.8, -10 * flip, size)
			end
		end
		local coats = {
			rose:Lerp(gold, 0.35),
			lilac:Lerp(look.high, 0.25),
			look.top:Lerp(WHITE, 0.42),
			Color3.fromRGB(255, 196, 208):Lerp(look.low, 0.2),
		}
		for i = 0, 7 do
			local big = i % 2 == 0
			sleeper(
				SLEEPERS[(i // 2 + (if big then 0 else 2)) % 4 + 1],
				i * 45 + 20 + rng:Float(-5, 5),
				if big then rng:Float(19, 24) else rng:Float(37, 43),
				if big then rng:Float(18, 22) else rng:Float(7, 9),
				if i % 3 == 0 then -1 else 1,
				coats[(i // 2 + (if big then 0 else 2)) % 4 + 1]
			)
		end

		-- Small ones that hang about.
		for i = 1, 14 do
			Brushes.cloud(
				c,
				i * 360 / 14 + rng:Float(-9, 9),
				rng:Float(9, 52),
				rng:Float(2, 4.6),
				Brushes.puffs(rng, 4),
				{
					body = white:Lerp(rose, 0.12),
					shade = lilac:Lerp(rose, 0.45),
					light = white,
					ink = gold:Lerp(WHITE, 0.35),
					line = 0.16,
				}
			)
		end

		-- ─── Underneath: the bed ────────────────────────────────────────────────
		Brushes.sea(c, rng, -9, white, lilac:Lerp(rose, 0.4):Lerp(white, 0.2))
		for i = 1, 7 do
			feather(
				i * 51 + rng:Float(-12, 12),
				rng:Float(-52, -20),
				rng:Float(9, 17),
				rng:Float(0, 360),
				rng:Float(-0.5, 0.5),
				0.9
			)
		end
	end,
}
