-- What a flight through the Pirate Sky meets: star, ring, glow ring of the dive, the one in a bad mood, nest, weather. All face +z.
local Deck = require(script.Parent.Parent.Deck)

local TAU = 2 * math.pi

local function circle(radius: number, count: number): { any }
	local points = {}
	for i = 0, count - 1 do
		local a = i / count * TAU
		points[i + 1] = { math.cos(a) * radius, math.sin(a) * radius, 0 }
	end
	return points
end

return {
	-- 3.6 studs across: a starfish of gold who wears an eye patch and is very proud of it.
	["pirate/star"] = function(make)
		local Shape = make.Shape
		local out = Shape.slab(
			Shape.Outline.star(5, 1.85, 1.02, 0.5),
			0.8,
			{ puff = 0.55, rings = 2, colour = 0xFFD24A }
		)
		out:Paint(function(_, y)
			return Shape.Colour.mix(0xFF9A2A, 0xFFE27A, math.clamp(0.5 + y * 0.4, 0, 1))
		end)
		Deck.lit(out, { deep = 0.35, calm = 0.85 })
		local more = Shape.new()
		Deck.on(out, Deck.eye(Shape, 0.56, { iris = 0x1E9A98, points = 14 }), 0.42, 0.18, more, 0.06)
		Deck.on(out, Deck.disc(Shape, 0.66, 0.6, Deck.INK, 12), -0.42, 0.16, more, 0.08)
		Deck.on(
			out,
			Deck.line(Shape, { { -0.9, 0.3 }, { 0, 0.52 }, { 0.8, 0.86 } }, 0.12, Deck.INK),
			0,
			0.1,
			more,
			0.12
		)
		Deck.on(
			out,
			Deck.line(
				Shape,
				{ { -0.3, 0.06 }, { -0.1, -0.1 }, { 0.12, -0.1 }, { 0.34, 0.12 } },
				0.1,
				Deck.INK
			),
			0.04,
			-0.4,
			more,
			0.06
		)
		return Deck.with(make, out, more)
	end,

	-- The ring one flies through: a ship's wheel without its hub. 11 studs across, its handles outside.
	["pirate/ring"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe({
			{ 4, -0.7, true },
			{ 5.3, -0.7, true },
			{ 5.3, 0.7, true },
			{ 4, 0.7, true },
			{ 4, -0.7, true },
		}, { sides = 32, colour = Deck.WOOD, open = true })
			:Outward()
			:Turn(90, 0, 0)
		local more = Shape.new()
		for _, r in { 3.95, 5.35 } do
			more:Add(
				Shape.tube(circle(r, 32), 0.26, { sides = 6, smooth = 1, closed = true, colour = Deck.GOLD })
			)
		end
		for i = 0, 7 do
			local a = i / 8 * TAU
			local handle = Shape.lathe({
				{ 0.36, 0 },
				{ 0.36, 0.5 },
				{ 0.62, 1.2 },
				{ 0.4, 1.9 },
				{ 0, 2.2 },
			}, { sides = 7, colour = Deck.WOOD, open = true }):Outward()
			more:Add(handle:Turn(0, 0, math.deg(a) - 90), math.cos(a) * 5.2, math.sin(a) * 5.2, 0)
			for side = -1, 1, 2 do
				local stud = Deck.disc(Shape, 0.7, 0.7, Deck.GOLD, 8)
				if side < 0 then
					stud:Turn(0, 180, 0)
				end
				more:Add(stud, math.cos(a) * 4.65, math.sin(a) * 4.65, side * 0.76)
			end
		end
		return Deck.with(make, Deck.lit(out:Add(more), { deep = 0.4, calm = 0.75 }))
	end,

	-- The glow ring of the dive: a rope with lanterns. 9 studs across.
	["pirate/glow"] = function(make)
		local Shape = make.Shape
		local wire =
			Shape.tube(circle(4, 28), 0.24, { sides = 6, closed = true, smooth = 1, colour = Deck.ROPE })
		local light = Shape.new()
		for i = 0, 9 do
			local a = i / 10 * TAU
			local lamp = Shape.lathe(
				{ { 0, -0.7 }, { 0.5, -0.6, true }, { 0.72, 0 }, { 0.5, 0.6, true }, { 0, 0.7 } },
				{ sides = 10, colour = if i % 2 == 0 then 0xFFE48A else 0x9FF4E6 }
			)
			light:Add(lamp, math.cos(a) * 4, math.sin(a) * 4, 0)
		end
		return {
			make.Craft.piece(wire:Calm(0.9), "Plaster", { tile = false }),
			make.Craft.piece(light, "Neon", { light = true }),
		}
	end,

	-- In the way: a puffer fish who has heard enough about capybaras. Radius 3.
	["pirate/puffer"] = function(make)
		local Shape = make.Shape
		local out = Shape.ball(Vector3.new(5, 4.7, 4.8), 6):Paint(0xF0A03A)
		out:Split(function(x, y, z)
			return -0.5 - y - 0.1 * x * x + z * 0.12
		end, function()
			return 0xFFF2D8
		end)
		Deck.lit(out, { deep = 0.5 })
		local more = Shape.new()
		-- Spines all around, none in his face.
		out:Scatter(Shape.lathe({ { 0.36, 0 }, { 0, 1.15 } }, { sides = 5, colour = 0xFFE0A0 }), 30, 4, {
			apart = 0.9,
			where = function(x, y, z)
				return not (z > 1.2 and math.abs(x) < 2 and y > -1.6 and y < 1.8)
			end,
		})
		local body = Shape.ball(Vector3.new(5, 4.7, 4.8), 5)
		Deck.face(Shape, body, more, {
			size = 1.3,
			apart = 0.95,
			y = 0.5,
			iris = 0xE0384C,
			mouth = "oh",
			wide = 0.8,
			low = 1.4,
			points = 16,
			lift = 0.1,
		})
		for side = -1, 1, 2 do
			Deck.on(
				body,
				Deck.line(Shape, { { -0.8, -side * 0.36 }, { 0.8, side * 0.36 } }, 0.4, 0x8A4A1C),
				side * 0.95,
				1.5,
				more,
				0.2
			)
			local fin = Shape.slab(
				Shape.Outline.smooth({ { 0, 0.6 }, { 1.7, 1.1 }, { 1.3, 0 }, { 1.7, -1.1 }, { 0, -0.6 } }, 2),
				0.3,
				{ colour = 0xE0702A }
			)
			if side < 0 then
				fin:Mirror("x")
			end
			more:Add(Deck.lit(fin, { deep = 0.4 }), side * 2.3, -0.2, 0)
		end
		return Deck.with(make, out, more)
	end,

	-- A nest: half a barrel with straw in it. 7 studs across, its hollow at 1.2.
	["pirate/nest"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe({
			{ 0, 0 },
			{ 2.7, 0, true },
			{ 3.4, 1.3 },
			{ 3.5, 2.6, true },
			{ 3.1, 2.6, true },
			{ 2.8, 1.4 },
			{ 0, 1.1 },
		}, { sides = 20, colour = Deck.WOOD })
		for _, p in { { 0.7, 3.12 }, { 2, 3.54 } } do
			out:Add(Shape.lathe({
				{ p[2] - 0.1, p[1] - 0.25 },
				{ p[2] + 0.1, p[1] - 0.2, true },
				{ p[2] + 0.12, p[1] + 0.2, true },
				{ p[2] - 0.1, p[1] + 0.25 },
			}, { sides = 24, colour = Deck.GOLD, open = true }):Outward())
		end
		Deck.lit(out, { deep = 0.5 })
		local more = Shape.new()
		for i = 0, 17 do
			local a, r = i * 2.4, 2.2 + 0.7 * ((i * 0.618) % 1)
			local straw = Shape.tube({ { -1.2, 0, 0 }, { 0, 0.26, 0 }, { 1.2, 0, 0 } }, 0.17, {
				sides = 4,
				colour = if i % 3 == 0 then 0xFFE49A else 0xF0C25E,
			})
			more:Add(
				straw:Turn(0, math.deg(-a) + 80 + i % 4 * 8, i % 3 * 9 - 9),
				math.cos(a) * r,
				2 + 0.5 * (i % 3) * 0.6,
				math.sin(a) * r
			)
		end
		return Deck.with(make, out, Deck.lit(more, { deep = 0.35 }))
	end,

	-- Weather: gold pieces and feathers.
	["pirate/cell"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 6 do
			local a = i / 7 * TAU
			local one = if i % 2 == 0
				then Shape.lathe(
					{ { 0, -0.16 }, { 0.9, -0.16, true }, { 0.9, 0.16, true }, { 0, 0.16 } },
					{ sides = 10, colour = Deck.GOLD }
				)
				else Shape.slab(
					Shape.Outline.smooth({ { 0, -1.4 }, { 0.5, 0 }, { 0, 1.4 }, { -0.5, 0 } }, 2),
					0.16,
					{ colour = 0xFFFDF6 }
				)
			out:Add(
				one:Turn(i * 40, i * 60, i * 80),
				math.cos(a) * (3 + i % 3 * 0.5),
				math.sin(a) * (3 + i % 3 * 0.5),
				math.sin(a * 2) * 1.4
			)
		end
		return Deck.with(make, Deck.lit(out, { deep = 0.35 }))
	end,
}
