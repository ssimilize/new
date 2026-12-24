--!native
-- Skid Stoppers: round orange boots with a cream sole. They can stop from any speed; the rest of her has to keep up.
local Foot = require(script.Parent.Parent.Parent.Build.Foot)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.036
local X = 0.365

return {
	id = "skidstoppers",
	slot = "shoes",
	name = "Skid Stoppers",
	set = "comet",
	tier = 2,
	channels = { "second", "metal" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local orange, cream = w.colours.second, w.colours.metal
		local boot = Loft.make({
			{ 0.012, 0.25, 0.6, 0.37, X, 0, 2.4 },
			{ 0.045, 0.285, 0.655, 0.41, X, 0, 2.4 },
			{ 0.15, 0.3, 0.68, 0.425, X, 0, 2.35 },
			{ 0.3, 0.303, 0.69, 0.425, X, 0, 2.2 },
			{ 0.42, 0.296, 0.69, 0.415, X, 0, 2.1 },
			{ 0.5, 0.278, 0.645, 0.4, X, 0, 2 },
			{ 0.555, 0.258, 0.56, 0.38, X - 0.005, 0, 2 },
			{ 0.59, 0.243, 0.44, 0.365, X - 0.01, 0, 2 },
			{ 0.615, 0.236, 0.33, 0.355, X - 0.015, 0, 2 },
			{ 0.69, 0.258, 0.315, 0.38, X - 0.02, 0, 2 },
			{ 0.735, 0.255, 0.31, 0.375, X - 0.02, 0, 2 },
			{ 0.745, 0.2, 0.25, 0.31, X - 0.02, 0, 2 },
		}, { sides = if w.far then 10 else 20, crisp = 100, colour = orange })
		Lay.on(w, boot, function(_, y)
			return 0.135 - y
		end, cream, 0.03)
		if not w.far then
			-- Under the sole: an arrow, so that nobody asks which way.
			local arrow = Cut.poly({
				{ 0, -0.42 },
				{ 0.15, -0.2 },
				{ 0.055, -0.2 },
				{ 0.055, 0.16 },
				{ -0.055, 0.16 },
				{ -0.055, -0.2 },
				{ -0.15, -0.2 },
			})
			Cut.split(boot, function(x, y, z)
				return if y > 0.03 then -0.1 else arrow(x - X, z)
			end, orange)
		end
		w:Put(boot, {
			name = "boot",
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = Foot.bind(w),
			line = INK,
			tones = {
				tint = function(colour: number): number
					return if colour == cream then Lay.tone(colour) else w.Cut.shade(colour, 1)
				end,
				drawn = function(x: number, y: number, z: number): number
					local a = math.abs(x)
					if y < 0.135 then
						return 0.06 - y
					end
					-- Below, at the inner side, and the crease where the shaft meets the foot.
					local crease = if z < -0.1
						then math.min(0.02 - math.abs(y - 0.6 - 0.1 * z), 0.24 - math.abs(a - X))
						else 0.02 - math.abs(y - 0.6)
					return math.max(0.2 + 0.05 * z * z - y, 0.12 - a, crease)
				end,
			},
		})
		w:Cover(Field.pair(Field.column({
			{ 0, 0.32, 0.68, 0.44, X },
			{ 0.45, 0.31, 0.66, 0.43, X },
			{ 0.75, 0.25, 0.32, 0.38, X },
		}, 0.02)))
	end,
}
