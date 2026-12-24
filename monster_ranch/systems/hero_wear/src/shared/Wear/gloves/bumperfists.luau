--!native
-- Bumper Fists: a forearm as big as a bucket, cream above, a deep cuff below with an orange mark on its outer side, and a
-- round fist. The fist is her whole hand: that of the kit is left out.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Mech = require(script.Parent.Parent.Parent.Build.Mech)

local INK = 0.034

return {
	id = "bumperfists",
	slot = "gloves",
	name = "Bumper Fists",
	set = "cometunit",
	tier = 3,
	channels = { "main", "second", "accent" },
	make = function(w, look)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local paint, done = Mech.paint(w)
		local max = math.max
		local shell = Loft.make({
			{ -1.09, 0.3, 0.385, 0.38, 0.09 },
			{ -1.165, 0.305, 0.4, 0.39, 0.105 },
			{ -1.15, 0.33, 0.44, 0.43, 0.118 },
			{ -1.07, 0.35, 0.465, 0.455, 0.125 },
			{ -0.93, 0.355, 0.475, 0.465, 0.122 },
			{ -0.77, 0.342, 0.46, 0.45, 0.105 },
			{ -0.62, 0.308, 0.415, 0.405, 0.085 },
			{ -0.535, 0.24, 0.32, 0.31, 0.055 },
			{ -0.5, 0.14, 0.18, 0.18, 0.02 },
		}, {
			sides = if w.far then 8 else 14,
			top = false,
			bottom = false,
			crisp = 100,
			colour = paint.deep,
			-- The rim lies level while the arm hangs a little out.
			lift = function(degrees, row)
				return if row < 5 then -0.07 * math.sin(math.rad(degrees)) else 0
			end,
		})
		local function border(x: number, y: number, z: number): number
			return y + 0.9 + 0.2 * x + 0.13 * z
		end
		Lay.on(w, shell, border, paint.plate, INK)
		-- The mark: a bar that stands on a broader foot, the foot on the border.
		local bar, foot = Mech.box(0.05, -0.79, 0.095, 0.2, 0.01), Mech.box(0.09, -0.945, 0.2, 0.075, 0.03)
		Cut.split(shell, function(x, y, z)
			return if x < 0.15 then -0.3 else max(bar(-z, y), foot(-z, y))
		end, paint.stripe)
		Lay.seam(w, { -0.545, 0.235, 0.24, 0.24, 0, 0, 0.04 }, { on = "arm", bind = "limb", sides = 12 })
		w:Put(shell, {
			name = "forearm",
			on = "arm",
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y)
					return max(-1.07 - y - 0.2 * x, -x - 0.12 + 0.12 * (y + 0.8))
				end),
			},
		})
		local fist = Field.column({
			{ -1.6, 0.07, 0.11, 0.1, 0.055 },
			{ -1.55, 0.16, 0.225, 0.21, 0.055 },
			{ -1.45, 0.236, 0.32, 0.31, 0.056 },
			{ -1.29, 0.278, 0.365, 0.36, 0.06 },
			{ -1.15, 0.265, 0.345, 0.34, 0.065 },
			{ -1.08, 0.23, 0.3, 0.3, 0.065 },
		}, 0.05)
		local thumb = Field.rod({ -0.07, -1.18, -0.26 }, { -0.125, -1.38, -0.25 }, 0.105, 0.12)
		local hand = w.Skin.over(
			Field.join(0.02, fist, thumb),
			{ -0.3, -1.62, -0.42, 0.36, -1.05, 0.38 },
			0.165,
			{ colour = paint.deep }
		)
		if not w.far then
			-- The thumb, a hook; and between the fingers, short.
			local V = Vector3.new
			local lines = {
				{
					{
						V(-0.02, -1.24, -0.36),
						V(-0.085, -1.3, -0.36),
						V(-0.1, -1.37, -0.35),
						V(-0.05, -1.43, -0.34),
					},
					{ 0.006, 0.013, 0.013, 0.006 },
				},
			}
			for _, z in { -0.17, 0, 0.16 } do
				table.insert(lines, {
					{ V(0.32, -1.38, z), V(0.27, -1.5, z * 0.93), V(0.18, -1.58, z * 0.8) },
					{ 0.004, 0.013, 0.004 },
				})
			end
			Cut.split(hand, Cut.strokes(lines, Field.join(0.02, fist, thumb)), w.ink)
		end
		w:Put(hand, {
			name = "fist",
			on = "arm",
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y)
					return max(y + 1.245 + 0.2 * x, -x - 0.1, -1.5 - y)
				end),
			},
		})
		w:Cover(Field.pair(Field.put(
			Field.column({
				{ -1.7, 0.4, 0.5, 0.45, 0.1 },
				{ -0.58, 0.3, 0.4, 0.4, 0.08 },
			}, 0.02),
			w.Figure.bind("rightshoulder")
		)))
		done()
		look.body = look.body or {}
		look.body.gloves = true -- last: a pair that failed leaves her hands
	end,
}
