--[[
	  chords/camp        a fire between stones, a kettle over it, four logs to sit on; 12 wide, stands on the origin
	  chords/suitcase    small, too full, a sleeve looks out, stickers of the lands; 2 wide, stands on the origin, front +z
]]
local STONE, STONE2, WOOD, DARK, KETTLE, RIM = 0xC9C3D6, 0xA59EB8, 0xB9794B, 0x7A4A30, 0x5B6BA8, 0x8FA0DD
local FIRE, HOT, HEART = 0xFF8A3C, 0xFFC93C, 0xFFF1A8
local CASE, CASE2, BRASS, INK, SLEEVE, CREAM = 0xE8744F, 0xC2543A, 0xFFCF55, 0x4A2B3C, 0x6FD3F2, 0xFFF4DC

return {
	["chords/camp"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local shape = Shape.lathe(
			{ { 0, 0 }, { 2.7, 0 }, { 2.5, 0.22 }, { 0, 0.3 } },
			{ sides = 14, colour = DARK }
		)
		for n = 0, 8 do
			local a = n / 9 * 2 * math.pi
			local k = 0.9 + 0.35 * ((n * 4) % 5) / 5
			shape:Add(
				Shape.ball(Vector3.new(1.15 * k, 0.8 * k, 0.95 * k), 1)
					:Paint(if n % 3 == 0 then STONE2 else STONE)
					:Turn(0, math.deg(a) + 20 * (n % 2), 0),
				math.sin(a) * 2.5,
				0.28,
				math.cos(a) * 2.5
			)
		end
		for n = 0, 2 do
			local a = n / 3 * math.pi
			local dx, dz = math.sin(a) * 1.7, math.cos(a) * 1.7
			shape:Add(
				Shape.tube(
					{ { dx, 0.3, dz }, { 0, 0.72, 0 }, { -dx, 0.34, -dz } },
					0.27,
					{ sides = 5, smooth = 1, cap = "flat", colour = WOOD }
				)
			)
		end
		-- three sticks, a chain, a kettle with a lid that dances
		for n = 0, 2 do
			local a = n / 3 * 2 * math.pi + 0.5
			shape:Add(Shape.tube({
				{ math.sin(a) * 3.1, 0, math.cos(a) * 3.1 },
				{ math.sin(a) * -0.25, 6.4, math.cos(a) * -0.25 },
			}, 0.16, { sides = 4, cap = "flat", colour = WOOD }))
		end
		shape:Add(
			Shape.tube({ { 0, 6, 0 }, { 0, 4.4, 0 } }, 0.07, { sides = 4, cap = "flat", colour = STONE2 })
		)
		shape:Add(
			Shape.lathe(
				{ { 0, 2.5 }, { 0.8, 2.55 }, { 1.2, 3 }, { 1.14, 3.6 }, { 0.8, 3.95 }, { 0, 4 } },
				{ sides = 14, colour = KETTLE }
			)
		)
		shape:Add(
			Shape.lathe(
				{ { 0, 3.96 }, { 0.82, 3.92 }, { 0.7, 4.14 }, { 0, 4.3 } },
				{ sides = 12, colour = RIM }
			)
		)
		shape:Add(Shape.ball(Vector3.new(0.3, 0.3, 0.3), 1):Paint(BRASS), 0, 4.4, 0)
		shape:Add(
			Shape.tube(
				{ { 1.1, 3.1, 0 }, { 1.7, 3.4, 0 }, { 1.95, 3.95, 0 } },
				0.2,
				{ sides = 6, smooth = 1, cap = "flat", colour = KETTLE }
			)
		)
		-- logs between the five
		for n = 0, 3 do
			local a = (n + 0.5) / 5 * 2 * math.pi
			local log = Shape.tube(
				{ { -1.7, 0.55, 0 }, { 0, 0.62, 0.12 }, { 1.7, 0.55, 0 } },
				0.6,
				{ sides = 7, smooth = 1, cap = "flat", colour = WOOD }
			)
			log:Turn(0, math.deg(a), 0)
			shape:Add(log, math.sin(a) * 5.6, 0, math.cos(a) * 5.6)
		end
		local flame = Shape.new()
		for n, tongue in
			{
				{ 0, 0, 1.7, 2.5, FIRE },
				{ 0.55, 0.3, 1, 1.6, FIRE },
				{ -0.6, 0.12, 1.05, 1.8, FIRE },
				{ 0.05, 0.12, 1.1, 1.75, HOT },
				{ 0.02, 0.24, 0.66, 1.05, HEART },
			}
		do
			local line = {}
			for i = 0, 5 do
				local t = i / 5
				line[i + 1] = { tongue[3] * 0.5 * math.sin(math.pi * t ^ 0.62), 0.45 + tongue[4] * t }
			end
			flame:Add(
				Shape.lathe(line, { sides = 7, colour = tongue[5] }):Turn(0, 0, 5 * (n % 3 - 1)),
				tongue[1],
				0,
				tongue[2]
			)
		end
		return Craft.pieces(
			Craft.toon(shape, { unit = 6, seed = 41 }),
			{ Craft.piece(flame, "Neon", { tile = false }) }
		)
	end,

	["chords/suitcase"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local shape = Shape.box(Vector3.new(2, 1.3, 0.72), { bevel = 0.2 }):Paint(CASE)
		shape:Move(0, 0.68, 0)
		-- it does not quite shut
		shape:Add(
			Shape.box(Vector3.new(2.06, 0.12, 0.76), { bevel = 0.05 }):Paint(CREAM):Turn(0, 0, 2),
			0,
			1.02,
			0
		)
		for side = -1, 1, 2 do
			shape:Add(
				Shape.box(Vector3.new(0.2, 1.36, 0.78), { bevel = 0.05 }):Paint(CASE2),
				side * 0.62,
				0.68,
				0
			)
			shape:Add(
				Shape.box(Vector3.new(0.26, 0.22, 0.1), { bevel = 0.04 }):Paint(BRASS),
				side * 0.62,
				1.02,
				0.4
			)
			for front = -1, 1, 2 do
				shape:Add(
					Shape.ball(Vector3.new(0.3, 0.3, 0.3), 2):Paint(BRASS),
					side * 0.9,
					if front > 0 then 0.14 else 1.24,
					0.26
				)
			end
		end
		shape:Add(
			Shape.tube(
				{ { -0.36, 1.3, 0 }, { -0.26, 1.62, 0 }, { 0.26, 1.62, 0 }, { 0.36, 1.3, 0 } },
				0.075,
				{ sides = 7, smooth = 3, colour = INK }
			)
		)
		-- the sleeve of a pajama
		shape:Add(
			Shape.tube(
				{ { 0.12, 1.02, 0.3 }, { 0.2, 0.98, 0.52 }, { 0.26, 0.6, 0.6 } },
				0.13,
				{ sides = 8, smooth = 2, cap = "round", colour = SLEEVE }
			)
		)
		shape:Add(Shape.ball(Vector3.new(0.34, 0.16, 0.34), 2):Paint(CREAM), 0.26, 0.56, 0.6)
		-- where it has been already
		shape:Add(Shape.ball(Vector3.new(0.42, 0.42, 0.06), 2):Paint(0x9BE070), -0.22, 0.44, 0.36)
		shape:Add(Shape.ball(Vector3.new(0.16, 0.16, 0.06), 2):Paint(CREAM), -0.22, 0.44, 0.39)
		shape:Add(
			Shape.box(Vector3.new(0.4, 0.28, 0.05), { bevel = 0.02 }):Paint(0xFF7FA6):Turn(0, 0, 14),
			-0.2,
			0.8,
			0.36
		)
		return Craft.toon(shape, { unit = 2, seed = 15 })
	end,
}
