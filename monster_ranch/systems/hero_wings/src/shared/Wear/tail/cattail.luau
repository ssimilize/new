--!native
--[[
	Do Not Touch: a cat's tail with rings, drawn like a question. It has a will of its own: its end twitches when she waits
	too long, and it stands up when she lands.
]]
local Build = script.Parent.Parent.Parent.Build
local Tail = require(Build.Tail)
local Tint = require(Build.Tint)

local V = Vector3.new

return {
	id = "cattail",
	slot = "tail",
	name = "Do Not Touch",
	tier = 1,
	channels = { "hair", "tip" },
	make = function(w)
		local c, Move = w.colours, w.Move
		-- Rings on black fur are light, all others dark.
		local dark = w.Shape.Colour.mix(
			c.hair,
			if Tint.bright(c.hair) < 0.25 then c.tip else w.Cut.shade(c.hair, 1),
			0.85
		)
		Tail.put(w, {
			path = {
				V(0, 1.98, 0.46),
				V(0.02, 1.62, 0.95),
				V(0.12, 1.56, 1.45),
				V(0.36, 1.92, 1.8),
				V(0.5, 2.5, 1.84),
				V(0.36, 2.98, 1.76),
				V(0.02, 3.06, 1.72),
			},
			bones = { 1, 3, 4, 5, 6 },
			wide = { 0.115, 0.135, 0.145, 0.15, 0.15, 0.145, 0.115 },
			colour = c.hair,
			sides = 9,
			rings = 20,
			tip = { from = 0.84, colour = c.tip },
			after = function(shape, near)
				w.Cut.split(shape, function(x, y, z)
					local _, t = near(x, y, z)
					local best = -1
					for n = 0, 3 do
						best = math.max(best, 0.022 - math.abs(t - 0.3 - n * 0.145))
					end
					return best * 3
				end, dark)
			end,
			fly = { tilt = 44, dive = 74, wag = 1.5, slow = 1.5, stroke = 10, curl = -6 },
			move = function(i, s)
				-- A twitch of its end, twice, quickly.
				local turn = (s.time + 3) % 7
				local quick = if turn < 0.8 and i > 3
					then math.sin(turn / 0.8 * math.pi * 4) * 17 * (1 - s.flat)
					else 0
				return Move.turn(0, 0, quick)
			end,
		})
	end,
}
