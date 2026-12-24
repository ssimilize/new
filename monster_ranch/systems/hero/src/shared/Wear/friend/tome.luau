--!native
--[[
	Know-It-All: a book that flies by turning its own pages, and has something to say about everything.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "tome",
	slot = "friend",
	name = "Know-It-All",
	tier = 3,
	sound = "page",
	channels = { "accent", "metal", "second" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local far = w.far

		local held = Held.friend(w, {
			bones = { { at = V(0, 0, 0.05) }, { at = V(0, 0, 0.05) } },
			move = function(i, s)
				local side = if i == 1 then 1 else -1
				local fast = 5.2 + math.min(s.speed, 24) * 0.3
				s.own.beat = (s.own.beat or 0) + s.dt * fast * 0.5
				return Move.turn(0, side * (16 - 24 * math.sin(s.own.beat)), 0)
			end,
		})
		held:Put(
			Shape.tube(
				{ V(0, -0.33, 0.07), V(0, 0.33, 0.07) },
				0.05,
				{ sides = if far then 5 else 9, cap = "round", colour = c.metal or 0xF2B63C }
			),
			{ name = "spine", finish = "satin", far = true, line = 0.02 }
		)
		for side = -1, 1, 2 do
			local bone = if side == 1 then 2 else 3
			local cover = Shape.box(V(0.44, 0.68, 0.05), { round = 0.02, steps = 1, colour = c.accent })
			Cut.split(cover, function(x, y)
				return math.abs(x) + math.abs(y) - 0.5
			end, c.metal or 0xF2B63C)
			held:Put(cover, {
				name = "cover",
				finish = "matt",
				far = true,
				line = 0.026,
				at = CFrame.new(side * 0.24, 0, 0.05),
			}, bone)
			local page = Shape.box(V(0.37, 0.59, 0.09), { round = 0.02, steps = 1, colour = 0xFFF8E3 })
			Cut.split(page, function(x, y, z)
				-- Lines of writing under the face, and the edges of the leaves.
				if z > -0.03 then
					return 0.006 - math.abs(z % 0.024 - 0.012)
				end
				return math.min(0.009 - math.abs((y + 0.25) % 0.07 - 0.035), 0.13 - math.abs(x), -0.13 - y)
			end, 0xC9B68F)
			Held.face(w, page, {
				at = Vector2.new(-side * 0.2, 0.08),
				size = 0.44,
				eyes = "wide",
				mouth = false,
				wide = 0.42,
			})
			Cut.split(page, function(x, y, z)
				-- Its glasses: a ring for each eye.
				return if z > 0
					then -1
					else 0.014 - math.abs(math.sqrt((x + side * 0.015) ^ 2 + (y - 0.124) ^ 2) - 0.15)
			end, c.second)
			held:Put(page, {
				name = "page",
				finish = "matt",
				far = true,
				line = 0.022,
				at = CFrame.new(side * 0.215, 0, -0.01),
			}, bone)
		end
		held:Put(Shape.sheet(0.07, 0.3, { cells = { 1, 4 }, thick = 0.02, colour = 0xFF5F6B }), {
			name = "ribbon",
			finish = "matt",
			line = 0.014,
			thin = false,
			at = CFrame.new(0.03, -0.4, -0.02) * CFrame.Angles(math.rad(90), 0, 0),
		})
	end,
}
