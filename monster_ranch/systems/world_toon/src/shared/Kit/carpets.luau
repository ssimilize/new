--[[
	Flower carpets: a daisy that smiles, a heart, the print of a paw, a rainbow, each about 90 studs across and flat on the
	grass. For those who fall: the last three seconds of the way home need something to look at. From the ranch they are a
	field of flowers behind the fence. Drawn upright in x and y, then laid down; their foot points towards +z.
]]
local Ink = require(script.Parent.Parent.Ink)

type Any = any

local LAYER = 0.22 -- studs from one colour to the next one above it

-- Flat, seen from above only: any outline one can see all of from its middle.
local function leaf(Shape: Any, outline: { { number } }, colour: number): Any
	local out = Shape.new()
	local middle, count = out:Vertex(0, 0, 0), #outline
	for _, point in outline do
		out:Vertex(point[1], point[2], 0)
	end
	for i = 1, count do
		out:Triangle(middle, middle + i, middle + i % count + 1, Shape.Colour.of(colour), -1, 0)
	end
	return out:Calm(0.95)
end

-- The line around a thing of this land, here a larger one of ink below it.
local function under(out: Any, ink: Any, x: number, y: number, up: number)
	out:Add(ink, x, y, up - LAYER / 2)
end

-- Single flowers on it, five petals and a middle each: what makes a flat shape a field.
local function blossoms(Shape: Any, out: Any, spots: { Any }, colours: { number }, up: number)
	for i, at in spots do
		local size = 2.3 + 0.75 * (i % 3)
		local colour = colours[i % #colours + 1]
		local flower = leaf(Shape, Shape.Outline.star(5, size, size * 0.55, 0.7), colour)
		flower:Add(
			Ink.disc(Shape, size * 0.7, size * 0.7, if colour == Ink.GOLD then 0xF08A1C else Ink.GOLD, 7),
			0,
			0,
			LAYER / 2
		)
		out:Add(flower:Turn(0, 0, i * 31), at[1], at[2], up)
	end
end

-- `count` spots inside a circle, evenly spread as the seeds of a sunflower.
local function seeds(count: number, radius: number, x: number, y: number): { Any }
	local spots = {}
	for i = 1, count do
		local a, r = i * 2.4, radius * math.sqrt((i - 0.4) / count)
		spots[i] = { x + math.cos(a) * r, y + math.sin(a) * r }
	end
	return spots
end

-- On a bed of darker grass, `wide` by `tall`, its rim in scallops.
local LOBES = 20
local function lay(make: Any, carpet: Any, wide: number, tall: number): Any
	local Shape = make.Shape
	for k, colour in { 0x2F6B3A, 0x4FA83E } do
		local more, line = if k == 1 then 0.7 else 0, {}
		for i = 0, LOBES * 4 - 1 do
			local a = i / (LOBES * 4) * 2 * math.pi
			local out = 0.955 + 0.045 * math.abs(math.sin(a * LOBES / 2))
			line[i + 1] = { math.cos(a) * (wide / 2 * out + more), math.sin(a) * (tall / 2 * out + more) }
		end
		carpet:Add(leaf(Shape, line, colour), 0, 0, -LAYER * (2 - k / 2))
	end
	return { make.Craft.piece(carpet:Turn(-90, 0, 0):Move(0, 0.3, 0):Calm(0.85), "SmoothPlastic") }
end

return {
	["toon/carpet_daisy"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 9 do
			local a = i / 10 * 360
			local petal = Ink.disc(Shape, 24, 40, if i % 2 == 0 then 0xFF4F9A else 0xFFFFFF, 18)
			petal:Add(
				Ink.disc(Shape, 12, 24, if i % 2 == 0 then 0xFF8FC2 else 0xFFD3E6, 12),
				0,
				2,
				LAYER * (1 + i % 2)
			)
			under(petal, Ink.disc(Shape, 25.4, 41.4, Ink.INK, 18), 0, 0, 0)
			out:Add(petal:Move(0, 27, LAYER * (i % 2)):Turn(0, 0, a))
		end
		under(out, Ink.disc(Shape, 42.6, 42.6, Ink.INK, 32), 0, 0, LAYER * 4)
		out:Add(Ink.disc(Shape, 41, 41, 0xF08A1C, 32), 0, 0, LAYER * 4)
		out:Add(Ink.disc(Shape, 36, 36, Ink.GOLD, 32), 0, 0, LAYER * 5)
		for _, side in { -1, 1 } do
			out:Add(Ink.disc(Shape, 5.4, 8.4, Ink.INK, 10), side * 7, 4, LAYER * 6)
			out:Add(Ink.disc(Shape, 2, 2.6, 0xFFFFFF, 6), side * 7 + 1, 6, LAYER * 7)
			out:Add(Ink.disc(Shape, 6, 3.8, 0xFF7A6B, 8), side * 12, -3, LAYER * 6)
		end
		for i = 0, 6 do
			local a = math.rad(200 + i * 140 / 6)
			out:Add(
				Ink.disc(Shape, 3.2, 3.2, Ink.INK, 6),
				math.cos(a) * 8.5,
				0.5 + math.sin(a) * 9.5,
				LAYER * 6
			)
		end
		return lay(make, out, 100, 100)
	end,

	["toon/carpet_heart"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for k, row in { { 96, 0xE8274B }, { 74, 0xFF6F91 }, { 50, 0xFFE3EA }, { 28, 0xE8274B } } do
			out:Add(leaf(Shape, Shape.Outline.heart(row[1], 34), row[2]), 0, 0, LAYER * (k - 1))
		end
		under(out, leaf(Shape, Shape.Outline.heart(98.4, 34), Ink.INK), 0, 0, 0)
		blossoms(Shape, out, seeds(18, 32, 0, 2), { 0xFFFFFF, Ink.GOLD, 0xFFB3C6 }, LAYER * 5)
		return lay(make, out, 108, 100)
	end,

	-- He was here, long before there were ranches.
	["toon/carpet_paw"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		local function pad(x: number, y: number, wide: number, tall: number, turn: number)
			local one = Ink.disc(Shape, wide, tall, 0x6A3DE8, 24)
			one:Add(Ink.disc(Shape, wide * 0.72, tall * 0.72, 0xA27BFF, 20), 0, -tall * 0.03, LAYER)
			under(one, Ink.disc(Shape, wide + 1.6, tall + 1.6, Ink.INK, 24), 0, 0, 0)
			out:Add(one:Turn(0, 0, turn), x, y, 0)
		end
		pad(0, -14, 56, 46, 0)
		pad(-31, 14, 20, 29, 24)
		pad(-11, 29, 21, 31, 8)
		pad(11, 29, 21, 31, -8)
		pad(31, 14, 20, 29, -24)
		blossoms(Shape, out, seeds(12, 21, 0, -14), { 0xFFFFFF, Ink.GOLD, 0xE4D6FF }, LAYER * 2)
		return lay(make, out, 96, 104)
	end,

	["toon/carpet_rainbow"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		local bands = { 0xF23B4E, 0xFF8F1F, 0xFFD62E, 0x2FBF71, 0x2E8BFF, 0x8B4DF0 }
		local steps = 26
		local function arch(far: number, near: number, colour: number, up: number)
			local tint = Shape.Colour.of(colour)
			local band = Shape.new()
			for i = 0, steps do
				local a = math.pi * i / steps
				band:Vertex(math.cos(a) * far, math.sin(a) * far - 18, 0)
				band:Vertex(math.cos(a) * near, math.sin(a) * near - 18, 0)
			end
			for i = 0, steps - 1 do
				local n = i * 2 + 1
				band:Triangle(n, n + 2, n + 3, tint, -1, 0)
				band:Triangle(n, n + 3, n + 1, tint, -1, 0)
			end
			out:Add(band, 0, 0, up)
		end
		arch(48.8, 47.2 - #bands * 5.6, Ink.INK, -LAYER / 2)
		for k, colour in bands do
			arch(48 - (k - 1) * 5.6, 48 - k * 5.6, colour, 0)
		end
		-- It begins and ends in a cloud of white flowers.
		for _, side in { -1, 1 } do
			for i, at in { { 0, 0, 22 }, { -11, -3, 16 }, { 11, -3, 16 } } do
				out:Add(
					Ink.disc(Shape, at[3], at[3] * 0.8, if i == 1 then 0xFFFFFF else 0xDDEBFF, 18),
					side * 31 + at[1],
					-20 + at[2],
					LAYER * (if i == 1 then 2 else 1)
				)
				under(
					out,
					Ink.disc(Shape, at[3] + 1.4, at[3] * 0.8 + 1.4, Ink.INK, 18),
					side * 31 + at[1],
					-20 + at[2],
					LAYER * (if i == 1 then 2 else 1)
				)
			end
		end
		return lay(make, out, 116, 92)
	end,
}
