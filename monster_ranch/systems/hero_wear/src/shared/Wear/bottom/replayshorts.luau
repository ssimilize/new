--!native
-- Replay Shorts: short, dark and comfortable, for one round more.
-- All places are read off the sheet (tools/cells.py streamcat grid 3.4 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.034

return {
	id = "replayshorts",
	slot = "bottom",
	name = "Replay Shorts",
	set = "streamcat",
	tier = 1,
	channels = { "metal", "main" },
	make = function(w)
		local Field = w.Field
		local c = w.colours
		local cloth, done = Lay.night(w, w.Colour.mix(c.metal, c.main, 0.2))
		local X = 0.305
		local hips = Field.column({
			{ 1.36, 0.2, 0.2, 0.2 },
			{ 1.5, 0.46, 0.36, 0.38 },
			{ 1.66, 0.53, 0.4, 0.43 },
			{ 1.85, 0.52, 0.39, 0.42 },
			{ 2.0, 0.47, 0.36, 0.385 },
			{ 2.1, 0.44, 0.34, 0.36 },
		}, 0.1)
		local leg = Field.column({
			{ 1.0, 0.3, 0.355, 0.345, X },
			{ 1.2, 0.3, 0.36, 0.35, X },
			{ 1.45, 0.285, 0.365, 0.355, X - 0.005 },
			{ 1.7, 0.24, 0.34, 0.34, X - 0.02 },
		}, 0.03)
		local half = Field.both(
			0.03,
			Field.both(0.012, Field.join(0.05, hips, leg), Field.plane(0, -1, 0, -1.135)),
			Field.plane(-1, 0, 0, 0.002)
		)
		local shape = w.Skin.over(half, { -0.06, 1.0, -0.6, 0.85, 2.22, 0.6 }, 0.12, { colour = cloth })
		w:Put(shape, {
			name = "trousers",
			pair = true,
			bind = "half",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return math.max(y - 1.33, 0.07 - x)
				end,
			},
		})
		-- (Only down to the hem: below it one sees her legs.)
		w:Cover(
			Field.both(
				0,
				Field.grow(Field.join(0.1, hips, Field.pair(leg)), 0.14),
				Field.plane(0, -1, 0, -1.17)
			)
		)
		w:Cover(Field.both(0, Field.grow(hips, 0.13), Field.plane(0, 1, 0, 2.03)))
		done()
	end,
}
