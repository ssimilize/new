--!native
--[[
	Night Light: a jellyfish that lost the sea and found a bedside table. It glows so that nobody has to be brave.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "jelly",
	slot = "friend",
	name = "Night Light",
	tier = 3,
	sound = "bubble",
	channels = { "glow", "accent" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local ARMS = 4
		local bones = {}
		for i = 1, ARMS do
			local a = (i - 0.5) / ARMS * 2 * math.pi
			bones[i] = { at = V(math.cos(a) * 0.19, -0.08, math.sin(a) * 0.17) }
			bones[ARMS + i] = { at = V(math.cos(a) * 0.19, -0.36, math.sin(a) * 0.17), from = i + 1 }
		end
		local held = Held.friend(w, {
			bob = 1.6,
			bones = bones,
			move = function(i, s)
				local n = (i - 1) % ARMS
				local late = if i > ARMS then 1 else 0
				local x = Move.spring(s.own, i, math.clamp(s.air.Z * 1.5, -30, 30), 8 - late * 2, 0.22, s.dt)
				return Move.turn(
					-x + (13 + 9 * late) * math.sin(s.time * 1.9 * 1 - late * 1.1 + n),
					0,
					(11 + 9 * late) * math.sin(s.time * 2.3 - late * 1.1 + n * 1.7)
				)
			end,
		})
		local lit = mix(c.glow, 0xFFFFFF, 0.45)
		local dome = Shape.lathe({
			{ 0, 0.34 },
			{ 0.2, 0.3 },
			{ 0.35, 0.14 },
			{ 0.39, -0.04 },
			{ 0.33, -0.11 },
			{ 0.16, -0.06 },
			{ 0, -0.03 },
		}, {
			sides = if far then 9 else 20,
			smooth = if far then 1 else 3,
			colour = lit,
			wave = function(degrees, share)
				return 1
					+ (if share > 0.45 and share < 0.8 then 0.05 * math.sin(math.rad(degrees) * 8) else 0)
			end,
		})
		Cut.split(dome, function(x, y, z)
			local a = math.atan2(z, x) / (2 * math.pi) * 8
			return math.min(0.03 - math.abs((a % 1) - 0.5) * 0.18, y - 0.16)
		end, mix(c.glow, 0xFFFFFF, 0.8))
		Cut.split(dome, function(_, y)
			return -0.015 - y
		end, mix(c.glow, c.accent, 0.4))
		Held.face(w, dome, { at = Vector2.new(0, 0.09), size = 0.36, eyes = "dot", mouth = "smile" })
		held:Put(dome, { name = "dome", finish = "shine", far = true, line = 0.026 })
		for i = 1, ARMS do
			local at = bones[i].at
			local colour = if i % 2 == 0 then mix(c.glow, 0xFFFFFF, 0.25) else mix(c.accent, 0xFFFFFF, 0.35)
			held:Put(
				Shape.tube(
					{ at, at + V(0, -0.14, 0), at + V(0, -0.3, 0) },
					{ 0.055, 0.05, 0.042 },
					{ sides = if far then 4 else 7, cap = "round", colour = colour }
				),
				{ name = "arm", finish = "shine", far = true, line = 0.018 },
				i + 1
			)
			held:Put(
				Shape.tube(
					{ at + V(0, -0.27, 0), at + V(0.02, -0.4, 0), at + V(0, -0.54, 0) },
					{ 0.042, 0.034, 0.008 },
					{ sides = if far then 4 else 7, cap = "round", colour = colour }
				),
				{ name = "arm", finish = "shine", line = 0.018 },
				ARMS + i + 1
			)
		end
		held:Spot("lamp", V(0, 0.05, 0))
	end,
}
