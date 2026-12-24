--!native
--[[
	Leaning Tower of Vanilla: five scoops, no plan. Every scoop follows the one below it a little late, the cherry last of all.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "icecream",
	slot = "hand",
	name = "Leaning Tower of Vanilla",
	tier = 3,
	sound = "wobble",
	channels = { "accent", "second" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local far = w.far

		local MANY = 5
		local R = { 0.4, 0.37, 0.34, 0.31, 0.27 }
		local COLOURS = { c.accent, 0xFFF1D6, c.second, 0xFFB3C7, 0xA6E8CF }
		local at, y = {}, 0.42
		for i = 1, MANY do
			at[i] = y
			y += R[i] * 1.12
		end
		local bones = {}
		for i = 1, MANY do
			bones[i] = { at = V(0, at[i] - R[i] * 0.4, 0), from = i }
		end
		bones[MANY + 1] = { at = V(0, y - 0.1, 0), from = MANY + 1 }
		local held = Held.new(w, {
			lean = 4,
			bones = bones,
			move = function(i, s)
				local own, soft = s.own, 9.5 - i * 0.55
				local x =
					Move.spring(own, i, math.clamp(s.jolt.Z * 0.05 - s.air.Z * 0.12, -9, 9), soft, 0.12, s.dt)
				local z = Move.spring(
					own,
					-i,
					math.clamp(s.turn * 0.045 - s.jolt.X * 0.05, -9, 9),
					soft,
					0.12,
					s.dt
				)
				return Move.turn(
					x + 0.9 * math.sin(s.time * 1.7 - i * 0.7),
					0,
					z
						+ 2.1 * math.sin(s.time * 1.3 - i * 0.8)
						+ 13 * Held.swell(s, 2) * math.sin(s.since * 8 - i * 0.7)
				)
			end,
		})
		local cone = Shape.lathe(
			{ { 0, -0.72 }, { 0.07, -0.68 }, { 0.2, -0.1 }, { 0.36, 0.34 }, { 0.37, 0.42 }, { 0.28, 0.44 } },
			{ sides = if far then 9 else 18, smooth = 1, colour = 0xE9A85B }
		)
		Cut.split(cone, function(x, h, z)
			local a = math.atan2(z, x) / (2 * math.pi) * 9
			local one, two = (a + h * 5) % 1, (a - h * 5) % 1
			return 0.013 - math.min(math.abs(one - 0.5), math.abs(two - 0.5)) * 0.16
		end, 0xB9722F)
		held:Put(cone, { name = "cone", finish = "matt", far = true, line = 0.03 })
		for i = 1, MANY do
			local r = R[i]
			local scoop = Shape.lathe({
				{ 0, -r * 0.55 },
				{ r * 0.9, -r * 0.5 },
				{ r * 1.13, -r * 0.3 },
				{ r * 0.98, -r * 0.1 },
				{ r * 0.94, r * 0.3 },
				{ r * 0.6, r * 0.8 },
				{ 0, r },
			}, {
				sides = if far then 9 else 12,
				smooth = if far then 1 else 2,
				colour = COLOURS[i],
				wave = function(degrees, share)
					return 1 + (if share < 0.45 then 0.06 * math.sin(math.rad(degrees) * 5 + i) else 0)
				end,
			})
			if i == 3 then
				Held.face(w, scoop, {
					at = Vector2.new(0, r * 0.16),
					size = r * 0.9,
					eyes = "happy",
					mouth = "smile",
					front = -0.05,
				})
			elseif i == 2 or i == 5 then
				-- Crumbs of chocolate, or sprinkles.
				Cut.split(scoop, function(x, h, z)
					local a, b = math.atan2(z, x) * 3.2, h / r * 4
					local u, v = a + (b // 1) * 0.5, b
					local du, dv = u % 1 - 0.5, v % 1 - 0.5
					return 0.03 - math.sqrt(du * du + dv * dv * 0.6) * 0.16
				end, if i == 2 then 0x6B3B2A else 0xFF5C8A)
			end
			held:Put(
				scoop,
				{ name = "scoop", at = CFrame.new(0, at[i], 0), finish = "matt", far = true, line = 0.03 },
				i + 1
			)
		end
		local cherry = Shape.ball(0.27, if far then 2 else 3, 2)
		cherry:Paint(0xE8264B)
		held:Put(cherry:Move(0, y, 0), { name = "cherry", finish = "satin", line = 0.026 }, MANY + 2)
		held:Rod(0x5B8F3A, 0, 1, 0.018, {
			points = { V(0, y + 0.1, 0), V(0.05, y + 0.26, 0), V(0.17, y + 0.34, 0) },
			smooth = 2,
			line = 0.014,
		}, MANY + 2)
	end,
}
