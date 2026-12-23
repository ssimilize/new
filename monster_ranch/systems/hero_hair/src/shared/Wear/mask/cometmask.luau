--!native
-- The mask of somebody who saves the day: soft cream cloth around the eyes, swept up beside the temples.
local Build = script.Parent.Parent.Parent.Build
local Domino = require(Build.Domino)
local Painted = require(Build.Painted)

return {
	id = "cometmask",
	slot = "mask",
	name = "Hero Mask",
	set = "comet",
	tier = 2,
	channels = { "metal" },
	make = function(w)
		Painted(w)
		local c = w.colours
		local cloth = w.Colour.mix(c.metal, 0xFFF6CC, 0.6)
		local shape = Domino.make(w, {
			outline = {
				{ 0, 0.13 },
				{ 0.16, 0.2 },
				{ 0.42, 0.29 },
				{ 0.78, 0.36 },
				{ 1.2, 0.5 },
				{ 1.12, 0.16 },
				{ 1.1, -0.16 },
				{ 1.02, -0.4 },
				{ 0.82, -0.56 },
				{ 0.5, -0.59 },
				{ 0.26, -0.52 },
				{ 0.11, -0.38 },
				{ 0, -0.34 },
			},
			hole = { inner = 0.29, outer = 0.37, high = 0.3, low = 0.3, tip = 0.05 },
			colour = cloth,
			ink = 0x2A1722,
			wide = 0.03,
		})
		w:Put(shape, {
			name = "mask",
			bind = "neck",
			home = "neck",
			finish = "matt",
			tones = false,
			line = 0.024,
			far = true,
		})
	end,
}
