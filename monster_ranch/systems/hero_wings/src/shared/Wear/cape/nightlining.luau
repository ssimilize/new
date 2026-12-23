--!native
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
		-- The stars: always at the same places, large ones between small ones.
		local stars = {}
		for n = 0, 25 do
			local a, b = (n * 0.618034) % 1, (n * 0.381966 + 0.07 * (n % 3)) % 1
			stars[n + 1] = {
				(a * 2 - 1) * (0.42 + 0.85 * b),
				0.3 + b * 2.05,
				if n % 4 == 0 then 0.17 elseif n % 2 == 0 then 0.095 else 0.05,
				n * 0.7,
			}
		end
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
				},
				{
					function(_, _, across, down)
						local best = -1
						for _, s in stars do
							local x, y = across - s[1], down - s[2]
							local d = math.sqrt(x * x + y * y)
							if d < s[3] * 1.05 then
								-- Four points, drawn in to the middle.
								local a = math.atan2(y, x) + s[4]
								local r = s[3] * (0.36 + 0.64 * math.abs(math.cos(2 * a)) ^ 5)
								best = math.max(best, r - d)
							end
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
