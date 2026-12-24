--!native
-- Bounce Pants: white legs as soft as pillows, an orange ring around each knee. Made for a place where one weighs a sixth.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)

local INK = 0.036
-- The seat of the suit: a thin seam, lower in the middle, as on the sheet.
local function seam(x: number, y: number, z: number): number
	return if z < 0 then y - 1.5 - 1.05 * x * x else y - 1.47 - 0.8 * x * x
end
local LEG = {
	{ 0.5, 0.25, 0.29, 0.33, 0.36 },
	{ 0.62, 0.285, 0.34, 0.37, 0.36 },
	{ 0.71, 0.275, 0.325, 0.36, 0.36 },
	{ 0.8, 0.285, 0.34, 0.37, 0.36 },
	{ 0.915, 0.28, 0.335, 0.36, 0.36 },
	{ 0.93, 0.305, 0.37, 0.385, 0.365 },
	{ 0.98, 0.33, 0.415, 0.415, 0.375 },
	{ 1.18, 0.33, 0.42, 0.415, 0.375 },
	{ 1.24, 0.305, 0.38, 0.385, 0.365 },
	{ 1.255, 0.285, 0.36, 0.36, 0.355 },
	{ 1.45, 0.3, 0.41, 0.4, 0.34 },
	{ 1.65, 0.28, 0.4, 0.39, 0.31 },
	{ 1.8, 0.22, 0.32, 0.32, 0.28 },
}

return {
	id = "bouncepants",
	slot = "bottom",
	name = "Bounce Pants",
	set = "firstcheese",
	tier = 2,
	channels = { "main", "accent" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local white, orange = w.colours.main, w.colours.accent
		local crease = w.Colour.mix(Lay.tone(white), w.ink, 0.75)
		local function sew(shape: any)
			local wide = if w.far then 0.026 else 0.016
			Cut.split(shape, function(x, y, z)
				return wide - math.abs(seam(x, y, z)) * 0.8
			end, crease)
		end
		local function dusk(x: number, y: number, z: number): number
			-- The belly throws a soft shade on the legs.
			return math.max(
				math.min(0.09 + seam(x, y, z) * 0.9, -seam(x, y, z)) * 1,
				0.05 - math.abs(seam(x, y, z) - 0.07)
			)
		end
		local hips = Loft.make({
			{ 1.24, 0.3, 0.3, 0.3 },
			{ 1.3, 0.54, 0.37, 0.38 },
			{ 1.45, 0.61, 0.43, 0.45 },
			{ 1.6, 0.615, 0.5, 0.49 },
			{ 1.78, 0.61, 0.56, 0.53 },
			{ 1.9, 0.59, 0.55, 0.52 },
			{ 1.96, 0.52, 0.48, 0.46 },
		}, { sides = if w.far then 10 else 20, top = false, crisp = 100, colour = white })
		sew(hips)
		Cut.split(hips, function(x, y)
			return if y > 1.5 then -0.1 else (if w.far then 0.018 else 0.013) - math.abs(x)
		end, crease)
		w:Put(hips, {
			name = "trousers",
			bind = Torso.bind(w),
			line = INK,
			tones = { tint = Lay.tone, drawn = dusk },
		})
		w:Cover(
			Field.grow(
				Field.column(
					{ { 1.25, 0.6, 0.42, 0.42 }, { 1.6, 0.61, 0.5, 0.49 }, { 2.0, 0.55, 0.5, 0.48 } },
					0.02
				),
				0.07
			)
		)
		local tube = Loft.make(LEG, {
			sides = if w.far then 9 else 18,
			bottom = false,
			top = false,
			crisp = 100,
			colour = white,
		})
		sew(tube)
		Lay.on(w, tube, function(_, y)
			return 0.158 - math.abs(y - 1.085)
		end, orange, 0.03)
		-- (This line says that the seat is no skin, whatever colour is chosen.)
		Cut.split(tube, function(_, y, z)
			return if z < -0.05 then -0.1 else (if w.far then 0.03 else 0.02) - math.abs(y - 1.265)
		end, w.ink)
		w:Put(tube, {
			name = "leg",
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local a = math.abs(x)
					local bow = 0.02 * math.cos(math.atan2(a - 0.36, -z) * 3)
					local ring = if y > 0.92 and y < 1.25 then 1.0 + bow - y else -0.1
					return math.max(ring, 0.045 - math.abs(y - 0.89), 0.1 - a, dusk(x, y, z))
				end,
			},
		})
		w:Cover(
			Field.pair(
				Field.grow(
					Field.column({ { 0.56, 0.27, 0.32, 0.34, 0.36 }, LEG[4], LEG[7], LEG[11], LEG[13] }, 0.02),
					0.06
				)
			)
		)
	end,
}
