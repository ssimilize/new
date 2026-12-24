-- Who lives on the Moon.
local Hare = require(script.Parent.Parent.Hare)
local Stone = require(script.Parent.Parent.Stone)

return {
	["moon/hare"] = function(make)
		return Hare.stone(make, Hare.make(make, { mood = "awake", look = { 0, 0.6 } }))
	end,
	-- The same one a moment later: somebody flies by.
	["moon/hare_glad"] = function(make)
		return Hare.stone(make, Hare.make(make, { mood = "glad", arms = "up", ears = 20, stiff = true }))
	end,
	["moon/baker"] = function(make)
		local hare, face = Hare.make(
			make,
			{ mood = "awake", arms = "front", hat = true, apron = 0xFF8FB0, colour = 0xF3E6D6 }
		)
		-- A small moon, still warm.
		local bun = make.Shape.slab(
			Stone.crescent(1.5, 0.5, 0.8, 10),
			0.8,
			{ puff = 0.3, rings = 1, colour = 0xD9A640 }
		)
		return Hare.stone(make, hare, face, bun:Turn(0, 0, 60):Move(0, 3.9, 3.3))
	end,

	-- One who fell into the floor of the Moon: ears and arms above (y > 0), legs below. The tile is 16 thick there.
	["moon/stuck"] = function(make)
		local Shape = make.Shape
		local hare, face =
			Hare.make(make, { mood = "oh", arms = "up", ears = 24, stiff = true, look = { 0, 1 } })
		hare:Move(0, -1.6, 0)
		face:Move(0, -1.6, 0)
		for _, side in { -1, 1 } do
			local leg = Shape.tube(
				{ { side * 1, -6.4, 0 }, { side * 1.5, -9, 0.6 * side }, { side * 1.9, -11, 1.2 * side } },
				0.85,
				{ sides = 6, smooth = 1, colour = Stone.PALE }
			)
			leg:Add(
				Shape.ball(Vector3.new(1.9, 1.3, 3.4), 2):Paint(Stone.PALE):Turn(-30 * side, 0, 0),
				side * 2,
				-11.4,
				1.6 * side + 0.5
			)
			-- Soles with four pink pads: that is what a climber sees.
			for k = 0, 3 do
				leg:Add(
					Shape.ball(if k == 0 then 1 else 0.55, 1):Paint(0xFF9FB4):Minor(),
					side * 2 + (if k == 0 then 0 else (k - 2) * 0.62),
					-12.1,
					1.6 * side + (if k == 0 then -0.2 else 1.4)
				)
			end
			hare:Add(leg)
		end
		hare:Add(Shape.ball(1.9, 2):Paint(0xFFFFFF), 0, -6.6, -1.5)
		return Hare.stone(make, hare, face)
	end,

	-- A mole who flew here in a jam jar and stays in his crater until somebody opens the lid. 8 tall, half in the ground.
	["moon/mole"] = function(make)
		local Shape = make.Shape
		local mole = Shape.ball(Vector3.new(5.4, 6.4, 4.8), 4, 2.3):Paint(0x7B6AC2):Move(0, 2.6, 0)
		local face =
			Stone.face(Shape, mole, 0, 4, 1.5, "awake", { mouth = false, eye = 0.42, rim = 0xFFFFFF })
		mole:Add(Shape.ball(Vector3.new(2.6, 1.7, 1.6), 2):Paint(0xD9CCF5), 0, 2.9, 2.2)
		mole:Add(Shape.ball(Vector3.new(1.2, 0.9, 0.9), 2):Paint(0xFF7F96), 0, 3.4, 3)
		for _, side in { -1, 1 } do
			local hand = Shape.ball(Vector3.new(2.5, 1.7, 1), 2):Paint(0xFFB3C2)
			for k = -1, 1 do
				hand:Add(Shape.ball(Vector3.new(0.7, 1.3, 0.6), 1):Paint(0xFFB3C2), k * 0.8, 0.9, 0.1)
			end
			mole:Add(hand:Turn(-24, 0, -side * 14), side * 2.5, 0.9, 2.6)
		end
		local pieces = Hare.stone(make, mole, face)
		local lid = Shape.lathe(
			{ { 0, 1.1 }, { 2.4, 1.1 }, { 2.6, 0.8 }, { 2.6, 0 }, { 0, 0 } },
			{ sides = 14, colour = 0xE4572E }
		)
		lid:Split(function(x, _, z)
			return math.sin(math.atan2(z, x) * 14)
		end, 0xFFF6E8)
		pieces[1].shape:Add(lid:Shade():Turn(0, 0, -7), 0.2, 6.6, 0)
		local jar = Shape.lathe(
			{ { 3.7, -0.4 }, { 4, 1.6 }, { 3.9, 4.6 }, { 3, 6.4 }, { 2.4, 6.7 } },
			{ sides = 14, smooth = 1, open = true, colour = 0xBFE4FF }
		)
		return make.Craft.pieces(
			pieces,
			{ make.Craft.piece(jar, "Glass", { transparency = 0.72, reflectance = 0.12 }) }
		)
	end,

	-- A goldfish who went for a walk: his bowl has legs. 9 tall.
	["moon/goldfish"] = function(make)
		local Shape = make.Shape
		local suit = Shape.lathe(
			{ { 0, 4.2 }, { 1.9, 4.2 }, { 2.2, 3.6 }, { 1.8, 2.4 }, { 0, 2 } },
			{ sides = 10, smooth = 1, colour = 0xF2F0FF }
		)
		for _, side in { -1, 1 } do
			suit:Add(
				Shape.tube(
					{ { side * 0.9, 2.6, 0 }, { side * 1.3, 1.4, 0.2 }, { side * 1.2, 0.4, 0 } },
					0.5,
					{ sides = 5, colour = 0xC8CCE0 }
				)
			)
			suit:Add(Shape.ball(Vector3.new(1.4, 1, 2.2), 2):Paint(0xFF5A5F), side * 1.2, 0.5, 0.4)
			suit:Add(
				Shape.tube(
					{ { side * 1.8, 3.4, 0 }, { side * 3, 3.2, 0.6 }, { side * 3.2, 4.6, 1 } },
					0.38,
					{ sides = 5, smooth = 1, colour = 0xF2F0FF }
				)
			)
			suit:Add(Shape.ball(1.1, 1):Paint(0xFF5A5F), side * 3.2, 4.8, 1)
		end
		local fish = Shape.ball(Vector3.new(2.5, 2.2, 2.6), 4):Paint(0xFF9A2E):Move(0, 6.6, 0.4)
		fish:Paint(0xFFE3B8, function(_, y)
			return y < 6
		end)
		local face = Stone.face(Shape, fish, 0, 6.8, 1.25, "awake", { mouth = false })
		face:Add(Stone.disc(Shape, 0.5, 0.6, 0x8E2B2B, 8):Minor(), 0, 6.1, 1.72)
		for _, side in { -1, 1 } do
			fish:Add(
				Shape.slab(Shape.Outline.leaf(1.7, 1.1, 3), 0.2, { colour = 0xFFC04A })
					:Turn(0, side * 40, -side * 70),
				side * 1.5,
				6.3,
				0.2
			)
		end
		fish:Add(
			Shape.slab(Shape.Outline.leaf(2.4, 1.5, 3), 0.3, { colour = 0xFFC04A }):Turn(0, 90, 100),
			0,
			7,
			-1.7
		)
		fish:Add(
			Shape.slab(Shape.Outline.leaf(1.6, 0.9, 3), 0.2, { colour = 0xFFC04A }):Turn(0, 90, 20),
			0,
			7.9,
			0
		)
		local pieces = Hare.stone(make, suit:Add(fish), face)
		local bowl = Shape.ball(Vector3.new(6, 5.4, 6), 4):Paint(0x9BD8FF):Move(0, 6.6, 0)
		return make.Craft.pieces(
			pieces,
			{ make.Craft.piece(bowl, "Glass", { transparency = 0.74, reflectance = 0.12 }) }
		)
	end,

	-- A bat who has the right way up: he hangs from the underside of islands, nightcap down. Hangs from the origin, 9 long.
	["moon/bat"] = function(make)
		local Shape = make.Shape
		local bat = Shape.ball(Vector3.new(3.8, 4.4, 3.4), 3, 2.2):Paint(0x7466D0):Move(0, -3.4, 0)
		-- He hangs head down, so his face is drawn upside down as well.
		local face = Stone.face(Shape, bat, 0, -4.1, 1.5, "nap", { cheeks = 0xFF9FC0 }):Turn(0, 0, 180)
		face:Move(0, -8.2, 0)
		for _, side in { -1, 1 } do
			bat:Add(
				Shape.tube(
					{ { side * 0.7, 0, 0 }, { side * 0.8, -1.6, 0 } },
					0.26,
					{ sides = 4, smooth = 1, colour = 0xFFB52E }
				)
			)
			local wing = Shape.slab({
				{ 0, 1.8 },
				{ 2.4, 1.2 },
				{ 2.7, -0.4 },
				{ 1.9, -0.9 },
				{ 1.7, -2.2 },
				{ 0.8, -1.9 },
				{ 0, -2.6 },
			}, 0.4, { round = 0.1, steps = 1, colour = 0x584AB0 })
			if side < 0 then
				wing:Mirror("x")
			end
			bat:Add(wing:Turn(0, side * 38, 0), side * 1.6, -3, 0.5)
			bat:Add(
				Shape.lathe({ { 0, 1.6 }, { 0.8, 0 }, { 0, -0.1 } }, { sides = 4, colour = 0x7466D0 })
					:Turn(0, 0, 180 - side * 20),
				side * 1.2,
				-5.1,
				0
			)
		end
		local cap = Shape.tube({ { 0, -5, 0 }, { 0.2, -6.8, 0 }, { 0.9, -8.6, 0.2 } }, function(t)
			return 1.35 * (1 - t) + 0.12
		end, { sides = 7, smooth = 1, colour = 0xFFD75E })
		cap:Split(function(_, y)
			return math.sin(y * 3.6)
		end, 0xFFFFFF)
		bat:Add(cap)
		return Hare.stone(make, bat, face, Shape.ball(0.95, 1):Paint(0xFFF3B0):Move(1, -8.9, 0.2))
	end,

	-- A moth in love with a lamp, 8 across. The front of its wings is a face, as with real ones.
	["moon/moth"] = function(make)
		local Shape = make.Shape
		local moth = Shape.ball(Vector3.new(1.3, 3.2, 1.3), 2):Paint(0xF3E6FF)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			local high = Shape.slab(
				{ { 0, 1.2 }, { 2.2, 2.7 }, { 4.1, 2.4 }, { 3.8, 0.4 }, { 2, -0.5 }, { 0, -0.4 } },
				0.24,
				{ round = 0.08, steps = 1, colour = 0xB59BFF }
			)
			local low = Shape.slab(
				{ { 0, 0 }, { 2.2, -0.2 }, { 3, -1.7 }, { 1.9, -2.7 }, { 0.7, -1.9 } },
				0.2,
				{ round = 0.08, steps = 1, colour = 0xFF9FC8 }
			)
			if side < 0 then
				high:Mirror("x")
				low:Mirror("x")
			end
			moth:Add(high):Add(low)
			face:Add(Stone.eye(Shape, 1.1, { rim = 0xFFF3B0 }), side * 2.4, 1.2, 0.2)
			face:Add(
				Stone.line(Shape, { { side * 0.2, 1.5 }, { side * 0.8, 2.7 }, { side * 1.6, 3 } }, 0.12),
				0,
				0,
				0
			)
		end
		face:Add(Stone.shut(Shape, 0.5, true), 0, 0.9, 0.72)
		moth:Shade()
		moth:Add(face)
		return { make.Craft.piece(moth, "SmoothPlastic") }
	end,

	-- The cow who jumped over the Moon and still does, 60 long, her head towards +z. Her patches are maps of the seas up here.
	["moon/cow"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local cow = Shape.ball(Vector3.new(25, 24, 40), 5, 2.4):Paint(0xF7F4FF)
			cow:Split(function(x, y, z)
				return math.noise(x * 0.075 + 3, y * 0.075, z * 0.06 + 1.5) - 0.12
			end, 0x59608F)
			local head = Shape.ball(Vector3.new(17, 16, 15), 4, 2.3):Paint(0xF7F4FF):Move(0, 10, 25)
			head:Paint(0x59608F, function(x, y)
				return x > 2 and y > 9
			end)
			local face = Stone.face(Shape, head, 0, 12.5, 8, "glad", { mouth = false, cheeks = false })
			local muzzle = Shape.ball(Vector3.new(15, 9, 9), 4, 2.4):Paint(0xFFB3C2):Move(0, 5, 30.5)
			for _, side in { -1, 1 } do
				Stone.on(
					muzzle,
					Stone.disc(Shape, 1.7, 2.2, 0xB5506E, 8):Minor(),
					side * 3.4,
					6.6,
					face,
					0.15
				)
			end
			face:Add(Stone.mouth(Shape, 7, 4), 0, 4.4, 35.15)
			cow:Add(head):Add(muzzle)
			for _, side in { -1, 1 } do
				cow:Add(
					Shape.tube(
						{ { side * 5, 17, 24 }, { side * 7.4, 20.5, 24 }, { side * 6.4, 24.5, 25 } },
						function(t)
							return 1.7 * (1 - t) + 0.3
						end,
						{ sides = 6, smooth = 1, colour = 0xFFD75E }
					)
				)
				cow:Add(
					Shape.ball(Vector3.new(9, 2.4, 5), 2)
						:Paint(if side > 0 then 0x59608F else 0xF7F4FF)
						:Turn(0, side * 14, -side * 16),
					side * 12,
					13.5,
					22.5
				)
				-- Front legs forward, hind legs back: a cow in full jump.
				for _, front in { 1, -1 } do
					local z = front * 13
					cow:Add(Shape.tube({
						{ side * 7.5, -5, z },
						{ side * 8.5, -12, z + front * 8 },
						{ side * 8.5, -12.5, z + front * 19 },
					}, function(t)
						return 4 - 1.4 * t
					end, {
						sides = 7,
						smooth = 2,
						colour = if side == front then 0x59608F else 0xF7F4FF,
					}))
					cow:Add(
						Shape.lathe(
							{ { 0, 2.4 }, { 3, 2 }, { 3.6, -2.4 }, { 0, -2.4 } },
							{ sides = 8, colour = 0x2B3063 }
						):Turn(-90 * front, 0, 0),
						side * 8.5,
						-12.5,
						z + front * 20
					)
				end
			end
			cow:Add(Shape.ball(Vector3.new(11, 7, 9), 3):Paint(0xFFB3C2), 0, -11.4, -7)
			for i = 0, 3 do
				cow:Add(
					Shape.ball(Vector3.new(2, 3.6, 2), 1):Paint(0xFF8FA8),
					if i < 2 then 2.6 else -2.6,
					-15,
					if i % 2 == 0 then -5 else -9
				)
			end
			cow:Add(
				Shape.tube(
					{ { 0, 6, -19 }, { 3, 15, -26 }, { -3, 23, -27 }, { 2, 29, -31 } },
					0.9,
					{ sides = 5, smooth = 2, colour = 0xF7F4FF }
				)
			)
			cow:Add(Shape.ball(Vector3.new(4.4, 6.4, 4.4), 2):Paint(0x59608F), 2, 31, -31.6)
			cow:Add(
				Shape.tube(
					Stone.ring(14, function(a)
						return 9.4, 2 * math.sin(a)
					end),
					1.2,
					{ closed = true, sides = 5, smooth = 1, colour = 0xFF5A5F }
				):Turn(-18, 0, 0),
				0,
				4,
				19
			)
			local bell = Shape.lathe(
				{ { 0, 3 }, { 1.8, 2.6 }, { 2.5, -0.6 }, { 3.8, -2.8 }, { 0, -2.8 } },
				{ sides = 10, smooth = 1, colour = 0xFFD23A }
			)
			bell:Add(Shape.ball(2, 1):Paint(0xFFF0A8), 0, -3.2, 0)
			local pieces = make.Craft.moon(cow, {
				unit = 34,
				craters = 0,
				crystals = 0,
				veins = false,
				dust = false,
				facet = 20,
				fine = 0.4,
			})
			return Stone.join(make, pieces, face, bell:Move(0, -7.4, 22.5))
		end,
	},
}
