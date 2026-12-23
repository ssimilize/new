-- The big things on the way. Their middle, where they turn or open, is the origin; they look along +z.
local Tin = require(script.Parent.Parent.Tin)

return {
	-- The big wheel without its cabins (those are foil/head_*): rim 88, six spokes, the gaps between them 54 wide on the way.
	-- All of it is one long balloon, bent: round everywhere.
	["foil/wheel"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local wheel, lamps = Shape.new(), {}
			for i, z in { -5, 5 } do
				wheel:Add(Shape.tube(
					Tin.ring(26, function()
						return 88, z
					end),
					2.6,
					{
						closed = true,
						sides = 6,
						colour = if i == 1 then Tin.BLUE else Tin.GOLD,
						soft = 180,
					}
				))
			end
			for i = 0, 5 do
				local a = i / 6 * 2 * math.pi
				local x, y = math.cos(a), math.sin(a)
				for side = -1, 1, 2 do
					wheel:Add(
						Tin.sausage(
							Shape,
							{ x * 12, y * 12, side * 6 },
							{ x * 87, y * 87, side * 5 },
							2.7,
							if side > 0 then Tin.CREAM else Tin.BLUE,
							{ sides = 5, smooth = 1 }
						)
					)
				end
			end
			for i = 0, 11 do
				local a = (i + 0.5) / 12 * 2 * math.pi
				table.insert(lamps, { math.cos(a) * 88, math.sin(a) * 88, 8 })
			end
			-- The hub: a star that enjoys all this.
			wheel:Add(
				Shape.slab(Shape.Outline.star(6, 23, 16, 0.6), 3, { puff = 7, rings = 2, colour = Tin.PINK }),
				0,
				0,
				4
			)
			local pieces = Tin.sheen(make, wheel, { soft = 80 })
			make.Craft.Faces.put(pieces[1].shape, {
				y = 3.4,
				size = 9,
				apart = 0.66,
				sides = 14,
				mouth = "laugh",
				wide = 1.1,
				drop = 0.9,
				iris = 0x3F6BE8,
				cheeks = 0xFFA6D0,
			})
			return Tin.with(make, pieces, nil, Tin.lamps(Shape, lamps, 4.4, { Tin.WARM }))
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
					{ sides = 5, colour = Tin.SKY, cap = "flat" }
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
		end, 0xC9D2F4)
		local top = Shape.ball(Vector3.new(7.4, 7, 6.8), 3):Paint(0xFFFFFF)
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
		local pieces = Tin.sheen(make, car, { soft = 60 })
		make.Craft.Faces.put(pieces[1].shape, {
			y = 8.8,
			size = 2.7,
			apart = 0.64,
			sides = 12,
			mouth = "laugh",
			wide = 1.2,
			drop = 0.85,
			iris = 0x3F6BE8,
		})
		return pieces
	end,

	-- Half of the mirror ball, 92 across, a shell towards +x: mirrors outside, a dance hall inside.
	["foil/ball"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local shell, inside, lamps = Shape.new(), Shape.new(), {}
			local tones = { 0xF7FBFF, 0xC9D6F2, 0xFFFFFF, 0xA9C6FF, 0xDDE6FA, 0xFFE9A8 }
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
			-- Between the mirrors dark. Inside it is blown up as well: twelve fat gold ribs that meet at the pole.
			local ribs, sides, steps = 12, 48, 5
			for i = 0, 21 do
				for j = 0, 2 do
					local u, w = i / 22, (i + 1) / 22
					inside:Quad(
						spot(inside, 45.6, u, j / 3),
						spot(inside, 45.6, u, (j + 1) / 3),
						spot(inside, 45.6, w, (j + 1) / 3),
						spot(inside, 45.6, w, j / 3),
						Shape.Colour.of(0x1B2566),
						-1,
						0
					)
				end
			end
			local lit, deep, seam =
				Shape.Colour.of(0xFFE08A), Shape.Colour.of(0xFFB02E), Shape.Colour.of(0xE8842A)
			local grid = {}
			for j = 0, steps do
				grid[j] = {}
				for i = 0, sides - 1 do
					local fat = math.abs(math.sin(i / sides * ribs * math.pi)) ^ 0.7
					grid[j][i] = spot(
						inside,
						44.4 - (if j == 0 then 0 else 4.2) * fat * (1 - 0.75 * (j / steps) ^ 3),
						i / sides,
						j / steps
					)
				end
			end
			for j = 0, steps - 1 do
				for i = 0, sides - 1 do
					local k = (i + 1) % sides
					local fat = math.abs(math.sin((i + 0.5) / sides * ribs * math.pi))
					local tone = Shape.Colour.mix(lit, deep, j / (steps - 1))
					inside:Quad(
						grid[j][i],
						grid[j][k],
						grid[j + 1][k],
						grid[j + 1][i],
						Shape.Colour.mix(seam, tone, math.clamp(fat * 1.5 - 0.1, 0, 1)),
						-1,
						0
					)
				end
			end
			inside:Add(Shape.tube(
				Tin.ring(28, function()
					return 45
				end),
				2.4,
				{ closed = true, sides = 6, colour = Tin.CREAM, soft = 180 }
			):Turn(0, 90, 0))
			for i = 0, 7 do
				local a = i / 8 * 2 * math.pi
				lamps[i + 1] = { 0.8, math.sin(a) * 46.6, math.cos(a) * 46.6 }
			end
			return {
				make.Craft.piece(shell:Soft(0):Plain("ball"), "Foil", { reflectance = 0.35 }),
				make.Craft.piece(inside:Soft(180):Plain("ball"), "Foil", { reflectance = 0.1, grain = 2.8 }),
				make.Craft.piece(Tin.lamps(Shape, lamps, 3.4, { Tin.WARM }), "Neon", { light = true }),
			}
		end,
	},

	-- The star of the parade: a hippo that sings opera. Upper half; 60 long, its mouth looks along +z, jaw turns at 0, 12, 4.
	["foil/diva"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local diva = Shape.ball(Vector3.new(40, 32, 44), 4):Paint(Tin.PINK):Move(0, 15, -16)
			diva:Add(Shape.ball(Vector3.new(29, 16, 26), 4):Paint(0xFFB3D9):Move(0, 18.4, 11))
			diva:Add(Shape.ball(Vector3.new(16, 18, 16), 2):Paint(Tin.PINK), 0, 32, 5)
			for side = -1, 1, 2 do
				-- Eyes sit on two hills, nostrils on two smaller ones.
				diva:Add(Shape.ball(Vector3.new(18, 20, 16), 3):Paint(Tin.PINK), side * 9, 36, 8)
				diva:Add(Shape.ball(Vector3.new(6, 5, 5), 2):Paint(0xFFC6E2), side * 6, 24.6, 20)
				diva:Add(Shape.ball(Vector3.new(2.6, 2, 2), 1):Soft(180):Paint(0x8A2F6A), side * 6, 25, 22)
				diva:Add(Shape.ball(Vector3.new(8, 9, 4), 2):Paint(0xFFB3D9), side * 15, 32, -6)
				-- Two teeth, one of them of gold.
				diva:Add(
					Shape.box(
						Vector3.new(4.4, 5.4, 3.6),
						{ round = 1.4, steps = 2, colour = if side > 0 then Tin.GOLD else 0xFFFFFF }
					),
					side * 6,
					12.8,
					21
				)
			end
			-- A tiara, a string of pearls as big as footballs.
			diva:Add(
				Shape.slab(
					Shape.Outline.star(5, 10, 5, 0.6),
					0.6,
					{ puff = 2.4, rings = 1, colour = Tin.GOLD }
				),
				0,
				52,
				2
			)
			local lamps = {}
			for i = 0, 10 do
				local a = (i / 10 * 1.24 + 0.88) * math.pi
				lamps[i + 1] = { math.cos(a) * 19.4, 15 + math.sin(a) * 15, -4 }
			end
			-- The wagon: a drum with a skirt.
			diva:Add(
				Shape.lathe(
					{ { 0, 2 }, { 24, 2 }, { 27, -2 }, { 25, -8 }, { 10, -13 }, { 0, -13 } },
					{ sides = 24, smooth = 1, colour = Tin.CREAM }
				):Split(function(x, _, z)
					return math.sin(math.atan2(z, x) * 6)
				end, Tin.GOLD),
				0,
				-1,
				-14
			)
			local pieces = make.Craft.foil(diva, {
				unit = 45,
				fine = 0.5,
				seam = false,
				wrinkles = 0,
				gloss = 2,
				seed = 11,
				grain = 2.6,
				sky = 0xFFEAF6,
				deep = 0x7A2A9C,
				face = {
					cute = true,
					cell = 0.8,
					sides = 16,
					y = 37.4,
					size = 13.4,
					apart = 0.68,
					sink = 0.26,
					lid = 0.24,
					mouth = false,
					iris = 0x35B7C9,
					skin = Tin.PINK,
				},
			})
			return Tin.with(make, pieces, nil, Tin.lamps(Shape, lamps, 3.4, { Tin.CREAM }))
		end,
	},
	["foil/diva_jaw"] = function(make)
		local Shape = make.Shape
		local jaw = Shape.ball(Vector3.new(24, 9, 24), 3):Paint(0xFFB3D9):Move(0, -3, 9)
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
			}, { sides = 18, smooth = 1, colour = Tin.GOLD, soft = 60 }):Turn(90, 0, 0)
			gun:Split(function(_, _, z)
				return math.sin(z * 0.36)
			end, Tin.CREAM)
			gun:Paint(Tin.INK, function(x, y, z)
				return x * x + y * y < 50 and z > 9 and z < 26
			end)
			for side = -1, 1, 2 do
				gun:Add(Shape.ball(Vector3.new(11, 11, 10), 3):Paint(Tin.GOLD), side * 5.4, 10, 9)
				local wheel = Shape.slab(
					Shape.Outline.circle(20, 14),
					1.6,
					{ colour = Tin.PINK, puff = 2.2, rings = 2 }
				)
				wheel:Add(
					Shape.slab(
						Shape.Outline.star(5, 7.4, 4.2, 0.6),
						4.6,
						{ colour = Tin.CREAM, puff = 1, rings = 1 }
					)
				)
				wheel:Turn(0, 90, 0)
				gun:Add(wheel, side * 12, -7, -3)
			end
			gun:Add(
				Shape.tube(
					{ { 0, 6, -12 }, { 0, 12, -15 }, { 2, 15, -20 } },
					0.6,
					{ sides = 5, smooth = 1, colour = Tin.ORANGE }
				)
			)
			local eyes = {
				cute = true,
				cell = 0.95,
				sides = 14,
				y = 11,
				size = 8.4,
				apart = 0.66,
				sink = 0.3,
				mouth = false,
				iris = 0x3F6BE8,
				skin = Tin.GOLD,
				look = { 0, 0.3 },
			}
			local face = make.Craft.Faces.carve(gun, eyes)
			local pieces = Tin.sheen(make, gun, { soft = 60 })
			face.finish(pieces[1].shape)
			return Tin.with(make, pieces, nil, Tin.lamps(Shape, { { 2, 15.4, -20.6 } }, 3.4, { Tin.WARM }))
		end,
	},
}
