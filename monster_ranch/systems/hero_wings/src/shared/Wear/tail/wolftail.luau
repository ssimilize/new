--!native
--[[
	Long Winter: a wolf's tail, heavy and low, its under side pale, its fur in broad tufts. It hardly moves while she stands;
	when she runs it lies level behind her.
]]
local Tail = require(script.Parent.Parent.Parent.Build.Tail)

local V = Vector3.new

return {
	id = "wolftail",
	slot = "tail",
	name = "Long Winter",
	tier = 2,
	channels = { "hair", "tip", "second" },
	make = function(w)
		local c, Move, mix = w.colours, w.Move, w.Shape.Colour.mix
		Tail.put(w, {
			path = {
				V(0, 2.0, 0.48),
				V(-0.02, 1.72, 0.98),
				V(-0.06, 1.2, 1.34),
				V(-0.14, 0.74, 1.66),
				V(-0.22, 0.56, 2.1),
				V(-0.28, 0.72, 2.52),
			},
			bones = { 1, 3, 4, 5 },
			wide = { 0.17, 0.4, 0.55, 0.57, 0.44, 0.22, 0 },
			brush = true,
			colour = c.hair,
			tip = { from = 0.8, colour = c.tip, teeth = 5, bite = 0.2, lean = 4 },
			sides = 13,
			rings = 16,
			-- Tufts: the brush is not smooth.
			after = function(shape, near)
				local pale = mix(c.hair, c.second, 0.55)
				w.Cut.split(shape, function(x, y, z)
					local d, t = near(x, y, z)
					local under = -(y - (2.0 - 1.35 * t + 0.35 * t * t)) - 0.12
					local saw = math.abs((t * 9 + x * 0.6) % 1 - 0.5)
					return math.min(under - 0.16 * saw - 0.1 - d * 0.2, (0.8 - t) * 1.5)
				end, pale)
			end,
			fly = { tilt = 18, dive = 40, wag = 0.7, slow = 0.9, stroke = 11, curl = 3, up = 46 },
			move = function(i, s)
				local run = math.clamp(s.speed / 14, 0, 1) * (1 - s.flat)
				return Move.turn(
					if i == 1 then -26 * Move.spring(s.own, "run", run, 6, 0.6, s.dt) else 0,
					0,
					0
				)
			end,
		})
	end,
}
