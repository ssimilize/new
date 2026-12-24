--!native
-- Golden Hoops: one thick round bracelet on each wrist, a little too large.
local INK = 0.034

return {
	id = "goldenhoops",
	slot = "gloves",
	name = "Golden Hoops",
	set = "sixwings",
	tier = 1,
	channels = { "metal", "glow" },
	make = function(w)
		local c = w.colours
		local gold = c.metal
		local bright = w.Colour.mix(gold, c.glow, 0.4)
		local shine = w.Colour.mix(bright, 0xFFFFFF, 0.6)
		local y = -w.M.upper - w.M.fore + 0.2 -- the middle of it
		local ring = w.Loft.make({
			{ y - 0.07, 0.185 },
			{ y - 0.1, 0.205 },
			{ y - 0.1, 0.23 },
			{ y - 0.07, 0.255 },
			{ y + 0.07, 0.255 },
			{ y + 0.1, 0.23 },
			{ y + 0.1, 0.205 },
			{ y + 0.07, 0.185 },
		}, {
			sides = if w.far then 10 else 18,
			bottom = false,
			top = false,
			crisp = 60,
			colour = bright,
		})
		-- One glint on the outer side, before and behind.
		w.Cut.split(ring, function(x, h, z)
			local a = math.atan2(math.abs(z), x)
			return math.min(0.03 - math.abs(h - y - 0.045), 0.06 - math.abs(a - 0.75) * 0.25)
		end, shine)
		w:Put(ring, {
			name = "bracelet",
			on = "arm",
			bind = "limb",
			line = INK,
			far = true,
			tones = {
				tint = function(colour)
					return if colour == bright then gold else colour
				end,
				drawn = require(script.Parent.Parent.Parent.Build.Lay).own(
					w,
					"arm",
					function(x: number, h: number, _: number): number
						return math.max(y - 0.035 - h, -x - 0.12)
					end
				),
			},
		})
	end,
}
