--!native
--[[
	Night Shift: the wings of a bat, small, pointed and a little torn, with thumbs. They are never quite still; in the flight
	they flutter twice as often as others.
]]
local Build = script.Parent.Parent.Parent.Build
local Skinwing = require(Build.Skinwing)
local Tint = require(Build.Tint)

local V = Vector3.new

local WRIST = V(1.42, 3.72, 1.04)

return {
	id = "nightshift",
	slot = "wings",
	name = "Night Shift",
	tier = 2,
	channels = { "main", "accent", "tip" },
	make = function(w)
		local c, mix = w.colours, w.Shape.Colour.mix
		local dark = if Tint.bright(c.main) > 0.3 then mix(w.Cut.shade(c.main, 1), 0x241433, 0.75) else c.main
		local skin = mix(c.accent, dark, 0.28)
		Skinwing.put(w, {
			name = "bat",
			arm = { V(0.4, 2.8, 0.6), V(0.72, 3.0, 0.84), V(1.08, 3.4, 0.98), WRIST },
			armWide = { 0.12, 0.105, 0.1, 0.11 },
			fingers = {
				{
					path = { WRIST, V(1.98, 3.86, 1.32), V(2.48, 3.62, 1.6), V(2.86, 3.02, 1.8) },
					wide = { 0.09, 0.075, 0.06, 0 },
					fly = 26,
					shut = 40,
				},
				{
					path = { WRIST, V(1.86, 3.4, 1.22), V(2.12, 2.86, 1.4), V(2.14, 2.24, 1.48) },
					wide = { 0.085, 0.07, 0.055, 0 },
					fly = 22,
					shut = 26,
				},
				{
					path = { WRIST, V(1.46, 3.12, 1.08), V(1.44, 2.56, 1.12), V(1.3, 1.98, 1.1) },
					wide = { 0.08, 0.065, 0.05, 0 },
					fly = 12,
					shut = 8,
				},
			},
			side = { V(0.4, 2.8, 0.6), V(0.44, 2.4, 0.68), V(0.5, 2.0, 0.72) },
			scallop = 0.3,
			hook = { V(1.42, 3.76, 1.04), V(1.42, 3.94, 1.04), V(1.32, 4.08, 1.03), V(1.18, 4.12, 1.02) },
			hookWide = { 0.09, 0.075, 0.05, 0 },
			bone = dark,
			skin = skin,
			shade = mix(skin, 0x1A0A24, 0.42),
			claw = c.tip,
			move = { beat = 38, arm = 4, cup = 20, rest = 1.7, long = 0.25 },
		})
	end,
}
