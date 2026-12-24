--!native
-- Wallflower Coat: a coat sewn from the wallpaper of a room that never ends: thin upright stripes, wide sleeves with one faded flower,
-- a high collar, round brass buttons. The straps of the pack cross on the chest under a round lamp. The coat ends at the hips, its
-- skirt is bottom/skirtingboard. All places are read off the sheet (tools/cells.py yellowrooms grid 3.4 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Sleeve = require(script.Parent.Parent.Parent.Build.Sleeve)
local Strap = require(script.Parent.Parent.Parent.Build.Strap)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)
local Wallpaper = require(script.Parent.Parent.Parent.Build.Wallpaper)
local V = Vector3.new

local INK = 0.034

return {
	id = "wallflower",
	slot = "top",
	name = "Wallflower Coat",
	set = "yellowrooms",
	tier = 3,
	channels = { "main", "metal", "accent", "glow" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local abs, min, max, sqrt = math.abs, math.min, math.max, math.sqrt
		local c, t = w.colours, Wallpaper.tints(w)
		local cloth = t.cloth
		local trunk = Torso.bind(w)

		-- ── The body ──
		local ROWS = {
			{ 1.6, 0.54, 0.5, 0.46 },
			{ 1.575, 0.585, 0.545, 0.5 },
			{ 1.75, 0.565, 0.53, 0.485 },
			{ 1.95, 0.545, 0.51, 0.47 },
			{ 2.2, 0.525, 0.49, 0.45 },
			{ 2.5, 0.505, 0.47, 0.43 },
			{ 2.7, 0.475, 0.435, 0.405 },
			{ 2.82, 0.43, 0.395, 0.37 },
			{ 2.91, 0.36, 0.35, 0.33 },
			{ 2.97, 0.3, 0.3, 0.29 },
		}
		local body = Loft.make(ROWS, {
			sides = if w.far then 14 else 26,
			bottom = false,
			top = false,
			crisp = 60,
			colour = cloth,
		})
		local outer = {}
		for n = 2, #ROWS do
			outer[n - 1] = ROWS[n]
		end
		local form = Field.column(outer, 0.02)
		-- The front of her chest, `out` studs outside of the cloth.
		local function chest(x: number, y: number, out: number): Vector3
			local a, b = -1, 0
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
		local COLLAR = {
			{ 2.85, 0.33, 0.33, 0.31 },
			{ 2.865, 0.352, 0.362, 0.335 },
			{ 3.0, 0.375, 0.39, 0.355 },
			{ 3.15, 0.408, 0.42, 0.385 },
			{ 3.165, 0.395, 0.405, 0.372 },
			{ 3.15, 0.375, 0.385, 0.352 },
			{ 2.98, 0.33, 0.34, 0.31 },
		}
		local SLEEVE = {
			{ -1.03, 0.222, 0.325, 0.322, 0.04 },
			{ -0.72, 0.214, 0.29, 0.288, 0.03 },
			{ -0.4, 0.2, 0.25, 0.25, 0.012 },
			{ -0.1, 0.19, 0.216, 0.218, 0 },
			{ 0.05, 0.165, 0.182, 0.185, 0 },
			{ 0.13, 0.115, 0.128, 0.13, 0 },
			{ 0.175, 0.05, 0.06, 0.06, 0 },
		}
		-- Where the straps lie: over the shoulders, across the chest to the other side, under the arm to the pack.
		local shoulder = Field.pair(
			Field.put(Field.rod({ 0, 0.0, 0 }, { 0, -0.3, 0 }, 0.185, 0.2), w.Figure.bind("rightshoulder"))
		)
		local under = Field.join(0.2, form, shoulder)
		local HARNESS = {
			V(0.33, 2.36, 0.46),
			V(0.38, 2.68, 0.42),
			V(0.39, 2.86, 0.3),
			V(0.41, 3.0, 0.02),
			V(0.38, 2.9, -0.28),
			V(0.22, 2.72, -0.44),
			V(0, 2.53, -0.48),
			V(-0.24, 2.375, -0.46),
			V(-0.46, 2.24, -0.28),
			V(-0.54, 2.18, 0),
		}
		local strap, way = Strap.make(w, under, HARNESS, {
			half = 0.064,
			thick = 0.036,
			lift = 0.012,
			rings = if w.far then 9 else 22,
			colour = t.leather,
		})
		Wallpaper.stripes(w, body, 28, 0.025, 0, 0)
		if not w.far then
			-- The opening, one line; what lies on the cloth draws its line there: buttons, straps, sleeves, collar.
			Cut.split(body, function(x, _, z)
				return if z > 0 then -0.3 else 0.014 - abs(x)
			end, w.ink)
			local mirror = {}
			for i, p in way do
				mirror[i] = p * V(-1, 1, 1)
			end
			local wide = table.create(#way, 0.064 + INK * 0.9)
			Cut.split(body, Cut.strokes({ { way, wide, true }, { mirror, wide, true } }), w.ink)
			Cut.split(body, function(x, y, z)
				return if z > 0 then -0.3 else 0.12 - sqrt(x * x + (y - 2.09) ^ 2)
			end, w.ink)
			Sleeve.line(w, body, SLEEVE, 0.026)
			local band = Field.column({ COLLAR[2], COLLAR[3] }, 0.01)
			Cut.split(body, function(x, y, z)
				return 0.034 - band(x, y, z)
			end, w.ink)
		end
		local hanging = Sleeve.hanging(w, SLEEVE)
		w:Put(body, {
			name = "coat",
			bind = Torso.bind(w),
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					-- Beside the sleeves, under the collar, what the straps throw, above the ring.
					local side = 0.075 - hanging(x + 0.01, y + 0.02, z) - 0.03 * max(0, 2.6 - y)
					return max(side, y - 2.85, 1.86 - y)
				end,
			},
		})
		w:Cover(Field.grow(form, 0.08))

		-- ── The collar ──
		local collar = Loft.make(COLLAR, {
			sides = if w.far then 10 else 22,
			bottom = false,
			top = false,
			crisp = 60,
			colour = { cloth, cloth, cloth, cloth, Lay.tone(cloth), Lay.tone(cloth) },
			lift = function(degrees, row)
				-- It opens a finger wide above the button.
				local near = math.clamp(1 - min(degrees, 360 - degrees) / 17, 0, 1)
				return if row >= 4 and row <= 6 then -0.045 * near else 0
			end,
		})
		Wallpaper.stripes(w, collar, 26, 0.022, 0, 0)
		if not w.far then
			Cut.split(collar, function(x, y, z)
				return if z > 0 then -0.3 else max(0.013 - abs(x), 0.12 - sqrt(x * x + (y - 2.985) ^ 2))
			end, w.ink)
			-- A seam runs along its foot.
			Cut.split(collar, function(_, y, z)
				return 0.007 - abs(y - 2.915 + 0.03 * z)
			end, mix(t.stripe, w.ink, 0.3))
		end
		w:Put(collar, {
			name = "collar",
			bind = "waist",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return if sqrt((x / 0.36) ^ 2 + (z / 0.37) ^ 2) < 0.97
						then -0.1
						else max(-x - 0.27, 2.885 - y)
				end,
			},
		})

		-- ── The sleeves: pieces of their own that hang from the shoulder ──
		local rows = {
			{ -0.86, 0.17, 0.235, 0.235, 0.03 },
			{ -1.02, 0.19, 0.292, 0.29, 0.04 },
			{ -1.05, 0.206, 0.308, 0.305, 0.04 },
		}
		for _, row in SLEEVE do
			table.insert(rows, row)
		end
		local sleeve = Loft.make(rows, {
			sides = if w.far then 9 else 20,
			bottom = false,
			crisp = 70,
			colour = function(row)
				return if row == 1
					then Lay.tone(Lay.tone(cloth))
					elseif row == 2 then Lay.tone(cloth)
					else cloth
			end,
		})
		local function outside(_: number, y: number, _: number): number
			return y + 1.036
		end
		Wallpaper.stripes(w, sleeve, 13, 0.024, 0.02, 0, outside)
		Wallpaper.flower(w, sleeve, function(x, y, z)
			local a = math.atan2(-z, x - 0.03)
			if a < -0.6 or a > 2.2 then
				return nil, nil
			end
			return (a - 0.95) * 0.255, y + 0.655
		end, 0.98)
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y, z)
					return max(-x - 0.09 + 0.12 * (y + 0.5) + 0.05 * z, y + 0.02)
				end),
			},
		})
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, 0.02, 0 }, { 0, -1.0, 0 }, 0.31, 0.24),
					w.Figure.bind("rightshoulder")
				)
			)
		)

		-- ── The harness, cut for her right shoulder; the other one is its mirror image ──
		if not w.far then
			local edge = mix(t.leather, w.ink, 0.45)
			local seam = Cut.strokes({ { way, table.create(#way, 0.054), true } })
			-- A thin seam along both edges.
			Cut.split(strap, function(x, y, z)
				return 0.0045 - abs(seam(x, y, z) - 0.008)
			end, edge)
		end
		w:Put(strap, {
			name = "strap",
			pair = true,
			bind = trunk,
			line = INK,
			far = true,
			thin = 0.7,
			tones = {
				tint = Lay.tone,
				drawn = function(_: number, y: number): number
					return 2.42 - y
				end,
			},
		})

		-- ── The lamp ──
		local AT = chest(0, 2.545, 0.05)
		local grey = mix(mix(c.metal, w.ink, 0.7), 0x4C4644, 0.8)
		local place = CFrame.new(AT) * CFrame.Angles(math.rad(-90 + 3), 0, 0)
		local rim = w.Shape.new():Add(
			Loft.make({
				{ -0.04, 0.2 },
				{ 0.0, 0.235 },
				{ 0.02, 0.255 },
				{ 0.1, 0.268 },
				{ 0.15, 0.262 },
				{ 0.178, 0.226 },
				{ 0.18, 0.214 },
				{ 0.187, 0.206 },
				{ 0.172, 0.19 },
			}, {
				sides = if w.far then 10 else 22,
				bottom = false,
				top = false,
				crisp = 50,
				colour = {
					Lay.tone(grey),
					grey,
					grey,
					grey,
					mix(grey, 0xFFFFFF, 0.1),
					w.ink,
					t.gold,
					t.gold,
				},
			}),
			place
		)
		w:Put(rim, {
			name = "lamp",
			bind = "waist",
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					local far = sqrt((x - 0.03) ^ 2 + (y - AT.Y - 0.04) ^ 2)
					return if sqrt(x * x + (y - AT.Y) ^ 2) < 0.218 then -0.1 else far - 0.262
				end,
			},
		})
		-- The glass: its rim is painted yellow, only its middle shines.
		local function dome(rows: any, colour: any): any
			return w.Shape.new():Add(
				Loft.make(
					rows,
					{ sides = if w.far then 8 else 16, bottom = false, crisp = 100, colour = colour }
				),
				place
			)
		end
		local honey = mix(c.glow, t.gold, 0.5)
		w:Put(
			dome({ { 0.17, 0.202 }, { 0.196, 0.182 }, { 0.208, 0.15 } }, { honey, mix(honey, c.glow, 0.45) }),
			{
				name = "glass",
				bind = "waist",
				line = false,
				tones = false,
				far = true,
				thin = false,
			}
		)
		w:Put(dome({ { 0.2, 0.156 }, { 0.216, 0.11 }, { 0.224, 0.05 } }, mix(c.glow, 0xFFFFFF, 0.25)), {
			name = "light",
			bind = "waist",
			finish = "glow",
			far = true,
			thin = false,
		})
		w:Spot("lamp", "waist", place * V(0, 0.2, 0))

		-- ── The buttons ──
		Wallpaper.stud(w, {
			{ at = V(0, 2.985, -0.388), out = V(0, 0.05, -1), r = 0.095, high = 0.09 },
			{ at = chest(0, 2.09, 0), out = V(0, 0.04, -1), r = 0.095, high = 0.09 },
		}, { bind = trunk })
	end,
}
