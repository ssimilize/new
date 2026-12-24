--!native
--[[
	Sticky Weather: the scarf of her first sugar rain. One turn of candy floss in pink, one in mint; the ends are twisted like the sticks at
	the fair, strewn with what fell from the sky, and at each of them hangs a sweet that nobody has unwrapped yet.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Scarf = require(Build.Scarf)
local Small = require(Systems.HeroHair.Build.Small)
local abs, sin, cos, rad, floor, max, min =
	math.abs, math.sin, math.cos, math.rad, math.floor, math.max, math.min

local STREWN = { 0xFFE45C, 0x5CC8FF, 0xFFFFFF, 0xA06BFF }

return {
	id = "candyscarf",
	slot = "neck",
	name = "Sticky Weather",
	tier = 4,
	channels = {},
	make = function(w)
		local pink, mint = 0xFF9FD0, 0xA4F5D6
		local s = Scarf.new(w, { stiff = 0.2, damp = 0.4, heavy = 0.6, wind = 1 })
		s:Roll({
			cloth = { pink, mint },
			folds = false,
			wave = function(degrees, row, index)
				return 0.09 * abs(sin(rad(degrees * 3 + index * 40 + row * 13)))
					+ 0.05 * abs(sin(rad(degrees * 7)))
			end,
			paint = {
				{
					-- Threads of sugar, wound.
					function(a, v, _, _, _, index)
						local k = (v + a * 1.1 + 12 * sin(rad(a * 4))) % 58 - 29
						local gap = sin(rad(a * 5 + index * 50 + v * 0.7))
						return if gap < -0.35 then -1 else 0.0095 * min(1, (gap + 0.35) * 3) - abs(k) * 0.0021
					end,
					0xFFFFFF,
				},
			},
		})
		for n = 1, 2 do
			local wide = if n == 1 then 0.42 else 0.36
			local paint: { any } = {
				{
					-- Twisted: broad stripes that run askew.
					function(e, d)
						return 0.075 - abs((e + d * 0.9) % 0.32 - 0.16)
					end,
					if n == 1 then mint else 0xFFFFFF,
					true,
				},
				{
					function(e, d)
						return 0.013 - abs((e + d * 0.9) % 0.32 - 0.29)
					end,
					0xFF5FA8,
				},
			}
			for i, colour in STREWN do
				table.insert(paint, {
					function(e, d)
						-- Sugar strands: one in every cell, each turned its own way.
						local cell = 0.27
						local p, q = (e + i * 0.071) / cell, (d + i * 0.113) / cell
						local k = floor(p) * 7 + floor(q) * 13 + i
						local a, b = (p % 1 - 0.5) * cell, (q % 1 - 0.5) * cell
						local t = k * 1.9
						local x, y = a * cos(t) + b * sin(t), b * cos(t) - a * sin(t)
						return 0.013 - math.sqrt(max(abs(x) - 0.028, 0) ^ 2 + y * y)
					end,
					colour,
				})
			end
			s:Tail(n, {
				cloth = pink,
				wide = function(u)
					return wide * (1 + 0.13 * sin(u * s.long[n] / 0.32 * math.pi * 2))
				end,
				paint = paint,
				folds = false,
			})
			-- The sweet: a ball in its paper, with a fan at each side.
			local k = if n == 1 then 1 else 0.82
			local ball = Small.ball(
				w,
				0.17 * k,
				if n == 1 then 0xFFE45C else 0x7FD4FF,
				{ sides = 9, rows = 5, front = 0.8 }
			)
			if not w.far then
				w.Cut.split(ball, function(x, y)
					return 0.034 * k
						- abs((math.atan2(x, y) * 0.17 + math.sqrt(x * x + y * y) * 1.2) % 0.178 - 0.089)
				end, 0xFFFFFF)
			end
			s:Put(ball, "sweet", n, 1, { far = true, turn = CFrame.new(-0.2 * k, 0, 0), line = 0.03 })
			for side = -1, 1, 2 do
				if w.far then
					break
				end
				s:Put(
					Small.slab(w, {
						{ 0, 0.03 },
						{ side * 0.15 * k, 0.13 * k },
						{ side * 0.12 * k, 0.05 * k },
						{ side * 0.17 * k, 0 },
						{ side * 0.12 * k, -0.05 * k },
						{ side * 0.15 * k, -0.13 * k },
						{ 0, -0.03 },
					}, {
						thick = 0.05,
						rim = 0.3,
						side = pink,
						border = 0xFFFFFF,
						face = 0xFF7DBB,
						middle = { side * 0.07 * k, 0 },
					}),
					"paper",
					n,
					1,
					{ turn = CFrame.new((-0.2 + side * 0.15) * k, 0, 0) }
				)
			end
		end
		s:Pin("candy")
	end,
}
