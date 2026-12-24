--!native
-- Big white fox ears whose tips burn like paper lanterns.
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Ear = require(Build.Ear)
local Painted = require(Build.Painted)

return {
	id = "lanternfox",
	slot = "ears",
	name = "Lantern Fox Ears",
	set = "foxlantern",
	tier = 2,
	channels = { "hair", "tip" },
	live = require(Live.Lantern),
	make = function(w)
		Painted(w)
		local c = w.colours
		Ear.put(w, {
			at = { 0.74, 0.7, -0.04 },
			high = 1.46,
			wide = 0.96,
			lean = 9,
			back = 4,
			look = 32,
			colour = c.hair,
			inner = w.Colour.mix(c.hair, 0xC9A9B8, 0.42),
			tip = { c.tip, 0.56, 0.3 },
			tuft = 4,
			rings = 3,
			spot = "ear",
		})
	end,
}
