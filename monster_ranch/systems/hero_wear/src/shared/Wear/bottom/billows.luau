--!native
-- Wrapped Billows: loose trousers of a wind ninja, bound with white bands from the knee down.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local V = Vector3.new

return {
	id = "billows",
	slot = "bottom",
	name = "Wrapped Billows",
	set = "paperwind",
	tier = 2,
	channels = { "second", "main" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c = w.colours
		local pine, white = c.second, c.main
		local hips = Field.column({
			{ 1.6, 0.46, 0.38, 0.4 },
			{ 1.8, 0.505, 0.4, 0.42 },
			{ 1.98, 0.485, 0.37, 0.39 },
			{ 2.08, 0.455, 0.35, 0.37 },
		}, 0.1)
		local leg = Field.join(
			0.06,
			Field.join(
				0.12,
				Field.rod({ 0.01, 0, 0 }, { 0.02, -0.4, 0 }, 0.262, 0.32),
				Field.egg(0.045, -0.66, 0, 0.4, 0.36, 0.4)
			),
			Field.rod({ 0.01, -0.9, 0 }, { 0.01, -1.42, 0.01 }, 0.225, 0.215)
		)
		leg = Field.both(0.03, leg, Field.plane(0, -1, 0, 1.45))
		local right = Field.put(leg, w.Figure.bind("righthip"))
		local half = Field.both(0.02, Field.join(0.07, hips, right), Field.plane(-1, 0, 0, 0.03))
		local shape = w.Skin.over(half, { -0.06, 0.28, -0.55, 0.85, 2.2, 0.55 }, 0.12, { colour = pine })
		-- The bands: white below the knee, each turn askew, two thin ones crossed over them.
		local function bound(_: number, y: number): number
			return 0.855 - y
		end
		Lay.on(w, shape, bound, white)
		local function around(x: number, z: number): number
			return math.atan2(x - 0.31, -z)
		end
		for i = 0, 3 do
			Cut.line(shape, function(x, y, z)
				return if y > 0.83
					then 1
					else (y - 0.76 + i * 0.125 - 0.035 * math.sin(around(x, z) + i * 0.9)) * 0.98
			end, 0.016, w.Colour.mix(w.ink, white, 0.35))
		end
		for s = -1, 1, 2 do
			Cut.line(shape, function(x, y, z)
				return if y > 0.82 or z > 0 then 1 else ((y - 0.63) - s * (x - 0.31) * 0.62) * 0.85
			end, 0.017, w.Colour.mix(w.ink, white, 0.35))
		end
		local strokes: { any } = {
			{ { V(-0.02, 1.6, 0), V(-0.04, 1.15, 0), V(0.0, 0.86, 0) }, { 0.06, 0.17, 0.12 }, true },
		}
		for i = 0, 6 do
			local a = math.rad(i * 51.4 + 30)
			local s, k = math.sin(a), -math.cos(a)
			local long = if i % 2 == 0 then 0.22 else 0.14
			table.insert(strokes, {
				{
					V(0.32 + s * 0.26, 0.86, k * 0.26),
					V(0.33 + s * 0.35, 0.88 + long * 0.55, k * 0.35),
					V(0.34 + s * 0.4, 0.9 + long, k * 0.4),
				},
				{ 0.032, 0.022, 0 },
			})
		end
		local folds = Cut.strokes(strokes, half)
		w:Put(shape, {
			name = "trousers",
			pair = true,
			bind = "half",
			tones = {
				tint = Lay.tinted(w),
				drawn = function(x: number, y: number, z: number): number
					if y < 0.855 then
						return math.max(y - 0.8, 0.2 - x + 0.1 * z)
					end
					return math.max(folds(x, y, z), y - 1.42 + 0.05 * z)
				end,
			},
		})
		w:Cover(Field.grow(Field.join(0.25, hips, right, Field.flip(right)), 0.1))
	end,
}
