--!native
--[[
	Hoard Wings: a dragon's wings, black arms with a cream claw, crimson skin. Half open while she stands, as if she had to
	look bigger than she is; now and then she shakes them out. In the flight they open finger by finger and beat slow and deep.
]]
local Build = script.Parent.Parent.Parent.Build
local Skinwing = require(Build.Skinwing)
local Tint = require(Build.Tint)

local V = Vector3.new

local WRIST = V(1.32, 3.44, 1.02)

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
			arm = { V(0.42, 2.72, 0.6), V(0.82, 2.78, 0.88), V(1.12, 3.06, 1.0), WRIST },
			armWide = { 0.19, 0.17, 0.15, 0.18 },
			fingers = {
				{
					path = {
						WRIST,
						V(1.78, 3.32, 1.3),
						V(2.17, 2.86, 1.62),
						V(2.38, 2.26, 1.86),
						V(2.4, 1.6, 1.94),
					},
					wide = { 0.15, 0.13, 0.11, 0.08, 0 },
					fly = 50,
					shut = 42,
				},
				{
					path = { WRIST, V(1.52, 2.96, 1.16), V(1.64, 2.42, 1.26), V(1.6, 1.82, 1.27) },
					wide = { 0.13, 0.1, 0.08, 0 },
					fly = 30,
					shut = 18,
				},
			},
			side = { V(0.42, 2.72, 0.6), V(0.44, 2.3, 0.68), V(0.5, 1.9, 0.72) },
			hook = { V(1.36, 3.48, 1.02), V(1.29, 3.68, 1.02), V(1.14, 3.8, 1.0), V(1.0, 3.82, 0.98) },
			-- Bones one cannot tell from the skin (black on black) take the colour of the claw.
			bone = if math.abs(Tint.bright(c.main) - Tint.bright(c.second)) < 0.12 then c.accent else c.main,
			skin = c.second,
			claw = c.accent,
		})
	end,
}
