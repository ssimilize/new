-- The tower: four houses that stand on each other's heads and dance. 100 tall and about as wide, each with a face, a muzzle or
-- a dial, and with arms that are things of their own (film/arm).
local Cel = require(script.Parent.Parent.Cel)

local TAU = 2 * math.pi

local function windows(make, wall, into, rows, turn, y0, step, wide, lit)
	local Shape = make.Shape
	local one = Shape.new()
	for row = 0, rows - 1 do
		for column = -1, 1 do
			if (row * 2 + column + turn // 90) % 3 ~= 1 then
				Cel.on(
					wall,
					Cel.flat(Shape, wide, wide * 1.4, lit),
					column * wide * 2,
					y0 + row * step,
					one,
					0.6
				)
			end
		end
	end
	into:Add(one:Turn(0, turn, 0))
end

local function plate(Shape, y, wide, tall, colour)
	return Shape.lathe({
		{ 0, y },
		{ wide, y },
		{ wide + 2, y - tall * 0.4 },
		{ wide, y - tall },
		{ 0, y - tall },
	}, { sides = 18, colour = colour, soft = 50 })
end

return {
	-- The picture palace: its entrance laughs, the carpet is its tongue, the lamps are its moustache.
	["film/house_cinema"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local house = Shape.box(
				Vector3.new(88, 84, 74),
				{ round = 14, steps = 2, cells = 1, bulge = 6, colour = Cel.MID }
			):Move(0, 42, 0)
			local wall = house:Clone()
			-- Steps up to the feet of the next one, and a fin at each corner of the front.
			for i = 0, 1 do
				house:Add(plate(Shape, 92 + i * 8, 40 - i * 7, 9, if i == 0 then Cel.BLACK else Cel.PALE))
			end
			for side = -1, 1, 2 do
				for k = 0, 1 do
					house:Add(
						Shape.box(
							Vector3.new(7, 74 - k * 18, 9),
							{ round = 2.4, steps = 1, colour = if k == 1 then Cel.PALE else Cel.BLACK }
						),
						side * (43 + k * 5),
						40 - k * 5,
						22 - k * 7
					)
				end
			end
			house:Add(
				Shape.box(Vector3.new(76, 11, 24), { round = 4.5, steps = 2, colour = Cel.BLACK })
					:Bend(-10, 0)
					:Turn(8, 0, 0),
				0,
				43,
				41
			)
			local extra = Shape.new()
			Cel.mug(make, wall, extra, {
				y = 66,
				size = 27,
				apart = 0.6,
				look = -60,
				brow = -14,
				mouth = "laugh",
				wide = 1.9,
				tall = 1.2,
				teeth = "row",
				drop = 1.16,
			})
			local carpet = Shape.sheet(1, 1, {
				cells = { 3, 9 },
				thick = 2,
				colour = Cel.PALE,
				at = function(u, v)
					return (u - 0.5) * (22 + 8 * v), 12 - 26 * v * v + 6 * math.sin(v * 7) * v, 39 + 34 * v
				end,
			})
			carpet:Split(function(x)
				return math.abs(x) - 6
			end, Cel.MID)
			extra:Add(carpet:Minor())
			local lamps = Shape.new()
			for i = -5, 5 do
				lamps:Add(Shape.ball(4.4, 1):Paint(0xFFF0C8):Soft(180), i * 6.6, 43 - 0.09 * i * i, 53.6)
			end
			for side = -1, 1, 2 do
				for k = 0, 4 do
					lamps:Add(Shape.ball(3.8, 1):Paint(0xFFF0C8):Soft(180), side * 43, 12 + k * 14, 27)
				end
			end
			return make.Craft.pieces(
				Cel.done(make, house, { unit = 100, rim = 1.3, shine = false }, extra),
				{ make.Craft.piece(lamps, "Neon", { light = true }) }
			)
		end,
	},

	-- The baker: round as a loaf, a striped awning for a cap, a muzzle and a black nose.
	["film/house_baker"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local house = Shape.lathe({
				{ 0, 0 },
				{ 38, 0 },
				{ 45, 6 },
				{ 47, 26 },
				{ 44, 56 },
				{ 39, 80 },
				{ 0, 82 },
			}, { sides = 20, smooth = 1, colour = Cel.PALE, soft = 180 })
			house:Add(Shape.ball(Vector3.new(50, 34, 30), 2):Paint(Cel.PAPER):Soft(180), 0, 31, 38)
			local wall = house:Clone()
			house:Add(plate(Shape, 100, 41, 9, Cel.BLACK))
			house:Add(plate(Shape, 92, 36, 14, Cel.MID))
			local awning = Shape.lathe(
				{ { 37, 88 }, { 57, 70 }, { 58, 73 }, { 38, 92 } },
				{ sides = 32, smooth = 1, colour = Cel.PAPER, open = true, soft = 60 }
			)
			awning:Split(function(x, _, z)
				return math.sin(math.atan2(z, x) * 12)
			end, Cel.INK)
			local extra = Shape.new()
			extra:Add(awning:Calm(0.8):Minor())
			Cel.mug(make, wall, extra, {
				y = 56,
				size = 25,
				apart = 0.56,
				look = -40,
				mouth = "laugh",
				wide = 1.5,
				drop = 1.05,
				nose = 0.52,
				snout = 0.66,
			})
			for side = -1, 1, 2 do
				Cel.on(wall, Cel.disc(Shape, 13, 9, Cel.MID, 14), side * 33, 40, extra, 0.6)
			end
			for turn = 90, 270, 90 do
				windows(make, wall, extra, 2, turn, 26, 24, 9, Cel.INK)
			end
			return Cel.done(make, house, { unit = 100, rim = 1.3, shine = false }, extra)
		end,
	},

	-- The night watchman: a black tower in a dinner jacket. Half of its windows are still awake, and so is it, nearly.
	["film/house_night"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local house =
				Shape.box(Vector3.new(74, 88, 66), { round = 7, steps = 1, cells = 1, colour = Cel.BLACK })
					:Taper(0.9)
					:Move(0, 44, 0)
			house:Add(Shape.ball(Vector3.new(44, 28, 26), 3):Paint(Cel.PALE):Soft(180), 0, 36, 32)
			local wall = house:Clone()
			house:Add(plate(Shape, 100, 42, 7, Cel.DARK))
			house:Add(plate(Shape, 93, 34, 8, Cel.MID))
			for i = 0, 3 do
				local a = (i + 0.5) / 4 * TAU
				house:Add(
					Shape.box(Vector3.new(8, 84, 8), { round = 2.6, steps = 1, colour = Cel.DARK })
						:Turn(0, 90 - math.deg(a), 0),
					math.cos(a) * 45,
					43,
					math.sin(a) * 42
				)
			end
			-- White shirt, black bow.
			house:Add(
				Shape.slab(
					{ { -20, 0 }, { 20, 0 }, { 14, 20 }, { -14, 20 } },
					5,
					{ round = 1.4, steps = 1, colour = Cel.PAPER }
				),
				0,
				1,
				37
			)
			for side = -1, 1, 2 do
				house:Add(
					Shape.lathe(
						{ { 0, 17 }, { 8.4, 17 }, { 7, 13 }, { 2, 0 }, { 0, 0 } },
						{ sides = 8, colour = Cel.BLACK, soft = 40 }
					)
						:Scale(1, 1, 0.5)
						:Turn(0, 0, side * -90),
					0,
					17,
					43
				)
			end
			local extra = Shape.new()
			Cel.mug(make, wall, extra, {
				y = 60,
				size = 26,
				apart = 0.54,
				look = 200,
				lid = 0.36,
				skin = Cel.DARK,
				paper = true,
				brow = 10,
				lift = 0.76,
				nose = 0.46,
				snout = 0.6,
			})
			extra:Add(
				make.Craft.Faces
					.lay(
						make.Craft.Faces.mouth(
							34,
							{ kind = "grin", lip = Cel.INK, deep = 0x2B2521, tongue = false, teeth = "row" }
						),
						wall,
						0,
						34,
						0.8
					)
					:Minor()
			)
			local lit = Shape.new()
			for turn = 90, 270, 90 do
				windows(make, wall, lit, 4, turn, 16, 18, 8, 0xFFF0C8)
			end
			return make.Craft.pieces(
				Cel.done(make, house, { unit = 100, rim = 1.3, shine = false }, extra),
				{ make.Craft.piece(lit, "Neon", { light = true }) }
			)
		end,
	},

	-- The clock: bells for ears, a dial for a face, and its hands are its moustache: always a quarter to three.
	["film/house_clock"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local house = Shape.lathe({
				{ 0, 0 },
				{ 34, 0 },
				{ 38, 5 },
				{ 33, 14 },
				{ 34, 70 },
				{ 26, 84 },
				{ 0, 88 },
			}, { sides = 18, colour = Cel.DARK, soft = 60 })
			local dial = Shape.lathe({
				{ 0, 12 },
				{ 22, 11 },
				{ 37, 7 },
				{ 40, 3 },
				{ 45, 3.6 },
				{ 46.5, 0 },
				{ 44, -12 },
				{ 0, -14 },
			}, { sides = 24, colour = Cel.PAPER, soft = 40 })
			dial:Paint(Cel.BLACK, function(x, _, z)
				return x * x + z * z > 41 * 41
			end)
			house:Add(dial:Turn(90, 0, 0), 0, 48, 30)
			local wall = house:Clone()
			for side = -1, 1, 2 do
				local bell = Shape.lathe(
					{ { 0, 17 }, { 8, 15.6 }, { 15, 9 }, { 17.6, 0 }, { 15.4, -1 }, { 0, 3 } },
					{ sides = 12, smooth = 1, colour = Cel.PALE, soft = 60 }
				)
				bell:Add(Shape.ball(6, 2):Paint(Cel.BLACK), 0, 19, 0)
				house:Add(bell:Turn(0, 0, side * -32), side * 27, 88, 10)
			end
			-- The hammer between them.
			house:Add(
				Shape.tube({ { 0, 84, 8 }, { 0, 100, 8 } }, 2, { sides = 6, cap = "flat", colour = Cel.MID })
			)
			house:Add(Shape.ball(Vector3.new(16, 8, 8), 2):Paint(Cel.BLACK), 0, 103, 8)
			local extra = Shape.new()
			for i = 0, 11 do
				local a = i / 12 * TAU
				local quarter = i % 3 == 0
				Cel.on(
					wall,
					Cel.flat(Shape, if quarter then 4 else 2, if quarter then 8 else 5, Cel.INK)
						:Turn(0, 0, math.deg(a) - 90)
						:Minor(),
					math.cos(a) * 34,
					48 + math.sin(a) * 34,
					extra,
					0.5
				)
			end
			Cel.mug(make, wall, extra, {
				y = 60,
				size = 24,
				apart = 0.54,
				look = -90,
				brow = -20,
				lift = 0.72,
				mouth = "o",
				wide = 0.56,
				drop = 1.42,
				nose = 0.44,
				snout = 0.64,
			})
			for side = -1, 1, 2 do
				extra:Add(
					Shape.slab(Shape.Outline.leaf(29, 8, 4), 2.4, { puff = 1, rings = 1, colour = Cel.INK })
						:Turn(0, 0, -90 * side - 12 * side)
						:Outward()
						:Minor(),
					side * 2,
					36.6,
					44
				)
			end
			return Cel.done(make, house, { unit = 100, rim = 1.3, shine = false }, extra)
		end,
	},

	-- An arm: rubber hose and a glove as wide as a door. Shoulder at 0, it goes along +x, 62 long, the palm forward.
	["film/arm"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local arm = Shape.tube(
				{ { -4, 0, 0 }, { 10, -2, 0 }, { 24, -7, 3 }, { 34, -2, 5 }, { 38, 9, 5 } },
				3.2,
				{ sides = 8, smooth = 2, cap = "flat", colour = Cel.BLACK, soft = 180 }
			)
			local extra = Cel.hand(make, 30, -8, false):Move(38, 8, 5)
			return Cel.done(make, arm, { unit = 60, rim = 0.9, shine = true }, extra)
		end,
	},
}
