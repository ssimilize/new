--!native
-- Rampage Fleece: the upper half of a monster onesie: fluffy mint, wide soft sleeves, a cream belly with two folds.
-- All places are read off the sheet (tools/cells.py tinyterror grid).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)

local INK = 0.036

return {
	id = "rampagefleece",
	slot = "top",
	name = "Rampage Fleece",
	set = "tinyterror",
	tier = 3,
	channels = { "main", "second" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local fleece, cream = c.main, c.second

		-- ── The body: a pear of plush; its lower end is tucked under the belt of the trousers ──
		local rows = {
			{ 1.48, 0.6, 0.56, 0.54 },
			{ 1.52, 0.7, 0.62, 0.6 },
			{ 1.8, 0.735, 0.655, 0.625 },
			{ 2.0, 0.735, 0.665, 0.62 },
			{ 2.12, 0.715, 0.65, 0.605 },
			{ 2.3, 0.695, 0.645, 0.58 },
			{ 2.48, 0.645, 0.6, 0.54 },
			{ 2.66, 0.595, 0.565, 0.5 },
			{ 2.82, 0.52, 0.49, 0.455 },
			{ 2.94, 0.41, 0.39, 0.39 },
			{ 3.02, 0.29, 0.29, 0.31 },
		}
		local body = Loft.make(rows, {
			sides = if w.far then 16 else 32,
			bottom = false,
			top = false,
			crisp = 80,
			colour = fleece,
		})
		-- The belly: three cushions one above the other.
		local HALF = {
			{ 1.4, 0.6 },
			{ 1.8, 0.625 },
			{ 1.96, 0.635 },
			{ 2.06, 0.62 },
			{ 2.125, 0.585 },
			{ 2.2, 0.605 },
			{ 2.32, 0.6 },
			{ 2.44, 0.555 },
			{ 2.5, 0.505 },
			{ 2.57, 0.515 },
			{ 2.68, 0.49 },
			{ 2.8, 0.43 },
			{ 2.92, 0.33 },
			{ 3.1, 0.2 },
		}
		local function half(y: number): number
			local i = 2
			while i < #HALF and HALF[i][1] < y do
				i += 1
			end
			local p, q = HALF[i - 1], HALF[i]
			return p[2] + (q[2] - p[2]) * math.clamp((y - p[1]) / (q[1] - p[1]), 0, 1)
		end
		local function belly(x: number, y: number, z: number): number
			return if z < 0.1 then half(y) - math.abs(x) else -1
		end
		Lay.on(w, body, belly, cream, INK)
		local crease = Lay.tone(Lay.tone(cream))
		if not w.far then
			Cut.split(
				body,
				(function()
					local folds = Cut.strokes({
						Lay.arc(0, 2.5, 0.8, 0.045, 0.02, 0.006),
						Lay.arc(0, 2.13, 0.94, 0.045, 0.022, 0.006),
					})
					return function(x, y, z)
						return if z < 0 then folds(x, y, 0) else -1
					end
				end)(),
				crease
			)
		end
		-- Where her arms hang down lies a line, as around an armhole.
		local function side(x: number, y: number, z: number): number
			local down = math.max(2.85 - y, -0.2)
			return math.abs(x) - 0.56 - (if z < 0 then 0.13 else 0.17) * down
		end
		if not w.far then
			Cut.line(body, function(x, y, z)
				return if y > 1.75 and y < 2.84 then side(x, y, z) else 0.4
			end, INK, w.Colour.mix(Lay.tone(Lay.tone(fleece)), w.ink, 0.35))
		end
		w:Put(body, {
			name = "fleece",
			bind = Skirt.close(w, 0.36),
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					-- Under the hood, above the belt, along the arms; under each cushion of the belly a thin bow.
					local hood = y - 2.76 - 0.04 * math.cos(x * 5)
					if belly(x, y, z) > 0 then
						local one = 0.035 - math.abs(y - 2.475 - 0.12 * x * x)
						local two = 0.035 - math.abs(y - 2.1 - 0.1 * x * x)
						return math.max(
							hood,
							math.min(math.max(one, two), 0.3 - math.abs(x)),
							math.abs(x) - half(y) + 0.045
						)
					end
					local low = 1.86 + 0.03 * math.sin(x * 9) - y
					local pit = side(x, y, z) + 0.05
					return math.max(hood, low, pit)
				end,
			},
		})
		local under = {}
		for n = 2, #rows do
			under[n - 1] = rows[n]
		end
		w:Cover(Field.grow(Field.column(under, 0.02), 0.06))

		-- ── The sleeves: wide below, soft bumps of fleece along them, the hem turns in to the paw ──
		local wrist = -w.M.upper - w.M.fore
		local sleeve = Loft.make({
			{ wrist + 0.06, 0.2, 0.24, 0.24 },
			{ wrist + 0.035, 0.29, 0.36, 0.36 },
			{ wrist + 0.07, 0.345, 0.45, 0.45 },
			{ wrist + 0.17, 0.375, 0.49, 0.49 },
			{ wrist + 0.32, 0.365, 0.475, 0.47 },
			{ wrist + 0.44, 0.335, 0.44, 0.43 },
			{ wrist + 0.56, 0.335, 0.425, 0.415 },
			{ wrist + 0.7, 0.3, 0.385, 0.375 },
			{ wrist + 0.84, 0.29, 0.36, 0.35 },
			{ -0.18, 0.255, 0.31, 0.3 },
			{ 0, 0.225, 0.265, 0.26 },
			{ 0.1, 0.175, 0.21, 0.205 },
			{ 0.18, 0.08, 0.1, 0.1 },
		}, {
			sides = if w.far then 11 else 20,
			bottom = false,
			crisp = 80,
			colour = fleece,
		})
		w:Put(sleeve, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y, z)
					local low = wrist + 0.15 + 0.03 * math.sin(z * 11) - y
					return math.max(low, -x - 0.2 + 0.1 * (y - wrist))
				end),
			},
		})
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, 0.02, 0 }, { 0, wrist, 0 }, 0.31, 0.26),
					w.Figure.bind("rightshoulder")
				)
			)
		)
	end,
}
