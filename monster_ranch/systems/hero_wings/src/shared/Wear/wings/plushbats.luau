--!native
--[[
	Plush Bats: two small bat wings of violet cloth, stuffed, mended with a piece of rose. The thread of one has come loose,
	so it hangs a little; in the flight it pulls itself together. Measured on the sheet (tools/cells.py stitches grid).
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Egg = require(HeroWear.Build.Egg)
local Lay = require(HeroWear.Build.Lay)
local Skinwing = require(script.Parent.Parent.Parent.Build.Skinwing)

local V = Vector3.new

local WRIST = V(1.1, 3, 0.97)

return {
	id = "plushbats",
	slot = "wings",
	name = "Plush Bats",
	set = "stitches",
	tier = 3,
	channels = { "accent", "main", "glow" },
	make = function(w)
		local c = w.colours
		local rose = c.main
		local patch = w.Cut.poly({
			{ 1.02, 2.88 },
			{ 1.6, 2.9 },
			{ 1.6, 1.6 },
			{ 0.72, 1.9 },
			{ 0.68, 2.3 },
			{ 0.8, 2.7 },
		})
		local chains = Skinwing.put(w, {
			name = "plush",
			arm = { V(0.32, 2.6, 0.62), V(0.62, 2.76, 0.78), V(0.88, 2.93, 0.9), WRIST },
			armWide = { 0.1, 0.095, 0.085, 0.09 },
			fingers = {
				{
					path = { WRIST, V(1.5, 2.95, 1.1), V(1.92, 2.72, 1.24), V(2.2, 2.2, 1.34) },
					wide = { 0.085, 0.07, 0.055, 0.02 },
					fly = 34,
					shut = 30,
				},
				{
					path = { WRIST, V(1.22, 2.66, 1.05), V(1.3, 2.32, 1.1), V(1.34, 1.94, 1.12) },
					wide = { 0.075, 0.055, 0.05, 0.03 },
					fly = 16,
					shut = 12,
				},
			},
			side = { V(0.32, 2.6, 0.62), V(0.42, 2.4, 0.68), V(0.62, 2.12, 0.78) },
			scallop = 0.2,
			dim = 0.2,
			thick = 0.075,
			bone = c.accent,
			skin = c.accent,
			hang = function(side: number): number
				return if side < 0 then 9 else 0
			end,
			paint = function(shape: any, n: number)
				if n == 2 then
					Lay.on(w, shape, function(x, y)
						return patch(x, y)
					end, rose, 0.026)
				end
			end,
			move = { tilt = 52, tiltDive = 76, arm = 12, beat = 36, cup = 10, rest = 1.3, long = 0.25 },
		})
		if w.far then
			return
		end
		-- Two stitches hold the patch to the bone.
		w:Put(
			Egg.make(w, {
				{
					at = V(1.21, 2.62, 1.05),
					r = { 0.105, 0.044, 0.1 },
					turn = CFrame.Angles(0, 0.3, math.rad(-12)),
				},
				{
					at = V(1.29, 2.36, 1.09),
					r = { 0.1, 0.042, 0.1 },
					turn = CFrame.Angles(0, 0.3, math.rad(-4)),
				},
			}, { colour = w.Colour.mix(c.glow, 0xFFFFFF, 0.78), sides = 6, rings = 4 }),
			{
				name = "thread",
				pair = true,
				line = 0.022,
				thin = false,
				tones = false,
				bind = function(x: number, y: number, _: number, to: { number }): number
					local bones = chains[if x > 0 then 1 else -1].bones
					local tip = math.clamp((2.62 - y) / 0.5, 0, 0.5)
					to[1], to[2], to[3], to[4] = bones[5], 1 - tip, bones[6], tip
					return 2
				end,
			}
		)
	end,
}
