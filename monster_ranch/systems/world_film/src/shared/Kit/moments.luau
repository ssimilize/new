-- The big things that happen on the way: piano, railway, iris, projector.
local Cel = require(script.Parent.Parent.Cel)

return {
	-- A grand piano from the front, 100 wide, and its mouth is open: a hole of 56 x 50 around the origin. The keys are the teeth.
	["film/piano"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			-- The frame of the mouth, eight-sided and fat.
			local points = {}
			for i = 0, 15 do
				local a = (i + 0.5) / 16 * 2 * math.pi
				local c, s = math.cos(a), math.sin(a)
				local pull = 1 / (math.abs(c) ^ 5 + math.abs(s) ^ 5) ^ (1 / 5)
				points[i + 1] = { c * pull * 37, s * pull * 33, 0 }
			end
			local body = Shape.tube(
				points,
				7.5,
				{ closed = true, sides = 6, smooth = 1, colour = Cel.BLACK, flat = 1.3 }
			)
			-- The lid stands open like a wing, one leg on each side, pedals for a chin.
			body:Add(
				Shape.slab(
					{ { -46, 0 }, { 46, 0 }, { 50, 20 }, { 30, 40 }, { 4, 36 }, { -20, 46 }, { -44, 30 } },
					2.4,
					{
						round = 0.8,
						steps = 1,
						colour = Cel.DARK,
					}
				):Turn(-24, 0, 0),
				0,
				36,
				-8
			)
			for side = -1, 1, 2 do
				body:Add(
					Shape.lathe(
						{ { 0, 0 }, { 5, 0 }, { 5.6, -5 }, { 3, -8 }, { 4, -20 }, { 2, -28 }, { 0, -28 } },
						{
							sides = 8,
							smooth = 1,
							colour = Cel.BLACK,
						}
					),
					side * 36,
					-34,
					0
				)
			end
			local extra =
				Cel.face(make, 19, { mouth = "none", paper = true, brow = -16, apart = 1.3, look = -90 })
					:Move(0, 53, 8)
			for k = -1, 1 do
				extra:Add(Cel.disc(Shape, 6, 9, Cel.PAPER, 10), k * 9, -41, 9.6)
			end
			return Cel.lit(make, Cel.done(make, body, { unit = 80, rim = 1.1, shine = false }), extra)
		end,
	},
	-- One key, hinged at the origin, 26 long towards +y.
	["film/key"] = function(make)
		local Shape = make.Shape
		local key = Shape.box(Vector3.new(6.6, 26, 3), { round = 0.7, steps = 1, colour = Cel.PAPER })
			:Move(0, 13, 0)
		return Cel.done(make, key, { unit = 20, rim = 0.4, shine = false })
	end,
	["film/key_black"] = function(make)
		local Shape = make.Shape
		local key = Shape.box(Vector3.new(4, 16, 3.4), { round = 0.7, steps = 1, colour = Cel.BLACK })
			:Move(0, 8, 2.4)
		return Cel.done(make, key, { unit = 20, rim = 0.35, shine = false })
	end,

	-- The engine, 24 long, runs towards +x, its wheels at y = 0; it looks where it runs, and at you.
	["film/engine"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local boiler = Shape.lathe(
				{ { 0, -10 }, { 4.6, -10 }, { 4.8, 6 }, { 5.4, 6.6 }, { 5.2, 8.4 }, { 0, 9 } },
				{ sides = 12, smooth = 1, colour = Cel.BLACK }
			)
				:Turn(0, 0, -90)
				:Move(2, 7.6, 0)
			boiler:Add(
				Shape.box(Vector3.new(8, 12, 10), { round = 1, steps = 1, colour = Cel.DARK }):Taper(1.15),
				-8.5,
				9.6,
				0
			)
			boiler:Add(
				Shape.box(Vector3.new(11, 1.4, 12), { round = 0.6, steps = 1, colour = Cel.BLACK }),
				-8.8,
				16.4,
				0
			)
			boiler:Add(
				Shape.lathe(
					{ { 0, 0 }, { 1.6, 0 }, { 1.7, 3 }, { 3.6, 7.6 }, { 3.4, 8.2 }, { 0, 7.4 } },
					{ sides = 10, smooth = 1, colour = Cel.BLACK }
				):Bend(-12, 0),
				6.6,
				11.4,
				0
			)
			boiler:Add(Shape.slab({ { 0, 0 }, { 5, 0 }, { 0, 5 } }, 9, { colour = Cel.MID }), 10, 0.6, 0)
			local extra = Shape.new()
			for side = -1, 1, 2 do
				for k = 0, 2 do
					local wheel = Shape.lathe(
						{ { 0, 0.7 }, { 2.8, 0.7 }, { 3, 0 }, { 0, 0 } },
						{ sides = 12, colour = Cel.MID }
					):Turn(90 * side, 0, 0)
					boiler:Add(wheel, -9 + k * 7, 2.9, side * 5)
				end
				extra:Add(
					Cel.flat(Shape, 15, 1, Cel.PAPER):Turn(0, if side > 0 then 0 else 180, 0),
					-2,
					2.6,
					side * 6
				)
				extra:Add(
					Cel.flat(Shape, 4, 4.4, Cel.PAPER):Turn(0, if side > 0 then 0 else 180, 0),
					-8.6,
					11.8,
					side * 5.9
				)
			end
			extra:Add(
				Cel.face(make, 4.4, { mouth = "open", paper = true, wide = 1.6, apart = 1 }):Turn(0, 90, 0),
				11.6,
				9,
				0
			)
			return Cel.done(make, boiler, { unit = 20, rim = 0.4, shine = false }, extra)
		end,
	},
	-- A wagon with a passenger. 14 long.
	["film/wagon"] = function(make)
		local Shape = make.Shape
		local wagon = Shape.box(Vector3.new(14, 8, 9), { round = 1, steps = 1, colour = Cel.PALE })
			:Taper(1.12)
			:Move(0, 6, 0)
		wagon:Add(
			Shape.box(Vector3.new(16, 1.4, 11), { round = 0.6, steps = 1, colour = Cel.BLACK }),
			0,
			10.6,
			0
		)
		local extra = Shape.new()
		for side = -1, 1, 2 do
			for k = -1, 1, 2 do
				wagon:Add(
					Shape.lathe(
						{ { 0, 0.7 }, { 2, 0.7 }, { 2.2, 0 }, { 0, 0 } },
						{ sides = 10, colour = Cel.MID }
					)
						:Turn(90 * side, 0, 0),
					k * 4,
					2.1,
					side * 4.4
				)
			end
			local wall = Cel.flat(Shape, 10, 4.6, Cel.INK)
			wall:Add(Cel.face(make, 2.4, { mouth = "smile", paper = true }), 0, 0.7, 0.1)
			extra:Add(wall:Turn(0, if side > 0 then 0 else 180, 0), 0, 6.8, side * 5.2)
		end
		return Cel.done(make, wagon, { unit = 14, rim = 0.32, shine = false }, extra)
	end,
	-- An eighth of the ring railway, radius 46, around z, its middle at the origin; the rail lies inside.
	["film/rail"] = function(make)
		local Shape = make.Shape
		local rail = Shape.new()
		for side = -1, 1, 2 do
			local points = {}
			for i = 0, 6 do
				local a = (i / 6 - 0.5) * math.pi / 4
				points[i + 1] = { math.sin(a) * 47, -math.cos(a) * 47, side * 4 }
			end
			rail:Add(Shape.tube(points, 0.6, { sides = 4, smooth = 1, cap = "flat", colour = Cel.BLACK }))
		end
		for i = 0, 4 do
			local a = ((i + 0.5) / 5 - 0.5) * math.pi / 4
			rail:Add(
				Shape.box(Vector3.new(2.6, 1, 13), { colour = Cel.MID }):Turn(0, 0, math.deg(a)),
				math.sin(a) * 48,
				-math.cos(a) * 48,
				0
			)
		end
		return Cel.done(make, rail, { unit = 20, rim = 0.3, shine = false })
	end,
	-- A puff of smoke that is late, on two legs, looking back over its shoulder. 8 across, runs towards +x.
	["film/smoke"] = function(make)
		local Shape = make.Shape
		local puff = Shape.bunch(
			{ { 0, 6, 0, 3 }, { -2.4, 5, 0.3, 2.1 }, { 2.3, 5.2, -0.2, 2 } },
			{ detail = 2, colour = 0xFFFFFF }
		)
		for side = -1, 1, 2 do
			puff:Add(
				Cel.hose(Shape, { { 0, 3.4, side }, { side * 2, 2, side }, { side * 2.4, 0.6, side } }, 0.3)
			)
			puff:Add(Cel.shoe(Shape, 1.8, Cel.BLACK):Turn(0, 90, 0), side * 2.4, 0.2, side)
		end
		return Cel.done(
			make,
			puff,
			{ unit = 8, rim = 0.22, shine = false },
			Cel.face(make, 1.7, { mouth = "o", look = 160 }):Move(0.2, 6.6, 3.05)
		)
	end,

	-- One of twelve blades of the iris: a black sheet, its tip at the origin, 88 long towards +y.
	-- It shines black (Neon): a black that mirrors nothing, as the edge of a picture.
	["film/blade"] = function(make)
		local Shape = make.Shape
		local form = { { -14, 0 }, { 14, 0 }, { 34, 40 }, { 40, 78 }, { 0, 88 }, { -40, 78 }, { -34, 40 } }
		local blade = Shape.slab(form, 1.2, { colour = 0x0B0A09 })
		for side = -1, 1, 2 do
			local turn = if side > 0 then 0 else 180
			-- Its edge, then rays towards the hole: as in the last picture of every cartoon.
			blade:Add(Cel.flat(Shape, 28, 1.6, Cel.PAPER):Turn(0, turn, 0), 0, 1.2, side * 0.7)
			for i = -1, 1 do
				blade:Add(
					Cel.flat(Shape, 0.9, 16 - 5 * math.abs(i), Cel.MID):Turn(0, turn, i * -16),
					i * 11,
					15 - 2 * math.abs(i),
					side * 0.7
				)
			end
		end
		return { make.Craft.piece(blade:Calm(1), "Neon") }
	end,

	-- The projector that runs the whole show. 40 long, its lens towards +z at the origin.
	["film/projector"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.box(Vector3.new(16, 20, 26), { round = 2, steps = 1, colour = Cel.BLACK })
				:Move(0, -1, -21)
			body:Add(
				Shape.lathe(
					{ { 0, 0 }, { 5, 0 }, { 5.4, 5 }, { 7.4, 6 }, { 7.6, 10 }, { 6, 9 }, { 0, 8 } },
					{ sides = 14, smooth = 1, colour = Cel.DARK }
				):Turn(90, 0, 0),
				0,
				0,
				-9
			)
			for k = 0, 1 do
				body:Add(
					Shape.lathe(
						{ { 0, 2 }, { 10, 2 }, { 10.6, 1 }, { 10, -2 }, { 0, -2 } },
						{ sides = 14, smooth = 1, colour = Cel.MID }
					):Turn(0, 0, 90),
					0,
					19 - k * 3,
					-12 - k * 21
				)
			end
			local extra = Shape.new()
			for side = -1, 1, 2 do
				for k = 0, 1 do
					for i = 0, 4 do
						local a = i / 5 * 2 * math.pi
						extra:Add(
							Cel.disc(Shape, 4.6, 4.6, Cel.PAPER, 8):Turn(0, 90 * side, 0),
							side * 2.5,
							19 - k * 3 + math.sin(a) * 6,
							-12 - k * 21 + math.cos(a) * 6
						)
					end
				end
				extra:Add(
					Cel.face(make, 5.4, { mouth = "teeth", paper = true, wide = 1.7 }):Turn(0, 90 * side, 0),
					side * 8.3,
					2,
					-21
				)
				body:Add(
					Cel.hose(
						Shape,
						{ { side * 5, -10, -26 }, { side * 9, -18, -24 }, { side * 7, -26, -26 } },
						1.2
					)
				)
				body:Add(Cel.shoe(Shape, 9, Cel.PALE), side * 7, -28, -26)
			end
			return Cel.done(make, body, { unit = 34, rim = 0.5, shine = false }, extra)
		end,
	},
	-- Its beam: a hollow cone, 7 wide at the origin, 60 wide after 160 studs towards +z.
	["film/beam"] = function(make)
		local Shape = make.Shape
		local beam = Shape.lathe(
			{ { 30, 160 }, { 17.5, 80 }, { 5, 0 } },
			{ sides = 16, smooth = 1, colour = 0xE8DDBE, open = true }
		):Turn(90, 0, 0)
		return { make.Craft.piece(beam:Calm(1), "Neon", { transparency = 0.9 }) }
	end,
}
