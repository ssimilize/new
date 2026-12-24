--!native
--[[
	Night Curtain: the scarf of her first northern lights. Round her neck lies the far north, dark and with a few houses in it; behind her
	hang the lights themselves, broad as a door, and one can see through them.
]]
local Build = script.Parent.Parent.Parent.Build
local Scarf = require(Build.Scarf)
local abs, sin, rad, max, min, sqrt = math.abs, math.sin, math.rad, math.max, math.min, math.sqrt

return {
	id = "aurorascarf",
	slot = "neck",
	name = "Night Curtain",
	tier = 5,
	channels = {},
	make = function(w)
		local mix = w.Colour.mix
		local green, violet, rose = 0x4FE8B5, 0xA57CFF, 0xFF8AD6
		local s = Scarf.new(w, { stiff = 0.1, damp = 0.55, heavy = 0.15, wind = 1.4 })
		s:Roll({
			cloth = { 0x1C4A66, 0x12304E },
			crease = 0x0B1B33,
			paint = {
				{
					-- Its light on the snow.
					function(a, v)
						return 0.03 + 0.02 * sin(rad(a * 4)) + 0.014 * sin(rad(a * 9)) - abs(v - 40) * 0.0028
					end,
					green,
				},
				{
					function(a, v)
						return 0.012 + 0.012 * sin(rad(a * 4)) - abs(v - 43) * 0.0028
					end,
					0xD2FFEB,
				},
				{
					-- Stars.
					function(a, v, _, _, _, index)
						local p = ((a + index * 11) % 30 - 15) * 0.0095
						local q = (v + 8 + 26 * sin(math.floor((a + index * 11) / 30) * 4.1)) * 0.0028
						return 0.012 - sqrt(p * p + q * q)
					end,
					0xFFFFFF,
				},
			},
		})
		for n = 1, 2 do
			local wide = if n == 1 then 0.92 else 0.74
			local us = {}
			local many = if w.far then 6 else 22
			for i = 0, many do
				us[i + 1] = i / many
			end
			-- Its lower edge is bright and sharp, above it runs out in rays.
			s:Tail(n, {
				finish = "flame",
				line = false,
				tones = false,
				thick = 0.018,
				folds = false,
				wide = function(u)
					return wide * min(1, 0.35 + u * 2.2) * (if u > 0.86 then 1 - (u - 0.86) * 2.4 else 1)
				end,
				at = function(u, v)
					local ray = if v > 0.95 then 0.13 * sin(u * 47) + 0.07 * sin(u * 31 + 2) else 0
					return (v - 0.4) * 0.26, (0.09 * sin(u * 12 + n * 2) + ray) * w.Bind.soft(0.05, 0.3, u)
				end,
				cells = { us, if w.far then { 0, 0.5, 1 } else { 0, 0.13, 0.42, 0.72, 1 } },
				cloth = function(u, v)
					local glow = 0.5 + 0.5 * sin(u * 29 + v * 2)
					if v < 0.13 then
						return 0xE6FFF4
					elseif v < 0.42 then
						return mix(green, 0xD2FFEB, 0.45 * glow)
					elseif v < 0.72 then
						return mix(mix(green, violet, 0.5), 0x7BE8FF, 0.5 * glow)
					end
					return mix(violet, rose, glow)
				end,
			})
		end
		s:Pin("aurora")
		local _ = max
	end,
}
