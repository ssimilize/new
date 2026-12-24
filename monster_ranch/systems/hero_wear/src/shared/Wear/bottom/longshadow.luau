--!native
-- Long Shadows: straight dark trousers, a little wider below, with a belt. Nothing else: the coat is what one looks at.
-- All places are read off the sheet (tools/cells.py shadowking grid 3.4 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.034

return {
	id = "longshadow",
	slot = "bottom",
	name = "Long Shadows",
	set = "shadowking",
	tier = 2,
	channels = { "main", "second", "metal" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local cloth, done = Lay.night(w, c.main)
		local X = 0.3
		local hips = Field.column({
			{ 1.36, 0.2, 0.2, 0.2 },
			{ 1.5, 0.44, 0.33, 0.35 },
			{ 1.66, 0.49, 0.365, 0.4 },
			{ 1.85, 0.485, 0.365, 0.4 },
			{ 2.0, 0.455, 0.35, 0.375 },
			{ 2.1, 0.43, 0.335, 0.35 },
		}, 0.1)
		-- Loose enough that a boot goes under it; in front it breaks over the foot.
		local leg = Field.column({
			{ 0.25, 0.3, 0.335, 0.345, X + 0.015 },
			{ 0.42, 0.29, 0.325, 0.33, X + 0.01 },
			{ 0.62, 0.28, 0.3, 0.32, X },
			{ 0.95, 0.275, 0.295, 0.31, X },
			{ 1.35, 0.265, 0.31, 0.31, X - 0.005 },
			{ 1.6, 0.25, 0.33, 0.33, X - 0.02 },
			{ 1.8, 0.2, 0.3, 0.3, X - 0.03 },
		}, 0.05)
		local half = Field.both(0.03, Field.join(0.06, hips, leg), Field.plane(-1, 0, 0, 0.002))
		local shape = w.Skin.over(half, { -0.06, 0.2, -0.55, 0.85, 2.22, 0.6 }, 0.125, { colour = cloth })
		-- The fly, and the pockets.
		Cut.line(shape, function(x, y, z)
			return if z < 0 and y > 1.75 then x else 1
		end, 0.02, w.ink)
		Cut.line(shape, function(x, y, z)
			return if z < 0 and x > 0.2 and y > 1.6 then (y - 1.86) * 0.85 + (x - 0.33) * 0.75 else 1
		end, 0.022, w.ink)
		w:Put(shape, {
			name = "trousers",
			pair = true,
			bind = "half",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					-- What the coat throws, the inner side of each leg, two soft folds over the boot.
					local fold = if y < 0.62
						then 0.028 - math.abs(y - 0.46 - 0.12 * (x - X) - 0.05 * z) - 0.12 * x
						else -1
					return math.max(y - 1.42, 0.075 - x + 0.02 * math.sin(y * 5), if w.far then -1 else fold)
				end,
			},
		})
		-- (The shorts under them are wider than such slim legs.)
		w:Cover(Field.grow(Field.join(0.1, hips, Field.pair(leg)), 0.14))
		-- A shirt is tucked in.
		w:Cover(Field.both(0, Field.grow(hips, 0.13), Field.plane(0, 1, 0, 2.03)))
		local belt = Loft.ring(
			{ y = 2.085, wide = 0.435, front = 0.34, back = 0.355, high = 0.1, thick = 0.03 },
			{ sides = 26, colour = w.Colour.mix(c.second, 0x9A90C8, 0.4), bottom = false, top = false }
		)
		w:Put(belt, { name = "belt", bind = "root", line = 0.026, far = false, tones = { tint = Lay.tone } })
		done()
	end,
}
