--!native
--[[
	Express Mail: slow, but it has bought a propeller. The letter is for you, it says, and will be there soon.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "mailsnail",
	slot = "friend",
	name = "Express Mail",
	tier = 4,
	sound = "ding",
	channels = { "accent", "second", "glow", "metal" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.friend(w, {
			swing = 12,
			bones = {
				{ at = V(0.02, 0.52, 0.12) },
				{ at = V(0.09, 0.1, -0.3) },
				{ at = V(-0.09, 0.1, -0.3) },
				{ at = V(0, -0.2, -0.36) },
			},
			move = function(i, s)
				local t = s.time
				if i == 1 then
					s.own.spin = ((s.own.spin or 0) + s.dt * (900 + 30 * s.speed)) % 360
					return Move.turn(0, s.own.spin, 0)
				elseif i == 4 then
					return Move.turn(7 * math.sin(t * 2.4), 0, 8 * math.sin(t * 1.8))
				end
				return Move.turn(10 * Move.wave(t * 1.4, i), 0, 12 * Move.wave(t * 1.1, i + 2))
			end,
		})
		local skin = mix(c.glow, 0xFFE3B0, 0.7)
		local body = Shape.tube(
			{ V(0, -0.3, 0.46), V(0, -0.32, 0.1), V(0, -0.27, -0.16), V(0, -0.08, -0.3), V(0, 0.04, -0.32) },
			{ 0.03, 0.13, 0.15, 0.16, 0.14 },
			{ sides = if far then 6 else 12, smooth = if far then 1 else 3, cap = "round", colour = skin }
		)
		Held.face(
			w,
			body,
			{ at = Vector2.new(0, -0.03), size = 0.28, eyes = "none", mouth = "smile", front = -0.3 }
		)
		held:Put(body, { name = "body", finish = "satin", far = true, line = 0.024 })
		local shell = Shape.ball(V(0.42, 0.6, 0.6), if far then 2 else 4, 2)
		shell:Paint(c.accent)
		Cut.split(shell, function(_, y, z)
			local r, a = math.sqrt(y * y + z * z), math.atan2(y, z) / (2 * math.pi)
			return 0.026 - math.abs((r / 0.13 + a) % 1 - 0.5) * 0.13
		end, mix(c.accent, 0xFFFFFF, 0.6))
		held:Put(
			shell,
			{ name = "shell", finish = "satin", far = true, line = 0.028, at = CFrame.new(0, 0.05, 0.12) }
		)
		held:Put(
			Shape.tube(
				{ V(0, 0.33, 0.12), V(0, 0.54, 0.12) },
				0.024,
				{ sides = 5, colour = c.metal or 0xF2B63C }
			),
			{ name = "mast", finish = "satin", line = 0.014 }
		)
		local rotor = Shape.new()
		for n = 0, 2 do
			rotor:Add(
				Shape.box(
					V(0.34, 0.025, 0.1),
					{ round = 0.01, steps = 1, colour = if n == 0 then c.accent else c.second }
				),
				CFrame.Angles(0, n * 2 * math.pi / 3, 0) * CFrame.new(0.19, 0, 0) * CFrame.Angles(0.25, 0, 0)
			)
		end
		held:Put(
			rotor,
			{ name = "rotor", finish = "matt", far = true, line = 0.018, at = CFrame.new(0, 0.55, 0.12) },
			2
		)
		for side = -1, 1, 2 do
			local bone = if side == 1 then 3 else 4
			held:Put(
				Shape.tube(
					{ V(side * 0.07, 0.08, -0.32), V(side * 0.12, 0.3, -0.36) },
					{ 0.035, 0.03 },
					{ sides = if far then 4 else 6, colour = skin }
				),
				{ name = "stalk", finish = "satin", line = 0.016, far = true },
				bone
			)
			local eye = Shape.ball(0.17, if far then 1 else 2, 2)
			eye:Paint(0xFFFFFF)
			Cut.split(eye, function(x, y, z)
				return if z > 0 then -1 else 0.052 - math.sqrt((x + side * 0.01) ^ 2 + y * y)
			end, w.ink)
			held:Put(eye, {
				name = "eye",
				finish = "satin",
				line = 0.02,
				far = true,
				at = CFrame.new(side * 0.13, 0.35, -0.37),
			}, bone)
		end
		local letter = Shape.box(V(0.4, 0.26, 0.04), { round = 0.012, steps = 1, colour = 0xFFFDF4 })
		Cut.split(letter, function(x, y, z)
			return if z > 0
				then -1
				else math.min(0.012 - math.abs(y - 0.12 + (0.2 - math.abs(x)) * 0.75), y + 0.05)
		end, 0xC7B99C)
		Cut.split(letter, function(x, y, z)
			local u, v = x / 0.055, (y + 0.02) / 0.055
			return if z > 0 then -1 else (1 - (u * u + (v - math.sqrt(math.abs(u)) * 0.7) ^ 2)) * 0.03
		end, 0xFF4F6B)
		held:Put(letter, {
			name = "letter",
			finish = "matt",
			far = true,
			line = 0.02,
			at = CFrame.new(0, -0.27, -0.44) * CFrame.Angles(math.rad(-8), 0, 0),
		}, 5)
	end,
}
