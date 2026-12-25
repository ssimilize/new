--!native
--[[
	Extra Soft: the coat that came out of the dryer four times as big as it went in: a collar as wide as her shoulders, sleeves like
	three balls each, two pompoms. No seam and no edge anywhere. Page: design/hero/lands/fluff.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Fluff = require(Build.Fluff)
local Torso = require(Build.Torso)
local V = Vector3.new
local abs, max, sqrt = math.abs, math.max, math.sqrt

local ROWS = {
	{ 1.7, 0.46, 0.42, 0.44 },
	{ 1.74, 0.58, 0.53, 0.56 },
	{ 1.92, 0.65, 0.58, 0.62 },
	{ 2.2, 0.655, 0.58, 0.61 },
	{ 2.5, 0.62, 0.55, 0.57 },
	{ 2.78, 0.54, 0.47, 0.49 },
	{ 2.95, 0.42, 0.38, 0.4 },
}
local SLEEVE = {
	{ -1.0, 0.16 },
	{ -0.97, 0.225 },
	{ -0.83, 0.285 },
	{ -0.68, 0.205 },
	{ -0.49, 0.32 },
	{ -0.3, 0.235 },
	{ -0.09, 0.355 },
	{ 0.1, 0.27 },
	{ 0.2, 0.08 },
}
local COLLAR = {
	{ 2.66, 0.5, 0.44, 0.46 },
	{ 2.7, 0.66, 0.6, 0.62 },
	{ 2.83, 0.735, 0.67, 0.7 },
	{ 2.98, 0.66, 0.6, 0.63 },
	{ 3.07, 0.5, 0.45, 0.48 },
	{ 3.04, 0.36, 0.33, 0.34 },
}

return {
	id = "extrasoft",
	slot = "top",
	name = "Extra Soft",
	set = "tumbledry",
	tier = 4,
	channels = { "main", "second", "accent" },
	make = function(w)
		local c, far = w.colours, w.far
		local home = w.Figure.bind("waist"):Inverse()
		Fluff.soft(w, function()
			local wool = c.main
			local function put(shape: any, name: string, more: any)
				local own = {
					name = name,
					line = 0.034,
					thin = false,
					far = true,
					finish = "matt",
					tones = false,
				}
				for k, v in more do
					(own :: any)[k] = v
				end
				w:Put(shape, own)
			end
			-- (Tufts have no line: seen from their tip it was all one saw of them, black splinters in the wool.)
			local trunk = Fluff.new(w, ROWS, { size = 0.33, seed = 3, deep = 0.055 })
			local coat =
				trunk:Loft({ sides = if far then 11 else 30, colour = wool, bottom = false, top = false })
			trunk:Paint(coat, { colour = wool })
			put(coat, "coat", { bind = Torso.bind(w) })
			if not far then
				put(
					trunk:Tufts({ every = 3, long = 0.1, colour = wool }),
					"tufts",
					{ bind = Torso.bind(w), line = false }
				)
			end
			w:Cover(w.Field.column({
				{ 1.66, 0.6, 0.54, 0.57 },
				{ 2.2, 0.67, 0.6, 0.62 },
				{ 2.7, 0.6, 0.53, 0.54 },
				{ 3.12, 0.42, 0.38, 0.4 },
			}, 0.03))

			-- Three balls each.
			local arm = Fluff.new(w, SLEEVE, { size = 0.29, seed = 8, deep = 0.045 })
			local sleeve =
				arm:Loft({ sides = if far then 7 else 16, colour = wool, bottom = true, top = false })
			arm:Paint(sleeve, { colour = wool })
			put(sleeve, "sleeve", { on = "arm", bind = "limb" })
			if not far then
				put(
					arm:Tufts({ every = 4, long = 0.085, colour = wool }),
					"tufts",
					{ on = "arm", bind = "limb", line = false }
				)
			end
			local back = w.Figure.bind("rightshoulder"):Inverse()
			w:Cover(function(x, y, z)
				local p = back * V(abs(x), y, z)
				return max(sqrt(p.X * p.X + p.Z * p.Z) - 0.24, -0.96 - p.Y, p.Y - 0.15)
			end)

			-- The collar: the softest of it, a little lilac in its shade.
			local ring = Fluff.new(w, COLLAR, { size = 0.34, seed = 5, deep = 0.075 })
			local collar =
				ring:Loft({ sides = if far then 11 else 30, colour = wool, bottom = false, top = false })
			ring:Paint(collar, { colour = w.Colour.mix(wool, 0xFFFFFF, 0.55) })
			put(collar, "collar", { bind = Torso.bind(w) })
			if not far then
				put(
					ring:Tufts({ every = 3, first = 2, long = 0.12, colour = wool }),
					"tufts",
					{ bind = Torso.bind(w), line = false }
				)
			end

			-- Two pompoms, not quite below each other.
			for i, at in { V(0.03, 2.46, -0.655), V(-0.02, 2.1, -0.68) } do
				local ball = Fluff.ball(
					w,
					0.125,
					{ seed = 2 + i, size = 0.11, deep = 0.02, rows = if far then 4 else 6 }
				)
				local pom = ball:Loft({ sides = if far then 6 else 11, colour = c.accent })
				ball:Paint(pom, { colour = c.accent, shade = w.Colour.mix(c.accent, c.second, 0.42) })
				put(
					pom,
					"pompom",
					{ on = "waist", at = home * CFrame.new(at), bind = Torso.bind(w), line = 0.028 }
				)
			end
		end)
	end,
}
