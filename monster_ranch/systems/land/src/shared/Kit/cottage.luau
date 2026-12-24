-- What stands on a cottage of Toon Meadows (world_toon, "toon/cottage"; its frame, scale 1) where it has no face: from behind and from
-- the side it was one grey wall. The window that is lit at night: Kit/lights, client/Lamps.
local GRASS, LEAF, RED, DARK, PINK = 0x86EC58, 0x46C94F, 0xFF5A5F, 0xB5703F, 0xFF7FC0
local GOLD, INK = 0xFFD23F, 0x1B1B2F

-- A door or a window with a round top, standing on y 0.
local function arch(wide: number, high: number): { { number } }
	local line, r = { { -wide / 2, 0 }, { wide / 2, 0 } }, wide / 2
	for i = 0, 4 do
		local a = i / 4 * math.pi
		table.insert(line, { math.cos(a) * r, high - r + math.sin(a) * r })
	end
	return line
end

-- A bush, a cushion of moss, a knob: five corners round, two rows high.
local function lump(Shape, size: Vector3, colour: number): any
	return Shape.lathe(
		{ { 0, 0.5 }, { 0.36, 0.36 }, { 0.5, 0 }, { 0.36, -0.36 } },
		{ sides = 5, colour = colour }
	)
		:Scale(size.X, size.Y, size.Z)
end

-- What a cottage has where it has no face: somebody lives there. Seen from behind and from the side it was one grey wall.
local function lived(Shape, out: any)
	-- Behind: the back door with a step.
	out:Add(Shape.slab(arch(5, 7.4), 0.7, { colour = DARK }), 0.4, 0, -7.1)
	out:Add(Shape.slab(arch(3.8, 6.6), 0.7, { colour = 0x3FA7E0 }), 0.4, 0, -7.5)
	out:Add(Shape.box(Vector3.new(5.4, 0.9, 2.4), { colour = 0xD9D4EE }), 0.4, 0.3, -8.6)
	-- On its left: a round window with a box of flowers.
	out:Add(
		Shape.lathe({ { 0, 0.5 }, { 2.3, 0.5 }, { 2.3, -0.5 } }, { sides = 8, colour = DARK }):Turn(0, 0, -90),
		8,
		6.6,
		0
	)
	out:Add(Shape.box(Vector3.new(1.7, 1.3, 5.4), { colour = 0xD69A54 }), 8.8, 3.3, 0)
	for i, colour in { PINK, GOLD, 0xFFFFFF, PINK } do
		out:Add(
			lump(Shape, Vector3.new(1.5, 1.3, 1.5), colour),
			8.9 + 0.2 * (i % 2),
			4.3 + 0.35 * (i % 2),
			-3.3 + 1.32 * i
		)
	end
	-- Moss at its foot, all around.
	for i, turn in { 38, 122, 158, 206, 247, 318 } do
		local a = math.rad(turn)
		out:Add(
			lump(
				Shape,
				Vector3.new(3.4 + i % 3, 1.5 + 0.3 * (i % 2), 2.2),
				if i % 2 == 0 then LEAF else GRASS
			):Turn(0, turn, 0),
			math.sin(a) * 8.2,
			0.2,
			math.cos(a) * 7.1
		)
	end
end

-- And what only a kitten finds: panes, planks, a door for mice with a lamp over it.
local function small(Shape, out: any)
	-- On the right of the house: ivy from the ground to under the hat; without ink, which is as thick as the leaves here.
	for i, at in
		{
			{ 0.6, -2.4, 3 },
			{ 2.4, -0.9, 2.6 },
			{ 4.2, -2.2, 2.8 },
			{ 6, -0.4, 2.4 },
			{ 7.6, 1.2, 2.6 },
			{ 9.2, -0.6, 3 },
		}
	do
		out:Add(
			lump(Shape, Vector3.new(1.1, at[3] * 0.85, at[3]), if i % 2 == 0 then GRASS else LEAF),
			-8.1,
			at[1],
			at[2]
		)
	end
	out:Add(
		Shape.lathe({ { 0, 0.1 }, { 1.75, 0 } }, { sides = 8, colour = 0xFFE27A }):Turn(0, 0, -90),
		8.62,
		6.6,
		0
	)
	for _, turn in { 0, 90 } do
		out:Add(Shape.box(Vector3.new(0.2, 0.4, 3.6), { colour = DARK }):Turn(turn, 0, 0), 8.7, 6.6, 0)
	end
	for _, x in { -0.55, 0.75 } do
		out:Add(Shape.box(Vector3.new(0.16, 5, 0.12), { colour = 0x2B7DB8 }), 0.3 + x, 2.7, -7.9)
	end
	out:Add(lump(Shape, Vector3.new(0.7, 0.7, 0.7), GOLD), 1.7, 3, -8)
	local a = math.rad(135)
	local x, z = math.sin(a) * 8.45, math.cos(a) * 7.3
	local mouse = Shape.new()
	mouse:Add(Shape.slab(arch(1.9, 2.5), 0.3, { colour = INK }))
	mouse:Add(Shape.slab(arch(1.4, 2.2), 0.4, { colour = RED }), 0, 0, 0.1)
	mouse:Add(lump(Shape, Vector3.new(0.3, 0.3, 0.3), GOLD), 0.4, 1, 0.4)
	mouse:Add(lump(Shape, Vector3.new(0.7, 0.7, 0.7), 0xFFE27A), 0, 3.1, 0.35)
	out:Add(mouse:Turn(0, 135, 0), x, 0.1, z)
end

return {
	["toon/cottage_home"] = function(make)
		local Shape = make.Shape
		local thick, thin = Shape.new(), Shape.new()
		lived(Shape, thick)
		small(Shape, thin)
		local pieces =
			make.Craft.toon(thick, { unit = 5, line = 0.3, strokes = 0, shine = false, shade = 0.26 })
		return make.Craft.pieces(pieces, { make.Craft.piece(thin, "SmoothPlastic") })
	end,
}
