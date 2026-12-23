--!native
-- Drip Cuffs: a fat, soft ring of wax at each wrist; the hands stay free.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

return {
	id = "dripcuffs",
	slot = "gloves",
	name = "Drip Cuffs",
	set = "surge",
	tier = 1,
	channels = { "second" },
	make = function(w)
		local c = w.colours
		local y = -w.M.upper - w.M.fore + 0.12
		local ink = w.ink
		local wax = c.second
		-- Its first and last row lie on her skin and are the line there.
		local rows = { { y - 0.193, 0.192 }, { y - 0.16, 0.198 } }
		local paint = { ink }
		for i = 0, 6 do
			local a = math.rad(-78 + i * 26)
			table.insert(rows, { y + 0.158 * math.sin(a), 0.168 + 0.125 * math.cos(a) ^ 0.8 })
			table.insert(paint, wax)
		end
		table.insert(rows, { y + 0.162, 0.2 })
		table.insert(rows, { y + 0.198, 0.198 })
		table.insert(paint, wax)
		table.insert(paint, ink)
		local ring = w.Loft.make(rows, {
			sides = 26,
			bottom = false,
			top = false,
			crisp = 80,
			colour = paint,
			lift = function(degrees, row)
				return if row <= 4 then 0.018 * math.cos(math.rad(degrees * 3 + 40)) else 0
			end,
		})
		w:Put(ring, {
			name = "cuff",
			on = "arm",
			bind = "limb",
			line = 0.034,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x: number, h: number, z: number): number
					return y - 0.1 + 0.02 * math.cos(math.atan2(x, -z) * 3 + 0.7) - h
				end),
			},
		})
	end,
}
