--!native
--[[
	Open Mic: a microphone that would rather sing itself. Notes live in its head and come out for air.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "mic",
	slot = "hand",
	name = "Open Mic",
	tier = 2,
	sound = "fullbeat",
	channels = { "accent", "second", "glow", "metal" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.new(w, {
			bones = {
				{ at = V(0, 0.45, 0) },
				{ at = V(0, 0.8, 0), from = 2 },
				{ at = V(0, 0.8, 0), from = 2 },
				{ at = V(0, 0.8, 0), from = 2 },
			},
			move = function(i, s)
				local t, loud = s.time, Held.swell(s, 1.5)
				if i == 1 then
					return Move.turn(
						3 * math.sin(t * 4.2),
						0,
						(4 + 9 * loud) * math.sin(t * (4.2 + 8 * loud))
					)
				end
				-- Out of its head, a turn in the air, and home again.
				local now = (t * 0.42 + i / 3) % 1
				local out = math.sin(now * math.pi) ^ 2
				local side = (i - 3) * 0.42
				return CFrame.new(side * out, (0.62 + 0.4 * loud) * out, -0.12 * out)
					* Move.turn(0, 40 * math.sin(t * 2 + i), 22 * math.sin(t * 3 + i * 2) * out)
			end,
		})
		held:Rod(
			mix(w.ink, c.second, 0.25),
			-0.46,
			0.42,
			{ 0.085, 0.13 },
			{ name = "handle", sides = 12, stripe = mix(c.second, 0xFFFFFF, 0.1), pitch = 0.5, wide = 0.22 }
		)
		held:Put(
			Shape.lathe(
				{ { 0, 0.38 }, { 0.17, 0.39 }, { 0.21, 0.45 }, { 0.17, 0.52 }, { 0, 0.52 } },
				{ sides = if far then 8 else 16, smooth = if far then 1 else 2, colour = c.metal or 0xFFD34D }
			),
			{ name = "collar", finish = "satin", far = true, line = 0.022 },
			2
		)
		local head = Shape.ball(V(0.6, 0.62, 0.6), if far then 2 else 5, 2)
		head:Paint(mix(0xE9E6F5, c.accent, 0.12))
		Cut.split(head, function(x, y, z)
			-- The wire net; none of it over the face.
			local a = math.atan2(z, x)
			local net =
				math.min(math.abs(((a + y * 2.4) * 2.2) % 1 - 0.5), math.abs(((a - y * 2.4) * 2.2) % 1 - 0.5))
			local face = if z < 0 then 0.21 - math.sqrt((x * 0.8) ^ 2 + (y - 0.01) ^ 2) else -1
			return math.min(0.016 - net * 0.13, -face)
		end, mix(0x8F8AB0, c.accent, 0.25))
		Cut.split(head, function(_, y)
			return 0.024 - math.abs(y + 0.2)
		end, c.accent)
		Held.face(w, head, { at = Vector2.new(0, 0.02), size = 0.4, eyes = "happy", mouth = "open" })
		held:Put(
			head,
			{ name = "head", finish = "satin", far = true, line = 0.032, at = CFrame.new(0, 0.8, 0) },
			2
		)
		for i = 1, 3 do
			local note = Shape.slab(Shape.Outline.circle(0.075, if far then 5 else 10), 0.05, {
				round = 0.015,
				steps = 1,
				colour = mix(({ c.accent, c.second, c.glow })[i], 0xFFFFFF, 0.5),
			})
			note:Turn(0, 0, -20):Move(0.03, -0.08, 0) -- (one sees it from before her: right is left)
			local tone = note.f and mix(({ c.accent, c.second, c.glow })[i], 0xFFFFFF, 0.5)
			note:Add(
				Shape.box(V(0.028, 0.24, 0.045), { round = 0.008, steps = 1, colour = tone }),
				V(-0.035, 0.04, 0)
			)
			note:Add(
				Shape.box(V(0.12, 0.05, 0.045), { round = 0.012, steps = 1, colour = tone }),
				CFrame.new(-0.075, 0.135, 0) * CFrame.Angles(0, 0, 0.5)
			)
			held:Put(
				note,
				{ name = "note", finish = "shine", line = 0.018, at = CFrame.new(0, 0.8, 0) },
				i + 2
			)
		end
	end,
}
