--!native
--[[
	Not My Shadow: the scarf of her first eclipse. It is so dark that it has no folds, only a rim of light, as the sun has behind the moon.
	Its long end has come loose from somebody else: it has two eyes, and looks round at whoever follows her.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Scarf = require(Build.Scarf)
local Small = require(Systems.HeroHair.Build.Small)
local abs, sin, cos, max, rad = math.abs, math.sin, math.cos, math.max, math.rad

return {
	id = "shadowscarf",
	slot = "neck",
	name = "Not My Shadow",
	tier = 4,
	channels = {},
	make = function(w)
		local ink = w.ink
		local dark, dusk, light = 0x241C3A, 0x3C2F63, 0xB36BFF
		w.ink = light -- its line is the light behind it
		local s = Scarf.new(w, { stiff = 0.12, damp = 0.5, wind = 1.35, heavy = 0.3 })
		s:Roll({
			cloth = dark,
			deep = 0x171128,
			folds = false,
			paint = {
				{
					function(a, v)
						local t = (a % 60 - 30) / 30
						return 0.034 * (1 - t * t) - abs(v - 26 - 16 * t) * 0.0028
					end,
					dusk,
				},
			},
		})
		for n = 1, 2 do
			-- It frays into smoke: tongues of different length, each curling a little.
			local us = if w.far then nil else { 0, 0.14, 0.3, 0.46, 0.6, 0.72, 0.86, 1 }
			local tongues = if n == 1
				then { -0.1, 0.42, -0.02, 0.6, 0.05, 0.36, -0.14 }
				else { 0.3, -0.05, 0.46, 0, 0.24 }
			s:Tail(n, {
				cloth = dark,
				deep = 0x171128,
				wide = function(u)
					return (if n == 1 then 0.5 else 0.42)
						* (1 + 0.12 * sin(u * 17 + n) - 0.25 * max(0, u - 0.8) * 5 * 0.4)
				end,
				at = function(u, v)
					local k = max(0, (u - 0.7) / 0.3) ^ 1.5
					local i = v * (#tongues - 1) + 1
					local p, q = tongues[math.floor(i)], tongues[math.min(math.floor(i) + 1, #tongues)]
					return (p + (q - p) * (i % 1)) * k * (if w.far then 0.4 else 1), 0.05 * k * sin(v * 9 + n)
				end,
				cells = us and { us, #tongues - 1 },
				folds = false,
				paint = {
					{
						function(e, d, u)
							local at = 0.1 * sin(u * 8 + n)
							return if u < 0.2 or e < 0.55
								then -1
								else 0.03 * sin((u - 0.2) * 4) - abs(d - at) * 0.8
						end,
						dusk,
					},
				},
			})
		end
		-- The one who lives in it. (A thing of its own, so that it shines at night.)
		if not w.far then
			for side = -1, 1, 2 do
				local outline = {}
				for i = 0, 8 do
					local a = rad(i * 40)
					-- Round below, cut off askew above: not angry, only woken up.
					local y = cos(a) * 0.088
					local x = sin(a) * 0.066
					outline[i + 1] = { x, math.min(y, 0.035 - side * x * 0.5) }
				end
				s:Put(
					Small.slab(
						w,
						outline,
						{ thick = 0.075, rim = 0.35, side = light, border = 0xE6C8FF, face = 0xFFFFFF }
					),
					"eye",
					1,
					0.7,
					{ turn = CFrame.new(side * 0.1, 0.05, 0), finish = "glow", line = false }
				)
			end
		end
		s:Pin("shadow")
		w.ink = ink
		local _ = abs
	end,
}
