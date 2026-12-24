--!native
-- Heavy Promise: broad golden bracers from the wrist to the elbow, her own hands below them.
-- All places are read off the sheet (tools/cells.py laurel grid 3.4 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.034

return {
	id = "heavypromise",
	slot = "gloves",
	name = "Heavy Promise",
	set = "laurel",
	tier = 2,
	channels = { "metal", "glow" },
	make = function(w)
		local c, mix = w.colours, w.Colour.mix
		local gold = c.metal
		local light, deep = mix(gold, c.glow, 0.75), mix(gold, 0xB05A00, 0.42)
		local bracer = w.Loft.make({
			{ -1.1, 0.172 },
			{ -1.155, 0.178 },
			{ -1.155, 0.198 },
			{ -1.13, 0.2 },
			{ -1.127, 0.204 },
			{ -0.93, 0.213 },
			{ -0.765, 0.228 },
			{ -0.735, 0.224 },
			{ -0.75, 0.2 },
		}, {
			sides = if w.far then 8 else 14,
			bottom = false,
			top = false,
			crisp = 60,
			colour = { w.ink, w.ink, w.ink, gold, gold, gold, light, deep },
		})
		-- One broad light down its front and its back, a deeper side towards the body: hammered gold, not a tube.
		local function around(x: number, z: number): number
			return math.deg(math.atan2(math.abs(z), x)) -- 0 = away from the body
		end
		w.Cut.split(bracer, function(x, y, z)
			return math.min(0.205 * math.rad(around(x, z) - 118), y + 1.105)
		end, deep)
		w.Cut.split(bracer, function(x, y, z)
			return math.min(0.2 * math.rad(13 - math.abs(around(x, z) - 62)), y + 1.09, -0.78 - y)
		end, light)
		w:Put(bracer, {
			name = "bracer",
			on = "arm",
			bind = "limb",
			line = INK,
			far = true,
			tones = false,
		})
		-- Where her arm comes out of it.
		Lay.seam(w, { -0.755, 0.203, 0.203, 0.203, 0, 0, 0.05 }, { on = "arm", bind = "limb", sides = 12 })
		w:Cover(
			w.Field.pair(
				w.Field.put(
					w.Field.rod({ 0, -0.92, 0 }, { 0, -0.95, 0 }, 0.215, 0.2),
					w.Figure.bind("rightshoulder")
				)
			)
		)
	end,
}
