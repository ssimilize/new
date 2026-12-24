--!native
-- Knob Turners: knitted gloves of dark green wool, up under the sleeves, with a ribbed wrist. Her own hands are in them.
-- All places are read off the sheet (tools/cells.py yellowrooms grid 3.4 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Wallpaper = require(script.Parent.Parent.Parent.Build.Wallpaper)

return {
	id = "knobturners",
	slot = "gloves",
	name = "Knob Turners",
	set = "yellowrooms",
	tier = 1,
	channels = { "metal" },
	make = function(w, look)
		local wool, done = Lay.night(w, Wallpaper.tints(w).knit)
		local cuff = w.Loft.make({
			{ -1.22, 0.166, 0.176, 0.176 },
			{ -1.235, 0.184, 0.2, 0.2 },
			{ -1.2, 0.192, 0.21, 0.21 },
			{ -1.05, 0.186, 0.204, 0.204 },
			{ -0.88, 0.184, 0.2, 0.2 },
		}, {
			sides = if w.far then 8 else 18,
			bottom = false,
			top = false,
			crisp = 70,
			colour = wool,
		})
		if not w.far then
			w.Cut.split(cuff, w.Cut.ribs(18, 0.2, 0.014), w.Colour.mix(wool, w.ink, 0.6))
		end
		w:Put(cuff, {
			name = "cuff",
			on = "arm",
			bind = "limb",
			line = 0.03,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y)
					return math.max(-x - 0.1, y + 1.09)
				end),
			},
		})
		w:Cover(
			w.Field.pair(
				w.Field.put(
					w.Field.rod({ 0, -0.8, 0 }, { 0, -1.1, 0 }, 0.25, 0.23),
					w.Figure.bind("rightshoulder")
				)
			)
		)
		done()
		look.body = look.body or {}
		look.body.glove, look.body.tip = wool, wool
	end,
}
