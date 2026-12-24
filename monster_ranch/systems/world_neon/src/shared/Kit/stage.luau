-- What Neon Stage is built of: the tower of singing speakers, records, screens, beams, the mirror ball, stands full of fans.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Lux = require(script.Parent.Parent.Lux)
local Screens = require(script.Parent.Parent.Screens)

local TAU = 2 * math.pi

-- One storey of the tower, 60 high, 34 round, y from 0: a drum of loudspeakers. On each of its three sides a face: two
-- tweeters are the eyes, the bass is the mouth.
local function storey(mood: string, one: number, two: number): any
	return function(make)
		local Shape = make.Shape
		local body = Shape.lathe({
			{ 0, 0 },
			{ 27, 0 },
			{ 31, 1.5 },
			{ 33, 5 },
			{ 33, 11 },
			{ 33, 50 },
			{ 33, 55 },
			{ 31, 58.5 },
			{ 27, 60 },
			{ 0, 60 },
		}, { sides = 28, colour = Lux.BODY })
		Lux.body(body)
		Lux.lit(body, function(x, y, z)
			return if x * x + z * z < 900 then 99 else math.abs(y - 5)
		end, one, 6)
		Lux.lit(body, function(x, y, z)
			return if x * x + z * z < 900 then 99 else math.abs(y - 55)
		end, two, 6)
		local light = Lux.neon(
			Shape,
			Lux.belt(33.4, 28, 5),
			0.9,
			{ colour = one, closed = true, sides = 4, out = Lux.outward }
		)
		light:Add(
			Lux.neon(
				Shape,
				Lux.belt(33.4, 28, 55),
				0.9,
				{ colour = two, closed = true, sides = 4, out = Lux.outward }
			)
		)
		-- From below one looks into a ring of lamps.
		light:Add(Lux.neon(Shape, Lux.belt(18, 22, -0.3), 0.9, {
			colour = Lux.GOLD,
			closed = true,
			sides = 3,
			out = function()
				return 0, -1, 0
			end,
		}))
		for side = 0, 2 do
			local front, glow = Shape.new(), Shape.new()
			-- The mouth: a bass cone that stands out a little, a rim of light around it.
			local cone = Shape.lathe({
				{ 14.5, 0 },
				{ 14.5, 2.6 },
				{ 12.6, 3.2 },
				{ 11.4, 2.4 },
				{ 6, -1.4 },
				{ 5.2, -0.8 },
				{ 3, 0.6 },
				{ 0, 1 },
			}, {
				sides = 18,
				colour = 0x3D2A9C,
			}):Turn(90, 0, 0)
			cone:Paint(function(x, y, z)
				local r = math.sqrt(x * x + y * y)
				if r > 11 then
					return 0x4B36B8
				elseif r < 5.6 then
					return Shape.Colour.mix(0xFF6FB6, 0xC4186E, math.clamp((r - 1) / 5, 0, 1))
				end
				return Shape.Colour.mix(0x5A0F56, 0x1C0B40, math.clamp((z + 1.4) / 3.6, 0, 1))
			end)
			cone:Calm(0.8)
			front:Add(cone, 0, 21, 34.6)
			glow:Add(
				Lux.neon(Shape, Lux.ring(13.7, 24), 0.8, { colour = one, closed = true, sides = 3 }),
				0,
				21,
				38.1
			)
			for eye = -1, 1, 2 do
				local ball = Shape.lathe(
					{ { 7.2, 0 }, { 7.2, 2.4 }, { 6, 3 }, { 0, 3.4 } },
					{ sides = 16, colour = 0x4B36B8 }
				):Turn(90, 0, 0)
				ball:Calm(0.6)
				front:Add(ball, eye * 9.6, 42, 31)
				if mood == "sing" then
					front:Add(
						Lux.line(
							Shape,
							{ { -4.2, -1.4 }, { -2.4, 2 }, { 2.4, 2 }, { 4.2, -1.4 } },
							1.5,
							0xFFFFFF
						),
						eye * 9.6,
						41.6,
						34.8
					)
				else
					front:Add(Lux.disc(Shape, 10, 10.6, 0xFFFFFF, 18), eye * 9.6, 42, 34.5)
					front:Add(
						Lux.eye(Shape, 7, { iris = two, points = 14 }),
						eye * 9.6 - eye * 0.7,
						41.6,
						34.7
					)
				end
				glow:Add(
					Lux.neon(Shape, Lux.ring(6.8, 18), 0.5, { colour = two, closed = true, sides = 3 }),
					eye * 9.6,
					42,
					33.6
				)
			end
			body:Add(front:Turn(0, side * 120, 0))
			light:Add(glow:Turn(0, side * 120, 0))
		end
		return Lux.with(make, body, light)
	end
end

-- A wall of light, 48 x 37 with its frame, Origin in its middle. The picture is
-- drawn round and whole; the dark grid of the lamps lies over it.
local WIDE, HIGH, CELL = 22.4, 16.8, 1.6

local function screen(picture: (any) -> any, frame: number, back: number): any
	return function(make)
		local Shape = make.Shape
		local Colour = Shape.Colour
		local cells = Shape.new()
		-- Behind the star: rays, in the two shades of its colour.
		local RAYS = 24
		local function edge(i: number): (number, number)
			local a = i / RAYS * TAU + 0.05
			local c, s = math.cos(a), math.sin(a)
			local far = math.min(WIDE / math.max(math.abs(c), 1e-6), HIGH / math.max(math.abs(s), 1e-6))
			return c * far, s * far
		end
		for i = 0, RAYS - 1 do
			local ax, ay = edge(i)
			local bx, by = edge(i + 1)
			local colour = Colour.of(Colour.mix(back, Lux.INK, if i % 2 == 0 then 0.35 else 0.62))
			local m = cells:Vertex(0, 0, 0)
			if math.abs(math.abs(ax) - WIDE) < 1e-6 ~= (math.abs(math.abs(bx) - WIDE) < 1e-6) then
				-- Around the corner.
				local corner = cells:Vertex(WIDE * math.sign(ax + bx), HIGH * math.sign(ay + by), 0)
				local a, b = cells:Vertex(ax, ay, 0), cells:Vertex(bx, by, 0)
				cells:Triangle(m, a, corner, colour, -1, 0)
				cells:Triangle(m, corner, b, colour, -1, 0)
			else
				cells:Triangle(m, cells:Vertex(ax, ay, 0), cells:Vertex(bx, by, 0), colour, -1, 0)
			end
		end
		cells:Add(picture(Shape), 0, 0, 0.12)
		-- Neon burns twice as bright as its colour.
		cells:Paint(function(_, _, _, _, _, _, old)
			return Colour.mix(old, 0x000000, 0.16)
		end)
		local function strip(ax: number, ay: number, bx: number, by: number, pieces: number)
			local w = if ax == bx then 0.13 else 0
			local h = if ax == bx then 0 else 0.13
			for k = 0, pieces - 1 do
				local x, y = ax + (bx - ax) * k / pieces, ay + (by - ay) * k / pieces
				local u, v = ax + (bx - ax) * (k + 1) / pieces, ay + (by - ay) * (k + 1) / pieces
				local p, q = cells:Vertex(x + w, y - h, 0.75), cells:Vertex(u + w, v - h, 0.75)
				local r, s = cells:Vertex(u - w, v + h, 0.75), cells:Vertex(x - w, y + h, 0.75)
				cells:Triangle(p, q, r, Colour.of(0x0C0626), -1, 0)
				cells:Triangle(p, r, s, Colour.of(0x0C0626), -1, 0)
			end
		end
		for i = 0, WIDE * 2 / CELL do
			strip(-WIDE + i * CELL, -HIGH, -WIDE + i * CELL, HIGH, 1)
		end
		for i = 0, HIGH * 2 / CELL do
			strip(-WIDE, -HIGH + i * CELL, WIDE, -HIGH + i * CELL, 1)
		end

		local wide, high = WIDE + 1.6, HIGH + 1.6
		local board = Shape.box(
			Vector3.new(wide * 2 + 2, high * 2 + 2, 3),
			{ round = 1.4, steps = 2, colour = 0x34208C }
		)
		board:Move(0, 0, -1.7)
		board:Calm(0.5)
		local line = Lux.round({ { -wide, -high }, { wide, -high }, { wide, high }, { -wide, high } }, 2.4, 3)
		for i, p in line do
			line[i] = { p[1], p[2], 0.5 }
		end
		cells:Add(Lux.neon(Shape, line, 0.7, { colour = frame, closed = true, sides = 6 }))
		return Lux.with(make, board, cells)
	end
end

local function wave(one: number, two: number): any
	return function(make)
		local Shape = make.Shape
		local light =
			Lux.neon(Shape, Lux.ring(45, 56), 0.85, { colour = one, closed = true, sides = 4, core = 0.5 })
		light:Add(
			Lux.neon(Shape, Lux.ring(48.6, 48), 0.4, { colour = two, closed = true, sides = 3, core = 0 })
		)
		return { make.Craft.piece(light, "Neon", { light = true }) }
	end
end

local function down(): (number, number, number)
	return 0, -1, 0
end

local function pad(sign: string, one: number, two: number): any
	return function(make)
		local Shape = make.Shape
		local body = Shape.lathe({
			{ 0, -5 },
			{ 38, -5 },
			{ 40, -6.4 },
			{ 44, -6.4 },
			{ 46, -4.4 },
			{ 46, -1.6 },
			{ 44, 0 },
			{ 41, 0 },
			{ 40, -0.6 },
			{ 0, -0.6 },
		}, {
			sides = 34,
			colour = Lux.BODY,
		})
		body:Paint(function(x, _, z, _, ny)
			local r = math.sqrt(x * x + z * z)
			if ny < -0.6 and r < 39 then
				return 0x3A1E9C
			elseif ny > 0.6 and r < 40.5 then
				return Shape.Colour.mix(one, 0x3A1E9C, 0.45)
			end
			return 0x3E2AA0
		end)
		body:Calm(0.6)
		local light = Lux.neon(
			Shape,
			Lux.belt(39.4, 34, -5.6),
			1.1,
			{ colour = one, closed = true, sides = 6, out = down }
		)
		local outline = if sign == "heart"
			then Shape.Outline.heart(42, 32)
			else Shape.Outline.star(5, 27, 14.5, 0.45)
		local points = {}
		for i, p in outline do
			points[i] = { p[1], -6, p[2] }
		end
		light:Add(Lux.neon(Shape, points, 1.5, { colour = two, closed = true, sides = 6, out = down }))
		-- The same sign on top, for those who come down.
		for i, p in outline do
			points[i] = { p[1], 0, p[2] }
		end
		light:Add(Lux.neon(Shape, points, 1.3, {
			colour = two,
			closed = true,
			sides = 4,
			out = function()
				return 0, 1, 0
			end,
		}))
		return Lux.with(make, body, light)
	end
end

return Far.Recipes({
	["neon/storey_sing"] = { landmark = true, make = storey("sing", Lux.PINK, Lux.CYAN) },
	["neon/storey_look"] = { landmark = true, make = storey("look", Lux.CYAN, Lux.PINK) },

	["neon/screen_kitten"] = { landmark = true, make = screen(Screens.kitten, Lux.CYAN, 0x1F7FE0) },
	["neon/screen_frog"] = { landmark = true, make = screen(Screens.frog, Lux.PINK, 0xC01E8C) },
	["neon/screen_chick"] = { landmark = true, make = screen(Screens.chick, Lux.PURPLE, 0x7A2EE0) },
	["neon/screen_heart"] = { landmark = true, make = screen(Screens.heart, Lux.GOLD, 0xE0268C) },

	-- An island that is a record, 44 across, its top at 0. Who climbs sees its label, and the label sleeps.
	["neon/record"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local rows: any = { { 0, 0 }, { 8, 0 }, { 21, 0 }, { 22, -0.8 }, { 22, -1.8 }, { 21, -2.6 } }
			for r = 19.6, 10, -3 do
				table.insert(rows, { r + 0.5, -2.6 })
				table.insert(rows, { r - 0.5, -2.9 })
			end
			table.insert(rows, { 9.4, -3.2 })
			table.insert(rows, { 0, -4.4 })
			local disc = Shape.lathe(rows, { sides = 34, colour = 0x1C1258 })
			-- Two bands of light turn on its grooves, as on a real one.
			disc:Paint(function(x, _, z, _, ny)
				local r, a = math.sqrt(x * x + z * z), math.atan2(z, x)
				if ny < -0.2 and r < 9.6 then
					return Shape.Colour.mix(0xFF5CB4, 0xFF2E9A, r / 9.6)
				elseif ny > 0.5 then
					return 0x4B36B8
				end
				local shine = math.max(0, math.cos(a * 2 + 0.6)) ^ 6
				local groove = if ny < -0.98 then 0.12 else 0
				return Shape.Colour.mix(0x1C1258, 0x9F7BFF, shine * 0.75 + groove)
			end)
			Lux.lit(disc, function(x, y, z)
				return 22 - math.sqrt(x * x + z * z) + (if y > -1 then 3 else 0)
			end, Lux.CYAN, 3.5)
			disc:Calm(0.25)
			local face = Shape.new()
			for side = -1, 1, 2 do
				face:Add(
					Lux.line(Shape, { { -2, 0.5 }, { -1, -0.8 }, { 1, -0.8 }, { 2, 0.5 } }, 1.1),
					side * 3.4,
					1,
					0
				)
				face:Add(Lux.disc(Shape, 2.4, 1.5, 0xFFB4DE, 14), side * 5.6, -1.2, 0)
			end
			face:Add(
				Lux.line(
					Shape,
					{ { -1.4, 0.3 }, { -0.7, -0.4 }, { 0, 0.3 }, { 0.7, -0.4 }, { 1.4, 0.3 } },
					0.5
				),
				0,
				-1.6,
				0
			)
			disc:Add(face:Turn(90, 0, 0):Move(0, -4.7, 0))
			local light = Lux.neon(
				Shape,
				Lux.belt(22.2, 34, -1.3),
				0.55,
				{ colour = Lux.CYAN, closed = true, sides = 5, out = Lux.outward }
			)
			light:Add(Lux.neon(Shape, Lux.belt(9.6, 28, -3.5), 0.3, {
				colour = Lux.GOLD,
				closed = true,
				sides = 5,
				out = function()
					return 0, -1, 0
				end,
			}))
			return Lux.with(make, disc, light)
		end,
	},

	-- A beam of a spotlight, 200 long, from its lamp at 0 upwards. It is only light: one sees through it.
	["neon/beam"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local function cone(wide: number, colour: number, white: number)
				local rows = {}
				for k = 0, 5 do
					local t = k / 5
					table.insert(rows, { 1 + wide * t, 200 * t })
				end
				return Shape.lathe(rows, { sides = 20, open = true, colour = colour }):Paint(function(_, y)
					local t = math.clamp(y / 200, 0, 1)
					return Shape.Colour.mix(
						Shape.Colour.mix(colour, 0xFFFFFF, white * (1 - t)),
						0x2A1470,
						t ^ 0.7
					)
				end)
			end
			return {
				make.Craft.piece(cone(15, 0xFFFFFF, 0.2), "Neon", { transparency = 0.78, light = true }),
				make.Craft.piece(cone(6, 0xFFFFFF, 0.9), "Neon", { transparency = 0.6, light = true }),
			}
		end,
	},

	-- The mirror ball, 24 across, hangs from its hook at 0. Its tiles catch every colour of the show.
	["neon/ball"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local ball = Shape.new()
			local ROWS, tones = 13, { 0xFFFFFF, 0xBFD8FF, 0xFFB4E2, 0x8FEFFF, 0xC9B4FF, 0x7A62D8, 0x5A3CC0 }
			for row = 0, ROWS - 1 do
				local a, b = -math.pi / 2 + math.pi * row / ROWS, -math.pi / 2 + math.pi * (row + 1) / ROWS
				local count = math.max(6, math.floor(26 * math.cos((a + b) / 2)))
				for i = 0, count - 1 do
					local u, v = (i + 0.06) / count * TAU, (i + 0.94) / count * TAU
					local e, f = a + 0.012, b - 0.012
					local function at(lat: number, lon: number): number
						return ball:Vertex(
							math.cos(lat) * math.cos(lon) * 12,
							math.sin(lat) * 12,
							math.cos(lat) * math.sin(lon) * 12
						)
					end
					local tone = tones[(row * 5 + i * 3 + (i * i + row) % 5) % #tones + 1]
					local p, q, r, s = at(e, u), at(e, v), at(f, v), at(f, u)
					ball:Triangle(p, r, q, Shape.Colour.of(tone), -1, 0)
					ball:Triangle(p, s, r, Shape.Colour.of(tone), -1, 0)
				end
			end
			ball:Calm(0.45)
			local body = Shape.ball(23.4, 3):Paint(0x3A2A90)
			body:Add(ball)
			body:Add(Shape.tube({ { 0, 11.6, 0 }, { 0, 17, 0 } }, 1.1, { sides = 8, colour = Lux.GOLD }))
			local band = Lux.neon(
				Shape,
				Lux.belt(12.7, 32, 0),
				0.5,
				{ colour = Lux.PINK, closed = true, sides = 5, out = Lux.outward }
			)
			return Lux.with(make, body:Move(0, -17, 0), band:Move(0, -17, 0), nil, { reflectance = 0.15 })
		end,
	},

	-- A tile of the dance floor, 92 across: from below a round lamp with a heart, a star or a note of light in it.
	["neon/pad_heart"] = { landmark = true, make = pad("heart", Lux.PINK, Lux.CYAN) },
	["neon/pad_star"] = { landmark = true, make = pad("star", Lux.CYAN, Lux.GOLD) },
	-- The one that somebody went through: only its rim is left, and splinters.
	["neon/pad_open"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.tube(
				Lux.belt(44, 36, -3),
				4,
				{ closed = true, smooth = 1, sides = 8, colour = Lux.BODY }
			)
			Lux.body(body)
			local light = Lux.neon(
				Shape,
				Lux.belt(39.4, 36, -3.4),
				1.1,
				{ colour = Lux.GOLD, closed = true, sides = 6, out = down }
			)
			for i = 0, 13 do
				local a = i / 14 * TAU + 0.1 * (i % 3)
				local long = 5 + (i * 5) % 7
				local shard = Lux.flat(
					Shape,
					{ { -4, 0 }, { 4, 0 }, { 1.4, long } },
					if i % 2 == 0 then Lux.PINK else Lux.CYAN
				)
				-- It lies flat and points to the middle.
				light:Add(
					shard:Turn(90, 0, 0),
					CFrame.new(math.cos(a) * 41, -4 - i % 3, math.sin(a) * 41)
						* CFrame.Angles(0, -a - math.pi / 2, 0)
				)
			end
			return Lux.with(make, body, light)
		end,
	},

	-- A spotlight as big as a house. Hangs from 0; its face looks down and forwards.
	["neon/spot"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.lathe({
				{ 0, -13 },
				{ 6, -12.6 },
				{ 9, -10 },
				{ 10.4, -4 },
				{ 12.4, 5 },
				{ 14.6, 10 },
				{ 14.6, 12.4 },
				{ 13, 12.8 },
				{ 12.6, 11 },
				{ 0, 11 },
			}, {
				sides = 26,
				colour = 0x4B36B8,
			})
			Lux.body(body)
			body:Turn(90, 0, 0)
			local lens = Lux.disc(Shape, 25, 25, 0xFFE9B0, 32)
			lens:Paint(function(x, y)
				return Shape.Colour.mix(0xFFF8E4, 0xFFC24A, math.clamp((x * x + y * y) / 156, 0, 1) ^ 1.5)
			end)
			body:Add(lens, 0, 0, 11.4)
			local face = Shape.new()
			for side = -1, 1, 2 do
				face:Add(Lux.eye(Shape, 6.4, { iris = 0xE0368C, points = 22 }), side * 5, 1.6, 0)
				face:Add(Lux.disc(Shape, 3.6, 2.2, 0xFF9A7A, 14), side * 9, -3, 0)
			end
			local mouth = Lux.bowl(Shape, 5, 4, Lux.MOUTH, 16)
			mouth:Add(Lux.disc(Shape, 3, 2, Lux.TONGUE, 12), 0, -2.6, 0.1)
			face:Add(mouth, 0, -2.6, 0)
			body:Add(face, 0, 0, 11.8)
			local light =
				Lux.neon(Shape, Lux.ring(13.9, 30, 12.8), 1, { colour = Lux.GOLD, closed = true, sides = 6 })
			body:Turn(34, 0, 0):Move(0, -23, 0)
			light:Turn(34, 0, 0):Move(0, -23, 0)
			-- The fork that holds it.
			body:Add(Shape.tube({
				{ -16.4, -23, 0 },
				{ -16.4, -8, 0 },
				{ 0, -3, 0 },
				{ 16.4, -8, 0 },
				{ 16.4, -23, 0 },
			}, 1.7, { sides = 7, smooth = 4, colour = 0x34208C }))
			body:Add(
				Shape.lathe({ { 0, -4 }, { 5, -4 }, { 5, 0 }, { 0, 0 } }, { sides = 14, colour = 0x34208C })
			)
			return Lux.with(make, body, light)
		end,
	},

	-- Four walls of light around the middle, seen from every side: 60 wide, 44 high, its middle at 0.
	["neon/crown"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.tube(
				Lux.belt(46, 26, 26),
				2.6,
				{ closed = true, smooth = 1, sides = 6, colour = Lux.BODY }
			)
			body:Add(
				Shape.tube(
					Lux.belt(46, 26, -26),
					2.6,
					{ closed = true, smooth = 1, sides = 6, colour = Lux.BODY }
				)
			)
			Lux.body(body)
			local light = Lux.neon(
				Shape,
				Lux.belt(48.4, 26, 26),
				1,
				{ colour = Lux.PINK, closed = true, sides = 6, out = Lux.outward }
			)
			light:Add(
				Lux.neon(
					Shape,
					Lux.belt(48.4, 26, -26),
					1,
					{ colour = Lux.CYAN, closed = true, sides = 6, out = Lux.outward }
				)
			)
			for i = 0, 23 do
				local a = i / 24 * TAU
				light:Add(Shape.ball(2.8, 1):Paint(0xFFE9A0), math.cos(a) * 46, -29, math.sin(a) * 46)
			end
			return Lux.with(make, body, light)
		end,
	},

	-- A house of the city that is a meter of sound: 120 high, its lamps run up on the beat.
	["neon/house"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.box(Vector3.new(34, 120, 26), { round = 5, steps = 2, colour = Lux.BODY })
			body:Move(0, 60, 0)
			Lux.body(body, { calm = 0.4 })
			local lamps = { Shape.new(), Shape.new() }
			for row = 0, 13 do
				local y = 12 + row * 7
				local colour = if row < 7 then Lux.CYAN elseif row < 11 then Lux.PURPLE else Lux.PINK
				local bar =
					Shape.box(Vector3.new(24, 4, 1.6), { colour = Shape.Colour.mix(colour, 0xFFFFFF, 0.12) })
				lamps[row % 2 + 1]:Add(bar, 0, y, 13)
				lamps[row % 2 + 1]:Add(bar:Clone(), 0, y, -13)
			end
			lamps[1]:Add(
				Lux.neon(
					Shape,
					{ { -17, 4, 0 }, { -17, 119, 0 }, { 17, 119, 0 }, { 17, 4, 0 } },
					0.8,
					{ colour = Lux.PINK, sides = 5, smooth = 1 }
				)
			)
			return {
				make.Craft.piece(body, "SmoothPlastic"),
				make.Craft.piece(lamps[1], "Neon", { light = true, blink = 1 }),
				make.Craft.piece(lamps[2], "Neon", { light = true, blink = 2 }),
			}
		end,
	},

	-- A ring of sound, 90 across: one thin line of light, a weaker one around it.
	["neon/wave"] = { landmark = true, make = wave(Lux.PINK, Lux.CYAN) },
}, {
	{ "neon/record", 0.014 },
	{ "neon/pad_heart", 0.02 },
	{ "neon/pad_star", 0.02 },
	{ "neon/spot", 0.02 },
	"neon/house",
}, { ["neon/storey_sing"] = 0.012, ["neon/storey_look"] = 0.012, ["neon/record"] = 0.004 })
