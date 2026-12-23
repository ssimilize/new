--!native
--[[
	Wishes: a cape of evening light that has no hem: below it breaks up into stars, and they hang on nothing and come after
	her. It shines by itself; in a dive the stars draw a trail.
]]
local Build = script.Parent.Parent.Parent.Build
local Cape = require(Build.Cape)
local Puff = require(Build.Puff)

return {
	id = "stardust",
	slot = "cape",
	name = "Wishes",
	tier = 5,
	channels = { "main", "accent", "glow" },
	make = function(w)
		local c, mix = w.colours, w.Shape.Colour.mix
		local spots = {}
		for n = 0, 20 do
			local a, b = (n * 0.618034 + 0.13) % 1, (n * 0.754877) % 1
			spots[n + 1] = { a * 2 - 1, 0.25 + 0.7 * b, 0.045 + 0.075 * ((n * 7) % 5) / 4 }
		end
		local peaks = 6
		local _, place, bind = Cape.put(w, {
			long = 2.05,
			wide = 1.2,
			deep = 0.98,
			folds = 4,
			fold = 0.08,
			finish = "shine",
			cells = { 24, 5 },
			hem = function(u)
				-- Points like the rays of a star, long and short in turn.
				local x = (u + 1) / 2 * peaks
				local tent = 1 - 2 * math.abs(x % 1 - 0.5)
				return 0.5 * tent * (if x // 1 % 2 == 0 then 1 else 0.62) - 0.12
			end,
			outer = function(_, v)
				return if v < 0.5
					then mix(c.main, c.accent, w.Bind.soft(0.05, 0.6, v))
					else mix(
						mix(c.main, c.accent, w.Bind.soft(0.05, 0.6, v)),
						c.glow,
						w.Bind.soft(0.5, 1, v)
					)
			end,
			paint = {
				{
					function(u, v)
						local best = -1
						for _, one in spots do
							best = math.max(
								best,
								Cape.star((u - one[1]) * 1.05, (v - one[2]) * 2.05, one[3], one[3] * 90)
							)
						end
						return best
					end,
					mix(c.glow, 0xFFFFFF, 0.6),
				},
			},
			fly = { lift = 16, curl = 13, spread = 23, ripple = 15 },
			collar = { colour = c.glow, wide = 0.08, clasp = c.glow, finish = "gold" },
		})
		-- The stars below: each hangs on the bone the cloth above it hangs on.
		local line = w.Shape.Outline.star(5, 1, 0.56, 0)
		for n = 0, 6 do
			local u = (n + 0.5) / 7 * 2 - 1
			local size = if n % 3 == 1 then 0.17 elseif n % 3 == 2 then 0.125 else 0.095
			local at = place(u * 0.96, 1.1 + 0.11 * ((n * 5) % 4) / 3, 0)
			local a = math.rad(u * 70)
			local flat = {}
			for i, p in line do
				flat[i] = { p[1] * size, p[2] * size }
			end
			w:Put(
				Puff.at(
					Puff.make({
						line = flat,
						deep = size * 0.8,
						rim = 0.4,
						steps = {},
						colour = mix(c.glow, 0xFFFFFF, 0.25),
					}),
					CFrame.new(at) * CFrame.Angles(0, a, 0) * CFrame.Angles(0, 0, n * 0.7)
				),
				{
					name = "star",
					finish = "night",
					bind = function(_, _, _, to)
						local p = place(u, 0.995)
						return bind(p.X, p.Y, p.Z, to)
					end,
					line = 0.024,
					far = size > 0.12,
				}
			)
		end
	end,
}
