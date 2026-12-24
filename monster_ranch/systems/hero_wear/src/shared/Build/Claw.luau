--!native
--[[
	Claw: a big soft claw: round where it grows out, bent, sharp at its end, half of it in the shade. Six sides, few triangles.

		Claw.make(w, { path = { Vector3 } from its root to its tip, wide, out = Vector3 where its back looks, colour, rings = 4,
		               thick = 0.85, side = 1 or -1 (which half lies in the shade) }) -> Shape
		Put it with tones = false: its light is painted.
]]
local Lay = require(script.Parent.Lay)

local Claw = {}

function Claw.make(w: any, o: any): any
	local wide = o.wide
	local shape = w.Lock.make({
		path = o.path,
		wide = { wide * 0.35, wide * 0.94, wide, wide * 0.86, wide * 0.5, 0 },
		thick = o.thick or 0.85,
		out = o.out,
		rings = if w.far then 2 else o.rings or 4,
		flat = true,
		across = { -1, -0.5, 0.5, 1 },
		colour = o.colour,
	})
	local side, long = o.side or 1, shape.long
	shape.rules = {
		{
			field = function(_, _, _, _, _, _, p, q)
				-- One bow from the root to the tip.
				return (q * side - 0.12 + 0.35 * (p - 0.4) ^ 2) * wide / 2
			end,
			inside = Lay.tone(o.colour),
		},
		{
			field = function(_, _, _, _, _, _, p)
				return (0.09 - p) * long
			end,
			inside = Lay.tone(o.colour),
		},
	}
	return shape
end

return Claw
