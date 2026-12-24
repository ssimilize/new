--!native
--[[
	Fish of the Day: held by the tail and not happy about it. Now and then it remembers and flaps with all it has.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "fish",
	slot = "hand",
	name = "Fish of the Day",
	tier = 3,
	sound = "splat",
	channels = { "accent", "second" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.new(w, {
			bones = {
				{ at = V(0, 0.25, 0) },
				{ at = V(0, 0.72, 0), from = 2 },
				{ at = V(0, 1.2, 0), from = 3 },
				{ at = V(0, 0.95, 0.12), from = 3 },
			},
			move = function(i, s)
				-- Every few seconds: a fit.
				local t = s.time % 4.6
				local fit =
					math.max(if t < 1.5 then math.sin(t / 1.5 * math.pi) else 0, 1.5 * Held.swell(s, 1.6))
				local flap = 30 * fit * math.sin(s.time * 21 - i * 1.15)
				local limp = Move.spring(s.own, i, math.clamp(-s.jolt.Z * 0.09, -14, 14), 8, 0.14, s.dt)
				if i == 4 then
					return Move.turn(20 * fit * math.sin(s.time * 30), 26 * math.sin(s.time * 3), 0)
				end
				return Move.turn(
					limp + 3 * math.sin(s.time * 1.4 - i),
					0,
					flap + 3 * math.sin(s.time * 1.1 - i * 0.8)
				)
			end,
		})
		local back, belly = c.second, 0xFFF3DC
		local function scales(shape)
			Cut.split(shape, function(x, _, z)
				return -z - 0.1 + 0.03 * math.sin(x * 14)
			end, belly)
			if not far then
				Cut.split(shape, function(x, y, z)
					if z < -0.09 then
						return -1
					end
					local row = y * 7.5
					local u = (x * 7.5 + (row // 1 % 2) * 0.5) % 1 - 0.5
					local v = row % 1
					return 0.014 - math.abs(math.sqrt(u * u + v * v) - 0.55) * 0.13
				end, mix(back, w.ink, 0.3))
			end
		end
		-- Three parts that sit in each other like the rings of a toy snake.
		local function part(rows, bone)
			local shape = Shape.lathe(
				rows,
				{ sides = if far then 8 else 16, smooth = if far then 1 else 3, colour = back }
			)
			shape:Scale(0.72, 1, 1)
			scales(shape)
			return shape, bone
		end
		local tail, one = part({ { 0, -0.05 }, { 0.09, 0 }, { 0.17, 0.3 }, { 0.27, 0.62 }, { 0, 0.8 } }, 2)
		held:Put(tail, { name = "body", finish = "satin", far = true, line = 0.03 }, one)
		local middle, two = part({ { 0, 0.5 }, { 0.25, 0.6 }, { 0.37, 0.95 }, { 0.36, 1.2 }, { 0, 1.35 } }, 3)
		held:Put(middle, { name = "body", finish = "satin", far = true, line = 0.03 }, two)
		local head = Shape.lathe({
			{ 0, 1.02 },
			{ 0.33, 1.08 },
			{ 0.37, 1.24 },
			{ 0.32, 1.5 },
			{ 0.17, 1.68 },
			{ 0.12, 1.74 },
			{ 0, 1.7 },
		}, { sides = if far then 8 else 18, smooth = if far then 1 else 3, colour = back })
		head:Scale(0.86, 1, 1)
		scales(head)
		Held.face(
			w,
			head,
			{ at = Vector2.new(0, 1.36), size = 0.4, eyes = "wide", mouth = "open", wide = 0.42 }
		)
		held:Put(head, { name = "head", finish = "satin", far = true, line = 0.03 }, 4)
		local fin = Shape.slab(
			Shape.Outline.smooth({
				{ 0, 0 },
				{ 0.2, -0.18 },
				{ 0.36, -0.44 },
				{ 0.12, -0.36 },
				{ 0, -0.3 },
				{ -0.12, -0.36 },
				{ -0.36, -0.44 },
				{ -0.2, -0.18 },
			}, if far then 1 else 3),
			0.05,
			{ colour = c.accent }
		)
		held:Put(fin:Move(0, 0.03, 0), { name = "fin", finish = "matt", far = true, line = 0.026 })
		for side = -1, 1, 2 do
			local flipper =
				Shape.slab(Shape.Outline.leaf(0.36, 0.22, if far then 3 else 7), 0.04, { colour = c.accent })
			flipper:Turn(0, 0, -side * 112):Move(side * 0.24, 1, -0.06)
			held:Put(flipper, { name = "fin", finish = "matt", line = 0.024 }, 3)
		end
		local crest = Shape.slab(
			Shape.Outline.smooth(
				{ { 0, 0 }, { 0.2, 0.12 }, { 0.26, 0.38 }, { 0.12, 0.44 }, { 0, 0.52 } },
				if far then 1 else 3
			),
			0.045,
			{ colour = c.accent }
		)
		crest:Turn(0, -90, 0):Move(0, 0.72, 0.3)
		held:Put(crest, { name = "fin", finish = "matt", line = 0.024 }, 5)
	end,
}
