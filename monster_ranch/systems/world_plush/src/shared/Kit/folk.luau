-- Who lives in Plush Hills. All of them were loved very much: something is always mended.
local Plush = require(script.Parent.Parent.Plush)

local PINK, MINT, BUTTER, LILAC = Plush.PINK, Plush.MINT, Plush.BUTTER, Plush.LILAC
local CREAM, BERRY, SKY, CORAL = Plush.CREAM, Plush.BERRY, Plush.SKY, Plush.CORAL

return {
	-- A sheep that is a cloud, 26 long, front +z. Numbers are counted when they jump, everybody knows that.
	["plush/sheep"] = function(make)
		local Shape = make.Shape
		local sheep = Shape.puff({
			{ 0, 0, 0, 5.6 },
			{ 3.4, 1.4, 3, 3.6 },
			{ -3.4, 1.2, 3, 3.6 },
			{ 3.6, 0, -3.8, 3.8 },
			{ -3.6, 0.6, -3.8, 3.8 },
			{ 0, 3.6, -1, 4 },
		}, { detail = 3, blend = 0.7 }):Paint(Plush.WHITE)
		local head = Plush.cushion(Shape, 7.8, 8.8, 7, PINK, 2.3, 2):Move(0, 2.6, 9.6)
		for _, side in { -1, 1 } do
			for _, z in { 3, -3.6 } do
				sheep:Add(Plush.limb(Shape, { { side * 3, -3, z }, { side * 3.6, -9.4, z } }, 1.3, PINK, 5))
			end
			head:Add(Plush.cushion(Shape, 5, 2, 2.6, PINK, 2.2, 2):Turn(0, 0, -side * 16), side * 5.4, 5, 8.6)
		end
		sheep:Add(head)
		sheep:Add(Plush.pompom(Shape, 6, Plush.WHITE, 4, 2), 0, 7.8, 8.6)
		local face =
			Plush.face(Shape, head, 0, 3.4, 2.3, { mouth = "cat", drop = 0.9, nose = PINK, cheeks = PINK })
		return Plush.plain(make, sheep, face)
	end,
	-- A bunny with one ear that stands and one that does not, 15 high.
	["plush/bunny"] = function(make)
		local Shape = make.Shape
		local bunny = Plush.cushion(Shape, 7.6, 7.4, 7, PINK, 2.2, 3):Move(0, 3.6, 0)
		bunny:Add(Plush.cushion(Shape, 7.4, 6.6, 6.6, PINK, 2.2, 3), 0, 9, 0.4)
		bunny:Add(Plush.cushion(Shape, 4.8, 4.8, 2, CREAM, 2.2, 2), 0, 3.6, 2.8)
		bunny:Add(Plush.limb(Shape, { { -1.7, 11.4, 0 }, { -2.4, 15, 0 }, { -2, 18, 0.4 } }, 1.25, PINK, 6))
		bunny:Add(
			Plush.limb(
				Shape,
				{ { 1.7, 11.4, 0 }, { 3.2, 15, 0.4 }, { 6.4, 14, 1.4 }, { 7, 11.8, 1.8 } },
				1.25,
				PINK,
				6
			)
		)
		for _, side in { -1, 1 } do
			bunny:Add(Plush.limb(Shape, { { side * 3, 5.4, 1.4 }, { side * 4.6, 4, 3 } }, 1.2, PINK, 6))
			bunny:Add(Plush.cushion(Shape, 3, 2, 4.6, CREAM, 2.2, 2), side * 2.2, 0.8, 2.8)
		end
		bunny:Add(Plush.pompom(Shape, 3, Plush.WHITE, 1, 2), 0, 2.6, -3.8)
		local face = Plush.face(Shape, bunny, 0, 9.4, 1.9, { mouth = "cat", nose = BERRY, drop = 0.75 })
		return Plush.plain(make, bunny, face)
	end,
	-- An elephant made of somebody's trousers, 15 long, front +z.
	["plush/elephant"] = function(make)
		local Shape = make.Shape
		local body = Plush.cushion(Shape, 10, 9.4, 12, SKY, 2.3, 3):Move(0, 7, -2)
		body:Add(Plush.cushion(Shape, 8.6, 8.4, 7.6, SKY, 2.2, 3), 0, 10, 5)
		for _, side in { -1, 1 } do
			for _, z in { 1.8, -5.4 } do
				body:Add(
					Shape.lathe({ { 0, 0 }, { 2, 0 }, { 1.8, 5 } }, { sides = 8, colour = SKY, open = true }),
					side * 2.9,
					0,
					z
				)
			end
			body:Add(
				Plush.cushion(Shape, 7, 8, 1.6, BUTTER, 2.3, 2):Turn(0, side * 24, 0),
				side * 6.4,
				10.4,
				4
			)
		end
		body:Add(
			Plush.limb(
				Shape,
				{ { 0, 9.4, 8.4 }, { 0, 5.8, 10.8 }, { 0, 5.4, 13.4 }, { 0, 7.6, 14.6 } },
				function(t)
					return 1.7 - 0.7 * t
				end,
				SKY,
				7
			)
		)
		local face = Plush.face(Shape, body, 0, 11.6, 1.9, { apart = 1, mouth = false, cheeks = PINK })
		return Plush.done(make, body, face, { unit = 12, stitch = 0.14 })
	end,
	-- A hedgehog who is a pincushion and proud of it, 10 long, front +z.
	["plush/pincushion"] = function(make)
		local Shape = make.Shape
		local body = Plush.cushion(Shape, 9, 7.4, 10, Plush.RED, 2.3, 3):Move(0, 3.6, -0.6):Flat(0.6)
		body:Add(
			Shape.lathe(
				{ { 0, 4.4 }, { 1, 3.6 }, { 3, 0 }, { 0, 0 } },
				{ sides = 9, smooth = 1, colour = CREAM }
			)
				:Turn(90, 0, 0),
			0,
			3.2,
			3
		)
		local pin = Shape.tube(
			{ { 0, 0, 0 }, { 0, 3.4, 0 } },
			0.13,
			{ sides = 3, colour = CREAM, cap = "flat" }
		)
		for i, colour in { BUTTER, SKY, MINT } do
			local one = pin:Clone():Add(Shape.ball(1.2, 1):Paint(colour), 0, 3.6, 0):Minor()
			body:Scatter(one, 5, i + 2, {
				apart = 1.8,
				sink = 0.3,
				where = function(_, y, z, _, ny)
					return ny > -0.1 and y > 2 and z < 2.4
				end,
			})
		end
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Plush.eye(Shape, 1.4, { look = { 0, 0.3 } }):Turn(0, side * 30, 0), side * 1.5, 4.5, 4.7)
			face:Add(Plush.cushion(Shape, 2, 1.2, 2.2, CREAM, 2.2, 1), side * 2.2, 0.6, 2.6)
		end
		face:Add(Shape.ball(1.5, 2):Paint(Plush.INK), 0, 3.4, 7.4)
		return Plush.plain(make, body, face)
	end,
	-- An owl out of two socks, 11 high.
	["plush/owl"] = function(make)
		local Shape = make.Shape
		local owl = Shape.lathe(
			{ { 0, 0 }, { 3.2, 0 }, { 4.6, 2.6 }, { 4.2, 6.4 }, { 3.4, 9 }, { 0, 10 } },
			{ sides = 11, smooth = 1, colour = LILAC }
		)
		owl:Split(function(_, y)
			return y - 4.6
		end, BERRY)
		for _, side in { -1, 1 } do
			owl:Add(
				Plush.cushion(Shape, 1.6, 6, 4.2, BERRY, 2.2, 2):Turn(0, 0, side * 14),
				side * 4.5,
				4.6,
				0
			)
			owl:Add(
				Shape.lathe({ { 0, 3 }, { 1.2, 0 }, { 0, 0 } }, { sides = 5, colour = BERRY })
					:Turn(0, 0, -side * 22),
				side * 2.4,
				8.8,
				0
			)
			owl:Add(Plush.cushion(Shape, 1.9, 1, 2.2, BUTTER, 2.2, 1), side * 1.6, 0.2, 3.2)
		end
		local face =
			Plush.face(Shape, owl, 0, 7, 3.4, { apart = 0.56, mouth = false, cheeks = false, pupil = 0.55 })
		face:Add(
			Shape.lathe({ { 0, 1.4 }, { 0.8, 0 }, { 0, 0 } }, { sides = 5, colour = BUTTER }):Turn(130, 0, 0),
			0,
			6.2,
			4.1
		)
		return Plush.done(make, owl, face, { unit = 9, stitch = 0.1 })
	end,
	-- A caterpillar of six pompoms, 26 long, front +z, always in a wave.
	["plush/caterpillar"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		local tones = { MINT, BUTTER, CORAL, PINK, LILAC, SKY }
		for i = 1, 6 do
			out:Add(
				Plush.pompom(Shape, 7.4 - i * 0.5, tones[i], i, if i == 1 then 3 else 2),
				0,
				3.4 + 1.8 * math.sin(i * 1.3),
				9 - i * 4.4
			)
		end
		for _, side in { -1, 1 } do
			out:Add(Plush.thread(Shape, { { side * 1.4, 8, 5 }, { side * 2.4, 11.4, 6 } }, 0.3, Plush.INK))
			out:Add(Plush.pompom(Shape, 1.7, BERRY, 1, 1), side * 2.4, 11.6, 6)
		end
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(
				Plush.eye(Shape, 2.1, { look = { -side * 0.2, 0.1 } }):Turn(-8, side * 16, 0),
				side * 1.5,
				6.3,
				7.7
			)
		end
		face:Add(
			Plush.thread(
				Shape,
				{ { -1.1, 4.7, 8.1 }, { 0, 4.1, 8.4 }, { 1.1, 4.7, 8.1 } },
				0.17,
				Plush.INK,
				2
			)
		)
		return Plush.plain(make, out, face)
	end,
	-- A whale that was a sock, 48 long: its cuff is its tail, a darned heel, front +z.
	["plush/whale"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local whale = Shape.tube(
				{ { 0, 6, -25 }, { 0, 0.6, -15 }, { 0, -2, 0 }, { 0, 0, 13 } },
				function(t)
					return 4 + 9.4 * math.sin(math.min(1, t * 1.12) * math.pi * 0.6)
				end,
				{ sides = 13, smooth = 2, cap = "round", colour = 0x5FA4E6, soft = 180 }
			)
			whale:Split(function(_, y, z)
				return -y - 4.4 + z * 0.12
			end, CREAM)
			whale:Split(function(_, _, z)
				return -z - 20
			end, BUTTER)
			for _, side in { -1, 1 } do
				whale:Add(
					Plush.cushion(Shape, 15, 3.4, 9, BUTTER, 2.2, 3):Turn(0, side * 24, side * 10),
					side * 7.4,
					8.4,
					-28
				)
				whale:Add(
					Plush.cushion(Shape, 14, 3.2, 8, 0x5FA4E6, 2.2, 3):Turn(0, side * 30, -side * 24),
					side * 15.4,
					-6,
					4
				)
			end
			local pieces = Plush.craft(make, whale, {
				unit = 34,
				stitch = 0.1,
				fine = 0.9,
				seams = {
					function(x, y, z)
						return if z < 4 and y > 0 then x else 40
					end,
				},
			})
			local body = pieces[1].shape
			make.Craft.Faces.put(body, {
				y = 3,
				size = 8.4,
				apart = 0.86,
				sides = 14,
				mouth = "laugh",
				wide = 0.8,
				drop = 0.86,
				iris = 0xE0568A,
				lid = 0,
				angle = -0.4,
				lash = 0x3F7FC4,
				cheeks = false,
				look = { 0, 0.1 },
			})
			-- What it blows out is thread.
			for i = -1, 1 do
				body:Add(
					Plush.thread(
						Shape,
						{ { 0, 11, 2 }, { i * 2, 19, 2 }, { i * 6, 20, 2 }, { i * 8, 15, 2 } },
						0.6,
						Plush.WHITE,
						3
					)
				)
			end
			return pieces
		end,
	},
	-- A mouse with a thimble for a hat and a pin for a sword, 11 high.
	["plush/mouse"] = function(make)
		local Shape = make.Shape
		local mouse = Plush.cushion(Shape, 5.6, 6, 5, LILAC, 2.2, 3):Move(0, 3, 0)
		mouse:Add(Plush.cushion(Shape, 5.4, 4.8, 5, LILAC, 2.2, 3), 0, 7.4, 0.4)
		for _, side in { -1, 1 } do
			mouse:Add(Plush.dome(Shape, 4, 4, 0.8, PINK, 9), side * 3, 9.6, 0.2)
			mouse:Add(Plush.dome(Shape, 4.6, 4.6, 0.8, LILAC, 9):Turn(0, 180, 0), side * 3, 9.6, 0.3)
			mouse:Add(Plush.limb(Shape, { { side * 2.2, 4.4, 1 }, { side * 4, 4, 2.4 } }, 0.7, LILAC, 5))
		end
		mouse:Add(
			Shape.lathe({ { 2.1, 0 }, { 2, 0.6 }, { 1.5, 2.6 }, { 0, 3.2 } }, { sides = 9, colour = BUTTER }),
			0,
			9.4,
			0
		)
		mouse:Add(
			Shape.lathe({ { 0, -3 }, { 0.32, -1 }, { 0.32, 8 }, { 0, 8 } }, { sides = 5, colour = SKY }),
			4.4,
			4,
			2.7
		)
		mouse:Add(Shape.ball(1.5, 1):Paint(BERRY), 4.4, 12, 2.7)
		mouse:Add(Plush.limb(Shape, { { 0, 1.4, -2 }, { 3, 0.8, -5 }, { 1, 1.4, -7.4 } }, 0.4, PINK, 4))
		local face = Plush.face(Shape, mouse, 0, 7.8, 1.5, { mouth = "smile", nose = BERRY, drop = 0.9 })
		return Plush.plain(make, mouse, face)
	end,
	-- A duck on a string with two buttons as wheels, 13 long, front +z.
	["plush/duck"] = function(make)
		local Shape = make.Shape
		local duck = Plush.cushion(Shape, 7, 6, 10, BUTTER, 2.2, 3):Move(0, 5, -1)
		duck:Add(Plush.cushion(Shape, 5.4, 5.4, 5.4, BUTTER, 2.1, 3), 0, 9.6, 2.6)
		duck:Add(Plush.cushion(Shape, 3.4, 1.3, 3.4, CORAL, 2.3, 2), 0, 9, 5.6)
		for _, side in { -1, 1 } do
			duck:Add(Plush.cushion(Shape, 1.4, 3, 5, CREAM, 2.2, 2), side * 3.6, 5.4, -1.4)
			for _, z in { 2, -4 } do
				duck:Add(Plush.button(Shape, 4, BERRY, false):Turn(0, side * 90, 0), side * 3.2, 2, z)
			end
		end
		local face = Plush.face(Shape, duck, 0, 10.6, 1.4, { apart = 0.95, mouth = false, cheeks = CORAL })
		return Plush.plain(make, duck, face)
	end,
}
