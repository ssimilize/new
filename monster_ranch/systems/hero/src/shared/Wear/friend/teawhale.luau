--!native
--[[
	A Whale of a Tea: the smallest whale of the seven seas, in the largest cup of the cupboard. Two lumps, please.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "teawhale",
	slot = "friend",
	name = "A Whale of a Tea",
	tier = 4,
	sound = "splash",
	channels = { "accent", "second", "glow" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.friend(w, {
			swing = 10,
			bones = {
				{ at = V(0, 0.02, 0) },
				{ at = V(0, 0.22, 0.26), from = 2 },
				{ at = V(0, 0.36, 0), from = 2 },
				{ at = V(0, 0.36, 0), from = 2 },
			},
			move = function(i, s)
				local t = s.time
				if i == 1 then
					local slosh = Move.spring(
						s.own,
						"slosh",
						math.clamp(s.jolt.X * 0.1 + s.turn * 0.05, -16, 16),
						7,
						0.12,
						s.dt
					)
					return CFrame.new(0, 0.03 * math.sin(t * 2.3), 0)
						* Move.turn(4 * math.sin(t * 1.9), 0, slosh + 4 * math.sin(t * 1.4))
				elseif i == 2 then
					return Move.turn(-22 * math.sin(t * 3.2), 0, 0)
				end
				-- The fountain: up, open, and gone again.
				local now = (t * 0.55 + i * 0.5) % 1
				local up = math.sin(now * math.pi)
				return CFrame.new(0, -0.3 + 0.42 * up, 0) * Move.turn(0, 90 * now, 0)
			end,
		})
		local china = 0xFFFDF8
		local cup = Shape.lathe({
			{ 0, -0.36 },
			{ 0.16, -0.36 },
			{ 0.17, -0.31 },
			{ 0.3, -0.2 },
			{ 0.38, 0.0 },
			{ 0.4, 0.12 },
			{ 0.36, 0.12 },
			{ 0.33, 0.02 },
			{ 0, 0.02 },
		}, { sides = if far then 9 else 18, smooth = if far then 1 else 2, colour = china })
		Cut.split(cup, function(x, y, z)
			local r = math.sqrt(x * x + z * z)
			return if r < 0.345 and y > 0.0 then 0.05 else -1
		end, mix(c.glow, 0x6EC6E8, 0.5))
		Cut.split(cup, function(x, y, z)
			-- Waves and little hearts on the china.
			local a = math.atan2(z, x)
			return 0.022 - math.abs(y + 0.07 - 0.03 * math.sin(a * 9))
		end, c.accent)
		held:Put(cup, { name = "cup", finish = "satin", far = true, line = 0.028 })
		held:Put(
			Shape.tube(
				{ V(0.34, 0.04, 0), V(0.5, 0.04, 0), V(0.52, -0.12, 0), V(0.3, -0.18, 0) },
				0.04,
				{ sides = if far then 4 else 7, smooth = if far then 1 else 3, colour = china }
			),
			{ name = "handle", finish = "satin", far = true, line = 0.02 }
		)
		local skin = mix(c.second, 0x5AA0F2, 0.55)
		local whale = Shape.ball(V(0.52, 0.46, 0.6), if far then 2 else 4, 2)
		whale:Paint(skin)
		Cut.split(whale, function(_, y, z)
			return if z > 0.1 then -1 else -0.05 - y - 0.2 * z
		end, 0xF3FAFF)
		Held.face(
			w,
			whale,
			{ at = Vector2.new(0, 0.04), size = 0.4, eyes = "dot", mouth = "smile", wide = 0.42 }
		)
		held:Put(
			whale,
			{ name = "whale", finish = "satin", far = true, line = 0.026, at = CFrame.new(0, 0.24, 0) },
			2
		)
		for side = -1, 1, 2 do
			held:Put(
				Shape.slab(
					Shape.Outline.leaf(0.3, 0.17, if far then 3 else 6),
					0.05,
					{ puff = 0.02, colour = skin }
				),
				{
					name = "fin",
					finish = "satin",
					line = 0.02,
					far = true,
					at = CFrame.new(side * 0.02, 0.33, 0.32)
						* CFrame.Angles(math.rad(-24), 0, math.rad(-side * 58)),
				},
				3
			)
		end
		for i = 0, 1 do
			local drops = Shape.new()
			for n = 0, 2 do
				local a = n / 3 * 2 * math.pi + i
				drops:Add(
					Shape.ball(V(0.07, 0.1, 0.07), 1, 2):Paint(mix(c.glow, 0xFFFFFF, 0.4)),
					V(math.cos(a) * 0.1, 0.5 + 0.05 * n, math.sin(a) * 0.1)
				)
			end
			held:Put(drops, { name = "drops", finish = "night", line = false }, i + 4)
		end
	end,
}
