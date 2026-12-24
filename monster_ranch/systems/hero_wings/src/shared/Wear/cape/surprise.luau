--!native
--# selene: allow(mixed_table)
--[[
	Peekaboo: from outside a well-behaved cape with a small bow. Inside sits a cat as wide as the cape: one sees it only when the
	cape flies up, that is with every stroke, and then it looks whoever flies behind straight in the eyes.
]]
local Cape = require(script.Parent.Parent.Parent.Build.Cape)

local abs, sqrt = math.abs, math.sqrt

local function egg(x: number, y: number, cx: number, cy: number, rx: number, ry: number): number
	local p, q = (x - cx) / rx, (y - cy) / ry
	return (1 - sqrt(p * p + q * q)) * math.min(rx, ry)
end

return {
	id = "surprise",
	slot = "cape",
	name = "Peekaboo",
	tier = 3,
	channels = { "main", "second", "accent", "glow" },
	make = function(w)
		local c, mix = w.colours, w.Shape.Colour.mix
		local dark = 0x2A1838
		-- The cat stands on its head while she stands: it is drawn for the flight, when the hem is above.
		Cape.put(w, {
			long = 2.4,
			wide = 1.25,
			deep = 1,
			folds = 3,
			fold = 0.07,
			outer = function(_, v)
				return mix(c.main, w.Cut.shade(c.main, 0.7), 0.4 * v)
			end,
			inner = c.accent,
			paint = {
				{
					function(_, v)
						return v * 2.4 - 2.3
					end,
					c.second,
					far = true,
				},
				-- Its head, two ears over the hem.
				{
					function(_, _, x, down)
						local ears = math.min(down - 1.62, 2.32 - down - abs(abs(x) - 0.62) * 1.15)
						return math.max(egg(x, down, 0, 1.33, 1.02, 0.72), ears)
					end,
					c.second,
					"inner",
					far = true,
				},
				{
					function(_, _, x, down)
						return math.min(down - 1.83, 2.2 - down - abs(abs(x) - 0.63) * 1.3)
					end,
					mix(c.accent, c.second, 0.35),
					"inner",
				},
				{
					function(_, _, x, down)
						return egg(abs(x), down, 0.46, 1.42, 0.23, 0.27)
					end,
					dark,
					"inner",
					far = true,
				},
				{
					function(_, _, x, down)
						return egg(abs(x), down, 0.46, 1.36, 0.16, 0.16)
					end,
					c.glow,
					"inner",
				},
				{
					function(_, _, x, down)
						return math.max(
							egg(x + 0.07, down, -0.46 + 0.07, 1.53, 0.075, 0.08),
							egg(x, down, 0.4, 1.53, 0.075, 0.08)
						)
					end,
					0xFFFFFF,
					"inner",
				},
				-- Nose, mouth like a w, whiskers.
				{
					function(_, _, x, down)
						local nose = egg(x, down, 0, 1.2, 0.075, 0.05)
						local arc = 0.02 - abs(sqrt((abs(x) - 0.11) ^ 2 + (down - 1.12) ^ 2) - 0.11)
						local mouth = math.min(arc, 1.13 - down)
						local slope = abs(down - 1.2 + (abs(x) - 0.7) * 0.12)
						local slope2 = abs(down - 1.08 - (abs(x) - 0.7) * 0.18)
						local whisker =
							math.min(0.016 - math.min(slope, slope2), abs(x) - 0.62, 0.98 - abs(x))
						return math.max(nose, mouth, whisker)
					end,
					dark,
					"inner",
				},
			},
			fly = { lift = 23, curl = 10, spread = 21, ripple = 33 },
			collar = { colour = c.second, wide = 0.1, clasp = c.accent },
		})
	end,
}
