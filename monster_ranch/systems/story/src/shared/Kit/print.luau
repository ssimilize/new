--[[
	The first footprint: the lake of Toon Meadows once it has become as smooth as glass, and whom one sees in it.

	  toon/print_glass     the water of the heel, 172 x 100; origin in its middle at the surface
	  toon/print_toe       the water of one toe, 44 across; it lights up
	  toon/print_body      somebody, lying on the water: feet at -z, 118 long; without a head
	  toon/print_head      the head, 76 across, 72 high with its ears; origin at the neck, the top towards +z. It has no eyes:
	  toon/print_look      two large dark eyes, origin between them: 24 above the neck; squashed along z they blink
	  toon/print_glad      the same two when it is happy: two arcs (client/Face puts them on)
	  toon/print_lean      neck and shoulders of somebody who leans in, 96 across, 34 deep; origin at the neck, the top towards +z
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
local RIM, SHADE, CLEAR, BROWN = 0xC48F56, 0xF9DFA6, 0xFFFDF4, 0x5A3520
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

-- A flat face of these points around its middle.
local function flat(Shape: any, line: { { number } }, colour: number): any
	local out, tint = Shape.new(), Shape.Colour.of(colour)
	local x, y = 0, 0
	for _, p in line do
		x += p[1] / #line
		y += p[2] / #line
	end
	local middle = out:Vertex(x, y, 0)
	for _, p in line do
		out:Vertex(p[1], p[2], 0)
	end
	for i = 1, #line do
		out:Triangle(middle, middle + i, middle + i % #line + 1, tint, -1, 0)
	end
	return out:Calm(0.95)
end

local function teeth(u: number, count: number): number
	return if u <= 0 or u >= 1 then 0 else 1 - math.abs((u * count) % 1 * 2 - 1)
end

-- Its head: round, full cheeks with fur that stands off, three hairs on top. grow = so much larger all around.
local function skull(grow: number): { { number } }
	local line = {}
	for i = 0, 95 do
		local a = i / 96 * 2 * pi
		local x, y = cos(a), sin(a)
		local down = math.deg(math.atan2(-y, math.abs(x))) -- 0 at the side, 90 below
		local fur = 3.4 * teeth((down + 4) / 54, 3)
		local up = math.deg(math.atan2(y, x)) - 90
		fur += (if math.abs(up) < 5 then 6.5 else 4) * teeth((up + 15) / 30, 3)
		local r = 1 + (grow + fur) / 33
		table.insert(line, { x * (36 + 2.5 * math.max(0, -y)) * r, y * 29 * r })
	end
	return line
end

return {
	["toon/print_glass"] = function(make)
		return { make.Craft.piece(pool(make.Shape, 172, 100, GLASS, 40), "SmoothPlastic") }
	end,
	["toon/print_toe"] = function(make)
		-- Light in water is deepest in the middle: one flat tone would be a plate.
		local out = pool(make.Shape, 44, 44, 0xFFA630, 24)
		for i, tone in { 0xFFC04A, 0xFFD975, 0xFFF0B8 } do
			out:Add(pool(make.Shape, 44 - i * 10, 44 - i * 10, tone, 22), 0, i * 0.12, 0)
		end
		return { make.Craft.piece(out, "Neon", { light = true }) }
	end,
	["toon/print_body"] = function(make)
		local Shape = make.Shape
		-- First the edge of all of it, then all of it: so it is one figure and not many discs.
		local out = Shape.new()
		for layer = 0, 1 do
			local grow, tint, z =
				if layer == 0 then 3.4 else 0, if layer == 0 then RIM else GHOST, layer * 0.25 - 0.5
			for _, side in { -1, 1 } do
				out:Add(oval(Shape, 30 + grow, 40 + grow, tint):Turn(0, 0, side * 8), side * 20, 14, z)
				out:Add(oval(Shape, 21 + grow, 60 + grow, tint):Turn(0, 0, side * 24), side * 41, 58, z)
				out:Add(
					oval(Shape, 34 + grow, 15 + grow, if layer == 0 then RIM else WARM),
					side * 21,
					1,
					z + 0.5
				)
			end
			if layer == 0 then
				out:Add(oval(Shape, 74 + grow, 92 + grow, RIM), 0, 52, z)
			end
		end
		-- The belly is a real slab: it is what far away machines draw as a plain part.
		out:Add(pool(Shape, 74, 92, GHOST, 22):Turn(90, 0, 0):Move(0, 52, 0))
		out:Add(oval(Shape, 48, 60, SHADE), 0, 46, 0.3)
		out:Add(oval(Shape, 44, 54, CLEAR), 0, 48, 0.4)
		for _, side in { -1, 1 } do -- the soles that made all these lakes
			for toe = -1, 1 do
				out:Add(oval(Shape, 5.4, 3.6, 0xFFC2A6), side * 21 + toe * 8, 4.4 - math.abs(toe), 0.45)
			end
			out:Add(oval(Shape, 13, 5, 0xFFC2A6), side * 21, -1.4, 0.45)
		end
		return lay(make, out)
	end,
	["toon/print_head"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for layer = 0, 1 do
			local grow = if layer == 0 then 3.6 else 0
			for _, side in { -1, 1 } do
				local ear = oval(Shape, 25 + grow, 35 + grow, if layer == 0 then RIM else GHOST)
				out:Add(ear:Turn(0, 0, side * -24), side * 24, 48, layer * 0.12)
			end
			out:Add(flat(Shape, skull(grow * 0.55), if layer == 0 then RIM else GHOST), 0, 24, layer * 0.18)
		end
		for _, side in { -1, 1 } do
			local function on(thing: any, x: number, y: number, z: number)
				out:Add(thing, side * x, y, z)
			end
			on(oval(Shape, 14, 21, WARM):Turn(0, 0, side * -24), 24.6, 49.4, 0.14)
			on(oval(Shape, 8, 13, 0xFFC2A6):Turn(0, 0, side * -24), 24.8, 48.6, 0.16)
			on(oval(Shape, 13, 8, 0xFFAFA2), 25.5, 13.5, 0.3)
			on(oval(Shape, 8.5, 4, CLEAR):Turn(0, 0, side * -14), 14.5, 41, 0.3) -- brows
			for hair = 0, 1 do -- whiskers
				on(
					Shape.tube(
						{ { 0, 0, 0 }, { side * 6, 0.6, 0 }, { side * 12, 0.2 - hair, 0 } },
						0.42,
						{ sides = 4, smooth = 1, colour = RIM }
					):Turn(0, 0, side * (8 - hair * 16)),
					30,
					10.5 - hair * 3.4,
					0.4
				)
			end
		end
		-- Under the chin it is a little darker; the muzzle is the lightest of it.
		out:Add(oval(Shape, 47, 13, SHADE), 0, 1.8, 0.24)
		out:Add(oval(Shape, 31, 21, CLEAR), 0, 10.5, 0.3)
		out:Add(oval(Shape, 9.6, 6.6, 0xE77F7A), 0, 16, 0.4)
		out:Add(oval(Shape, 3.4, 1.7, 0xFFD2C9), -1.4, 17.4, 0.45)
		out:Add(
			Shape.tube({
				{ -7.4, 1.6, 0 },
				{ -4.6, -1.5, 0 },
				{ -1.4, -1, 0 },
				{ 0, 1.8, 0 },
				{ 1.4, -1, 0 },
				{ 4.6, -1.5, 0 },
				{ 7.4, 1.6, 0 },
			}, 0.72, { sides = 5, smooth = 2, colour = BROWN }),
			0,
			9.6,
			0.45
		)
		return lay(make, out)
	end,
	["toon/print_look"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for _, side in { -1, 1 } do
			local function on(thing: any, x: number, y: number, z: number)
				out:Add(thing, side * 14.5 + x, y, z)
			end
			on(oval(Shape, 15.6, 19.4, CLEAR), 0, -0.4, 0.46)
			on(oval(Shape, 14, 18, 0x3A2116), 0, 0, 0.5)
			on(oval(Shape, 11, 10.5, 0x8A5328), 0, -2.8, 0.54)
			on(oval(Shape, 7, 5.4, 0xD8933F), 0, -4.4, 0.58)
			on(oval(Shape, 7.6, 10, 0x24130D), 0, 0.4, 0.62)
			on(oval(Shape, 5.2, 6, 0xFFFFFF), 2.7, 4.2, 0.68)
			on(oval(Shape, 2.4, 2.6, 0xFFFFFF), -2.8, -4.2, 0.68)
		end
		return lay(make, out)
	end,
	["toon/print_glad"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for _, side in { -1, 1 } do
			out:Add(
				Shape.tube(
					{ { -7, -2.4, 0 }, { -4, 1.8, 0 }, { 0, 3.4, 0 }, { 4, 1.8, 0 }, { 7, -2.4, 0 } },
					1.25,
					{ sides = 5, smooth = 2, colour = BROWN }
				),
				side * 14.5,
				-0.5,
				0.5
			)
		end
		return lay(make, out)
	end,
	["toon/print_lean"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for layer = 0, 1 do
			local line, grow = {}, if layer == 0 then 2 else 0
			for i = 0, 40 do -- from one side over both shoulders to the other, and back below
				local u = i / 40 * 2 - 1
				table.insert(line, { u * (46 + grow), 6 + grow - 27 * math.abs(u) ^ 3.2 })
			end
			for i = 0, 20 do
				local u = 1 - i / 20 * 2
				table.insert(line, { u * (46 + grow), -21 - 9 * (1 - u * u) })
			end
			out:Add(flat(Shape, line, if layer == 0 then RIM else GHOST), 0, 0, layer * 0.14 - 0.4)
		end
		out:Add(oval(Shape, 40, 14, SHADE), 0, -3, -0.2)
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
		return { make.Craft.piece(out, "Snow", { tile = false }) }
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
		-- It lies on the water in one long wave, and its tip is a curl.
		local line = {}
		for i = 0, 9 do
			local t = i / 9
			table.insert(line, { t * 74 - 48, 1 + 2.4 * sin(t * pi), 15 * sin(t * 5.2) })
		end
		local last = line[#line]
		for i = 1, 7 do
			local a, r = i * 0.82, 9 - i * 0.95
			table.insert(
				line,
				{ last[1] + 9 + r * sin(a - 1.4), 1 + 0.5 * i, last[3] + 2 + r * -cos(a - 1.4) }
			)
		end
		local hair = Shape.tube(line, function(t)
			return 0.22 + 0.75 * sin(math.min(1, t * 1.1) * pi * 0.85)
		end, { sides = 6, smooth = 2, colour = Ink.GOLD, soft = 180 })
		return { make.Craft.piece(hair, "Neon", { light = true }) }
	end,
}
