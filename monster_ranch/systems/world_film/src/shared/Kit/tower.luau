-- The tower: houses that stand on each other's heads and dance. About 10 wide and 11 high, the Place makes them giants.
local Cel = require(script.Parent.Parent.Cel)

-- A leaning window: frame, glass, cross.
local function window(Shape, wide, high, lit)
	local out = Cel.flat(Shape, wide * 1.3, high * 1.25, Cel.INK)
	for x = -1, 1, 2 do
		for y = -1, 1, 2 do
			out:Add(
				Cel.flat(Shape, wide * 0.44, high * 0.44, if lit then Cel.PAPER else Cel.MID),
				x * wide * 0.27,
				y * high * 0.27,
				0.06
			)
		end
	end
	return out
end

-- Both arms of a house: side is -1 or 1, the points for the right one.
local function arms(make, points, turn, size)
	local Shape = make.Shape
	local hoses, hands = Shape.new(), Shape.new()
	for side = -1, 1, 2 do
		local list = {}
		for i, p in points do
			list[i] = { p[1] * side, p[2], p[3] }
		end
		hoses:Add(Cel.hose(Shape, list, 0.34))
		local last = points[#points]
		hands:Add(Cel.hand(make, size or 2.6, turn * -side, side < 0), last[1] * side, last[2], last[3])
	end
	return hoses, hands
end

return {
	-- The baker: pale, striped awning, hands on the hips.
	["film/house_baker"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local house = Shape.box(
				Vector3.new(9, 9.6, 8.6),
				{ round = 1.3, steps = 1, cells = 2, bulge = 0.7, colour = Cel.PALE }
			)
				:Taper(1.18, 0.92)
				:Move(0, 5, 0)
			local wall = house:Clone()
			house:Add(
				Shape.lathe(
					{ { 0, 1.5 }, { 4.6, 1.4 }, { 6.4, 0.7 }, { 6.5, 0 }, { 5.8, -0.4 }, { 0, -0.2 } },
					{ sides = 16, smooth = 1, colour = Cel.BLACK }
				),
				0,
				9.9,
				0
			)
			local awning = Shape.lathe(
				{ { 4.7, 0.9 }, { 6.5, -0.7 }, { 6.6, 0 }, { 4.6, 1.5 } },
				{ sides = 24, smooth = 1, colour = Cel.PAPER, open = true }
			)
			awning:Split(function(x, _, z)
				return math.sin(math.atan2(z, x) * 12)
			end, Cel.INK)
			awning:Calm(0.9):Minor()
			local front = Shape.new()
			Cel.on(
				wall,
				Cel.face(make, 2.3, { mouth = "open", wide = 1.7, apart = 1.1 }),
				0,
				7.3,
				front,
				0.15
			)
			local side = Shape.new()
			for turn = 90, 270, 90 do
				local one = Shape.new()
				Cel.on(wall, window(Shape, 1.9, 2.4, turn ~= 180), 0, 6.6, one, 0.1)
				side:Add(one:Turn(0, turn, 0))
			end
			local hoses, hands =
				arms(make, { { 4.7, 6, 0 }, { 7.6, 6.6, 0.8 }, { 7.6, 3.9, 1.6 }, { 5.3, 3.2, 2.6 } }, 80)
			house:Add(hoses)
			return Cel.done(make, house, { unit = 11, rim = 0.24, shine = false }, front:Add(side):Add(hands))
		end,
	},

	-- The night watchman: a black tower with steps, eyes lit, arms up.
	["film/house_night"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local house = Shape.lathe({
				{ 0, 0 },
				{ 5.2, 0 },
				{ 5.6, 0.6 },
				{ 5.3, 1.4 },
				{ 5.3, 8.6 },
				{ 5.9, 9 },
				{ 5.8, 9.6 },
				{ 4.2, 9.8 },
				{ 4.1, 10.9 },
				{ 0, 11 },
			}, { sides = 8, smooth = 1, colour = Cel.BLACK, soft = 30 }):Turn(0, 22.5, 0)
			local wall = house:Clone()
			for i = 0, 3 do
				local a = math.rad(45 + i * 90)
				house:Add(
					Shape.box(Vector3.new(0.8, 9.6, 1.4), { round = 0.2, steps = 1, colour = Cel.MID })
						:Turn(0, 90 - math.deg(a), 0)
						:Minor(),
					math.cos(a) * 5.2,
					5.4,
					math.sin(a) * 5.2
				)
			end
			local extra = Shape.new()
			extra:Add(
				Cel.face(make, 2.2, { mouth = "teeth", wide = 1.8, paper = true, apart = 1.1 }),
				0,
				6.4,
				5.3
			)
			for turn = 90, 270, 90 do
				local one = Shape.new()
				for k = 0, 2 do
					Cel.on(
						wall,
						window(Shape, 0.9, 1.3, (k + turn / 90) % 2 < 1),
						k % 2 * 1.8 - 0.9,
						2.4 + k * 2.1,
						one,
						0.1
					)
				end
				extra:Add(one:Turn(0, turn, 0))
			end
			local hoses, hands =
				arms(make, { { 4.8, 6.4, 0 }, { 7.6, 5.2, 0.6 }, { 8.2, 8, 0.8 }, { 7.4, 10.4, 1 } }, 6, 2.9)
			house:Add(hoses)
			return Cel.done(make, house, { unit = 11, rim = 0.24, shine = false }, extra:Add(hands))
		end,
	},

	-- The cinema: its entrance is a mouth, the carpet its tongue.
	["film/house_cinema"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local house =
				Shape.box(Vector3.new(10, 8.6, 8.4), { round = 0.9, steps = 1, cells = 1, colour = Cel.MID })
					:Taper(0.94, 1.05)
					:Move(0, 4.4, 0)
			local wall = house:Clone()
			for i = 0, 2 do
				house:Add(
					Shape.box(
						Vector3.new(8.4 - i * 2.3, 1.1, 7 - i * 1.6),
						{ round = 0.25, steps = 1, colour = if i == 1 then Cel.PALE else Cel.BLACK }
					),
					0,
					9 + i * 0.9,
					0
				)
			end
			-- The marquee sticks out like a cap.
			house:Add(
				Shape.box(Vector3.new(8.8, 1.3, 3.2), { round = 0.4, steps = 1, colour = Cel.BLACK })
					:Turn(6, 0, 0),
				0,
				4.5,
				5
			)
			local extra = Shape.new()
			Cel.on(
				wall,
				Cel.face(make, 2.3, { mouth = "none", brow = -12, apart = 1.25 }),
				0,
				6.9,
				extra,
				0.15
			)
			extra:Add(Cel.disc(Shape, 5.4, 6, Cel.PAPER, 18), 0, 1.5, 4.5)
			extra:Add(Cel.disc(Shape, 4.7, 5.2, Cel.INK, 18), 0, 1.4, 4.62)
			local tongue = Shape.sheet(1, 1, {
				cells = { 2, 8 },
				thick = 0.3,
				at = function(u, v)
					return (u - 0.5) * (2.6 + 0.8 * v),
						0.6 - v * v * 4.2,
						4.6 + math.sin(v * math.pi * 0.8) * 2.4 + v * 1.4
				end,
			})
			extra:Add(tongue:Paint(Cel.PALE):Minor())
			for i = -3, 3 do
				extra:Add(Cel.disc(Shape, 0.7, 0.7, Cel.PAPER, 8):Minor(), i * 1.22, 4.4, 6.85)
			end
			for turn = 90, 270, 180 do
				local one = Shape.new()
				Cel.on(wall, window(Shape, 2, 2.6, true), 0, 5.4, one, 0.1)
				extra:Add(one:Turn(0, turn, 0))
			end
			local hoses, hands =
				arms(make, { { 4.8, 5.6, 0 }, { 7.4, 4.2, 0 }, { 8.4, 5.4, 0.8 }, { 9.4, 6.8, 1 } }, -28, 2.8)
			house:Add(hoses)
			return Cel.done(make, house, { unit = 11, rim = 0.24, shine = false }, extra:Add(hands))
		end,
	},

	-- The clock: its hands are its moustache, always at a quarter to three.
	["film/house_clock"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local house = Shape.lathe({
				{ 0, 0 },
				{ 4.4, 0 },
				{ 5, 0.8 },
				{ 4.5, 2 },
				{ 4.8, 9 },
				{ 6.2, 9.6 },
				{ 6.1, 10.3 },
				{ 3.4, 10.9 },
				{ 0, 11 },
			}, { sides = 18, smooth = 1, colour = Cel.DARK })
			house:Paint(Cel.PALE, function(_, y)
				return y > 9.2 or y < 1.4
			end)
			local dial = Shape.lathe(
				{ { 0, 0.9 }, { 3.9, 0.8 }, { 4.5, 0.3 }, { 4.4, -1.6 }, { 0, -1.6 } },
				{ sides = 20, smooth = 1, colour = Cel.PAPER }
			):Turn(90, 0, 0)
			house:Add(dial, 0, 5.4, 4.6)
			local extra = Shape.new()
			for i = 0, 11 do
				local a = i / 12 * 2 * math.pi
				extra:Add(
					Cel.flat(Shape, 0.26, if i % 3 == 0 then 1 else 0.5, Cel.INK)
						:Turn(0, 0, math.deg(a) - 90)
						:Minor(),
					math.cos(a) * 3.4,
					5.4 + math.sin(a) * 3.4,
					5.55
				)
			end
			extra:Add(
				Cel.face(make, 1.75, { mouth = "o", nose = 0.9, wide = 1.3, down = 1.15, apart = 1.1 }),
				0,
				6.5,
				5.6
			)
			for side = -1, 1, 2 do
				extra:Add(
					Shape.slab(Shape.Outline.leaf(3, 0.8, 3), 0.2, { colour = Cel.INK })
						:Turn(0, 0, -90 * side - 10 * side)
						:Minor(),
					side * 0.2,
					5,
					5.7
				)
			end
			local hoses, hands =
				arms(make, { { 4.6, 5, 0 }, { 6.8, 3.6, 1 }, { 6.4, 1.6, 3 }, { 4.4, 1.8, 5 } }, 40)
			house:Add(hoses)
			return Cel.done(make, house, { unit = 11, rim = 0.24, shine = false }, extra:Add(hands))
		end,
	},
}
