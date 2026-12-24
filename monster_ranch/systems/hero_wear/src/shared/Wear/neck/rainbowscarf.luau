--!native
--[[
	Gold Not Included: the scarf of her first rainbow. It comes out of the cloud round her neck, and where it ends there is another cloud, on
	both ends. Whoever looks behind them for the pot finds a label.
]]
local Build = script.Parent.Parent.Parent.Build
local Scarf = require(Build.Scarf)
local Weather = require(Build.Weather)
local abs, sin, rad, max, sqrt = math.abs, math.sin, math.rad, math.max, math.sqrt

return {
	id = "rainbowscarf",
	slot = "neck",
	name = "Gold Not Included",
	tier = 4,
	channels = {},
	make = function(w)
		local s = Scarf.new(w, { stiff = 0.14, wind = 1.35 })
		local white, shade = 0xFFFFFF, 0xC9D8F6
		s:Roll({
			cloth = white,
			deep = shade,
			folds = false,
			wave = function(degrees, _, index)
				return 0.13 * abs(sin(rad(degrees * 3.5 + index * 30))) ^ 0.8 - 0.03
			end,
			paint = {
				{
					-- The small hooks with which one draws a cloud.
					function(a, v, _, _, _, index)
						local p, q = ((a + index * 23) % 51.4 - 25.7) * 0.0095, (v - 30) * 0.0027
						local r = sqrt(p * p + q * q)
						return if q > 0.02 or p < -0.06 then -1 else 0.0095 - abs(r - 0.075)
					end,
					0x9DB6E8,
				},
			},
		})
		local bands = Weather.RAINBOW
		for n = 1, 2 do
			local wide = if n == 1 then 0.56 else 0.48
			local paint = {}
			for i = 2, #bands do
				paint[i - 1] = {
					function(_, d, u)
						local gather = 0.4 + 0.6 * w.Bind.soft(0, 0.2, u)
						return (0.5 - (i - 1) / #bands) * wide * gather - d
					end,
					bands[i],
					i % 2 == 1,
				}
			end
			table.insert(paint, {
				function(_, d, u)
					-- One long light on it, as on a ribbon.
					return if u < 0.3 or u > 0.72
						then -1
						else 0.012 * max(0, sin((u - 0.3) / 0.42 * math.pi)) - abs(
							d - 0.17 * wide / 0.56
						)
				end,
				white,
			})
			s:Tail(n, { cloth = bands[1], wide = wide, paint = paint, folds = false })
			-- The cloud it ends in.
			local F, k = w.Field, if n == 1 then 1 else 0.82
			local cloud = w.Skin.over(
				F.join(
					0.035,
					F.egg(0, 0, 0, 0.23 * k, 0.24 * k, 0.17 * k),
					F.egg(0.2 * k, -0.09 * k, 0.02, 0.17 * k, 0.16 * k, 0.14 * k),
					F.egg(-0.22 * k, -0.08 * k, -0.02, 0.18 * k, 0.17 * k, 0.14 * k),
					F.egg(-0.05 * k, 0.2 * k, 0.02, 0.15 * k, 0.14 * k, 0.13 * k),
					F.egg(0.02, -0.21 * k, 0, 0.18 * k, 0.11 * k, 0.14 * k)
				),
				{ -0.46, -0.4, -0.24, 0.46, 0.42, 0.24 },
				if w.far then 0.19 else 0.15,
				{ colour = white }
			)
			if not w.far then
				w.Cut.split(cloud, function(x, y, z)
					return -0.09 * k - y + 0.035 * sin(x * 22 / k) + 0.1 * abs(z)
				end, shade)
			end
			s:Put(cloud, "cloud", n, 1, { far = true, line = 0.032 })
		end
		s:Pin("rainbow")
	end,
}
