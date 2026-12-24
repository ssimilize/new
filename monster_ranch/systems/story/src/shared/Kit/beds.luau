--[[
	The hearts of Toon Meadows, as one sees them from everywhere: ten beds of flowers on the back of the dog, each in its own colour,
	so ten hearts are a rainbow from his neck to his rump; the tenth is a wreath on his head.

	  toon/bed_1 .. toon/bed_9    34 across, the heart in the middle 21 high; origin on the ground, front +z
	  toon/bed_10                 the wreath, 46 across
	  toon/bed_bud                a heart that is still missing: the same place, everything shut
	  toon/bed_silver             seven silver stars in a ring 36 wide, for a heart that was sewn a second time; it turns round the
	                              heart. Origin in the middle of the ring
]]
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)

local HUES = { 0xFF4A5C, 0xFF8328, 0xFFC21F, 0xFFF0F6, 0xFF6DB4, 0xD65BFF, 0x8757F2, 0x4A84FF, 0x35CDF2 }
local LEAF, STEM, MOUND = 0x57BE45, 0x3F9E42, 0x8CE455
local rad, sin, cos = math.rad, math.sin, math.cos

local function toon(make: any, shape: any): any
	return make.Craft.toon(shape, { unit = 16, line = 0.3, strokes = 0, shine = false, shade = 0.22 })
end

local function mound(Shape: any, wide: number): any
	local out = Shape.lathe({ { 0, 2.4 }, { wide * 0.6, 1.9 }, { wide, -1 }, { wide * 1.03, -4.5 } }, {
		sides = 10,
		smooth = 1,
		open = true,
		colour = MOUND,
		wave = function(a)
			return 1 + 0.06 * sin(a * 5 + 1)
		end,
	})
	for i = 0, 4 do
		local a = i * 72 + 34
		out:Add(
			Shape.slab(Shape.Outline.leaf(8, 3.6, 2), 0.6, { colour = LEAF })
				:Turn(-38, 0, 0)
				:Turn(0, 90 - a, 0),
			cos(rad(a)) * wide * 0.5,
			1.6,
			sin(rad(a)) * wide * 0.5
		)
	end
	return out
end

local function stem(Shape: any, x: number, z: number, high: number, thick: number): any
	return Shape.tube(
		{ { x * 0.55, 1, z * 0.55 }, { x * 0.78, high * 0.55, z * 0.78 }, { x, high, z } },
		thick,
		{ sides = 4, smooth = 1, cap = "none", colour = STEM }
	)
end

-- A flower that faces +z: petals, and a button in the middle.
local function flower(Shape: any, size: number, hue: number, button: number, petals: number): any
	local line = {}
	for i = 0, petals * 4 - 1 do
		local a = i / petals / 4 * 2 * math.pi
		local r = size * ({ 0.52, 0.93, 1.04, 0.93 })[i % 4 + 1]
		table.insert(line, { cos(a) * r, sin(a) * r })
	end
	local out = Shape.slab(line, size * 0.24, { colour = hue })
	out:Add(
		Shape.lathe({ { 0, size * 0.24 }, { size * 0.24, size * 0.18 }, { size * 0.34, 0 } }, {
			sides = 6,
			colour = button,
		}):Turn(90, 0, 0),
		0,
		0,
		size * 0.12
	)
	return out
end

local function face(Shape: any, size: number, y: number, z: number): any
	local out = Shape.new()
	for _, side in { -1, 1 } do
		out:Add(Ink.eye(Shape, size, { look = { -side * 0.2, 0.2 }, points = 9 }), side * size * 0.72, y, z)
		out:Add(
			Ink.disc(Shape, size * 0.62, size * 0.4, Ink.CHEEK, 8),
			side * size * 1.45,
			y - size * 0.72,
			z
		)
	end
	out:Add(Ink.mouth(Shape, size * 1.05, size * 0.72), 0, y - size * 0.86, z)
	return out
end

local function bed(n: number, hue: number): (any) -> any
	local other = HUES[n % #HUES + 1]
	return function(make)
		local Shape = make.Shape
		local out = mound(Shape, 16)
		for i = 0, 4 do
			local a = i * 72 + 90 + 36
			local x, z = cos(rad(a)) * 11.5, sin(rad(a)) * 11.5
			local high = 7.5 + 2.6 * (i % 2) + 0.8 * sin(n * 2.3 + i)
			out:Add(stem(Shape, x, z, high, 0.55))
			out:Add(
				flower(
						Shape,
						5.4 - 0.7 * (i % 2),
						if i % 2 == 0 then hue else Shape.Colour.mix(hue, 0xFFFFFF, 0.42),
						if i % 2 == 0 then Ink.GOLD else other,
						6 + (i + n) % 2
					)
					:Turn(-42, 0, 0)
					:Turn(0, 90 - a, 0),
				x,
				high,
				z
			)
		end
		-- In the middle the heart itself, on a stem, and it is glad.
		out:Add(stem(Shape, 0, 0, 12, 0.9))
		out:Add(
			Shape.slab(Shape.Outline.heart(13.5, 12), 3, { round = 1, steps = 1, colour = hue })
				:Turn(-8, 0, 0),
			0,
			16,
			0
		)
		local pieces = toon(make, out)
		pieces[1].shape:Add(face(Shape, 2.9, 0.9, 1.75):Turn(-8, 0, 0), 0, 16, 0)
		return pieces
	end
end

local recipes: { [string]: any } = {}
for n, hue in HUES do
	recipes["toon/bed_" .. n] = bed(n, hue)
end

-- The wreath: every colour once more, all the way round, on his head.
recipes["toon/bed_10"] = function(make)
	local Shape = make.Shape
	local ring = {}
	for i = 0, 8 do
		local a = i / 8 * 2 * math.pi
		table.insert(ring, { cos(a) * 19, 1.6 + 0.5 * sin(a * 3), sin(a) * 19 })
	end
	local out = Shape.tube(ring, 1.7, { sides = 4, smooth = 1, cap = "none", colour = LEAF })
	for i, hue in HUES do
		local a = i * 40
		out:Add(
			flower(Shape, 5.8 - 0.9 * (i % 2), hue, if i == 3 then 0xFF8328 else Ink.GOLD, 6)
				:Turn(-48, 0, 0)
				:Turn(0, 90 - a, 0),
			cos(rad(a)) * 20,
			4,
			sin(rad(a)) * 20
		)
	end
	return toon(make, out)
end

recipes["toon/bed_silver"] = function(make)
	local Shape = make.Shape
	local out = Shape.new()
	for i = 0, 6 do
		local a = i / 7 * 2 * math.pi
		out:Add(
			Shape.slab(
				Shape.Outline.star(5, 2.3 + 0.5 * (i % 2), 1.2 + 0.25 * (i % 2)),
				0.9,
				{ colour = 0xE4ECFF, puff = 0.5, rings = 1 }
			):Turn(0, 90 - math.deg(a), 0),
			cos(a) * 18,
			1.6 * sin(a * 2),
			sin(a) * 18
		)
	end
	return toon(make, out)
end

recipes["toon/bed_bud"] = function(make)
	local Shape = make.Shape
	local out = mound(Shape, 16)
	local function bud(x: number, z: number, high: number, size: number, lean: number, turn: number)
		out:Add(stem(Shape, x, z, high, 0.55))
		local shut = Shape.ball(Vector3.new(size * 0.8, size * 1.35, size * 0.8), 2):Paint(LEAF)
		shut:Paint(0xFFF3B0, function(_, y)
			return y > size * 0.42
		end)
		out:Add(shut:Turn(lean, 0, 0):Turn(0, turn, 0), x, high + size * 0.4, z)
	end
	for i = 0, 4 do
		local a = i * 72 + 126
		bud(cos(rad(a)) * 11, sin(rad(a)) * 11, 3.6 + 1.2 * (i % 2), 3.4, 28, 90 - a)
	end
	bud(0, 0, 7, 6, 10, 0)
	return toon(make, out)
end

return recipes
