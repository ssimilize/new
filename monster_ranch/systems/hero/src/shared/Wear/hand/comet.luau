--!native
--[[
	Comet on a Leash: it was never tame, only friendly. It tears around her hand like a dog that sees the sea, and hangs its tail behind it.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "comet",
	slot = "hand",
	name = "Comet on a Leash",
	tier = 5,
	sound = "whoosh",
	channels = { "glow", "accent", "metal" },
	way = { kind = "book", n = 90 },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local LONG = 1.5
		local held
		held = Held.new(w, {
			lean = 6,
			bones = {
				{ at = V(0, 0.12, 0) },
				{ at = V(0, 0.12 + LONG, 0), from = 2 },
				{ at = V(0, 0.12 + LONG, 0.2), from = 3 },
				{ at = V(0, 0.12 + LONG, 0.62), from = 4 },
				{ at = V(0, 0.12 + LONG, 1.0), from = 5 },
			},
			move = function(i, s)
				local own = s.own
				if i == 1 then
					-- Called by its name it cannot stand still.
					own.more = (own.more or 0) + s.dt * 2.8 * Held.swell(s, 2)
				end
				local t = s.time + (own.more or 0)
				local function way(at: number): Vector3
					-- Around and up and down; now and then it stops and looks.
					local x = 0.86 * math.sin(at * 1.7) + 0.24 * math.sin(at * 4.3)
					local z = 0.5 * math.cos(at * 1.7) - 0.24
					local y = 0.72 + 0.4 * math.sin(at * 2.6)
					return V(math.max(x + 0.76, 0.34), y, z).Unit
				end
				if i == 1 then
					local goal = way(t)
					own.way = goal
					return held:Level(s, 12, 0.5, 6) * Move.to(goal)
				elseif i == 2 then
					-- Its nose goes where it runs.
					local ahead = way(t + 0.09) - own.way
					local turn = CFrame.lookAt(Vector3.zero, ahead + V(0, 0, -0.012))
					return Move.to(own.way).Rotation:Inverse() * turn
				end
				local swing = own["tail" .. i] or Vector3.zero
				local speed = way(t + 0.05 - i * 0.06) - way(t - i * 0.06)
				swing = swing:Lerp(speed * 90, math.min(1, s.dt * 9))
				own["tail" .. i] = swing
				return Move.turn(9 * math.sin(t * 9 - i * 1.3), 12 * math.sin(t * 7.5 - i * 1.1), 0)
			end,
		})
		held:Rod(
			c.accent,
			0,
			1,
			0.05,
			{ points = { V(0.1, -0.16, 0), V(0, -0.34, 0), V(-0.1, -0.16, 0), V(0, 0.12, 0) }, smooth = 3 }
		)
		held:Rod(
			c.accent,
			0.1,
			0.1 + LONG - 0.16,
			0.034,
			{ stripe = c.metal or 0xFFD34D, pitch = 0.3, wide = 0.3, name = "leash" },
			2
		)
		local HIGH = 0.12 + LONG
		-- The collar with its tag, then the comet itself.
		local pale = mix(c.glow, 0xFFFFFF, 0.42)
		local body = Shape.ball(V(0.56, 0.52, 0.56), if far then 3 else 5, 2)
		body:Paint(pale)
		Cut.split(body, function(x, y, z)
			return z - 0.06 + 0.05 * math.sin(math.atan2(y, x) * 7)
		end, mix(c.glow, 0xFFFFFF, 0.08))
		Held.face(
			w,
			body,
			{ at = Vector2.new(0, 0.01), size = 0.34, eyes = "wide", mouth = "open", wide = 0.42 }
		)
		held:Put(
			body,
			{ name = "comet", finish = "shine", far = true, line = 0.03, at = CFrame.new(0, HIGH, 0) },
			3
		)
		for side = -1, 1, 2 do
			local ear = Shape.lathe(
				{ { 0.1, 0 }, { 0.07, 0.14 }, { 0, 0.3 } },
				{ sides = if far then 4 else 8, smooth = 2, colour = mix(c.glow, 0xFFFFFF, 0.08) }
			)
			held:Put(ear, {
				name = "ear",
				finish = "shine",
				line = 0.024,
				at = CFrame.new(side * 0.17, HIGH + 0.16, 0.03)
					* CFrame.Angles(math.rad(26), 0, math.rad(-side * 24)),
			}, 3)
		end
		-- A tail of three tongues, each part later than the one before.
		local TAIL = { { 0.22, 0.17, 0.12, 0.66 }, { 0.17, 0.12, 0.54, 1.05 }, { 0.12, 0, 0.94, 1.5 } }
		for i, row in TAIL do
			local colour = if i == 1
				then mix(c.glow, 0xFFFFFF, 0.1)
				elseif i == 2 then mix(c.accent, 0xFFFFFF, 0.5)
				else c.accent
			for k = -1, 1 do
				if k ~= 0 and (far or i == 3) then
					continue
				end
				local x = k * 0.13
				local tongue = Shape.tube({
					V(x, HIGH + 0.02 * k, row[3]),
					V(x * 1.4, HIGH + 0.03, (row[3] + row[4]) / 2),
					V(x * 1.7, HIGH, row[4] - math.abs(k) * 0.12),
				}, {
					row[1] * (1 - 0.3 * math.abs(k)),
					(row[1] + row[2]) / 2 * (1 - 0.35 * math.abs(k)),
					row[2] * (1 - 0.5 * math.abs(k)),
				}, {
					sides = if far then 5 else 9,
					smooth = if far then 1 else 3,
					cap = "round",
					colour = colour,
				})
				held:Put(tongue, { name = "tail", finish = "shine", far = true, line = 0.026 }, i + 3)
			end
		end
		held:Spot("comet", V(0, HIGH, 0.4), 4)
	end,
}
