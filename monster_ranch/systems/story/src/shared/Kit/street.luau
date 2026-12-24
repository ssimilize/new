--[[
	The sunflowers of the Washing Street: each is a chain, so that it can hang its head and lift it again (client/Street).

	  toon/street_stalk    a piece of stalk 5 high, round at both ends; origin at its lower end. Four of them are a stalk
	  toon/street_leaves   two leaves, 19 across; origin in the stalk
	  toon/street_bloom    the head, 16 across, front +z, awake; origin where the neck ends, behind it
	  toon/street_sad      the same with its eyes shut and a small mouth
]]
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)

local GRASS, LEAF, HONEY = 0x86EC58, 0x46C94F, 0xF0A81E

local function toon(make: any, shape: any, unit: number, line: number): any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = 0.24 })
end

-- Two rows of petals, the one behind darker and between them; a cup that holds her, and a cushion for the face.
local function head(Shape: any): any
	local out = Shape.new()
	for row, look in { { 7.7, HONEY, 0.9, 0.5 }, { 7.9, Ink.GOLD, 1.5, 0 } } do
		for i = 1, 11 do
			local petal = Shape.slab(
				Shape.Outline.smooth(
					{ { -1.1, 3.6 }, { -1.75, 5.6 }, { 0, look[1] }, { 1.75, 5.6 }, { 1.1, 3.6 } },
					1
				),
				0.5,
				{ colour = look[2] }
			)
			out:Add(petal:Turn(-7 * row, 0, (i + look[4]) / 11 * 360), 0, 0, look[3])
		end
	end
	out:Add(
		Shape.lathe(
			{ { 0, -1.4 }, { 1.7, -1.1 }, { 3.6, -0.2 }, { 4.5, 0.8 } },
			{ sides = 11, smooth = 1, colour = LEAF }
		):Turn(90, 0, 0)
	)
	out:Add(
		Shape.lathe({ { 0, 1.5 }, { 3.4, 1.2 }, { 4.7, 0 } }, { sides = 10, colour = 0xE8A050 })
			:Turn(90, 0, 0),
		0,
		0,
		1.65
	)
	return out
end

return {
	["toon/street_stalk"] = function(make)
		local Shape = make.Shape
		local stalk = Shape.tube(
			{ { 0, -0.35, 0 }, { 0, 1.6, 0 }, { 0, 3.4, 0 }, { 0, 5.35, 0 } },
			0.92,
			{ sides = 8, smooth = 1, colour = LEAF }
		)
		return toon(make, stalk, 5, 0.2)
	end,
	["toon/street_leaves"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		-- They fold along the middle and let their tips hang.
		for _, side in { -1, 1 } do
			local up = if side > 0 then 1.4 else -1.4
			out:Add(Shape.sheet(1, 1, {
				cells = { 8, 4 },
				thick = 0.28,
				soft = 50,
				at = function(u, v)
					local wide = 2.7 * math.sin(math.pi * math.clamp(u, 0.03, 1) ^ 0.72) ^ 0.8 + 0.22
					local off = (v - 0.5) * 2 * (if side > 0 then 1 else -1)
					local lift = 5.4 * u - 4.6 * u * u + 0.45 * math.abs(off) * wide * 0.5
					return side * (0.4 + u * 9.4), up + lift, off * wide
				end,
			}):Paint(function(_, _, z)
				return if math.abs(z) < 0.35 then LEAF else GRASS
			end))
		end
		return toon(make, out, 9, 0.24)
	end,
	["toon/street_bloom"] = function(make)
		local Shape = make.Shape
		local pieces = toon(make, head(Shape), 9, 0.28)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Ink.eye(Shape, 2.7, { look = { 0, 0.5 }, points = 10 }), side * 1.6, 0.9, 3.05)
			face:Add(Ink.disc(Shape, 1.5, 0.95, Ink.CHEEK, 9), side * 3.1, -1.1, 2.95)
		end
		face:Add(Ink.mouth(Shape, 2.8, 2), 0, -0.9, 3.15)
		pieces[1].shape:Add(face)
		return pieces
	end,
	["toon/street_sad"] = function(make)
		local Shape = make.Shape
		local pieces = toon(make, head(Shape), 9, 0.28)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			-- Lids that are down, with two lashes, and a brow that asks why it is dark.
			face:Add(
				Ink.line(Shape, { { -1.15, 0.35 }, { 0, -0.45 }, { 1.15, 0.35 } }, 0.2),
				side * 1.7,
				0.7,
				3.15
			)
			face:Add(
				Ink.line(Shape, { { side * 0.85, 2 }, { 0, 2.5 }, { -side * 0.8, 2.75 } }, 0.15),
				side * 1.75,
				-0.15,
				3.1
			)
			face:Add(Ink.disc(Shape, 1.5, 0.95, Ink.CHEEK, 9), side * 3.1, -1.1, 2.95)
		end
		face:Add(Ink.line(Shape, { { -0.9, -0.35 }, { 0, 0.15 }, { 0.9, -0.35 } }, 0.2), 0, -1.7, 3.15)
		pieces[1].shape:Add(face)
		return pieces
	end,
}
