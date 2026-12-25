--[[
	The fire of somebody who has gone home, and what lies around it. Origin on the ground; the open side is +z.

	  folk/camp             stones in a ring, logs, three cushions of moss around them (SEATS of client/World/Fire), and the tent: a
	                        patchwork blanket over two crossed crayons, with a sock for a flag
	  folk/camp_flame       one tongue of the fire, origin = its foot; it flickers by its size
	  folk/camp_moon        a paper lantern that the warm air holds up, asleep with a smile, on 27 studs of string; origin = the foot of the string
]]
local TAU = math.pi * 2
local WOOD, MOSS = 0xB9753C, 0x55C04B

local kit = {}

kit["folk/camp"] = function(make)
	local Shape = make.Shape
	local all = nil
	local function add(shape, x, y, z)
		if all then
			all:Add(shape, x, y, z)
		else
			all = shape:Move(x, y, z)
		end
	end
	for index = 0, 8 do
		local a = index / 9 * TAU
		local r = 0.62 + 0.14 * math.sin(index * 2.3)
		local stone = Shape.ball(Vector3.new(r * 1.35, r, r * 1.2), 1)
			:Paint(if index % 3 == 0 then 0xB8AFC9 else 0x9A90B4)
		add(stone, math.sin(a) * 2.05, 0.22, math.cos(a) * 2.05)
	end
	for index = 0, 3 do
		local a = index / 4 * TAU + 0.4
		add(
			Shape.tube({
				{ math.sin(a) * 1.45, 0.25, math.cos(a) * 1.45 },
				{ -math.sin(a) * 0.25, 1.25, -math.cos(a) * 0.25 },
			}, 0.24, { sides = 6, smooth = 1, colour = if index % 2 == 0 then WOOD else 0x9C5E33 }),
			0,
			0,
			0
		)
	end
	-- Three places to sit, open towards the road.
	for index = -1, 1 do
		local a = math.rad(180 + index * 78)
		local seat = Shape.lathe({ { 0, 0.42 }, { 1.9, 0.36 }, { 2.35, 0.12 }, { 2.3, 0 }, { 0, 0 } }, {
			sides = 12,
			smooth = 1,
			colour = if index == 0 then MOSS else 0x7BD05C,
		})
		add(seat, math.sin(a) * 6.2, 0, math.cos(a) * 6.2)
	end
	-- The tent behind them: two sheets that lean on each other, in stripes of patches.
	local z = -14
	for side = -1, 1, 2 do
		local sheet = Shape.box(Vector3.new(0.3, 8.4, 7.4), { colour = 0xFF8FB3 })
		for band, colour in { 0xFFC52E, 0x3AA5CB, 0xFFF6E0 } do
			sheet:Split(function(_, y)
				return 0.95 - math.abs(y - (band - 2) * 2.7)
			end, colour)
		end
		sheet:Turn(0, 0, side * 33)
		add(sheet, side * 2.3, 3.5, z)
		add(
			Shape.tube({ { side * 4.9, 0, z + 3.8 }, { -side * 0.95, 8.6, z + 3.8 } }, 0.26, {
				sides = 6,
				smooth = 1,
				colour = if side == 1 then 0x8C6BD8 else 0xE07A45,
			}),
			0,
			0,
			0
		)
	end
	local sock = Shape.puff(
		{ { 0, 0, 0, 0.42 }, { 0, -0.65, 0, 0.42 }, { 0, -1.25, 0, 0.46 }, { 0.6, -1.4, 0, 0.42 } },
		{ detail = 1 }
	):Paint(0xFFF6E0)
	sock:Split(function(_, y)
		return 0.2 - math.abs(y + 0.55)
	end, 0xFF5D8F)
	add(sock, 1.35, 8.3, z + 3.8)
	-- A blanket roll to look at inside.
	add(
		Shape.tube({ { -1.6, 0.8, z }, { 1.6, 0.8, z } }, 0.8, { sides = 8, smooth = 1, colour = 0x3AA5CB }),
		0,
		0,
		0
	)
	return make.Craft.toon(all, { unit = 5, line = 0.1, strokes = 0, shine = false, shade = 0.22 })
end

kit["folk/camp_flame"] = function(make)
	local Shape = make.Shape
	local flame = Shape.lathe({ { 0, 3.1 }, { 0.34, 2.1 }, { 0.8, 1.0 }, { 0.62, 0.25 }, { 0, 0 } }, {
		sides = 9,
		smooth = 1,
		colour = 0xFFA43B,
	})
	flame:Split(function(_, y)
		return 1.05 - y
	end, 0xFFE07A)
	return { make.Craft.piece(flame, "Neon", { light = true }) }
end

kit["folk/camp_moon"] = function(make)
	local Shape = make.Shape
	local all = Shape.lathe({
		{ 0, 5.2 },
		{ 1.6, 5.0 },
		{ 4.2, 2.9 },
		{ 5.0, 0.4 },
		{ 4.0, -2.6 },
		{ 2.3, -4.6 },
		{ 1.9, -4.6 },
		{ 0, -3.4 },
	}, { sides = 14, smooth = 1, colour = 0xFFF1C9 }):Move(0, 32, 0)
	all:Split(function(_, y)
		return 0.75 - math.abs(y - 35.1)
	end, 0xFF7A59)
	all:Split(function(_, y)
		return 0.55 - math.abs(y - 29.0)
	end, 0xFF7A59)
	local ink = 0x3B2A4A
	for _, side in { -1, 1 } do
		all:Add(
			Shape.tube(
				{ { -0.85, 0.3, 0 }, { 0, -0.25, 0.18 }, { 0.85, 0.3, 0 } },
				0.2,
				{ sides = 5, smooth = 1, colour = ink }
			),
			side * 1.75,
			32.7,
			4.65
		)
		all:Add(Shape.ball(Vector3.new(1.2, 0.8, 0.3), 1):Paint(0xFF9FB0), side * 2.7, 31.5, 4.1)
	end
	all:Add(
		Shape.tube(
			{ { -0.8, 0.2, 0 }, { 0, -0.35, 0.1 }, { 0.8, 0.2, 0 } },
			0.2,
			{ sides = 5, smooth = 1, colour = ink }
		),
		0,
		31.6,
		4.9
	)
	all:Add(
		Shape.tube(
			{ { 0, 0, 0 }, { 0.5, 14, 0 }, { 0, 27.4, 0 } },
			0.13,
			{ sides = 4, smooth = 1, colour = 0x8A5A3C }
		)
	)
	local list = make.Craft.toon(all, { unit = 6, line = 0.16, strokes = 0, shine = false, shade = 0.16 })
	local warm = Shape.ball(Vector3.new(2.6, 1.6, 2.6), 1):Paint(0xFFC65A):Move(0, 27.6, 0)
	table.insert(list, make.Craft.piece(warm, "Neon", { light = true }))
	return list
end

return kit
