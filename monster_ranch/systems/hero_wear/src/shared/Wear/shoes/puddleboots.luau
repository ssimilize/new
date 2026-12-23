--!native
-- Puddle Boots: short round boots under a rim of wax; a small flame is printed on the sole, where the sky sees it.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local V = Vector3.new

return {
	id = "puddleboots",
	slot = "shoes",
	name = "Puddle Boots",
	set = "surge",
	tier = 2,
	channels = { "main", "second", "accent" },
	make = function(w)
		local Field, Loft, Cut = w.Field, w.Loft, w.Cut
		local c = w.colours
		local g = -1.8 -- the ground, in the space of the leg
		local boot = Field.both(
			0.03,
			Field.join(
				0.12,
				Field.rod({ 0.01, g + 0.5, 0.02 }, { 0.01, g + 0.26, 0.05 }, 0.25, 0.265),
				Field.egg(0.01, g + 0.23, 0.06, 0.28, 0.23, 0.3),
				Field.egg(0.02, g + 0.22, -0.26, 0.3, 0.245, 0.34)
			),
			Field.plane(0, -1, 0, -(g + 0.06))
		)
		-- The rim of wax at the top: the boot swells under it, its drops are drawn.
		local function lies(x: number, y: number, z: number): number
			return y - g - 0.52 - 0.02 * math.cos(math.atan2(x, -z) * 5)
		end
		local runs, shine = Lay.drops(w, boot, {
			{ { { 0.03, g + 0.6, -0.26 }, { 0.03, g + 0.49, -0.34 }, { 0.03, g + 0.42, -0.46 } }, 0, 0.062 },
			{ { 0.3, g + 0.58, -0.1 }, 0.24, 0.064 },
			{ { -0.3, g + 0.58, -0.08 }, 0.17, 0.06 },
			{ { 0.1, g + 0.52, 0.4 }, 0.2, 0.066 },
			{ { -0.14, g + 0.52, 0.36 }, 0.11, 0.06 },
		})
		local rim = Lay.join(0.08, lies, runs)
		local upper = w.Skin.over(
			Lay.swell(w, boot, lies, 0.06),
			{ -0.45, g, -0.68, 0.45, g + 0.88, 0.48 },
			0.11,
			{ colour = c.main, net = if w.far then nil else 1 }
		)
		-- A light on the toe.
		Cut.split(
			upper,
			Cut.strokes({ { { V(-0.09, g + 0.42, -0.42), V(-0.15, g + 0.35, -0.5) }, { 0.026, 0.02 } } }),
			w.Colour.mix(c.main, 0xFFFFFF, 0.5)
		)
		Lay.on(w, upper, rim, c.second)
		Cut.split(upper, shine, w.Colour.mix(c.second, 0xFFFFFF, 0.8))
		w:Put(upper, {
			name = "boot",
			on = "leg",
			bind = "limb",
			tones = {
				tint = Lay.tinted(w),
				drawn = Lay.own(
					w,
					"leg",
					Lay.shade(rim, function(x: number, y: number, z: number): number
						-- Her left side of each boot, narrower towards the toe; over the sole.
						return math.max(-x - 0.17 - 0.25 * math.max(0, -z - 0.2), g + 0.13 - y)
					end)
				),
			},
		})
		w:Cover(Field.pair(Field.put(boot, w.Figure.bind("righthip"))))
		local dark = Cut.shade(c.main, 1.2)
		local sole = Loft.make({
			{ g, 0.27, 0.56, 0.33, 0.015, 0, 2.3 },
			{ g + 0.03, 0.3, 0.6, 0.36, 0.015, 0, 2.3 },
			{ g + 0.09, 0.31, 0.615, 0.37, 0.015, 0, 2.3 },
			{ g + 0.12, 0.285, 0.58, 0.34, 0.015, 0, 2.3 },
		}, {
			sides = 26,
			top = false,
			colour = { dark, dark, dark },
			lift = function(degrees, row)
				return if row == 1 then 0.04 * math.max(0, math.cos(math.rad(degrees))) ^ 4 else 0
			end,
		})
		-- The flame, its tip to the toe: upright on the picture when she flies away.
		local function flame(big: number): any
			return function(x: number, y: number, z: number): number
				if y > g + 0.045 then
					return -1
				end
				x, z = (x - 0.015) / big, (z + 0.02) / big
				local up = -z -- towards the toe
				local wide = if up < 0
					then math.sqrt(math.max(0, 0.0256 - up * up))
					else 0.16 * (1 - up / 0.36) ^ 1.25
				return if up > 0.36 or up < -0.16
					then -0.02
					else (wide - math.abs(x - 0.05 * math.max(up, 0))) * big
			end
		end
		Cut.split(sole, flame(1.2), c.accent)
		Cut.split(sole, flame(0.62), c.second)
		w:Put(sole, { name = "sole", on = "leg", bind = "limb" })
	end,
}
