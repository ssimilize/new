--!native
--[[
	Kiln Heart: a dragon that has a stove inside. The skin glows from the bones to the hem in bands, dark, red, gold, and the
	hem burns. The claw is as large as her hand.
]]
local Build = script.Parent.Parent.Parent.Build
local Skinwing = require(Build.Skinwing)
local Tint = require(Build.Tint)

local V = Vector3.new

local WRIST = V(1.5, 3.7, 1.06)

return {
	id = "kilnheart",
	slot = "wings",
	name = "Kiln Heart",
	tier = 4,
	channels = { "main", "accent", "glow", "metal" },
	make = function(w)
		local c, mix = w.colours, w.Shape.Colour.mix
		local bone = if Tint.bright(c.main) > 0.35 then mix(w.Cut.shade(c.main, 1), 0x2A1030, 0.7) else c.main
		local deep = mix(bone, c.accent, 0.42)
		Skinwing.put(w, {
			name = "kiln",
			arm = { V(0.42, 2.72, 0.6), V(0.84, 2.84, 0.88), V(1.22, 3.2, 1.0), WRIST },
			armWide = { 0.18, 0.15, 0.13, 0.16 },
			fingers = {
				{
					path = {
						WRIST,
						V(2.08, 3.74, 1.4),
						V(2.62, 3.36, 1.76),
						V(2.96, 2.72, 2.02),
						V(3.04, 1.98, 2.12),
					},
					wide = { 0.13, 0.11, 0.09, 0.065, 0 },
					fly = 34,
					shut = 46,
				},
				{
					path = { WRIST, V(1.92, 3.28, 1.26), V(2.2, 2.62, 1.48), V(2.26, 1.86, 1.56) },
					wide = { 0.115, 0.09, 0.07, 0 },
					fly = 26,
					shut = 30,
				},
				{
					path = { WRIST, V(1.52, 3.04, 1.1), V(1.52, 2.42, 1.14), V(1.42, 1.72, 1.12) },
					wide = { 0.11, 0.085, 0.065, 0 },
					fly = 14,
					shut = 10,
				},
			},
			side = { V(0.42, 2.72, 0.6), V(0.46, 2.3, 0.68), V(0.52, 1.86, 0.72) },
			hook = { V(1.52, 3.74, 1.06), V(1.5, 4.0, 1.06), V(1.36, 4.2, 1.04), V(1.14, 4.26, 1.02) },
			hookWide = { 0.17, 0.15, 0.095, 0 },
			scallop = 0.26,
			bone = bone,
			skinCells = { 0, 0.3, 0.55, 0.57, 0.77, 0.79, 0.9, 0.92, 1 },
			skin = function(u: number): number
				return if u < 0.56
					then mix(deep, c.accent, 0.35 * u)
					elseif u < 0.78 then c.accent
					elseif u < 0.91 then mix(c.accent, c.glow, 0.62)
					else mix(c.glow, 0xFFF2C0, 0.45)
			end,
			depth = 0.55,
			claw = mix(c.metal, c.glow, 0.25),
			move = { beat = 30, arm = 8 },
		})
	end,
}
