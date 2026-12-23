--!native
-- Wind Bands: white cloth wound around the forearms, a pine ring at the wrist.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

return {
	id = "windbands",
	slot = "gloves",
	name = "Wind Bands",
	set = "paperwind",
	tier = 1,
	channels = { "main", "second" },
	make = function(w)
		local c = w.colours
		local wrist = -w.M.upper - w.M.fore
		local white = c.main
		local band = w.Loft.make({
			{ wrist - 0.01, 0.17 },
			{ wrist - 0.01, 0.215 },
			{ wrist + 0.09, 0.225 },
			{ wrist + 0.12, 0.245 },
			{ wrist + 0.3, 0.255 },
			{ wrist + 0.47, 0.268 },
			{ wrist + 0.51, 0.255 },
			{ wrist + 0.51, 0.2 },
		}, { sides = 22, bottom = false, top = false, crisp = 60, colour = white })
		local line = w.Colour.mix(w.ink, white, 0.35)
		for i = 0, 2 do
			w.Cut.line(band, function(x, y, z)
				return y - wrist - 0.19 - i * 0.11 - 0.045 * math.sin(math.atan2(x, -z) + i * 1.1)
			end, 0.017, line)
		end
		Lay.on(w, band, function(_, y)
			return wrist + 0.1 - y
		end, c.second)
		w:Put(band, {
			name = "band",
			on = "arm",
			bind = "limb",
			tones = {
				tint = Lay.tinted(w),
				drawn = Lay.own(w, "arm", function(x: number, _: number, z: number): number
					return -x * 0.8 + z * 0.3 - 0.13
				end),
			},
		})
	end,
}
