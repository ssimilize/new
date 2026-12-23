-- The big things on the way. Their middle, where they turn or open, is the origin; they look along +z.
local Tin = require(script.Parent.Parent.Tin)

return {
	-- The big wheel without its cabins (those are foil/head_*): rim 88, six spokes, the gaps between them 54 wide on the way.
	["foil/wheel"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local wheel, lamps = Shape.new(), {}
			for i, z in { -5, 5 } do
				wheel:Add(
					Shape.tube(
						Tin.ring(30, function()
							return 88, z
						end),
						1.5,
						{ closed = true, sides = 4, colour = if i == 1 then Tin.VIOLET else Tin.PINK }
					)
				)
			end
			for i = 0, 5 do
				local a = i / 6 * 2 * math.pi
				local x, y = math.cos(a), math.sin(a)
				for side = -1, 1, 2 do
					wheel:Add(
						Shape.tube(
							{ { x * 10, y * 10, side * 6 }, { x * 88, y * 88, side * 5 } },
							1.7,
							{ sides = 5, cap = "flat", colour = if side > 0 then Tin.GOLD else Tin.SILVER }
						)
					)
				end
				for k = 2, 5, 1.5 do
					table.insert(lamps, { x * k * 15.5, y * k * 15.5, 8 })
				end
			end
			for i = 0, 17 do
				local a = i / 18 * 2 * math.pi
				table.insert(lamps, { math.cos(a) * 88, math.sin(a) * 88, 7 })
			end
			-- The hub: a star that enjoys all this.
			local hub =
				Shape.slab(Shape.Outline.star(8, 21, 14), 4, { puff = 5, rings = 1, colour = Tin.GOLD })
			local face = Tin.face(Shape, hub, { y = 2.6, apart = 5, size = 5.4, mouth = "laugh", low = 5.6 })
			wheel:Add(hub, 0, 0, 3)
			return Tin.with(
				make,
				Tin.sheen(make, wheel, { soft = 60 }),
				face:Move(0, 0, 3),
				Tin.lamps(Shape, lamps, 4, { Tin.WARM, 0xFF8AD0, 0x9DF1FF })
			)
		end,
	},

	-- 32 studs of a roller coaster: two rails, three sleepers, a spine with lamps. Along z, rails up.
	["foil/rail"] = function(make)
		local Shape = make.Shape
		local rail, lamps = Shape.new(), {}
		for side = -1, 1, 2 do
			rail:Add(
				Shape.tube(
					{ { side * 2.6, 0, -16.5 }, { side * 2.6, 0, 16.5 } },
					0.55,
					{ sides = 5, colour = Tin.CYAN, cap = "flat" }
				)
			)
		end
		rail:Add(
			Shape.tube(
				{ { 0, -2.6, -16.5 }, { 0, -2.6, 16.5 } },
				0.95,
				{ sides = 5, colour = Tin.PINK, cap = "flat" }
			)
		)
		for i = 0, 3 do
			local z = i * 8 - 12
			rail:Add(
				Shape.tube(
					{ { -2.6, 0, z }, { 0, -2.6, z }, { 2.6, 0, z } },
					0.4,
					{ sides = 4, colour = Tin.SILVER }
				)
			)
			lamps[i + 1] = { 0, -3.7, z }
		end
		return Tin.with(make, Tin.sheen(make, rail), nil, Tin.lamps(Shape, lamps, 1.3, { Tin.WARM }))
	end,

	-- A car of the train, 11 long: somebody in it has both arms up and screams. colour comes from Put.
	["foil/car"] = function(make)
		local Shape = make.Shape
		local car = Shape.box(Vector3.new(7.4, 4.4, 10), { round = 1.6, steps = 2, colour = 0xFFFFFF })
			:Move(0, 2.4, 0)
		car:Split(function(_, y)
			return 0.7 - math.abs(y - 2.6)
		end, 0xB8AEE0)
		local top = Shape.ball(Vector3.new(7.4, 7, 6.8), 3):Paint(0xFFFFFF)
		local face = Tin.face(
			Shape,
			top,
			{ y = 1, apart = 1.6, size = 2, mood = "wide", mouth = "laugh", low = 1.7, lash = false }
		)
		for side = -1, 1, 2 do
			-- Round ears, short fat arms up in the air.
			top:Add(Shape.ball(Vector3.new(2.8, 3, 1.6), 2):Paint(0xFFFFFF), side * 2.5, 3.2, -0.4)
			car:Add(
				Shape.tube(
					{ { side * 2.8, 4.8, 0 }, { side * 5, 7.4, -0.4 }, { side * 5.4, 11, -0.6 } },
					function(t)
						return 0.9 + 0.35 * t
					end,
					{ sides = 6, smooth = 1, colour = 0xFFFFFF }
				)
			)
		end
		car:Add(top, 0, 7.8, 0)
		return Tin.with(make, Tin.sheen(make, car, { soft = 60 }), face:Move(0, 7.8, 0))
	end,

	-- Half of the mirror ball, 92 across, a shell towards +x: mirrors outside, a dance hall inside.
	["foil/ball"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local shell, inside, lamps = Shape.new(), Shape.new(), {}
			local tones = { 0xF7FBFF, 0xC9D6F2, 0xFFFFFF, 0xFFC4E4, 0xA9EFFF, 0xDDE6FA, 0xFFE9A8 }
			local function spot(into, r: number, u: number, v: number): number
				-- u: around the x axis, v: from the edge (0) to the pole (1).
				local a, b = u * 2 * math.pi, v * math.pi / 2 * 0.985
				return into:Vertex(
					math.sin(b) * r,
					math.sin(a) * math.cos(b) * r,
					math.cos(a) * math.cos(b) * r
				)
			end
			local around, rings = 22, 6
			for j = 0, rings - 1 do
				for i = 0, around - 1 do
					local u1, u2, v1, v2 = i / around, (i + 0.93) / around, j / rings, (j + 0.92) / rings
					local tone = tones[(i * 5 + j * 3 + i // 4) % #tones + 1]
					local a, b, c, d =
						spot(shell, 46, u1, v1),
						spot(shell, 46, u2, v1),
						spot(shell, 46, u2, v2),
						spot(shell, 46, u1, v2)
					shell:Quad(a, d, c, b, Shape.Colour.of(tone), 0, 0)
				end
			end
			-- Between the mirrors dark, and inside a warm room.
			for skin = 1, 2 do
				local r = if skin == 1 then 45.4 else 43.5
				for j = 0, 4 do
					for i = 0, 15 do
						local a, b = spot(inside, r, i / 16, j / 5), spot(inside, r, (i + 1) / 16, j / 5)
						local c, d =
							spot(inside, r, (i + 1) / 16, (j + 1) / 5), spot(inside, r, i / 16, (j + 1) / 5)
						if skin == 1 then
							inside:Quad(a, d, c, b, Shape.Colour.of(0x2A1466), 0, 0)
						else
							inside:Quad(
								a,
								b,
								c,
								d,
								Shape.Colour.of(if (i // 2 + j) % 2 == 0 then 0xFF5FB4 else 0x7A35E8),
								0,
								0
							)
						end
					end
				end
			end
			for i = 0, 15 do
				local a = i / 16 * 2 * math.pi
				lamps[i + 1] = { 0.8, math.sin(a) * 44.6, math.cos(a) * 44.6 }
			end
			return {
				make.Craft.piece(shell:Soft(0):Plain("ball"), "Foil", { reflectance = 0.35 }),
				make.Craft.piece(inside:Soft(40), "SmoothPlastic"),
				make.Craft.piece(
					Tin.lamps(Shape, lamps, 3.4, { Tin.WARM, 0xFF8AD0, 0x9DF1FF }),
					"Neon",
					{ light = true }
				),
			}
		end,
	},

	-- A beam of light, 160 long, from the origin along +z. Only light: one flies through it.
	["foil/beam"] = function(make)
		local Shape = make.Shape
		local beam = Shape.lathe(
			{ { 1, 0 }, { 6, 80 }, { 11, 160 } },
			{ sides = 8, colour = 0xFFFFFF, open = true }
		)
			:Turn(90, 0, 0)
		return { make.Craft.piece(beam:Soft(180), "Neon", { light = true, transparency = 0.78 }) }
	end,

	-- The star of the parade: a hippo that sings opera. Upper half; 60 long, its mouth looks along +z, jaw turns at 0, 12, 4.
	["foil/diva"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local diva = Shape.ball(Vector3.new(38, 30, 44), 4):Paint(Tin.VIOLET):Move(0, 14, -16)
			local snout = Shape.ball(Vector3.new(27, 16, 28), 3):Paint(0xC79BFF):Move(0, 21, 12)
			diva:Add(snout)
			local face = Tin.face(Shape, diva, { y = 32, apart = 0, size = 0.1, cheek = false, lash = false })
			face = Shape.new()
			for side = -1, 1, 2 do
				local bump = Shape.ball(Vector3.new(13, 15, 9), 2):Paint(Tin.VIOLET)
				diva:Add(bump, side * 8, 31, 0)
				face:Add(Tin.eye(Shape, 10, side, {}), side * 8, 32, 5.4)
				face:Add(Tin.disc(Shape, 3, 2.2, Tin.INK, 8):Turn(-46, 0, 0), side * 5, 28, 21.4)
				face:Add(Tin.disc(Shape, 6, 3.6, 0xFF7FB6, 8):Turn(-10, side * 40, 0), side * 11.6, 23.4, 20)
				diva:Add(Shape.ball(Vector3.new(6, 7, 3), 2):Paint(0xFF9ACB), side * 13, 31, -8)
				-- Two teeth, one of them of gold.
				diva:Add(
					Shape.box(
						Vector3.new(4, 5, 3),
						{ round = 0.8, steps = 1, colour = if side > 0 then Tin.GOLD else 0xFFFFFF }
					),
					side * 6,
					12.6,
					21
				)
			end
			-- A tiara, a string of pearls as big as footballs.
			diva:Add(
				Shape.slab(Shape.Outline.star(5, 7, 3.4), 0.8, { puff = 1.4, rings = 1, colour = Tin.GOLD }),
				0,
				36,
				-4
			)
			local lamps = {}
			for i = 0, 14 do
				local a = (i / 14 * 1.24 + 0.88) * math.pi
				lamps[i + 1] = { math.cos(a) * 18.4, 14 + math.sin(a) * 14, -4 }
			end
			-- The wagon: a drum with a skirt.
			diva:Add(
				Shape.lathe(
					{ { 0, 2 }, { 24, 2 }, { 27, -2 }, { 25, -8 }, { 10, -13 }, { 0, -13 } },
					{ sides = 20, smooth = 1, colour = Tin.PINK }
				):Split(function(x, _, z)
					return math.sin(math.atan2(z, x) * 10)
				end, Tin.SILVER),
				0,
				-1,
				-14
			)
			return Tin.with(
				make,
				Tin.sheen(make, diva, { soft = 70 }),
				face,
				Tin.lamps(Shape, lamps, 3, { Tin.WARM })
			)
		end,
	},
	["foil/diva_jaw"] = function(make)
		local Shape = make.Shape
		local jaw = Shape.ball(Vector3.new(24, 9, 24), 3):Paint(0xC79BFF):Move(0, -3, 9)
		jaw:Split(function(x, _, z, _, ny)
			return if ny > 0.2 then 1 - (x / 9.6) ^ 2 - ((z - 9) / 10) ^ 2 else -1
		end, 0xE02F72)
		jaw:Add(Shape.ball(Vector3.new(10, 4, 14), 2):Paint(0xFF7FA8), 0, 1, 8)
		for side = -1, 1, 2 do
			jaw:Add(
				Shape.box(Vector3.new(3.4, 4.6, 3), { round = 0.8, steps = 1, colour = 0xFFFFFF }),
				side * 7,
				2,
				16
			)
		end
		return Tin.sheen(make, jaw, { soft = 70 })
	end,

	-- The cannon of the human cannonball, who has found other work. Barrel along +z, turns at the origin, 44 long.
	["foil/cannon"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local gun = Shape.lathe({
				{ 0, -15 },
				{ 7, -14 },
				{ 10.5, -7 },
				{ 9, 6 },
				{ 8, 20 },
				{ 10.5, 23 },
				{ 10.5, 27 },
				{ 7.6, 27 },
				{ 7, 10 },
				{ 0, 10 },
			}, { sides = 18, colour = Tin.CYAN, soft = 50 }):Turn(90, 0, 0)
			gun:Split(function(_, _, z)
				return math.sin(z * 0.55)
			end, Tin.SILVER)
			gun:Paint(Tin.INK, function(x, y, z)
				return x * x + y * y < 50 and z > 9 and z < 26
			end)
			local face = Shape.new()
			for side = -1, 1, 2 do
				gun:Add(Shape.ball(8, 2):Paint(Tin.CYAN), side * 5, 9, 10)
				face:Add(Tin.eye(Shape, 5, side, { mood = "wide" }), side * 5, 9.6, 14.2)
				local wheel = Shape.slab(
					Shape.Outline.star(8, 13, 9.6),
					2,
					{ colour = Tin.GOLD, puff = 0.8, rings = 1 }
				):Turn(0, 90, 0)
				gun:Add(wheel, side * 12, -7, -3)
			end
			gun:Add(
				Shape.tube(
					{ { 0, 6, -12 }, { 0, 12, -15 }, { 2, 15, -20 } },
					0.6,
					{ sides = 5, smooth = 1, colour = Tin.ORANGE }
				)
			)
			return Tin.with(
				make,
				Tin.sheen(make, gun, { soft = 50 }),
				face,
				Tin.lamps(Shape, { { 2, 15.4, -20.6 } }, 3.4, { Tin.WARM })
			)
		end,
	},
}
