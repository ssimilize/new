--!native
--[[
	Second Moon: the first one was busy. It sleeps the whole day with its cap on, and a star keeps watch.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "moon",
	slot = "friend",
	name = "Second Moon",
	tier = 3,
	sound = "snore",
	channels = { "glow", "accent" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.friend(w, {
			lag = 0.8,
			bones = {
				{ at = V(0.1, 0.3, 0.06) },
				{ at = V(0.34, 0.52, 0.08), from = 2 },
				{ at = V(0, 0, 0) },
			},
			move = function(i, s)
				local t = s.time
				if i < 3 then
					local swing = Move.spring(
						s.own,
						"cap" .. i,
						math.clamp(s.air.X * 1.6 - s.jolt.Y * 0.05, -24, 24),
						9 - i,
						0.18,
						s.dt
					)
					return Move.turn(0, 0, -swing - (3 + 3 * i) * math.sin(t * 1.4 - i * 0.7))
				end
				return Move.turn(-40, 0, 14) * Move.turn(0, (t * 74) % 360, 0) -- low before its face
			end,
		})
		local pale = mix(c.glow, 0xFFF0B8, 0.95)
		local ball = Shape.ball(V(0.7, 0.68, 0.7), if far then 2 else 5, 2)
		ball:Paint(pale)
		for _, hole in
			{ { 0.2, 0.2, 0.09 }, { -0.27, -0.12, 0.07 }, { -0.12, 0.26, 0.05 }, { 0.26, -0.2, 0.06 } }
		do
			Cut.split(ball, function(x, y, z)
				return if z > 0.1 then -1 else hole[3] - math.sqrt((x - hole[1]) ^ 2 + (y - hole[2]) ^ 2)
			end, mix(pale, 0xC79A5B, 0.3))
		end
		Held.face(w, ball, { at = Vector2.new(-0.02, -0.03), size = 0.36, eyes = "sleep", mouth = "open" })
		held:Put(ball, { name = "moon", finish = "satin", far = true, line = 0.028 })
		-- The cap: a brim of wool, a cone that falls over, a bobble.
		held:Put(
			Shape.lathe(
				{ { 0.2, -0.05 }, { 0.29, -0.02 }, { 0.3, 0.04 }, { 0.24, 0.08 }, { 0.1, 0.08 } },
				{ sides = if far then 7 else 16, smooth = if far then 1 else 2, colour = 0xFFFFFF }
			),
			{
				name = "brim",
				finish = "matt",
				line = 0.02,
				far = true,
				at = CFrame.new(0.07, 0.24, 0) * CFrame.Angles(0, 0, math.rad(-14)),
			}
		)
		local cap = Shape.tube(
			{ V(0.09, 0.26, 0.02), V(0.14, 0.42, 0.04), V(0.25, 0.52, 0.06), V(0.36, 0.5, 0.08) },
			{ 0.23, 0.17, 0.1, 0.045 },
			{ sides = if far then 5 else 12, smooth = if far then 1 else 3, cap = "round", colour = c.accent }
		)
		Cut.split(cap, function(x, y)
			return 0.03 - math.abs((y * 0.8 + x * 0.6) % 0.14 - 0.07)
		end, mix(c.accent, 0xFFFFFF, 0.65))
		held:Put(cap, { name = "cap", finish = "matt", far = true, line = 0.024 }, 2)
		held:Put(
			Shape.ball(0.14, if far then 1 else 2, 2):Paint(0xFFFFFF),
			{ name = "bobble", finish = "matt", line = 0.018, at = CFrame.new(0.39, 0.46, 0.08) },
			3
		)
		held:Put(
			Shape.slab(Shape.Outline.star(5, 0.1, 0.05, 0.3), 0.05, { colour = mix(c.glow, 0xFFFFFF, 0.3) }),
			{ name = "star", finish = "glow", line = false, at = CFrame.new(0.56, 0, 0) },
			4
		)
	end,
}
