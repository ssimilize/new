--[[
	The singer: a kitten a hundred studs tall, on top of the tower. Three pieces, so that it can move: the body from its boots
	(origin on the ground, 54 high to the neck), the head (origin at the neck, 52 high with its ears) and an arm (origin at
	the shoulder, reaches up; the other one holds the microphone). Its hair is in hair.luau. Own design: cream fur, white gloves,
	pleats, a mark of its own on the chest: a paw whose toes are a sound meter. Here also: the microphone of the nine.
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Lux = require(script.Parent.Parent.Lux)
local Skin = require(script.Parent.Parent.Skin)

local FUR, SHADE = 0xE0C8DE, 0xB986D2
local DRESS = 0xFF3D9E

local GLOVE = 0xCFC2F4

-- A sleeve that opens like a flower, a stripe and a line of light drawn on it; its opening looks down, the hand is above.
local function sleeve(Shape: any): (any, any)
	local cuff = Shape.lathe(
		{ { 4.4, 2.6 }, { 6.4, 2.5 }, { 7.3, 1.2 }, { 7.6, -1 }, { 7.3, -3 }, { 5.4, -3.8 }, { 4, -2 } },
		{ sides = 20, colour = 0xFF3D9E }
	)
	cuff:Paint(function(_, y)
		return if y > 1 then 0xFFFFFF elseif y < -2.4 then Lux.GOLD else 0xFF3D9E
	end)
	local light = Lux.neon(
		Shape,
		Lux.belt(7.7, 20, -0.6),
		0.75,
		{ colour = Lux.CYAN, closed = true, sides = 5, out = Lux.outward }
	)
	return cuff, light
end

-- The head of a microphone: woven wire, two tones close to each other (light and dark in turn
-- looks like a picture that failed to load), a gold belt.
local function grille(Shape: any, radius: number, sides: number): any
	local rows = {}
	local count = sides // 2
	for i = 0, count do
		local a = (i / count - 0.5) * math.pi
		rows[i + 1] = { math.cos(a) * radius, math.sin(a) * radius }
	end
	rows[1][1], rows[count + 1][1] = 0, 0
	local ball = Shape.lathe(rows, { sides = sides, colour = 0xD9CCFF })
	-- Whole cells, not corners: the wire crosses.
	local f, c = ball.f, ball.c
	for i = 1, #f, 3 do
		local x, y, z = 0, 0, 0
		for e = 0, 2 do
			x += ball.x[f[i + e]] / 3
			y += ball.y[f[i + e]] / 3
			z += ball.z[f[i + e]] / 3
		end
		local row = math.floor(
			(math.asin(math.clamp(y / math.sqrt(x * x + y * y + z * z), -1, 1)) / math.pi + 0.5) * count
		)
		local column = math.floor((math.atan2(z, x) / math.pi + 1) * sides / 2)
		local colour = Shape.Colour.of(if (row + column) % 2 == 0 then 0xE6DCFF else 0xC3B2F5)
		c[i], c[i + 1], c[i + 2] = colour, colour, colour
	end
	return ball
end

-- A lock: thick where it grows, a point at its end.
local function lock(Shape: any, points: any, thick: number, options: any?): any
	local o = options or {}
	return Shape.tube(points, function(t)
		return thick * (math.sin((0.16 + t * 0.84) * math.pi) ^ 0.7 * 0.82 + 0.18 * (1 - t) + 0.05)
	end, { sides = o.sides or 8, smooth = o.smooth or 4, flat = o.flat, up = o.up })
end

-- Pleats: the lower, the deeper they are.
local WAVES = 15
local function wave(shape: any, from: number, till: number, deep: number, shift: number): any
	for index = 1, #shape.x do
		local x, y, z = shape.x[index], shape.y[index], shape.z[index]
		local low = math.clamp((from - y) / (from - till), 0, 1)
		local r = math.sqrt(x * x + z * z)
		if low > 0 and r > 1 then
			local w = math.cos(math.atan2(x, z) * WAVES + shift) * low * low
			local k = 1 + w * deep / r
			shape.x[index], shape.y[index], shape.z[index] = x * k, y + w * deep * 0.35, z * k
		end
	end
	return shape:Touch()
end

-- The dress: two tiers with a white hem each, a narrow waist.
local function gown(Shape: any): any
	local SIDES = 45
	local function tier(list: any, from: number, till: number, shift: number): any
		local cloth = Shape.lathe(list, { sides = SIDES, smooth = 1, colour = DRESS })
		return wave(cloth, from, till, 2.2, shift)
	end
	local lower = tier(
		{ { 0, 14 }, { 20, 11 }, { 25, 8.6 }, { 25.6, 9.6 }, { 20, 18 }, { 12, 26 }, { 0, 27 } },
		20,
		9,
		0
	)
	-- Every fold is dark inside and light on its edge.
	local function fold(x: number, z: number, shift: number, colour: any, deep: number): any
		local w = math.cos(math.atan2(x, z) * WAVES + shift)
		return if w < 0
			then Shape.Colour.mix(colour, 0x6A1590, -w * deep)
			else Shape.Colour.mix(colour, 0xFFC4E6, w * deep * 0.7)
	end
	lower:Paint(function(x, y, z, _, ny)
		if ny < -0.5 then
			return 0x9A1E86
		end
		local colour = Shape.Colour.mix(0x8E3BFF, 0xFF3D9E, (y - 9) / 14)
		return Shape.Colour.mix(
			0xFFFFFF,
			fold(x, z, 0, colour, math.clamp((26 - y) / 10, 0, 1) * 0.62),
			math.clamp((y - 9.6) * 1.3, 0, 1)
		)
	end)
	local upper = tier({
		{ 11, 22 },
		{ 17.4, 19.6 },
		{ 18, 20.6 },
		{ 14.6, 26 },
		{ 10.6, 31.6 },
		{ 10, 36 },
		{ 11.6, 43 },
		{ 9, 50 },
		{ 0, 53 },
	}, 28, 20, math.pi)
	upper:Paint(function(x, y, z)
		local colour = Shape.Colour.mix(0xFF3D9E, 0xFF86C6, (y - 24) / 22)
		return Shape.Colour.mix(
			0xFFFFFF,
			fold(x, z, math.pi, colour, math.clamp((32 - y) / 10, 0, 1) * 0.62),
			math.clamp((y - 20.8) * 0.8, 0, 1)
		)
	end)
	lower:Add(upper)
	return lower
end

return Far.Recipes({
	["neon/idol_body"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = gown(Shape)
			for side = -1, 1, 2 do
				-- Legs and boots.
				body:Add(
					Shape.tube(
						{ { side * 6.5, 14, 0 }, { side * 7, 5, 0.5 } },
						4,
						{ sides = 14, colour = FUR }
					)
				)
				body:Add(Shape.ball(Vector3.new(11.5, 9, 15), 3):Paint(FUR), side * 7.4, 3.6, 2)
				body:Add(
					Shape.tube(
						Lux.belt(5, 14, 8.4),
						1.7,
						{ closed = true, smooth = 1, sides = 6, colour = Lux.GOLD }
					),
					side * 7,
					0,
					0.5
				)
				-- The bow at its back, seen from everywhere.
				body:Add(
					lock(
						Shape,
						{ { 0, 33, -9 }, { side * 13, 39, -15 }, { side * 24, 34, -17 } },
						5.4,
						{ flat = 0.5, sides = 8 }
					):Paint(Lux.GOLD)
				)
				body:Add(
					lock(
						Shape,
						{ { 0, 32, -10 }, { side * 7, 22, -19 }, { side * 12, 9, -25 } },
						3.4,
						{ flat = 0.4, sides = 6 }
					):Paint(Lux.GOLD)
				)
				body:Add(Shape.ball(Vector3.new(11, 8, 11), 3):Paint(0xFFB9DE), side * 11.5, 46.5, 0)
			end
			-- Its mark on the chest: dark glass in a gold ring.
			local badge = Shape.ball(Vector3.new(14.4, 14.4, 3.4), 4):Paint(0x3A1C9C)
			local gold = Lux.ring(7.1, 26)
			badge:Add(Shape.tube(gold, 0.9, { closed = true, smooth = 1, sides = 6, colour = Lux.GOLD }))
			badge:Add(Lux.wrap(badge, Lux.mark(Shape, 1.02, 0xFFFFFF, 0x7DF3FF), 0.12, 9))
			body:Add(badge:Turn(8, 0, 0), 0, 40.4, 11.6)
			body:Add(
				Shape.tube(
					Lux.belt(8.6, 18, 51),
					1.9,
					{ closed = true, smooth = 1, sides = 6, colour = 0xFFFFFF }
				)
			)
			Lux.body(body, { rim = 0.6, calm = 0.78, tint = 0xFF9AD2 })
			local light = Lux.neon(
				Shape,
				Lux.belt(10.9, 24, 34),
				0.8,
				{ colour = Lux.CYAN, closed = true, sides = 6, out = Lux.outward }
			)
			local hem = {}
			-- Glitter: small stars all over the lower half of the skirt, more of them near the hem.
			for index = 0, 69 do
				local a = index * 2.39996
				local share = ((index * 0.618) % 1) ^ 1.7
				local y = 10.6 + share * 9
				local w = math.cos(a * WAVES) * (1 - share)
				local r = 25.9 - share * 6.6 + w * 2.2 * (1 - share) + 1.4
				local big = 0.62 + (index * 7 % 5) * 0.12
				local spark = Lux.flat(
					Shape,
					{ { big, 0 }, { 0, big * 1.7 }, { -big, 0 }, { 0, -big * 1.7 } },
					if index % 3 == 0 then Lux.CYAN elseif index % 3 == 1 then 0xFFFFFF else 0xFFC93A
				)
				light:Add(
					spark:Turn(-32, 0, 0):Turn(0, math.deg(a) % 360, 0),
					math.sin(a) * r,
					y,
					math.cos(a) * r
				)
			end
			for index = 0, 44 do
				local a = index / 45 * 2 * math.pi
				local w = math.cos(a * WAVES)
				local r = 25.8 + w * 2.2
				hem[index + 1] = { math.sin(a) * r, 8.7 + w * 0.75, math.cos(a) * r }
			end
			light:Add(
				Lux.neon(Shape, hem, 0.75, { colour = Lux.CYAN, closed = true, sides = 4, out = Lux.outward })
			)
			-- Its tail ends in light.
			body:Add(
				Shape.tube(
					{ { 0, 22, -17 }, { 12, 14, -31 }, { 27, 20, -36 }, { 32, 34, -34 } },
					3,
					{ sides = 10, smooth = 4, colour = FUR }
				)
			)
			light:Add(
				Lux.neon(
					Shape,
					{ { 32, 34, -34 }, { 33, 41, -32 }, { 29, 47, -31 } },
					3.4,
					{ colour = Lux.CYAN, sides = 8, smooth = 3 }
				)
			)
			return Lux.with(make, body, light)
		end,
	},

	["neon/idol_head"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local field = Skin.field(Lux.HEAD, 2.6)
			local head =
				Skin.make(Shape, field, { detail = 6, centre = { 0, 20, 0 }, reach = 44, colour = FUR })
			head:Paint(function(_, y, _, _, ny)
				return Shape.Colour.mix(FUR, SHADE, math.clamp(-ny * 0.9 + (6 - y) * 0.03, 0, 1))
			end)
			-- The face, laid on the skin.
			local face = Shape.new()
			for side = -1, 1, 2 do
				face:Add(Lux.eye(Shape, 10.6, { iris = 0x7A3DFF, points = 28 }), side * 10, 18.5, 0)
				-- A lash on the outer corner, a brow.
				face:Add(
					Lux.line(Shape, {
						{ side * -5, 4.4 },
						{ side * -1.6, 7.3 },
						{ side * 3.2, 6.5 },
						{ side * 7.6, 3 },
					}, 1.5, nil, true),
					side * 10,
					18.5,
					0.2
				)
				face:Add(
					Lux.line(Shape, { { side * -3, 1 }, { 0, 1.8 }, { side * 3.4, 0.6 } }, 1, 0xC2347E, true),
					side * 10,
					29,
					0.1
				)
				face:Add(Lux.disc(Shape, 7, 4, 0xFF9CC8, 28), side * 17, 9.6, 0)
			end
			face:Add(
				Lux.flat(Shape, Lux.round({ { -1.5, 1 }, { 1.5, 1 }, { 0, -1 } }, 0.7), 0xFF5CA8),
				0,
				13.4,
				0.1
			)
			local mouth = Lux.bowl(Shape, 10.5, 8.2, Lux.MOUTH, 32)
			mouth:Add(Lux.disc(Shape, 6.4, 4.4, Lux.TONGUE, 28), 0, -5.2, 0.2)
			face:Add(mouth, 0, 11.4, 0)
			head:Add(Lux.wrap(head, face, 0.35))
			for side = -1, 1, 2 do
				local ear = Shape.lathe({
					{ 0, -4 },
					{ 8.6, -3 },
					{ 8.2, 2 },
					{ 5.6, 9 },
					{ 2.6, 15.5 },
					{ 0.9, 17.6 },
					{ 0, 18 },
				}, { sides = 14, smooth = 2, colour = FUR })
				ear:Add(
					Lux.cull(
						Shape.lathe(
							{ { 0, -3 }, { 5.6, -2 }, { 5.2, 2 }, { 3.4, 7.6 }, { 1.2, 12.4 }, { 0, 13 } },
							{ sides = 14, smooth = 2, colour = 0xFF8CC4 }
						),
						function(_, _, z)
							return z < -0.6
						end
					):Scale(1, 1, 0.7),
					0,
					0,
					4.4
				)
				head:Add(ear:Scale(1, 1, 0.72):Turn(0, side * 12, -side * 20), side * 13.5, 38.5, 1)
			end
			head:Calm(0.78)
			-- Lamps over its ears, as singers wear them.
			local light =
				Lux.neon(Shape, Lux.ring(4.4, 20), 0.8, { colour = Lux.CYAN, closed = true, sides = 5 })
			local other = light:Clone():Turn(0, -90, 0):Move(-22, 17, -3)
			light:Turn(0, 90, 0):Move(22, 17, -3):Add(other)
			return Lux.with(make, head, light)
		end,
	},

	-- Reaches up from the shoulder at 0, its hand open. It looks the same from both sides: turned round it is the other arm.
	["neon/idol_arm"] = {
		make = function(make)
			local Shape = make.Shape
			local arm = Shape.tube({ { 0, 0, 0 }, { 13, 3, 4 }, { 24, 15, 4 } }, function(t)
				return 4.4 - 0.5 * t
			end, { sides = 14, smooth = 4, colour = FUR })
			local hand = Shape.ball(Vector3.new(13.4, 12.4, 8.6), 3):Paint(GLOVE)
			-- Three round fingers and a thumb, a soft pad on each.
			for _, finger in
				{
					{ -4.3, 4, -7.4, 10.6 },
					{ 0, 5, 0, 13.4 },
					{ 4.3, 4, 7.4, 10.6 },
					{ -5, -1, -10.6, 3 },
				}
			do
				hand:Add(
					Shape.tube(
						{ { finger[1], finger[2], 0 }, { finger[3], finger[4], 0 } },
						2.9,
						{ sides = 10, colour = GLOVE }
					)
				)
				for side = -1, 1, 2 do
					hand:Add(
						Lux.disc(Shape, 2.9, 3.2, 0xFF7ABD, 12):Turn(0, if side < 0 then 180 else 0, 0),
						finger[3] * 0.97,
						finger[4] * 0.97,
						side * 2.95
					)
				end
			end
			for side = -1, 1, 2 do
				hand:Add(
					Lux.disc(Shape, 6.4, 5, 0xFF7ABD, 18):Turn(0, if side < 0 then 180 else 0, 0),
					0,
					-0.6,
					side * 4.5
				)
			end
			arm:Add(hand:Turn(0, 0, -20), 28.4, 24, 4)
			local cuff, wrist = sleeve(Shape)
			arm:Add(cuff:Turn(0, 0, -30):Move(24.4, 15.6, 4))
			Lux.body(arm, { rim = 0.6, calm = 0.78, tint = 0xFF9AD2 })
			return Lux.with(make, arm, wrist:Turn(0, 0, -30):Move(24.4, 15.6, 4))
		end,
	},
	-- The other one brings the microphone to its mouth: three fingers around it, the thumb along it.
	["neon/idol_arm_left"] = {
		make = function(make)
			local Shape = make.Shape
			local arm = Shape.tube({ { 0, 0, 0 }, { -10, -14, 7 }, { -9.6, -12, 16 } }, function(t)
				return 4.2 - 0.5 * t
			end, { sides = 14, smooth = 4, colour = FUR })
			local cuff, wrist = sleeve(Shape)
			arm:Add(cuff:Turn(62, 0, 0):Turn(0, 12, 0):Move(-9.8, -12.6, 14.6))
			wrist:Turn(62, 0, 0):Turn(0, 12, 0):Move(-9.8, -12.6, 14.6)
			-- The hand and what it holds, standing up; then all of it leans to the mouth.
			local fist = Shape.ball(Vector3.new(10.6, 10.4, 9), 3):Paint(GLOVE):Move(-2.4, 0, -2.2)
			for index = -1, 1 do
				local y = index * 3.7 - 0.4
				fist:Add(
					Shape.tube(
						{ { -6, y, 0.6 }, { -4, y, 4.4 }, { 0.6, y, 5.5 }, { 3.9, y, 3 } },
						2.15,
						{ sides = 9, smooth = 2, colour = GLOVE }
					)
				)
			end
			fist:Add(
				Shape.tube(
					{ { -4, 3, 1 }, { -1.6, 7, 3.6 }, { 0.6, 9.6, 3.8 } },
					2.2,
					{ sides = 9, smooth = 2, colour = GLOVE }
				)
			)
			local stick = Shape.lathe({
				{ 0, -13 },
				{ 2, -12.6 },
				{ 2.3, -10 },
				{ 3, 9 },
				{ 4.6, 11.4 },
				{ 4.6, 12.6 },
				{ 0, 12.8 },
			}, { sides = 14, colour = 0x3A2AA8 })
			fist:Add(stick, 0.4, 0, 1)
			fist:Add(grille(Shape, 5.4, 14), 0.4, 16.6, 1)
			local band = Lux.neon(
				Shape,
				Lux.belt(5, 18, 12.2),
				0.8,
				{ colour = Lux.PINK, closed = true, sides = 5, out = Lux.outward }
			):Move(0.4, 0, 1)
			for _, one in { fist, band } do
				one:Turn(8, 0, 0):Turn(0, 0, -24):Move(-8.6, -11, 20.4)
			end
			arm:Add(fist)
			Lux.body(arm, { rim = 0.6, calm = 0.78, tint = 0xFF9AD2 })
			wrist:Add(band)
			return Lux.with(make, arm, wrist)
		end,
	},

	-- One microphone for nine, 74 high on its foot.
	["neon/mic"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local stand = Shape.lathe({
				{ 0, 0 },
				{ 13, 0 },
				{ 14, 1.4 },
				{ 12, 3 },
				{ 2, 4.4 },
				{ 1.5, 7 },
				{ 1.5, 48 },
				{ 3.6, 50 },
				{ 5.4, 60 },
				{ 7.4, 62 },
				{ 7.4, 64 },
				{ 0, 64 },
			}, {
				sides = 20,
				colour = 0x4B36B8,
			})
			local ball = grille(Shape, 11, 20)
			stand:Add(ball, 0, 71, 0)
			Lux.body(stand, { rim = 0.8, calm = 0.78 })
			local light = Lux.neon(
				Shape,
				Lux.belt(8, 26, 63),
				1,
				{ colour = Lux.PINK, closed = true, sides = 6, out = Lux.outward }
			)
			light:Add(
				Lux.neon(
					Shape,
					Lux.belt(14.2, 26, 1.5),
					0.7,
					{ colour = Lux.CYAN, closed = true, sides = 6, out = Lux.outward }
				)
			)
			return Lux.with(make, stand, light)
		end,
	},
}, {}, {
	["neon/idol_body"] = 0.003,
	["neon/idol_head"] = 0.003,
	["neon/idol_arm_left"] = 0.003,
	["neon/idol_arm"] = 0.003,
})
