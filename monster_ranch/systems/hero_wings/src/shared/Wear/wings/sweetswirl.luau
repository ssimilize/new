--!native
--[[
	Flutter Pop: a butterfly made of lollipops: a swirl on every wing, a rim of icing with coloured sprinkles. It is always a
	little too quick.
]]
local Butterfly = require(script.Parent.Parent.Parent.Build.Butterfly)

local MIDDLES = { { 1.5, -0.24 }, { 1.12, 0.06 } }

return {
	id = "sweetswirl",
	slot = "wings",
	name = "Flutter Pop",
	tier = 2,
	channels = { "accent", "second", "glow", "hair" },
	make = function(w)
		local c, mix = w.colours, w.Shape.Colour.mix
		local function swirl(which: number, a: number, b: number): (number, number)
			local m = MIDDLES[which]
			local x, y = a - m[1], b - m[2]
			local far = math.sqrt(x * x + y * y)
			return (math.atan2(y, x) / (2 * math.pi) * 6 + far * 2.1) % 1, far
		end
		local function sprinkles(shift: number): any
			return function(a, b, rim, which)
				local turn = math.atan2(b, a) * (if which == 1 then 13 else 9) + shift
				local n = turn // 1
				if n % 3 ~= (shift * 3) // 1 then
					return -1
				end
				local x, y = (turn % 1 - 0.5) * a * (if which == 1 then 0.077 else 0.11), rim - 0.1
				-- Each lies in its own direction.
				local k, s = math.cos(n * 2.1), math.sin(n * 2.1)
				local p, q = x * k + y * s, y * k - x * s
				p = math.max(0, math.abs(p) - 0.035)
				return 0.019 - math.sqrt(p * p + q * q)
			end
		end
		Butterfly.put(w, {
			name = "sweet",
			colour = c.second,
			clap = 34,
			beat = 16,
			slow = 11,
			tones = { depth = 0.5 },
			marks = {
				{
					function(a, b, _, which)
						local s, far = swirl(which, a, b)
						return (0.25 - math.abs(s - 0.5)) * math.min(far, 0.5)
					end,
					c.accent,
				},
				{
					function(a, b, _, which)
						local s, far = swirl(which, a, b)
						return (0.07 - math.abs(s - 0.5)) * math.min(far, 0.5)
					end,
					mix(c.accent, c.glow, 0.7),
				},
				{
					function(a, b, rim)
						return 0.19 + 0.03 * math.sin(math.atan2(b, a) * 34) - rim
					end,
					mix(c.second, 0xFFFFFF, 0.6),
				},
				{ sprinkles(0), c.accent },
				{ sprinkles(0.34), c.glow },
				{ sprinkles(0.67), c.hair },
			},
		})
	end,
}
