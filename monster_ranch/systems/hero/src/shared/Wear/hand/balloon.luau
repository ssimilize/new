--!native
--[[
	Balloon With Opinions: it wants up, she wants to walk. It floats upright whatever her hand does and is always a moment late.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "balloon",
	slot = "hand",
	name = "Balloon With Opinions",
	tier = 2,
	sound = "squeak",
	channels = { "accent", "second" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held, level
		held = Held.new(w, {
			bones = {
				{ at = V(0, 0.1, 0) },
				{ at = V(0, 0.95, 0), from = 2 },
				{ at = V(0, 1.85, 0), from = 3 },
			},
			move = function(i, s)
				if i == 1 then
					return level(s)
				end
				local t = s.time
				if i == 2 then
					return Move.turn(3 * Move.wave(t * 1.3, 1), 0, 5 * Move.wave(t * 1.1, 2))
				end
				local bump = Move.spring(s.own, "bump", math.clamp(s.jolt.Y * 0.12, -16, 16), 9, 0.14, s.dt)
				return Move.turn(
					bump,
					Held.round(s, 1.6, 3) + 9 * math.sin(t * 0.7),
					6 * math.sin(t * 1.2) + 4
				)
			end,
		})
		level = function(s)
			return held:Level(s, 5, 0.22, 34) * Move.turn(0, 0, -11)
		end
		local cord = 0xF4EFE2
		held:Rod(
			cord,
			0,
			1,
			0.022,
			{ points = { V(0, -0.35, 0), V(0.05, -0.1, 0.02), V(0, 0.1, 0) }, smooth = 2, line = 0.014 }
		)
		held:Rod(cord, 0.08, 0.97, 0.022, { line = 0.014 }, 2)
		held:Rod(cord, 0.93, 1.87, 0.022, { line = 0.014 }, 3)
		local body = Shape.lathe({
			{ 0, 1.92 },
			{ 0.12, 1.95 },
			{ 0.42, 2.2 },
			{ 0.62, 2.56 },
			{ 0.58, 2.9 },
			{ 0.34, 3.12 },
			{ 0, 3.18 },
		}, { sides = if far then 10 else 22, smooth = if far then 1 else 3, colour = c.accent })
		-- A paler belly, and the light on the rubber.
		Cut.split(body, function(x, y, z)
			return if z > 0 then -1 else 0.36 - math.sqrt(x * x + ((y - 2.36) * 1.1) ^ 2)
		end, mix(c.accent, 0xFFFFFF, 0.42))
		Held.face(
			w,
			body,
			{ at = Vector2.new(0, 2.66), size = 0.52, eyes = "wide", mouth = "grin", front = -0.1 }
		)
		Cut.split(body, function(x, y, z)
			return if z > 0.1
				then -1
				else 0.05 - math.abs(math.sqrt((x + 0.02) ^ 2 + (y - 2.58) ^ 2) - 0.47) - (if x < -0.16
						and y > 2.74
					then 0
					else 1)
		end, 0xFFFFFF)
		held:Put(body, { name = "balloon", finish = "satin", far = true, line = 0.034 }, 4)
		held:Put(
			Shape.lathe(
				{ { 0.13, 1.8 }, { 0.05, 1.88 }, { 0.09, 1.96 } },
				{ sides = 8, smooth = 2, colour = mix(c.accent, w.ink, 0.25) }
			),
			{ name = "knot", finish = "matt", line = 0.022 },
			4
		)
		for side = -1, 1, 2 do
			local horn = Shape.lathe(
				{ { 0.13, 0 }, { 0.1, 0.12 }, { 0, 0.3 } },
				{ sides = if far then 5 else 10, smooth = 2, colour = c.second }
			)
			horn:Turn(0, 0, -side * 30):Move(side * 0.33, 3.02, 0)
			held:Put(horn, { name = "horn", finish = "matt", line = 0.026 }, 4)
		end
	end,
}
