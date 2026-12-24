--!native
--[[
	Pocket Dragon: guards a treasure of three buttons and a peppermint. Do not ask to see it.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "pocketdragon",
	slot = "friend",
	name = "Pocket Dragon",
	tier = 5,
	sound = "fire",
	channels = { "accent", "second", "metal" },
	way = { kind = "book", n = 120 },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.friend(w, {
			bones = {
				{ at = V(0.14, 0.06, 0.16) },
				{ at = V(-0.14, 0.06, 0.16) },
				{ at = V(0, 0.2, -0.06) },
				{ at = V(0, -0.24, 0.2) },
				{ at = V(0.02, -0.4, 0.4), from = 5 },
				{ at = V(0.05, -0.36, 0.62), from = 6 },
			},
			move = function(i, s)
				local t = s.time
				if i < 3 then
					local side = if i == 1 then 1 else -1
					s.own.beat = (s.own.beat or 0) + s.dt * (3.6 + math.min(s.speed, 24) * 0.14)
					local stroke = math.sin(s.own.beat)
					return Move.turn(0, -side * 24, side * (14 + 34 * stroke))
				elseif i == 3 then
					return Move.turn(5 * math.sin(t * 1.3), 12 * math.sin(t * 0.9), 6 * math.sin(t * 1.6))
				end
				local x = Move.spring(s.own, i, math.clamp(s.air.Y * 1.6, -24, 24), 8, 0.25, s.dt)
				return Move.turn(x + 5 * math.sin(t * 2 - i), 15 * math.sin(t * 2.6 - i * 0.9), 0)
			end,
		})
		local skin = mix(c.accent, 0xFFFFFF, 0.04)
		local belly, dark = mix(c.metal or 0xFFD34D, 0xFFFFFF, 0.5), mix(c.accent, c.second, 0.55)
		local body = Shape.lathe(
			{ { 0, -0.36 }, { 0.17, -0.33 }, { 0.24, -0.16 }, { 0.19, 0.06 }, { 0.12, 0.2 } },
			{ sides = if far then 7 else 15, smooth = if far then 1 else 3, colour = skin }
		)
		Cut.split(body, function(x, y, z)
			return if z > 0 then -1 else 0.13 - math.abs(x) - 0.12 * math.max(0, y)
		end, belly)
		Cut.split(body, function(x, y, z)
			return if z > 0
				then -1
				else math.min(
					0.008 - math.abs((y + 0.4) % 0.1 - 0.05),
					0.12 - math.abs(x) - 0.12 * math.max(0, y)
				)
		end, mix(belly, 0xC98A2B, 0.5))
		held:Put(body, { name = "body", finish = "satin", far = true, line = 0.024 })
		local head = Shape.puff(
			{ { 0, 0.38, -0.04, 0.27 }, { 0, 0.29, -0.24, 0.15 } },
			{ detail = if far then 2 else 5, blend = 0.08 }
		)
		head:Paint(skin)
		Cut.split(head, function(x, y, z)
			return if z > -0.2
				then -1
				else 0.02 - math.sqrt((math.abs(x) - 0.06) ^ 2 + ((y - 0.33) * 1.2) ^ 2)
		end, w.ink)
		Held.face(w, head, {
			at = Vector2.new(0, 0.39),
			size = 0.42,
			eyes = "big",
			mouth = false,
			wide = 0.42,
			front = -0.1,
		})
		Cut.split(head, function(x, y, z)
			return if z > -0.18
				then -1
				else math.min(0.012 - math.abs(y - 0.25 - 6 * x * x), 0.1 - math.abs(x))
		end, w.ink)
		held:Put(head, { name = "head", finish = "satin", far = true, line = 0.028 }, 4)
		for side = -1, 1, 2 do
			held:Put(
				Shape.tube(
					{ V(side * 0.13, 0.56, 0.02), V(side * 0.2, 0.68, 0.06), V(side * 0.2, 0.82, 0.02) },
					{ 0.055, 0.04, 0.008 },
					{ sides = if far then 4 else 7, smooth = 2, cap = "round", colour = 0xFFF2D0 }
				),
				{ name = "horn", finish = "matt", line = 0.018, far = true },
				4
			)
			local wing = Shape.slab({
				{ 0, 0.02 },
				{ 0.2, 0.34 },
				{ 0.62, 0.42 },
				{ 0.54, 0.24 },
				{ 0.6, 0.08 },
				{ 0.42, 0.08 },
				{ 0.4, -0.08 },
				{ 0.24, -0.02 },
				{ 0.12, -0.12 },
			}, 0.035, { colour = dark })
			Cut.split(wing, function(x, y)
				local bone = math.min(math.abs(y - 1.7 * x + 0.0), math.abs(y - 0.34 - 0.19 * (x - 0.2)))
				local rib = math.min(
					math.abs((y - 0.34) + 1.25 * (x - 0.2) - 0.0),
					math.abs((y - 0.34) + 2.2 * (x - 0.2))
				)
				return math.max(if x < 0.21 or y > 0.32 then 0.024 - bone else -1, 0.012 - rib * 0.6)
			end, skin)
			if side < 0 then
				Cut.mirror(wing)
			end
			held:Put(wing, {
				name = "wing",
				finish = "matt",
				far = true,
				line = 0.022,
				at = CFrame.new(side * 0.13, 0.05, 0.17),
			}, if side == 1 then 2 else 3)
			held:Put(
				Shape.ball(V(0.13, 0.11, 0.18), if far then 1 else 2, 2):Paint(skin),
				{ name = "foot", finish = "satin", line = 0.018, at = CFrame.new(side * 0.13, -0.36, -0.06) }
			)
		end
		local TAIL = {
			{ 0.13, 0.1, V(0, -0.24, 0.12), V(0.02, -0.4, 0.4) },
			{ 0.1, 0.07, V(0.02, -0.4, 0.38), V(0.05, -0.36, 0.62) },
		}
		for i, row in TAIL do
			held:Put(
				Shape.tube(
					{ row[3], row[4] },
					{ row[1], row[2] },
					{ sides = if far then 4 else 8, cap = "round", colour = skin }
				),
				{ name = "tail", finish = "satin", far = true, line = 0.022 },
				i + 4
			)
		end
		held:Put(
			Shape.slab({ { 0, -0.1 }, { 0.12, 0.02 }, { 0, 0.2 }, { -0.12, 0.02 } }, 0.05, { colour = dark }),
			{
				name = "tip",
				finish = "matt",
				line = 0.02,
				at = CFrame.new(0.05, -0.34, 0.68) * CFrame.Angles(math.rad(70), 0, 0),
			},
			7
		)
	end,
}
