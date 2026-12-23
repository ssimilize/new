-- The ground of the Moon: floor tiles, islands, lamps, crystals, the flag.
local Stone = require(script.Parent.Parent.Stone)

-- One tile of the floor, 150 across. What one sees of it for three seconds is its underside: a biscuit, baked too long
-- in the middle, with a thumbprint, chocolate and a light in every hole. On top it is the Moon as everybody knows it.
local function tile(make: any, hole: boolean): any
	local Shape = make.Shape
	local rim, deep = 76, 15
	local disc
	if hole then
		-- A bite went through: the edge of the hole is a row of teeth.
		disc = Shape.lathe({
			{ 22, 0 },
			{ 44, 2 },
			{ 66, 1 },
			{ rim, -5 },
			{ 70, -13 },
			{ 44, -deep },
			{ 24, -deep + 1 },
		}, {
			sides = 30,
			smooth = 1,
			open = true,
			colour = 0xC8CCE0,
			wave = function(a, t)
				local bite = math.max(0, 1 - math.abs(t - 0) * 3) + math.max(0, t * 3 - 2)
				return 1 + 0.04 * math.sin(a * 5) + 0.12 * bite * math.abs(math.sin(a * 5))
			end,
		})
		disc:Add(Shape.lathe({ { 23, -deep + 1 }, { 24.5, -7 }, { 22, 0 } }, {
			sides = 30,
			colour = 0xFFE2A0,
			open = true,
			wave = function(a)
				return 1 + 0.04 * math.sin(a * 5) + 0.12 * math.abs(math.sin(a * 5))
			end,
		}))
	else
		disc = Shape.lathe({
			{ 0, 1 },
			{ 40, 2.4 },
			{ 66, 1 },
			{ rim, -5 },
			{ 70, -13 },
			{ 40, -deep - 2 },
			{ 0, -deep - 1 },
		}, {
			sides = 26,
			smooth = 1,
			colour = 0xC8CCE0,
			wave = function(a)
				return 1 + 0.05 * math.sin(a * 5) + 0.03 * math.sin(a * 9 + 1)
			end,
		})
	end
	local pieces = make.Craft.moon(disc, {
		unit = 70,
		craters = 0,
		crater = 0.13,
		crystals = 0,
		veins = false,
		seed = if hole then 4 else 8,
		fine = 0.26,
		glow = Stone.BLUE,
	})
	local body = pieces[1].shape
	body:Paint(function(x, _, z)
		local r = math.sqrt(x * x + z * z) / rim
		return Shape.Colour.mix(0xF3B45E, 0xB9692F, math.clamp((r - 0.45) * 1.8, 0, 1))
	end, function(_, y, _, _, ny)
		return ny < -0.25 or y < -9
	end)
	if not hole then
		-- The face in the moon, 90 wide: only who dives home sees it.
		local function lie(shape: any, x: number, z: number, y: number?)
			body:Add(shape:Turn(-90, 0, 0):Minor(), x, y or 2.9, z)
		end
		for _, side in { -1, 1 } do
			lie(Stone.disc(Shape, 25, 29, 0xF3F5FF, 14), side * 22, -14)
			lie(Stone.disc(Shape, 20, 24, 0x7C86C2, 14), side * 22 + 0.6, -13.4, 3.2)
			lie(Stone.disc(Shape, 15, 9, 0xF0B9D2, 10), side * 38, 8, 2.6)
		end
		lie(
			Stone.line(Shape, { { -14, 5 }, { -8, -1 }, { 0, -3 }, { 8, -1 }, { 14, 5 } }, 1.7, 0x7C86C2),
			0,
			16
		)
		lie(Stone.disc(Shape, 9, 8, 0xA9B1DE, 9), -8, -44, 2.4)
		lie(Stone.disc(Shape, 13, 11, 0xA9B1DE, 9), 12, 42, 2.4)
	end
	local light = Shape.new()
	for i = 1, 12 do
		local a = i * 2.4
		local r = 26 + 9.8 * (i % 5)
		local x, z = math.cos(a) * r, math.sin(a) * r
		if i % 3 == 0 then
			light:Add(Shape.ball(Vector3.new(6, 3.4, 6), 1):Paint(0xFFE08A), x, -deep - 0.6, z)
		else
			body:Add(
				Shape.ball(Vector3.new(9.5, 6, 8.5), 2):Paint(0x5A3040):Shade():Turn(0, i * 50, 0),
				x,
				-deep - 0.2,
				z
			)
		end
	end
	return Stone.join(make, pieces, nil, light)
end

return {
	["moon/tile"] = {
		landmark = true,
		make = function(make)
			return tile(make, false)
		end,
	},
	["moon/tile_bite"] = {
		landmark = true,
		make = function(make)
			return tile(make, true)
		end,
	},

	-- An island, 40 across, with one big crater that has a floor of light, its foot a bunch of long stones.
	["moon/isle_crater"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local isle = Shape.lathe({
				{ 0, -2.2 },
				{ 8.4, -2 },
				{ 10.8, 2.2 },
				{ 13.4, 2.4 },
				{ 17, 0 },
				{ 20, -2.6 },
				{ 17.4, -7.4 },
				{ 9, -11 },
				{ 0, -12 },
			}, {
				sides = 16,
				colour = 0xC8CCE0,
				wave = function(a, t)
					return 1 + 0.07 * math.sin(a * 3 + 1) * t + 0.03 * math.sin(a * 7)
				end,
			})
			isle:Paint(0x7C86C2, function(_, y)
				return y < -3.4
			end)
			for i, at in
				{ { 0, 0, 15, 5 }, { 7, 3, 10, 4 }, { -7, 4, 9, 3.8 }, { 2, -8, 8, 3.6 }, { -4, -7, 6, 3 } }
			do
				isle:Add(
					Shape.lathe(
						{ { 0, 0 }, { at[4], 0 }, { at[4] * 0.8, -at[3] * 0.5 }, { 0, -at[3] } },
						{ sides = 6, soft = 0, colour = if i % 2 == 0 then 0x6871B4 else 0x7C86C2 }
					),
					at[1],
					-8.5,
					at[2]
				)
			end
			local pieces = make.Craft.moon(isle, {
				unit = 26,
				craters = 3,
				crater = 0.1,
				crystals = 2,
				seed = 5,
				fine = 0.36,
				glow = Stone.BLUE,
			})
			local floor = Shape.lathe(
				{ { 0, 0.3 }, { 8.6, 0 }, { 8, -0.6 } },
				{ sides = 14, colour = 0x74C2FF }
			)
			return Stone.join(make, pieces, nil, floor:Move(0, -1.6, 0))
		end,
	},

	-- A splinter of moon, 30 across and 46 deep, with a crack full of light. Seen from below it is a tooth, a tear, a kite.
	["moon/isle_shard"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local shard = Shape.lathe({
				{ 0, 1.4 },
				{ 9, 1 },
				{ 14.6, -1.4 },
				{ 15.6, -6 },
				{ 11, -15 },
				{ 6.6, -29 },
				{ 0, -45 },
			}, {
				sides = 9,
				soft = 0,
				colour = 0xC8CCE0,
				wave = function(a, t)
					return 1 + 0.1 * math.sin(a * 2 + 1 + t) + 0.05 * math.sin(a * 5)
				end,
				shift = function(t)
					return 5 * t * t, -3 * t * t
				end,
			})
			shard:Paint(0x6E78BE, function(x, y)
				return y < -8 + x * 0.3
			end)
			return make.Craft.moon(shard, {
				unit = 26,
				craters = 5,
				crater = 0.1,
				crystals = 3,
				seed = 7,
				fine = 0.3,
				glow = 0x7CD4FF,
				veins = function(x, y, z)
					return x * 0.8 + z * 0.5 + 0.22 * y + 4 + 3 * math.noise(x * 0.2, y * 0.16, z * 0.2)
				end,
			})
		end,
	},

	-- An island out of the oven: a star biscuit, 40 across, icing, sprinkles, one corner tried already.
	["moon/isle_biscuit"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local outline = Shape.Outline.star(5, 21, 13.5, 0.75)
			local function flat(shape: any): any
				return shape:Turn(-90, 0, 0)
			end
			local biscuit = flat(Shape.slab(outline, 6.5, { round = 2, steps = 2, colour = Stone.CRUST }))
			biscuit:Paint(0xB9692F, function(_, y, _, _, ny)
				return ny < -0.4 or y < -1.6
			end)
			local small = {}
			for i, p in outline do
				small[i] = { p[1] * 0.86, p[2] * 0.86 }
			end
			biscuit:Add(
				flat(Shape.slab(small, 1.8, { round = 0.8, steps = 1, colour = 0xF4EEFF })),
				0,
				3.5,
				0
			)
			-- Chocolate below, where the climbers look.
			for i = 1, 8 do
				local a = i * 2.4
				local r = 3.4 + 1.6 * i
				biscuit:Add(
					Shape.ball(Vector3.new(3.4, 2.2, 3), 1):Paint(0x5A3040):Turn(0, i * 40, 0),
					math.cos(a) * r * 0.8,
					-3.3,
					math.sin(a) * r * 0.8
				)
			end
			local light = Shape.new()
			for i = 1, 11 do
				local a, r = i * 2.4 + 0.5, 3.6 * math.sqrt(i)
				light:Add(
					Shape.tube({ { -0.9, 0, 0 }, { 0.9, 0, 0 } }, 0.42, {
						sides = 5,
						colour = ({ 0xFF7FAE, 0x7CD4FF, 0xFFD75E, 0xA6F07A })[i % 4 + 1],
					}):Turn(0, i * 50, 0),
					math.cos(a) * r,
					4.6,
					math.sin(a) * r
				)
			end
			return {
				make.Craft.piece(
					biscuit:Shade({ top = 0.1, under = 1.1, hollow = 0.5, edge = 0.14, fall = 0.05 }),
					"Limestone"
				),
				make.Craft.piece(light, "Neon", { light = true }),
			}
		end,
	},

	-- A stone, 7 across.
	["moon/rock"] = function(make)
		local rock = make.Shape.ball(Vector3.new(7, 5, 6), 4, 2.5):Paint(0xC8CCE0):Move(0, 1.9, 0)
		return make.Craft.moon(
			rock,
			{ seed = 2, craters = 2, crater = 0.2, crystals = 0, veins = false, fine = 0.4 }
		)
	end,

	-- Crystals that grow in a bunch, 12 tall; also head down under an island.
	["moon/crystals"] = function(make)
		local Shape = make.Shape
		local bunch, light = Shape.new(), Shape.new()
		for i, at in
			{
				{ 0, 0, 12, 3.4, 0, 0 },
				{ 2, 0.6, 8.4, 2.6, 8, -24 },
				{ -2, 0.5, 9, 2.6, -6, 22 },
				{ 0.4, 2, 6.4, 2.2, 30, -4 },
				{ -0.6, -2, 7, 2.2, -28, 6 },
				{ 3, -1.4, 5, 1.8, -20, -40 },
				{ -3.2, 1.4, 5, 1.8, 24, 40 },
			}
		do
			local stone =
				make.Craft.Details.crystal(at[3], at[4], if i % 3 == 0 then 0xB59BFF else 0x6FB8FF, i)
			stone:Plain("rod"):Turn(at[5], 0, at[6])
			if i % 3 == 2 then
				light:Add(stone, at[1], 0, at[2])
			else
				bunch:Add(stone, at[1], 0, at[2])
			end
		end
		return {
			make.Craft.piece(bunch, "SmoothPlastic"),
			make.Craft.piece(light, "Neon", { light = true }),
		}
	end,

	-- A street lamp, 19 tall: the lamplighter hangs a real star on every hook. It leans over to look at you.
	["moon/lamp"] = function(make)
		local Shape = make.Shape
		local post = Shape.tube(
			{ { 0, 0, 0 }, { 0, 9, -0.4 }, { 0, 16, 0.4 }, { 0, 19, 3.6 }, { 0, 17.4, 6.2 } },
			function(t)
				return 0.95 - 0.5 * t
			end,
			{ sides = 6, smooth = 2, colour = 0x59608F }
		)
		post:Add(Shape.lathe({ { 0, 1.4 }, { 1.2, 1.3 }, { 2.4, 0.2 }, { 2.4, -0.4 }, { 0, -0.4 } }, {
			sides = 8,
			colour = 0x59608F,
		}))
		local star =
			Shape.slab(Shape.Outline.star(5, 3.5, 2, 0.65), 1.4, { puff = 0.5, rings = 1, colour = 0xFFDB6A })
		star:Turn(0, 0, 8)
		local face = Stone.face(Shape, star, 0, 0.1, 1.6, "nap", { lift = 0.16, cheeks = 0xFF9A5A })
		post:Shade()
		post:Add(face, 0, 13, 6.4)
		post:Add(Shape.tube({ { 0, 17.4, 6.2 }, { 0, 16, 6.4 } }, 0.16, { sides = 3, colour = 0x59608F }))
		return {
			make.Craft.piece(post, "SmoothPlastic"),
			make.Craft.piece(star:Move(0, 13, 6.4), "Neon", { light = true }),
		}
	end,

	-- The flag without its cloth: a pole 24 high with a golden ball, a little hill of dust. The cloth hangs at y 15 to 23.
	["moon/pole"] = function(make)
		local Shape = make.Shape
		local pole = Shape.tube(
			{ { 0, 0, 0 }, { 0.2, 12, 0 }, { 0, 24, 0 } },
			0.42,
			{ sides = 6, colour = 0xF2F0FF }
		)
		pole:Split(function(_, y)
			return math.sin(y * 1.3)
		end, 0xFF7FAE)
		pole:Add(Shape.tube({ { 0, 23, 0 }, { 12.4, 22.6, 0 } }, 0.22, { sides = 4, colour = 0xF2F0FF }))
		pole:Add(
			Shape.lathe(
				{ { 0, 2 }, { 1.6, 1.6 }, { 4, 0.2 }, { 4, -0.4 }, { 0, -0.4 } },
				{ sides = 10, smooth = 1, colour = 0xD9DDF0 }
			)
		)
		return {
			make.Craft.piece(pole:Shade(), "SmoothPlastic"),
			make.Craft.piece(Shape.ball(2, 2):Paint(Stone.GOLD):Move(0, 24.8, 0), "Neon", { light = true }),
		}
	end,

	-- Its cloth, 12 x 8, waves by itself; the picture of the pet lies on its front (+z).
	["moon/cloth"] = function(make)
		local Shape = make.Shape
		local cloth = Shape.sheet(12, 8, {
			cells = { 10, 3 },
			height = function(u, v)
				return 0.5 * math.sin(u * 9 + v * 1.4) * u
			end,
			thick = 0.2,
			colour = 0x6C5BD6,
		}):Turn(90, 0, 0)
		cloth:Split(function(x, y)
			return math.max(math.abs(x) / 6, math.abs(y) / 4) - 0.84
		end, Stone.GOLD)
		return { make.Craft.piece(cloth:Shade({ fall = 0 }), "Fabric") }
	end,

	-- A cloud of stardust that floats between the islands, 26 long.
	["moon/dust"] = function(make)
		local Shape = make.Shape
		local dust, light = Shape.new(), Shape.new()
		for i = 1, 13 do
			local a = i * 2.4
			local far = 12 * (i / 13) ^ 0.7
			local size = 3.4 * (1 - far / 17) + 0.8
			local ball = Shape.ball(Vector3.new(size * 1.3, size, size), if i < 5 then 2 else 1, 2.4)
			if i % 3 == 0 then
				light:Add(
					Shape.slab(
						Shape.Outline.star(4, size * 0.7, size * 0.24, 0.1),
						0.3,
						{ colour = 0xFFF3B0 }
					),
					math.cos(a) * far,
					math.sin(a) * far * 0.45,
					1
				)
			else
				dust:Add(
					ball:Paint(if i % 2 == 0 then 0x8F98CE else 0xC8CCE0):Turn(i * 30, i * 50, 0),
					math.cos(a) * far,
					math.sin(a) * far * 0.45,
					3 * math.sin(i * 1.7)
				)
			end
		end
		return Stone.join(
			make,
			make.Craft.moon(
				dust,
				{ unit = 14, craters = 0, fine = 0.4, crater = 0.07, crystals = 0, veins = false }
			),
			nil,
			light
		)
	end,
}
