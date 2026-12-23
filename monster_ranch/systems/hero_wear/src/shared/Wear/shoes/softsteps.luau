--!native
-- Soft Steps: quiet shoes with a split toe and a mint sole; a pinwheel turns under each of them.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

return {
	id = "softsteps",
	slot = "shoes",
	name = "Soft Steps",
	set = "paperwind",
	tier = 2,
	channels = { "second", "tip", "main", "accent" },
	make = function(w)
		local Field, Loft, Cut = w.Field, w.Loft, w.Cut
		local c = w.colours
		local g = -1.8
		local shoe = Field.both(
			0.03,
			Field.join(
				0.1,
				Field.rod({ 0.01, g + 0.43, 0.03 }, { 0.01, g + 0.26, 0.05 }, 0.245, 0.255),
				Field.egg(0.01, g + 0.21, 0.07, 0.275, 0.22, 0.29),
				Field.egg(0.02, g + 0.22, -0.26, 0.305, 0.24, 0.355)
			),
			Field.plane(0, -1, 0, -(g + 0.1))
		)
		local upper = w.Skin.over(
			shoe,
			{ -0.38, g + 0.06, -0.68, 0.4, g + 0.75, 0.42 },
			0.11,
			{ colour = c.second, net = if w.far then nil else 1 }
		)
		-- The split between the big toe (inside) and the others.
		Cut.line(upper, function(x, _, z)
			return if z < -0.36
				then x + 0.075 + 0.12 * (z + 0.4)
				else math.sqrt((x + 0.07) ^ 2 + (z + 0.36) ^ 2)
		end, 0.026, w.ink)
		w:Put(upper, {
			name = "shoe",
			on = "leg",
			bind = "limb",
			tones = {
				drawn = Lay.own(w, "leg", function(x: number, y: number, z: number): number
					return math.max(-x - 0.18 - 0.25 * math.max(0, -z - 0.2), g + 0.15 - y)
				end),
			},
		})
		w:Cover(Field.pair(Field.put(shoe, w.Figure.bind("righthip"))))
		local sole = Loft.make({
			{ g, 0.26, 0.55, 0.32, 0.012, 0, 2.3 },
			{ g + 0.035, 0.3, 0.605, 0.36, 0.012, 0, 2.3 },
			{ g + 0.14, 0.315, 0.63, 0.365, 0.012, 0, 2.3 },
			{ g + 0.175, 0.29, 0.605, 0.34, 0.012, 0, 2.3 },
		}, {
			sides = 26,
			top = false,
			colour = c.tip,
			lift = function(degrees, row)
				local front = math.max(0, math.cos(math.rad(degrees)))
				return if row == 1 then 0.04 * front ^ 4 elseif row > 2 then 0.05 * front ^ 2 else 0
			end,
		})
		-- The pinwheel: four blades, each a half drop that leans the same way.
		local R = 0.2
		for i = 0, 3 do
			local a = math.rad(i * 90 + 20)
			local s, k = math.sin(a), math.cos(a)
			Cut.split(sole, function(x: number, y: number, z: number): number
				if y > g + 0.045 then
					return -1
				end
				x, z = x - 0.012, z + 0.08
				local u, v = x * k + z * s, -x * s + z * k -- along the blade, beside it
				return math.min(
					v,
					R * 0.62 * math.sqrt(math.max(0, 1 - (u / R - 0.02) ^ 2)) * (u / R) ^ 0.6 - v,
					u
				)
			end, if i % 2 == 0 then c.accent else c.main)
		end
		w:Put(sole, { name = "sole", on = "leg", bind = "limb" })
	end,
}
