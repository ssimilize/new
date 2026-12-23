--!native
-- Two golden stars, and a sunset in each of them.
local Build = script.Parent.Parent.Parent.Build
local Painted = require(Build.Painted)
local Specs = require(Build.Specs)

return {
	id = "starshades",
	slot = "glasses",
	name = "Sunset Stars",
	tier = 3,
	channels = { "metal", "accent" },
	make = function(w)
		Painted(w)
		local mix = w.Colour.mix
		local gold = w.colours.metal
		local dusk, sun = 0x5A2AA8, 0xFF9A3C
		local rose = mix(w.colours.accent, 0xFF4F8C, 0.5)
		-- A plump star: its hollows are not deep, so that it covers the whole eye.
		local star = {}
		for i = 0, 19 do
			local a = i / 20 * 2 * math.pi
			local near = math.abs((i / 2) % 2 - 1) -- 1 at a point, 0 in a hollow
			local far = 0.32 + 0.22 * near ^ 1.2
			star[i + 1] = { math.sin(a) * far, math.cos(a) * far }
		end
		Specs.make(w, {
			outline = star,
			at = { 0.52, -0.14 },
			wide = 0.075,
			deep = 0.12,
			lift = 0.14,
			frame = gold,
			side = mix(gold, 0xB8640C, 0.6),
			gloss = { 96, 160 },
			glossy = 0xFFF6C8,
			glass = function(_, v)
				local t = math.clamp((v + 0.34) / 0.66, 0, 1)
				return if t < 0.5 then mix(sun, rose, t * 2) else mix(rose, dusk, t * 2 - 1)
			end,
			shapes = {
				{ field = Specs.bars({ { -0.13, 0.045 }, { -0.01, 0.016 } }), colour = 0xFFE6F0 },
			},
			bridge = { v = 0.04, wide = 0.05, rise = 0.03 },
			arms = { v = 0.15, wide = 0.045 },
		})
	end,
}
