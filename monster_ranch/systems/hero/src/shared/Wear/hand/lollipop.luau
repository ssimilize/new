--!native
--[[
	Lick of the Titans: a sweet as big as her head. Its stick is too thin for it, so it nods.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "lollipop",
	slot = "hand",
	name = "Lick of the Titans",
	tier = 2,
	sound = "spin",
	channels = { "accent", "second" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.new(w, {
			bones = { { at = V(0, 0.35, 0) } },
			move = function(_, s)
				local nod = Move.spring(
					s.own,
					"nod",
					math.clamp(s.jolt.Z * 0.1 + s.jolt.Y * 0.05, -14, 14),
					11,
					0.13,
					s.dt
				)
				local side = Move.spring(
					s.own,
					"side",
					math.clamp(s.turn * 0.07 - s.jolt.X * 0.08, -14, 14),
					10,
					0.13,
					s.dt
				)
				return Move.turn(nod, 0, side + 1.5 * math.sin(s.time * 1.8))
					* Move.turn(0, Held.round(s, 1.2, 3), 0)
			end,
		})
		held:Rod(0xFFF7EA, -0.55, 0.42, 0.055)
		held:Rod(0xFFF7EA, 0.33, 0.9, 0.055, nil, 2)
		local r = 0.68
		local sweet = Shape.lathe(
			{ { 0, -0.13 }, { r * 0.8, -0.13 }, { r, -0.05 }, { r, 0.05 }, { r * 0.8, 0.13 }, { 0, 0.13 } },
			{ sides = if far then 12 else 30, smooth = if far then 1 else 2, colour = 0xFFF7F2 }
		)
		sweet:Turn(90, 0, 0)
		local arms = 5
		Cut.split(sweet, function(x, y)
			local d = math.sqrt(x * x + y * y)
			local turn = (math.atan2(y, x) / (2 * math.pi) * arms + d * 3.1) % 1
			return (0.25 - math.abs(turn - 0.5)) * math.max(d, 0.02) * 2 * math.pi / arms * 0.75
		end, c.accent)
		Cut.split(sweet, function(x, y)
			local d = math.sqrt(x * x + y * y)
			local turn = (math.atan2(y, x) / (2 * math.pi) * arms + d * 3.1 + 0.5) % 1
			return (0.09 - math.abs(turn - 0.5)) * math.max(d, 0.02) * 2 * math.pi / arms * 0.75
		end, c.second)
		held:Put(
			sweet,
			{ name = "sweet", at = CFrame.new(0, 1.46, 0), finish = "satin", far = true, line = 0.034 },
			2
		)
		-- The bow under it.
		for side = -1, 1, 2 do
			local loop = Shape.ball(V(0.3, 0.2, 0.12), if far then 2 else 4, 2)
			loop:Paint(c.accent)
			loop:Turn(0, 0, side * 24):Move(side * 0.16, 0.78, -0.03)
			held:Put(loop, { name = "bow", finish = "matt", line = 0.024 }, 2)
			local tail = Shape.slab(
				{ { -0.045, 0 }, { 0.045, 0 }, { 0.07, -0.3 }, { 0, -0.24 }, { -0.07, -0.3 } },
				0.03,
				{ colour = mix(c.accent, w.ink, 0.12) }
			)
			tail:Turn(0, 0, side * 22):Move(side * 0.03, 0.76, -0.04)
			held:Put(tail, { name = "bow", finish = "matt", line = 0.02 }, 2)
		end
		local knot = Shape.ball(V(0.11, 0.13, 0.13), if far then 1 else 3, 2)
		knot:Paint(mix(c.accent, 0xFFFFFF, 0.2))
		held:Put(knot:Move(0, 0.78, -0.05), { name = "bow", finish = "matt", line = 0.02 }, 2)
	end,
}
