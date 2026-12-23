--!native
-- Wind Bands: white cloth wound around the forearms, a pine ring at the wrist.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.034

return {
	id = "windbands",
	slot = "gloves",
	name = "Wind Bands",
	set = "paperwind",
	tier = 1,
	channels = { "main", "second" },
	make = function(w)
		local c = w.colours
		local y = -w.M.upper - w.M.fore + 0.02 -- the end of the ring
		local white, ink = c.main, w.ink
		local band = w.Loft.make({
			{ y - 0.03, 0.17 },
			{ y - 0.03, 0.196 },
			{ y + 0.03, 0.208 },
			{ y + 0.12, 0.21 },
			{ y + 0.14, 0.234 },
			{ y + 0.26, 0.25 },
			{ y + 0.42, 0.254 },
			{ y + 0.58, 0.248 },
			{ y + 0.645, 0.243 },
			{ y + 0.65, 0.242 },
			{ y + 0.685, 0.24 },
		}, {
			sides = 26,
			bottom = false,
			top = false,
			crisp = 70,
			colour = {
				c.second,
				c.second,
				c.second,
				ink,
				white,
				white,
				white,
				white,
				white,
				ink,
			},
		})
		if not w.far then
			local thin = w.Colour.mix(ink, white, 0.15)
			for i = 0, 3 do
				w.Cut.line(band, function(x, h, z)
					return h - y - 0.24 - i * 0.105 - 0.028 * math.sin(math.atan2(x, -z) + i * 1.9)
				end, 0.017, thin)
			end
		end
		w:Put(band, {
			name = "band",
			on = "arm",
			bind = "limb",
			line = INK,
			far = false, -- (without its line)
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x: number, _: number, z: number): number
					return -x * 0.8 + z * 0.3 - 0.13
				end),
			},
		})
	end,
}
