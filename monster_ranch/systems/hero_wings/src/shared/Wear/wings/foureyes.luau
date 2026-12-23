--!native
--[[
	Wide Awake: on each wing sits an eye as large as her own, with a lid of a darker colour and a light in it. While she rests
	and the wings go slowly to and fro, they seem to blink.
]]
local Butterfly = require(script.Parent.Parent.Parent.Build.Butterfly)

local EYES = { { 1.72, -0.2, 0.46 }, { 1.24, 0.06, 0.37 } }

return {
	id = "foureyes",
	slot = "wings",
	name = "Wide Awake",
	tier = 3,
	channels = { "main", "accent", "second", "glow" },
	make = function(w)
		local c, mix, soft = w.colours, w.Shape.Colour.mix, w.Bind.soft
		local dark = 0x1C1430
		local function ring(size: number, dx: number?, dy: number?): any
			return function(a, b, _, which)
				local eye = EYES[which]
				local r = eye[3]
				return r * size
					- math.sqrt((a - eye[1] - (dx or 0) * r) ^ 2 + (b - eye[2] - (dy or 0) * r) ^ 2)
			end
		end
		Butterfly.put(w, {
			name = "foureyes",
			colour = function(a, b)
				return mix(c.main, mix(c.main, c.accent, 0.55), soft(0.4, 2.2, a - b * 0.3))
			end,
			marks = {
				{
					function(a, _, rim)
						return 0.1 + 0.035 * math.cos(a * 16) - rim
					end,
					c.accent,
				},
				{
					function(a, b, rim, which)
						return math.min(Butterfly.veins(a, b, which, 0.014), rim - 0.12)
					end,
					w.Cut.shade(c.main, 1),
				},
				{ ring(1.16), w.Cut.shade(c.main, 1) },
				{ ring(1), c.second },
				{ ring(0.76, 0.06, 0.03), c.glow },
				{ ring(0.44, 0.08, 0.03), dark },
				{ ring(0.17, 0.26, 0.24), 0xFFFFFF },
				{
					-- The lid: it hangs a little over each eye.
					function(a, b, rim, which)
						local eye = EYES[which]
						return math.min(
							ring(1.02)(a, b, rim, which),
							b - eye[2] - eye[3] * 0.5 + (a - eye[1]) * 0.22
						)
					end,
					mix(c.main, c.accent, 0.55),
				},
			},
		})
	end,
}
