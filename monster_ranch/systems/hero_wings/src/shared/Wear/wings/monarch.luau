--!native
--[[
	Long Way South: a butterfly like stained paper: warm fields between dark ribs, a dark rim with two rows of white dots.
	It rests with slow wings and claps them hard in the flight, as those do that cross half the world.
]]
local Butterfly = require(script.Parent.Parent.Parent.Build.Butterfly)

return {
	id = "monarch",
	slot = "wings",
	name = "Long Way South",
	tier = 2,
	channels = { "accent", "metal", "second", "glow" },
	make = function(w)
		local c, mix = w.colours, w.Shape.Colour.mix
		local dark = mix(w.Cut.shade(c.main, 1), 0x1E1420, 0.72)
		Butterfly.put(w, {
			name = "monarch",
			colour = function(a, b)
				return mix(
					mix(c.accent, c.glow, 0.45),
					c.accent,
					w.Bind.soft(0.3, 1.7, a + math.abs(b) * 0.4)
				)
			end,
			marks = {
				{
					function(a, b, rim, which)
						local vein = Butterfly.veins(a, b, which, 0.03)
						-- The tip of the fore wing is dark as well.
						local tip = if which == 1 then (a - 1.98) * 0.8 + b * 0.25 else -1
						return math.max(vein, 0.2 - rim, tip)
					end,
					dark,
				},
				{
					function(a, b, rim, which)
						-- Dots in the rim: along it, by the angle they are seen under from the root.
						local turn = math.atan2(b, a) * (if which == 1 then 15 else 10)
						local x = (turn % 1 - 0.5) * a * (if which == 1 then 0.068 else 0.1)
						local y = rim - 0.1
						return 0.042 - math.sqrt(x * x + y * y)
					end,
					c.second,
				},
				{
					function(a, b, _, which)
						if which == 2 then
							return -1
						end
						local one = 0.085 - math.sqrt((a - 2.12) ^ 2 + (b - 0.1) ^ 2)
						local two = 0.07 - math.sqrt((a - 2.16) ^ 2 + (b + 0.16) ^ 2)
						local three = 0.055 - math.sqrt((a - 2.1) ^ 2 + (b + 0.4) ^ 2)
						return math.max(one, two, three)
					end,
					c.second,
				},
			},
		})
	end,
}
