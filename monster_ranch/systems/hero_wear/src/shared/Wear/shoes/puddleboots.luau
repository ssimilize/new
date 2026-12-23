--!native
-- Puddle Boots: chubby boots that stand in their own candle: a thick ring of wax at the ankle runs down over them. A small
-- flame is printed on the sole, where the sky sees it.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Pattern = require(script.Parent.Parent.Parent.Build.Pattern)
local surge = require(script.Parent.Parent.Parent.Patterns.surge)

local INK = 0.036

return {
	id = "puddleboots",
	slot = "shoes",
	name = "Puddle Boots",
	set = "surge",
	tier = 2,
	channels = { "main", "second", "accent" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c = w.colours
		local X = 0.33
		local boot = Field.column({
			{ 0.02, 0.225, 0.515, 0.235, X, 0, 2.3 },
			{ 0.12, 0.275, 0.59, 0.283, X, 0, 2.35 },
			{ 0.24, 0.275, 0.595, 0.283, X, 0, 2.35 },
			{ 0.33, 0.264, 0.555, 0.278, X, 0, 2.3 },
			{ 0.4, 0.246, 0.42, 0.268, X, 0, 2.15 },
			{ 0.46, 0.236, 0.29, 0.26, X, 0, 2.05 },
			{ 0.62, 0.225, 0.26, 0.25, X },
		}, 0.075)
		-- The ring stands out over the boot, round above and below.
		local ring = Field.column({
			{ 0.45, 0.25, 0.292, 0.283, X },
			{ 0.51, 0.293, 0.335, 0.326, X },
			{ 0.58, 0.306, 0.348, 0.338, X },
			{ 0.65, 0.293, 0.335, 0.326, X },
			{ 0.715, 0.24, 0.28, 0.27, X },
		}, 0.06)
		local run = Pattern.line(surge, "sock", { x = X })
		local function wax(x: number, y: number, z: number): number
			if y > 0.6 then
				return 0.1
			end
			local far = run(x, y, z)
			-- In front it ends round on the instep.
			return if z > -0.3
				then far
				else math.min(
					far,
					math.max(0.085 - math.sqrt((x - X) ^ 2 + math.min(0, y - 0.46) ^ 2), (y - 0.43) * 2)
				)
		end
		local form = Field.join(0.03, Lay.swell(w, boot, wax, 0.045), ring)
		local upper = w.Skin.over(
			form,
			{ X - 0.42, -0.02, -0.72, X + 0.42, 0.8, 0.45 },
			0.1,
			{ colour = c.main, net = if w.far then nil else 1 }
		)
		Lay.on(w, upper, wax, c.second, INK)
		-- The pillow above lies on it: its line, all around.
		Cut.split(upper, function(_, y)
			return y - 0.672
		end, w.ink)
		-- The flame on the sole, its tip to the toe: upright on the picture when she flies away.
		local function flame(big: number): any
			return function(x: number, y: number, z: number): number
				if y > 0.045 then
					return -0.1
				end
				x, z = (x - X) / big, (z + 0.06) / big
				local up = -z -- towards the toe
				local wide = if up < 0
					then math.sqrt(math.max(0, 0.0256 - up * up))
					else 0.16 * math.max(0, 1 - up / 0.36) ^ 1.25
				return if up > 0.36 or up < -0.16
					then -0.02
					else (wide - math.abs(x - 0.05 * math.max(up, 0))) * big
			end
		end
		Cut.split(upper, flame(1.15), c.accent)
		Cut.split(upper, flame(0.6), c.second)
		w:Put(upper, {
			name = "boot",
			-- Made where it is worn, tied to her leg.
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = Lay.shade(wax, function(_, y)
					return 0.07 - y
				end),
			},
		})
		w:Cover(Field.pair(Field.grow(Field.join(0.05, boot, ring), 0.03)))
	end,
}
