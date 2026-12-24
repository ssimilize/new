--[[
	The nine baths: whoever stands in one is made of its stuff for two minutes (system mount looks at Spots `bath`, content/Stuffs BATH).
	One in every land, called <land>/bath. Origin in the middle on the ground, 32 studs across, the rim 2.4 high so that a kitten hops in,
	the liquid at 1.2. Each has something tall that one sees across a valley and that says what is in the tub: a pen, a spoon, a needle.
]]

local TAU = 2 * math.pi
local sin, cos, clamp, noise = math.sin, math.cos, math.clamp, math.noise

local HIGH = 1.2 -- of the liquid

-- The liquid: no water is flat. paint(x, z, turn, share of the way out) -> colour
local function pool(Shape: any, radius: number, paint: (number, number, number, number) -> any): any
	local points = {}
	for i = 0, 8 do
		local u = i / 8
		points[i + 1] = { radius * u, HIGH + 0.16 * sin(u * 13) * (1 - u) + 0.05 }
	end
	local out = Shape.lathe(points, { sides = 40, open = true, soft = 180, colour = 0xFFFFFF })
	return out:Paint(function(x, _, z)
		local far = math.sqrt(x * x + z * z) / radius
		return paint(x, z, math.atan2(x, z), far)
	end)
end

-- Arms of a stirred tub: 0..1
local function swirl(turn: number, far: number, arms: number, tight: number): number
	return 0.5 + 0.5 * sin(turn * arms + far * tight + 1.3 * noise(far * 3, sin(turn) * 1.5, cos(turn) * 1.5))
end

-- What stands around it, from the inside over the top to the ground outside.
local function rim(Shape: any, profile: { { number } }, options: any): any
	options.open = true
	options.sides = options.sides or 36
	options.smooth = options.smooth or 2
	options.soft = options.soft or 180
	return Shape.lathe(profile, options)
end

local function around(count: number, radius: number, fn: (number, number, number, number) -> ())
	for i = 1, count do
		local a = (i - 0.5) / count * TAU
		fn(i, sin(a) * radius, cos(a) * radius, a)
	end
end

local function up(x: number, y: number, z: number, lean: number, turn: number): CFrame
	return CFrame.new(x, y, z) * CFrame.Angles(0, turn, 0) * CFrame.Angles(0, 0, lean)
end

return {
	-- An inkwell for giants, and it has run over.
	["toon/bath"] = {
		landmark = true,
		make = function(make)
			local Shape, Craft = make.Shape, make.Craft
			local pot = rim(Shape, {
				{ 12.8, 0.4 },
				{ 12.9, 2 },
				{ 13.6, 2.5 },
				{ 14.8, 2.4 },
				{ 15.3, 1.7 },
				{ 15.9, 0.9 },
				{ 15.6, -0.6 },
			}, { colour = 0xFFC93C })
			pot:Paint(function(x, y, z, _, _, _, old)
				return if math.abs(sin(math.atan2(x, z) * 9)) > 0.72 and y < 2.2 then 0xFF6B4A else old
			end)
			-- It ran over in five places.
			local ink = 0x2A1658
			around(5, 14.4, function(i, x, z, a)
				local long = 0.7 + 0.5 * sin(i * 2.4)
				local blob = Shape.puff({
					{ 0, 2.3, -1.6, 1.3 },
					{ 0, 2.5, 0, 1.25 },
					{ 0, 1.5, 1.1, 1.1 },
					{ 0.2, 0.3, 1.5 + long, 1.2 },
					{ -0.6, 0, 2.6 + long, 1.0 },
				}, { detail = 3 }):Paint(ink)
				pot:Add(blob, CFrame.new(x, 0, z) * CFrame.Angles(0, a, 0))
			end)
			-- The pen it was filled for.
			local quill = Shape.lathe(
				{ { 0, 21 }, { 0.35, 20 }, { 0.45, 8 }, { 0.8, 4 }, { 0.7, 2.6 }, { 0, 0 } },
				{ sides = 10, smooth = 1, colour = 0xFFF3DC }
			)
			local feather = Shape.slab({
				{ 0, 0 },
				{ 1.9, 2 },
				{ 2.6, 5.5 },
				{ 1.7, 7 },
				{ 2.3, 9 },
				{ 0.9, 13 },
				{ -0.9, 11 },
				{ -2.2, 8 },
				{ -2.4, 4 },
				{ -1.2, 1.4 },
			}, 0.7, { round = 0.3, steps = 1, colour = 0x3FA7FF }):Bend(18, 90)
			quill:Add(feather, 0, 8, 0)
			pot:Add(quill, up(8.6, 0.8, -7.2, -0.42, 0.7))
			local pieces = Craft.toon(pot, { unit = 14, line = 0.28, strokes = 5, seed = 4 })
			local water = pool(Shape, 13.1, function(_, _, turn, far)
				local w = swirl(turn, far, 3, 9)
				return if w > 0.93 and far < 0.9 then 0x8A6BE8 elseif w > 0.72 then 0x43268C else ink
			end)
			return Craft.pieces(
				pieces,
				{ Craft.piece(water, "SmoothPlastic", { reflectance = 0.12, tile = false }) }
			)
		end,
	},

	-- A pudding with a hole, and the spoon is still in it.
	["jelly/bath"] = {
		landmark = true,
		make = function(make)
			local Shape, Craft = make.Shape, make.Craft
			local pudding = rim(Shape, {
				{ 12.4, 0.2 },
				{ 12.8, 1.7 },
				{ 13.9, 2.5 },
				{ 15.1, 2 },
				{ 15.9, 0.8 },
				{ 15.9, -0.4 },
			}, {
				colour = 0xFF5FAE,
				sides = 48,
				wave = function(angle)
					return 1 + 0.035 * math.abs(sin(angle * 8))
				end,
			})
			pudding:Paint(function(_, y)
				return Shape.Colour.mix(0xFF3E9A, 0xFFA6D5, clamp(y / 2.5, 0, 1))
			end)
			local pieces = Craft.jelly(
				pudding,
				{ unit = 12, clear = 0.22, core = false, gloss = 7, bubbles = 16, glow = 0xFFE27A }
			)
			local sweets = Shape.new()
			for i, colour in { 0xFFD23F, 0x5CE0B8, 0xFF5C5C, 0x9B7BFF, 0xFFD23F, 0x5CE0B8, 0xFF5C5C } do
				local a = i / 7 * TAU
				sweets:Add(
					Shape.lathe(
						{ { 0, 1.9 }, { 0.7, 1.6 }, { 1.05, 0.5 }, { 1.0, 0 }, { 0, -0.2 } },
						{ sides = 14, smooth = 2, colour = colour }
					),
					sin(a) * 14,
					2.2,
					cos(a) * 14
				)
			end
			local spoon = Shape.tube(
				{ { 0, 0.5, 0 }, { 0.2, 7, 0 }, { 0.8, 14, 0 }, { 2.4, 19, 0 } },
				function(u)
					return 0.42 + 0.35 * u * u
				end,
				{ sides = 10, smooth = 3, colour = 0xFFF6FB }
			)
			spoon:Add(Shape.ball(Vector3.new(3.4, 2.6, 1.5), 3, 2.4):Paint(0xFF9BCB), 2.7, 19.6, 0)
			sweets:Add(spoon, up(-8.8, 0.4, -7, 0.3, -0.6))
			local water = pool(Shape, 13, function(_, _, turn, far)
				return Shape.Colour.mix(
					0xFF2F92,
					0xFF9FD4,
					clamp(swirl(turn, far, 4, 7) * 0.8 + 0.15 * far, 0, 1)
				)
			end)
			return Craft.pieces(pieces, {
				Craft.piece(sweets, "SmoothPlastic", { reflectance = 0.06, tile = false }),
				Craft.piece(water, "Glass", { transparency = 0.18, reflectance = 0.1, tile = false }),
			})
		end,
	},

	-- Three rolled snakes of clay, pressed together by thumbs, and the slip in it.
	["clay/bath"] = {
		landmark = true,
		make = function(make)
			local Shape, Craft = make.Shape, make.Craft
			local function roll(radius: number, y: number, thick: number, colour: number, seed: number): any
				local points = {}
				for i = 0, 19 do
					local a = i / 20 * TAU
					local r = radius + 0.35 * noise(sin(a) * 2, cos(a) * 2, seed)
					points[i + 1] = { sin(a) * r, y + 0.2 * noise(sin(a) * 3, seed, cos(a) * 3), cos(a) * r }
				end
				return Shape.tube(
					points,
					thick,
					{ sides = 8, smooth = 1, closed = true, colour = colour, soft = 180 }
				)
			end
			local bowl = roll(14.6, 0.4, 1.35, 0xD9713F, 1)
			bowl:Add(roll(14.0, 1.75, 0.95, 0xF0A35B, 5))
			-- The end of the last snake is rolled up, as one does.
			local curl = {}
			for i = 0, 22 do
				local a = i / 22 * TAU * 1.9
				local r = 3.4 - 2.6 * i / 22
				curl[i + 1] = { cos(a) * r, 3.4 + sin(a) * r, 0 }
			end
			bowl:Add(
				Shape.tube(curl, 0.72, { sides = 8, colour = 0xF0A35B, soft = 180 }),
				up(0, 1.2, -14.4, 0, 0)
			)
			-- The stick with the loop that potters scrape with.
			local tool = Shape.tube(
				{ { 0, 0, 0 }, { 0.3, 9, 0 }, { 0, 15, 0 } },
				0.62,
				{ sides = 8, smooth = 2, colour = 0x8E5A34 }
			)
			local loop = {}
			for i = 0, 11 do
				local a = i / 12 * TAU
				loop[i + 1] = { sin(a) * 1.7, 17.2 + cos(a) * 2.4, 0 }
			end
			tool:Add(Shape.tube(loop, 0.24, { sides = 6, smooth = 1, closed = true, colour = 0xE8E3DA }))
			bowl:Add(tool, up(9, 0.6, -6.6, -0.36, 0.5))
			local pieces = Craft.clay(
				bowl,
				{ unit = 18, dents = 9, print = 0.085, lumps = 0.014, streaks = 0.3, seed = 6 }
			)
			local water = pool(Shape, 13.6, function(_, _, turn, far)
				local w = swirl(turn, far, 2, 15)
				return Shape.Colour.mix(0xC9683C, 0xF6B27C, clamp(w * 1.3 - 0.2, 0, 1))
			end)
			return Craft.pieces(pieces, { Craft.piece(water, "SmoothPlastic", { reflectance = 0.04 }) })
		end,
	},

	-- A quilted ring full of stuffing, with the needle in it.
	["plush/bath"] = {
		landmark = true,
		make = function(make)
			local Shape, Craft = make.Shape, make.Craft
			local COUNT = 10
			local ring = rim(Shape, {
				{ 12.2, 0.2 },
				{ 12.6, 1.7 },
				{ 13.8, 2.5 },
				{ 15.2, 2.1 },
				{ 16.1, 0.9 },
				{ 15.8, -0.4 },
			}, {
				sides = 60,
				colour = 0xFF8FB1,
				wave = function(angle)
					return 1 + 0.03 * math.abs(sin(angle * COUNT / 2))
				end,
			})
			ring:Paint(function(x, _, z)
				local n = math.floor((math.atan2(x, z) / TAU + 1) * COUNT) % 2
				return if n == 0 then 0xFF8FB1 else 0xFFE3C2
			end)
			local pieces = Craft.plush(ring, {
				unit = 13,
				seams = {
					function(x, _, z)
						return sin(math.atan2(x, z) * COUNT / 2)
					end,
				},
				button = false,
				patch = false,
				thread = 0xC8385F,
				seed = 3,
			})
			local top = pieces[1].shape
			around(COUNT, 14, function(i, x, z)
				if i % 2 == 0 then
					top:Add(make.Craft.Details.button(1.5, 0x5FA8E8, 0xFFF6E0):Bare(), x, 2.5, z)
				end
			end)
			-- The needle, and what is left of its thread.
			local needle = Shape.lathe(
				{ { 0, 22 }, { 0.5, 21.4 }, { 0.62, 19 }, { 0.5, 14 }, { 0.36, 4 }, { 0, 0 } },
				{ sides = 9, smooth = 1, colour = 0xE4E9F5 }
			)
			local thread = Shape.tube({
				{ -0.4, 19.6, 0 },
				{ 1.4, 19.8, 0.2 },
				{ 3.4, 16, 1 },
				{ 2.6, 11, 2.2 },
				{ 4.6, 7, 2.6 },
				{ 4, 3, 4 },
				{ 6.5, 0.6, 5.5 },
			}, 0.26, { sides = 6, smooth = 4, colour = 0xE63E6D })
			needle:Add(thread)
			local steel = Craft.piece(
				needle:Turn(0, 30, 20):Move(-7.6, 0.6, -7.6),
				"SmoothPlastic",
				{ reflectance = 0.18, tile = false }
			)
			-- Stuffing: heaps, no liquid.
			local heaps = {}
			table.insert(heaps, { 0, -4.6, 0, 6.4 })
			around(7, 4.6, function(i, x, z)
				table.insert(heaps, { x, -1.7 + 0.3 * sin(i * 2), z, 3.4 })
			end)
			around(13, 10, function(i, x, z)
				table.insert(heaps, { x, -1.5 + 0.35 * sin(i * 3.1), z, 3.2 })
			end)
			local wool = Shape.bunch(heaps, { detail = 3 })
			wool:Paint(function(_, y)
				return Shape.Colour.mix(0xFFD3DF, 0xFFFDF5, clamp((y + 0.2) / 1.6, 0, 1))
			end)
			return Craft.pieces(pieces, { steel, Craft.piece(wool, "Snow") })
		end,
	},

	-- A paddling pool out of a balloon, with a star that would like to fly off.
	["foil/bath"] = {
		landmark = true,
		make = function(make)
			local Shape, Craft = make.Shape, make.Craft
			local tube = rim(Shape, {
				{ 12.3, 0.1 },
				{ 12.7, 1.7 },
				{ 14, 2.5 },
				{ 15.3, 1.8 },
				{ 15.8, 0.6 },
				{ 15.2, -0.4 },
			}, { sides = 48, colour = 0xFF4FA3 })
			tube:Paint(function(x, _, z)
				local n = math.floor((math.atan2(x, z) / TAU + 1) * 12) % 3
				return if n == 0 then 0xFF4FA3 elseif n == 1 then 0xFFC83D else 0x46C7F4
			end)
			local pieces = Craft.foil(tube, {
				unit = 12,
				wrinkles = 40,
				gloss = 6,
				seam = function(_, y)
					return y - 1.3
				end,
			})
			local star = {}
			for i = 0, 9 do
				local a = i / 10 * TAU
				local r = if i % 2 == 0 then 4.6 else 2.3
				star[i + 1] = { sin(a) * r, cos(a) * r }
			end
			table.sort(star, function(a, b)
				return math.atan2(a[2], a[1]) < math.atan2(b[2], b[1])
			end)
			local balloon = Craft.foil(
				Shape.slab(star, 1.6, { puff = 1.3, round = 0.3, steps = 2, rings = 3, colour = 0xFFC83D })
					:Turn(0, 20, -8)
					:Move(-6.4, 17, -9.5),
				{ unit = 8, wrinkles = 18, gloss = 2, seed = 5 }
			)
			pieces = Craft.pieces(pieces, balloon)
			pieces[1].shape:Add(
				Shape.tube(
					{ { -10.6, 2, -9.6 }, { -9, 6, -9.2 }, { -7.6, 9, -9.8 }, { -6.6, 12.6, -9.5 } },
					0.12,
					{ sides = 5, smooth = 3, colour = 0xFFF6E0 }
				):Bare()
			)
			local water = pool(Shape, 13, function(_, _, turn, far)
				local w = swirl(turn, far, 5, 5)
				return if w > 0.86 then 0xFFFFFF elseif w > 0.5 then 0xC9D6F2 else 0x93A7D6
			end)
			return Craft.pieces(
				pieces,
				{ Craft.piece(water, "SmoothPlastic", { reflectance = 0.35, tile = false }) }
			)
		end,
	},

	-- A tin of paint that nobody stirred to the end.
	["painted/bath"] = {
		landmark = true,
		make = function(make)
			local Shape, Craft = make.Shape, make.Craft
			local FOUR = { 0x2F6BFF, 0xFFC531, 0xFF4F5E, 0x34C77B }
			local tin = rim(Shape, {
				{ 12.9, 0.3 },
				{ 13, 2 },
				{ 13.7, 2.5 },
				{ 14.6, 2.2 },
				{ 14.7, 1.5 },
				{ 15.2, 1.1 },
				{ 15.4, -0.4 },
			}, { colour = 0xF3E9D8 })
			around(8, 14.6, function(i, x, z, a)
				local long = 1.4 + 1.2 * math.abs(sin(i * 1.9))
				local run = Shape.puff({
					{ 0, 2.2, -1.1, 1.1 },
					{ 0, 2.2, 0.2, 1.1 },
					{ 0, 1.1, 0.9, 0.95 },
					{ 0, 0.2, 1.0 + long * 0.4, 1.05 },
					{ 0.4, -0.1, 1.2 + long, 1.1 },
				}, { detail = 3 }):Paint(FOUR[i % 4 + 1])
				tin:Add(run, CFrame.new(x, 0, z) * CFrame.Angles(0, a, 0))
			end)
			-- The brush.
			local brush = Shape.lathe({
				{ 0, 22 },
				{ 0.7, 21.4 },
				{ 0.95, 18 },
				{ 0.6, 13 },
				{ 1.1, 9.4 },
				{ 1.5, 8.6 },
				{ 1.5, 6 },
				{ 1.9, 3.4 },
				{ 1.2, 1 },
				{ 0, 0 },
			}, { sides = 14, smooth = 1, colour = 0xE0563B })
			brush:Paint(function(_, y, _, _, _, _, old)
				return if y < 3 then 0x2F6BFF elseif y < 6 then 0xF2D9A8 elseif y < 8.8 then 0xD9DEE8 else old
			end)
			tin:Add(brush, up(7.4, 0.2, -7.4, -0.4, 0.6))
			local pieces = Craft.painted(
				tin,
				{ unit = 12, strokes = 46, size = 0.26, drips = 0, accents = FOUR, seed = 2 }
			)
			local water = pool(Shape, 13.2, function(_, _, turn, far)
				local w = swirl(turn, far, 4, 8.5)
				local n = (turn / TAU + 0.5) * 4
					+ far * 2.7
					+ 0.35 * noise(sin(turn) * 2, cos(turn) * 2, far * 3)
				local at = math.floor(n) % 4
				local colour = FOUR[at + 1]
				return if w > 0.95 then 0xFFFFFF else colour
			end)
			return Craft.pieces(
				pieces,
				{ Craft.piece(water, "SmoothPlastic", { reflectance = 0.08, tile = false }) }
			)
		end,
	},

	-- A can of film, and the film climbs out of it.
	["film/bath"] = {
		landmark = true,
		make = function(make)
			local Shape, Craft = make.Shape, make.Craft
			local can = rim(Shape, {
				{ 13, 0.3 },
				{ 13.1, 2.2 },
				{ 13.5, 2.5 },
				{ 14.4, 2.4 },
				{ 14.6, 1.3 },
				{ 15.6, 1.1 },
				{ 15.7, -0.4 },
			}, { smooth = 1, colour = 0x8E8E8E })
			can:Paint(function(x, y, z, _, _, _, old)
				return if y < 1.25 and math.abs(sin(math.atan2(x, z) * 14)) > 0.55 then 0xF4EFE2 else old
			end)
			-- A strip with holes and pictures, out of the tub, up and over.
			local WIDE, MANY = 4.2, 34
			local function way(u: number): (number, number, number)
				local a = u * 5.2
				return -5 + 7.5 * u + 3.2 * sin(a),
					0.8 + 19 * u - 4.4 * sin(a * 1.25) * u,
					-8 + 2.4 * cos(a) * u
			end
			local strip = Shape.sheet(1, 1, {
				cells = { 6, MANY },
				thick = 0.2,
				colour = 0x141414,
				at = function(u, v)
					local x, y, z = way(v)
					return x, y, z + (u - 0.5) * WIDE
				end,
			}):Soft(180)
			strip:Paint(function(x, y, z)
				local best, far = 0, math.huge
				for i = 0, MANY do
					local px, py = way(i / MANY)
					local d = (px - x) ^ 2 + (py - y) ^ 2
					if d < far then
						best, far = i, d
					end
				end
				local _, _, mid = way(best / MANY)
				local side = math.abs(z - mid) / WIDE
				return if side < 0.3 and best % 4 ~= 0
					then 0xE9E4D6
					elseif side > 0.4 and best % 2 == 0 then 0xF4EFE2
					else 0x141414
			end)
			can:Add(strip)
			local pieces = Craft.film(can, { unit = 13, rim = 0.22, seed = 2 })
			local water = pool(Shape, 13.3, function(_, _, turn, far)
				local w = swirl(turn, far, 1, 26)
				return if w > 0.78 then 0xF4EFE2 elseif w > 0.4 then 0x5A5A5A else 0x161616
			end)
			return Craft.pieces(
				pieces,
				{ Craft.piece(water, "SmoothPlastic", { reflectance = 0.14, tile = false }) }
			)
		end,
	},

	-- A nest of wool. Somebody was knitting it.
	["fluff/bath"] = {
		landmark = true,
		make = function(make)
			local Shape, Craft = make.Shape, make.Craft
			local PASTEL = { 0xFFC4DD, 0xFFF1C9, 0xC9E8FF, 0xE3D0FF }
			local heaps = Shape.new()
			around(12, 14.2, function(i, x, z)
				local size = 2.0 + 0.25 * sin(i * 2.2)
				heaps:Add(Shape.ball(Vector3.new(2.5, size, 2.3), 4):Paint(PASTEL[i % 4 + 1]), x, 0.55, z)
			end)
			local pieces =
				Craft.fluff(heaps, { unit = 7, puffs = 60, locks = 40, length = 1.6, width = 1.0, seed = 3 })
			-- Two needles and their ball.
			local things = Shape.new()
			for i, turn in { 0.5, -0.5 } do
				local needle = Shape.lathe(
					{ { 0, 20 }, { 0.9, 19.7 }, { 1.05, 18.8 }, { 0.4, 18 }, { 0.36, 3 }, { 0, 0 } },
					{ sides = 10, smooth = 1, colour = if i == 1 then 0xFF7FB0 else 0x7FB8FF }
				)
				things:Add(
					needle,
					CFrame.new(-7.4 + (i - 1.5) * 4.6, 0.6, -8.4) * CFrame.Angles(0.12, 0, turn)
				)
			end
			local ball = {}
			for i = 0, 40 do
				local u = i / 40
				local a, b = u * TAU * 7, u * TAU * 1.8
				ball[i + 1] = { cos(a) * 2.5 * cos(b), sin(a) * 2.5, cos(a) * 2.5 * sin(b) }
			end
			things:Add(Shape.ball(Vector3.new(2.45, 2.45, 2.45), 3):Paint(0xFF9CC2), -7.6, 8.2, -8.6)
			things:Add(Shape.tube(ball, 0.34, { sides = 4, colour = 0xFFB9D3, soft = 180 }), -7.6, 8.2, -8.6)
			local clouds = {}
			table.insert(clouds, { 0, -4.3, 0, 6.2 })
			around(8, 5, function(i, x, z)
				table.insert(clouds, { x, -1.6 + 0.4 * sin(i * 2.1), z, 3.3 })
			end)
			around(13, 10.2, function(i, x, z)
				table.insert(clouds, { x, -1.4 + 0.4 * sin(i * 1.3), z, 3.0 })
			end)
			local cloud = Shape.puff(clouds, { detail = 3 }):Paint(function(_, y)
				return Shape.Colour.mix(0xBFD9FF, 0xFFFFFF, clamp((y + 0.1) / 1.5, 0, 1))
			end)
			return Craft.pieces(pieces, {
				Craft.piece(things, "SmoothPlastic", { tile = false }),
				Craft.piece(cloud, "Snow", { tile = "fluff" }),
			})
		end,
	},

	-- A crater, and in it what the Moon shines with.
	["moon/bath"] = {
		landmark = true,
		make = function(make)
			local Shape, Craft = make.Shape, make.Craft
			local wall = rim(Shape, {
				{ 12.2, 0.2 },
				{ 12.9, 1.6 },
				{ 13.8, 2.5 },
				{ 14.7, 2.3 },
				{ 15.6, 0.9 },
				{ 17, -0.3 },
			}, {
				sides = 30,
				smooth = 1,
				colour = 0xC9CBE8,
				wave = function(angle)
					return 1 + 0.03 * noise(sin(angle) * 3, cos(angle) * 3, 1)
				end,
			})
			local pieces = Craft.moon(wall, {
				unit = 11,
				craters = 16,
				crater = 0.13,
				crystals = 0,
				veins = false,
				dust = 0xF4F2FF,
				seed = 8,
			})
			local glass = Shape.new()
			for i, one in
				{
					{ -8.2, -9.4, 15, 1.9, 0.22 },
					{ -5.2, -11, 9.5, 1.5, -0.12 },
					{ -11, -6.6, 8, 1.4, 0.5 },
					{ 10.6, 8.6, 5, 1.1, -0.35 },
					{ 12.4, 5.8, 3.6, 0.9, -0.5 },
				}
			do
				glass:Add(
					Craft.Details.crystal(one[3], one[4], if i % 2 == 0 then 0x9C8CFF else 0x6FB6FF, i),
					CFrame.new(one[1], 0.2, one[2]) * CFrame.Angles(-0.18, 0, one[5])
				)
			end
			local water = pool(Shape, 12.9, function(_, _, turn, far)
				local w = swirl(turn, far, 3, 6)
				return Shape.Colour.mix(0x4F63D8, 0xAFC2FF, clamp(w * 0.9 + 0.25 * (1 - far), 0, 1))
			end)
			return Craft.pieces(pieces, {
				Craft.piece(glass, "SmoothPlastic", { reflectance = 0.15, tile = false }),
				Craft.piece(water, "Neon", { light = true }),
			})
		end,
	},
}
