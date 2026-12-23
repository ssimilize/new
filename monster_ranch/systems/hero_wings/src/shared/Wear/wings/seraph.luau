--!native
--[[
	Six Wings: two up, two to the sides, two small ones down, white feathers with ends of sky. They never beat together: the
	stroke runs from the upper pair to the lower one, like a wave. When she stands still each pair breathes for itself.
]]
local Build = script.Parent.Parent.Parent.Build
local Tint = require(script.Parent.Parent.Parent.Build.Tint)
local Plume = require(Build.Plume)

local PAIRS = {
	{
		from = { 0.36, 3.0 },
		to = { 2.05, 5.42 },
		fly = { phase = 0, beat = 40, spread = 22, up = 6, seed = 0 },
	},
	{
		from = { 0.36, 2.64 },
		to = { 2.72, 3.24 },
		fly = { phase = 0.55, beat = 38, spread = 34, up = 0, seed = 1 },
	},
	{
		from = { 0.34, 2.26 },
		to = { 2.04, 1.3 },
		fly = { phase = 1.1, beat = 30, spread = 34, up = -8, seed = 2 },
	},
}

return {
	id = "seraph",
	slot = "wings",
	name = "Six Wings",
	set = "sixwings",
	tier = 5,
	channels = { "main", "second", "accent" },
	make = function(w)
		local c, mix = w.colours, w.Shape.Colour.mix
		-- Two dark or two pale colours would lie dull on each other: then the light one of the two leads.
		local same = math.abs(Tint.bright(c.second) - Tint.bright(c.main)) < 0.12
		local long = mix(c.second, c.accent, if same then 0.75 else 0.35)
		-- Black feathers before black hair are none.
		local short = if Tint.bright(c.main) < 0.2 then mix(c.main, long, 0.4) else c.main
		for n, pair in PAIRS do
			Plume.wing(w, {
				name = "wing" .. n,
				from = pair.from,
				to = pair.to,
				long = long,
				short = short,
				first = if n > 1 then short else nil,
				wide = if n == 1 then 0.95 else 1.12,
				move = Plume.fly(w, pair.fly),
			})
		end
	end,
}
