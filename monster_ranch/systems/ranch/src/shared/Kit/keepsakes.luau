--[[
	Keepsakes: one for each finished page of the book, each in the hand of its world, front to +z, about 6 across. What they do:
	World/Keepsakes.luau. The parts that move by themselves are recipes of their own, named after the keepsake.
]]
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)

local WHITE, RED, GOLD, SKY = 0xFFFDF5, 0xFF5A5F, 0xFFD23F, 0x5CC6FF

local function toon(make: any, shape: any, unit: number, line: number): any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = 0.26 })
end

return {
	-- ─── Toon Meadows: the meow organ. Five cats sit in five pipes and each knows one note. ──────────
	["toon/keepsake"] = function(make)
		local Shape = make.Shape
		local organ = Shape.box(Vector3.new(8.6, 2.2, 3), { round = 0.5, steps = 1, colour = 0xB78BFF })
			:Move(0, 1.2, 0)
		organ:Split(function(_, y)
			return y - 1.9
		end, 0xD9BFFF)
		for i = 1, 5 do
			local tall = 2.1 + 0.55 * i
			local pipe = Shape.lathe({
				{ 0.62, 0 },
				{ 0.62, tall - 0.5 },
				{ 0.92, tall },
				{ 0.62, tall, true },
				{ 0.5, tall - 0.8 },
				{ 0, tall - 0.8 },
			}, { sides = 6, colour = ({ RED, 0xFF9A3C, GOLD, 0x62D96B, SKY })[i] })
			organ:Add(pipe, -4.8 + i * 1.6, 1.8, -0.2)
		end
		-- White keys, one of them pressed by nobody.
		for i = 1, 7 do
			organ:Add(
				Shape.box(Vector3.new(0.86, 0.28, 1.5), { colour = WHITE })
					:Turn(if i == 5 then 14 else 5, 0, 0)
					:Minor(),
				-3.8 + i * 0.95,
				1.35 + 0.05 * (i % 2),
				2.1
			)
		end
		for _, side in { -1, 1 } do
			organ:Add(Shape.ball(Vector3.new(1.8, 1.1, 2), 2, 2.4):Paint(0xFFB45C), side * 3.6, 0.35, 1)
		end
		return toon(make, organ, 6, 0.16)
	end,

	-- One of the five: only a head, its chin at 0. White, takes a colour.
	["toon/keepsake_cat"] = function(make)
		local Shape = make.Shape
		local cat = Shape.ball(Vector3.new(1.75, 1.45, 1.45), 3, 2.3):Paint(0xFFFFFF):Move(0, 0.7, 0)
		for _, side in { -1, 1 } do
			cat:Add(
				Shape.slab({ { -0.4, 0 }, { 0.4, 0 }, { 0.14 * side, 0.75 } }, 0.36, { colour = 0xF2EAF6 })
					:Turn(0, 0, -side * 12),
				side * 0.55,
				1.15,
				0
			)
		end
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Ink.eye(Shape, 0.46, { points = 6, look = { 0, 0.5 } }), side * 0.42, 0.95, 0.7)
		end
		face:Add(Ink.mouth(Shape, 0.55, 0.5, { points = 6 }), 0, 0.62, 0.74)
		local pieces = toon(make, cat, 1.6, 0.08)
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- ─── Jelly Lagoon: a pudding castle. Whoever lands on it does not stay. ──────────
	["jelly/keepsake"] = function(make)
		local Shape = make.Shape
		local castle = Shape.lathe(
			{ { 0, 2.6 }, { 2.3, 2.5 }, { 2.7, 1.9 }, { 3.2, 0.3 }, { 3, 0 }, { 0, 0 } },
			{ sides = 14, smooth = 1, colour = 0xFF7FB6 }
		)
		for i = 0, 3 do
			local a = math.pi / 4 + i * math.pi / 2
			castle:Add(
				Shape.lathe({ { 0, 2.6 }, { 0.75, 2 }, { 0.95, 0 }, { 0, -0.2 } }, {
					sides = 9,
					smooth = 1,
					colour = if i % 2 == 0 then 0x7CE0FF else 0xC9A0FF,
				}),
				math.cos(a) * 2.5,
				1.5,
				math.sin(a) * 2.5
			)
		end
		return make.Craft.jelly(castle, { unit = 5, gloss = 5, bubbles = 5, core = 0.3 })
	end,

	-- ─── Clay Canyon: a potter's wheel that takes everybody for clay. ──────────
	["clay/keepsake"] = function(make)
		local Shape = make.Shape
		local wheel = Shape.lathe({
			{ 0, 2.4 },
			{ 2.5, 2.4 },
			{ 2.7, 2.1 },
			{ 2.3, 1.8 },
			{ 0.8, 1.6 },
			{ 0.8, 0.6 },
			{ 2.1, 0 },
			{ 0, 0 },
		}, {
			sides = 14,
			smooth = 1,
			colour = 0xC9714B,
		})
		wheel:Add(
			Shape.lathe(
				{ { 0, 0.3 }, { 0.5, 0.4 }, { 0.8, 2 }, { 1.15, 2.2 }, { 1.5, 1.3 }, { 1.05, 0 }, { 0, 0 } },
				{
					sides = 11,
					smooth = 1,
					colour = 0xF2A65A,
					wave = function(a)
						return 1 + 0.05 * math.sin(a * 2 + 1)
					end,
				}
			)
				:Bend(12, 60),
			0,
			2.35,
			0
		)
		for i = 0, 2 do
			wheel:Add(
				Shape.ball(Vector3.new(1.5, 1.1, 1.3), 2):Paint(({ 0xE8895A, 0x5FB6A5, 0xF2C46B })[i + 1]),
				math.cos(i * 2 + 0.4) * 3.1,
				0.4,
				math.sin(i * 2 + 0.4) * 3.1
			)
		end
		return make.Craft.clay(wheel, { unit = 5, dents = 5, fine = 0.24 })
	end,

	-- What one becomes: a pot, 4.6 across and 5 high, open below for the feet, with two eyes. White clay, takes a colour.
	["clay/keepsake_pot"] = function(make)
		local Shape = make.Shape
		local pot = Shape.lathe({
			{ 0, 4.4 },
			{ 1.1, 4.5 },
			{ 1.6, 5 },
			{ 1.75, 4.7 },
			{ 1.35, 4 },
			{ 2.2, 2.7 },
			{ 2.1, 1.4 },
			{ 1.4, 0.6 },
			{ 0, 0.7 },
		}, { sides = 14, smooth = 1, colour = 0xFFF0DC })
		pot:Split(function(_, y, z)
			return 0.22 - math.abs(y - 3.5 - 0.12 * math.sin(z * 6))
		end, 0x7FC9BC)
		for _, side in { -1, 1 } do
			pot:Add(
				Shape.tube({ { side * 1.5, 3.7, 0 }, { side * 2.7, 3.6, 0 }, { side * 2.1, 2.2, 0 } }, 0.3, {
					sides = 6,
					smooth = 2,
					colour = 0xFFF0DC,
				})
			)
		end
		local pieces = make.Craft.clay(pot, { unit = 5, dents = 3, fine = 0.28, streaks = 0.1 })
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Ink.eye(Shape, 0.95, { points = 7, look = { side * 0.4, 0.3 } }), side * 0.66, 2.6, 2.28)
		end
		face:Add(Ink.line(Shape, { { -0.4, 0 }, { 0, -0.2 }, { 0.4, 0 } }, 0.14), 0, 1.75, 2.3)
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- ─── Plush Hills: an elephant with a cold. He sneezes pillows. Trunk towards +z. ──────────
	["plush/keepsake"] = function(make)
		local Shape = make.Shape
		local grey = 0x9DB4E8
		local body = Shape.ball(Vector3.new(4.6, 4.2, 4.4), 2, 2.3):Paint(grey):Move(0, 2.3, -0.6)
		body:Add(Shape.ball(Vector3.new(3.6, 3.3, 3), 3, 2.2):Paint(grey), 0, 4, 1.4)
		body:Add(Shape.tube({ { 0, 3.7, 2.5 }, { 0, 3.1, 3.9 }, { 0, 3.9, 5 }, { 0, 5.2, 5.3 } }, function(t)
			return 0.72 - 0.2 * t
		end, { sides = 8, smooth = 2, colour = grey }))
		for _, side in { -1, 1 } do
			body:Add(
				Shape.ball(Vector3.new(3, 3.2, 0.8), 2, 2.2):Paint(0xFFB3CF):Turn(0, side * 28, side * 8),
				side * 2.6,
				4.1,
				0.7
			)
			body:Add(Shape.ball(Vector3.new(1.7, 1.3, 2), 1, 2.4):Paint(0xC4D2F5), side * 1.4, 0.55, 1.2)
		end
		local pieces = make.Craft.plush(body, {
			unit = 5,
			fine = 0.54,
			button = false,
			patch = 0xFFE08A,
			seams = {
				function(x)
					return x
				end,
			},
		})
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(
				Ink.eye(Shape, 0.62, { points = 7, look = { -side * 0.5, -0.6 } }),
				side * 0.95,
				4.6,
				2.78
			)
			face:Add(Ink.disc(Shape, 0.8, 0.5, 0xFF8FA3, 8), side * 1.3, 3.75, 2.75)
		end
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- What he sneezes: 1.8 across. White, takes a colour.
	["plush/keepsake_pillow"] = function(make)
		local Shape = make.Shape
		local pillow = Shape.box(
			Vector3.new(1.9, 1.9, 0.9),
			{ round = 0.4, steps = 2, cells = 2, bulge = 0.3, colour = 0xFFFFFF }
		)
		return make.Craft.plush(
			pillow,
			{ unit = 1.8, seams = false, patch = false, button = 0xFFD23F, fine = 0.6 }
		)
	end,

	-- ─── Foil Fair: a stand for a ball of mirrors; the ball hangs from (0, 9.2, 1.6). ──────────
	["foil/keepsake"] = function(make)
		local Shape = make.Shape
		local stand =
			Shape.slab(Shape.Outline.star(5, 3, 1.7, 0.3), 0.3, { puff = 0.5, rings = 2, colour = 0xFF5FA8 })
				:Turn(-90, 0, 0)
				:Move(0, 0.4, 0)
		stand:Add(
			Shape.tube(
				{ { 0, 0.4, -1.4 }, { 0, 5, -1.9 }, { 0, 9, -1 }, { 0, 9.7, 0.6 }, { 0, 9.3, 1.6 } },
				0.34,
				{
					sides = 7,
					smooth = 2,
					colour = 0xFFD23F,
				}
			)
		)
		return make.Craft.foil(stand, { unit = 4, seam = false, wrinkles = 0, gloss = 3, fine = 0.4 })
	end,

	-- Hangs from its top; 4 across.
	["foil/keepsake_ball"] = function(make)
		local Shape = make.Shape
		local ball = Shape.new()
		local colours = { 0xF4FBFF, 0xBFE6FF, 0xFFC4E4, 0xFFF0A8, 0xCDBBFF }
		local rows, sides, r = 8, 14, 2
		for row = 0, rows - 1 do
			local a, b = row / rows * math.pi, (row + 1) / rows * math.pi
			for side = 0, sides - 1 do
				local c, d = side / sides * 2 * math.pi, (side + 0.94) / sides * 2 * math.pi
				local function at(up: number, round: number): number
					return ball:Vertex(
						math.sin(up) * math.cos(round) * r,
						math.cos(up) * r - 2.4,
						math.sin(up) * math.sin(round) * r
					)
				end
				local p, q, s, t = at(a, c), at(a, d), at(b * 0.995, d), at(b * 0.995, c)
				local colour = Shape.Colour.of(colours[(row * 3 + side * 2 + row * side) % #colours + 1])
				if row > 0 then
					ball:Triangle(p, q, s, colour, -1, 0)
				end
				if row < rows - 1 then
					ball:Triangle(p, s, t, colour, -1, 0)
				end
			end
		end
		ball:Add(Shape.ball(3.7, 2):Paint(0x7C88B8), 0, -2.4, 0)
		ball:Add(Shape.tube({ { 0, 0, 0 }, { 0, -0.6, 0 } }, 0.3, { sides = 6, colour = 0xFFD23F }))
		return { make.Craft.piece(ball:Soft(0), "SmoothPlastic", { reflectance = 0.25 }) }
	end,

	-- ─── Painted Forest: an easel that paints what it sees. The canvas: 5 x 4, its middle at (0, 4.6, 0.42), leaning back 8. ──
	["painted/keepsake"] = function(make)
		local Shape = make.Shape
		local wood = 0xB9703F
		local easel = Shape.new()
		for _, side in { -1, 1 } do
			easel:Add(
				Shape.tube(
					{ { side * 2.7, 0, 0.3 }, { side * 0.6, 8, -0.95 } },
					0.3,
					{ sides = 5, colour = wood }
				)
			)
		end
		easel:Add(Shape.tube({ { 0, 7.6, -0.95 }, { 0, 0, -3 } }, 0.3, { sides = 5, colour = wood }))
		easel:Add(Shape.box(Vector3.new(6, 0.5, 1.1), { round = 0.15, colour = wood }), 0, 2.3, 0.75)
		easel:Add(
			Shape.box(Vector3.new(5.7, 4.7, 0.4), { round = 0.12, colour = 0xFFF6E3 }):Turn(-8, 0, 0),
			0,
			4.6,
			0.1
		)
		-- Three pots of paint, one runs over.
		for i, colour in { 0xFF5A7A, 0x3FA9F5, 0xFFC93C } do
			easel:Add(
				Shape.lathe(
					{ { 0, 0.8 }, { 0.42, 0.8 }, { 0.46, 0 }, { 0, 0 } },
					{ sides = 7, colour = colour }
				),
				-2 + i * 0.95,
				2.55,
				0.95
			)
		end
		easel:Add(Shape.ball(Vector3.new(2.6, 0.24, 2), 2):Paint(0x3FA9F5):Minor(), 2.7, 0.12, 1.9)
		return make.Craft.painted(easel, {
			unit = 5,
			strokes = 14,
			seed = 3,
			drips = 3,
			where = function(_, y, z)
				return z < 0.2 or y < 2.2
			end,
		})
	end,

	-- ─── Film City: a projector on three legs, glad to have an audience. Lens towards +z. ──────────
	["film/keepsake"] = function(make)
		local Shape = make.Shape
		local machine = Shape.box(Vector3.new(3.2, 2.8, 4), { round = 0.5, steps = 2, colour = 0x3A3A42 })
			:Move(0, 5.2, 0)
		machine:Add(
			Shape.lathe({ { 0, 0 }, { 0.9, 0 }, { 0.8, 0.9 }, { 1.25, 1.6 }, { 1.05, 1.65 }, { 0, 1.2 } }, {
				sides = 12,
				colour = 0xE9E6DC,
			}):Turn(90, 0, 0),
			0,
			4.9,
			1.9
		)
		for i = 0, 2 do
			local a = i / 3 * 2 * math.pi + math.pi / 2
			machine:Add(
				Shape.tube(
					{ { 0, 4, 0 }, { math.cos(a) * 2.6, 0, math.sin(a) * 2.6 } },
					0.3,
					{ sides = 6, colour = 0x24242A }
				)
			)
			machine:Add(
				Shape.ball(Vector3.new(1.3, 0.8, 1.6), 2, 2.3):Paint(0xF4F1E6),
				math.cos(a) * 2.6,
				0.35,
				math.sin(a) * 2.6 + 0.2
			)
		end
		return make.Craft.film(machine, { unit = 4, rim = 0.12, face = { 0, 6, 2.05, 1.5 } })
	end,

	-- One of its two reels: turns around z, 3 across.
	["film/keepsake_reel"] = function(make)
		local Shape = make.Shape
		local reel = Shape.slab(Shape.Outline.circle(1.6, 16), 0.5, { colour = 0xE9E6DC })
		for i = 0, 4 do
			local a = i / 5 * 2 * math.pi
			for _, side in { -1, 1 } do
				reel:Add(
					Ink.disc(Shape, 0.72, 0.72, 0x24242A, 9):Turn(0, if side < 0 then 180 else 0, 0),
					math.cos(a) * 0.95,
					math.sin(a) * 0.95,
					side * 0.3
				)
			end
		end
		return make.Craft.film(reel, { unit = 3, rim = 0.1 })
	end,

	-- ─── Fluff Peaks: a bed of cloud. Nobody has ever stayed awake on it. ──────────
	["fluff/keepsake"] = function(make)
		local Shape = make.Shape
		local cloud = Shape.puff({
			{ 0, 1.2, 0, 2.2 },
			{ -2.4, 1, 0.3, 1.6 },
			{ 2.4, 1.1, -0.2, 1.7 },
			{ -1, 1.2, -1.6, 1.7 },
			{ 1.2, 1.1, 1.5, 1.6 },
			{ -1.4, 0.9, 1.7, 1.3 },
			{ 0.4, 2.6, -2, 1.5 },
			{ -1.6, 2.3, -1.9, 1.2 },
		}, { detail = 3 })
		cloud:Paint(0xFFE6F2)
		local pieces = make.Craft.fluff(cloud, { unit = 5, puffs = 40, length = 0.24 })
		local more = Shape.new()
		for _, side in { -1, 1 } do
			more:Add(
				Ink.line(Shape, { { -0.42, 0.1 }, { 0, -0.18 }, { 0.42, 0.1 } }, 0.16),
				side * 0.85,
				1.5,
				3.35
			)
			more:Add(Ink.disc(Shape, 0.8, 0.5, 0xFFB3CF, 8), side * 1.5, 1, 3.3)
		end
		more:Add(Ink.line(Shape, { { -0.25, 0 }, { 0, -0.14 }, { 0.25, 0 } }, 0.13), 0, 1.05, 3.4)
		pieces[1].shape:Add(more)
		return pieces
	end,

	-- ─── The Moon: a circle of stones that has forgotten how heavy things are. ──────────
	["moon/keepsake"] = function(make)
		local Shape = make.Shape
		local ring = Shape.lathe(
			{ { 0, 0.35 }, { 4, 0.3 }, { 4.4, 0 }, { 0, -0.1 } },
			{ sides = 14, colour = 0x8D91A8 }
		)
		for i = 0, 6 do
			local a = i / 7 * 2 * math.pi
			local tall = 2.4 + 1.5 * (0.5 + 0.5 * math.cos(a + 1.6))
			ring:Add(
				Shape.box(Vector3.new(1.3, tall, 1), { colour = 0xB9BCC9, cells = 1 })
					:Taper(0.7, 1.05)
					:Turn(4 * math.sin(i * 3), -math.deg(a), 6 * math.cos(i * 2)),
				math.cos(a) * 3.6,
				tall / 2 + 0.1,
				math.sin(a) * 3.6
			)
		end
		return make.Craft.moon(ring, {
			unit = 5,
			craters = 3,
			crystals = 3,
			fine = 0.4,
			veins = function(x, _, z)
				return math.sqrt(x * x + z * z) - 2.4
			end,
		})
	end,

	-- ─── What giants leave in the grass, and what the rain makes of it. Three toes towards +z; 4 across. ──────────
	["toon/print"] = function(make)
		local Shape = make.Shape
		local print = Shape.slab(Shape.Outline.rect(3, 2.6, 1.2, 2), 0.1, { colour = 0x3E9A38 })
			:Move(0, -0.6, 0)
		for i = -1, 1 do
			print:Add(Ink.disc(Shape, 1.3, 1.5, 0x3E9A38, 9), i * 1.2, 1.3 - 0.3 * math.abs(i), 0)
		end
		print:Turn(-90, 180, 0)
		return { make.Craft.piece(print, "SmoothPlastic") }
	end,
	["toon/puddle"] = function(make)
		local Shape = make.Shape
		local puddle = Shape.slab(Shape.Outline.rect(2.7, 2.3, 1.05, 2), 0.1, { colour = 0x49C1FA })
			:Move(0, -0.6, 0)
		puddle:Add(Ink.disc(Shape, 0.9, 0.36, 0xE9FBFF, 8), 0.4, -0.2, 0.08)
		for i = -1, 1 do
			puddle:Add(Ink.disc(Shape, 1.05, 1.25, 0x49C1FA, 9), i * 1.2, 1.3 - 0.3 * math.abs(i), 0)
		end
		puddle:Turn(-90, 180, 0)
		return { make.Craft.piece(puddle, "SmoothPlastic", { reflectance = 0.1 }) }
	end,
}
