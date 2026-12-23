--!native
-- Warm Puffs: two round pillows of cloth, gathered over the boots. The seat has the colour of the tunic: in the sky one looks
-- at her from behind and below, and pale cloth there would look like skin.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local V = Vector3.new

return {
	id = "warmpuffs",
	slot = "bottom",
	name = "Warm Puffs",
	set = "surge",
	tier = 2,
	channels = { "second", "main" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c = w.colours
		local hips = Field.column({
			{ 1.6, 0.47, 0.39, 0.41 },
			{ 1.8, 0.545, 0.415, 0.445 },
			{ 1.98, 0.49, 0.375, 0.395 },
			{ 2.08, 0.46, 0.355, 0.375 },
		}, 0.1)
		local leg = Field.join(
			0.12,
			Field.rod({ 0.01, 0, 0 }, { 0.02, -0.55, 0 }, 0.295, 0.31),
			Field.egg(0.045, -0.79, 0, 0.415, 0.385, 0.42),
			Field.rod({ 0.02, -1.0, 0.01 }, { 0.02, -1.24, 0.02 }, 0.25, 0.215)
		)
		local right = Field.put(leg, w.Figure.bind("righthip"))
		local half = Field.both(0.02, Field.join(0.07, hips, right), Field.plane(-1, 0, 0, 0.03))
		local cloth = w.Skin.over(half, { -0.06, 0.38, -0.55, 0.85, 2.2, 0.55 }, 0.125, { colour = c.second })
		-- Down to the thigh in the colour of the tunic, whose hem hides the edge while she stands.
		Lay.on(w, cloth, function(x, y, z)
			local behind = math.clamp((z + 0.15) / 0.4, 0, 1)
			return y - 1.15 + 0.17 * behind - 0.03 * math.sin(math.atan2(x - 0.33, -z) * 5)
		end, c.main)
		-- Gathers over the boot, all around; the shade between the legs, under the tunic and under the belly of the puff.
		local strokes: { any } = {
			{ { V(-0.02, 1.4, 0), V(-0.04, 1.0, 0), V(0.0, 0.6, 0) }, { 0.08, 0.17, 0.12 }, true },
		}
		for i = 0, 6 do
			local a = math.rad(i * 51.4 + 12)
			local s, k = math.sin(a), -math.cos(a)
			local long = if i % 2 == 0 then 0.2 else 0.13
			table.insert(strokes, {
				{
					V(0.32 + s * 0.27, 0.6, k * 0.27),
					V(0.33 + s * 0.33, 0.6 + long * 0.55, k * 0.33),
					V(0.335 + s * 0.37, 0.62 + long, k * 0.37),
				},
				{ 0.03, 0.02, 0 },
			})
			table.insert(strokes, {
				{
					V(0.33 + s * 0.34, 1.1, k * 0.34),
					V(0.335 + s * 0.38, 1.02, k * 0.38),
					V(0.34 + s * 0.4, 1.08 - long, k * 0.4),
				},
				{ 0.03, 0.02, 0 },
			})
		end
		local folds = Cut.strokes(strokes, half)
		w:Put(cloth, {
			name = "trousers",
			pair = true,
			bind = "half",
			tones = {
				tint = Lay.tinted(w),
				drawn = function(x: number, y: number, z: number): number
					return math.max(folds(x, y, z), y - 1.24 + 0.05 * z, 0.655 - 0.03 * x - y)
				end,
			},
		})
		w:Cover(Field.grow(Field.join(0.25, hips, right, Field.flip(right)), 0.1))
	end,
}
