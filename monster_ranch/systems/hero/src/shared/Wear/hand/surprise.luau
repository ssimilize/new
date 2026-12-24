--!native
--[[
	Not Yet: somebody lives in this box. It peeps out when it thinks that nobody looks, and it lives for the one great moment.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "surprise",
	slot = "hand",
	name = "Not Yet",
	tier = 4,
	sound = "bounce",
	channels = { "accent", "second", "metal" },
	way = { kind = "book", n = 75 },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.new(w, {
			lean = 10,
			bones = {
				{ at = V(0, 0.2, 0) },
				{ at = V(0, 0.86, 0.3), from = 2 },
				{ at = V(0, 0.62, 0), from = 2 },
				{ at = V(0, 0.62, 0), from = 2 },
				{ at = V(0, 0.62, 0), from = 2 },
				{ at = V(0.32, 0.5, 0), from = 2 },
			},
			move = function(i, s)
				local t, own = s.time, s.own
				if i == 1 then
					local x = Move.spring(own, "x", math.clamp(s.jolt.Z * 0.07, -10, 10), 13, 0.2, s.dt)
					-- It cannot keep still before it comes.
					local near = math.max(0, math.sin(t * 0.9)) ^ 6
					return Move.turn(x, 0, 2 * math.sin(t * 1.4) + 4 * near * math.sin(t * 27))
				end
				local out = if s.event == "use"
						or s.event == "gift"
						or s.event == "launch"
					then math.clamp(1 - math.abs(s.since - 0.85) / 0.85, 0, 1)
					else 0
				local peep = if out > 0 then 0 else math.clamp(math.sin(t * 0.9 + 2.4) * 5 - 3.8, 0, 1)
				local goal = if out > 0 then math.min(1, out * 4) else 0.27 * peep
				local up = math.max(Move.spring(own, "up" .. i, goal, 17, 0.24, s.dt), 0)
				if i == 2 then
					return Move.turn(math.min(up * 150, 112), 0, 0)
				elseif i == 6 then
					return Move.turn((t * 50 + 700 * up) % 360, 0, 0)
				end
				-- Two coils and the one who sits on them.
				local share = (i - 2) / 3
				local sway = up * share
				return CFrame.new(0.09 * sway * math.sin(t * 7), 0.92 * up * share, 0)
					* Move.turn(0, 0, 15 * sway * math.sin(t * 7 - i * 0.5))
			end,
		})
		local box =
			Shape.box(V(0.66, 0.64, 0.66), { round = 0.07, steps = if far then 1 else 2, colour = c.accent })
		Cut.split(box, function(x, y, z)
			-- Lozenges all around, dark inside.
			local side = if math.abs(z) > math.abs(x) then x else z
			local u, v = (side / 0.22 + y / 0.22) % 1, (side / 0.22 - y / 0.22) % 1
			return if math.abs(y) > 0.27
				then -1
				else (if (u < 0.5) == (v < 0.5)
					then math.min(
						math.abs(u - 0.25 - (if u > 0.5 then 0.5 else 0)) * -1 + 0.25,
						math.abs(v - 0.25 - (if v > 0.5 then 0.5 else 0)) * -1 + 0.25
					) * 0.15
					else -0.02)
		end, mix(c.second, 0xFFFFFF, 0.2))
		Cut.split(box, function(x, y, z)
			return if y < 0.3 then -1 else 0.265 - math.max(math.abs(x), math.abs(z))
		end, 0x241A3A)
		Cut.split(box, function(x, y, z)
			return if z > 0 or math.abs(y) > 0.2 then -1 else 0.16 - math.sqrt(x * x + y * y)
		end, c.metal or 0xFFD34D)
		Cut.split(box, function(x, y, z)
			-- A question mark.
			if z > 0 then
				return -1
			end
			local hook = 0.022 - math.abs(math.sqrt(x * x + (y - 0.045) ^ 2) - 0.055)
			local cut = if x > 0 and y < 0.045 then -1 else hook
			return math.max(
				cut,
				math.min(0.02 - math.abs(x), 0.03 - math.abs(y + 0.03)),
				0.026 - math.sqrt(x * x + (y + 0.095) ^ 2)
			)
		end, w.ink)
		held:Put(
			box,
			{ name = "box", finish = "matt", far = true, line = 0.034, at = CFrame.new(0, 0.52, 0) },
			2
		)
		local lid = Shape.box(
			V(0.72, 0.1, 0.72),
			{ round = 0.04, steps = if far then 1 else 2, colour = mix(c.accent, w.ink, 0.15) }
		)
		Cut.split(lid, function(x, _, z)
			return math.max(math.abs(x), math.abs(z)) - 0.3
		end, c.metal or 0xFFD34D)
		held:Put(
			lid,
			{ name = "lid", finish = "matt", far = true, line = 0.03, at = CFrame.new(0, 0.88, 0) },
			3
		)
		if not far then
			for i = 1, 2 do
				local turn = {}
				for n = 0, 12 do
					local a = n / 12 * 2 * math.pi
					turn[n + 1] =
						V(math.cos(a) * 0.14, 0.54 + n / 12 * 0.1 + (i - 1) * 0.02, math.sin(a) * 0.14)
				end
				held:Put(
					Shape.tube(turn, 0.026, { sides = 5, colour = 0xC9CEDF }),
					{ name = "spring", finish = "satin", line = 0.012 },
					i + 3
				)
			end
		end
		local fur = mix(c.second, 0x8C4BE0, 0.3)
		local head = Shape.ball(V(0.46, 0.42, 0.44), if far then 2 else 4, 2)
		head:Paint(fur)
		Held.face(
			w,
			head,
			{ at = Vector2.new(0, 0.04), size = 0.36, eyes = "wide", mouth = "grin", wide = 0.36, grin = 0.4 }
		)
		held:Put(
			head,
			{ name = "head", finish = "satin", far = true, line = 0.026, at = CFrame.new(0, 0.62, 0) },
			6
		)
		for side = -1, 1, 2 do
			held:Put(
				Shape.lathe(
					{ { 0.05, 0 }, { 0.035, 0.07 }, { 0, 0.13 } },
					{ sides = if far then 4 else 7, smooth = 2, colour = 0xFFF2D0 }
				),
				{
					name = "horn",
					finish = "matt",
					line = 0.016,
					at = CFrame.new(side * 0.12, 0.77, 0) * CFrame.Angles(0, 0, math.rad(-side * 22)),
				},
				6
			)
		end
		local crank = Shape.tube(
			{ V(0.3, 0.5, 0), V(0.44, 0.5, 0), V(0.44, 0.66, 0), V(0.54, 0.66, 0) },
			0.028,
			{ sides = 6, colour = 0xC9CEDF }
		)
		crank:Add(Shape.ball(0.12, if far then 1 else 2, 2):Paint(c.metal or 0xFFD34D), V(0.56, 0.66, 0))
		held:Put(crank, { name = "crank", finish = "satin", line = 0.018 }, 7)
	end,
}
