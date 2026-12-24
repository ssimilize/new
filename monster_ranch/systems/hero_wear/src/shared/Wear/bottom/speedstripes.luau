--!native
-- Speed Stripes: blue trousers with an orange stripe down each side, and a broad belt whose buckle holds nothing at all.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)

local INK = 0.036
local LEG = {
	{ 0.6, 0.185, 0.24, 0.24, 0.335 },
	{ 0.78, 0.225, 0.29, 0.29, 0.33 },
	{ 1.0, 0.258, 0.34, 0.335, 0.32 },
	{ 1.25, 0.265, 0.37, 0.36, 0.32 },
	{ 1.42, 0.24, 0.34, 0.34, 0.31 },
	{ 1.62, 0.18, 0.28, 0.28, 0.28 },
}

return {
	id = "speedstripes",
	slot = "bottom",
	name = "Speed Stripes",
	set = "comet",
	tier = 2,
	channels = { "main", "second", "metal" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local blue, orange, cream = c.main, c.second, c.metal
		-- Dark cloth keeps its colour in the shade, as on the sheet.
		local function dim(colour: number): number
			return w.Colour.mix(colour, w.Cut.shade(colour, 1), 0.5)
		end
		local function stripe(shape: any)
			Cut.split(shape, function(x, _, z)
				return if math.abs(x) < 0.3 then -0.2 else 0.23 - math.abs(z + 0.05)
			end, orange)
		end
		local hips = Loft.make({
			{ 1.22, 0.36, 0.3, 0.3 },
			{ 1.28, 0.575, 0.385, 0.375 },
			{ 1.45, 0.58, 0.42, 0.425 },
			{ 1.7, 0.55, 0.44, 0.435 },
			{ 1.95, 0.5, 0.42, 0.41 },
		}, { sides = if w.far then 10 else 20, top = false, crisp = 100, colour = blue })
		stripe(hips)
		Cut.split(hips, function(x, y)
			return if y > 1.43 then -0.1 else (if w.far then 0.02 else 0.016) - math.abs(x)
		end, w.ink)
		w:Put(hips, {
			name = "trousers",
			bind = Torso.bind(w),
			line = INK,
			tones = {
				tint = dim,
				drawn = function(x: number, y: number, z: number): number
					local a = math.abs(x)
					local crease = if z < 0
						then math.min(0.03 + 0.1 * a - math.abs(y - 1.44 - 0.3 * a), 0.2 - a)
						else -0.1
					return math.max(y - 1.73, crease)
				end,
			},
		})
		w:Cover(Field.grow(
			Field.column({
				{ 1.05, 0.62, 0.42, 0.42 },
				{ 1.25, 0.62, 0.43, 0.43 },
				{ 1.6, 0.64, 0.5, 0.5 },
				{ 2.12, 0.6, 0.5, 0.5 },
			}, 0.02),
			0.07
		))
		local tube = Loft.make(LEG, {
			sides = if w.far then 8 else 16,
			bottom = false,
			top = false,
			crisp = 100,
			colour = blue,
		})
		stripe(tube)
		-- The fold under the seat: it says in every colour that this is cloth.
		Cut.split(tube, function(_, y, z)
			return if z < 0.02
				then -0.1
				else math.min((if w.far then 0.03 else 0.02) - math.abs(y - 1.235), z - 0.17)
		end, w.ink)
		w:Put(tube, {
			name = "leg",
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
			line = INK,
			tones = {
				tint = dim,
				drawn = function(x: number, y: number): number
					return math.max(0.115 - math.abs(x), 0.8 - y)
				end,
			},
		})
		w:Cover(
			Field.pair(
				Field.grow(
					Field.column({ { 0.6, 0.24, 0.28, 0.28, 0.32 }, LEG[3], LEG[4], LEG[6] }, 0.02),
					0.09
				)
			)
		)

		-- ── The belt ──
		local belt = Loft.make({
			{ 1.795, 0.48, 0.41, 0.4 },
			{ 1.8, 0.555, 0.485, 0.47 },
			{ 1.83, 0.565, 0.495, 0.48 },
			{ 2.04, 0.565, 0.495, 0.48 },
			{ 2.07, 0.555, 0.485, 0.47 },
			{ 2.075, 0.48, 0.41, 0.4 },
		}, { sides = if w.far then 12 else 24, bottom = false, top = false, crisp = 60, colour = cream })
		w:Put(belt, {
			name = "belt",
			bind = Torso.bind(w),
			line = INK,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return math.max(1.845 - y, 0.05 - math.abs(math.abs(x) - 0.26))
				end,
			},
		})
		local buckle = Loft.make({
			{ 1.735, 0.16, 0.05, 0.04, 0, -0.49, 5 },
			{ 1.75, 0.2, 0.07, 0.05, 0, -0.49, 5 },
			{ 1.8, 0.222, 0.078, 0.05, 0, -0.49, 6 },
			{ 2.05, 0.222, 0.078, 0.05, 0, -0.49, 6 },
			{ 2.1, 0.2, 0.07, 0.05, 0, -0.49, 5 },
			{ 2.115, 0.16, 0.05, 0.04, 0, -0.49, 5 },
		}, { sides = if w.far then 8 else 14, crisp = 50, colour = cream })
		w:Put(buckle, {
			name = "buckle",
			bind = Torso.bind(w),
			line = 0.034,
			thin = false,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return math.max(1.79 - y, -x - 0.18)
				end,
			},
		})
	end,
}
