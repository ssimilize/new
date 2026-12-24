--!native
--[[
	Gulp's Little Cousin: eats socks only. Says it is a phase.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "gulpling",
	slot = "friend",
	name = "Gulp's Little Cousin",
	tier = 4,
	sound = "burp",
	channels = { "accent", "second" },
	way = { kind = "book", n = 60 },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.friend(w, {
			bones = { { at = V(0, -0.1, -0.2) }, { at = V(0.14, -0.3, 0) }, { at = V(-0.14, -0.3, 0) } },
			move = function(i, s)
				local t = s.time
				if i == 1 then
					local pant = Move.spring(s.own, "pant", math.clamp(s.speed * 1.4, 0, 28), 9, 0.2, s.dt)
					return Move.turn(6 * math.sin(t * 7) - pant, 0, 7 * math.sin(t * 3.1))
				end
				local step = math.sin(t * 6 + i * math.pi)
				return Move.turn(24 * step + math.min(s.speed, 24) * 1.4, 0, 0)
			end,
		})
		local coat = mix(c.second, 0x8C4BE0, 0.35)
		local body = Shape.ball(V(0.74, 0.7, 0.64), if far then 2 else 5, 2.2)
		body:Paint(coat)
		-- Spots on its back, a mouth from ear to ear.
		Cut.split(body, function(x, y, z)
			local u, v = math.atan2(x, z) * 2.4, y * 6.5 + 0.3
			local du, dv = (u + (v // 1) * 0.5) % 1 - 0.5, v % 1 - 0.5
			return if y < 0.02 and z < 0.05 then -1 else (0.2 - math.sqrt(du * du + dv * dv)) * 0.14
		end, mix(coat, 0xFFFFFF, 0.4))
		Held.face(w, body, {
			at = Vector2.new(0, 0.12),
			size = 0.56,
			eyes = "big",
			mouth = "grin",
			grin = 0.5,
			wide = 0.3,
			cheeks = false,
		})
		held:Put(body, { name = "body", finish = "satin", far = true, line = 0.03 })
		local tongue = Shape.tube(
			{ V(0.03, -0.08, -0.24), V(0.05, -0.16, -0.38), V(0.06, -0.3, -0.4) },
			{ 0.07, 0.08, 0.06 },
			{
				sides = if far then 4 else 9,
				smooth = if far then 1 else 3,
				flat = 0.45,
				cap = "round",
				colour = 0xFF7D9C,
			}
		)
		held:Put(tongue, { name = "tongue", finish = "satin", line = 0.02 }, 2)
		for side = -1, 1, 2 do
			held:Put(
				Shape.lathe(
					{ { 0.085, 0 }, { 0.06, 0.1 }, { 0, 0.22 } },
					{ sides = if far then 4 else 8, smooth = 2, colour = 0xFFF2D0 }
				),
				{
					name = "horn",
					finish = "matt",
					line = 0.02,
					far = true,
					at = CFrame.new(side * 0.21, 0.26, 0) * CFrame.Angles(0, 0, math.rad(-side * 24)),
				}
			)
			held:Put(
				Shape.ball(V(0.17, 0.13, 0.22), if far then 1 else 3, 2):Paint(c.accent),
				{ name = "foot", finish = "matt", line = 0.02, at = CFrame.new(side * 0.15, -0.36, -0.03) },
				if side == 1 then 3 else 4
			)
		end
	end,
}
