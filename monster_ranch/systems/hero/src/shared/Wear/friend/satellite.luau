--!native
--[[
	Lost Signal: should be up there and send the weather. It fell in love with a hat instead.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "satellite",
	slot = "friend",
	name = "Lost Signal",
	tier = 3,
	sound = "blip",
	channels = { "accent", "glow", "second" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.friend(w, {
			bones = { { at = V(0, 0.3, 0) }, { at = V(0.24, 0, 0.02) }, { at = V(-0.24, 0, 0.02) } },
			move = function(i, s)
				local t = s.time
				if i == 1 then
					-- The dish looks for somebody who listens: a jerk, a rest.
					local step = t * 0.7
					local go = step // 1 + math.clamp((step % 1) * 4, 0, 1)
					return Move.turn(0, 74 * go + 40 * math.sin(go * 2), 0)
				end
				return Move.turn(24 * math.sin(t * 0.8), 0, 0)
			end,
		})
		local case =
			Shape.box(V(0.46, 0.44, 0.42), { round = 0.1, steps = if far then 1 else 3, colour = 0xF4F1FA })
		Cut.split(case, function(x, y, z)
			return if z > -0.1
				then -1
				else 0.05 - math.sqrt(
					math.max(math.abs(x) - 0.12, 0) ^ 2 + math.max(math.abs(y - 0.01) - 0.09, 0) ^ 2
				)
		end, 0x241A3A)
		Cut.split(case, function(_, y)
			return -0.16 - y
		end, c.accent)
		Held.face(w, case, {
			at = Vector2.new(0, 0.02),
			size = 0.3,
			eyes = "happy",
			mouth = "smile",
			cheeks = false,
			ink = mix(c.glow, 0xFFFFFF, 0.3),
		})
		held:Put(case, { name = "case", finish = "satin", far = true, line = 0.028 })
		held:Put(
			Shape.tube({ V(0, 0.2, 0), V(0, 0.34, 0) }, 0.03, { sides = 5, colour = 0xB9B4CC }),
			{ name = "mast", finish = "satin", line = 0.016 }
		)
		held:Put(
			Shape.lathe(
				{ { 0, 0 }, { 0.13, 0.03 }, { 0.2, 0.11 }, { 0.18, 0.12 }, { 0, 0.05 } },
				{ sides = if far then 7 else 14, smooth = if far then 1 else 2, colour = 0xF4F1FA }
			),
			{
				name = "dish",
				finish = "satin",
				far = true,
				line = 0.022,
				at = CFrame.new(0, 0.33, 0) * CFrame.Angles(math.rad(-52), 0, 0),
			},
			2
		)
		held:Put(
			Shape.ball(0.075, 1, 2):Paint(mix(c.glow, 0xFFFFFF, 0.2)),
			{ name = "eye", finish = "glow", line = false, at = CFrame.new(0, 0.42, -0.11) },
			2
		)
		for side = -1, 1, 2 do
			local panel = Shape.box(
				V(0.42, 0.3, 0.035),
				{ round = 0.012, steps = 1, colour = mix(c.second, 0x2E62D9, 0.5) }
			)
			Cut.split(panel, function(x, y)
				return 0.009 - math.min(math.abs((x + 0.21) % 0.14 - 0.07) - 0.0, math.abs(y % 0.15 - 0.075))
			end, 0xBFE3FF)
			held:Put(panel, {
				name = "panel",
				finish = "satin",
				far = true,
				line = 0.02,
				at = CFrame.new(side * 0.5, 0, 0.02),
			}, if side == 1 then 3 else 4)
		end
	end,
}
