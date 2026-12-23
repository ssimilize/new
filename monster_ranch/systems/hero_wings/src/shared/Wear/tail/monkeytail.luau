--!native
--[[
	Swing By: a long thin tail that ends in a curl, as if it held on to something. It lets go and takes hold again while she
	waits, and in the flight it stretches out.
]]
local Tail = require(script.Parent.Parent.Parent.Build.Tail)

local V = Vector3.new

return {
	id = "monkeytail",
	slot = "tail",
	name = "Swing By",
	tier = 1,
	channels = { "hair", "tip" },
	make = function(w)
		local c, Move = w.colours, w.Move
		Tail.put(w, {
			path = {
				V(0, 1.98, 0.46),
				V(-0.05, 1.42, 0.98),
				V(-0.28, 1.22, 1.5),
				V(-0.66, 1.6, 1.84),
				V(-0.86, 2.24, 1.9),
				V(-0.66, 2.74, 1.86),
				V(-0.24, 2.7, 1.84),
				V(-0.14, 2.3, 1.86),
				V(-0.42, 2.1, 1.9),
				V(-0.56, 2.34, 1.92),
			},
			bones = { 1, 3, 4, 5, 6 },
			wide = { 0.115, 0.1, 0.095, 0.095, 0.095, 0.095, 0.1, 0.105, 0.11, 0.11 },
			colour = c.hair,
			sides = 8,
			rings = 27,
			fewRings = 14,
			fine = 0.5,
			tip = { from = 0.86, colour = c.tip },
			fly = { tilt = 40, dive = 66, wag = 1.2, slow = 1.15, stroke = 12, curl = -7 },
			move = function(i, s)
				local hold = 0.5 + 0.5 * math.sin(s.time * 0.9)
				return Move.turn(0, 0, if i > 3 then (10 * hold - 26 * s.flat) else 0)
			end,
		})
	end,
}
