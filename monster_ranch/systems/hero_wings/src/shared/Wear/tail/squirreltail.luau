--!native
--[[
	Nut Fund: a squirrel's tail that is larger than any squirrel: up her back, over the shoulders and rolled out at the top.
	It shivers when she stands still, and is a sail when she flies.
]]
local Tail = require(script.Parent.Parent.Parent.Build.Tail)

local V = Vector3.new

return {
	id = "squirreltail",
	slot = "tail",
	name = "Nut Fund",
	tier = 3,
	channels = { "hair", "tip", "second" },
	make = function(w)
		local c, Move = w.colours, w.Move
		local stripe = w.Shape.Colour.mix(w.Shape.Colour.mix(c.hair, c.second, 0.35), 0xFFE9C8, 0.5)
		Tail.put(w, {
			path = {
				V(0, 1.9, 0.5),
				V(0, 1.42, 1.08),
				V(0, 1.72, 1.78),
				V(0, 2.62, 1.98),
				V(0, 3.42, 1.96),
				V(0, 3.92, 2.38),
				V(0, 3.7, 2.86),
			},
			bones = { 1, 3, 4, 5, 6 },
			wide = { 0.13, 0.32, 0.5, 0.62, 0.66, 0.56, 0.36, 0 },
			brush = true,
			colour = c.hair,
			tip = { from = 0.74, colour = c.tip, teeth = 6, bite = 0.13 },
			-- A pale stripe up its outer side, ragged like fur.
			after = function(shape)
				w.Cut.split(shape, function(x, y, z)
					local out = if y < 3.5
						then math.sqrt((y - 2.7) ^ 2 + (z - 0.95) ^ 2) - 1.02
						else y - 3.62 + (z - 2.1) * 0.35
					local saw = math.abs((y * 2.6 + z * 1.7) % 1 - 0.5)
					return math.min(0.13 + 0.17 * saw + 0.06 * math.min(y, 3) - math.abs(x), out, y - 1.25)
				end, stripe)
			end,
			sides = 14,
			rings = 17,
			fly = { tilt = 52, dive = 78, wag = 0.55, slow = 1.3, stroke = 10, curl = -9, late = 0.5 },
			move = function(i, s)
				-- A shiver from its root to its end.
				local turn = (s.time + 1.5) % 9
				local shiver = if turn < 1
					then math.sin(turn * 44 - i) * (1 - turn) * 3.2 * (1 - s.flat)
					else 0
				return Move.turn(0, shiver, shiver * 0.6)
			end,
		})
	end,
}
