--!native
--[[
	Hoard Wings: a dragon's wings, black arms with a cream claw, crimson skin. Half open while she stands, as if she had to
	look bigger than she is; now and then she shakes them out. In the flight they open finger by finger and beat slow and deep.
]]
local Build = script.Parent.Parent.Parent.Build
local Skinwing = require(Build.Skinwing)
local Tint = require(Build.Tint)

local V = Vector3.new

local WRIST = V(1.56, 3.56, 1.08)

return {
	id = "dragonwings",
	slot = "wings",
	name = "Hoard Wings",
	set = "dragonlord",
	tier = 5,
	channels = { "main", "second", "accent" },
	make = function(w)
		local c = w.colours
		Skinwing.put(w, {
			name = "dragon",
			arm = { V(0.42, 2.72, 0.6), V(0.86, 2.74, 0.88), V(1.28, 3.06, 1.02), WRIST },
			armWide = { 0.19, 0.17, 0.15, 0.18 },
			fingers = {
				{
					path = {
						WRIST,
						V(2.02, 3.4, 1.38),
						V(2.4, 2.9, 1.74),
						V(2.6, 2.26, 1.98),
						V(2.62, 1.6, 2.06),
					},
					wide = { 0.15, 0.13, 0.11, 0.08, 0 },
					fly = 50,
					shut = 42,
				},
				{
					path = { WRIST, V(1.72, 3.02, 1.24), V(1.8, 2.44, 1.36), V(1.72, 1.82, 1.36) },
					wide = { 0.13, 0.1, 0.08, 0 },
					fly = 30,
					shut = 18,
				},
			},
			side = { V(0.42, 2.72, 0.6), V(0.44, 2.3, 0.68), V(0.5, 1.9, 0.72) },
			hook = { V(1.6, 3.6, 1.08), V(1.57, 3.86, 1.08), V(1.42, 4.06, 1.06), V(1.2, 4.12, 1.04) },
			hookWide = { 0.19, 0.175, 0.11, 0 },
			-- Bones one cannot tell from the skin (black on black) take the colour of the claw.
			bone = if math.abs(Tint.bright(c.main) - Tint.bright(c.second)) < 0.12 then c.accent else c.main,
			skin = c.second,
			claw = c.accent,
		})
	end,
}
