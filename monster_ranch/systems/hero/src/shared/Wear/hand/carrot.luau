--!native
--[[
	The Vegetable of Destiny: pulled out of a stone, or out of a bed, nobody remembers. Its leaves are the guard.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "carrot",
	slot = "hand",
	name = "The Vegetable of Destiny",
	tier = 3,
	sound = "whoosh",
	channels = { "accent" },
	make = function(w)
		local Shape, Move, Cut = w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.new(w, {
			bones = {
				{ at = V(0, 0.36, 0) },
				{ at = V(0.1, 0.24, 0) },
				{ at = V(-0.1, 0.24, 0) },
				{ at = V(0, 0.24, -0.08) },
			},
			move = function(i, s)
				if i == 1 then
					local z = Move.spring(
						s.own,
						"z",
						math.clamp(s.turn * 0.03 - s.jolt.X * 0.05, -6, 6),
						17,
						0.2,
						s.dt
					)
					return Move.turn(0, Held.round(s, 0.9, 3), z)
				end
				local shiver = Move.spring(s.own, i, math.clamp(s.jolt.Y * 0.12, -22, 22), 11 + i, 0.12, s.dt)
				local side = if i == 2 then -1 elseif i == 3 then 1 else 0
				return Move.turn(
					if side == 0 then shiver else 0,
					0,
					side * shiver
						+ 5 * Move.wave(s.time * 1.9, i)
						+ 26 * Held.swell(s, 1) * math.sin(s.time * 24)
				)
			end,
		})
		local LEAF = 0x5DBB4E
		held:Rod(0x8DD36E, -0.42, 0.3, 0.075, { stripe = 0x4E9B45, pitch = 0.24, wide = 0.3 })
		local blade = Shape.lathe({
			{ 0, 0.24 },
			{ 0.2, 0.28 },
			{ 0.27, 0.42 },
			{ 0.25, 0.8 },
			{ 0.2, 1.3 },
			{ 0.12, 1.85 },
			{ 0.05, 2.16 },
			{ 0, 2.3 },
		}, {
			sides = if far then 9 else 18,
			smooth = if far then 1 else 3,
			colour = 0xFF8A2B,
			shift = function(share)
				return 0.07 * math.sin(share * 5), 0
			end,
		})
		Cut.split(blade, function(x, y, z)
			local a = math.atan2(z, x)
			local row = (y * 4.2) // 1
			local v = y * 4.2 - row - 0.5
			local mid = (row * 2.399) % (2 * math.pi) - math.pi
			local off = math.abs((a - mid + math.pi) % (2 * math.pi) - math.pi)
			return math.min(0.016 - math.abs(v + 0.12 * off) * 0.24, (0.9 - off) * 0.2)
		end, 0xC9551B)
		Held.face(w, blade, {
			at = Vector2.new(0.05, 0.78),
			size = 0.27,
			eyes = "angry",
			mouth = "smile",
			front = -0.02,
			cheeks = false,
			wide = 0.38,
		})
		held:Put(blade, { name = "carrot", finish = "satin", far = true, line = 0.034 }, 2)
		for i, row in { { 1, 98, 0 }, { -1, 98, 0 }, { 1, 62, 1 }, { -1, 62, 1 }, { 1, 100, 2 } } do
			local leaf = Shape.slab(
				Shape.Outline.leaf(if i > 2 then 0.36 else 0.52, 0.22, if far then 3 else 7),
				0.05,
				{ puff = 0.02, colour = if i > 2 and i < 5 then mix(LEAF, 0xFFFFFF, 0.2) else LEAF }
			)
			Cut.split(leaf, function(x, y)
				return 0.01 - math.min(math.abs(x), math.abs(math.abs(x) - (y % 0.12) * 0.7 - 0.01) + 0.004)
			end, 0x3E8F3E)
			local turn = if row[3] == 2
				then CFrame.Angles(math.rad(-90), 0, 0)
				else CFrame.Angles(0, math.rad(row[1] * 12), math.rad(-row[1] * row[2]))
			held:Put(leaf, {
				name = "leaf",
				finish = "matt",
				far = i < 3,
				line = 0.024,
				at = CFrame.new(0, 0.27 + (if i > 2 then 0.03 else 0), if row[3] == 2 then -0.1 else 0)
					* turn,
			}, if row[3] == 2 then 5 elseif row[1] == 1 then 3 else 4)
		end
	end,
}
