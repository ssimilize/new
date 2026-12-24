--!native
-- The mask of somebody who saves the day: soft cream cloth around the eyes, swept up beside the temples.
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Domino = require(Build.Domino)
local Painted = require(Build.Painted)

return {
	id = "cometmask",
	slot = "mask",
	name = "Hero Mask",
	set = "comet",
	tier = 2,
	channels = { "metal" },
	live = require(Live.Streak)({
		spot = "temple",
		colour = "metal",
		tip = "accent",
		width = 0.2,
		life = 0.55,
		from = 14,
	}),
	make = function(w)
		Painted(w)
		local c = w.colours
		for hand = 1, -1, -2 do
			w:Spot("temple", "neck", w.M.head + Vector3.new(1.18 * hand, 0.46, -0.5))
		end
		local cloth = w.Colour.mix(c.metal, 0xFFF6CC, 0.6)
		local shape = Domino.make(w, {
			outline = {
				{ 0, 0.13 },
				{ 0.16, 0.2 },
				{ 0.42, 0.31 },
				{ 0.78, 0.4 },
				{ 1.2, 0.5 },
				{ 1.12, 0.16 },
				{ 1.1, -0.16 },
				{ 1.06, -0.46 },
				{ 0.86, -0.64 },
				{ 0.54, -0.66 },
				{ 0.28, -0.56 },
				{ 0.12, -0.4 },
				{ 0, -0.36 },
			},
			hole = { inner = 0.25, outer = 0.33, high = 0.265, low = 0.265, tip = 0.06 },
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
