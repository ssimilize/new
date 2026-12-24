--!native
--# selene: allow(mixed_table)
--[[
	Burning Hem: a short blue cape, wide as a tent, that turns to fire at its edge: orange, then yellow, then nothing at all. It was
	not meant to burn. She was only a little too fast. Measured on the sheet (tools/cells.py comet grid).
]]
local Cape = require(script.Parent.Parent.Parent.Build.Cape)

-- The tips, from her left to her right: u, v.
local EDGE = {
	{ -1, 0.62 },
	{ -0.88, 0.55 },
	{ -0.9, 0.86 },
	{ -0.74, 0.68 },
	{ -0.72, 1.02 },
	{ -0.55, 0.78 },
	{ -0.48, 1.16 },
	{ -0.32, 0.86 },
	{ -0.24, 1.32 },
	{ -0.07, 0.95 },
	{ 0.03, 1.08 },
	{ 0.1, 0.92 },
	{ 0.27, 1.27 },
	{ 0.33, 0.86 },
	{ 0.5, 1.14 },
	{ 0.56, 0.78 },
	{ 0.75, 0.99 },
	{ 0.75, 0.66 },
	{ 0.92, 0.82 },
	{ 0.89, 0.55 },
	{ 1, 0.62 },
}
-- Where blue ends and where orange ends, the same way.
local BLUE = {
	{ -1.1, 0.2 },
	{ -0.8, 0.23 },
	{ -0.7, 0.46 },
	{ -0.56, 0.32 },
	{ -0.36, 0.52 },
	{ -0.1, 0.36 },
	{ 0.06, 0.24 },
	{ 0.2, 0.33 },
	{ 0.5, 0.47 },
	{ 0.48, 0.27 },
	{ 0.74, 0.42 },
	{ 0.8, 0.22 },
	{ 1.1, 0.2 },
}
local FIRE = {
	{ -1.1, 0.42 },
	{ -0.86, 0.4 },
	{ -0.8, 0.62 },
	{ -0.62, 0.5 },
	{ -0.52, 0.76 },
	{ -0.34, 0.62 },
	{ -0.27, 0.86 },
	{ -0.08, 0.62 },
	{ 0.05, 0.53 },
	{ 0.24, 0.8 },
	{ 0.3, 0.6 },
	{ 0.5, 0.74 },
	{ 0.56, 0.5 },
	{ 0.76, 0.62 },
	{ 0.82, 0.4 },
	{ 1.1, 0.42 },
}
local LONG, ACROSS = 1.42, 2.6 -- studs for one v, and for one u: distances are measured in them

return {
	id = "burninghem",
	slot = "cape",
	name = "Burning Hem",
	set = "comet",
	tier = 4,
	channels = { "main", "second", "accent" },
	make = function(w)
		local c = w.colours
		local function below(list: { { number } }): any
			local line = {}
			for n, p in list do
				line[n] = { p[1] * ACROSS, p[2] * LONG }
			end
			table.insert(line, { 1.1 * ACROSS, 2 * LONG })
			table.insert(line, { -1.1 * ACROSS, 2 * LONG })
			local inside = w.Cut.poly(line)
			return function(u: number, v: number): number
				return inside(u * ACROSS, v * LONG)
			end
		end
		local orange, yellow = below(BLUE), below(FIRE)
		Cape.put(w, {
			long = LONG,
			top = 3.1,
			neck = { 0.43, 0.4, 112 },
			bow = { 0.6, 0.75 },
			wide = 3.1,
			deep = 1.45,
			round = 72,
			folds = 3,
			fold = 0.075,
			cells = { 0, 5 },
			edge = EDGE,
			shade = false,
			outer = c.main,
			inner = w.Shape.Colour.mix(c.main, 0xFFFFFF, 0.16),
			paint = { { orange, c.second, far = true }, { yellow, c.accent, far = true } },
			line = 0.034,
			fly = { lift = -7, low = -16, curl = 7, spread = 6, ripple = 11 },
		})
	end,
}
