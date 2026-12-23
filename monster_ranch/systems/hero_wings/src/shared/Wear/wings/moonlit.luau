--!native
--[[
	Lullaby: a night butterfly: the sky after bedtime on its wings, a sickle on each fore wing, a full moon on each hind wing,
	stars between them, and a rim that glows. It beats slowly and never makes a sound.
]]
local Butterfly = require(script.Parent.Parent.Parent.Build.Butterfly)

local STARS = {}
for n = 0, 21 do
	STARS[n + 1] = {
		0.45 + 2 * ((n * 0.618034 + 0.2) % 1),
		-0.75 + 1.25 * ((n * 0.754877 + 0.1) % 1),
		if n % 4 == 0 then 0.085 elseif n % 3 == 0 then 0.05 else 0.028,
	}
end

return {
	id = "moonlit",
	slot = "wings",
	name = "Lullaby",
	tier = 4,
	channels = { "main", "accent", "glow", "metal" },
	make = function(w)
		local c, mix, soft = w.colours, w.Shape.Colour.mix, w.Bind.soft
		local night = mix(w.Cut.shade(c.main, 1), 0x17124A, 0.72)
		local dusk = mix(c.accent, 0x5A3AA8, 0.55)
		local light = mix(c.glow, 0xFFF3C4, 0.6)
		Butterfly.put(w, {
			name = "moonlit",
			colour = function(a, b)
				return mix(dusk, night, soft(0.1, 1.9, a + b * 0.25))
			end,
			clap = 30,
			beat = 13,
			slow = 18,
			tails = true,
			tones = { depth = 0.35 },
			marks = {
				{
					function(a, b)
						local best = -1
						for _, s in STARS do
							local x, y = math.abs(a - s[1]), math.abs(b - s[2])
							if x < s[3] and y < s[3] then
								-- Four points.
								best = math.max(best, s[3] ^ 0.6 - x ^ 0.6 - y ^ 0.6)
							end
						end
						return best * 0.2
					end,
					light,
				},
				{
					function(a, b, _, which)
						if which == 2 then
							return 0.27 - math.sqrt((a - 1.2) ^ 2 + (b - 0.08) ^ 2)
						end
						local moon = 0.33 - math.sqrt((a - 1.66) ^ 2 + (b + 0.26) ^ 2)
						return math.min(moon, math.sqrt((a - 1.79) ^ 2 + (b + 0.17) ^ 2) - 0.27)
					end,
					light,
				},
				{
					function(a, b, _, which)
						if which == 1 then
							return -1
						end
						local one = 0.065 - math.sqrt((a - 1.13) ^ 2 + (b - 0.17) ^ 2)
						local two = 0.045 - math.sqrt((a - 1.3) ^ 2 + (b - 0.02) ^ 2)
						local three = 0.035 - math.sqrt((a - 1.12) ^ 2 + (b + 0.05) ^ 2)
						return math.max(one, two, three)
					end,
					mix(light, dusk, 0.35),
				},
				{
					function(a, b, rim)
						return 0.085 + 0.02 * math.sin(a * 9 + b * 6) - rim
					end,
					mix(c.accent, c.glow, 0.55),
				},
			},
		})
	end,
}
