--!native
--[[
	Autumn Brush: one fox's tail, as thick as she is and softer. The end is dipped in the colour of the ends of her hair, in
	teeth of flame. It swings behind every step and is the last to arrive.
]]
local Tail = require(script.Parent.Parent.Parent.Build.Tail)

local V = Vector3.new

return {
	id = "foxbrush",
	slot = "tail",
	name = "Autumn Brush",
	tier = 2,
	channels = { "hair", "tip" },
	make = function(w)
		local c = w.colours
		Tail.put(w, {
			path = {
				V(0, 1.98, 0.5),
				V(0.08, 1.52, 1.02),
				V(0.34, 1.36, 1.62),
				V(0.72, 1.72, 2.08),
				V(0.86, 2.5, 2.2),
				V(0.7, 3.05, 2.16),
			},
			bones = { 1, 3, 4, 5 },
			wide = { 0.13, 0.33, 0.52, 0.6, 0.52, 0.3, 0 },
			brush = true,
			colour = c.hair,
			tip = { from = 0.72, colour = c.tip, teeth = 6, bite = 0.17 },
			sides = 14,
			rings = 16,
			fly = { tilt = 40, dive = 66, wag = 1.2, slow = 1.1, stroke = 12, curl = -5 },
		})
	end,
}
