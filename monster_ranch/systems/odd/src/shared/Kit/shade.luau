--[[
	Odd, the shadow of somebody who is not there. It lies on hills, so it comes in six pieces, one behind the other; each is 1 long (z 0..1),
	as wide as it is for a body that is 1 high, and flat.

	  odd/shade1 .. odd/shade5     feet to neck       odd/shade6     the head, 0.75 long at the chin's width, and ears twice as long as anybody has them
	  odd/shade_eyes               two eyes that lie in the head, open; the middle between them is the origin
	  odd/feet                     two pale prints: here one stands
]]

local NIGHT, LIGHT = 0x2A1A47, 0xFFD86B
local WIDE = { 0.29, 0.35, 0.385, 0.36, 0.28, 0.215 } -- half as wide at the joints between the pieces

local function wide(t: number): number -- 1..6, smooth through all joints
	local i = math.clamp(math.floor(t), 1, 5)
	local u = t - i
	local a, b = WIDE[i], WIDE[i + 1]
	local from = if i > 1 then (b - WIDE[i - 1]) / 2 else b - a
	local to = if i < 5 then (WIDE[i + 2] - a) / 2 else b - a
	local u2, u3 = u * u, u * u * u
	return (2 * u3 - 3 * u2 + 1) * a + (u3 - 2 * u2 + u) * from + (3 * u2 - 2 * u3) * b + (u3 - u2) * to
end

-- `rims`: the edges that catch the last light. None where two pieces meet, so it runs around the whole of it.
local function flat(make, line, rims)
	local Shape = make.Shape
	local slab = Shape.slab(line, 0.04, { colour = NIGHT }):Turn(90, 0, 0)
	local gold = nil
	for _, rim in rims do
		local path = {}
		for n, point in rim do
			path[n] = { point[1], 0.012, point[2] }
		end
		local tube = Shape.tube(path, 0.02, { sides = 5, smooth = 1, colour = LIGHT })
		gold = if gold then gold:Add(tube) else tube
	end
	return {
		make.Craft.piece(slab, "SmoothPlastic", { transparency = 0.3, tile = false }),
		make.Craft.piece(gold, "Neon", { tile = false }),
	}
end

local kit = {}

for n = 1, 5 do
	kit["odd/shade" .. n] = function(make)
		local line = {}
		if n == 1 then
			-- Two feet with light between them.
			line =
				{ { -0.27, 0 }, { -0.1, 0 }, { -0.06, 0.12 }, { -0.045, 0.55 }, { 0, 0.68 }, { 0.045, 0.55 } }
			table.insert(line, { 0.06, 0.12 })
			table.insert(line, { 0.1, 0 })
			table.insert(line, { 0.27, 0 })
		else
			line = { { -wide(n), 0 }, { wide(n), 0 } }
		end
		for step = if n == 1 then 1 else 1, 6 do
			table.insert(line, { wide(n + step / 6), step / 6 })
		end
		for step = 6, 1, -1 do
			table.insert(line, { -wide(n + step / 6), step / 6 })
		end
		local left, right = {}, {}
		for step = 0, 6 do
			table.insert(left, { -wide(n + step / 6), step / 6 })
			table.insert(right, { wide(n + step / 6), step / 6 })
		end
		return flat(make, line, { left, right })
	end
end

kit["odd/shade6"] = function(make)
	local half = make.Shape.Outline.smooth({
		{ 0.215, 0 },
		{ 0.36, 0.13 },
		{ 0.44, 0.34 },
		{ 0.46, 0.56 },
		{ 0.74, 1.12 },
		{ 0.72, 1.6 },
		{ 0.5, 1.5 },
		{ 0.2, 0.86 },
		{ 0.06, 0.74 },
	}, 3, true)
	local line = {}
	for _, point in half do
		table.insert(line, { math.max(0.02, point[1]), math.max(0, point[2]) })
	end
	for i = #half, 1, -1 do
		table.insert(line, { -math.max(0.02, half[i][1]), math.max(0, half[i][2]) })
	end
	return flat(make, line, { line })
end

kit["odd/shade_eyes"] = function(make)
	local Shape, Craft = make.Shape, make.Craft
	local eyes = nil
	for _, side in { -1, 1 } do
		local white = Shape.ball(Vector3.new(0.1, 0.02, 0.13), 3):Paint(0xFFF7D6):Move(side * 0.16, 0.012, 0)
		local dark =
			Shape.ball(Vector3.new(0.058, 0.02, 0.08), 3):Paint(NIGHT):Move(side * 0.15, 0.026, -0.015)
		local light = Shape.ball(Vector3.new(0.022, 0.014, 0.026), 2)
			:Paint(0xFFFFFF)
			:Move(side * 0.15 + 0.022, 0.042, 0.025)
		white:Add(dark):Add(light)
		eyes = if eyes then eyes:Add(white) else white
	end
	return { Craft.piece(eyes, "SmoothPlastic", { tile = false }) }
end

kit["odd/feet"] = function(make)
	local Shape, Craft = make.Shape, make.Craft
	local prints = nil
	for _, side in { -1, 1 } do
		local foot = Shape.ball(Vector3.new(0.13, 0.02, 0.17), 3):Paint(0xFFE7A3):Move(side * 0.19, 0, 0)
		for toe = -1, 1 do
			foot:Add(
				Shape.ball(Vector3.new(0.045, 0.02, 0.055), 2):Paint(0xFFE7A3),
				side * 0.19 + toe * 0.09,
				0,
				0.21 - 0.03 * math.abs(toe)
			)
		end
		prints = if prints then prints:Add(foot) else foot
	end
	return { Craft.piece(prints, "Neon", { transparency = 0.25, tile = false }) }
end

return kit
