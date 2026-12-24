--!native
--[[
	Key to Somewhere: nobody has found the door. Two small wings carry it a little, it has tried to leave twice.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "key",
	slot = "hand",
	name = "Key to Somewhere",
	tier = 4,
	sound = "lock",
	channels = { "metal", "glow", "accent" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.new(w, {
			lean = 18,
			bones = {
				{ at = V(0, 0.3, 0) },
				{ at = V(0.2, 1.42, 0.02), from = 2 },
				{ at = V(-0.2, 1.42, 0.02), from = 2 },
			},
			move = function(i, s)
				local t, own = s.time, s.own
				-- It flutters in fits: hard, then a glide.
				local fit = math.clamp(math.sin(t * 0.9) * 2, 0, 1)
					+ math.min(s.speed / 14, 1)
					+ Held.swell(s, 1.4)
				if i == 1 then
					local pull = Move.spring(own, "pull", 7 * math.min(fit, 1), 7, 0.3, s.dt)
					return CFrame.new(0, 0.012 * pull, 0)
						* Move.turn(
							0,
							90 * Held.swell(s, 1.1) + 6 * math.sin(t * 1.1),
							0.5 * pull * math.sin(t * 5)
						)
				end
				local side = if i == 2 then 1 else -1
				own.beat = (own.beat or 0) + s.dt * (4 + 11 * math.min(fit, 1))
				local up = 16 + 34 * math.sin(own.beat)
				return Move.turn(0, -side * 14, side * up)
			end,
		})
		local gold = c.metal or 0xFFC83D
		held:Rod(
			gold,
			0,
			1,
			0.075,
			{ points = { V(0, -0.72, 0), V(0, 1.1, 0) }, finish = "satin", name = "shaft" }
		)
		-- The bit: three teeth of different length.
		for i, long in { 0.34, 0.22, 0.3 } do
			held:Put(
				Shape.box(V(long, 0.09, 0.09), { round = 0.025, steps = if far then 1 else 2, colour = gold }),
				{
					name = "tooth",
					finish = "satin",
					far = i == 1,
					line = 0.022,
					at = CFrame.new(long / 2 + 0.03, -0.76 + i * 0.13, 0),
				}
			)
		end
		for _, y in { 0.86, 1.0 } do
			held:Put(
				Shape.lathe(
					{ { 0, y - 0.045 }, { 0.12, y - 0.04 }, { 0.12, y + 0.04 }, { 0, y + 0.045 } },
					{ sides = if far then 6 else 12, colour = c.accent }
				),
				{ name = "ring", finish = "matt", line = 0.02 },
				2
			)
		end
		-- The bow: a heart of gold with a stone in it.
		local heart = Shape.tube(
			{
				V(0, 1.08, 0),
				V(0.3, 1.34, 0),
				V(0.38, 1.6, 0),
				V(0.2, 1.78, 0),
				V(0, 1.64, 0),
				V(-0.2, 1.78, 0),
				V(-0.38, 1.6, 0),
				V(-0.3, 1.34, 0),
			},
			0.075,
			{ closed = true, smooth = if far then 1 else 4, sides = if far then 5 else 9, colour = gold }
		)
		held:Put(heart, { name = "bow", finish = "satin", far = true, line = 0.028 }, 2)
		local stone = Shape.slab(
			Shape.Outline.heart(0.4, if far then 8 else 18),
			0.12,
			{ puff = 0.06, round = 0.03, colour = mix(c.glow, 0xFFFFFF, 0.2) }
		)
		Cut.split(stone, function(x, y)
			return math.min(y - 0.02 + x * 0.4, 0.13 - math.abs(x + 0.07))
		end, mix(c.glow, 0xFFFFFF, 0.65))
		held:Put(stone, { name = "stone", finish = "shine", line = 0.024, at = CFrame.new(0, 1.44, 0) }, 2)
		for side = -1, 1, 2 do
			local wing = Shape.slab(
				Shape.Outline.smooth({
					{ 0, 0.06 },
					{ 0.3, 0.3 },
					{ 0.72, 0.42 },
					{ 0.6, 0.24 },
					{ 0.62, 0.12 },
					{ 0.44, 0.1 },
					{ 0.42, -0.04 },
					{ 0.26, -0.02 },
					{ 0.12, -0.1 },
				}, if far then 1 else 3),
				0.045,
				{ colour = 0xFFFFFF }
			)
			wing:Scale(0.7, 0.8, 1)
			Cut.split(wing, function(x, y)
				return 0.012
					- math.min(
						math.abs(y - 0.5 * math.abs(x) - 0.024),
						math.abs(y - 0.34 * math.abs(x) + 0.04)
					)
			end, 0xC8CCEF)
			if side < 0 then
				Cut.mirror(wing)
			end
			held:Put(wing, {
				name = "wing",
				finish = "matt",
				far = true,
				line = 0.024,
				at = CFrame.new(side * 0.34, 1.42, 0.06),
			}, if side == 1 then 3 else 4)
		end
	end,
}
