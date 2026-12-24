--!native
--[[
	Bad Idea: a cactus, happy to have been given a balloon. Nobody has the heart to tell it.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "badidea",
	slot = "friend",
	name = "Bad Idea",
	tier = 3,
	sound = "squeak",
	channels = { "accent" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local far = w.far

		local held = Held.friend(w, {
			swing = 12,
			bones = { { at = V(0, 0.42, 0) }, { at = V(0, 0.88, 0), from = 2 } },
			move = function(i, s)
				local t = s.time
				local x = Move.spring(s.own, i, math.clamp(s.air.Z * 1.1, -24, 24), 6, 0.2, s.dt)
				local z = Move.spring(s.own, -i, math.clamp(-s.air.X * 1.1, -24, 24), 6, 0.2, s.dt)
				return Move.turn(x + 3 * math.sin(t * 1.3), 0, z + 5 * math.sin(t * 1.1 + i))
			end,
		})
		held:Put(
			Shape.lathe({
				{ 0, -0.46 },
				{ 0.15, -0.45 },
				{ 0.2, -0.24 },
				{ 0.24, -0.23 },
				{ 0.24, -0.15 },
				{ 0, -0.15 },
			}, { sides = if far then 8 else 16, smooth = 1, colour = 0xD9763F }),
			{ name = "pot", finish = "matt", far = true, line = 0.024 }
		)
		local green = 0x55B86A
		local cactus = Shape.lathe(
			{ { 0.13, -0.2 }, { 0.19, -0.05 }, { 0.2, 0.16 }, { 0.13, 0.32 }, { 0, 0.37 } },
			{ sides = if far then 8 else 16, smooth = if far then 1 else 3, colour = green }
		)
		Cut.split(cactus, function(x, _, z)
			local a = math.atan2(z, x) / (2 * math.pi) * 9
			return 0.012 - math.abs(a % 1 - 0.5) * 0.12
		end, 0x3C9455)
		Held.face(
			w,
			cactus,
			{ at = Vector2.new(0, 0.06), size = 0.32, eyes = "happy", mouth = "open", wide = 0.34 }
		)
		held:Put(cactus, { name = "cactus", finish = "satin", far = true, line = 0.026 })
		for side = -1, 1, 2 do
			held:Put(
				Shape.tube(
					{ V(side * 0.16, 0, 0), V(side * 0.3, 0.02, 0), V(side * 0.32, 0.18, 0) },
					{ 0.06, 0.07, 0.065 },
					{ sides = if far then 4 else 8, smooth = 2, cap = "round", colour = green }
				),
				{ name = "arm", finish = "satin", far = true, line = 0.022 }
			)
		end
		if not far then
			local thorns = Shape.new()
			for n = 0, 9 do
				local a, y = n * 2.399, -0.02 + (n % 5) * 0.07
				if math.sin(a) > -0.75 then
					thorns:Add(
						Shape.lathe({ { 0.012, 0 }, { 0, 0.075 } }, { sides = 3, colour = 0xFFFBE8 }),
						CFrame.new(math.cos(a) * 0.19, y, math.sin(a) * 0.19)
							* CFrame.lookAt(Vector3.zero, V(math.cos(a), 0.1, math.sin(a)))
							* CFrame.Angles(math.rad(-90), 0, 0)
					)
				end
			end
			held:Put(thorns, { name = "thorns", finish = "night", line = false })
		end
		held:Put(
			Shape.slab(Shape.Outline.star(5, 0.09, 0.05, 0.5), 0.05, { puff = 0.02, colour = 0xFF7FB0 }),
			{
				name = "flower",
				finish = "matt",
				line = 0.016,
				at = CFrame.new(-0.05, 0.37, -0.06) * CFrame.Angles(math.rad(-50), 0, 0),
			}
		)
		held:Rod(0xF7F0DF, 0.36, 0.86, 0.013, { line = 0.012, name = "string" }, 2)
		local balloon = Shape.lathe({
			{ 0, 0.82 },
			{ 0.05, 0.84 },
			{ 0.03, 0.88 },
			{ 0.2, 1.02 },
			{ 0.28, 1.2 },
			{ 0.22, 1.4 },
			{ 0, 1.48 },
		}, { sides = if far then 8 else 16, smooth = if far then 1 else 3, colour = c.accent })
		held:Put(balloon, { name = "balloon", finish = "satin", far = true, line = 0.026 }, 3)
	end,
}
