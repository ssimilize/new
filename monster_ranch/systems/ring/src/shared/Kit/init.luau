--[[
	Ring, the things: the star that turns round a dizzy head. Not golden: gold is Big and nothing else.
]]

return {
	-- Whoever has won stands on it: a drum, 1 wide, its foot at the origin (client/Podium).
	["toon/ring_podium"] = function(make)
		local Shape = make.Shape
		local drum = Shape.lathe({
			{ 0, 0.26 },
			{ 0.44, 0.26, true },
			{ 0.47, 0.24 },
			{ 0.47, 0.205, true },
			{ 0.43, 0.2, true },
			{ 0.46, 0.05, true },
			{ 0.5, 0.045 },
			{ 0.5, 0, true },
			{ 0, 0 },
		}, { sides = 20, colour = 0xFFF4DC })
		drum:Paint(0x7FD6C6, function(_, y)
			return y > 0.255
		end)
		local step = math.pi / 10
		-- Every second panel of its side in pink: whole faces, so that the edge is crisp (Paint goes by corners).
		for i = 1, #drum.f, 3 do
			local x, y, z = 0, 0, 0
			for k = i, i + 2 do
				local n = drum.f[k]
				x, y, z = x + drum.x[n] / 3, y + drum.y[n] / 3, z + drum.z[n] / 3
			end
			if y > 0.06 and y < 0.19 and (math.atan2(z, x) + math.pi) // step % 2 == 0 then
				drum.c[i], drum.c[i + 1], drum.c[i + 2] = 0xFF8FB8, 0xFF8FB8, 0xFF8FB8
			end
		end
		return make.Craft.toon(drum, { unit = 1, line = 0.012, strokes = 0, shine = false, seed = 5 })
	end,

	-- The arrow somebody small holds up at the end: 1 wide, points to +x, the foot of its stick at the origin (client/Field).
	["toon/ring_sign"] = function(make)
		local Shape = make.Shape
		local arrow = Shape.slab({
			{ 0.56, 0 },
			{ 0.14, 0.34 },
			{ 0.14, 0.17 },
			{ -0.5, 0.19 },
			{ -0.46, -0.18 },
			{ 0.14, -0.17 },
			{ 0.14, -0.34 },
		}, 0.09, { colour = 0xFFF4DC })
		local points = {}
		for index = 0, 9 do
			local a, far = index / 10 * 2 * math.pi, if index % 2 == 0 then 0.15 else 0.075
			points[index + 1] = { -math.sin(a) * far, math.cos(a) * far }
		end
		for side = -1, 1, 2 do
			arrow:Add(
				Shape.slab(Shape.Outline.smooth(points, 1), 0.03, { puff = 0.2, colour = 0xFF5C93 }),
				-0.12,
				0,
				side * 0.05
			)
		end
		local sign = Shape.new()
		sign:Add(arrow, 0, 0.98, 0)
		sign:Add(
			Shape.tube(
				{ { 0, 0, 0 }, { 0.01, 0.45, 0 }, { 0, 0.84, 0 } },
				0.035,
				{ sides = 7, smooth = 1, colour = 0xB97A4B }
			)
		)
		return make.Craft.toon(sign, { unit = 1.2, line = 0.022, strokes = 0, shine = false, seed = 3 })
	end,

	["toon/ring_star"] = function(make)
		local Shape = make.Shape
		local points = {}
		for index = 0, 9 do
			local a, far = index / 10 * 2 * math.pi, if index % 2 == 0 then 1 else 0.52
			points[index + 1] = { -math.sin(a) * far, math.cos(a) * far }
		end
		local star =
			Shape.slab(Shape.Outline.smooth(points, 2), 0.42, { puff = 0.3, rings = 2, colour = 0xFF5C93 })
		star:Add(Shape.ball(Vector3.new(0.5, 0.5, 0.2), 1):Paint(0xFFFFFF), -0.2, 0.22, 0.24)
		return make.Craft.toon(star, { unit = 1.2, seed = 3 })
	end,
}
