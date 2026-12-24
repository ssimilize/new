--!native
--[[
	Five More Minutes: the scarf of her first golden hour. The day goes along it: gold at her neck, orange, coral, and at its end the
	first violet, in which the sun is going down and does not want to. Three birds fly home.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Scarf = require(Build.Scarf)
local Weather = require(Build.Weather)
local Small = require(Systems.HeroHair.Build.Small)
local abs, sin, min, max, rad = math.abs, math.sin, math.min, math.max, math.rad

-- From its end: how far each colour reaches.
local SKY =
	{ { 9, 0xFFC93C }, { 0.62, 0xFFA04A }, { 0.42, 0xFF7466 }, { 0.24, 0xD9579B }, { 0.11, 0x8A4FB8 } }

return {
	id = "goldenscarf",
	slot = "neck",
	name = "Five More Minutes",
	tier = 4,
	channels = {},
	make = function(w)
		local s = Scarf.new(w, { stiff = 0.14, wind = 1.2 })
		s:Roll({
			cloth = { 0xFFD65A, 0xFFC02E },
			finish = "satin",
			crease = 0xA8620F,
			paint = {
				{
					-- One warm band of light runs round it.
					function(a, v, _, _, _, index)
						return if index == 2
							then -1
							else 0.022 + 0.012 * sin(rad(a * 3)) - abs(v - 52) * 0.0028
					end,
					0xFFF6CE,
				},
			},
		})
		for n = 1, 2 do
			local wide, long = if n == 1 then 0.6 else 0.5, s.long[n]
			local paint = {}
			for i = 2, #SKY do
				paint[i - 1] = {
					function(e, d)
						return SKY[i][1] * long - e + 0.03 * sin(d * 13 + i * 2)
					end,
					SKY[i][2],
					i ~= 4,
				}
			end
			if n == 2 then
				-- The birds.
				for _, b in { { 0.62, 0.06, 0.1 }, { 0.84, -0.05, 0.075 }, { 0.47, -0.08, 0.065 } } do
					table.insert(paint, {
						function(e, d)
							local p, q = e - b[1], d - b[2]
							local t = abs(p) / b[3]
							return if t > 1
								then -1
								else 0.014 * (1 - t * 0.8) - abs(
									q - b[3] * (1.1 * t * (1 - t) * 1.6 - 0.12)
								)
						end,
						0x5A2A5E,
					})
				end
			else
				-- The sea under it: strokes of light.
				table.insert(paint, {
					function(e, d)
						local row = (d + 0.3) / 0.06
						local cell = row % 1 - 0.5
						return if d > -0.08 or e > 0.6
							then -1
							else min(
								0.012 - abs(cell) * 0.06,
								0.13
									+ 0.07 * sin(math.floor(row) * 2.4)
									- abs(e - 0.32 - 0.05 * sin(math.floor(row) * 4))
							)
					end,
					0xFFE9A0,
				})
			end
			s:Tail(n, {
				cloth = SKY[1][2],
				deep = 0xF0A126,
				wide = wide,
				paint = paint,
				folds = false,
				finish = "satin",
			})
		end
		-- The sun: it stands on the horizon, its lower half already in stripes.
		local sun = Small.slab(w, Weather.star(if w.far then 7 else 18, 0.27, 0.87), {
			thick = 0.11,
			rim = 0.24,
			side = 0xFF9A3C,
			border = 0xFFC93C,
			face = 0xFFF6C4,
		})
		if not w.far then
			w.Cut.split(sun, function(x, y, z)
				local k = (y + 0.3) / 0.062
				local much = 0.021 * max(0, min(1, (0.02 - y) / 0.2))
				return if abs(z) < 0.054 or y > 0.02 then -1 else much - abs(k % 1 - 0.5) * 0.062 + 0 * x
			end, 0xFF7466)
		end
		s:Put(sun, "sun", 1, 0.86, { far = true, turn = CFrame.new(0, 0.07, 0), line = 0.03 })
		s:Pin("golden")
	end,
}
