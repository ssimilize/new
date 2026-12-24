--!native
--[[
	Toast of the Town: jumped out of the toaster and never came down again.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "crumb",
	slot = "friend",
	name = "Toast of the Town",
	tier = 1,
	sound = "pop",
	channels = { "accent", "second" },
	make = function(w)
		local Shape, Move, Cut = w.Shape, w.Move, w.Cut
		local far = w.far

		local held = Held.friend(w, {
			bones = { { at = V(0.28, 0.05, 0.06) }, { at = V(-0.28, 0.05, 0.06) } },
			move = function(i, s)
				local side = if i == 1 then 1 else -1
				return Move.turn(0, -side * 16, side * (10 + 34 * math.sin(s.time * 17)))
			end,
		})
		local bread = Shape.slab(
			Shape.Outline.smooth({
				{ -0.28, -0.34 },
				{ 0.28, -0.34 },
				{ 0.31, -0.28 },
				{ 0.3, 0.08 },
				{ 0.38, 0.2 },
				{ 0.3, 0.34 },
				{ 0, 0.37 },
				{ -0.3, 0.34 },
				{ -0.38, 0.2 },
				{ -0.3, 0.08 },
				{ -0.31, -0.28 },
			}, if far then 1 else 2),
			0.17,
			{ puff = 0.02, round = 0.05, steps = if far then 1 else 2, colour = 0xD48A3F }
		)
		Cut.split(bread, function(x, y, z)
			local top = 1 - math.sqrt((x / 0.32) ^ 2 + ((y - 0.17) / 0.14) ^ 2)
			local low = 0.05
				- math.sqrt(math.max(math.abs(x) - 0.2, 0) ^ 2 + math.max(math.abs(y + 0.06) - 0.2, 0) ^ 2)
			return if math.abs(z) < 0.05 then -1 else math.max(top * 0.14, low)
		end, 0xFFE2A6)
		Held.face(w, bread, { at = Vector2.new(0, -0.05), size = 0.4, eyes = "dot", mouth = "smile" })
		held:Put(bread, { name = "toast", finish = "matt", far = true, line = 0.028 })
		local butter =
			Shape.box(V(0.24, 0.13, 0.08), { round = 0.035, steps = if far then 1 else 2, colour = 0xFFD84D })
		Cut.split(butter, function(x, y)
			return y - 0.02 + 0.03 * math.sin(x * 20)
		end, 0xFFF0A0)
		held:Put(butter, {
			name = "butter",
			finish = "matt",
			line = 0.02,
			at = CFrame.new(0.06, 0.26, -0.1) * CFrame.Angles(0, 0, math.rad(-12)),
		})
		for side = -1, 1, 2 do
			local wing = Shape.slab(
				Shape.Outline.smooth({
					{ 0, 0.05 },
					{ 0.16, 0.2 },
					{ 0.4, 0.27 },
					{ 0.36, 0.14 },
					{ 0.38, 0.05 },
					{ 0.24, 0.03 },
					{ 0.2, -0.06 },
					{ 0.06, -0.05 },
				}, if far then 1 else 2),
				0.045,
				{ colour = 0xFFFFFF }
			)
			if side < 0 then
				Cut.mirror(wing)
			end
			held:Put(wing, {
				name = "wing",
				finish = "matt",
				far = true,
				line = 0.022,
				at = CFrame.new(side * 0.3, 0.02, 0.03),
			}, if side == 1 then 2 else 3)
		end
	end,
}
