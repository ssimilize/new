--!native
--[[
	Come Here, You: the scarf of Mister Hold, knitted by himself on needles that were far too large, so every stitch is as thick as a finger.
	Its ends are pockets for cold hands, and on the long one he has sewn a heart, a little crooked, so that nobody has to look for it.
	Won from Mister Hold, the first champion of Plush Hills (systems/folk Cast: hold), who wears the same one.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Plush = require(Build.Plush)
local Scarf = require(Build.Scarf)
local Small = require(Systems.HeroHair.Build.Small)
local abs, sin, cos, rad, floor, max, sqrt =
	math.abs, math.sin, math.cos, math.rad, math.floor, math.max, math.sqrt

return {
	id = "comehereyou",
	slot = "neck",
	name = "Come Here, You",
	tier = 3,
	channels = {},
	make = function(w)
		local far, mix = w.far, w.Colour.mix
		local wool, deep, light = 0x4FB7B0, 0x2F8D92, 0x8FE0D6
		local cream, rose = 0xFFF6E0, 0xFF6E93
		local s = Scarf.new(w, { stiff = 0.2, damp = 0.45, heavy = 0.7, wind = 1.05 })
		-- One stitch: two drops that lean towards each other. p along the way, q across, both in stitches.
		local function stitch(p: number, q: number): number
			local a, b = p % 1 - 0.5, q % 1 - 0.5
			return 0.1 - abs(a - abs(b) * 0.9 + 0.2)
		end
		s:Roll({
			cloth = wool,
			deep = deep,
			folds = false,
			wave = function(degrees, row, index)
				return 0.035 * abs(sin(rad(degrees * 9 + row * 90 + index * 40)))
			end,
			paint = {
				{
					function(a, v, _, _, _, index)
						return stitch(a / 13 + index * 0.3, v / 46) * 0.12
					end,
					deep,
				},
				{
					function(a, v)
						-- One round of cream, as thick as a thumb.
						return if v < 22 or v > 62 then -1 else 0.08 - abs(v - 42) * 0.004 + 0 * a
					end,
					function(_, _, _, _, _, _, colour)
						return if colour == deep then mix(cream, wool, 0.45) else cream
					end,
				},
			},
		})
		for n = 1, 2 do
			local wide = if n == 1 then 0.56 else 0.48
			local size = s.long[n]
			s:Tail(n, {
				cloth = wool,
				deep = deep,
				wide = function(u)
					-- Knitted, so it has a waist between two rows; the pocket at its end is broader.
					return wide
						* (1 + 0.035 * sin(u * size / 0.13 * math.pi) + 0.12 * w.Bind.soft(0.72, 0.8, u))
				end,
				thick = if far then 0.05 else 0.075,
				folds = false,
				cells = if far
					then nil
					else { { 0, 0.09, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.76, 0.82, 0.92, 1 }, 3 },
				paint = {
					{
						function(e, d)
							return stitch(e / 0.125, d / 0.125 + 0.5) * 0.12
						end,
						deep,
					},
					{
						-- The pocket: cream, with its opening towards her neck.
						function(e)
							return 0.4 - e
						end,
						function(_, _, _, _, _, _, colour)
							return if colour == deep then mix(cream, wool, 0.42) else cream
						end,
						true,
					},
					{
						function(e)
							return 0.016 - abs(e - 0.4)
						end,
						deep,
					},
					{
						-- A band of wool along the end of the pocket.
						function(e)
							return 0.035 - abs(e - 0.11)
						end,
						wool,
						true,
					},
				},
			})
			-- Wool balls instead of a fringe: three at the long end, two at the short one.
			for i = 1, if n == 1 then 3 else 2 do
				local many = if n == 1 then 3 else 2
				local across = ((i - 0.5) / many - 0.5) * wide * 1.05
				s:Put(
					Small.bead(w, 0.088, if i == 2 and n == 1 then rose else light, { sides = 6, rows = 3 }),
					"pompom",
					n,
					0.995,
					{
						finish = "matt",
						far = true,
						line = 0.024,
						turn = CFrame.new(-0.07, across, 0),
					}
				)
			end
		end

		-- ── The heart: a cushion with a real seam, sewn on askew. One sees it from behind, where he would hold her ──
		local outline = Small.smooth({
			{ 0, 0.105 },
			{ 0.07, 0.19 },
			{ 0.17, 0.19 },
			{ 0.225, 0.1 },
			{ 0.18, -0.04 },
			{ 0.02, -0.21 },
			{ 0, -0.225, true },
			{ -0.02, -0.21 },
			{ -0.18, -0.04 },
			{ -0.225, 0.1 },
			{ -0.17, 0.19 },
			{ -0.07, 0.19 },
		}, if far then 1 else 2)
		local heart = Small.plate(w, outline, {
			front = function(q)
				return -0.085 * sqrt(max(1 - q * q, 0))
			end,
			back = function(q)
				return 0.085 * sqrt(max(1 - q * q, 0))
			end,
			rings = if far then 2 else 3,
			middle = { 0, -0.01 },
			colour = rose,
		})
		if not far then
			w.Cut.split(heart, function(x, y, z)
				-- A light on each side, as satin has it.
				local u, v = abs(x) - 0.12, y - 0.1
				return 0.034 - sqrt(u * u * 0.6 + v * v * 1.7) + 0 * z
			end, mix(rose, 0xFFFFFF, 0.55))
		end
		s:Put(heart, "heart", 1, 0.5, {
			finish = "satin",
			far = true,
			line = 0.03,
			tones = { tint = Plush.tone },
			-- (The sheet lies along X; the heart stands upright beside a scarf that flies.)
			turn = CFrame.new(0, 0.0, 0) * CFrame.Angles(0, 0, rad(-14)) * CFrame.Angles(0, 0, 0),
		})
		if not far then
			-- Six stitches hold it, none as long as the other.
			local sewn = w.Shape.new()
			for i = 0, 5 do
				local p = outline[floor((i + 0.3) / 6 * #outline) + 1]
				local a = math.atan2(p[1], p[2])
				local long = 0.09 + 0.025 * sin(i * 2.7)
				for _, side in { 1, -1 } do
					sewn:Add(
						w.Loft.make({ { -long / 2, 0.019 }, { long / 2, 0.019 } }, {
							sides = 3,
							crisp = 60,
							colour = cream,
						}),
						CFrame.new(p[1] * 1.03, p[2] * 1.03, side * 0.045)
							* CFrame.Angles(0, 0, -a + rad(12 * cos(i * 1.7)))
					)
				end
			end
			s:Put(sewn, "stitch", 1, 0.5, {
				finish = "matt",
				line = false,
				turn = CFrame.Angles(0, 0, rad(-14)),
			})
		end
	end,
}
