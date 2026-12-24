--!native
--[[
	Little Flicker: the last spark of a very large fire. It has plans.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "ember",
	slot = "friend",
	name = "Little Flicker",
	tier = 3,
	sound = "fire",
	channels = { "glow", "accent" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.friend(w, {
			bones = {
				{ at = V(0, 0.06, 0) },
				{ at = V(0, 0.32, 0), from = 2 },
				{ at = V(0.2, 0.0, 0) },
				{ at = V(-0.2, 0.0, 0) },
			},
			move = function(i, s)
				local t = s.time
				local x = math.clamp(s.air.Z * 1.2, -26, 26)
				local z = math.clamp(-s.air.X * 1.2, -26, 26)
				if i > 2 then
					return CFrame.new(0, 0.03 * math.sin(t * 9 + i * 2), 0)
						* Move.turn(0, 0, 11 * math.sin(t * 6.5 + i * 2))
				end
				return Move.turn(
					x * 0.7 + 6 * math.sin(t * 8.5 - i),
					0,
					z * 0.7 + (7 + 5 * i) * math.sin(t * 7 - i * 1.2)
				)
			end,
		})
		local hot, mid, light = mix(c.accent, 0xFF5A2B, 0.55), mix(c.glow, 0xFFB02E, 0.75), 0xFFF2B0
		local body = Shape.lathe(
			{ { 0, -0.32 }, { 0.2, -0.29 }, { 0.32, -0.12 }, { 0.3, 0.06 }, { 0.2, 0.22 } },
			{ sides = if far then 8 else 18, smooth = if far then 1 else 3, colour = hot }
		)
		Cut.split(body, function(x, y, z)
			return if z > 0 then -1 else 0.25 + 0.02 * math.sin(y * 30) - math.sqrt(x * x + (y + 0.1) ^ 2)
		end, mid)
		Cut.split(body, function(x, y, z)
			return if z > 0 then -1 else 0.18 - math.sqrt(x * x * 0.9 + (y + 0.14) ^ 2)
		end, light)
		Held.face(w, body, {
			at = Vector2.new(0, -0.08),
			size = 0.36,
			eyes = "dot",
			mouth = "grin",
			grin = 0.22,
			cheeks = false,
		})
		held:Put(body, { name = "fire", finish = "shine", far = true, line = 0.026 })
		held:Put(
			Shape.lathe(
				{ { 0.2, 0.2 }, { 0.15, 0.32 }, { 0.09, 0.42 } },
				{ sides = if far then 6 else 14, smooth = 2, colour = hot }
			),
			{ name = "fire", finish = "shine", far = true, line = 0.024 },
			2
		)
		held:Put(
			Shape.lathe(
				{ { 0, 0.38 }, { 0.09, 0.4 }, { 0.07, 0.5 }, { 0, 0.68 } },
				{ sides = if far then 5 else 10, smooth = 2, colour = mid }
			),
			{ name = "tip", finish = "shine", far = true, line = 0.022 },
			3
		)
		for side = -1, 1, 2 do
			held:Put(
				Shape.lathe(
					{ { 0, -0.1 }, { 0.09, -0.02 }, { 0.07, 0.1 }, { 0, 0.27 } },
					{ sides = if far then 5 else 10, smooth = 2, colour = mix(hot, mid, 0.5) }
				),
				{
					name = "lick",
					finish = "shine",
					line = 0.02,
					at = CFrame.new(side * 0.28, 0.04, 0.02) * CFrame.Angles(0, 0, math.rad(-side * 14)),
				},
				if side == 1 then 4 else 5
			)
		end
		held:Spot("fire", V(0, 0.3, 0), 3)
	end,
}
