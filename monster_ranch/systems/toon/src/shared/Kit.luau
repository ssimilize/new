-- What the toys of Toon Meadows need that no pack has.
local Ink = require(game:GetService("ReplicatedStorage").Systems.WorldToon.Ink)

local WHITE, SKY, SHADE = 0xFFFFFF, 0xD9ECFF, 0xB9CDF5
local PINK, ROSE, PALE, SUN = 0xFF8FC4, 0xF0599E, 0xFFC9E2, 0xFFC93C
local LEAF, LIME = 0x55CC55, 0xCBF76A
local STYLE = { unit = 14, line = 0.3, strokes = 0, shine = false, shade = 0.24 }

-- A cloud one stands on: level on top at y 0, fat balls all around it that come up as high as its middle, `deep` below.
local function cloud(make, wide: number, balls: number, deep: number, cheek: { number }?): any
	local Shape = make.Shape
	local r = wide / 2
	local list = { { 0, -deep * 0.5, 0, deep * 0.5 } }
	for i = 1, balls do
		local a = (i + 0.3 * math.sin(i * 2.4)) / balls * 2 * math.pi
		local fat = r * (0.26 + 0.055 * math.sin(i * 1.7))
		table.insert(list, { math.sin(a) * (r - fat), 0.6 - fat * 0.94, math.cos(a) * (r - fat), fat })
	end
	local below = math.ceil(balls * 0.55)
	for i = 1, below do
		local a = (i + 0.2) / below * 2 * math.pi
		table.insert(list, { math.sin(a) * r * 0.42, -deep * 0.62, math.cos(a) * r * 0.42, deep * 0.62 })
	end
	if cheek then
		table.insert(list, cheek)
	end
	local out = Shape.bunch(list, { detail = 2, colour = WHITE })
	out:Add(
		Shape.lathe(
			{ { 0, 0 }, { r * 0.6, -0.1 }, { r * 0.8, -0.9 }, { r * 0.86, -deep * 0.4 }, { 0, -deep * 0.5 } },
			{ sides = balls * 2, soft = 80, colour = WHITE }
		)
	)
	-- White above, the colour of the sky below: so one sees it as round from the grass, 300 studs down.
	return out:Paint(function(_, y, _)
		return if y > -deep * 0.34 then WHITE elseif y > -deep * 0.72 then SKY else SHADE
	end)
end

-- One petal, its foot at the origin, hollow like a spoon: it starts `lean` radians out of the upright and bends out by `bend` more.
local function petal(
	Shape,
	long: number,
	wide: number,
	colour: number,
	tip: number,
	lean: number,
	bend: number,
	cells: { number }?
): any
	return Shape.sheet(1, 1, {
		cells = cells or { 5, 7 },
		thick = long * 0.035,
		soft = 60,
		at = function(u, v)
			local across = (u - 0.5) * 2
			local half = wide / 2 * (0.3 + 0.95 * math.sin(math.pi * math.min(v * 0.82 + 0.1, 1)) ^ 0.8)
			local a = lean + bend * v
			local out = long * (math.cos(lean) - math.cos(a)) / bend
			local up = long * (math.sin(a) - math.sin(lean)) / bend
			local cup = across * across * half * 0.3
			return across * half, up + cup * math.sin(a), out - cup * math.cos(a)
		end,
	}):Paint(function(_, y, z)
		return if math.sqrt(y * y + z * z) > long * 0.72 then tip else colour
	end)
end

local function stem(Shape): any
	local out = Shape.tube(
		{ { 0, -3, 0 }, { 1.4, 3, 0.4 }, { 0.6, 8, -0.3 }, { 0, 12.4, 0 } },
		1.7,
		{ sides = 8, smooth = 1, colour = LEAF }
	)
	for i = 0, 4 do
		out:Add(petal(Shape, 8.6, 5, LEAF, LIME, 0.5, 1.2):Turn(0, i * 72 + 20, 0), 0, 9.6, 0)
	end
	return out
end

-- "toon/dent": a paw print, 5 across, pressed into the grass (origin on the ground).
return {
	-- What the beanstalk goes up into. 128 across; one stands on it at y 0.
	["toon/cloud_top"] = {
		landmark = true,
		make = function(make)
			return make.Craft.toon(
				cloud(make, 128, 11, 26),
				{ unit = 34, line = 0.7, strokes = 0, shine = false, shade = 0.16 }
			)
		end,
	},
	-- The one that rises with whoever is light and sinks with whoever is heavy. 54 across, y 0 on top; its face looks to +z.
	["toon/cloud_lift"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local pieces = make.Craft.toon(
				cloud(make, 54, 7, 14, { 0, -7.6, 17, 9.4 }),
				{ unit = 18, line = 0.4, strokes = 0, shine = false, shade = 0.16 }
			)
			local face = Shape.new()
			for _, side in { -1, 1 } do
				face:Add(Ink.eye(Shape, 4.4, { look = { 0, 0.4 }, points = 10 }), side * 4.1, -6.2, 25.3)
				face:Add(Ink.disc(Shape, 3, 1.9, Ink.CHEEK, 9), side * 6.8, -9.6, 23.4)
			end
			face:Add(Ink.mouth(Shape, 4.6, 3), 0, -10.4, 25.9)
			pieces[1].shape:Add(face)
			return pieces
		end,
	},
	-- The flower on top of everything, shut and wound like a sweet: 31 tall, front +z, asleep.
	["toon/stalk_bud"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local bud = stem(Shape)
			bud:Add(
				Shape.lathe({
					{ 0, 0 },
					{ 5, 0.8 },
					{ 7.6, 5 },
					{ 7.2, 9 },
					{ 4.8, 13.4 },
					{ 2.2, 16.6 },
					{ 0.9, 19 },
					{ 0, 20 },
				}, { sides = 24, soft = 70, colour = PINK }):Split(function(x, y, z)
					return math.sin(math.atan2(x, z) * 4 + y * 0.42) * math.sqrt(x * x + z * z)
				end, PALE),
				0,
				11.4,
				0
			)
			local pieces = make.Craft.toon(bud, STYLE)
			local face = Shape.new()
			for _, side in { -1, 1 } do
				face:Add(
					Ink.line(Shape, { { -1.6, 0.6, -0.1 }, { 0, -0.5, 0.3 }, { 1.6, 0.6, -0.4 } }, 0.5),
					side * 2.7,
					17.6,
					7.3
				)
				face:Add(Ink.disc(Shape, 1.9, 1.2, Ink.CHEEK, 8), side * 4.2, 15.4, 6.6)
			end
			pieces[1].shape:Add(face)
			return pieces
		end,
	},
	-- The same one awake: 46 across, it looks out over the land and a little up.
	["toon/stalk_bloom"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local flower = stem(Shape)
			local head = Shape.new()
			for row = 0, 1 do
				for i = 0, 7 do
					head:Add(
						petal(
								Shape,
								21 - row * 6,
								12 - row * 3,
								if row == 0 then PINK else PALE,
								if row == 0 then ROSE else PINK,
								1.15 - row * 0.3,
								0.75,
								if row == 0 then { 4, 5 } else { 3, 3 }
							)
							:Move(0, 0, 3)
							:Turn(0, i * 45 + row * 22.5, 0),
						0,
						row * 0.8,
						0
					)
				end
			end
			head:Add(Shape.ball(Vector3.new(13, 8, 13), 2):Paint(SUN), 0, 1.6, 0)
			flower:Add(head:Turn(48, 0, 0), 0, 14.4, 0.8)
			local pieces = make.Craft.toon(flower, STYLE)
			local face = Shape.new()
			for _, side in { -1, 1 } do
				face:Add(Ink.eye(Shape, 3.4, { look = { 0, -0.2 }, points = 10 }), side * 2.3, 0.9, 0)
				face:Add(Ink.disc(Shape, 2, 1.3, Ink.CHEEK, 8), side * 4.4, -1.2, -0.7)
			end
			face:Add(Ink.mouth(Shape, 3.6, 2.6), 0, -1.9, 0)
			pieces[1].shape:Add(face:Turn(-42, 0, 0), 0, 18.6, 5.2)
			return pieces
		end,
	},
	["toon/dent"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		local function pad(x: number, z: number, wide: number, long: number, turn: number)
			out:Add(
				Shape.lathe({ { 0, 0.09 }, { 0.38, 0.09 }, { 0.5, 0.02 }, { 0.5, -0.4 } }, {
					sides = 14,
					soft = 40,
					colour = 0xFFFFFF,
					open = true,
				})
					:Scale(wide, 1, long)
					:Turn(0, turn, 0),
				x,
				0,
				z
			)
		end
		pad(0, 0.75, 3.1, 2.5, 0)
		for i, x in { -1.95, -0.72, 0.72, 1.95 } do
			local outer = i == 1 or i == 4
			pad(x, if outer then -0.75 else -1.6, 1.05, 1.35, if outer then x * 9 else x * 4)
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
}
