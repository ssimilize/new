--[[
	The big things of the six moments of the Painted Forest: the fox with her own tail in both hands, a cat of light, a spring one
	can fly into, paper birds, the deer in blossom, the great wave.
]]
local Beast = require(script.Parent.Parent.Beast)
local Brush = require(script.Parent.Parent.Brush)

local TAU = 2 * math.pi
local WHITE, NIGHT, FUR = 0xFFF8EE, 0x2C2140, 0xD9703A
local REDS = { 0x9A3A34, 0xC95A30, 0xE98444, 0xFFC07A }

-- ─── The spring in the way ──────────────────────────────────────────────────────────

local W, H = 112, 84
local SPRING = { sky = { 0x3E9FE0, 0x6FC0F0, 0xB4E2F7, 0xFFE9C0 }, land = { 0x3FA05A, 0xA9D65A } }

-- What the picture shows at (u, v), from 0 to 1, v from below: colour and the way the brush went.
local function spring(u: number, v: number): (number, number)
	local sun = math.sqrt((u - 0.72) ^ 2 + ((v - 0.76) * 0.75) ^ 2)
	local hill = 0.42 + 0.1 * math.sin(u * 5 + 1)
	if v > hill then
		if sun < 0.1 then
			return 0xFFE27A, sun * 40
		end
		local ring = math.atan2(v - 0.76, u - 0.72) + math.pi / 2
		return SPRING.sky[math.clamp(4 - math.floor((v - hill) * 7 + math.sin(sun * 40) * 0.6), 1, 4)], ring
	end
	local river = math.abs(u - 0.44 - 0.14 * math.sin(v * 13)) < 0.035 + 0.2 * (hill - v)
	if river then
		return if math.sin(v * 60) > 0 then 0x5FB8F0 else 0xBFE9FA, 0.15
	end
	return if math.sin(u * 23 + v * 31) > 0.1 then SPRING.land[1] else SPRING.land[2], 0.5 + math.sin(u * 9)
end

-- Lies on its back, face up; free = radius of the hole in its middle.
local function picture(make: any, free: number): any
	local Shape = make.Shape
	local out = Shape.new()
	local random = Shape.stream(9)
	if free > 0 then
		-- What is left of the linen: a sheet with a hole.
		out:Add(Shape.sheet(1, 1, {
			cells = { 28, 2 },
			colour = 0xEFE0C2,
			thick = 1,
			at = function(u, v)
				local a = -u * TAU
				local c, s = math.cos(a), math.sin(a)
				local far = math.min(W / 2 / math.max(math.abs(c), 1e-3), H / 2 / math.max(math.abs(s), 1e-3))
				local near = free + 2.4 * math.sin(a * 9)
				local r = near + (far - near) * v
				return c * r, 0, s * r
			end,
		}))
	else
		out:Add(Shape.sheet(W, H, { cells = { 4, 3 }, colour = 0x6FC0F0, thick = 1 }))
	end
	local across, up = 15, 12
	for n = 0, across * up - 1 do
		local u = (n % across + 0.1 + 0.8 * random()) / across
		local v = (n // across + 0.1 + 0.8 * random()) / up
		local x, z = (u - 0.5) * W * 0.96, (0.5 - v) * H * 0.95
		if x * x + z * z > (free + 7) ^ 2 or free == 0 then
			local colour, turn = spring(u, v)
			local long, wide = 13 + 6 * random(), 7
			local c, s = math.cos(turn), -math.sin(turn)
			local function at(a: number, b: number, h: number): number
				return out:Vertex(
					x + (c * a * long - s * b * wide) / 2,
					h,
					z + (s * a * long + c * b * wide) / 2
				)
			end
			local lift = 0.2 + 0.14 * (n % 5)
			local middle = at(0.1, 0, lift + 0.6)
			local ring = {
				at(-1, -0.2, lift),
				at(-0.5, 1, lift),
				at(0.7, 0.8, lift),
				at(1, -0.3, lift),
				at(0.4, -1, lift),
				at(-0.7, -0.9, lift),
			}
			local tone = Shape.Colour.vary(colour, random() * 2 - 1, 0.1)
			for i = 1, 6 do
				out:Triangle(middle, ring[i], ring[i % 6 + 1], tone, -1, 0)
			end
		end
	end
	-- The frame, and cherry trees that are too thick to stay in it.
	for _, side in { -1, 1 } do
		for _, row in { { H + 10, side * (W / 2 + 2), 0, 0 }, { W + 10, 0, side * (H / 2 + 2), 90 } } do
			out:Add(
				Shape.lathe(
					{ { 0, -row[1] / 2 }, { 5.6, -row[1] / 2 }, { 5.6, row[1] / 2 }, { 0, row[1] / 2 } },
					{ sides = 6, colour = 0xF2B63A, soft = 30 }
				):Turn(90, row[4], 0),
				row[2],
				0,
				row[3]
			)
		end
		for _, top in { -1, 1 } do
			out:Add(
				Shape.slab(Shape.Outline.star(6, 11, 8, 0), 9, { colour = 0xFFE28A }):Turn(90, 0, 0),
				side * (W / 2 + 2),
				0,
				top * (H / 2 + 2)
			)
		end
	end
	for i, at in { { -45, 12, 10 }, { -33, 22, 7 }, { 40, 14, 10 }, { 48, 27, 7 } } do
		out:Add(Shape.box(Vector3.new(2.4, 2, 14), { colour = 0x7A4A5A }), at[1], 1.6, at[2] + 9)
		out:Add(
			Shape.ball(Vector3.new(at[3] * 2, 9, at[3] * 1.8), 2)
				:Lumps(1.4, 8, i)
				:Paint(if i % 2 == 0 then 0xFF8FBC else 0xFFC0D8)
				:Soft(180),
			at[1],
			3,
			at[2]
		)
	end
	return out
end

local function flaps(Shape: any, out: any, tones: { number })
	for i = 0, 6 do
		local a = i / 7 * TAU
		out:Add(
			Shape.slab({ { -9, 0 }, { 9, 0 }, { 3 - i % 3 * 3, 19 + 5 * (i % 2) } }, 0.8, {
				colour = tones[i % 2 + 1],
			})
				:Turn(150 + 12 * (i % 3), 0, 0)
				:Turn(0, 90 - math.deg(a), 0),
			math.cos(a) * 25,
			-4,
			math.sin(a) * 25
		)
	end
end

return {
	--[[
		The painter from her chin down, and her tail, which she holds in both paws because it is the best brush there is: its tip at
		the origin, up along +y. Her head (painted/fox_head) sits at (0, 100, 0) at 0.46. Faces +z.
	]]
	["painted/fox_body"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local base = 0xF47A2C
			local out = Shape.tube({
				{ 0, 0, 2 },
				{ 0, 12, 2 },
				{ -1, 28, 2 },
				{ -5, 44, -1 },
				{ -14, 54, -9 },
				{ -12, 58, -20 },
				{ 0, 58, -22 },
			}, function(t)
				return 0.6 + 11.5 * math.sin(math.min(1, t * 1.25 + 0.06) * math.pi) ^ 0.75 + 3 * t
			end, { sides = 12, smooth = 2, cap = "round", colour = base, soft = 180 })
			out:Split(function(x, y)
				return 25 + 1.6 * math.sin(x * 1.1) - y
			end, WHITE)
			-- Wet up to here.
			out:Split(function(x, y)
				return 14.5 + 2.4 * math.sin(x * 0.9 + 1) - y
			end, 0x2F7FE8)
			out:Add(Shape.puff({
				{ 0, 66, -13, 15 },
				{ 0, 82, -9, 11 },
			}, { detail = 5, blend = 0.4, colour = base }))
			out:Split(function(x, y, z)
				return if y > 58 then math.min(1 - (x / 8.4) ^ 2, (z + 5) / 5) else -1
			end, WHITE)
			for _, side in { -1, 1 } do
				out:Add(Shape.tube({
					{ side * 9, 84, -8 },
					{ side * 16, 70, 0 },
					{ side * 12, 54, 7 },
					{ side * 4 - 3, 46, 9 },
				}, 4.4, { sides = 8, smooth = 2, cap = "round", colour = base, soft = 180 }))
				out:Add(
					Shape.ball(Vector3.new(11, 9.4, 10), 3):Paint(NIGHT):Soft(180),
					side * 4.6 - 3,
					44 + side,
					9
				)
				-- Her legs: she has long lost the ground, and has not noticed.
				out:Add(
					Shape.tube(
						{ { side * 7, 58, -14 }, { side * 16, 48, -18 }, { side * 19, 34, -26 } },
						function(t)
							return 6 - 2 * t
						end,
						{ sides = 8, smooth = 2, cap = "round", colour = base, soft = 180 }
					)
				)
				out:Add(
					Shape.ball(Vector3.new(10, 9, 15), 3):Paint(NIGHT):Soft(180):Turn(20, 0, 0),
					side * 19,
					30,
					-24
				)
			end
			return make.Craft.painted(out, {
				unit = 60,
				strokes = 50,
				size = 0.26,
				thin = 0.8,
				cells = { 2, 3 },
				drips = 0,
				under = 0.2,
				base = base,
				tones = Beast.Kinds.fox.tones,
				accents = { 0xFFD98A, 0xD8407A },
				flow = function()
					return 0, -1, 0.1
				end,
			})
		end,
	},
	-- What it leaves in the air: a sixth of a round around the way, thick, five hairs of the brush side by side. Pale.
	["painted/stroke"] = function(make)
		local Shape = make.Shape
		local points = {}
		for k = 0, 7 do
			local a = math.rad(-34 + 68 * k / 7)
			points[k + 1] = { math.cos(a) * 40, math.sin(a) * 40, -8 + 16 * k / 7 }
		end
		local out =
			Brush.stroke(Shape, points, 15, 3.6, { 0xFFFFFF, 0xE2DCEA, 0xFFFFFF, 0xF2EEF4, 0xD6CEE2 }, 3)
		return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.05 }) }
	end,

	-- A firefly: mostly light. 3 across.
	["painted/firefly"] = function(make)
		local Shape = make.Shape
		local out = Shape.ball(Vector3.new(2.2, 2.6, 2.2), 2):Paint(0xFFFFFF)
		for _, side in { -1, 1 } do
			out:Add(Brush.disc(Shape, 2.6, 1.5, 0xFFFFFF, 6):Turn(-30, 0, side * 28), side * 1.7, 1.2, 0)
		end
		return { make.Craft.piece(out, "Neon", { light = true }) }
	end,

	-- What the fireflies draw together: the line of a cat's head, 130 wide, around the way. Its eyes they are themselves.
	["painted/cat_line"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local half =
				{ { 14, -50 }, { 40, -40 }, { 57, -14 }, { 60, 16 }, { 60, 62 }, { 36, 47 }, { 13, 45 } }
			local round = {}
			for i, p in half do
				round[i] = { p[1], p[2], 0 }
				round[#half * 2 + 1 - i] = { -p[1], p[2], 0 }
			end
			local out = Shape.tube(round, 1.1, { closed = true, sides = 3, colour = 0xFFF0C0 })
			out:Add(Shape.tube(
				Brush.ring(9, function()
					return 25
				end),
				1,
				{ closed = true, sides = 3, colour = 0xFF9CB8 }
			))
			for _, side in { -1, 1 } do
				for _, row in { { -2, 4 }, { -12, -18 } } do
					out:Add(
						Shape.tube(
							{ { side * 44, row[1], 0 }, { side * 80, row[2], 0 } },
							0.8,
							{ sides = 3, colour = 0xFFF0C0 }
						)
					)
				end
			end
			return { make.Craft.piece(out, "Neon", { light = true }) }
		end,
	},

	-- The picture of a spring that hangs in the way, face up as made; and what is left of it.
	["painted/picture"] = {
		landmark = true,
		make = function(make)
			return { make.Craft.piece(picture(make, 0), "SmoothPlastic", { tile = "painted", unit = 60 }) }
		end,
	},
	["painted/picture_torn"] = {
		landmark = true,
		make = function(make)
			local out = picture(make, 26)
			flaps(make.Shape, out, { 0xFFE3EC, 0x9FD8F2 })
			return { make.Craft.piece(out, "SmoothPlastic", { tile = "painted", unit = 60 }) }
		end,
	},

	["painted/crane"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		local part = out:Part("box")
		local function fold(points, a, b)
			local ids = {}
			for i, p in points do
				ids[i] = out:Vertex(p[1], p[2], p[3])
			end
			-- Both sides of the paper.
			out:Triangle(ids[1], ids[2], ids[3], a, -1, part)
			out:Triangle(ids[1], ids[3], ids[2], b, -1, part)
		end
		local white, blue = 0xFFFDF4, 0x7FB4EE
		for _, s in { -1, 1 } do
			fold({ { 0, 3, 0 }, { s * 2.4, 0, 3 }, { s * 2.4, 0, -3 } }, white, white)
			fold({ { 0, -2.4, 0 }, { s * 2.4, 0, 3 }, { s * 2.4, 0, -3 } }, blue, blue)
			fold({ { 0, 3, 0 }, { 0, 0, 5 }, { s * 2.4, 0, 3 } }, white, white)
			fold({ { 0, 3, 0 }, { 0, 0, -5 }, { s * 2.4, 0, -3 } }, white, white)
			fold({ { 0, -2.4, 0 }, { 0, 0, 5 }, { s * 2.4, 0, 3 } }, blue, blue)
			fold({ { 0, -2.4, 0 }, { 0, 0, -5 }, { s * 2.4, 0, -3 } }, blue, blue)
			-- Neck and head, tail.
			fold({ { s * 1.1, 0.6, 3 }, { 0, 7.6, 9.4 }, { 0, -0.6, 4.6 } }, white, white)
			fold({ { s * 1.1, 0.6, 3 }, { 0, 7.6, 9.4 }, { 0, 2, 3 } }, 0xF7C9D4, 0xF7C9D4)
			fold({ { 0, 7.8, 9 }, { s * 0.8, 6.6, 9.4 }, { 0, 5.4, 12.8 } }, 0xE4572E, 0xE4572E)
			fold({ { s * 1.1, 0.6, -3 }, { 0, 7, -12 }, { 0, -0.6, -4.6 } }, white, white)
			fold({ { s * 1.1, 0.6, -3 }, { 0, 7, -12 }, { 0, 2, -3 } }, 0xF7C9D4, 0xF7C9D4)
			out:Add(Brush.disc(Shape, 0.6, 0.7, Brush.INK, 6):Turn(0, s * 90, 0), s * 0.62, 7, 9.7)
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
	-- One wing, from its joint at the origin along +x. 16 long.
	["painted/crane_wing"] = function(make)
		local Shape = make.Shape
		local out = Shape.sheet(16, 6.4, {
			cells = { 5, 3 },
			thick = 0.16,
			colour = 0xFFFDF4,
			at = function(u, v)
				return u * 16, 1.6 * math.sin(u * 2.4), (v - 0.5) * 6.4 * (1 - 0.72 * u) - u * u * 3
			end,
		})
		out:Paint(function(x, y, z, _, ny)
			if ny < 0 then
				return if math.sin(x * 1.3 + z) > 0.2 then 0x7FB4EE else 0xBFDDF7
			end
			return if math.sin(x * 0.9 - z * 0.8 + y) > 0.45 then 0xF7B7C8 else 0xFFFDF4
		end)
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,

	-- The deer without its head, 66 high to the shoulder, stands at 0, looks along +z. Its neck ends at (0, 88, 34).
	["painted/deer"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.puff(
				{ { 0, 50, 14, 17 }, { 0, 50, -8, 16 }, { 0, 52, -26, 15 }, { 0, 62, 22, 12 } },
				{ detail = 5, blend = 0.35, colour = FUR }
			)
			-- A white shirt front, with an edge of its own.
			body:Split(function(x, y, z)
				return math.min((z - 14) / 8, 1 - (x / 11) ^ 2 - ((y - 54) / 17) ^ 2)
			end, WHITE)
			body:Add(Shape.tube({ { 0, 56, 16 }, { 0, 74, 27 }, { 0, 90, 34 } }, function(t)
				return 11 - 4 * t
			end, { sides = 10, smooth = 2, colour = FUR, soft = 180 }))
			for _, side in { -1, 1 } do
				for _, z in { 18, -28 } do
					body:Add(
						Shape.tube(
							{ { side * 9, 46, z }, { side * 10, 24, z + 2 }, { side * 9, 2, z - 1 } },
							function(t)
								return 6.4 - 4 * t
							end,
							{ sides = 7, smooth = 1, colour = 0xA85E3E, soft = 180 }
						)
					)
					body:Add(
						Shape.lathe(
							{ { 0, 4.8 }, { 3, 4 }, { 4, 0.2 }, { 0, 0.2 } },
							{ sides = 7, colour = 0x4A3040 }
						),
						side * 9,
						0,
						z
					)
				end
			end
			body:Add(Shape.ball(Vector3.new(7, 12, 8), 2):Paint(0xFFF3DC), 0, 58, -42)
			for i = 0, 13 do
				local side = i % 2 * 2 - 1
				body:Add(
					Shape.ball(Vector3.new(3, 4.4, 4.4), 1):Paint(0xFFE9C4),
					side * 14.6,
					52 + 5 * math.sin(i * 2.1),
					14 - i * 3.4
				)
			end
			return make.Craft.painted(body, {
				unit = 56,
				strokes = 60,
				size = 0.3,
				thin = 0.8,
				cells = { 2, 3 },
				drips = 4,
				under = 0.2,
				base = FUR,
				tones = REDS,
				accents = { 0xF2A85A, 0xC04A7A, 0xFFD9A0 },
			})
		end,
	},
	-- Its head; the joint with the neck at the origin, front +z. 34 across the ears.
	["painted/deer_head"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local head = Shape.puff({
				{ 0, 5, 3, 11 },
				{ 5, 1, 7, 6 },
				{ -5, 1, 7, 6 },
				{ 0, -1, 15, 6.8 },
			}, { detail = 5, blend = 0.4, colour = FUR })
			head:Split(function(x, y, z)
				return math.min(0.4 - y - 0.1 * math.abs(x), (z - 7) / 3)
			end, WHITE)
			for _, side in { -1, 1 } do
				local ear = Shape.lathe(
					{ { 0, -1 }, { 3, 2 }, { 4, 8 }, { 2.4, 14 }, { 0, 17 } },
					{ sides = 9, smooth = 1, colour = FUR, soft = 180 }
				):Scale(1, 1, 0.45)
				ear:Add(
					Shape.lathe(
						{ { 0, 1 }, { 2.2, 4 }, { 2.4, 8 }, { 0, 14 } },
						{ sides = 7, smooth = 1, colour = 0xF7B7A8, soft = 180 }
					):Scale(1, 1, 0.4),
					0,
					0,
					1.2
				)
				head:Add(ear:Turn(0, side * 14, side * -72), side * 9, 10, 0)
			end
			local pieces = make.Craft.painted(head, {
				unit = 26,
				strokes = 34,
				size = 0.26,
				thin = 0.8,
				cells = { 2, 3 },
				drips = 0,
				under = 0.2,
				base = FUR,
				tones = REDS,
				accents = { 0xF2A85A },
				face = {
					cute = true,
					cell = 0.8,
					sides = 16,
					y = 6.4,
					size = 6.6,
					apart = 1,
					mouth = false,
					iris = 0x7A4A2E,
					pupil = 0.7,
					cheeks = 0xF58FA0,
					lid = 0.12,
					angle = -0.7,
				},
			})
			local out = pieces[1].shape
			out:Add(Shape.ball(Vector3.new(6.6, 4.6, 4.4), 3):Paint(NIGHT):Soft(180), 0, 2, 20.6)
			out:Add(make.Craft.Faces.mouth(8, { kind = "smile" }):Turn(4, 0, 0), 0, -3.2, 21.6)
			return pieces
		end,
	},
	["painted/antlers"] = {
		landmark = true,
		make = function(make)
			return Brush.antlers(make, false)
		end,
	},
	["painted/antlers_bloom"] = {
		landmark = true,
		make = function(make)
			return Brush.antlers(make, true)
		end,
	},

	--[[
		The great wave, as everybody has seen it, only that here one flies through it: it rises on the left of the way, bends over it
		and shows its claws. Around the origin in the plane x y, 40 thick along the way; a round room of 30 stays free.
	]]
	["painted/wave"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local ball = Shape.ball
			-- From the foot on the left over the top and down to the claws on the right.
			local function spine(t: number): (number, number, number)
				local a = math.rad(250 - 280 * t)
				-- Its foot is far below and wide: nobody sees where it begins.
				local r = 66 - 20 * t + 90 * math.max(0, 1 - t / 0.36) ^ 1.6
				return math.cos(a) * r, math.sin(a) * r, 34 * (1 - t) ^ 0.7 + 3
			end
			local rows, around = 30, 12
			local out = Shape.sheet(1, 1, {
				cells = { rows, around },
				colour = 0xFFFFFF,
				soft = 180,
				at = function(u, v)
					local x, y, thick = spine(u)
					local far = math.sqrt(x * x + y * y)
					local turn = -v * TAU
					local off = math.cos(turn) * thick
					-- It grows outwards from the free room, never into it.
					local r = far + off
					return x / far * r,
						y / far * r,
						math.sin(turn) * (24 - 6 * u) * (1 + 0.1 * math.sin(u * 19 + v * 9))
				end,
			})
			-- Stripes that run with the water: deep, middle, light, nearly white on the inside.
			local c, f, tones = out.c, out.f, { 0x16357F, 0x2457B0, 0x3F8ADB, 0x8FCBF2, 0xE9F7FF }
			for i = 1, #c, 3 do
				local cell = (i - 1) // 6
				local v = cell % around
				local tone = tones[({ 1, 3, 1, 4, 2, 5, 4, 5, 2, 4, 1, 3 })[v % around + 1]]
				tone = Shape.Colour.of(tone)
				c[i], c[i + 1], c[i + 2] = tone, tone, tone
			end
			local _ = f
			local foam = Shape.new()
			-- Its claws: foam that reaches for whoever comes, and the crest on its back.
			for i = 0, 11 do
				local t = 0.42 + 0.58 * i / 11
				local x, y, thick = spine(t)
				local far = math.sqrt(x * x + y * y)
				local z = ({ -14, 0, 14, -7, 8 })[i % 5 + 1]
				local r = far + thick * 0.9
				local size = 15 + 8 * math.abs(math.sin(i * 2.1))
				foam:Add(ball(size, 2):Paint(0xFFFFFF):Soft(180), x / far * r, y / far * r, z)
				if i % 2 == 1 then
					foam:Add(
						ball(size * 0.7, 2):Paint(0xE4F3FF):Soft(180),
						x / far * (r + 6),
						y / far * (r + 6),
						-z
					)
				end
			end
			for i = 0, 8 do
				local t = 0.8 + 0.2 * (i // 3) / 2
				local x, y = spine(t)
				local a = math.atan2(y, x) - math.rad(12 + 9 * (i % 3))
				local z = (i % 3 - 1) * 13 + 3 * math.sin(i * 5)
				local far = math.sqrt(x * x + y * y) + 4
				foam:Add(
					Shape.tube({ { 0, 0, 0 }, { 8, 1, 0 }, { 14, -4, 0 }, { 15, -11, 0 } }, function(k)
						return 4.6 * (1 - k) ^ 0.7 + 0.5
					end, { sides = 6, smooth = 2, cap = "point", colour = 0xFFFFFF, soft = 180 }):Turn(
						0,
						0,
						math.deg(a) - 90
					),
					math.cos(a) * far,
					math.sin(a) * far,
					z
				)
			end
			-- Drops that have come loose.
			for i = 0, 8 do
				local a = math.rad(-26 - 13 * i)
				local far = 44 + 7 * math.sin(i * 2.3)
				foam:Add(
					ball(3 + 2 * (i % 2), 1):Paint(0xFFFFFF):Soft(180),
					math.cos(a) * far,
					math.sin(a) * far,
					12 * math.sin(i * 1.7)
				)
			end
			out:Shade({ top = 0.08, bottom = 0, hollow = 0.2, contact = 0.2, fall = 0, under = 0.2 })
			out:Add(foam)
			return {
				make.Craft.piece(out, "SmoothPlastic", { tile = "painted", unit = 46, reflectance = 0.04 }),
			}
		end,
	},
}
