--!native
--[[
	Fruit Call: a telephone that is a banana. It is not plugged in. It rings all the same.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "bananaphone",
	slot = "hand",
	name = "Fruit Call",
	tier = 1,
	sound = "bell",
	channels = { "accent", "second" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.new(w, {
			bones = { { at = V(0, 0.3, 0) }, { at = V(0, -0.3, 0) }, { at = V(0, -0.62, 0), from = 3 } },
			move = function(i, s)
				local t = s.time
				-- Rings by itself now and then: two short ones.
				local mine = t % 7
				local ring = math.max(
					if mine < 0.45 or (mine > 0.7 and mine < 1.15) then 1 else 0,
					1.6 * Held.swell(s, 1.4)
				)
				if i == 1 then
					-- Asked, it hops in her hand and wants to be picked up.
					local hop = Held.swell(s, 1.4) * math.abs(math.sin(s.since * 9))
					return CFrame.new(0, 0.02 * ring * math.abs(math.sin(t * 40)) + 0.2 * hop, 0)
						* Move.turn(-14 * hop, 0, 7 * ring * math.sin(t * 52) + 2 * math.sin(t * 1.2))
				end
				local x = Move.spring(
					s.own,
					"x" .. i,
					math.clamp(-s.jolt.Z * 0.12 + s.air.Z, -40, 40),
					7,
					0.13,
					s.dt
				)
				local z = Move.spring(s.own, "z" .. i, math.clamp(s.jolt.X * 0.12, -40, 40), 7, 0.13, s.dt)
				return Move.turn(x + 5 * math.sin(t * 1.5 - i), 0, z + 6 * math.sin(t * 1.2 - i))
			end,
		})
		local yellow = 0xFFD93B
		local fruit = Shape.tube(
			{
				V(0, -0.34, 0.1),
				V(0, -0.1, -0.02),
				V(0, 0.3, -0.12),
				V(0, 0.7, -0.08),
				V(0, 1.0, 0.08),
				V(0, 1.16, 0.2),
			},
			{ 0.09, 0.16, 0.2, 0.19, 0.12, 0.055 },
			{ sides = if far then 6 else 12, smooth = if far then 2 else 4, cap = "round", colour = yellow }
		)
		Cut.split(fruit, function(_, y)
			return math.max(-0.31 - y, y - 1.1)
		end, 0x7A4B2A)
		Cut.split(fruit, function(x, y)
			return 0.012 - math.abs(math.abs(x) - 0.14 + 0.2 * (y - 0.4) ^ 2)
		end, mix(yellow, 0xC98A1F, 0.6))
		Cut.split(fruit, function(x, y, z)
			-- Three rows of keys.
			if z > -0.1 or y < 0.2 or y > 0.56 or math.abs(x) > 0.12 then
				return -1
			end
			local u, v = (x + 0.12) % 0.08 - 0.04, (y - 0.2) % 0.09 - 0.045
			return 0.028 - math.sqrt(u * u + v * v)
		end, c.accent)
		Held.face(w, fruit, {
			at = Vector2.new(0, 0.77),
			size = 0.34,
			eyes = "dot",
			mouth = "smile",
			wide = 0.27,
			cheeks = false,
		})
		held:Put(fruit, { name = "banana", finish = "satin", far = true, line = 0.03 }, 2)
		-- A cord in curls, and the plug that is nowhere in.
		for i = 0, 1 do
			local curl = {}
			for n = 0, if far then 5 else 16 do
				local a = n * (if far then 1.7 else 1.25)
				curl[n + 1] = V(
					math.cos(a) * 0.05,
					-0.3 - 0.32 * i - 0.32 * n / (if far then 5 else 16),
					math.sin(a) * 0.05
				)
			end
			held:Put(
				Shape.tube(curl, 0.022, { sides = if far then 3 else 4, colour = c.second }),
				{ name = "cord", finish = "satin", line = 0.012, far = true },
				i + 3
			)
		end
		local plug = Shape.lathe(
			{ { 0, -0.92 }, { 0.05, -0.94 }, { 0.09, -1.0 }, { 0.09, -1.1 }, { 0, -1.11 } },
			{ sides = if far then 6 else 10, smooth = 1, colour = c.second }
		)
		for side = -1, 1, 2 do
			plug:Add(
				Shape.box(V(0.025, 0.11, 0.025), { round = 0.005, steps = 1, colour = 0xC9CEDF }),
				V(side * 0.04, -1.16, 0)
			)
		end
		held:Put(plug, { name = "plug", finish = "satin", line = 0.018 }, 4)
	end,
}
