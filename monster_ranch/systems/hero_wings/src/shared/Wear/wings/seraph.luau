--!native
--[[
	Six Wings: two up, two to the sides, two small ones down, white feathers with ends of sky. They never beat together: the
	stroke runs from the upper pair to the lower one, like a wave. When she stands still each pair breathes for itself.
]]
local Build = script.Parent.Parent.Parent.Build
local Tint = require(script.Parent.Parent.Parent.Build.Tint)
local Plume = require(Build.Plume)

local V = Vector3.new

local PAIRS = {
	{
		root = V(0.34, 3.0, 0.62),
		feathers = {
			{ from = V(0.5, 3.35, 0.78), tip = V(1.98, 5.62, 1.9), wide = 0.31, bend = 0.16 },
			{ from = V(0.5, 3.25, 0.8), tip = V(2.27, 4.98, 2.0), wide = 0.32, bend = 0.13 },
			{ from = V(0.48, 3.12, 0.8), tip = V(2.2, 4.38, 1.96), wide = 0.31, bend = 0.09 },
			{ from = V(0.45, 3.0, 0.78), tip = V(1.94, 3.88, 1.8), wide = 0.28, bend = 0.05 },
			{ from = V(0.42, 2.92, 0.76), tip = V(1.58, 3.56, 1.55), wide = 0.25, bend = 0.03 },
		},
		fly = { phase = 0, beat = 24, spread = 26, up = 2, seed = 0 },
	},
	{
		root = V(0.34, 2.62, 0.64),
		feathers = {
			{ from = V(0.5, 2.82, 0.8), tip = V(2.72, 3.3, 2.3), wide = 0.31, bend = 0.2 },
			{ from = V(0.5, 2.7, 0.8), tip = V(2.5, 2.88, 2.2), wide = 0.30, bend = 0.12 },
			{ from = V(0.47, 2.6, 0.78), tip = V(2.12, 2.52, 2.0), wide = 0.27, bend = 0.06 },
			{ from = V(0.44, 2.5, 0.76), tip = V(1.72, 2.28, 1.7), wide = 0.25, bend = 0.03 },
		},
		fly = { phase = 0.5, beat = 22, spread = 34, up = 0, seed = 1 },
	},
	{
		root = V(0.32, 2.12, 0.6),
		feathers = {
			{ from = V(0.46, 2.2, 0.72), tip = V(2.12, 1.38, 1.85), wide = 0.26, bend = 0.17 },
			{ from = V(0.45, 2.1, 0.72), tip = V(1.82, 1.04, 1.72), wide = 0.25, bend = 0.1 },
			{ from = V(0.42, 2.02, 0.7), tip = V(1.46, 0.9, 1.5), wide = 0.23, bend = 0.05 },
			{ from = V(0.38, 1.96, 0.68), tip = V(1.12, 0.92, 1.28), wide = 0.21, bend = 0.02 },
		},
		fly = { phase = 1, beat = 17, spread = 30, up = -6, seed = 2 },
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
		local c = w.colours
		for n, pair in PAIRS do
			Plume.put(w, {
				name = "wing" .. n,
				root = pair.root,
				feathers = pair.feathers,
				inner = c.main,
				-- Two dark or two pale colours would lie dull on each other: then the light one of the two leads.
				outer = w.Shape.Colour.mix(
					c.second,
					c.accent,
					if math.abs(Tint.bright(c.second) - Tint.bright(c.main)) < 0.12 then 0.75 else 0.35
				),
				edge = 0.62,
				move = Plume.fly(w, pair.fly),
				sides = 8,
				rings = 7,
			})
		end
	end,
}
