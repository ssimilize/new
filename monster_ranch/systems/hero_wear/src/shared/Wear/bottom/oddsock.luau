--!native
-- Odd Sock Kilt: a crimson skirt of four panels with golden borders over black leg armour, a belt with a big buckle, and on it
-- the treasure of the dragon lord: one odd sock.
local Hem = require(script.Parent.Parent.Parent.Build.Hem)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Plate = require(script.Parent.Parent.Parent.Build.Plate)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)

local INK = 0.034
local V = Vector3.new
local MINT, WHITE = 0x7FDDD9, 0xFBF8F0 -- of the sock: somebody else lost it

return {
	id = "oddsock",
	slot = "bottom",
	name = "Odd Sock Kilt",
	set = "dragonlord",
	tier = 3,
	channels = { "second", "metal", "main" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local red, gold, black = c.second, c.metal, c.main
		local belted = Lay.tone(Lay.tone(red))

		-- ── Leg armour ──
		local X = 0.355
		local hips = Field.column({
			{ 1.4, 0.35, 0.33, 0.24 },
			{ 1.6, 0.39, 0.36, 0.27 },
			{ 1.8, 0.42, 0.37, 0.3 },
			{ 1.98, 0.43, 0.36, 0.32 },
			{ 2.06, 0.42, 0.35, 0.33 },
		}, 0.1)
		local shin = Field.column({
			{ 0.42, 0.22, 0.25, 0.26, X },
			{ 0.6, 0.255, 0.31, 0.31, X },
			{ 0.8, 0.285, 0.345, 0.345, X },
			{ 0.98, 0.285, 0.345, 0.35, X },
			{ 1.2, 0.235, 0.3, 0.24, X },
			{ 1.6, 0.18, 0.26, 0.18, X - 0.05 },
		}, 0.05)
		local half = Field.both(0.03, Field.join(0.08, hips, shin), Field.plane(-1, 0, 0, 0.002))
		local legs = w.Skin.over(half, { -0.06, 0.35, -0.5, 0.8, 2.15, 0.5 }, 0.15, { colour = black })
		local mail = Plate.new(w, { cloth = black, gold = gold, line = INK })
		local function around(x: number, z: number): number
			return Plate.around(x - X, z, 0.285, 0.345)
		end
		-- One scale in front of the shin, one at its outer side, a band behind.
		local function band(x: number, y: number, z: number): number
			local u = math.abs(around(x, z))
			return if u < 0.62 then -0.3 else math.min(0.04 - math.abs(y - 0.9), u - 0.64)
		end
		mail.gold(legs, band)
		for _, one in { { 0.44, 0.95, 0.21, 0.27 }, { -0.4, 0.95, 0.18, 0.26 } } do
			local outline = Plate.shield(one[1], one[2], one[3], one[4], 0.15)
			mail.scale(legs, function(x, y, z)
				return math.min(outline(around(x, z), y), 1.12 - y)
			end, 0.08)
		end
		-- The spike over the instep.
		mail.gold(legs, function(x, y, z)
			local u = around(x, z) - 0.02
			return if z > 0 then -0.3 else ((1.0 - y) * 0.52 - math.abs(u)) * 0.89
		end)
		-- The line of the ring that lies on them (shoes).
		Cut.split(legs, function(x, y, z)
			return 0.7 + (if z < 0 then 0.085 else 0.055) * math.cos(2 * math.atan2(x - X, -z)) - y
		end, w.ink)
		w:Put(legs, {
			name = "trousers",
			pair = true,
			bind = "half",
			line = INK,
			thin = 1.6,
			tones = {
				tint = Lay.tone,
				drawn = mail.shade(function(x: number, y: number, z: number): number
					return math.max(y - 0.98 - 0.08 * z, 0.13 - x)
				end),
			},
		})
		w:Cover(Field.grow(Field.join(0.1, hips, Field.pair(shin)), 0.06))
		w:Cover(Field.both(0, Field.grow(hips, 0.13), Field.plane(0, 1, 0, 2.06)))
		w:Cover(Field.column({ { 0.6, 0.7, 0.5, 0.52 }, { 2.15, 0.62, 0.5, 0.52 } }, 0.02))

		-- ── The skirt: slits run up beside the panel in front and the one behind ──
		local LOW = 1.02
		local ROWS = {
			{ 2.02, 0.5, 0.45, 0.4 },
			{ 1.9, 0.56, 0.485, 0.435 },
			{ 1.7, 0.625, 0.51, 0.475 },
			{ 1.4, 0.71, 0.54, 0.52 },
			{ LOW, 0.8, 0.57, 0.555 },
		}
		local TOP = 1.86
		local hem = Hem.new({
			{ -162, LOW },
			{ -156, TOP },
			{ -150, LOW + 0.01 },
			{ -90, 1.13 },
			{ -36, LOW + 0.03 },
			{ -30, TOP },
			{ -24, LOW },
			{ 24, LOW },
			{ 30, TOP },
			{ 36, LOW + 0.03 },
			{ 90, 1.13 },
			{ 150, LOW + 0.01 },
			{ 156, TOP },
			{ 162, LOW },
		}, { wide = 0.72, deep = 0.54 })
		local skirt = Skirt.make(w, {
			rows = ROWS,
			sides = if w.far then 30 else 60,
			inner = { 3, 5 },
			colour = gold,
			inside = Lay.tone(Lay.tone(red)),
			thick = 0.032,
			hem = if w.far then nil else hem,
		})
		local function outer(rule: any): any
			return function(x, y, z, a, b, k)
				return if Skirt.inside(x, z, a, k) then -0.4 else rule(x, y, z, a, b, k)
			end
		end
		local RIM = 0.085
		Lay.on(
			w,
			skirt,
			outer(function(x, y, z)
				return hem.far(x, y, z) - RIM
			end),
			red,
			if w.far then 0.034 else 0.02 -- (without it a cream skirt could be skin from behind)
		)
		if w.far then
			-- The slits are not cut there: a line each.
			Cut.split(
				skirt,
				outer(function(x, y, z)
					local at = math.abs(math.atan2(x, -z))
					return math.min(
						0.024 - math.min(math.abs(at - 0.524), math.abs(at - 2.72)) * 0.6,
						TOP - y
					)
				end),
				w.ink
			)
		end
		w:Put(skirt, {
			name = "skirt",
			line = INK,
			thin = 1.4,
			bind = Skirt.bind(w, 1.95, 1.3),
			tones = {
				tint = Lay.tone,
				drawn = outer(function(x: number, y: number, z: number): number
					local a = math.atan2(x, -z)
					-- Under the belt, in soft bows, and along the left edge of each panel.
					local belt = y - 1.86 + 0.045 * math.cos(a * 4)
					-- The side that looks away from the light.
					return math.max(belt, -x - 0.6 - 0.2 * (1.9 - y))
				end),
			},
		})

		-- ── Belt and buckle ──
		local belt = Loft.make({
			{ 1.945, 0.5, 0.46, 0.4 },
			{ 1.965, 0.565, 0.515, 0.455 },
			{ 2.08, 0.57, 0.52, 0.46 },
			{ 2.195, 0.55, 0.505, 0.445 },
			{ 2.215, 0.49, 0.45, 0.39 },
		}, {
			sides = if w.far then 16 else 26,
			bottom = false,
			top = false,
			crisp = 100,
			colour = belted,
		})
		w:Put(belt, {
			name = "belt",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return math.max(2.0 - y, if z < 0 then 0.24 - math.abs(x) else -1)
				end,
			},
		})
		w:Cover(Field.column({ { 1.9, 0.57, 0.53, 0.47 }, { 2.25, 0.57, 0.53, 0.47 } }, 0.02))
		-- (One frame with the black strap in it; the pin points to its middle.)
		local BX, BY, BZ = 0.01, 2.045, -0.53
		local buckle = w.Skin.over(
			Field.box(BX, BY, BZ, 0.21, 0.165, 0.055, 0.055),
			{ BX - 0.25, BY - 0.2, BZ - 0.1, BX + 0.25, BY + 0.2, BZ + 0.1 },
			0.07,
			{ colour = gold }
		)
		local function frame(x: number, y: number): number
			local p, q = math.max(math.abs(x - BX) - 0.085, 0), math.max(math.abs(y - BY) - 0.045, 0)
			return 0.05 - math.sqrt(p * p + q * q)
		end
		Lay.on(w, buckle, function(x, y, z)
			return if z > BZ then -0.3 else frame(x, y)
		end, black, 0.026)
		Lay.on(w, buckle, function(x, y, z)
			return if z > BZ
				then -0.3
				else math.min(0.028 - math.abs(y - BY - 0.005), 0.07 - math.abs(x - BX - 0.12))
		end, gold, 0.02)
		w:Put(buckle, {
			name = "buckle",
			bind = "waist",
			far = true,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(_, y)
					return math.max(BY - 0.115 - y, 0)
				end,
			},
		})

		-- ── The sock ──
		local SX, SZ = -0.37, -0.72
		local press = { 0, 0, 1, 0.62 }
		local sock = (
			Field.join(
				0.07,
				Field.rod({ SX, 1.76, SZ }, { SX - 0.02, 1.38, SZ - 0.02 }, 0.142, 0.135, press),
				Field.rod({ SX, 1.36, SZ - 0.02 }, { SX - 0.17, 1.2, SZ - 0.03 }, 0.15, 0.13, press)
			)
		)
		local top = Field.both(0.03, sock, Field.plane(0, 1, 0, 1.86))
		local knit = w.Skin.over(top, { -0.85, 0.95, -0.9, -0.12, 1.95, -0.45 }, 0.1, { colour = WHITE })
		-- Stripes lie across the leg; on the foot a patch at the heel, one stripe, the toes.
		Cut.split(knit, function(_, y)
			local s = 1.87 - y
			if s < 0.125 then
				return 0.125 - s
			end
			-- (Lower down they are bent, as the leg is.)
			return if y < 1.4 then -0.3 else 0.032 - math.abs((s - 0.195) % 0.13 - 0.032)
		end, MINT)
		local function foot(x: number, y: number): number
			return (SX - x) * 0.7 + (1.36 - y) * 0.71
		end
		Cut.split(knit, function(x, y)
			local far = foot(x, y)
			return if y > 1.42 then -0.3 else math.max(0.034 - math.abs(far - 0.09), far - 0.225)
		end, MINT)
		Cut.split(knit, function(x, y)
			return 0.12 - math.sqrt((x - SX - 0.13) ^ 2 + (y - 1.33) ^ 2)
		end, MINT)
		local chain = w:Chain({
			name = "sock",
			kind = "cloth",
			above = "root",
			points = { V(SX, 1.98, SZ + 0.06), V(SX, 1.6, SZ), V(SX - 0.1, 1.15, SZ) },
			stiff = 0.3,
			damp = 0.4,
			heavy = 0.6,
			wind = 1,
		})
		w:Put(knit, {
			name = "sock",
			bind = chain,
			home = "waist",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					-- A crescent along its left side; a line of shade under the cuff.
					return math.max(sock(x - 0.045, y - 0.03, SZ), 0.012 - math.abs(y - 1.735))
				end,
			},
		})
		if not w.far then
			local ring = Loft.hoop(0.085, 0.034, 0.034, { sides = 10, colour = gold, crisp = 100 })
			w:Put(ring, {
				name = "ring",
				on = "waist",
				at = w.Figure.bind("waist"):Inverse()
					* CFrame.new(SX, 1.93, SZ + 0.02)
					* CFrame.Angles(math.rad(90), 0, 0),
				bind = chain,
				line = 0.022,
				tones = false,
			})
			local hook = w.Lock.make({
				path = { V(SX + 0.06, 2.16, -0.5), V(SX + 0.02, 2.13, -0.62), V(SX, 2.0, -0.66) },
				wide = { 0.05, 0.05, 0.045 },
				thick = 1,
				out = V(0, 1, 0),
				rings = 3,
				flat = true,
				across = { -1, 0, 1 },
				colour = gold,
			})
			w:Put(hook, { name = "ring", bind = "root", line = 0.022, tones = false })
		end
	end,
}
