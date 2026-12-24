--!native
--# selene: allow(mixed_table)
--[[
	Night Lining: a long plain cape, and nobody knows what is inside until she flies: a whole night sky, sewn in with golden
	stars. It hangs in deep folds, blows back when she runs and lies along her in the flight, its hem curled up.
]]
local Cape = require(script.Parent.Parent.Parent.Build.Cape)

return {
	id = "nightlining",
	slot = "cape",
	name = "Night Lining",
	tier = 4,
	channels = { "main", "accent", "metal" },
	make = function(w)
		local c, mix = w.colours, w.Shape.Colour.mix
		local night, dawn = 0x1C1A4E, 0x6A48B8
		local sizes = {}
		for n = 1, 30 do
			sizes[n] = if n < 6 then 0.19 elseif n < 14 then 0.12 else 0.065
		end
		local stars = Cape.sky(sizes, 0.7, 2.3, 0.55, 1.2)
		Cape.put(w, {
			long = 2.55,
			wide = 1.25,
			deep = 1,
			folds = 5,
			outer = function(_, v)
				return mix(c.main, w.Cut.shade(c.main, 0.8), 0.55 * v)
			end,
			inner = function(_, v)
				return mix(night, dawn, v * v)
			end,
			paint = {
				-- A golden hem on both sides.
				{
					function(_, v)
						return v * 2.55 - 2.42
					end,
					c.metal,
					far = true,
				},
				{
					function(_, _, across, down)
						-- Drawn longer than wide: in the flight one looks at them aslant.
						local best = -1
						for _, s in stars do
							best = math.max(best, Cape.star(across - s[1], (down - s[2]) / 1.5, s[3], s[4]))
						end
						return best
					end,
					0xFFE68A,
					"inner",
				},
			},
			fly = { lift = 17, curl = 14, spread = 20, ripple = 27 },
			collar = { colour = c.accent, clasp = c.metal },
		})
	end,
}
