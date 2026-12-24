--!native
-- Rubber Feet: round and dark, so that nothing slips on the kitchen table. One light sits on each toe.
local Foot = require(script.Parent.Parent.Parent.Build.Foot)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.036
local X = 0.43

return {
	id = "rubberfeet",
	slot = "shoes",
	name = "Rubber Feet",
	set = "toasted",
	tier = 1,
	channels = { "metal", "main" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local rubber, done = Lay.night(w, w.colours.metal)
		local shoe = Loft.make({
			{ 0.012, 0.25, 0.58, 0.37, X, 0, 2.2 },
			{ 0.05, 0.32, 0.72, 0.46, X, 0, 2.2 },
			{ 0.15, 0.37, 0.82, 0.52, X, 0, 2.2 },
			{ 0.29, 0.385, 0.865, 0.54, X, 0, 2.15 },
			{ 0.42, 0.37, 0.84, 0.525, X, 0, 2.1 },
			{ 0.54, 0.33, 0.755, 0.485, X, 0, 2.05 },
			{ 0.64, 0.265, 0.61, 0.415, X, 0, 2 },
			{ 0.71, 0.18, 0.42, 0.31, X, 0, 2 },
			{ 0.735, 0.1, 0.24, 0.18, X, 0, 2 },
		}, { sides = if w.far then 12 else 22, crisp = 90, colour = rubber })
		Cut.split(shoe, function(x, y, z)
			-- A drop of light that runs out to one side.
			if z > -0.3 then
				return -0.3
			end
			local u, v = x - X - 0.09, y - 0.55 - (x - X) * 0.08
			local thin = if u < 0 then 0.062 + u * 0.16 else 0.062
			local long = if u < 0 then 0.27 else 0.1
			return (1 - math.sqrt((u / long) ^ 2 + (v / math.max(thin, 0.012)) ^ 2)) * 0.05
		end, w.Colour.mix(w.colours.main, 0xFFFFFF, 0.35))
		if not w.far then
			-- The fold where the foot bends.
			local fold = Cut.strokes({ Lay.arc(X + 0.02, 0.6, 0.4, -0.07, 0.014, 0.004) })
			Cut.split(shoe, function(_, y, z)
				return if z > -0.2 and z < 0.3 and y > 0.5 then fold(-z + X - 0.02, y, 0) else -0.1
			end, w.ink)
		end
		w:Put(shoe, {
			name = "shoe",
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = Foot.bind(w),
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local a = math.abs(x)
					return math.max(0.25 - y + 0.06 * math.cos((a - X) * 6) + 0.05 * z, 0.1 - a, y - 0.7)
				end,
			},
		})
		w:Cover(Field.pair(Field.column({
			{ 0, 0.4, 0.8, 0.52, X },
			{ 0.45, 0.38, 0.8, 0.52, X },
			{ 0.74, 0.27, 0.42, 0.38, 0.39 },
		}, 0.02)))
		done()
	end,
}
