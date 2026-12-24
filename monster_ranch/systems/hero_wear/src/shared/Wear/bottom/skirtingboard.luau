--!native
-- Skirting Board: the lower part of the wallpaper coat, short and stiff like a bell, buttoned to the hem, a flower on her left
-- in front and two behind. Below it dark short trousers that end in her boots. The swim ring (neck/duckonduty) hides where it is
-- joined to top/wallflower. All places are read off the sheet (tools/cells.py yellowrooms grid 3.4 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local Wallpaper = require(script.Parent.Parent.Parent.Build.Wallpaper)
local V = Vector3.new

local INK = 0.034

return {
	id = "skirtingboard",
	slot = "bottom",
	name = "Skirting Board",
	set = "yellowrooms",
	tier = 2,
	channels = { "main", "metal", "accent", "glow" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local abs, max = math.abs, math.max
		local t = Wallpaper.tints(w)
		local cloth = t.cloth
		local ROWS = {
			{ 1.76, 0.49, 0.46, 0.43 },
			{ 1.58, 0.545, 0.505, 0.475 },
			{ 1.45, 0.625, 0.6, 0.57 },
			{ 1.33, 0.69, 0.675, 0.64 },
			{ 1.1, 0.745, 0.73, 0.695 },
			{ 0.88, 0.795, 0.775, 0.745 },
		}
		local coat, form = Skirt.make(w, {
			-- (From far away it is built with few rows instead of thinned out: thinned, its line came through the hem.)
			rows = if w.far then { ROWS[1], ROWS[3], ROWS[4], ROWS[6] } else ROWS,
			inner = if w.far then { 1, 2, 4 } else { 1, 3, 5, 6 },
			sides = if w.far then 14 else 30,
			colour = cloth,
			inside = Lay.tone(Lay.tone(cloth)),
			thick = 0.03,
		})
		local inside = Skirt.inside
		local function outer(rule: any): any
			return function(x, y, z, a, _, k)
				return if inside(x, z, a, k) then -0.4 else rule(x, y, z)
			end
		end
		local function skin(x: number, y: number, z: number): number
			return form(x, y, z) + 0.02
		end
		Wallpaper.stripes(w, coat, 28, 0.028, 0, 0, skin)
		local PRINTS = { { -0.475, 1.165, -1 }, { 0.475, 1.165, 1 }, { -0.475, 1.165, 1 } }
		for _, o in PRINTS do
			Wallpaper.flower(w, coat, function(x, y, z)
				if z * o[3] < 0.1 or skin(x, y, z) < 0 then
					return nil, nil
				end
				return (math.atan2(x, abs(z)) - math.atan2(o[1], 0.56)) * 0.74, y - o[2]
			end, 1.02)
		end
		if not w.far then
			Cut.split(
				coat,
				outer(function(x, _, z)
					return if z > 0 then -0.3 else 0.015 - abs(x)
				end),
				w.ink
			)
			-- The ring rests on it: its line lies on the cloth, a little broader, for when it bobs.
			Cut.split(
				coat,
				outer(function(_, y)
					return y - 1.34
				end),
				w.ink
			)
		end
		-- In front it lies on top of a lifted thigh. The ring takes the same bind, or the cloth comes through it.
		local hang = Skirt.hang(w)
		w:Put(coat, {
			name = "skirt",
			bind = hang,
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					if inside(x, z, a, k) then
						return -0.1
					end
					-- What the ring throws, and her left side.
					return max(y - 1.27, -x - 0.6 + 0.12 * (y - 1))
				end,
			},
		})
		local at = V(0, 1.095, -0.728)
		Wallpaper.stud(
			w,
			{ { at = at, out = V(0, 0.12, -1), r = 0.095, high = 0.09 } },
			{ bind = hang, disc = 0.026 }
		)

		-- ── The trousers ──
		local X = 0.31
		local hips = Field.column({
			{ 1.36, 0.2, 0.2, 0.2 },
			{ 1.5, 0.38, 0.3, 0.31 },
			{ 1.66, 0.42, 0.335, 0.345 },
			{ 1.85, 0.44, 0.345, 0.355 },
			{ 1.98, 0.42, 0.33, 0.34 },
		}, 0.1)
		local leg = Field.column({
			{ 0.8, 0.262, 0.3, 0.31, X },
			{ 0.95, 0.29, 0.325, 0.335, X },
			{ 1.1, 0.268, 0.31, 0.325, 0.3 },
			{ 1.36, 0.218, 0.28, 0.3, 0.262 },
			{ 1.5, 0.195, 0.27, 0.29, 0.235 },
			{ 1.7, 0.215, 0.32, 0.325, 0.226 },
		}, 0.03)
		local half = Field.both(0.03, Field.join(0.05, hips, leg), Field.plane(-1, 0, 0, -0.013))
		local dark = t.strap
		local shape = w.Skin.over(half, { -0.02, 0.76, -0.5, 0.85, 2.1, 0.55 }, 0.17, { colour = dark })
		w:Put(shape, {
			name = "trousers",
			pair = true,
			bind = "half",
			line = 0.03,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return max(y - 1.5, 0.1 - x, 0.98 - y)
				end,
			},
		})
		w:Cover(Field.grow(Field.join(0.1, hips, Field.pair(leg)), 0.2))
		w:Cover(
			Field.pair(Field.column({ { 0.5, 0.36, 0.42, 0.42, 0.3 }, { 1.7, 0.36, 0.42, 0.42, 0.3 } }, 0.02))
		)
		w:Cover(Field.both(0, Field.grow(hips, 0.17), Field.plane(0, 1, 0, 2.03)))
	end,
}
