--!native
--[[
	Splinter: a sword of wood, feared by all cushions. One leaf still thinks that it is a tree.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "woodsword",
	slot = "hand",
	name = "Splinter",
	tier = 1,
	sound = "wood",
	channels = { "accent", "second" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.new(w, {
			lean = 4,
			bones = { { at = V(0, 0.4, 0) }, { at = V(0.13, 1.18, 0), from = 2 } },
			move = function(i, s)
				local t = s.time
				if i == 1 then
					local swing = Held.swell(s, 0.6)
					local z = Move.spring(
						s.own,
						"z",
						math.clamp(s.turn * 0.06 - s.jolt.X * 0.08, -14, 14),
						15,
						0.13,
						s.dt
					)
					return Move.turn(
						-40 * swing,
						0,
						z + 1.5 * math.sin(t * 1.7) + 7 * swing * math.sin(t * 34)
					)
				end
				local x = Move.spring(s.own, "leaf", math.clamp(s.air.Z * 1.4, -40, 40), 9, 0.2, s.dt)
				return Move.turn(
					x,
					16 * math.sin(t * 2.6),
					12 * math.sin(t * 3.4) + 50 * Held.swell(s, 1.2) * math.sin(t * 19)
				)
			end,
		})
		local wood, dark = 0xE2AE6C, 0xB87B3E
		held:Rod(dark, -0.34, 0.36, 0.075, { name = "grip", stripe = c.accent, pitch = 0.17, wide = 0.55 })
		held:Put(
			Shape.ball(0.21, if far then 1 else 3, 2):Paint(wood),
			{ name = "pommel", finish = "matt", far = true, line = 0.022, at = CFrame.new(0, -0.38, 0) }
		)
		local guard =
			Shape.box(V(0.72, 0.26, 0.24), { round = 0.09, steps = if far then 1 else 2, colour = dark })
		Held.face(w, guard, { at = Vector2.new(0, 0.0), size = 0.3, eyes = "angry", mouth = "smile" })
		held:Put(
			guard,
			{ name = "guard", finish = "matt", far = true, line = 0.026, at = CFrame.new(0, 0.4, 0) },
			2
		)
		local blade = Shape.slab({
			{ -0.14, 0.48 },
			{ 0.14, 0.48 },
			{ 0.15, 1.34 },
			{ 0.1, 1.5 },
			{ 0, 1.6 },
			{ -0.1, 1.5 },
			{ -0.15, 1.34 },
		}, 0.13, { round = 0.04, steps = if far then 1 else 2, colour = wood })
		Cut.split(blade, function(x, y)
			-- Grain, and a knot.
			local knot = math.sqrt((x + 0.02) ^ 2 + ((y - 0.86) * 0.7) ^ 2)
			local line = (x + 0.02 * math.sin(y * 7) + 0.05 / (0.4 + knot * 9)) % 0.09
			return math.max(0.008 - math.abs(line - 0.045), 0.012 - math.abs(knot - 0.04))
		end, dark)
		Cut.split(blade, function(x, y)
			-- Two plasters, crossed: it has seen things.
			local u, v = (x - 0.01) * 0.7 + (y - 1.2) * 0.7, (y - 1.2) * 0.7 - (x - 0.01) * 0.7
			return math.max(
				math.min(0.12 - math.abs(u), 0.036 - math.abs(v)),
				math.min(0.12 - math.abs(v), 0.036 - math.abs(u))
			)
		end, 0xFFE3CF)
		held:Put(blade, { name = "blade", finish = "matt", far = true, line = 0.03 }, 2)
		held:Put(
			Shape.slab(
				Shape.Outline.leaf(0.27, 0.15, if far then 3 else 6),
				0.035,
				{ puff = 0.012, colour = mix(0x5CC96B, c.second, 0.15) }
			),
			{
				name = "leaf",
				finish = "matt",
				line = 0.02,
				at = CFrame.new(0.13, 1.18, 0) * CFrame.Angles(0, 0, math.rad(-58)),
			},
			3
		)
	end,
}
