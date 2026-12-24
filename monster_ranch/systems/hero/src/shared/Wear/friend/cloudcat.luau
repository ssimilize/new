--!native
--[[
	Cloud Nine Lives: a kitten made of weather. Mostly fair, some purring towards the evening.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "cloudcat",
	slot = "friend",
	name = "Cloud Nine Lives",
	tier = 2,
	sound = "purr",
	channels = { "glow" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.friend(w, {
			bones = { { at = V(0.1, -0.06, 0.26) }, { at = V(0.16, 0.2, 0.42), from = 2 } },
			move = function(i, s)
				local t = s.time
				return Move.turn(8 * math.sin(t * 2.2 - i), 0, 16 * math.sin(t * 2.9 - i * 0.9))
			end,
		})
		local white = mix(0xFFFFFF, c.glow, 0.06)
		local blue = mix(white, 0x8FB6FF, 0.42)
		local body = Shape.puff({
			{ 0, 0.05, 0, 0.27 },
			{ -0.23, -0.08, 0.04, 0.18 },
			{ 0.24, -0.08, 0.04, 0.19 },
			{ 0.02, -0.12, 0.08, 0.22 },
			{ -0.12, 0.18, 0.05, 0.16 },
			{ 0.13, 0.19, 0.05, 0.16 },
		}, { detail = if far then 2 else 4, blend = 0.06 })
		body:Paint(white)
		Cut.split(body, function(x, y)
			return -0.13 + 0.03 * math.sin(x * 14) - y
		end, blue)
		Held.face(w, body, { at = Vector2.new(0, 0.05), size = 0.36, eyes = "happy", mouth = "smile" })
		held:Put(body, { name = "cloud", finish = "satin", far = true, line = 0.028 })
		for side = -1, 1, 2 do
			local ear = Shape.lathe(
				{ { 0.12, 0 }, { 0.085, 0.1 }, { 0, 0.21 } },
				{ sides = if far then 4 else 9, smooth = 2, colour = white }
			)
			Cut.split(ear, function(x, y, z)
				return if z > 0 then -1 else math.min(0.055 - math.abs(x) - 0.3 * (y - 0.03), y - 0.03)
			end, 0xFFB3C7)
			held:Put(ear, {
				name = "ear",
				finish = "satin",
				line = 0.022,
				far = true,
				at = CFrame.new(side * 0.17, 0.27, 0) * CFrame.Angles(0, 0, math.rad(-side * 16)),
			})
		end
		held:Put(
			Shape.tube(
				{ V(0.08, -0.08, 0.22), V(0.13, 0.04, 0.36), V(0.16, 0.2, 0.42) },
				{ 0.07, 0.075, 0.08 },
				{ sides = if far then 4 else 8, smooth = 2, cap = "round", colour = white }
			),
			{ name = "tail", finish = "satin", line = 0.022 },
			2
		)
		held:Put(
			Shape.ball(V(0.21, 0.24, 0.21), if far then 1 else 3, 2):Paint(blue),
			{ name = "tail", finish = "satin", line = 0.022, at = CFrame.new(0.17, 0.32, 0.43) },
			3
		)
	end,
}
