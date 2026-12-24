--!native
--[[
	The Biggest Paw: an open paw of foam as large as her head, four round toes that wave one after the other. Always all four
	of them and all of one height: one toe alone up is a rude sign.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

local TOES = {
	{ -0.43, 0.8, 28, 0.17 },
	{ -0.15, 1.0, 9, 0.185 },
	{ 0.16, 1.0, -9, 0.185 },
	{ 0.44, 0.79, -28, 0.17 },
}

return {
	id = "foampaw",
	slot = "hand",
	name = "The Biggest Paw",
	tier = 2,
	sound = "bounce",
	channels = { "accent", "second" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far
		local bones = { { at = V(0, -0.1, 0) } }
		for i, toe in TOES do
			bones[i + 1] = { at = V(toe[1] * 0.86, toe[2] - 0.14, 0), from = 2 }
		end
		local held = Held.new(w, {
			low = 20,
			high = 40,
			bones = bones,
			move = function(i, s)
				local own = s.own
				if i > 1 then
					-- A wave runs through the toes, then they rest.
					local wave = math.max(0, math.sin(s.time * 3.4 - i * 0.55))
						* math.clamp(math.sin(s.time * 0.8) * 3, 0, 1)
						* (1 - Held.swell(s, 1.6))
					-- Used it grabs: all four at once, twice.
					return Move.turn(
						-26 * wave - 44 * math.abs(math.sin(Held.round(s, 1.6, 1) * math.pi / 180)),
						0,
						0
					)
				end
				local x = Move.spring(
					own,
					"x",
					math.clamp(s.jolt.Z * 0.08 + s.jolt.Y * 0.05, -15, 15),
					9,
					0.1,
					s.dt
				)
				local z =
					Move.spring(own, "z", math.clamp(s.turn * 0.06 - s.jolt.X * 0.07, -15, 15), 9, 0.1, s.dt)
				return Move.turn(
					x,
					0,
					z + (4 + 14 * Held.swell(s, 1.6)) * math.sin(s.time * (if s.since < 1.6 then 9 else 1.7))
				)
			end,
		})
		local F = w.Field
		local foam, pad = c.accent, mix(c.accent, 0xFFFFFF, 0.66)
		local palm = w.Skin.over(
			F.join(0.12, F.egg(0, 0.38, 0, 0.55, 0.46, 0.29), F.egg(0, -0.12, 0, 0.36, 0.26, 0.27)),
			{ -0.6, -0.42, -0.34, 0.6, 0.88, 0.34 },
			if far then 0.15 else 0.125,
			{ colour = foam }
		)
		-- The pad: three round lobes.
		Cut.split(palm, function(x, y, z)
			if z > 0 then
				return -1
			end
			local a = 0.2 - math.sqrt((x * 0.86) ^ 2 + (y - 0.36) ^ 2)
			local b = 0.13 - math.sqrt((math.abs(x) - 0.17) ^ 2 + (y - 0.25) ^ 2)
			return math.max(a, b)
		end, pad)
		Cut.split(palm, function(_, y)
			return -0.16 - y
		end, c.second)
		held:Put(palm, { name = "paw", finish = "matt", far = true, line = 0.036 }, 2)
		for i, toe in TOES do
			local r = toe[4]
			local ball = Shape.ball(V(r * 2, r * 2.5, r * 2.1), if far then 2 else 3, 2)
			ball:Paint(foam)
			Cut.split(ball, function(x, y, z)
				return if z > 0
					then -1
					else (1 - math.sqrt((x / (r * 0.56)) ^ 2 + ((y - 0.02) / (r * 0.72)) ^ 2)) * r * 0.56
			end, pad)
			held:Put(ball, {
				name = "toe",
				finish = "matt",
				far = true,
				line = 0.034,
				at = CFrame.new(toe[1], toe[2], 0) * CFrame.Angles(0, 0, math.rad(toe[3])),
			}, i + 2)
		end
	end,
}
