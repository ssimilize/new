--!native
--[[
	Up Again: a yo-yo that needs nobody. Down, a moment of sleep, up again, and the string goes with it.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "yoyo",
	slot = "hand",
	name = "Up Again",
	tier = 2,
	sound = "ratchet",
	channels = { "accent", "second" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local far = w.far

		local LINKS = 5
		local LONG = 1.25
		local bones = {}
		for i = 1, LINKS + 1 do
			bones[i] = { at = V(0, -0.1, -0.02) }
		end
		bones[LINKS + 2] = { at = V(0, -0.1, -0.02), from = LINKS + 2 }
		local held
		held = Held.new(w, {
			low = 12,
			high = 20,
			bones = bones,
			move = function(i, s)
				local own = s.own
				local t = (s.time * 0.46) % 1
				-- 0 up, 1 down: it falls, sleeps below, comes back.
				local down = if t < 0.3
					then (t / 0.3) ^ 1.7
					elseif t < 0.62 then 1
					else 1 - ((t - 0.62) / 0.38) ^ 0.8
				if i > LINKS + 1 then
					own.angle = ((own.angle or 0) + s.dt * (900 + 500 * down)) % 360
					return Move.turn(own.angle, 0, 0)
				end
				if i == 1 then
					own.swing = held:Level(s, 6, 0.14, 30) * Move.turn(-Held.round(s, 1.3, 1), 0, 0) -- once around the world
				end
				local share = math.min(i, LINKS) / LINKS
				return own.swing * CFrame.new(0, -LONG * down * (if i > LINKS then 1 else share) - 0.2, 0)
			end,
		})
		local cord = 0xF7F0DF
		held:Put(
			Shape.tube(
				{ V(0.1, -0.02, 0), V(0, 0.06, 0), V(-0.1, -0.02, 0), V(0, -0.12, 0) },
				0.025,
				{ closed = true, smooth = 3, sides = 5, colour = cord }
			),
			{ name = "loop", finish = "matt", line = 0.014 }
		)
		for i = 1, LINKS do
			held:Rod(
				cord,
				-0.1,
				-0.1 + LONG / LINKS + 0.02,
				0.016,
				{ line = 0.012, name = "string", sides = 5 },
				i + 1
			)
		end
		for side = -1, 1, 2 do
			local half = Shape.lathe(
				{ { 0, 0.03 }, { 0.12, 0.035 }, { 0.34, 0.05 }, { 0.38, 0.12 }, { 0.32, 0.2 }, { 0, 0.23 } },
				{
					sides = if far then 10 else 24,
					smooth = if far then 1 else 2,
					colour = if side == 1 then c.accent else c.second,
				}
			)
			Cut.split(half, function(x, y, z)
				local r = math.sqrt(x * x + z * z)
				return if y < 0.1 then -1 else 0.17 - r + 0.05 * math.cos(math.atan2(x, z) * 5)
			end, c.metal or 0xFFD34D)
			held:Put(half, {
				name = "half",
				finish = "satin",
				far = true,
				line = 0.03,
				at = CFrame.new(0, -0.1, -0.02) * CFrame.Angles(0, 0, math.rad(-side * 90)),
			}, LINKS + 3)
		end
	end,
}
