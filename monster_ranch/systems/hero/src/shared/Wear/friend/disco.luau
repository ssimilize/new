--!native
--[[
	Party of One: was left hanging when the last song ended. Now the party goes where it goes.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "disco",
	slot = "friend",
	name = "Party of One",
	tier = 4,
	sound = "fullbeat",
	channels = { "accent", "glow", "second", "metal" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.friend(w, {
			bones = { { at = V(0, 0, 0) }, { at = V(0, 0, 0) } },
			move = function(i, s)
				local t = s.time
				if i == 1 then
					-- In time: a nod on every beat.
					return Move.turn(0, 14 * math.sin(t * 2.1), 7 * math.sin(t * 4.2))
				end
				return Move.turn(12 * math.sin(t * 0.9), (t * 62) % 360, 10 * math.sin(t * 0.7))
			end,
		})
		local ball = Shape.ball(V(0.68, 0.68, 0.68), if far then 2 else 5, 2)
		local silver = mix(0xDDE4FF, c.second, 0.1)
		ball:Paint(silver)
		-- Mirrors: every one shows something else of the room.
		local function mirror(x: number, y: number, z: number): (number, number, number)
			local up = math.asin(math.clamp(y / 0.34, -1, 1)) / math.pi * 11
			local row = math.floor(up)
			local many = math.max(3, math.floor(20 * math.cos((row + 0.5) / 11 * math.pi) + 0.5))
			local around = (math.atan2(z, x) / (2 * math.pi) + 0.5) * many
			local cell = math.floor(around)
			local edge = math.min(up - row, row + 1 - up, around - cell, cell + 1 - around)
			return edge, (cell * 7 + row * 13 + (cell * row) % 5) % 11, row
		end
		for n, colour in
			{
				mix(c.accent, 0xFFFFFF, 0.35),
				mix(c.glow, 0xFFFFFF, 0.25),
				0xFFFFFF,
				mix(c.second, 0xFFFFFF, 0.35),
			}
		do
			Cut.split(ball, function(x, y, z)
				local edge, what = mirror(x, y, z)
				return if what == n * 2 or what == n * 2 + 1 then edge * 0.09 else -0.05
			end, colour)
		end
		Cut.split(ball, function(x, y, z)
			return 0.006 - mirror(x, y, z) * 0.09
		end, 0x7C83B8)
		held:Put(ball, { name = "ball", finish = "satin", far = true, line = 0.028 }, 2)
		-- Sunglasses and a grin, and the ring it once hung on.
		for side = -1, 1, 2 do
			held:Put(
				Shape.slab(
					Shape.Outline.rect(0.24, 0.17, 0.07, 3),
					0.05,
					{ round = 0.015, steps = 1, colour = 0x241A3A }
				),
				{
					name = "glasses",
					finish = "satin",
					line = 0.018,
					far = true,
					at = CFrame.new(side * 0.135, 0.06, -0.33) * CFrame.Angles(0, math.rad(-side * 16), 0),
				},
				2
			)
		end
		held:Put(
			Shape.tube(
				{ V(-0.1, -0.1, -0.33), V(0, -0.155, -0.335), V(0.1, -0.1, -0.33) },
				{ 0.012, 0.024, 0.012 },
				{ sides = 5, smooth = 3, cap = "round", colour = 0x241A3A }
			),
			{ name = "grin", finish = "night", line = false },
			2
		)
		held:Put(
			Shape.lathe(
				{ { 0, 0.32 }, { 0.09, 0.33 }, { 0.08, 0.41 }, { 0, 0.42 } },
				{ sides = if far then 6 else 12, colour = c.metal or 0xF2B63C }
			),
			{ name = "cap", finish = "satin", line = 0.018 },
			2
		)
		if not far then
			local rays = Shape.new()
			for n = 0, 5 do
				local a = n / 6 * 2 * math.pi
				rays:Add(
					Shape.slab(Shape.Outline.star(4, 0.085, 0.024, 0), 0.02, {
						colour = if n % 2 == 0
							then mix(c.glow, 0xFFFFFF, 0.4)
							else mix(c.accent, 0xFFFFFF, 0.4),
					}),
					V(math.cos(a) * 0.56, 0.1 * math.sin(a * 2), math.sin(a) * 0.56)
				)
			end
			held:Put(rays, { name = "lights", finish = "glow", line = false }, 3)
		end
	end,
}
