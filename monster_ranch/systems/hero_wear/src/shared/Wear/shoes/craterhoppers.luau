--!native
-- Crater Hoppers: thick orange boots with a white sole. Their prints stay for a million years, so one should walk nicely.
local Foot = require(script.Parent.Parent.Parent.Build.Foot)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.036
local X = 0.41

return {
	id = "craterhoppers",
	slot = "shoes",
	name = "Crater Hoppers",
	set = "firstcheese",
	tier = 2,
	channels = { "accent", "main" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local orange, white = w.colours.accent, w.colours.main
		local shoe = Loft.make({
			{ 0.012, 0.29, 0.66, 0.4, X, 0, 2.5 },
			{ 0.045, 0.34, 0.735, 0.455, X, 0, 2.5 },
			{ 0.15, 0.357, 0.765, 0.475, X, 0, 2.5 },
			{ 0.28, 0.355, 0.76, 0.47, X, 0, 2.45 },
			{ 0.42, 0.352, 0.745, 0.46, X, 0, 2.35 },
			{ 0.52, 0.338, 0.71, 0.44, X, 0, 2.25 },
			-- from here on it runs forward into the toe
			{ 0.565, 0.327, 0.6, 0.32, X, -0.08, 2.2 },
			{ 0.61, 0.31, 0.47, 0.24, X, -0.18, 2.1 },
			{ 0.66, 0.272, 0.34, 0.26, X, -0.27, 2 },
			{ 0.705, 0.195, 0.22, 0.2, X, -0.32, 2 },
			{ 0.728, 0.1, 0.11, 0.1, X, -0.33, 2 },
		}, { sides = if w.far then 12 else 22, crisp = 100, colour = orange })
		local function sole(y: number): number
			return 0.255 - y
		end
		Lay.on(w, shoe, function(_, y)
			return sole(y)
		end, white, 0.032)
		Cut.split(shoe, function(x, y, z)
			-- A light on the toe.
			return if z > -0.3 or y < 0.4
				then -0.3
				else (1 - math.sqrt(((x - X - 0.1) / 0.075) ^ 2 + ((y - 0.6) / 0.035) ^ 2)) * 0.035
		end, w.Colour.mix(orange, 0xFFFFFF, 0.55))
		if not w.far then
			-- Profile under the sole: three bars.
			Cut.split(shoe, function(x, y, z)
				if y > 0.03 then
					return -0.1
				end
				return math.min(
					0.03 - math.abs(((z + 0.42) % 0.3) - 0.15),
					0.22 - math.abs(x - X),
					0.45 - math.abs(z + 0.12)
				)
			end, Lay.tone(white))
		end
		w:Put(shoe, {
			name = "shoe",
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = Foot.bind(w),
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local a = math.abs(x)
					if sole(y) > 0 then
						return math.max(0.075 - y, 0.13 - a)
					end
					return math.max(
						0.33 + 0.03 * math.cos((a - X) * 7) - y,
						0.13 - a,
						math.min(z + 0.02, 0.6 - y) * 0 - 0.1
					)
				end,
			},
		})
		w:Cover(Field.pair(Field.column({
			{ 0, 0.38, 0.75, 0.5, X },
			{ 0.5, 0.36, 0.72, 0.5, X },
			{ 0.68, 0.3, 0.42, 0.42, 0.37 },
		}, 0.02)))
	end,
}
