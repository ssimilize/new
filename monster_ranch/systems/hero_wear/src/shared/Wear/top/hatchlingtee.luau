--!native
-- Hatchling Tee: a white shirt with short wide sleeves, a thick round collar like a ring, the braces of the shell lie on it.
-- All places are read off the sheet (tools/cells.py hatched grid).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)

local INK = 0.035

return {
	id = "hatchlingtee",
	slot = "top",
	name = "Hatchling Tee",
	set = "hatched",
	tier = 2,
	channels = { "main", "accent" },
	make = function(w)
		local Field, Loft = w.Field, w.Loft
		local c = w.colours
		-- White in the lilac shade of the sheet, as the shell on her head has it.
		local function tint(colour: number): number
			return if colour == c.main and w.Colour.bright(colour) > 0.9
				then w.Colour.mix(colour, 0xB9A6E4, 0.5)
				else Lay.tone(colour)
		end
		local rows = {
			{ 1.72, 0.6, 0.58, 0.5 },
			{ 1.76, 0.67, 0.64, 0.55 },
			{ 2.0, 0.685, 0.665, 0.555 },
			{ 2.2, 0.68, 0.675, 0.54 },
			{ 2.4, 0.655, 0.64, 0.51 },
			{ 2.6, 0.605, 0.575, 0.47 },
			{ 2.78, 0.535, 0.5, 0.425 },
			{ 2.92, 0.44, 0.42, 0.37 },
			{ 3.02, 0.31, 0.33, 0.31 },
		}
		local body = Loft.make(rows, {
			sides = if w.far then 16 else 30,
			bottom = false,
			top = false,
			crisp = 80,
			colour = c.main,
		})
		-- The braces: from the collar down into the shell, in front and behind.
		local function brace(x: number, y: number, z: number): number
			local t = math.clamp((2.88 - y) / 0.71, 0, 1.4)
			local middle, half = 0.325 + 0.1 * t, 0.092 + 0.012 * t
			if z > 0 then
				middle, half = 0.285 + 0.155 * t, 0.08 + 0.022 * t
			end
			return half - math.abs(math.abs(x) - middle)
		end
		Lay.on(w, body, brace, c.accent, 0.03)
		w:Put(body, {
			name = "shirt",
			bind = Skirt.close(w),
			line = INK,
			tones = {
				tint = tint,
				drawn = function(x: number, y: number, z: number): number
					if brace(x, y, z) > 0 then
						return y - 2.83
					end
					-- Under the collar, along the arms, a soft fold at the waist.
					local collar = y - 2.8 - 0.03 * math.cos(x * 6)
					local pit = math.abs(x) - 0.55 - (if z < 0 then 0.1 else 0.14) * math.max(2.85 - y, -0.2)
					local low = 2.12 + 0.05 * math.sin(math.atan2(x, -z) * 6) - y
					return math.max(collar, pit, low)
				end,
			},
		})
		local under = {}
		for n = 2, #rows do
			under[n - 1] = rows[n]
		end
		w:Cover(Field.grow(Field.column(under, 0.02), 0.07))

		-- ── Short sleeves, wide enough for a wing ──
		local LOW = -0.6
		local sleeve = Loft.make({
			{ LOW + 0.12, 0.15, 0.24, 0.24 },
			{ LOW + 0.015, 0.165, 0.305, 0.305 },
			{ LOW, 0.19, 0.335, 0.335 },
			{ LOW + 0.03, 0.2, 0.345, 0.345 },
			{ LOW + 0.2, 0.21, 0.335, 0.33 },
			{ -0.22, 0.215, 0.31, 0.3 },
			{ -0.02, 0.205, 0.265, 0.26 },
			{ 0.09, 0.16, 0.2, 0.2 },
			{ 0.17, 0.07, 0.1, 0.1 },
		}, {
			sides = if w.far then 12 else 20,
			bottom = false,
			crisp = 60,
			colour = {
				Lay.tone(tint(c.main)),
				w.ink,
				c.main,
			},
		})
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			tones = {
				tint = tint,
				drawn = Lay.own(w, "arm", function(x, y, z)
					return math.max(-x - 0.1 - 0.1 * (y - LOW), LOW + 0.05 + 0.03 * math.sin(z * 12) - y)
				end),
			},
		})
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, 0.02, 0 }, { 0, LOW + 0.1, 0 }, 0.31, 0.26),
					w.Figure.bind("rightshoulder")
				)
			)
		)

		-- ── The collar: a stuffed ring, higher behind ──
		local collar = Loft.make({
			{ 2.97, 0.26, 0.29, 0.28 },
			{ 2.92, 0.35, 0.39, 0.34 },
			{ 2.935, 0.42, 0.475, 0.395 },
			{ 3.0, 0.46, 0.53, 0.435 },
			{ 3.08, 0.47, 0.54, 0.445 },
			{ 3.15, 0.45, 0.515, 0.425 },
			{ 3.2, 0.4, 0.455, 0.38 },
			{ 3.21, 0.34, 0.385, 0.33 },
			{ 3.17, 0.28, 0.32, 0.28 },
			{ 3.08, 0.25, 0.28, 0.26 },
		}, {
			sides = if w.far then 14 else 28,
			bottom = false,
			top = false,
			crisp = 100,
			lift = function(degrees)
				return -0.05 * math.cos(math.rad(degrees))
			end,
			colour = c.accent,
		})
		w:Put(collar, {
			name = "collar",
			bind = Skirt.close(w),
			line = INK,
			tones = {
				tint = tint,
				drawn = function(x: number, y: number, z: number): number
					return math.max(3.0 + 0.05 * z - y, -x - 0.36)
				end,
			},
		})
		w:Cover(Field.column({ { 2.85, 0.42, 0.44, 0.38 }, { 3.12, 0.36, 0.38, 0.34 } }, 0.02))
	end,
}
