--!native
-- Late Bells: short sturdy boots, nearly black, on thick pale soles. Two straps with square brass buckles; whoever is late leaves
-- the print of a grumpy stamp behind.
-- All places come from the shape sketch (build/tailor/nightschool/SKETCH.md).
local Foot = require(script.Parent.Parent.Parent.Build.Foot)
local Grump = require(script.Parent.Parent.Parent.Build.Grump)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Square = require(script.Parent.Parent.Parent.Build.Square)
local V = Vector3.new

local INK = 0.034
local X = 0.345

return {
	id = "latebells",
	slot = "shoes",
	name = "Late Bells",
	set = "nightschool",
	tier = 2,
	channels = { "main", "metal", "accent" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local abs, min, max = math.abs, math.min, math.max
		local c = w.colours
		local black, done = Lay.night(w, mix(c.main, w.ink, 0.62))
		local sole = mix(c.metal, 0xFFFFFF, 0.8)
		local SOLE = 0.15
		local ROWS = {
			{ 0.012, 0.225, 0.5, 0.31, X, 0, 2.4 },
			{ 0.035, 0.272, 0.565, 0.355, X, 0, 2.4 },
			{ SOLE - 0.01, 0.282, 0.585, 0.367, X, 0, 2.4 },
			{ SOLE, 0.268, 0.565, 0.352, X, 0, 2.4 },
			{ 0.21, 0.28, 0.582, 0.362, X, 0, 2.35 },
			{ 0.31, 0.279, 0.578, 0.36, X, 0, 2.3 },
			{ 0.4, 0.268, 0.54, 0.347, X, 0, 2.2 },
			{ 0.47, 0.256, 0.47, 0.332, X, 0, 2.1 },
			{ 0.53, 0.246, 0.375, 0.315, X, 0, 2 },
			{ 0.59, 0.243, 0.31, 0.302, X, 0, 2 },
			{ 0.655, 0.255, 0.297, 0.305, X, 0, 2 },
			{ 0.665, 0.225, 0.265, 0.275, X, 0, 2 },
			{ 0.58, 0.2, 0.23, 0.24, X, 0, 2 },
		}
		local rows = ROWS
		if w.far then
			rows = { ROWS[2], ROWS[4], ROWS[6], ROWS[8], ROWS[10], ROWS[11], ROWS[12] }
		end
		local boot = Loft.make(rows, {
			sides = if w.far then 10 else 22,
			top = w.far,
			crisp = 60,
			colour = function(row)
				return if row <= (if w.far then 1 else 3) then sole else black
			end,
		})
		-- One painted light on the toe.
		local light = mix(black, 0xFFFFFF, 0.72)
		Cut.split(boot, function(x, y, z)
			if z > -0.2 then
				return -0.3
			end
			local u, v = (x - X - 0.03) / 0.12, (y - 0.42) / 0.04
			return (1 - (abs(u) ^ 2.4 + abs(v) ^ 2.4) ^ (1 / 2.4)) * 0.04
		end, light)
		-- Two straps: one over the instep, one around the shaft.
		local function strap(_: number, y: number, z: number): number
			-- (It climbs over the instep.)
			local low = 0.05 - abs(y - 0.335 + 0.165 * min(z + 0.1, 0))
			local high = 0.045 - abs(y - 0.53)
			return max(if z < -0.44 then -0.3 else low, high)
		end
		local belt = mix(black, 0xFFFFFF, 0.13)
		local buckles = {
			{ at = V(X + 0.268, 0.335, 0.03), out = V(1, 0.1, 0.05), half = 0.066, high = 0.04 },
			{ at = V(X + 0.238, 0.53, 0.03), out = V(1, 0.06, 0.05), half = 0.06, high = 0.04 },
		}
		if not w.far then
			Lay.on(w, boot, strap, belt, 0.022)
			Cut.split(boot, Square.ring(buckles, 0.024), w.ink)
			-- Its sole: the welt, four notches on each side.
			Cut.split(boot, function(_, y)
				return 0.013 - abs(y - SOLE - 0.004)
			end, w.ink)
			Cut.split(boot, function(x, y, z)
				local best = -0.3
				for _, at in { -0.4, -0.2, 0.02, 0.2 } do
					best = max(best, 0.016 - abs(z - at))
				end
				return min(best, 0.085 - y, y - 0.02, abs(x - X) - 0.1)
			end, w.ink)
			Grump.paint(w, boot, function(x, y, z)
				if y > 0.03 then
					return nil
				end
				return x - X, -z - 0.2
			end, 0.185, c.accent, sole)
			Cut.split(boot, function(_, y, z)
				return if y > 0.034 then -0.3 else 0.014 - abs(z - 0.1)
			end, w.ink)
		end
		local place, follow = w.Figure.bind("righthip"):Inverse(), Foot.bind(w)
		w:Put(boot, {
			name = "boot",
			on = "leg",
			at = place,
			bind = follow,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					if y < 0.034 then
						return -1
					elseif y < SOLE then
						return max(0.06 - y, X - 0.2 - x)
					end
					return max(0.225 - y, X - 0.18 - x, 0.02 - abs(y - 0.46) + (if z < -0.2 then -1 else 0))
				end,
			},
		})
		if not w.far then
			w:Put(
				Square.make(w, buckles, {
					colour = c.metal,
					line = mix(c.metal, w.ink, 0.6),
					light = mix(c.metal, 0xFFFFFF, 0.6),
				}),
				{
					name = "buckle",
					on = "leg",
					at = place,
					bind = follow,
					line = 0.026,
					far = false,
					thin = false,
					tones = false,
				}
			)
		end
		w:Cover(Field.pair(Field.grow(Field.column(ROWS, 0.05), 0.02)))
		done()
	end,
}
