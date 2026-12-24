--!native
--[[
	Paper Thoughts: folded from a letter nobody sent. It can read itself, but it would never tell.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "crane",
	slot = "friend",
	name = "Paper Thoughts",
	tier = 2,
	sound = "rustle",
	channels = { "accent" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix = Shape.Colour.mix

		local held = Held.friend(w, {
			size = 1.5,
			lag = 1.3,
			bob = 1.4,
			bones = { { at = V(0.05, 0.03, 0) }, { at = V(-0.05, 0.03, 0) } },
			move = function(i, s)
				local side = if i == 1 then 1 else -1
				return Move.turn(0, -side * 16, side * (10 + 30 * math.sin(s.time * 6.5)))
			end,
		})
		local paper, back = 0xFFFDF6, mix(c.accent, 0xFFFFFF, 0.35)
		local body = Shape.lathe(
			{ { 0, -0.34 }, { 0.14, -0.06 }, { 0.12, 0.1 }, { 0, 0.32 } },
			{ sides = 4, smooth = 0, colour = paper }
		)
		held:Put(body, {
			name = "body",
			finish = "matt",
			far = true,
			line = 0.024,
			at = CFrame.Angles(math.rad(-90), 0, 0),
		})
		local neck = Shape.tube(
			{ V(0, 0, -0.18), V(0, 0.24, -0.36), V(0, 0.34, -0.42) },
			{ 0.075, 0.05, 0.04 },
			{ sides = 4, colour = paper }
		)
		held:Put(neck, { name = "neck", finish = "matt", far = true, line = 0.02 })
		local head = Shape.lathe({ { 0, -0.2 }, { 0.055, 0 }, { 0, 0.07 } }, { sides = 4, colour = back })
		held:Put(head, {
			name = "beak",
			finish = "matt",
			line = 0.018,
			at = CFrame.new(0, 0.33, -0.45) * CFrame.Angles(math.rad(62), 0, 0),
		})
		for side = -1, 1, 2 do
			held:Put(
				Shape.ball(0.035, 1, 2):Paint(w.ink),
				{ name = "eye", finish = "night", line = false, at = CFrame.new(side * 0.042, 0.35, -0.46) }
			)
		end
		local tail = Shape.tube(
			{ V(0, 0, 0.18), V(0, 0.2, 0.36), V(0, 0.36, 0.44) },
			{ 0.08, 0.045, 0.008 },
			{ sides = 4, colour = paper }
		)
		held:Put(tail, { name = "tail", finish = "matt", far = true, line = 0.02 })
		for side = -1, 1, 2 do
			local wing = Shape.slab(
				{ { 0, -0.17 }, { 0.3, -0.2 }, { 0.66, -0.05 }, { 0.3, 0.16 }, { 0, 0.17 } },
				0.03,
				{ colour = paper }
			)
			-- Lines of a letter, folded away; the tips show the other side of the sheet.
			Cut.split(wing, function(x, y)
				return math.min(0.008 - math.abs((y + 0.3) % 0.09 - 0.045), 0.36 - x)
			end, 0x9FB4E8)
			Cut.split(wing, function(x, y)
				return x + 0.5 * y - 0.4
			end, back)
			if side < 0 then
				Cut.mirror(wing)
			end
			held:Put(wing, {
				name = "wing",
				finish = "matt",
				far = true,
				line = 0.022,
				at = CFrame.new(side * 0.05, 0.03, 0) * CFrame.Angles(math.rad(-78), 0, 0),
			}, if side == 1 then 2 else 3)
		end
	end,
}
