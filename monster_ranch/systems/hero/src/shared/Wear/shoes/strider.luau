--!native
-- Strider Boots: big soft boots with a thick sole, a coloured cap and a strap; a star on the outside.
local V = Vector3.new

return {
	id = "strider",
	slot = "shoes",
	name = "Strider Boots",
	set = "stormstar",
	tier = 1,
	channels = { "main", "second", "accent", "metal" },
	make = function(w)
		local Field, Loft, Patch, Cut = w.Field, w.Loft, w.Patch, w.Cut
		local c = w.colours
		-- In the space of the leg: its joint is 1.8 above the ground.
		local g = -1.8
		local boot = Field.both(
			0.04,
			Field.join(
				0.1,
				Field.rod({ 0, g + 0.62, 0.03 }, { 0, g + 0.3, 0.05 }, 0.25, 0.25),
				Field.egg(0.01, g + 0.26, 0.08, 0.27, 0.24, 0.29),
				Field.egg(0.02, g + 0.24, -0.27, 0.3, 0.25, 0.36)
			),
			Field.plane(0, -1, 0, -(g + 0.13))
		)
		local upper = w.Skin.over(
			boot,
			{ -0.36, g + 0.1, -0.68, 0.38, g + 0.92, 0.42 },
			0.115,
			{ colour = c.main, net = if w.far then nil else 1 }
		)
		-- The cap of the toe, the heel.
		local ink = w.ink
		local function toe(_: number, y: number, z: number): number
			return -z - 0.34 - 0.25 * (y - g - 0.2)
		end
		Cut.split(upper, toe, c.accent)
		Cut.line(upper, toe, 0.022, ink)
		Cut.line(upper, function(x, y, z)
			return toe(x, y, z) + 0.045
		end, 0.011, Cut.shade(c.main, 1.2))
		-- A light on the cap, as on a toy.
		local spot =
			Cut.strokes({ { { V(-0.1, g + 0.46, -0.44), V(-0.14, g + 0.4, -0.54) }, { 0.026, 0.02 } } })
		Cut.split(upper, spot, w.Colour.mix(c.accent, 0xFFFFFF, 0.75))
		local function heel(_: number, y: number, z: number): number
			return z - 0.2 - 0.3 * math.max(0, y - g - 0.4)
		end
		Cut.split(upper, heel, c.second)
		Cut.line(upper, heel, 0.02, ink)
		-- The seam up the middle, and one crease where the foot bends.
		Cut.line(upper, function(x, y, z)
			return if z < 0.1 and toe(x, y, z) < -0.05 and y > g + 0.45 then x else 1
		end, 0.012, ink)
		w:Put(upper, { name = "boot", on = "leg", bind = "limb" })
		local inside = Field.put(boot, w.Figure.bind("righthip"))
		w:Cover(Field.pair(inside))
		-- The sole: thick, a little wider than the boot, turned up at the toe.
		local sole = Loft.make({
			{ g, 0.27, 0.58, 0.33, 0.01, 0, 2.4 },
			{ g + 0.045, 0.31, 0.65, 0.37, 0.01, 0, 2.4 },
			{ g + 0.135, 0.325, 0.68, 0.385, 0.01, 0, 2.4 },
			{ g + 0.18, 0.3, 0.64, 0.36, 0.01, 0, 2.4 },
		}, {
			sides = 28,
			top = false,
			colour = { w.Colour.mix(c.main, 0xFFFFFF, 0.4), 0xFFFFFF, 0xFFFFFF },
			lift = function(degrees, row)
				return if row == 1 then 0.05 * math.max(0, math.cos(math.rad(degrees))) ^ 4 else 0
			end,
		})
		-- A stripe around the sole, and grooves under it.
		Cut.line(sole, function(_, y)
			return y - g - 0.098
		end, 0.03, c.accent)
		-- In the flight the soles are what one sees first: a big star in a coloured bed.
		local function under(_: number, y: number, _z: number): number
			return if y < g + 0.05 then 0 else 1
		end
		Cut.line(sole, function(x, y, z)
			return under(x, y, z) + math.sqrt((x * 1.95) ^ 2 + (z + 0.12) ^ 2) - 0.5
		end, 0.05, c.accent)
		Cut.line(sole, function(x, y, z)
			local u, v = x, z + 0.2
			-- From the point (0) to the notch (a fifth of half a turn) the edge is straight.
			local turn = math.abs((math.atan2(u, -v) + math.pi / 5) % (math.pi * 2 / 5) - math.pi / 5)
			local edge = 0.24
				* 0.11
				* math.sin(math.pi / 5)
				/ (0.11 * math.sin(math.pi / 5 - turn) + 0.24 * math.sin(turn))
			return under(x, y, z) + math.max(0, math.sqrt(u * u + v * v) - edge)
		end, 0.012, c.accent)
		w:Put(sole, { name = "sole", on = "leg", bind = "limb" })
		-- The rim the trousers fall into, and the strap.
		local rim = Loft.ring(
			{ y = g + 0.69, wide = 0.225, high = 0.13, thick = 0.045, z = 0.03 },
			{ sides = 20, colour = c.accent }
		)
		w:Put(rim, { name = "rim", on = "leg", bind = "limb" })
		local strap = Patch.strip(boot, {
			path = {
				V(-0.28, g + 0.3, 0.0),
				V(-0.22, g + 0.42, -0.2),
				V(0.0, g + 0.5, -0.3),
				V(0.24, g + 0.42, -0.2),
				V(0.3, g + 0.3, 0.0),
			},
			wide = 0.12,
			lift = 0.035,
			colour = c.second,
			steps = 9,
		})
		w:Put(strap, { name = "strap", on = "leg", bind = "limb", line = 0.018 })
		w:Put(
			Patch.on(boot, {
				at = V(1, g + 0.36, 0.06),
				way = V(-1, 0, 0),
				outline = Patch.star(0.12, 0.5, 5),
				lift = 0.05,
				bevel = 0.78,
				colour = c.metal,
			}),
			{ name = "star", finish = "gold", on = "leg", bind = "limb", line = 0.014 }
		)
	end,
}
