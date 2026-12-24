--!native
--[[
	The Best Stick: found under a tree. It is not a wand, not a sword and not for sale. Two leaves are still on it, and they shiver
	when she stops.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "stick",
	slot = "hand",
	name = "The Best Stick",
	tier = 1,
	sound = "wood",
	channels = { "accent" },
	make = function(w)
		local c, Shape, Move = w.colours, w.Shape, w.Move
		local mix = Shape.Colour.mix
		local WOOD, GREEN = 0xA9713F, 0x6FCB5A
		local held = Held.new(w, {
			bones = { { at = V(0.2, 0.86, 0) }, { at = V(-0.13, 1.23, 0.02) } },
			move = function(i, s)
				local shiver = Move.spring(s.own, i, math.clamp(s.jolt.Y * 0.1, -24, 24), 12 + i, 0.12, s.dt)
				local wind = 5 * Move.wave(s.time * 2.2, i)
					+ math.min(s.speed, 20) * 1.2 * math.sin(s.time * 17 + i)
				return Move.turn(
					shiver * 0.5,
					0,
					shiver + wind + 24 * Held.swell(s, 1) * math.sin(s.since * 26 + i)
				)
			end,
		})
		local wood = Shape.tube(
			{
				V(0.03, -0.86, 0.02),
				V(-0.02, -0.4, 0),
				V(0.03, 0.02, 0),
				V(-0.03, 0.5, 0.02),
				V(-0.12, 1.24, 0.02),
			},
			{ 0.05, 0.068, 0.062, 0.066, 0.045 },
			{ sides = if w.far then 6 else 10, smooth = 3, cap = "round", colour = WOOD }
		)
		local twig = Shape.tube(
			{ V(-0.02, 0.5, 0.02), V(0.1, 0.72, 0.01), V(0.21, 0.88, 0) },
			{ 0.05, 0.04, 0.026 },
			{ sides = if w.far then 5 else 8, smooth = 2, cap = "round", colour = WOOD }
		)
		local bark = {
			name = "wood",
			finish = "matt",
			far = true,
			after = function(shape)
				if not w.far then
					w.Cut.split(shape, function(x, y, z)
						local ring = math.abs((y * 3.1 + 0.4 * math.sin(math.atan2(x, z) * 2)) % 1 - 0.5)
							* 0.32
						return 0.013 - ring
					end, mix(WOOD, w.ink, 0.42))
				end
			end,
		}
		held:Put(wood, bark)
		held:Put(twig, bark)
		-- The cut end, light and round, and a ribbon that says whose stick this is.
		held:Put(
			Shape.tube(
				{ V(0, -0.3, 0), V(0, -0.2, 0) },
				0.09,
				{ sides = 10, smooth = 1, cap = "flat", colour = c.accent }
			),
			{ name = "band", finish = "matt", line = 0.02 }
		)
		for i, at in { V(0.21, 0.88, 0), V(-0.13, 1.24, 0.02) } do
			local side = if i == 1 then 1 else -1
			local leaf = Shape.slab(
				Shape.Outline.leaf(0.42, 0.21, if w.far then 6 else 12),
				0.035,
				{ puff = 0.03, colour = GREEN, round = 0.012 }
			)
			leaf:Turn(0, 0, -side * 50):Move(at.X, at.Y - 0.02, at.Z)
			held:Put(leaf, { name = "leaf", finish = "matt", line = 0.022 }, i + 1)
		end
	end,
}
