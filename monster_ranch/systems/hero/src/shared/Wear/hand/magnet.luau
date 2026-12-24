--!native
--[[
	Magnetic Personality: everything loves it. It has a bolt, a spoon, a key, and no idea whose they are.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "magnet",
	slot = "hand",
	name = "Magnetic Personality",
	tier = 3,
	sound = "clank",
	channels = { "accent", "second", "glow", "metal" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local BITS = if far then 2 else 4
		local bones = { { at = V(0, 0.3, 0) }, { at = V(0, 1.12, 0), from = 2 } }
		for i = 1, BITS do
			bones[i + 2] = { at = V(0, 1.12, 0), from = 2 }
		end
		local held = Held.new(w, {
			lean = 6,
			bones = bones,
			move = function(i, s)
				local t, pull = s.time, Held.swell(s, 1.4)
				if i == 1 then
					local z = Move.spring(s.own, "z", math.clamp(s.turn * 0.06, -12, 12), 12, 0.2, s.dt)
					return Move.turn(
						0,
						6 * math.sin(t * 0.9),
						z + 3 * math.sin(t * 1.3) + 5 * pull * math.sin(t * 41)
					)
				elseif i == 2 then
					-- The spark jumps, it does not swing.
					local hop = (t * 11) // 1
					return CFrame.new(0, 0.07 * math.sin(hop * 5), 0)
						* Move.turn((hop * 137) % 360, 0, 6 * math.sin(hop * 3))
				end
				local a = t * (1.1 + 0.2 * i) + i * 1.7
				local out = 0.55 - 0.4 * pull + 0.06 * math.sin(t * 2 + i)
				return CFrame.new(
					math.cos(a) * out,
					0.24 + 0.2 * math.sin(t * 1.6 + i * 2) - 0.16 * pull,
					math.sin(a) * out * 0.75
				) * Move.turn(t * 70 + i * 50, t * 40, 0)
			end,
		})
		held:Rod(
			mix(w.ink, c.second, 0.3),
			-0.4,
			0.24,
			0.075,
			{ name = "grip", stripe = c.second, pitch = 0.22, wide = 0.4 }
		)
		local bow = Shape.tube({
			V(0.36, 1.1, 0),
			V(0.36, 0.72, 0),
			V(0.25, 0.44, 0),
			V(0, 0.32, 0),
			V(-0.25, 0.44, 0),
			V(-0.36, 0.72, 0),
			V(-0.36, 1.1, 0),
		}, 0.15, { sides = if far then 6 else 14, smooth = if far then 2 else 5, colour = c.accent })
		Cut.split(bow, function(_, y)
			return y - 0.9
		end, 0xEEF0FA)
		Cut.split(bow, function(_, y)
			return 0.014 - math.abs(y - 0.9)
		end, w.ink)
		Held.face(
			w,
			bow,
			{ at = Vector2.new(0, 0.36), size = 0.24, eyes = "happy", mouth = "smile", wide = 0.5 }
		)
		held:Put(bow, { name = "magnet", finish = "satin", far = true, line = 0.032 }, 2)
		held:Put(
			Shape.slab({
				{ -0.22, 0.02 },
				{ -0.1, 0.09 },
				{ -0.03, -0.02 },
				{ 0.09, 0.07 },
				{ 0.22, 0 },
				{ 0.1, -0.03 },
				{ 0.02, -0.1 },
				{ -0.08, 0.01 },
			}, 0.035, { colour = mix(c.glow, 0xFFFFFF, 0.4) }),
			{ name = "spark", finish = "glow", line = false, at = CFrame.new(0, 1.08, 0) },
			3
		)
		local bits = {
			function()
				local nut = Shape.slab(
					Shape.Outline.gear(6, 0.1, 0.075),
					0.07,
					{ round = 0.012, steps = 1, colour = 0xC9CEDF }
				)
				Cut.split(nut, function(x, y)
					return 0.042 - math.sqrt(x * x + y * y)
				end, 0x5B5F78)
				return nut
			end,
			function()
				local spoon = Shape.ball(V(0.12, 0.17, 0.04), 2, 2):Paint(0xE3E6F2)
				spoon:Move(0, 0.13, 0)
				spoon:Add(
					Shape.box(V(0.03, 0.26, 0.025), { round = 0.01, steps = 1, colour = 0xE3E6F2 }),
					V(0, -0.06, 0)
				)
				return spoon
			end,
			function()
				local key =
					Shape.slab(Shape.Outline.circle(0.075, 10), 0.035, { colour = c.metal or 0xFFD34D })
				Cut.split(key, function(x, y)
					return 0.03 - math.sqrt(x * x + y * y)
				end, w.ink)
				key:Add(
					Shape.box(V(0.03, 0.2, 0.03), { round = 0.008, steps = 1, colour = c.metal or 0xFFD34D }),
					V(0, -0.15, 0)
				)
				key:Add(
					Shape.box(V(0.07, 0.03, 0.03), { round = 0.008, steps = 1, colour = c.metal or 0xFFD34D }),
					V(0.035, -0.22, 0)
				)
				return key
			end,
			function()
				local bolt = Shape.lathe({
					{ 0, 0.12 },
					{ 0.075, 0.12 },
					{ 0.075, 0.06 },
					{ 0.035, 0.06 },
					{ 0.03, -0.13 },
					{ 0, -0.13 },
				}, { sides = 6, colour = 0xAEB4CB })
				return bolt
			end,
		}
		for i = 1, BITS do
			held:Put(
				bits[i](),
				{ name = "bit", finish = "satin", line = 0.016, at = CFrame.new(0, 1.12, 0) },
				i + 3
			)
		end
	end,
}
