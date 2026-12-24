-- What a flight through the meadow meets: star, ring, glow ring of the dive, a bee, nest, weather. All face +z.
local Cube = require(script.Parent.Parent.Cube)

local TAU = 2 * math.pi

return {
	-- 3.7 studs across: a box with five boxes around it, and a face.
	["meadow/star"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 4 do
			local a = math.rad(90 + i * 72)
			local arm = Cube.box(Shape, 1.12, 1.12, 0.8, 0xFFC028, 0.2):Turn(0, 0, 45 + 90 + i * 72)
			out:Add(arm, math.cos(a) * 1.16, math.sin(a) * 1.16, 0)
		end
		out:Add(Cube.box(Shape, 1.9, 1.9, 1.1, 0xFFD95A, 0.3))
		for side = -1, 1, 2 do
			out:Add(Cube.box(Shape, 0.36, 0.5, 0.14, Cube.INK, 0.06), side * 0.42, 0.18, 0.56)
			out:Add(Cube.box(Shape, 0.14, 0.14, 0.1, 0xFFFFFF, 0), side * 0.42 - 0.06, 0.3, 0.63)
			out:Add(Cube.box(Shape, 0.3, 0.18, 0.1, 0xFF8E7A, 0.03), side * 0.68, -0.2, 0.56)
		end
		out:Add(Cube.box(Shape, 0.4, 0.14, 0.12, Cube.INK, 0.04), 0, -0.26, 0.56)
		return Cube.with(make, Cube.lit(out, { deep = 0.4 }))
	end,

	-- The ring one flies through: twelve cubes of wood and grass on a string. 11 studs across.
	["meadow/ring"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 11 do
			local a = i / 12 * TAU
			local colour = ({ Cube.WOOD, Cube.WHEAT, Cube.GRASS })[i % 3 + 1]
			local one = Cube.box(Shape, 2.1, 2.3, 2.2, colour, 0.34):Turn(0, 0, math.deg(a))
			out:Add(one, math.cos(a) * 4.6, math.sin(a) * 4.6, 0)
		end
		return Cube.with(make, Cube.lit(out, { deep = 0.5 }))
	end,

	-- The glow ring of the dive: lanterns of paper with a light in them. 9 studs across.
	["meadow/glow"] = function(make)
		local Shape = make.Shape
		local frame, light = Shape.new(), Shape.new()
		for i = 0, 9 do
			local a = i / 10 * TAU
			local x, y, turn = math.cos(a) * 4, math.sin(a) * 4, math.deg(a)
			light:Add(
				Cube.box(Shape, 1.2, 1.2, 1.2, if i % 2 == 0 then 0xFFE9A0 else 0xFFC6D4, 0.1)
					:Turn(0, 0, turn),
				x,
				y,
				0
			)
			for side = -1, 1, 2 do
				frame:Add(
					Cube.box(Shape, 1.5, 0.3, 1.5, Cube.BARK, 0.06):Turn(0, 0, turn),
					x - math.sin(a) * 0.72 * side,
					y + math.cos(a) * 0.72 * side,
					0
				)
			end
		end
		return {
			make.Craft.piece(Cube.lit(frame), "Plaster", { tile = false }),
			make.Craft.piece(light, "Neon", { light = true }),
		}
	end,

	-- In the way: a bee in a bad mood, because somebody told her that honeycombs have six sides. Radius 3.
	["meadow/bee"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 3 do
			out:Add(
				Cube.box(
					Shape,
					4 - i * 0.24,
					3.8 - i * 0.3,
					1.35,
					if i % 2 == 0 then Cube.WHEAT else Cube.INK,
					0.3
				),
				0,
				0,
				1.7 - i * 1.3
			)
		end
		out:Add(Cube.box(Shape, 0.6, 0.6, 1.3, Cube.INK, 0.12), 0, 0, -3)
		for side = -1, 1, 2 do
			out:Add(
				Cube.box(Shape, 2.6, 0.34, 2, 0xDDF2FF, 0.12):Turn(0, 0, side * 24),
				side * 2.2,
				2.5,
				-0.2
			)
			out:Add(Cube.box(Shape, 0.3, 1.2, 0.3, Cube.INK, 0.06), side * 0.9, 2.4, 2)
			out:Add(Cube.box(Shape, 0.6, 0.6, 0.6, Cube.INK, 0.1), side * 0.9, 3, 2.1)
			Cube.eye(Shape, out, side * 0.95, 0.4, 2.42, 1.2, "open")
			-- Brows that say everything.
			out:Add(
				Cube.box(Shape, 1.5, 0.36, 0.34, Cube.INK, 0.08):Turn(0, 0, side * 20),
				side * 0.95,
				1.28,
				2.62
			)
		end
		out:Add(Cube.box(Shape, 1, 0.3, 0.2, Cube.INK, 0.05), 0, -0.9, 2.42)
		return Cube.with(make, Cube.lit(out, { deep = 0.45 }))
	end,

	-- A nest of straw, square like everything. 7 studs across, its hollow at 1.2.
	["meadow/nest"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		out:Add(Cube.box(Shape, 5.6, 0.9, 5.6, 0xD9A43A, 0.2), 0, 0.7, 0)
		for side = 0, 3 do
			local wall = Shape.new()
			for i = 0, 2 do
				wall:Add(
					Cube.box(Shape, 6.9 - i * 0.2, 0.86, 1, if i % 2 == 0 then Cube.WHEAT else 0xE6AC3E, 0.16)
						:Turn(0, (i - 1) * 2, (i - 1) * 1.4),
					0,
					0.6 + i * 0.8,
					2.9
				)
			end
			for i = 0, 3 do
				wall:Add(
					Cube.box(Shape, 0.3, 1.3, 0.3, 0xFFE08A, 0):Turn(0, 0, i * 31 - 46),
					-2.4 + i * 1.6,
					2.9,
					3 + i % 2 * 0.3
				)
			end
			out:Add(wall:Turn(0, side * 90, 0))
		end
		return Cube.with(make, Cube.lit(out, { deep = 0.5 }))
	end,

	-- Weather: petals, square ones.
	["meadow/cell"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 8 do
			local a = i / 9 * TAU
			local size = 1 + i % 3 * 0.3
			out:Add(
				Cube.box(
					Shape,
					size,
					size * 0.3,
					size,
					({ 0xFFB4C6, 0xFFFFFF, 0xFFE08A, 0xB4E87A })[i % 4 + 1],
					0
				)
					:Turn(i * 40, i * 60, i * 25),
				math.cos(a) * (3 + i % 3 * 0.5),
				math.sin(a) * (3 + i % 3 * 0.5),
				math.sin(a * 2) * 1.4
			)
		end
		return Cube.with(make, Cube.lit(out, { deep = 0.35 }))
	end,
}
