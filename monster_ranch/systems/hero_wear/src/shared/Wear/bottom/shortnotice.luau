--!native
--[[
	Short Notice: the skirt of the tunic, short and stiff as marble, slanting folds and two cracks mended with gold; below it
	shorts of the same cloth, in its shade. All places are read off the sheet (tools/cells.py laurel grid 3.4 0).
]]
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Marble = require(Build.Marble)
local Skirt = require(Build.Skirt)

local Seat = require(game:GetService("ReplicatedStorage").Packages.Wear).Seat

local INK = 0.034

return {
	id = "shortnotice",
	slot = "bottom",
	name = "Short Notice",
	set = "laurel",
	tier = 2,
	channels = { "main", "metal", "second", "tip" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local stone, done = Lay.night(w, c.main)
		local tint, vein = Marble.tone(w, stone)
		-- The drawing has no shorts: they are the skirt's own shade, so that they show as little as can be when she runs.
		local under = w.Colour.mix(tint(stone), c.second, 0.12)

		-- ── The skirt ──
		local HEM = 1.325
		local ROWS = {
			{ 2.24, 0.385, 0.37, 0.32 },
			{ 2.1, 0.405, 0.45, 0.365 },
			{ 1.9, 0.46, 0.535, 0.415 },
			{ 1.65, 0.555, 0.605, 0.465 },
			{ 1.38, 0.65, 0.67, 0.515 },
			{ HEM, 0.66, 0.68, 0.52 },
		}
		local function rise(degrees: number): number
			return 0.05 * math.sin(math.rad(degrees)) ^ 2 + 0.03 * math.max(0, math.cos(math.rad(degrees)))
		end
		local skirt, form = Skirt.make(w, {
			rows = ROWS,
			sides = if w.far then 18 else 28,
			inner = { 4, 6 },
			colour = stone,
			inside = tint(stone),
			thick = 0.03,
			lift = function(degrees, i)
				return rise(degrees) * math.clamp((1.95 - ROWS[i][1]) / (1.95 - HEM), 0, 1)
			end,
		})
		local FRONT = {
			{ 0.48, 1.88 },
			{ 0.42, 1.77 },
			{ 0.31, 1.69 },
			{ 0.3, 1.6 },
			{ 0.33, 1.53 },
			{ 0.25, 1.47 },
			{ 0.12, 1.39 },
			{ 0.02, 1.3 },
		}
		local BACK = {
			{ 0.02, 1.66 },
			{ 0.16, 1.62 },
			{ 0.28, 1.56 },
			{ 0.42, 1.54 },
			{ 0.5, 1.47 },
			{ 0.64, 1.42 },
		}
		local red, _, blue = w.Colour.split(stone)
		local sewn = Seat.near(stone) and red > blue
		if sewn then -- (white stone has its folds and its gold)
			-- In a colour somebody could take for skin it shows how it is sewn: a seam over the hem, gathers from the waist.
			local thick = if w.far then 0.03 else 0.014
			local function outer(rule: any): any
				return function(x, y, z, a, _, k)
					return if Skirt.inside(x, z, a, k) then -0.3 else rule(x, y, z)
				end
			end
			Cut.split(
				skirt,
				outer(function(x, y, z)
					return thick - math.abs(y - HEM - rise(math.deg(math.atan2(x, -z))) - 0.11)
				end),
				w.ink
			)
			Cut.split(
				skirt,
				outer(function(x, y, z)
					local turn = math.deg(math.atan2(x, -z)) / 24
					local off = math.abs(turn - math.floor(turn) - 0.5) * 24
					return math.min(thick - math.rad(off) * math.sqrt(x * x + z * z), y - HEM - 0.15)
				end),
				w.ink
			)
		end
		if not w.far then
			if not sewn then
				Marble.crease(w, skirt, vein, {
					{ -1, { { -0.56, 1.55 }, { -0.3, 1.6 }, { 0.05, 1.79 }, { 0.44, 2.14 } } },
					{ -1, { { -0.37, 2.1 }, { -0.27, 1.95 }, { -0.16, 1.88 } } },
					{ -1, { { -0.2, 1.89 }, { 0, 1.91 }, { 0.22, 2.0 } } },
					{ -1, { { 0.0, 1.58 }, { 0.18, 1.64 }, { 0.32, 1.76 } } },
					{ -1, { { 0.39, 1.55 }, { 0.42, 1.45 }, { 0.46, 1.38 } } },
					{ 1, { { 0.39, 2.1 }, { 0.34, 1.97 }, { 0.14, 1.88 } } },
					{ 1, { { 0.54, 2.0 }, { 0.42, 1.78 }, { 0.2, 1.7 } } },
					{ 1, { { -0.5, 1.52 }, { -0.44, 1.44 }, { -0.42, 1.36 } } },
				})
			end
		end
		Marble.crack(w, skirt, c.metal, { { -1, FRONT }, { 1, BACK } })
		if not w.far then
			-- The line under the bag of the tunic, which hangs over it.
			Cut.split(skirt, function(x, y, z, a, _, k)
				local hem = 2.15 - 0.075 * x / math.sqrt(x * x + z * z)
				return if Skirt.inside(x, z, a, k) then -0.3 else 0.03 - math.abs(y - hem)
			end, w.ink)
		end
		local soft = Marble.shade({
			{ -1, { { -0.5, 1.6 }, { -0.25, 1.67 }, { 0.05, 1.86 }, { 0.42, 2.16 } }, 0.04 },
			{ -1, { { -0.42, 2.12 }, { -0.3, 2.02 }, { -0.12, 1.94 }, { 0.2, 2.05 } }, 0.05 },
			{ -1, { { 0.0, 1.54 }, { 0.18, 1.6 }, { 0.32, 1.72 } }, 0.022 },
			{ -1, { { 0.42, 1.62 }, { 0.46, 1.48 }, { 0.54, 1.36 } }, 0.05 },
			{ 1, { { 0.46, 2.1 }, { 0.38, 1.93 }, { 0.12, 1.84 } }, 0.04 },
			{ 1, { { 0.56, 1.96 }, { 0.44, 1.73 }, { 0.2, 1.66 } }, 0.03 },
			{ 1, { { -0.54, 1.56 }, { -0.49, 1.44 }, { -0.5, 1.36 } }, 0.045 },
		})
		local hang = Skirt.hang(w)
		w:Put(skirt, {
			name = "skirt",
			line = INK,
			bind = hang,
			tones = {
				tint = tint,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					if Skirt.inside(x, z, a, k) then
						return -1
					end
					-- Under the bag, along the hem and at her left side, in the folds.
					return math.max(
						y - 2.1 - 0.12 * x * (if z < 0 then -1 else 1),
						1.375 + 0.02 * math.sin(math.atan2(x, -z) * 5) - y,
						-x - 0.52 - 0.1 * (1.4 - y),
						soft(x, y, z, a, nil, k)
					)
				end,
			},
		})
		-- From below one looks into it: a lid from its lining up to the shorts.
		w:Put(
			Loft.make({ { 1.6, 0.42, 0.36, 0.36 }, { 1.42, 0.6, 0.61, 0.47 } }, {
				sides = if w.far then 10 else 20,
				bottom = false,
				top = false,
				colour = tint(stone),
			}),
			{ name = "lining", line = false, tones = false, bind = hang }
		)
		w:Cover(Field.both(0, Field.grow(form, 0.05), Field.plane(0, -1, 0, -1.6)))

		-- ── Shorts, and her own legs down to the sandals ──
		local X = 0.3
		local hips = Field.column({
			{ 1.34, 0.2, 0.2, 0.2 },
			{ 1.48, 0.42, 0.24, 0.33 },
			{ 1.66, 0.46, 0.28, 0.345 },
			{ 1.85, 0.42, 0.3, 0.33 },
			{ 2.0, 0.4, 0.33, 0.3 },
		}, 0.1)
		local leg = Field.column({
			{ 0.95, 0.212, 0.222, 0.222, X - 0.012 },
			{ 1.12, 0.216, 0.228, 0.226, X - 0.008 },
			{ 1.27, 0.222, 0.236, 0.234, X },
			{ 1.33, 0.25, 0.24, 0.27, X },
			{ 1.45, 0.25, 0.225, 0.28, X },
			{ 1.7, 0.22, 0.2, 0.28, X - 0.02 },
		}, 0.03)
		local half = Field.both(0.03, Field.join(0.05, hips, leg), Field.plane(-1, 0, 0, -0.013))
		local shape = w.Skin.over(half, { -0.06, 0.88, -0.5, 0.75, 2.12, 0.5 }, 0.19, { colour = c.skin })
		local SHORTS = 1.315
		Lay.on(w, shape, function(_, y)
			return y - SHORTS
		end, under, 0.03)
		local right, left = w.Bind.limb("leg", 1), w.Bind.limb("leg", -1)
		w:Put(shape, {
			name = "trousers",
			pair = true,
			-- Below the hem and before, where the cloth lies on it, this is her thigh. Behind it goes exactly as the skirt does,
			-- or it comes through when she crouches.
			bind = w.Bind.mix(hang, function(x, y, z, out)
				return (if x > 0 then right else left)(x, y, z, out)
			end, function(_, y, z)
				return math.max((HEM - y) / 0.2, math.clamp(-z / 0.2, 0, 1) * (1.62 - y) / 0.25)
			end),
			-- (No ink where the cloth lies on it.)
			line = if w.far
				then INK
				else function(_, y)
					return INK * math.clamp((1.46 - y) / 0.06, 0, 1)
				end,
			tones = {
				tint = tint,
				drawn = function(x: number, y: number, _: number): number
					return math.max(
						if y > SHORTS then 0.12 - x else -1,
						math.min(y - 1.225, SHORTS - y),
						0.1 - x
					)
				end,
			},
		})
		w:Cover(
			Field.pair(Field.column({ { 1.0, 0.42, 0.45, 0.45, X }, { 1.7, 0.42, 0.45, 0.45, X } }, 0.02))
		)
		w:Cover(Field.column({ { 1.5, 0.72, 0.6, 0.6 }, { 2.2, 0.66, 0.55, 0.52 } }, 0.02))
		done()
	end,
}
