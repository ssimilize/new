--!native
-- Drift Trousers: wide, gathered above the boots, a stripe down the side, a belt with a star, a pocket on the thigh.
local V = Vector3.new

return {
	id = "drift",
	slot = "bottom",
	name = "Drift Trousers",
	set = "stormstar",
	tier = 1,
	channels = { "second", "accent", "metal" },
	make = function(w)
		local Field, Loft, Patch = w.Field, w.Loft, w.Patch
		local c = w.colours
		local hips = Field.column({
			{ 1.6, 0.5, 0.42, 0.44 },
			{ 1.8, 0.59, 0.46, 0.48 },
			{ 2.0, 0.51, 0.39, 0.41 },
			{ 2.12, 0.46, 0.36, 0.38 },
		}, 0.1)
		local leg = Field.join(
			0.08,
			Field.rod({ 0.02, 0, 0 }, { 0.05, -0.7, 0 }, 0.3, 0.33),
			Field.rod({ 0.05, -0.7, 0 }, { 0.05, -1.0, 0.02 }, 0.345, 0.35)
		)
		local right = Field.put(leg, w.Figure.bind("righthip"))
		-- One half at a time: with one net for both the legs would hang together like a skirt.
		local half = Field.both(0.02, Field.join(0.07, hips, right), Field.plane(-1, 0, 0, 0.03))
		local cloth = w.Skin.over(
			half,
			{ -0.06, 0.35, -0.55, 0.85, 2.25, 0.55 },
			0.135,
			{ colour = c.second }
		)
		-- Drawn shade: under the belt, down the inside of the leg, over the boot; folds at the crotch and at the knee.
		local folds = w.Cut.strokes({
			{ { V(0.0, 1.6, 0), V(-0.03, 1.1, 0), V(0.02, 0.5, 0) }, { 0.1, 0.23, 0.16 }, true },
			{ { V(0.04, 1.44, -0.4), V(0.2, 1.56, -0.44), V(0.42, 1.6, -0.42) }, { 0.045, 0.034, 0 } },
			{ { V(0.7, 1.12, -0.1), V(0.6, 1.0, -0.3), V(0.36, 0.97, -0.36) }, { 0.05, 0.04, 0 } },
			{ { V(0.1, 0.9, -0.2), V(0.26, 0.8, -0.34), V(0.46, 0.83, -0.36) }, { 0.045, 0.034, 0 } },
			{ { V(0.1, 1.12, 0.2), V(0.3, 1.02, 0.35), V(0.56, 1.06, 0.3) }, { 0.05, 0.036, 0 } },
			{ { V(0.05, 1.46, 0.42), V(0.24, 1.56, 0.46), V(0.44, 1.58, 0.42) }, { 0.045, 0.034, 0 } },
		}, half)
		w:Put(cloth, {
			name = "trousers",
			pair = true,
			bind = "half",
			tones = {
				drawn = function(x: number, y: number, z: number): number
					return math.max(folds(x, y, z), y - 1.815 - 0.03 * x, 0.475 - y)
				end,
			},
		})
		-- The uncut form and a little more: at the cut itself the skin would show through.
		w:Cover(Field.grow(Field.join(0.25, hips, right, Field.flip(right)), 0.1))

		local stripe = Patch.strip(half, {
			path = {
				V(0.62, 1.98, 0.02),
				V(0.7, 1.7, 0.02),
				V(0.75, 1.2, 0.02),
				V(0.8, 0.8, 0.02),
				V(0.76, 0.5, 0.02),
			},
			wide = 0.13,
			lift = 0.02,
			colour = c.accent,
			steps = 8,
		})
		w:Put(stripe, { name = "stripe", pair = true, bind = "half", line = 0.014 })
		local pocket = Patch.on(half, {
			at = V(0.68, 1.27, -1),
			way = V(-0.25, 0, 1),
			outline = Patch.box(0.14, 0.13, 0.05),
			lift = 0.035,
			bevel = 0.9,
			colour = c.second,
			rings = 1,
		})
		w:Put(pocket, { name = "pocket", pair = true, bind = "half", line = 0.016 })
		local flap = Patch.on(half, {
			at = V(0.68, 1.38, -1),
			way = V(-0.25, 0, 1),
			outline = Patch.box(0.155, 0.045, 0.02),
			lift = 0.055,
			bevel = 0.88,
			colour = c.accent,
		})
		w:Put(flap, { name = "pocket", pair = true, bind = "half", line = 0.014 })

		-- The belt.
		local belt = Loft.ring(
			{ y = 1.93, wide = 0.545, front = 0.41, back = 0.43, high = 0.13, thick = 0.035 },
			{ sides = 20, colour = c.accent, bottom = false, top = false }
		)
		w:Put(belt, { name = "belt", bind = "root", line = 0.018 })
		w:Put(
			Patch.on(Field.grow(hips, 0.06), {
				at = V(0, 1.93, -1),
				way = V(0, 0, 1),
				outline = Patch.star(0.15, 0.55, 5),
				lift = 0.05,
				bevel = 0.78,
				colour = c.metal,
			}),
			{ name = "buckle", finish = "gold", bind = "root", line = 0.016 }
		)
	end,
}
