--!native
-- Cuddle Mitts: two big round paws with cream pads. Good for hugs, no use for buttons.
-- The paw is her whole hand: that of the kit is left out.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.036

return {
	id = "cuddlemitts",
	slot = "gloves",
	name = "Cuddle Mitts",
	set = "stitches",
	tier = 2,
	channels = { "main", "glow" },
	make = function(w, look)
		local c = w.colours
		local thread = w.Colour.mix(c.glow, 0xFFFFFF, 0.78)
		local rows = {}
		local RINGS = if w.far then 5 else 9
		for i = 0, RINGS do
			local a = -math.pi / 2 + math.pi * (0.03 + 0.87 * i / RINGS)
			local wide = math.cos(a)
			rows[i + 1] = { -1.37 + 0.4 * math.sin(a), 0.3 * wide, 0.44 * wide, 0.44 * wide, 0.01 }
		end
		local paw =
			w.Loft.make(rows, { sides = if w.far then 9 else 18, top = false, crisp = 100, colour = c.main })
		-- The pads look outwards and to the front.
		local PADS = {
			{ 0.01, -1.45, 0.17, 0.17 },
			{ -0.17, -1.22, 0.06, 0.066 },
			{ 0, -1.155, 0.058, 0.066 },
			{ 0.17, -1.22, 0.056, 0.06 },
		}
		Lay.on(w, paw, function(x, y, z)
			if x * 0.53 - z * 0.85 < 0 then
				return -0.3
			end
			local u, best = x * 0.85 + z * 0.53, -0.3
			for _, o in PADS do
				best =
					math.max(best, (1 - math.sqrt(((u - o[1]) / o[3]) ^ 2 + ((y - o[2]) / o[4]) ^ 2)) * o[3])
			end
			return best
		end, thread, 0.022)
		w:Put(paw, {
			name = "paw",
			on = "arm",
			bind = "limb",
			line = INK,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y, z)
					return math.max(-1.55 + 0.25 * z * z - y + 0.12 * x, -x - 0.17, y + 1.07)
				end),
			},
		})
		w:Cover(
			w.Field.pair(
				w.Field.put(
					w.Field.column(
						{ { -1.85, 0.36, 0.48, 0.48, 0.01 }, { -1.0, 0.3, 0.42, 0.42, 0.01 } },
						0.02
					),
					w.Figure.bind("rightshoulder")
				)
			)
		)
		look.body = look.body or {}
		look.body.gloves = true -- last: a pair that failed leaves her hands
	end,
}
