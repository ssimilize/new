--!native
--[[
	First Frost: a dragon of ice. Pale skin that is white at the hem, bones like frozen branches, and crystals that grow
	from the wrist and from the end of every finger. They chime when she lands.
]]
local Build = script.Parent.Parent.Parent.Build
local Crystal = require(Build.Crystal)
local Skinwing = require(Build.Skinwing)

local V = Vector3.new

local WRIST = V(1.5, 3.62, 1.06)
local ENDS = { V(3.0, 2.3, 2.06), V(2.28, 1.92, 1.54), V(1.4, 1.8, 1.1) }

return {
	id = "firstfrost",
	slot = "wings",
	name = "First Frost",
	tier = 4,
	channels = { "glow", "second", "accent" },
	make = function(w)
		local c, mix = w.colours, w.Shape.Colour.mix
		local ice = mix(c.glow, 0xBFE9FF, 0.55)
		local bone = mix(c.glow, 0x3566B8, 0.62)
		local chains = Skinwing.put(w, {
			name = "frost",
			arm = { V(0.42, 2.72, 0.6), V(0.84, 2.8, 0.88), V(1.22, 3.12, 1.0), WRIST },
			armWide = { 0.16, 0.13, 0.115, 0.13 },
			fingers = {
				{
					path = { WRIST, V(2.1, 3.78, 1.4), V(2.66, 3.5, 1.76), V(2.96, 2.96, 1.98), ENDS[1] },
					wide = { 0.11, 0.09, 0.075, 0.055, 0.03 },
					fly = 30,
					shut = 44,
				},
				{
					path = { WRIST, V(1.94, 3.24, 1.26), V(2.2, 2.6, 1.46), ENDS[2] },
					wide = { 0.1, 0.08, 0.06, 0.03 },
					fly = 24,
					shut = 30,
				},
				{
					path = { WRIST, V(1.52, 3.0, 1.1), V(1.5, 2.44, 1.13), ENDS[3] },
					wide = { 0.095, 0.075, 0.055, 0.03 },
					fly = 12,
					shut = 10,
				},
			},
			side = { V(0.42, 2.72, 0.6), V(0.46, 2.34, 0.68), V(0.5, 1.96, 0.72) },
			scallop = 0.18,
			bone = bone,
			skinCells = { 0, 0.25, 0.5, 0.74, 0.76, 1 },
			skin = function(u: number): number
				return if u < 0.75 then mix(mix(ice, bone, 0.4), ice, u / 0.75) else mix(ice, 0xFFFFFF, 0.8)
			end,
			shade = mix(ice, bone, 0.5),
			depth = 0.6,
			claw = c.second,
			move = { beat = 28, arm = 6, cup = 10 },
		})
		-- The crystals: { foot, way, length, half width, bone }
		local stones = {
			{ WRIST + V(-0.02, 0.0, 0), V(-0.2, 1, -0.05), 0.74, 0.15, 2 },
			{ WRIST + V(0.12, 0.02, 0.05), V(0.5, 1, 0.1), 0.5, 0.115, 2 },
			{ WRIST + V(-0.18, -0.1, -0.05), V(-0.85, 0.7, -0.1), 0.46, 0.11, 2 },
			{ V(0.98, 2.98, 0.94), V(-0.35, 1, 0.1), 0.4, 0.1, 1 },
			{ ENDS[1] + V(0, 0.12, 0), V(0.1, -1, 0.1), 0.52, 0.085, 4 },
			{ ENDS[2] + V(0, 0.12, 0), V(0, -1, 0.05), 0.46, 0.08, 6 },
			{ ENDS[3] + V(0, 0.12, 0), V(-0.05, -1, 0), 0.42, 0.075, 8 },
		}
		for n, one in stones do
			w:Put(
				Crystal.make({
					from = one[1] - one[2].Unit * 0.08,
					to = one[1] + one[2].Unit * one[3],
					wide = one[4],
					sides = if w.far then 4 else 6,
					high = 0.55,
					light = 0xFFFFFF,
					colour = mix(ice, 0xFFFFFF, 0.35),
					dark = mix(ice, bone, 0.5),
				}),
				{
					name = "ice",
					pair = true,
					finish = "night",
					line = 0.026,
					sheet = false,
					far = n < 4,
					bind = function(x, _, _, to)
						to[1], to[2] = chains[if x > 0 then 1 else -1].bones[one[5]], 1
						return 1
					end,
				}
			)
		end
	end,
}
