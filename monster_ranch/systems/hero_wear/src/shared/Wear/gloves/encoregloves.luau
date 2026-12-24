--!native
-- Curtain Call Gloves: white, up over the elbow, smooth as in the opera.
-- All places are read off the sheet (tools/cells.py gemqueen grid 3.4 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

return {
	id = "encoregloves",
	slot = "gloves",
	name = "Curtain Call Gloves",
	set = "gemqueen",
	tier = 2,
	channels = { "second" },
	make = function(w, look)
		local c = w.colours
		local cloth, done = Lay.night(w, c.second)
		local shaft = w.Loft.make({
			{ -1.25, 0.168 },
			{ -1.1, 0.178 },
			{ -0.95, 0.19 },
			{ -0.78, 0.21 },
			{ -0.62, 0.226 },
			{ -0.5, 0.236 },
			{ -0.48, 0.226 },
			{ -0.5, 0.19 },
		}, {
			sides = if w.far then 8 else 16,
			bottom = false,
			top = false,
			crisp = 70,
			colour = cloth,
			-- Its end lies a little higher on the outer side.
			lift = function(degrees, i)
				return if i > 5 then 0.03 * math.sin(math.rad(degrees)) else 0
			end,
		})
		w:Put(shaft, {
			name = "glove",
			on = "arm",
			bind = "limb",
			line = 0.032,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y, z)
					-- The side to her body, and two small creases at the wrist.
					local crease = if x > 0.02
						then 0.012 - math.abs(y + 1.13 + 0.12 * z) - 0.05 * math.abs(z)
						else -1
					return math.max(-x - 0.105, crease)
				end),
			},
		})
		w:Cover(
			w.Field.pair(
				w.Field.put(
					w.Field.rod({ 0, -0.6, 0 }, { 0, -1.12, 0 }, 0.27, 0.24),
					w.Figure.bind("rightshoulder")
				)
			)
		)
		done()
		look.body = look.body or {}
		look.body.glove, look.body.tip = cloth, cloth
	end,
}
