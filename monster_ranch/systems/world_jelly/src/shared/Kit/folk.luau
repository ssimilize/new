-- Who lives in Jelly Lagoon. All of them face +z.
local Goo = require(script.Parent.Parent.Goo)

-- A cocktail glass for a waiter.
local function gumcup(Shape, colour: any): any
	return Shape.lathe(
		{ { 0, 0 }, { 0.9, 0 }, { 0.3, 0.4 }, { 0.3, 1.2 }, { 1.5, 2.6 }, { 0, 2.4 } },
		{ sides = 7, colour = colour }
	)
end

local function bear(mood: string)
	return function(make)
		local Shape = make.Shape
		local WHITE = 0xFFFFFF
		local body = Shape.ball(Vector3.new(2.6, 2.7, 2), 3):Paint(WHITE):Move(0, -0.6, 0)
		local head = Shape.ball(Vector3.new(2.5, 2.2, 2.1), 3):Paint(WHITE)
		local solid = Shape.new()
		Goo.look(
			head,
			solid,
			Shape,
			{ y = 0.25, apart = 0.52, size = 0.42, mood = mood, wide = 0.7, low = 0.9, cheek = 0xFFD0E0 }
		)
		solid:Move(0, 1.45, 0.05)
		body:Add(head, 0, 1.45, 0.05)
		for _, side in { -1, 1 } do
			body:Add(Shape.ball(Vector3.new(0.95, 0.95, 0.6), 2):Paint(WHITE), side * 0.95, 2.4, 0)
			-- Arms wide open: 5.6 from hand to hand.
			body:Add(
				Shape.tube(
					{ { side * 0.9, 0, 0 }, { side * 1.9, 0.2, 0.1 }, { side * 2.75, 0.55, 0 } },
					{ 0.5, 0.46, 0.55 },
					{ sides = 9, smooth = 1, cap = "round", colour = WHITE }
				)
			)
			body:Add(Shape.ball(Vector3.new(1.1, 1.3, 1.25), 2):Paint(WHITE), side * 0.75, -2, 0.35)
		end
		Goo.on(body, Goo.disc(Shape, 1.3, 1.4, 0xFFF3FA, 10):Minor(), 0, -0.75, solid, 0.04)
		return Goo.glaze(make, body, solid, { unit = 3, gloss = 2, wobble = 0.006 })
	end
end

local function pudding(mood: string, squash: number)
	return function(make)
		local Shape = make.Shape
		-- 92 across its foot, 64 tall, foot at -32.
		local body = Shape.lathe(
			{ { 0, -32 }, { 43, -32 }, { 46, -27 }, { 41, -4 }, { 34, 20 }, { 29, 27 }, { 0, 28 } },
			{
				sides = 27,
				smooth = 1,
				colour = 0xFFD84D,
				soft = 180,
				wave = function(a, t)
					return 1 + 0.035 * math.sin(a * 9) * math.sin(math.min(1, t * 1.3) * math.pi)
				end,
			}
		)
		local solid = Goo.look(body, Shape.new(), Shape, {
			y = 0,
			apart = 13,
			size = 10,
			mood = mood,
			white = true,
			wide = 15,
			lift = 0.9,
			bulge = 2.4,
			low = 0.85,
		})
		local hat = Shape.lathe(
			{ { 0, 33 }, { 24, 32 }, { 32, 27 }, { 34, 20 }, { 31, 17 }, { 0, 20 } },
			{ sides = 18, colour = Goo.CARAMEL, soft = 180 }
		)
		Goo.around(9, function(a, i)
			hat:Add(
				Shape.ball(Vector3.new(11, 13 + 8 * (i % 3), 6), 2)
					:Paint(Goo.CARAMEL)
					:Turn(-14, 90 - math.deg(a), 0),
				math.cos(a) * 34.4,
				16 - 3 * (i % 3),
				math.sin(a) * 34.4
			)
		end, 0.3)
		body:Add(hat)
		body:Add(Shape.ball(15, 3):Paint(Goo.RED), 0, 39, 0)
		body:Add(
			Shape.tube(
				{ { 0, 45, 0 }, { 2, 53, 0 }, { 9, 58, 0 } },
				0.9,
				{ sides = 5, smooth = 1, colour = 0x3FBF62 }
			)
		)
		local all = Goo.glaze(make, body, solid, { unit = 60, glow = Goo.GOLD, gloss = 4 })
		all[1].shape:Scale(2 - squash, squash, 2 - squash)
		return all
	end
end

return {
	-- A gummy bear, 6 tall, its middle at 0, arms wide open. White: the clone brings the colour.
	["jelly/bear"] = bear("smile"),
	["jelly/bear_glad"] = bear("laugh"),

	-- A jellyfish, bell 13 across; its arms are jelly/arms and swing by themselves.
	["jelly/medusa"] = function(make)
		local Shape = make.Shape
		local bell = Shape.lathe(
			{ { 0, 7 }, { 3.6, 6.4 }, { 6, 3.6 }, { 6.8, 0 }, { 6.1, -1.4 }, { 4.6, -0.6 }, { 0, 0.6 } },
			{
				sides = 16,
				smooth = 1,
				colour = 0xFFB0E0,
				soft = 180,
				wave = function(a, t)
					return 1 + 0.07 * math.sin(a * 8) * math.max(0, t - 0.4)
				end,
			}
		)
		local solid =
			Goo.look(bell, Shape.new(), Shape, { y = 2.2, apart = 1.9, size = 1.5, wide = 1.8, low = 0.9 })
		solid:Add(Shape.ball(Vector3.new(5, 3.6, 5), 2):Paint(Goo.GOLD), 0, 2.4, -0.4)
		return Goo.clear(make, bell, solid, { unit = 11, clear = 0.25, glow = Goo.GRAPE, gloss = 3 })
	end,
	["jelly/arms"] = function(make)
		local Shape = make.Shape
		local arms = Shape.new()
		Goo.around(6, function(a, i)
			local c, s = math.cos(a), math.sin(a)
			local long = 11 + 4 * (i % 3)
			arms:Add(Shape.tube({
				{ c * 3.6, 0, s * 3.6 },
				{ c * 4.6, -long * 0.35, s * 4.6 },
				{ c * 3, -long * 0.7, s * 3 },
				{ c * 4.4, -long, s * 4.4 },
			}, function(t)
				return 0.8 * (1 - t) + 0.24
			end, { sides = 4, smooth = 2, colour = if i % 2 == 0 then Goo.PINK else 0xFFC4DE }))
		end)
		return { make.Craft.piece(arms:Shade(), "SmoothPlastic", { reflectance = 0.04 }) }
	end,

	-- A gummy worm that hangs from things and looks who comes. 20 long, hangs from 0.
	["jelly/worm"] = function(make)
		local Shape = make.Shape
		local worm = Shape.tube(
			{ { 0, 1, 0 }, { 1.6, -4, 0 }, { -1.4, -10, 0 }, { 0.4, -16, 0.6 }, { 0, -18, 3 } },
			function(t)
				return 1.5 + 0.25 * math.sin(t * 40) + 0.7 * math.max(0, t - 0.8) * 5
			end,
			{ sides = 8, smooth = 3, cap = "round", colour = Goo.LIME }
		)
		worm:Paint(function(_, y)
			return Shape.Colour.mix(Goo.RED, Goo.LIME, math.clamp(-y / 14, 0, 1))
		end)
		local solid = Goo.look(worm, Shape.new(), Shape, {
			y = -17.4,
			apart = 0.85,
			size = 0.85,
			white = true,
			mood = "laugh",
			wide = 1.1,
			lift = 0.12,
		})
		return Goo.glaze(make, worm, solid, { unit = 9, gloss = 2 })
	end,

	-- A crab with maracas, 14 wide.
	["jelly/crab"] = function(make)
		local Shape = make.Shape
		local crab = Shape.ball(Vector3.new(9, 5.6, 6.4), 3, 2.3):Paint(0xFF6A4D)
		local solid = Goo.look(
			crab,
			Shape.new(),
			Shape,
			{ y = 0.2, apart = 1.6, size = 0.1, mood = "laugh", wide = 2.2, cheeks = false }
		)
		for _, side in { -1, 1 } do
			crab:Add(
				Shape.tube(
					{ { side * 1.5, 2, 1 }, { side * 1.8, 4.6, 1.4 } },
					0.4,
					{ sides = 5, colour = 0xFF6A4D }
				)
			)
			crab:Add(Shape.ball(2.1, 2):Paint(0xFFFFFF), side * 1.8, 5, 1.4)
			solid:Add(Goo.eye(Shape, 1.2), side * 1.8, 5, 2.5)
			for k = -1, 1 do
				crab:Add(Shape.tube({
					{ side * 3.4, -1.4, k * 1.8 },
					{ side * 5.8, -0.6, k * 2.4 },
					{ side * 6.6, -3.4, k * 2.8 },
				}, { 0.55, 0.45, 0.2 }, { sides = 4, colour = 0xD8432E }))
			end
			crab:Add(
				Shape.tube(
					{ { side * 3.8, 0.6, 1.4 }, { side * 6.4, 1.6, 2 }, { side * 6.6, 4, 2 } },
					0.7,
					{ sides = 5, smooth = 1, cap = "round", colour = 0xFF6A4D }
				)
			)
			crab:Add(
				Shape.ball(Vector3.new(3, 3.6, 3), 2):Paint(if side < 0 then Goo.TEAL else Goo.GOLD),
				side * 6.8,
				7.4,
				2
			)
			crab:Add(
				Shape.tube(
					{ { side * 6.6, 3.4, 2 }, { side * 6.8, 6.4, 2 } },
					0.3,
					{ sides = 4, colour = Goo.CREAM }
				)
			)
		end
		return Goo.glaze(make, crab, solid, { unit = 9, gloss = 2 })
	end,

	-- An octopus who waits at eight tables, 22 across.
	["jelly/octo"] = function(make)
		local Shape = make.Shape
		local octo = Shape.ball(Vector3.new(10, 11, 9.4), 3):Paint(Goo.GRAPE):Move(0, 5, 0)
		local solid =
			Goo.look(octo, Shape.new(), Shape, { y = 5.4, apart = 1.9, size = 1.6, wide = 1.9, white = true })
		Goo.around(8, function(a, i)
			local c, s = math.cos(a), math.sin(a)
			octo:Add(Shape.tube({
				{ c * 2.6, 1.4, s * 2.6 },
				{ c * 7, -1.6, s * 7 },
				{ c * 9.6, 0.8 + i % 2, s * 9.6 },
				{ c * 9, 3.4 + i % 2, s * 9 },
			}, function(t)
				return 1.5 - 0.9 * t
			end, { sides = 5, smooth = 1, cap = "round", colour = Goo.GRAPE }))
			solid:Add(gumcup(Shape, if i % 2 == 0 then Goo.PINK else Goo.GOLD), c * 9, 4.2 + i % 2, s * 9)
		end, math.pi / 8)
		-- Bow tie: he has manners.
		for _, side in { -1, 1 } do
			solid:Add(
				Shape.slab(
					{ { 0, -0.4 }, { side * 1.8, -1.2 }, { side * 1.8, 1.2 }, { 0, 0.4 } },
					0.5,
					{ colour = Goo.RED }
				),
				0,
				0.9,
				4.4
			)
		end
		return Goo.glaze(make, octo, solid, { unit = 14, glow = Goo.PINK })
	end,

	-- A starfish that sticks to glass, 12 across, front +z.
	["jelly/starfish"] = function(make)
		local Shape = make.Shape
		local star =
			Shape.slab(Shape.Outline.star(5, 6, 3.1, 0.9), 1.8, { puff = 1, rings = 3, colour = 0xFF9A5A })
		star:Split(function(x, y)
			return 1 - ((x * x + y * y) / 9)
		end, 0xFFC93D)
		local solid = Goo.look(
			star,
			Shape.new(),
			Shape,
			{ y = 0.8, apart = 1.1, size = 0.9, mood = "laugh", wide = 1.3, white = true }
		)
		return Goo.glaze(make, star, solid, { unit = 8, gloss = 2 })
	end,

	-- A small whale on its way somewhere, 60 long. She sings.
	["jelly/calf"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local calf = Shape.ball(Vector3.new(34, 30, 48), 4, 2.3):Paint(Goo.TEAL)
			calf:Split(function(_, y, z)
				return -4 - y + z * 0.1
			end, 0xD9FFF8)
			calf:Add(Shape.tube({ { 0, 1, -18 }, { 0, 3, -28 }, { 0, 9, -35 } }, { 9, 5, 3 }, {
				sides = 8,
				smooth = 1,
				cap = "round",
				colour = Goo.TEAL,
			}))
			for _, side in { -1, 1 } do
				calf:Add(
					Shape.ball(Vector3.new(16, 3, 9), 2):Paint(Goo.TEAL):Turn(0, side * 30, side * 12),
					side * 7,
					11,
					-38
				)
				calf:Add(
					Shape.ball(Vector3.new(18, 3.4, 9), 2):Paint(0x1BC4C9):Turn(0, side * 24, side * -22),
					side * 20,
					-7,
					4
				)
			end
			local solid = Goo.look(
				calf,
				Shape.new(),
				Shape,
				{ y = 2.4, apart = 11.4, size = 4, wide = 12, low = 0.8, white = true }
			)
			for i = 0, 2 do
				solid:Add(Shape.ball(6 - i, 2):Paint(0xD9F6FF), 1.6 * (i % 2), 18 + i * 6, 4)
			end
			return Goo.glaze(make, calf, solid, { unit = 34, glow = 0x7CF5FF, gloss = 4 })
		end,
	},

	-- The pudding of the third moment: afraid of the spoon, and glad.
	["jelly/pudding"] = { landmark = true, make = pudding("oh", 0.9) },
	["jelly/pudding_glad"] = { landmark = true, make = pudding("laugh", 1.06) },
	-- Its spoon, 150 long: the bowl at 0, the handle goes along +y.
	["jelly/spoon"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local SILVER = 0xDDE6FF
			local spoon = Shape.lathe(
				{ { 0, -9 }, { 15, -7 }, { 23, 0 }, { 25, 5 }, { 23, 5 }, { 14, -3 }, { 0, -5 } },
				{ sides = 18, smooth = 1, colour = SILVER, soft = 120 }
			)
				:Scale(1, 1, 1.3)
				:Turn(90, 0, 0)
			spoon:Add(Shape.tube({ { 0, 27, 0 }, { 0, 48, 5 }, { 0, 96, 7 }, { 0, 132, 2 } }, function(t)
				return 3.4 + 2.6 * t * t
			end, { sides = 8, smooth = 2, cap = "round", colour = SILVER, flat = 0.6 }))
			local solid = Shape.new()
			spoon:Add(Shape.slab(Shape.Outline.heart(15, 8), 6, { colour = Goo.PINK }), 0, 138, 2)
			return Goo.glaze(make, spoon, solid, { unit = 40, gloss = 4, glow = 0xFFC4DE })
		end,
	},
}
