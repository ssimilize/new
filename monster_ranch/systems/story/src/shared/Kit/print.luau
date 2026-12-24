--[[
	The first footprint: the lake of Toon Meadows once it has become as smooth as glass, and whom one sees in it.

	  toon/print_glass     the water of the heel, 172 x 100; origin in its middle at the surface
	  toon/print_toe       the water of one toe, 44 across; it lights up
	  toon/print_body      somebody, lying on the water: feet at -z, 118 long; without a head
	  toon/print_head      the head, 74 across with its ears; origin at the neck, the top towards +z
	  plush/print_quilt    what somebody hides under: 112 wide, 150 long, its top towards +z, origin in the middle of its lower hem
	  clay/print_puddle    a puddle 20 across with a wet rim; origin in its middle
	  foil/print_frame     a door frame without a door, 44 wide inside, 106 high, with a tub of rain before it; origin = its threshold
	  foil/print_line      a line one can be measured by, 44 along x
	  painted/print_plate  a plate 6.6 across, white; origin = the table below it
	  painted/print_hollow the one that is none: a dent in the linen with five toes, 6.6 across
	  painted/print_pan    a pan of orange paint, 15 across
	  fluff/print_pea      a hollow 5 across with five toes, warm
	  toon/print_hair      one hair, gold, as long as a tree: 96 along x
]]
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)

local GLASS, GHOST, WARM = 0x8FE6FF, 0xFFF4D2, 0xFFD98A
local sin, cos, pi = math.sin, math.cos, math.pi

-- A flat pool with a soft edge.
local function pool(Shape: any, wide: number, deep: number, colour: number, points: number): any
	local line = {}
	for i = 0, points - 1 do
		local a = i / points * 2 * pi
		local r = 1 + 0.02 * sin(a * 5)
		table.insert(line, { cos(a) * wide / 2 * r, sin(a) * deep / 2 * r })
	end
	return Shape.slab(line, 0.2, { colour = colour }):Turn(-90, 0, 0)
end

-- A heel and five toes, as somebody left them who weighed next to nothing by then. Toes towards -z.
local function hollow(Shape: any, wide: number, rim: number, deep: number): any
	local out = pool(Shape, wide * 1.12, wide * 1.12, rim, 18)
	out:Add(pool(Shape, wide * 0.92, wide * 0.92, deep, 16), 0, 0.12, 0)
	for i = -2, 2 do
		local a = i * 0.42
		local toe = wide * (0.3 - 0.03 * math.abs(i))
		out:Add(pool(Shape, toe, toe, deep, 9), sin(a) * wide * 0.78, 0.12, -cos(a) * wide * 0.78)
	end
	return out
end

-- Flat things are drawn facing +z with their top at +y and then laid down: the top looks to +z on the water.
local function lay(make: any, shape: any): any
	return { make.Craft.piece(shape:Turn(90, 0, 0):Turn(0, 0, 180):Calm(0.95), "SmoothPlastic") }
end

local function oval(Shape: any, wide: number, tall: number, colour: number): any
	return Ink.disc(Shape, wide, tall, colour, 22)
end

return {
	["toon/print_glass"] = function(make)
		return { make.Craft.piece(pool(make.Shape, 172, 100, GLASS, 40), "SmoothPlastic") }
	end,
	["toon/print_toe"] = function(make)
		return { make.Craft.piece(pool(make.Shape, 44, 44, 0xFFE58A, 24), "Neon", { light = true }) }
	end,
	["toon/print_body"] = function(make)
		local Shape = make.Shape
		-- The belly is a real slab: it is what far away machines draw as a plain part.
		local out = pool(Shape, 74, 92, GHOST, 22):Turn(90, 0, 0):Move(0, 52, 0)
		for _, side in { -1, 1 } do
			out:Add(oval(Shape, 30, 40, GHOST):Turn(0, 0, side * 8), side * 20, 14, 0)
			out:Add(oval(Shape, 34, 15, WARM), side * 21, 1, 0.3) -- the soles that made all these lakes
			out:Add(oval(Shape, 21, 60, GHOST):Turn(0, 0, side * 24), side * 41, 58, 0)
		end
		out:Add(oval(Shape, 44, 56, WARM), 0, 48, 0.35)
		return lay(make, out)
	end,
	["toon/print_head"] = function(make)
		local Shape = make.Shape
		local out = oval(Shape, 72, 58, GHOST):Move(0, 24, 0)
		for _, side in { -1, 1 } do
			out:Add(oval(Shape, 25, 36, GHOST):Turn(0, 0, side * -24), side * 24, 49, 0)
			out:Add(oval(Shape, 13, 21, WARM):Turn(0, 0, side * -24), side * 24, 49, 0.35)
			-- Two eyes that are glad to see somebody.
			local eye = Shape.tube(
				{ { -6, -1.5, 0 }, { -3.4, 1.8, 0 }, { 0, 3, 0 }, { 3.4, 1.8, 0 }, { 6, -1.5, 0 } },
				1.05,
				{ sides = 5, smooth = 1, colour = 0x8A5A2B }
			)
			out:Add(eye, side * 15, 24, 0.5)
			out:Add(oval(Shape, 11, 7, 0xFFB7A8), side * 24, 15, 0.45)
		end
		out:Add(
			Shape.tube(
				{ { -5, 1.6, 0 }, { -2.4, -0.6, 0 }, { 0, 0.8, 0 }, { 2.4, -0.6, 0 }, { 5, 1.6, 0 } },
				0.8,
				{ sides = 5, smooth = 1, colour = 0x8A5A2B }
			),
			0,
			13,
			0.5
		)
		return lay(make, out)
	end,
	["plush/print_quilt"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		local tones = { 0xFF8FB1, 0xFFE08A, 0x9BE3C4, 0xA9C8FF, 0xFFB98A, 0xD8B4FF }
		for i = 0, 3 do
			for k = 0, 4 do
				local patch = Shape.box(Vector3.new(27.2, 2.6, 29), { round = 1 })
					:Paint(tones[(i * 2 + k * 3 + (if k > 2 then 1 else 0)) % #tones + 1])
				out:Add(patch, (i - 1.5) * 28, 0, 15 + k * 30)
			end
		end
		return { make.Craft.piece(out, "Fabric") }
	end,
	["painted/print_plate"] = function(make)
		local plate = make.Shape.lathe(
			{ { 0, 0.34 }, { 1.7, 0.34 }, { 2.2, 0.5 }, { 3.3, 0.86 }, { 3.1, 0.55 }, { 2, 0 } },
			{ sides = 18, colour = 0xFFFFFF, soft = 60 }
		)
		return { make.Craft.piece(plate, "SmoothPlastic", { reflectance = 0.05 }) }
	end,
	["painted/print_hollow"] = function(make)
		return { make.Craft.piece(hollow(make.Shape, 4.2, 0xFFFFFF, 0xE9E2F2), "SmoothPlastic") }
	end,
	["fluff/print_pea"] = function(make)
		return { make.Craft.piece(hollow(make.Shape, 3.2, 0xFFE9B8, 0xFFC76B), "SmoothPlastic") }
	end,
	["painted/print_pan"] = function(make)
		local Shape = make.Shape
		local pan = Shape.lathe(
			{ { 0, 0.3 }, { 6.2, 0.3 }, { 7.2, 1.5 }, { 7.7, 1.4 }, { 6.8, 0 } },
			{ sides = 20, colour = 0x7E6BD6, soft = 60 }
		)
		pan:Add(pool(Shape, 13.4, 13.4, 0xFF8A2A, 20), 0, 0.9, 0)
		return { make.Craft.piece(pan, "SmoothPlastic", { reflectance = 0.08 }) }
	end,
	["clay/print_puddle"] = function(make)
		local Shape = make.Shape
		local wet = pool(Shape, 25, 24, 0x9C5A3C, 22):Move(0, -0.12, 0)
		local water = pool(Shape, 20, 19, 0x8FD8F2, 22)
		return {
			make.Craft.piece(wet, "SmoothPlastic", { reflectance = 0.08 }),
			make.Craft.piece(water, "SmoothPlastic", { reflectance = 0.35 }),
		}
	end,
	["foil/print_line"] = function(make)
		local Shape = make.Shape
		return {
			make.Craft.piece(Shape.box(Vector3.new(44, 0.7, 0.7)):Paint(Ink.GOLD), "Neon", { light = true }),
		}
	end,
	["foil/print_frame"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local BLUE, CREAM, PINK, CHALK = 0x6E8BFF, 0xFFF4DE, 0xFF4FA8, 0xFFFFFF
			local out = Shape.new()
			for _, side in { -1, 1 } do
				out:Add(Shape.box(Vector3.new(6, 106, 7), { round = 1.4 }):Paint(BLUE), side * 25, 53, 0)
				out:Add(Shape.box(Vector3.new(8.4, 5, 9.4), { round = 1.6 }):Paint(CREAM), side * 25, 2.5, 0)
				out:Add(Shape.ball(Vector3.new(9.5, 9.5, 9.5), 2):Paint(PINK), side * 25, 113, 0)
			end
			out:Add(Shape.box(Vector3.new(60, 7, 8.4), { round = 1.6 }):Paint(CREAM), 0, 107, 0)
			out:Add(Shape.box(Vector3.new(44, 1, 8), { round = 0.4 }):Paint(CREAM), 0, 0.2, 0)
			-- Scratched into the left post, from above: worn, less worn, new; two in chalk below are still plans. Beside each a paw.
			for i, y in { 96, 81, 67, 52, 38, 26 } do
				local new = i / 6
				local tone = Shape.Colour.mix(BLUE, CREAM, 0.25 + 0.75 * new)
				out:Add(Shape.box(Vector3.new(5 + 2 * new, 0.7 + 0.5 * new, 0.5)):Paint(tone), -25, y, 3.6)
				out:Add(Ink.disc(Shape, 1.6, 1.4, tone, 8), -26.4, y + 2, 3.62)
				for k = -1, 1 do
					out:Add(
						Ink.disc(Shape, 0.7, 0.8, tone, 6),
						-26.4 + k * 0.8,
						y + 3.3 - math.abs(k) * 0.3,
						3.62
					)
				end
			end
			for _, y in { 8.4, 2.8 } do
				for k = -2, 2 do -- dashes
					out:Add(
						Shape.box(Vector3.new(0.8, 0.45, 0.4)):Paint(CHALK),
						-25 + k * 1.3,
						y,
						if y < 5 then 4.8 else 3.6
					)
				end
			end
			-- The tub: nine long, five toes, full of rain.
			local rim = {}
			for i = 0, 17 do
				local a = i / 18 * 2 * pi
				rim[i + 1] = { cos(a) * 3.4, 0.3, 15 + sin(a) * 4.4 }
			end
			out:Add(Shape.tube(rim, 0.55, { closed = true, sides = 5, colour = CREAM }))
			local water = pool(Shape, 6.8, 8.8, 0x9BE8FF, 18):Move(0, 0.35, 15)
			for i = -2, 2 do
				water:Add(pool(Shape, 1.7, 1.7, 0x9BE8FF, 9), i * 1.9, 0.35, 22 - math.abs(i) * 0.7)
			end
			return {
				make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.12 }),
				make.Craft.piece(water, "SmoothPlastic", { reflectance = 0.35 }),
			}
		end,
	},
	["toon/print_hair"] = function(make)
		local Shape = make.Shape
		local line = {}
		for i = 0, 10 do
			local t = i / 10
			table.insert(
				line,
				{ (t - 0.5) * 96, 1.2 + 5 * sin(t * pi) * (0.6 + 0.4 * sin(t * 9)), 15 * sin(t * 5.2) }
			)
		end
		local hair = Shape.tube(line, function(t)
			return 0.35 + 1.5 * sin(math.min(1, t * 1.15) * pi * 0.8)
		end, { sides = 6, smooth = 2, colour = Ink.GOLD, soft = 180 })
		return { make.Craft.piece(hair, "Neon", { light = true }) }
	end,
}
