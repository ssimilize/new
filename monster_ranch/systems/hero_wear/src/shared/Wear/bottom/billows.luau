--!native
-- Wrapped Billows: loose trousers of a wind ninja, bound with white bands from the knee down.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.034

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
		local X = 0.375
		local hips = Field.column({
			{ 1.32, 0.2, 0.2, 0.2 },
			{ 1.45, 0.42, 0.35, 0.37 },
			{ 1.6, 0.5, 0.39, 0.4 },
			{ 1.8, 0.49, 0.39, 0.39 },
			{ 1.92, 0.45, 0.36, 0.34 },
			{ 2.0, 0.42, 0.33, 0.31 },
			{ 2.08, 0.4, 0.31, 0.29 },
		}, 0.1)
		local pillow = Field.column({
			{ 0.89, 0.19, 0.22, 0.25, X },
			{ 0.96, 0.28, 0.29, 0.44, X },
			{ 1.06, 0.345, 0.35, 0.525, X },
			{ 1.18, 0.378, 0.395, 0.545, X },
			{ 1.3, 0.372, 0.41, 0.525, X },
			{ 1.41, 0.33, 0.4, 0.47, X },
			{ 1.52, 0.275, 0.385, 0.435, X },
			{ 1.64, 0.22, 0.36, 0.4, X },
		}, 0.07)
		local function puff(x: number, y: number, z: number): number
			return pillow(x, y, z) * 0.7
		end
		local M = 0.3 -- the middle of the bound leg
		local bound = Field.column({
			{ 0.36, 0.21, 0.23, 0.245, M },
			{ 0.56, 0.226, 0.246, 0.262, M },
			{ 0.95, 0.252, 0.268, 0.285, M },
		}, 0.04)
		local half = Field.both(
			0.03,
			Field.join(0.03, Field.join(0.1, hips, puff), bound),
			Field.plane(-1, 0, 0, 0.002)
		)
		local shape = w.Skin.over(half, { -0.06, 0.3, -0.55, 0.85, 2.2, 0.65 }, 0.11, { colour = pine })
		-- The bands: white below the knee; two families of thin lines cross as they go around.
		local function low(_: number, y: number, _: number): number
			return 0.905 - y
		end
		Cut.split(shape, function(x, y, z)
			return low(x, y, z) + INK
		end, w.ink)
		Cut.split(shape, low, white)
		if not w.far then
			local thin = w.Colour.mix(w.ink, white, 0.15)
			for i = 0, 4 do
				-- Two and two cross in front and behind, and meet at the sides: never a loop.
				local lean = if i % 2 == 0 then 0.06 else -0.06
				Cut.line(shape, function(x, y, z)
					return if y > 0.88
						then 1
						else (y - 0.8 + (i // 2) * 0.13 - lean * math.sin(math.atan2(x - M, -z))) * 0.97
				end, 0.017, thin)
			end
		end
		w:Put(shape, {
			name = "trousers",
			pair = true,
			bind = "half",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					if y < 0.905 then
						return math.max(y - 0.865, 0.13 - x)
					end
					-- Gathered below: a dark hem of cloth with two or three points; and the shade of the vest.
					local a = math.atan2(x - X, -z)
					local points = 1.0 + 0.11 * (1 - math.abs(math.sin(a * 1.5 + 0.5))) ^ 2 - y
					local touch = 0.075 - x + 0.1 * math.max(0, 1.05 - y)
					return math.max(points, touch, y - 1.43 + 0.05 * z)
				end,
			},
		})
		w:Cover(Field.grow(Field.join(0.1, hips, Field.pair(pillow)), 0.05))
		w:Cover(Field.pair(Field.grow(bound, 0.06)))
		-- A shirt is tucked in.
		w:Cover(Field.both(0, Field.grow(hips, 0.13), Field.plane(0, 1, 0, 2.03)))
	end,
}
