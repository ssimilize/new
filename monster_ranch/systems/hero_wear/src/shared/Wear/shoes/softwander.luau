--!native
-- Soft Wanderers: high soft boots that slump into folds around the ankle, with a thin sole.
-- All places are read off the sheet (tools/cells.py lanternmoth grid 3.4 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local V = Vector3.new

local INK = 0.034

return {
	id = "softwander",
	slot = "shoes",
	name = "Soft Wanderers",
	set = "lanternmoth",
	tier = 2,
	channels = { "metal", "accent" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c, mix = w.colours, w.Colour.mix
		local hide = mix(c.metal, 0x6A6B80, 0.46)
		local sole = Lay.tone(hide)
		local X = 0.305
		local ROWS = {
			{ 0.012, 0.09, 0.42, 0.2, X, 0, 2.2 },
			{ 0.012, 0.2, 0.46, 0.25, X, 0, 2.4 },
			{ 0.015, 0.235, 0.5, 0.29, X, 0, 2.4 },
			{ 0.045, 0.262, 0.535, 0.325, X, 0, 2.5 },
			{ 0.115, 0.268, 0.545, 0.33, X, 0, 2.5 },
			{ 0.2, 0.27, 0.545, 0.33, X, 0, 2.4 },
			{ 0.29, 0.268, 0.515, 0.325, X, 0, 2.3 },
			{ 0.36, 0.26, 0.45, 0.315, X, 0, 2.2 },
			{ 0.415, 0.25, 0.35, 0.305, X, 0, 2.1 },
			{ 0.45, 0.256, 0.315, 0.315, X, 0, 2 },
			{ 0.5, 0.278, 0.335, 0.345, X, 0, 2 },
			{ 0.555, 0.288, 0.35, 0.36, X, 0, 2 },
			{ 0.6, 0.275, 0.33, 0.34, X, 0, 2 },
			{ 0.66, 0.29, 0.34, 0.35, X, 0, 2 },
			{ 0.755, 0.302, 0.35, 0.36, X, 0, 2 },
			{ 0.785, 0.29, 0.34, 0.35, X, 0, 2 },
			{ 0.77, 0.25, 0.3, 0.31, X, 0, 2 },
			{ 0.7, 0.2, 0.24, 0.25, X, 0, 2 },
		}
		local rows = ROWS
		if w.far then
			rows = { ROWS[3], ROWS[4], ROWS[6], ROWS[8], ROWS[10], ROWS[12], ROWS[15], ROWS[18] }
		end
		local boot =
			Loft.make(rows, { sides = if w.far then 10 else 22, top = false, crisp = 60, colour = hide })
		Cut.split(boot, function(_, y)
			return 0.095 - y
		end, sole)
		Cut.line(boot, function(_, y)
			return y - 0.1
		end, INK * 0.8, w.ink)
		if not w.far then
			-- Under it, seen in the flight: a round moth spot at the ball of the foot, a plain heel.
			local function spot(x: number, z: number, r: number): any
				return function(px, y, pz)
					return if y > 0.04 then -0.4 else r - math.sqrt((px - x) ^ 2 + (pz - z) ^ 2)
				end
			end
			Cut.split(boot, spot(X, -0.24, 0.17), c.accent)
			Cut.split(boot, spot(X, -0.24, 0.085), hide)
			Cut.split(boot, function(_, y, z)
				return if y > 0.04 then -0.4 else 0.02 - math.abs(z - 0.06)
			end, w.ink)
			-- The gap before the heel, from the side.
			Cut.split(boot, function(x, y, z)
				return if math.abs(x - X) < 0.18 then -1 else 0.05 - y - 2 * math.abs(z - 0.06)
			end, w.ink)
		end
		local folds = Cut.strokes({
			{ { V(X - 0.2, 0.33, 0), V(X, 0.385, 0), V(X + 0.2, 0.33, 0) }, { 0.004, 0.02, 0.004 } },
			{ { V(X - 0.28, 0.6, 0), V(X - 0.1, 0.575, 0), V(X + 0.1, 0.61, 0) }, { 0.024, 0.014, 0.004 } },
		})
		w:Put(boot, {
			name = "boot",
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					if y < 0.05 then
						return -1
					end
					-- The creases of the slump; the side away from the light; under the coat.
					local crease = math.max(
						0.03 - math.abs(y - 0.43 - 0.1 * (x - X)),
						0.02 - math.abs(y - 0.605 + 0.12 * (x - X)) - 0.1 * (x - X)
					)
					local fold = if w.far or z > 0 then -1 else folds(x, y, 0)
					return math.max(crease, fold, X - 0.2 - x - 0.2 * math.max(0, -z - 0.25), y - 0.7)
				end,
			},
		})
		w:Cover(Field.pair(Field.grow(Field.column(ROWS, 0.05), 0.02)))
	end,
}
