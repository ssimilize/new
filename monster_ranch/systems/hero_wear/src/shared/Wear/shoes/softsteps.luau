--!native
-- Soft Steps: quiet round shoes on a mint sole; a pinwheel turns under each of them.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.034

return {
	id = "softsteps",
	slot = "shoes",
	name = "Soft Steps",
	set = "paperwind",
	tier = 2,
	channels = { "second", "tip", "main", "accent" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c = w.colours
		local X = 0.312
		local shoe = Field.column({
			{ 0.02, 0.235, 0.46, 0.35, X, 0, 2.3 },
			{ 0.1, 0.28, 0.53, 0.42, X, 0, 2.35 },
			{ 0.21, 0.296, 0.56, 0.45, X, 0, 2.35 },
			{ 0.31, 0.286, 0.54, 0.435, X, 0, 2.3 },
			{ 0.38, 0.268, 0.49, 0.415, X, 0, 2.2 },
			{ 0.44, 0.258, 0.41, 0.38, X, 0, 2.1 },
			{ 0.49, 0.25, 0.3, 0.33, X, 0, 2.05 },
			{ 0.53, 0.24, 0.265, 0.285, X },
		}, 0.075)
		local upper = w.Skin.over(
			shoe,
			{ X - 0.42, -0.02, -0.72, X + 0.42, 0.7, 0.6 },
			0.1,
			{ colour = c.second, net = if w.far then nil else 1 }
		)
		Cut.split(upper, function(_, y, z)
			return 0.215 + 0.045 * math.min(1, math.abs(z + 0.02) / 0.5) ^ 2 - y
		end, c.tip)
		-- The bands of the trousers come out of it: its line, all around.
		Cut.split(upper, function(_, y, z)
			return y - 0.488 + 0.02 * z
		end, w.ink)
		-- The pinwheel: four blades, each a half drop that leans the same way.
		local R = 0.21
		for i = 0, 3 do
			local a = math.rad(i * 90 + 20)
			local s, k = math.sin(a), math.cos(a)
			Cut.split(upper, function(x: number, y: number, z: number): number
				if y > 0.045 then
					return -1
				end
				x, z = x - X, z + 0.06
				local u, v = x * k + z * s, -x * s + z * k -- along the blade, beside it
				return math.min(
					v,
					R * 0.62 * math.sqrt(math.max(0, 1 - (u / R - 0.02) ^ 2)) * math.max(u / R, 0) ^ 0.6 - v,
					u
				)
			end, if i % 2 == 0 then c.accent else c.main)
		end
		w:Put(upper, {
			name = "shoe",
			-- Made where it is worn, tied to her leg.
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return if y < 0.05
						then -1
						else math.max(0.085 - y, 0.09 - x - 0.25 * math.max(0, -z - 0.2))
				end,
			},
		})
		w:Cover(Field.pair(Field.grow(shoe, 0.03)))
	end,
}
