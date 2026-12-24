--!native
-- Long Vow Gloves: cream, up over the elbow, a raspberry edge with one small point outside, a tiny bow on the back of the hand.
-- All places come from the shape sketch (build/tailor/ribbonvow/SKETCH.md).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Puff = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Puff)

return {
	id = "longvow",
	slot = "gloves",
	name = "Long Vow Gloves",
	set = "ribbonvow",
	tier = 2,
	channels = { "second", "main" },
	make = function(w, look)
		local abs, max = math.abs, math.max
		local c = w.colours
		local cream = c.second
		local berry, done = Lay.night(w, c.main)
		local far = w.far
		local ROWS = {
			{ -1.25, 0.168 },
			{ -1.1, 0.178 },
			{ -0.95, 0.19 },
			{ -0.78, 0.21 },
			{ -0.62, 0.224 },
			{ -0.52, 0.23 },
			{ -0.518, 0.246 },
			{ -0.45, 0.25 },
			{ -0.448, 0.232 },
			{ -0.5, 0.19 },
		}
		if far then
			ROWS = { ROWS[1], ROWS[3], ROWS[5], ROWS[7], ROWS[8], ROWS[10] }
		end
		local shaft = w.Loft.make(ROWS, {
			sides = if far then 8 else 16,
			bottom = false,
			top = false,
			crisp = 60,
			colour = function(row)
				if far then
					return if row >= 4 then berry else cream
				end
				return if row == 6 then w.ink elseif row >= 7 then berry else cream
			end,
			lift = function(degrees, i)
				if far then
					return 0
				end
				-- One small point on the outer side; the edge is a band of even width.
				local up = 0.055 * max(0, 1 - abs(degrees - 90) / 45)
				return if i == 6 or i == 7 then 0.45 * up elseif i == 8 or i == 9 then up else 0
			end,
		})
		w:Put(shaft, {
			name = "glove",
			on = "arm",
			bind = "limb",
			line = 0.032,
			far = true,
			thin = if far then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y, z)
					-- The side to her body, two small creases at the wrist and one in the bend of the elbow.
					local crease = if x > 0.02
						then 0.012 - abs(y + 1.13 + 0.12 * z) - 0.05 * abs(z)
						elseif z < 0 then 0.012 - abs(y + 0.66 + 0.15 * x) - 0.05 * abs(x)
						else -1
					return max(-x - 0.115, crease)
				end),
			},
		})
		if not far then
			-- The bow: one cushion, its knot is painted.
			local bow = Puff.make({
				line = {
					{ 0.02, -0.022 },
					{ 0.085, -0.062 },
					{ 0.122, -0.05 },
					{ 0.13, 0.008 },
					{ 0.12, 0.062 },
					{ 0.08, 0.066 },
					{ 0.02, 0.024 },
					{ -0.02, 0.024 },
					{ -0.08, 0.066 },
					{ -0.12, 0.062 },
					{ -0.13, 0.008 },
					{ -0.122, -0.05 },
					{ -0.085, -0.062 },
					{ -0.02, -0.022 },
				},
				deep = 0.075,
				rim = 0.5,
				steps = {},
				colour = berry,
			})
			w.Cut.split(bow, function(x, y)
				return 0.013 - abs(abs(x) - 0.088 + 0.1 * y)
			end, w.Colour.mix(berry, 0xFFFFFF, 0.36))
			w.Cut.split(bow, function(x, y)
				return 0.042 - math.sqrt(x * x + y * y)
			end, w.ink)
			w.Cut.split(bow, function(x, y)
				return 0.028 - math.sqrt(x * x + y * y)
			end, berry)
			-- On the back of the hand, turned as it hangs.
			local at = CFrame.Angles(0, math.rad(34), 0)
				* CFrame.new(0.172, -1.3, 0)
				* CFrame.Angles(0, math.rad(90), 0)
				* CFrame.Angles(math.rad(6), 0, 0)
			w:Put(Puff.at(bow, at), {
				name = "bow",
				on = "arm",
				bind = "limb",
				finish = "satin",
				line = 0.022,
				thin = false,
				tones = false,
			})
		end
		w:Cover(
			w.Field.pair(
				w.Field.put(
					w.Field.rod({ 0, -0.88, 0 }, { 0, -1.12, 0 }, 0.27, 0.24),
					w.Figure.bind("rightshoulder")
				)
			)
		)
		done()
		look.body = look.body or {}
		look.body.glove, look.body.tip = cream, cream
	end,
}
