--!native
--[[
	Blue Hour: a butterfly that shines like water after sunset: light at the root, deeper outside, a dark velvet rim with
	small lights in it, and a tail on each hind wing.
]]
local Butterfly = require(script.Parent.Parent.Parent.Build.Butterfly)

return {
	id = "bluehour",
	slot = "wings",
	name = "Blue Hour",
	tier = 3,
	channels = { "glow", "accent", "main" },
	make = function(w)
		local c, mix, soft = w.colours, w.Shape.Colour.mix, w.Bind.soft
		local deep = mix(w.Cut.shade(c.main, 1), 0x14102E, 0.7)
		Butterfly.put(w, {
			name = "bluehour",
			tails = true,
			clap = 46,
			tones = { depth = 0.3 },
			colour = function(a, b)
				local far = math.sqrt(a * a + b * b * 1.4)
				return if far < 0.9
					then mix(mix(c.glow, 0xFFFFFF, 0.65), c.glow, soft(0.1, 0.9, far))
					else mix(c.glow, c.accent, soft(0.9, 2.3, far))
			end,
			marks = {
				-- Sheen: broad rays, as if light ran over scales.
				{
					function(a, b, rim, which)
						return math.min(Butterfly.veins(a, b, which, 0.012 + 0.03 * a), rim - 0.24)
					end,
					mix(c.glow, 0xFFFFFF, 0.5),
				},
				{
					function(a, b, rim)
						return 0.19 + 0.05 * math.sin(a * 7 + b * 5) - rim
					end,
					deep,
				},
				{
					function(a, b, rim, which)
						local turn = math.atan2(b, a) * (if which == 1 then 9.5 else 7.5) + 0.2
						local x = (turn % 1 - 0.5) * a * (if which == 1 then 0.105 else 0.133)
						local y = (rim - 0.105) * 1.3
						return 0.05 - math.sqrt(x * x * 0.55 + y * y)
					end,
					mix(c.glow, 0xFFFFFF, 0.35),
				},
			},
		})
	end,
}
