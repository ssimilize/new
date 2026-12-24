--!native
--[[
	Quack Authority: a duck of rubber and a captain. It gives orders; the only one is quack.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "duck",
	slot = "hand",
	name = "Quack Authority",
	tier = 2,
	sound = "squeak",
	channels = { "accent", "metal" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.new(w, {
			lean = 8,
			bones = {
				{ at = V(0, 0.2, 0) },
				{ at = V(0, 0.72, -0.14), from = 2 },
				{ at = V(0.32, 0.56, 0.04), from = 2 },
				{ at = V(-0.32, 0.56, 0.04), from = 2 },
			},
			move = function(i, s)
				local t = s.time
				local call = Held.swell(s, 1.1)
				local quack = call * math.abs(math.sin(s.since * 9))
				if i == 1 then
					local x = Move.spring(s.own, "x", math.clamp(s.jolt.Z * 0.1, -20, 20), 11, 0.14, s.dt)
					local z = Move.spring(
						s.own,
						"z",
						math.clamp(-s.jolt.X * 0.1 + s.turn * 0.05, -20, 20),
						11,
						0.14,
						s.dt
					)
					return CFrame.new(0, 0.16 * quack, 0) * Move.turn(x, 0, z + 4 * math.sin(t * 2.2))
				elseif i == 2 then
					-- It looks about, in jerks, as birds do.
					local step = t * 0.8
					local go = step // 1 + math.clamp((step % 1) * 7, 0, 1)
					return Move.turn(-26 * quack, 34 * math.sin(go * 2.4), 9 * math.sin(go * 1.7))
				end
				local side = if i == 3 then 1 else -1
				return Move.turn(0, 0, side * (6 + 6 * math.sin(t * 3) + 52 * quack))
			end,
		})
		local yellow = mix(0xFFD23B, c.accent, 0.08)
		local body = Shape.puff({
			{ 0, 0.46, 0.02, 0.32 },
			{ 0, 0.48, 0.2, 0.26 },
			{ 0, 0.68, 0.42, 0.09 },
			{ 0, 0.46, -0.14, 0.28 },
		}, { detail = if far then 2 else 4, blend = 0.09 })
		body:Paint(yellow)
		held:Put(body, { name = "body", finish = "satin", far = true, line = 0.032 }, 2)
		local head = Shape.ball(V(0.5, 0.48, 0.48), if far then 2 else 4, 2)
		head:Paint(yellow)
		Held.face(
			w,
			head,
			{ at = Vector2.new(0, 0.05), size = 0.34, eyes = "dot", mouth = false, wide = 0.42 }
		)
		held:Put(
			head,
			{ name = "head", finish = "satin", far = true, line = 0.03, at = CFrame.new(0, 0.95, -0.16) },
			3
		)
		local beak = Shape.ball(V(0.24, 0.11, 0.24), if far then 1 else 3, 2.4)
		beak:Paint(0xFF8A2B)
		Cut.split(beak, function(x, y)
			return 0.009 - math.abs(y + 0.004 - x * x * 1.4)
		end, w.ink)
		held:Put(
			beak,
			{ name = "beak", finish = "satin", far = true, line = 0.022, at = CFrame.new(0, 0.9, -0.42) },
			3
		)
		for side = -1, 1, 2 do
			held:Put(
				Shape.ball(V(0.1, 0.24, 0.36), if far then 1 else 3, 2):Paint(mix(yellow, 0xFF9A1F, 0.3)),
				{
					name = "wing",
					finish = "satin",
					line = 0.022,
					at = CFrame.new(side * 0.33, 0.48, 0.08) * CFrame.Angles(math.rad(14), 0, 0),
				},
				if side == 1 then 4 else 5
			)
		end
		-- The cap of a captain, a size too small.
		local cap = Shape.lathe(
			{ { 0.13, 0 }, { 0.15, 0.06 }, { 0.22, 0.13 }, { 0.17, 0.19 }, { 0, 0.21 } },
			{ sides = if far then 7 else 16, smooth = if far then 1 else 2, colour = 0xFFFFFF }
		)
		Cut.split(cap, function(_, y)
			return 0.055 - y
		end, c.accent)
		Cut.split(cap, function(x, y, z)
			return if z > 0 then -1 else 0.038 - math.sqrt(x * x + (y - 0.075) ^ 2)
		end, c.metal or 0xFFD34D)
		held:Put(cap, {
			name = "cap",
			finish = "matt",
			far = true,
			line = 0.022,
			at = CFrame.new(0.03, 1.15, -0.15) * CFrame.Angles(math.rad(4), 0, math.rad(-10)),
		}, 3)
		held:Put(Shape.ball(V(0.26, 0.035, 0.15), if far then 1 else 2, 2):Paint(w.ink), {
			name = "brim",
			finish = "satin",
			line = 0.014,
			at = CFrame.new(0.03, 1.165, -0.3) * CFrame.Angles(math.rad(16), 0, math.rad(-10)),
		}, 3)
	end,
}
