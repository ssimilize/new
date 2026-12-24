--!native
--[[
	Hoard Wings: a dragon's wings, black arms with a cream claw, crimson skin. Half open while she stands, as if she had to
	look bigger than she is; now and then she shakes them out. In the flight they open finger by finger and beat slow and deep.
]]
local Build = script.Parent.Parent.Parent.Build
local Skinwing = require(Build.Skinwing)
local Tint = require(Build.Tint)

local V = Vector3.new

local WRIST = V(1.38, 3.46, 1.02)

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
			arm = { V(0.42, 2.72, 0.6), V(0.82, 2.82, 0.86), V(1.15, 3.08, 0.98), WRIST },
			armWide = { 0.14, 0.12, 0.105, 0.125 },
			fingers = {
				{
					path = {
						WRIST,
						V(1.9, 3.35, 1.26),
						V(2.28, 2.84, 1.5),
						V(2.49, 2.18, 1.68),
						V(2.53, 1.48, 1.76),
					},
					wide = { 0.105, 0.085, 0.07, 0.05, 0 },
					fly = 50,
					shut = 42,
				},
				{
					path = { WRIST, V(1.62, 3.0, 1.16), V(1.76, 2.42, 1.26), V(1.74, 1.76, 1.28) },
					wide = { 0.09, 0.07, 0.055, 0 },
					fly = 30,
					shut = 18,
				},
			},
			side = { V(0.42, 2.72, 0.6), V(0.52, 2.38, 0.68), V(0.7, 2.02, 0.74) },
			scallop = 0.3,
			hook = { V(1.4, 3.5, 1.02), V(1.36, 3.66, 1.02), V(1.24, 3.78, 1.0), V(1.06, 3.82, 0.98) },
			hookWide = { 0.14, 0.13, 0.08, 0 },
			-- Bones one cannot tell from the skin (black on black) take the colour of the claw.
			bone = if math.abs(Tint.bright(c.main) - Tint.bright(c.second)) < 0.12 then c.accent else c.main,
			skin = c.second,
			claw = c.accent,
		})
	end,
}
