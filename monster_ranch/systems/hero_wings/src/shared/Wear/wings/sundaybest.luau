--!native
--[[
	Sunday Best: one pair of wings as they are in old paintings, three layers of feathers, longer than she is tall. Folded
	half while she stands; the stroke is slow and goes through to the last feather.
]]
local Build = script.Parent.Parent.Parent.Build
local Plume = require(Build.Plume)
local Tint = require(Build.Tint)

return {
	id = "sundaybest",
	slot = "wings",
	name = "Sunday Best",
	tier = 4,
	channels = { "second", "main", "tip" },
	make = function(w)
		local c, mix = w.colours, w.Shape.Colour.mix
		local white = mix(c.second, 0xFFFFFF, if Tint.bright(c.second) > 0.45 then 0.55 else 0.12)
		local long = mix(white, if Tint.bright(c.main) > 0.7 then c.accent else c.main, 0.4)
		Plume.wing(w, {
			name = "angel",
			from = { 0.36, 2.72 },
			to = { 2.95, 5.05 },
			long = long,
			first = white,
			short = white,
			sweep = 0.36,
			ends = {
				{ 1, 0 },
				{ 0.98, -0.1 },
				{ 0.92, -0.195 },
				{ 0.83, -0.28 },
				{ 0.72, -0.345 },
				{ 0.59, -0.38 },
				{ 0.45, -0.385 },
			},
			shorts = { { 0.74, -0.03 }, { 0.69, -0.125 }, { 0.6, -0.205 }, { 0.49, -0.26 }, { 0.36, -0.28 } },
			feather = 0.066,
			move = Plume.fly(w, { phase = 0, beat = 36, spread = 24, up = -4, seed = 0 }),
		})
	end,
}
