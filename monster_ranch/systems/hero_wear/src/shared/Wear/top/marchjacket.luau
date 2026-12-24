--!native
-- Marching Jacket: the turquoise uniform of a tin drummer: two cream cords across the chest, four large golden buttons, a high
-- collar, golden epaulettes with fringes, a golden strap down the back. Thin seams and rivets where the tin is joined.
-- All places are read off the sheet (tools/cells.py windup grid 3.4 0).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Mech = require(script.Parent.Parent.Parent.Build.Mech)
local Plate = require(script.Parent.Parent.Parent.Build.Plate)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local Stud = require(script.Parent.Parent.Parent.Build.Stud)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)
local Sweep = require(ReplicatedStorage.Systems.HeroWings.Build.Sweep)
local V = Vector3.new

local INK = 0.034

return {
	id = "marchjacket",
	slot = "top",
	name = "Marching Jacket",
	set = "windup",
	tier = 3,
	channels = { "main", "second", "metal", "glow" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local abs, min, max, sqrt, atan2 = math.abs, math.min, math.max, math.sqrt, math.atan2
		local c = w.colours
		local cloth, gold = c.main, mix(c.metal, c.glow, 0.5)
		local cream = mix(c.second, c.glow, 0.13)
		local lit = mix(cloth, 0xFFFFFF, 0.2)
		local pale = mix(gold, 0xFFFFFF, 0.45)
		local seam = mix(cloth, w.ink, 0.62)
		local index = w.Figure.INDEX

		-- ── The trunk ──
		local rows = {
			{ 1.64, 0.535, 0.475, 0.435 },
			{ 1.54, 0.575, 0.512, 0.457 },
			{ 1.515, 0.605, 0.54, 0.485 },
			{ 1.55, 0.612, 0.552, 0.492 },
			{ 1.75, 0.587, 0.535, 0.48 },
			{ 2.05, 0.558, 0.51, 0.455 },
			{ 2.35, 0.532, 0.492, 0.435 },
			{ 2.6, 0.508, 0.468, 0.415 },
			{ 2.78, 0.47, 0.43, 0.395 },
			{ 2.9, 0.4, 0.375, 0.345 },
			{ 2.98, 0.32, 0.31, 0.3 },
		}
		-- The hem hangs lower behind.
		local function hang(degrees: number, y: number): number
			return 0.07 * math.cos(math.rad(degrees)) * math.clamp((2.1 - y) / 0.5, 0, 1)
		end
		local body = Loft.make(rows, {
			sides = if w.far then 16 else 30,
			bottom = false,
			top = false,
			crisp = 60,
			colour = function(row)
				return if row == 1 then Lay.tone(cloth) else cloth
			end,
			lift = function(degrees, row)
				return hang(degrees, rows[row][1])
			end,
		})
		local outer = {}
		for n = 3, #rows do
			outer[n - 2] = rows[n]
		end
		local form = Field.column(outer, 0.02)
		-- What lies on her chest: how far out it is there.
		local function chest(x: number, y: number, out: number): Vector3
			local a, b = -0.9, 0
			for _ = 1, 18 do
				local m = (a + b) / 2
				if form(x, y, m) > out then
					a = m
				else
					b = m
				end
			end
			return V(x, y, (a + b) / 2)
		end

		local CORDS = {
			{ { 0.49, 2.86 }, { 0.4, 2.755 }, { 0.22, 2.655 }, { 0, 2.63 } },
			{ { 0.515, 2.68 }, { 0.44, 2.5 }, { 0.26, 2.365 }, { 0, 2.33 } },
		}
		local paths, shadows = {}, {}
		for n, half in CORDS do
			local path = {}
			for i = 1, 4 do
				path[i] = chest(half[i][1], half[i][2], 0.07)
			end
			-- Its ends hang under the epaulettes.
			path[1] = if n == 1 then V(0.52, 2.86, -0.2) else V(0.55, 2.72, -0.2)
			for i = 3, 1, -1 do
				path[8 - i] = path[i] * V(-1, 1, 1)
			end
			paths[n] = path
			local way = w.Lock.soft(path, 5)
			shadows[n] = { way, table.create(#way, 0.123), true }
		end
		local collarRows = {
			{ 2.865, 0.385, 0.375, 0.335 },
			{ 2.89, 0.402, 0.396, 0.35 },
			{ 3.05, 0.388, 0.384, 0.337 },
			{ 3.115, 0.38, 0.376, 0.33 },
			{ 3.13, 0.36, 0.355, 0.31 },
			{ 3.06, 0.33, 0.325, 0.285 },
		}
		-- Where her arms hang down lies a line.
		local function pit(x: number, y: number, z: number): number
			return abs(x) - 0.475 - (if z < 0 then 0.075 else 0.1) * max(2.65 - y, -0.2)
		end
		local strap = Mech.box(0, 1.95, 0.142, 0.46, 0.142)
		local function back(x: number, y: number, z: number): number
			return if z < 0 then -0.3 else strap(x, y)
		end
		local function dots(list: { { number } }): any
			return function(x, y, z)
				local best = -0.3
				for _, o in list do
					if o[4] * z > 0 then
						best = max(best, o[3] - sqrt((abs(x) - o[1]) ^ 2 + (y - o[2]) ^ 2))
					end
				end
				return best
			end
		end
		if not w.far then
			-- Joined from two halves of tin: a seam down her sides, with rivets.
			Cut.split(body, function(x, y, z)
				return if y > 2.95
					then -0.2
					else max(
						0.007 - abs(abs(x) - 0.4) - (if z < 0 then 1 else 0),
						0.007 - abs(y - 1.66 - hang(math.deg(atan2(x, -z)), 1.66))
					)
			end, seam)
			local rivets = dots({
				{ 0.445, 2.62, 0.017, 1 },
				{ 0.445, 2.25, 0.017, 1 },
				{ 0.445, 1.88, 0.017, 1 },
				{ 0.36, 1.6, 0.015, -1 },
				{ 0.12, 1.65, 0.015, -1 },
				{ 0.36, 1.53, 0.015, 1 },
			})
			Lay.on(w, body, rivets, gold, 0.014)
		end
		-- The small buttons the cords are hung on, and the bar between the two lower large ones.
		Lay.on(w, body, dots({ { 0.29, 2.735, 0.052, -1 }, { 0.29, 2.47, 0.052, -1 } }), gold, 0.024)
		Lay.on(w, body, function(x, y, z)
			return if z > 0 then -0.3 else min(0.24 - abs(x), 0.032 - abs(y - 1.865))
		end, mix(cream, cloth, 0.4), 0.018)
		-- The strap down her back, below the key.
		Lay.on(w, body, back, gold, INK)
		if not w.far then
			Cut.split(body, function(x, y, z)
				return min(back(x, y, z) - 0.03, 0.012 - abs(x + 0.09))
			end, pale)
			local studs = dots({ { 0, 2.25, 0.068, 1 }, { 0, 1.685, 0.068, 1 } })
			Lay.on(w, body, studs, gold, 0.026)
			Cut.split(body, dots({ { 0.012, 2.27, 0.022, 1 }, { 0.012, 1.705, 0.022, 1 } }), pale)
			Cut.line(body, function(x, y, z)
				return if y > 1.6 and y < 2.95 then pit(x, y, z) else 0.4
			end, INK, w.ink)
			-- What lies on it draws its line on the cloth: cords, large buttons, collar.
			Cut.split(body, Cut.strokes(shadows), w.ink)
			Cut.split(body, dots({ { 0.29, 2.185, 0.127, -1 }, { 0.29, 1.87, 0.127, -1 } }), w.ink)
			local band = Field.column({ collarRows[2], collarRows[3] }, 0.01)
			Cut.split(body, function(x, y, z)
				return 0.036 - band(x, y + 0.02 * -z / 0.38 - 0.0, z)
			end, w.ink)
			-- The light of painted tin on her chest.
			local glint = Cut.strokes({ { { V(0.44, 2.36, 0), V(0.45, 2.22, 0) }, { 0.016, 0.02 }, true } })
			Cut.split(body, function(x, y, z)
				return if z > 0 then -0.3 else glint(x, y, 0)
			end, mix(cloth, 0xFFFFFF, 0.75))
		end
		-- Tin does not fold: behind, where the strap lies, the hem stays with her hips.
		local soft = w.Bind.soft
		local close = w.Bind.mix(Torso.bind(w), Skirt.close(w), function(x, _, z)
			return 1 - soft(-0.05, 0.15, z) * (1 - soft(0.16, 0.42, abs(x)))
		end)
		w:Put(body, {
			name = "jacket",
			bind = close,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local far = pit(x, y, z)
					local low = 1.6 + hang(math.deg(atan2(x, -z)), 1.6) - y
					if back(x, y, z) > 0 then
						return -back(x - 0.025, y - 0.02, z)
					end
					-- Under her arms, the hem, the collar, and what cords and strap throw.
					local thrown = if z > 0 then min(back(x + 0.03, y + 0.04, z), 0.3) else -1
					return max(far + 0.045, low, y - 2.87, thrown)
				end,
			},
		})
		w:Cover(Field.grow(form, 0.08))

		-- ── Four large buttons ──
		local domes = {}
		for _, y in { 2.185, 1.87 } do
			table.insert(domes, { at = chest(0.29, y, 0), out = V(0.42, 0.08, -1), r = 0.1, high = 0.075 })
		end
		local knobs = Stud.make(w, domes, { colour = gold, sides = if w.far then 6 else 14 })
		local function off(x: number, y: number, dx: number, dy: number): number
			return sqrt(
				(abs(x) - 0.29 - dx) ^ 2 + (abs(y - 2.0275) - 0.1575 - (if y > 2.0275 then dy else -dy)) ^ 2
			)
		end
		Cut.split(knobs, function(x, y)
			return 0.026 - off(x, y, 0.028, 0.035)
		end, pale)
		w:Put(knobs, {
			name = "button",
			pair = true,
			bind = close,
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return off(x, y, 0.02, 0.028) - 0.082
				end,
			},
		})

		-- ── Two cords, each laid of thick strands ──
		for n, half in CORDS do
			local path = paths[n]
			local many = if n == 1 then 10 else 12
			local cord = Sweep.make({
				path = path,
				wide = 0.06,
				sides = if w.far then 4 else 8,
				rings = if w.far then 7 else 18,
				ends = { 0, 0 },
				colour = cream,
				place = true,
			})
			if not w.far then
				Cut.split(cord, function(_, _, _, _, _, _, p, q, h)
					local u = p * many + 0.22 * (q or 0) + 0.12 * (h or 0)
					return 0.007 - abs(u - math.floor(u) - 0.5) * 1.25 / many
				end, mix(Lay.tone(cream), w.ink, 0.6))
			end
			w:Put(cord, {
				name = "cord",
				thin = if w.far then false else 1,
				bind = "waist",
				line = if w.far then nil else 0.03,
				far = true,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number): number
						local u = min(abs(x) / half[1][1], 1)
						return half[4][2] + (half[1][2] - half[4][2]) * u ^ 2.4 - 0.018 - y
					end,
				},
			})
		end

		-- ── The collar ──
		local collar = Loft.make(collarRows, {
			sides = if w.far then 10 else 24,
			bottom = false,
			top = false,
			crisp = 60,
			colour = { cloth, cloth, cloth, gold, Lay.tone(cloth) },
			lift = function(degrees)
				return -0.02 * math.cos(math.rad(degrees))
			end,
		})
		Lay.on(w, collar, function(x, y, z)
			local top = y - 3.075 + 0.02 * -z / 0.38
			local slit = if z > 0 then -0.3 else 0.068 - abs(x)
			return max(top, slit)
		end, gold, 0.022)
		if not w.far then
			Cut.split(collar, function(x, _, z)
				return if z > 0 then -0.3 else 0.013 - abs(x)
			end, w.ink)
			Cut.split(collar, function(x, y, z)
				return if z > 0 then -0.3 else 0.026 - sqrt((abs(x) - 0.135) ^ 2 + (y - 2.985) ^ 2)
			end, mix(cloth, 0xFFFFFF, 0.85))
		end
		w:Put(collar, {
			name = "collar",
			bind = "waist",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, _: number): number
					return max(abs(x) - 0.31, 2.895 - y)
				end,
			},
		})

		-- ── The sleeves: tin tubes, a seam and four rivets at the elbow ──
		local Z = -0.03
		local sleeve = Loft.make({
			{ -1.08, 0.15, 0.185, 0.175, 0, Z },
			{ -0.8, 0.166, 0.208, 0.198, 0, Z },
			{ -0.62, 0.166, 0.21, 0.2, 0, Z },
			{ -0.3, 0.16, 0.205, 0.197, 0, Z },
			{ -0.05, 0.152, 0.19, 0.185, 0, Z },
			{ 0.06, 0.12, 0.15, 0.15, -0.01, Z },
			{ 0.11, 0.05, 0.07, 0.07, -0.02, Z },
		}, {
			sides = if w.far then 9 else 20,
			bottom = false,
			crisp = 100,
			colour = cloth,
		})
		if not w.far then
			-- A broad painted light along the outer front.
			Cut.split(sleeve, function(x, y, z)
				local u = atan2(-(z - Z), x) * 0.19
				return min(0.055 - abs(u - 0.13), -0.17 - y)
			end, lit)
			Cut.split(sleeve, function(_, y)
				return 0.007 - abs(y + 0.62)
			end, seam)
			Lay.on(w, sleeve, function(x, y, z)
				local u = atan2(-(z - Z), x) / (2 * math.pi) * 5
				return 0.017 - sqrt(((u - math.floor(u) - 0.5) / 5 * 1.2) ^ 2 + (y + 0.655) ^ 2)
			end, gold, 0.014)
		end
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y, z)
					return max(-x - 0.075 + 0.1 * z, -0.745 - y)
				end),
			},
		})
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, 0.02, 0 }, { 0, -1.1, 0 }, 0.31, 0.24),
					w.Figure.bind("rightshoulder")
				)
			)
		)

		-- ── The epaulettes: a golden lid, a fringe below it ──
		local EX, EZ = 0.655, -0.02
		local caps = Loft.make({
			{ 2.72, 0.16, 0.22, 0.215, EX, EZ },
			{ 2.67, 0.208, 0.292, 0.282, EX, EZ },
			{ 2.69, 0.222, 0.308, 0.298, EX, EZ },
			{ 2.875, 0.2, 0.282, 0.272, EX, EZ },
			{ 2.885, 0.222, 0.312, 0.302, EX, EZ },
			{ 2.93, 0.236, 0.33, 0.32, EX, EZ },
			{ 2.98, 0.224, 0.316, 0.306, EX, EZ },
			{ 3.012, 0.17, 0.25, 0.24, EX, EZ },
		}, {
			sides = if w.far then 9 else 20,
			bottom = false,
			crisp = 100,
			colour = { Lay.tone(gold), gold, gold, gold, gold, gold, gold, gold },
			lift = function(degrees, row)
				return (if row > 3 then -0.028 else -0.018) * math.sin(math.rad(degrees))
			end,
		})
		local function level(x: number, y: number): number
			return y + 0.035 * (abs(x) - EX) / 0.23
		end
		if not w.far then
			local thin = mix(gold, w.ink, 0.72)
			Cut.split(caps, function(x, y, z)
				local u = atan2((abs(x) - EX) * 1.35, -(z - EZ)) / (2 * math.pi) * 16
				return min(
					0.0085 - abs(u - math.floor(u) - 0.5) / 16 * 1.75,
					2.865 - level(x, y),
					level(x, y) - 2.66
				)
			end, thin)
			Cut.line(caps, function(x, y)
				return level(x, y) - 2.878
			end, 0.026, w.ink)
			Cut.split(caps, function(x, y)
				return level(x, y) - 2.978
			end, pale)
		end
		w:Put(caps, {
			name = "epaulette",
			thin = 0.6,
			pair = true,
			line = INK,
			far = true,
			bind = Plate.on(index.waist, index.rightshoulder, index.leftshoulder, 0.35),
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, _: number): number
					local v = level(x, y)
					return if v > 2.878 then 2.905 - v else max(v - 2.835, 2.7 - v)
				end,
			},
		})
	end,
}
