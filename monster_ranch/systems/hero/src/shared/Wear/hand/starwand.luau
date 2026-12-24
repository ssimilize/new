--!native
--[[
	Ask Me Nicely: a wand whose star has never touched it. It floats over the claws, two small ones run around it, and it turns to look at you.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "starwand",
	slot = "hand",
	name = "Ask Me Nicely",
	tier = 4,
	sound = "chain",
	channels = { "glow", "accent", "metal" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held
		held = Held.new(w, {
			bones = {
				{ at = V(0, 1.42, 0) },
				{ at = V(0, 1.42, 0), from = 2 },
				{ at = V(0, 1.42, 0), from = 2 },
			},
			move = function(i, s)
				local t = s.time
				if i == 1 then
					local hop =
						Move.spring(s.own, "hop", math.clamp(-s.jolt.Y * 0.004, -0.2, 0.2), 9, 0.16, s.dt)
					local up = Held.swell(s, 1.5) -- up it shoots, and is back in time
					return CFrame.new(0, 0.07 * math.sin(t * 1.9) + hop + 1.1 * up, 0)
						* Move.turn(0, 24 * math.sin(t * 0.9) + Held.round(s, 1.5, 3), 8 * math.sin(t * 1.3))
				end
				local a = t * 150 + (i - 2) * 180 + Held.round(s, 1.5, 3)
				return Move.turn(24, 0, 18) * Move.turn(0, a, 0)
			end,
		})
		held:Rod(
			c.accent,
			-0.62,
			0.74,
			{ 0.045, 0.062, 0.062, 0.055 },
			{ stripe = c.metal or 0xFFD34D, pitch = 0.36, wide = 0.26 }
		)
		held:Put(
			Shape.ball(V(0.2, 0.2, 0.2), if far then 2 else 4, 2):Paint(c.metal or 0xFFD34D):Move(0, -0.66, 0),
			{ name = "knob", finish = "satin", line = 0.022 }
		)
		-- Three claws that hold nothing.
		for i = 0, 2 do
			local a = math.rad(i * 120 + 30)
			local x, z = math.cos(a), math.sin(a)
			held:Put(
				Shape.tube({
					V(0, 0.66, 0),
					V(x * 0.17, 0.82, z * 0.17),
					V(x * 0.2, 0.98, z * 0.2),
					V(x * 0.11, 1.1, z * 0.11),
				}, { 0.05, 0.045, 0.032, 0.01 }, {
					sides = if far then 4 else 7,
					smooth = if far then 1 else 3,
					cap = "round",
					colour = c.metal or 0xFFD34D,
				}),
				{ name = "claw", finish = "matt", line = 0.02 }
			)
		end
		local pale = mix(c.glow, 0xFFFFFF, 0.55)
		local star = Shape.slab(
			Shape.Outline.star(5, 0.44, 0.24, 0.55),
			0.2,
			{ puff = 0.09, round = 0.05, steps = 2, colour = pale }
		)
		Cut.split(star, function(x, y)
			return 0.17 - math.sqrt(x * x + (y + 0.01) ^ 2) + 0.05 * math.cos(math.atan2(x, y) * 5)
		end, mix(pale, 0xFFFFFF, 0.6))
		Held.face(
			w,
			star,
			{ at = Vector2.new(0, 0.0), size = 0.3, eyes = "happy", mouth = "smile", wide = 0.4 }
		)
		held:Put(
			star,
			{ name = "star", finish = "shine", far = true, line = 0.03, at = CFrame.new(0, 1.42, 0) },
			2
		)
		for side = -1, 1, 2 do
			local small = Shape.slab(
				Shape.Outline.star(4, 0.13, 0.045, 0.2),
				0.05,
				{ colour = mix(c.glow, 0xFFFFFF, 0.35) }
			)
			held:Put(
				small,
				{ name = "spark", finish = "glow", line = false, at = CFrame.new(side * 0.66, 1.42, 0) },
				if side == 1 then 3 else 4
			)
		end
		held:Spot("tip", V(0, 1.42, 0), 2)
	end,
}
