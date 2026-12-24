--!native
-- Crumb Tray: the dark foot of the toaster, round as a bowl, with a small drawer behind for the crumbs. Two short legs look out.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)

local INK = 0.036

return {
	id = "crumbtray",
	slot = "bottom",
	name = "Crumb Tray",
	set = "toasted",
	tier = 2,
	channels = { "metal", "main" },
	make = function(w)
		local Field, Loft = w.Field, w.Loft
		local cloth, done = Lay.night(w, w.colours.metal)
		local light = w.colours.main
		local rows = {
			{ 0.93, 0.44, 0.46, 0.44 },
			{ 0.815, 0.46, 0.5, 0.48 },
			{ 0.825, 0.54, 0.58, 0.55 },
			{ 0.88, 0.655, 0.71, 0.66 },
			{ 0.98, 0.755, 0.83, 0.78 },
			{ 1.12, 0.815, 0.915, 0.865 },
			{ 1.3, 0.835, 0.955, 0.9 },
			{ 1.46, 0.81, 0.935, 0.875 },
			{ 1.6, 0.72, 0.82, 0.77 },
			{ 1.85, 0.6, 0.58, 0.56 },
		}
		local bowl = Loft.make(rows, {
			sides = if w.far then 14 else 28,
			bottom = false,
			top = false,
			crisp = 70,
			colour = function(row: number): number
				return if row <= 2 then w.ink else cloth
			end,
		})
		-- The drawer: its line stays from far away, it says that this is no skin.
		local edge = if w.far then 0.026 else 0.016
		local function drawer(x: number, y: number, z: number): number
			return if z < 0 then -0.3 else math.min(0.4 - math.abs(x), 0.12 - math.abs(y - 1.19))
		end
		w.Cut.split(bowl, function(x, y, z)
			return drawer(x, y, z) + edge
		end, w.ink)
		w.Cut.split(bowl, function(x, y, z)
			return drawer(x, y, z) - edge
		end, w.Colour.mix(cloth, light, 0.14))
		w.Cut.split(bowl, function(x, y, z)
			return if z < 0 then -0.3 else math.min(0.13 - math.abs(x), 0.026 - math.abs(y - 1.2))
		end, light)
		-- The line under the tin, which stands out a little.
		w.Cut.split(bowl, function(_, y)
			return 0.022 - math.abs(y - 1.41)
		end, w.ink)
		w:Put(bowl, {
			name = "trousers",
			bind = Skirt.hang(w, 1.95, 0.34),
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return math.max(1.0 + 0.03 * math.cos(math.atan2(x, -z) * 2) - y, -x - 0.66)
				end,
			},
		})
		w:Cover(Field.grow(Field.column({ rows[5], rows[7], rows[9], rows[10] }, 0.02), 0.06))
		-- ── The legs ──
		local leg = w.Figure.bind("righthip"):Inverse()
		local LEG = {
			{ 0.5, 0.27, 0.3, 0.31, 0.385 },
			{ 0.7, 0.315, 0.35, 0.36, 0.385 },
			{ 0.9, 0.31, 0.36, 0.36, 0.375 },
			{ 1.2, 0.27, 0.34, 0.34, 0.345 },
		}
		w:Put(
			Loft.make(
				LEG,
				{ sides = if w.far then 8 else 14, bottom = false, top = false, crisp = 80, colour = cloth }
			),
			{
				name = "leg",
				on = "leg",
				at = leg,
				bind = "limb",
				line = INK,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number): number
						return math.max(y - 0.78, 0.17 - math.abs(x))
					end,
				},
			}
		)
		w:Cover(
			Field.pair(
				Field.grow(
					Field.column({ { 0.55, 0.28, 0.32, 0.32, 0.385 }, LEG[2], LEG[3], LEG[4] }, 0.02),
					0.05
				)
			)
		)
		done()
	end,
}
