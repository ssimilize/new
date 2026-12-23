--[[
	The singer: a kitten a hundred studs tall, on top of the tower. Three pieces, so that it can move: the body from its boots
	(origin on the ground, 54 high to the neck), the head (origin at the neck, 52 high with its ears) and an arm (origin at
	the shoulder, reaches up; mirrored for the other side). Own design: cream fur, pink hair in two tails, gold bows.
	Here also: its microphone, nine small singers around another one, the cat ears of the crowd.
]]
local Lux = require(script.Parent.Parent.Lux)
local Skin = require(script.Parent.Parent.Skin)

local FUR, SHADE, HAIR, TIP = 0xE8D3E4, 0xC99ADB, 0xFF4FA8, 0x9A5BFF
local DRESS = 0xFF3D9E

local function hair(Shape: any): any
	return function(_, y)
		return Shape.Colour.mix(HAIR, TIP, math.clamp((14 - y) / 40, 0, 1))
	end
end

-- A lock: thick where it grows, a point at its end.
local function lock(Shape: any, points: any, thick: number, options: any?): any
	local o = options or {}
	return Shape.tube(points, function(t)
		return thick * (math.sin((0.16 + t * 0.84) * math.pi) ^ 0.7 * 0.82 + 0.18 * (1 - t) + 0.05)
	end, { sides = o.sides or 8, smooth = o.smooth or 4, flat = o.flat, up = o.up })
end

-- A frill hangs in waves: the lower, the wider they are.
local WAVES = 9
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
	lower:Paint(function(_, y, _, _, ny)
		if ny < -0.5 then
			return 0x9A1E86
		end
		return Shape.Colour.mix(
			0xFFFFFF,
			Shape.Colour.mix(0x8E3BFF, 0xFF3D9E, (y - 9) / 14),
			math.clamp((y - 10) * 0.7, 0, 1)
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
	upper:Paint(function(_, y)
		return Shape.Colour.mix(
			0xFFFFFF,
			Shape.Colour.mix(0xFF3D9E, 0xFF86C6, (y - 24) / 22),
			math.clamp((y - 20.8) * 0.8, 0, 1)
		)
	end)
	lower:Add(upper)
	return lower
end

return {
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
				body:Add(Shape.ball(Vector3.new(11.5, 9, 15), 4):Paint(FUR), side * 7.4, 3.6, 2)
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
				body:Add(Shape.ball(Vector3.new(11, 8, 11), 4):Paint(0xFFB9DE), side * 11.5, 46.5, 0)
			end
			-- The star on its heart.
			local star = Shape.slab(
				Shape.Outline.star(5, 5, 2.7, 0.5),
				1.4,
				{ puff = 1, rings = 2, colour = 0xFFE27A }
			)
			body:Add(star:Calm(0.78), 0, 41, 11.4)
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
			local field = Skin.field({
				{ 0, 21, 0, 20 },
				{ -9, 15, 5, 14 },
				{ 9, 15, 5, 14 },
				{ 0, 14, 12, 8 },
			}, 2.6)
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
					Lux.line(
						Shape,
						{ { side * -5, 4.4 }, { side * -1.6, 7.3 }, { side * 3.2, 6.5 }, { side * 7.6, 3 } },
						1.5,
						nil,
						true
					),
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
				}, { sides = 18, smooth = 2, colour = FUR })
				ear:Add(
					Shape.lathe(
						{ { 0, -3 }, { 5.6, -2 }, { 5.2, 2 }, { 3.4, 7.6 }, { 1.2, 12.4 }, { 0, 13 } },
						{ sides = 14, smooth = 2, colour = 0xFF8CC4 }
					):Scale(1, 1, 0.7),
					0,
					0,
					4.4
				)
				head:Add(ear:Scale(1, 1, 0.72):Turn(0, side * 12, -side * 20), side * 13.5, 38.5, 1)
			end
			head:Calm(0.78)
			-- The headset: a line of light around the cheek, a gold ball before the mouth.
			local light = Lux.neon(
				Shape,
				{ { 20, 21, 3 }, { 20.5, 8, 11 }, { 13, 3, 19.5 }, { 8, 3.6, 22 } },
				0.55,
				{ colour = Lux.CYAN, sides = 6, smooth = 4 }
			)
			light:Add(Shape.ball(4.4, 4):Paint(0xFFC23A), 7, 3.8, 22.4)
			local cups =
				Lux.neon(Shape, Lux.ring(4.4, 20), 0.8, { colour = Lux.CYAN, closed = true, sides = 6 })
			light:Add(cups:Clone():Turn(0, 90, 0), 21.4, 21, 1)
			light:Add(cups:Turn(0, -90, 0), -21.4, 21, 1)
			return Lux.with(make, head, light)
		end,
	},

	-- Its hair, held like the head: it swings a little later than the head does.
	["neon/idol_hair"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			-- A cap behind, locks over the forehead, two long tails with bows.
			local cap = Skin.make(
				Shape,
				Skin.field({ { 0, 23.5, -3, 20.6 }, { -8, 14, -8, 13 }, { 8, 14, -8, 13 } }, 2.4),
				{ detail = 4, centre = { 0, 22, -4 }, reach = 44, colour = HAIR }
			)
			local locks = Shape.new()
			for _, row in
				{
					{ { 2, 37.5, 2 }, { 8, 38, 17 }, { 12, 30, 19.5 }, 5.2 },
					{ { -1, 37.5, 2 }, { -6, 39, 18 }, { -9, 30.5, 20.5 }, 5.4 },
					{ { 1, 38, 3 }, { 2, 38, 19.5 }, { 0, 30, 22 }, 4.6 },
					{ { 6, 36.5, 1 }, { 16, 35, 12 }, { 20, 22, 11 }, 5.4 },
					{ { -6, 36.5, 1 }, { -16, 35, 12 }, { -20, 22, 11 }, 5.4 },
				} :: { any }
			do
				locks:Add(lock(Shape, { row[1], row[2], row[3] }, row[4], { sides = 8, smooth = 3 }))
			end
			for side = -1, 1, 2 do
				locks:Add(lock(Shape, {
					{ side * 18, 32, -8 },
					{ side * 32, 33, -10 },
					{ side * 40, 18, -10 },
					{ side * 37, -2, -8 },
					{ side * 46, -20, -6 },
				}, 9.5, { sides = 12, smooth = 4 }))
				local bow = Shape.new()
				for up = -1, 1, 2 do
					bow:Add(
						lock(
							Shape,
							{ { 0, 0, 0 }, { 1.4, up * 5, 1.5 }, { 2.4, up * 10.5, 2 } },
							4.2,
							{ sides = 8, smooth = 2, flat = 0.6 }
						)
					)
				end
				bow:Add(Shape.ball(5.6, 3))
				locks:Add(bow:Paint(Lux.GOLD), side * 23, 33, -6)
			end
			cap:Paint(hair(Shape))
			locks:Paint(function(x, y, _, _, _, _, old)
				if old == Shape.Colour.of(Lux.GOLD) then
					return old
				end
				return hair(Shape)(x, y)
			end)
			cap:Add(locks)
			return { make.Craft.piece(cap:Calm(0.78), "SmoothPlastic") }
		end,
	},

	-- Reaches up from the shoulder at 0, its paw open. Sleeve, glove, a ring of light around the wrist.
	["neon/idol_arm"] = {
		make = function(make)
			local Shape = make.Shape
			local arm = Shape.tube({ { 0, 0, 0 }, { 13, 3, 8 }, { 24, 15, 14 } }, function(t)
				return 4.4 - 0.5 * t
			end, { sides = 14, smooth = 4, colour = FUR })
			local paw = Shape.ball(Vector3.new(13, 14, 9), 4):Paint(FUR)
			for i = -1, 1 do
				paw:Add(
					Shape.ball(Vector3.new(4.8, 6, 5), 3):Paint(FUR),
					i * 4.1,
					6.4 - math.abs(i) * 1.4,
					0.6
				)
				paw:Add(Lux.disc(Shape, 2.5, 2.6, 0xFF8CC4, 16), i * 4, 6 - math.abs(i) * 1.4, 4)
			end
			paw:Add(Lux.disc(Shape, 6, 4.6, 0xFF8CC4, 20), 0, -0.6, 4.7)
			arm:Add(paw:Turn(0, 0, -24), 28.4, 23, 15)
			Lux.body(arm, { rim = 0.6, calm = 0.78, tint = 0xFF9AD2 })
			local wrist = Lux.neon(
				Shape,
				Lux.belt(5, 18, 0),
				0.9,
				{ colour = Lux.CYAN, closed = true, sides = 6, out = Lux.outward }
			)
			return Lux.with(make, arm, wrist:Turn(10, 0, -40):Move(24, 15.5, 14))
		end,
	},
	["neon/idol_arm_left"] = {
		make = function(make)
			local Shape = make.Shape
			-- The other one brings the microphone to its mouth.
			local arm = Shape.tube({ { 0, 0, 0 }, { -8, -5, 7 }, { -4, 2, 19 } }, function(t)
				return 4.2 - 0.6 * t
			end, { sides = 14, smooth = 4, colour = FUR })
			arm:Add(Shape.ball(Vector3.new(10, 10, 10), 4):Paint(FUR), -4, 2, 20)
			Lux.body(arm, { rim = 0.6, calm = 0.78, tint = 0xFF9AD2 })
			local wrist =
				Lux.neon(Shape, Lux.ring(4.6, 18), 0.8, { colour = Lux.CYAN, closed = true, sides = 6 })
			return Lux.with(make, arm, wrist:Turn(-36, 24, 0):Move(-5, 0.6, 16.4))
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
			local ball = Shape.ball(21, 4)
			ball:Paint(function(_, y)
				return Shape.Colour.mix(0xC9701E, 0xFFDC7A, math.clamp((y + 9) / 16, 0, 1))
			end)
			-- Its grille: three wires around.
			for index = -1, 1 do
				local r = math.sqrt(10.6 ^ 2 - (index * 5.4) ^ 2)
				ball:Add(
					Shape.tube(
						Lux.belt(r, 20, index * 5.4),
						0.6,
						{ closed = true, smooth = 1, sides = 4, colour = 0x7A3A18 }
					)
				)
			end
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
}
