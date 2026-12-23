--!native
-- Drip Cuffs: a fat round ring of wax at each wrist; the hands stay free.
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
		local y = -w.M.upper - w.M.fore + 0.06
		local function lump(degrees: number): number
			return 0.5 + 0.5 * math.cos(math.rad(degrees * 4 + 40))
		end
		local ring = w.Loft.make({
			{ y - 0.12, 0.17 },
			{ y - 0.125, 0.225 },
			{ y - 0.06, 0.275 },
			{ y + 0.04, 0.28 },
			{ y + 0.105, 0.235 },
			{ y + 0.11, 0.18 },
		}, {
			sides = 24,
			bottom = false,
			top = false,
			crisp = 80,
			colour = c.second,
			lift = function(degrees, row)
				return if row <= 3
					then -0.055 * lump(degrees) ^ 1.5
					elseif row >= 5 then 0.012 * lump(degrees + 40)
					else 0
			end,
		})
		w:Put(ring, {
			name = "cuff",
			on = "arm",
			bind = "limb",
			line = 0.022,
			tones = {
				tint = Lay.tinted(w),
				drawn = Lay.own(w, "arm", function(x: number, h: number, z: number): number
					return y - 0.075 - 0.05 * lump(math.deg(math.atan2(x, -z))) ^ 1.5 + 0.03 * (x + z) - h
				end),
			},
		})
	end,
}
