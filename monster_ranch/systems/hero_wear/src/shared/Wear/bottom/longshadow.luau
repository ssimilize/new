--!native
-- Long Shadows: straight trousers with a crease, a belt, and a crown that holds it.
local V = Vector3.new

return {
	id = "longshadow",
	slot = "bottom",
	name = "Long Shadows",
	set = "shadowking",
	tier = 2,
	channels = { "main", "metal" },
	make = function(w)
		local Field, Cut, Loft, Patch = w.Field, w.Cut, w.Loft, w.Patch
		local c = w.colours
		local cloth = w.Colour.mix(c.main, 0x9A94C0, 0.13)
		local seam = w.Colour.mix(c.main, 0xA79CD8, 0.42)
		local hips = Field.column({
			{ 1.6, 0.47, 0.385, 0.405 },
			{ 1.8, 0.54, 0.41, 0.44 },
			{ 2.0, 0.475, 0.365, 0.385 },
			{ 2.1, 0.45, 0.35, 0.37 },
		}, 0.1)
		local leg = Field.join(
			0.1,
			Field.rod({ 0.01, 0, 0 }, { 0.02, -0.75, 0 }, 0.29, 0.275),
			Field.rod({ 0.02, -0.75, 0 }, { 0.03, -1.36, 0.015 }, 0.275, 0.3)
		)
		leg = Field.both(0.03, leg, Field.plane(0, -1, 0, 1.4))
		local right = Field.put(leg, w.Figure.bind("righthip"))
		local half = Field.both(0.02, Field.join(0.07, hips, right), Field.plane(-1, 0, 0, 0.03))
		local shape = w.Skin.over(half, { -0.06, 0.32, -0.55, 0.85, 2.22, 0.55 }, 0.13, { colour = cloth })
		-- The crease in front and behind, the hem.
		Cut.line(shape, function(x, y)
			return if y < 1.5 then x - 0.33 - 0.01 * (1.5 - y) else 1
		end, 0.016, seam)
		Cut.line(shape, function(_, y)
			return y - 0.5
		end, 0.014, seam)
		Cut.split(shape, function(_, y)
			return 0.413 - y
		end, Cut.shade(cloth, 1.6))
		local folds = Cut.strokes({
			{ { V(-0.02, 1.6, 0), V(-0.02, 1.0, 0), V(0.0, 0.4, 0) }, { 0.08, 0.15, 0.13 }, true },
			{ { V(0.62, 1.12, -0.1), V(0.52, 1.02, -0.24), V(0.38, 0.99, -0.27) }, { 0.045, 0.034, 0 } },
			{ { V(0.1, 1.1, 0.2), V(0.26, 1.01, 0.28), V(0.44, 1.03, 0.27) }, { 0.045, 0.034, 0 } },
		}, half)
		w:Put(shape, {
			name = "trousers",
			pair = true,
			bind = "half",
			tones = {
				drawn = function(x: number, y: number, z: number): number
					return math.max(folds(x, y, z), y - 1.84)
				end,
			},
		})
		w:Cover(Field.grow(Field.join(0.25, hips, right, Field.flip(right)), 0.1))
		local belt = Loft.ring(
			{ y = 1.93, wide = 0.51, front = 0.39, back = 0.415, high = 0.115, thick = 0.035 },
			{ sides = 28, colour = c.main, bottom = false, top = false }
		)
		w:Put(belt, { name = "belt", bind = "root", line = 0.018, far = false })
		w:Put(
			Patch.on(Field.grow(hips, 0.04), {
				at = V(0, 1.93, -1),
				way = V(0, 0, 1),
				outline = {
					-0.11,
					-0.075,
					0.11,
					-0.075,
					0.14,
					0.095,
					0.062,
					0.02,
					0,
					0.125,
					-0.062,
					0.02,
					-0.14,
					0.095,
				},
				lift = 0.045,
				bevel = 0.84,
				colour = c.metal,
			}),
			{ name = "buckle", far = true, finish = "gold", bind = "root", line = 0.016 }
		)
	end,
}
