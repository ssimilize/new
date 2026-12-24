--!native
-- Cloud Bloomers: white and puffy, gathered above the knee by a golden band. What one sees under a short robe in the sky.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.034

return {
	id = "cloudbloomers",
	slot = "bottom",
	name = "Cloud Bloomers",
	set = "sixwings",
	tier = 1,
	channels = { "main", "metal", "glow" },
	seat = "own", -- pockets of its own: pale cloth must not look like skin, whatever colours one picks
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c = w.colours
		local cloth, done = Lay.night(w, c.main)
		local gold = c.metal
		local bright = w.Colour.mix(gold, c.glow, 0.4)
		local X = 0.305
		local hips = Field.column({
			{ 1.36, 0.2, 0.2, 0.2 },
			{ 1.5, 0.43, 0.36, 0.38 },
			{ 1.66, 0.49, 0.4, 0.42 },
			{ 1.85, 0.475, 0.39, 0.41 },
			{ 2.0, 0.44, 0.355, 0.375 },
			{ 2.1, 0.41, 0.33, 0.345 },
		}, 0.1)
		local leg = Field.column({
			{ 1.03, 0.283, 0.3, 0.3, X },
			{ 1.085, 0.287, 0.302, 0.302, X },
			{ 1.13, 0.28, 0.295, 0.295, X },
			{ 1.22, 0.318, 0.36, 0.36, X },
			{ 1.34, 0.322, 0.385, 0.385, X },
			{ 1.5, 0.295, 0.375, 0.38, X },
			{ 1.7, 0.25, 0.345, 0.35, X - 0.02 },
		}, 0.03)
		local half = Field.both(
			0.03,
			Field.both(0.012, Field.join(0.05, hips, leg), Field.plane(0, -1, 0, -1.05)),
			Field.plane(-1, 0, 0, -0.013)
		)
		local shape = w.Skin.over(half, { -0.06, 0.98, -0.6, 0.85, 2.22, 0.6 }, 0.135, { colour = cloth })
		Lay.on(w, shape, function(_, y)
			return 1.135 - y
		end, bright, INK * 0.8)
		-- Two small pockets behind, as on all trousers of the game.
		local function pocket(x: number, y: number, z: number): number
			if z < 0.1 then
				return -1
			end
			local off = math.abs(x - 0.23)
			return math.min(0.125 - off, 1.76 - y, y - 1.5 - 0.3 * off)
		end
		Cut.split(shape, pocket, Lay.tone(cloth))
		Cut.line(shape, pocket, if w.far then 0.04 else 0.026, w.ink)
		w:Put(shape, {
			name = "trousers",
			far = false, -- (without its line: from there it would show through the robe)
			pair = true,
			bind = "half",
			line = INK,
			tones = {
				tint = function(colour)
					return if colour == bright then gold else Lay.tone(colour)
				end,
				drawn = function(x: number, y: number, z: number): number
					-- Folds over the gather, all around each leg, and the inside.
					local a = math.atan2(x - X, -z)
					local fold = 0.05 * math.clamp((1.33 - y) / 0.2, 0, 1)
						- 0.3 * math.abs((a * 7 / 6.2832) % 1 - 0.5) * 0.9
					return math.max(if y > 1.135 then fold else 1.075 - y, 0.09 - x, y - 1.9)
				end,
			},
		})
		w:Cover(
			Field.both(
				0,
				Field.grow(Field.join(0.1, hips, Field.pair(leg)), 0.14),
				Field.plane(0, -1, 0, -1.1)
			)
		)
		w:Cover(Field.both(0, Field.grow(hips, 0.13), Field.plane(0, 1, 0, 2.03)))
		done()
	end,
}
