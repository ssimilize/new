--!native
--[[
	White Belt: a wide cream belt over the jacket and under the open coat, a square silver buckle, its loose end hanging at her left.
	Only front and sides are there: the coat hides the rest. Measures: build/tailor/moonpatrol/SKETCH.md.
]]
local Haori = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Haori)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)

local INK = 0.034

return {
	id = "whitebelt",
	slot = "neck",
	name = "White Belt",
	set = "moonpatrol",
	tier = 2,
	channels = { "accent", "metal" },
	make = function(w)
		local Cut, Loft, mix = w.Cut, w.Loft, w.Colour.mix
		local abs, max = math.abs, math.max
		local c = w.colours
		local cream = mix(c.accent, 0xFFFFFF, 0.7)
		local belt = Loft.make({
			{ 1.9, 0.44, 0.4, 0.38 },
			{ 1.905, 0.465, 0.432, 0.4 },
			{ 2.115, 0.462, 0.437, 0.4 },
			{ 2.12, 0.43, 0.405, 0.38 },
		}, {
			sides = if w.far then 6 else 14,
			from = -86,
			to = 86,
			bottom = false,
			top = false,
			crisp = 50,
			colour = cream,
		})
		if not w.far then
			-- Two seams, and the line round the buckle.
			Cut.split(belt, function(_, y)
				return 0.0045 - abs(abs(y - 2.01) - 0.078)
			end, mix(cream, w.ink, 0.4))
			Cut.split(belt, function(x, y)
				return 0.112 - max(abs(x), abs(y - 2.01))
			end, w.ink)
		end
		w:Put(belt, {
			name = "belt",
			bind = Torso.bind(w),
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return max(1.945 - y, abs(x + 0.02) - 0.215)
				end,
			},
		})
		-- The buckle: a square frame, its bar and the cloth of the belt in it.
		local buckle = Loft.make({
			{ 0.41, 0.088, 0.088, 0.088, 0, 0, 7 },
			{ 0.455, 0.088, 0.088, 0.088, 0, 0, 7 },
			{ 0.468, 0.076, 0.076, 0.076, 0, 0, 7 },
		}, { sides = if w.far then 4 else 16, bottom = false, crisp = 50, colour = c.metal })
		local square = w.Shape.new():Add(buckle, CFrame.new(0, 2.01, 0) * CFrame.Angles(math.rad(-90), 0, 0))
		if not w.far then
			Cut.split(square, function(x, y)
				return 0.05 - max(abs(x), abs(y - 2.01))
			end, w.ink)
			Cut.split(square, function(x, y)
				return 0.037 - max(abs(x), abs(y - 2.01))
			end, Lay.tone(cream))
			Cut.split(square, function(x, y)
				return 0.013 - max(abs(y - 2.01), abs(x + 0.02) - 0.045)
			end, c.metal)
		end
		w:Put(square, {
			name = "buckle",
			bind = Torso.bind(w),
			line = false,
			far = true,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return max(-x - 0.055, 1.952 - y)
				end,
			},
		})
		-- The loose end, over the trousers.
		local tail = Loft.make({
			{ 1.655, 0.03, 0.012, 0.012, -0.172, -0.51, 6 },
			{ 1.69, 0.052, 0.013, 0.013, -0.17, -0.507, 6 },
			{ 1.8, 0.052, 0.013, 0.013, -0.163, -0.493, 6 },
			{ 1.92, 0.05, 0.013, 0.013, -0.152, -0.45, 6 },
			{ 1.97, 0.048, 0.013, 0.013, -0.148, -0.425, 6 },
		}, { sides = if w.far then 4 else 8, crisp = 50, colour = cream })
		w:Put(tail, {
			name = "end",
			bind = Haori.hang(w),
			line = 0.03,
			far = false,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return max(y - 1.885, -x - 0.2)
				end,
			},
		})
	end,
}
