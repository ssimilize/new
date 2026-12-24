-- What Plush Hills got after its budget was full (WorldPlush has 72,000 triangles): the things of its games.
local Plush = require(game:GetService("ReplicatedStorage").Systems.WorldPlush.Plush) :: any

local BUTTER, LILAC, CREAM = Plush.BUTTER, Plush.LILAC, Plush.CREAM

return {
	-- The headboard of the bed, one field of it, 236 wide and 178 high: padded, with buttons where the seams cross, and a roll along
	-- its curved top. Looks to +z; what stands beside it carries on.
	["plush/headboard"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local top = {
				{ -118, 112 },
				{ -98, 146 },
				{ -54, 168 },
				{ 0, 176 },
				{ 54, 168 },
				{ 98, 146 },
				{ 118, 112 },
			}
			local edge = { { -118, 0 } }
			for _, point in top do
				table.insert(edge, point)
			end
			table.insert(edge, { 118, 0 })
			local board = Shape.slab(edge, 22, { puff = 12, rings = 1, colour = 0xF7A8C4 }):Soft(180)
			local WIDE = 78 -- from button to button
			local function lines(way: number)
				return function(x: number, y: number): number
					local across = (x * 0.707 + way * (y - 30) * 0.707) / WIDE / 0.707
					return (across - math.round(across)) * WIDE * 0.707
				end
			end
			local pieces = Plush.craft(make, board, {
				unit = 120,
				grain = 1.6,
				fine = 0.7,
				depth = 0.07,
				stitch = 0.13,
				seams = { lines(1), lines(-1) },
				thread = 0xFFE9F1,
			})
			local more = Shape.new()
			for row = 0, 3 do
				for col = -1, 1 do
					local x, y = (col + (row % 2) * 0.5) * WIDE, 30 + row * WIDE / 2
					if math.abs(x) < 104 and y < 158 - math.abs(x) * 0.3 then
						more:Add(
							Plush.button(
								Shape,
								17,
								if (row + col) % 2 == 0 then BUTTER else Plush.MINT,
								Plush.RED
							),
							x,
							y,
							17
						)
					end
				end
			end
			local roll = {}
			for i, point in top do
				roll[i] = { point[1], point[2] + 4, 0 }
			end
			more:Add(Plush.limb(Shape, roll, 15, LILAC, 9))
			for _, side in { -1, 1 } do
				more:Add(Plush.pompom(Shape, 38, CREAM, 3, 2), side * 118, 114, 0)
			end
			return make.Craft.pieces(pieces, Plush.plain(make, more))
		end,
	},
	-- What somebody knits up there: the scarf hangs over the rim of the cushion all the way down to the grass, 357 high.
	-- Whoever is of plush climbs it. The origin is the middle of the tower on the ground; it hangs on the side of +x.
	["plush/scarf"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local scarf = Shape.new()
			-- Along the scarf from the grass to the needles: how far from the middle, how high.
			local line = { { 81, 3 }, { 81, 363 }, { 40, 351 } }
			local TONES = { Plush.CORAL, CREAM, LILAC, BUTTER, Plush.MINT }
			local STEP, WIDE = 9.2, 18
			local n, left = 0, 0
			for i = 1, #line - 1 do
				local a, b = line[i], line[i + 1]
				local dx, dy = b[1] - a[1], b[2] - a[2]
				local long = math.sqrt(dx * dx + dy * dy)
				local turn = math.deg(math.atan2(-dx, dy))
				local at = left
				while at < long do
					local share = at / long
					n += 1
					-- Each row of the knitting is a soft roll; a few hang a little to the side.
					local roll = Shape.box(Vector3.new(4.2, STEP + 1.6, WIDE + math.sin(n * 1.9) * 0.8), {
						round = 1.9,
						steps = 1,
						colour = TONES[(n // 3) % #TONES + 1],
					}):Soft(180)
					scarf:Add(
						roll:Turn(0, 0, turn),
						a[1] + dx * share,
						a[2] + dy * share,
						math.sin(n * 0.55) * 1.1
					)
					at += STEP
				end
				left = at - long
			end
			local more = Shape.new()
			for i = -3, 3 do
				more:Add(
					Plush.thread(
						Shape,
						{ { 80, 3, i * 2.6 }, { 82, 0.8, i * 3 + math.sin(i * 5) }, { 85, 0.4, i * 3.3 } },
						1.1,
						CREAM
					)
				)
			end
			-- Big stitches one can hold on to, all the way up.
			for i = 0, 19 do
				local y = 22 + i * 16
				more:Add(
					Plush.thread(
						Shape,
						{ { 81.6, y - 3, -4 }, { 83.6, y, 0 }, { 81.6, y - 3, 4 } },
						1.1,
						if i % 2 == 0 then Plush.RED else Plush.WHITE
					)
				)
			end
			return Plush.plain(make, scarf, more)
		end,
	},
	-- A sticking plaster under her toes, whose end hangs down into the grass: the way up her sole. The soft pad on it is the spot.
	-- It has the origin of plush/foot and sits on its +z side.
	["plush/plaster"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local SKIN, PAD = 0xF9C9A6, 0xFFE3CF
			local strip, more = Shape.new(), Shape.new()
			-- From the grass to under the toes: how high, how far in front.
			local line = { { -20, 33 }, { 34, 33 }, { 52, 29 }, { 66, 21 } }
			for i = 1, #line - 1 do
				local a, b = line[i], line[i + 1]
				local dy, dz = b[1] - a[1], b[2] - a[2]
				local long = math.sqrt(dy * dy + dz * dz)
				strip:Add(
					Shape.box(Vector3.new(30, long + 3, 3.4), { round = 1.5, steps = 1, colour = SKIN })
						:Soft(180)
						:Turn(math.deg(math.atan2(dz, dy)), 0, 0),
					0,
					(a[1] + b[1]) / 2,
					(a[2] + b[2]) / 2
				)
			end
			-- Its little holes, in rows: something to hold on to.
			for row = 0, 6 do
				for col = -1, 1 do
					more:Add(
						Plush.dome(Shape, 3.4, 3.4, 1, 0xE9A884, 7),
						(col + (row % 2) * 0.5 - 0.25) * 8.5,
						-13 + row * 7,
						34.6
					)
				end
			end
			local pad = Shape.box(Vector3.new(24, 21, 5), { round = 2.4, steps = 2, colour = PAD }):Soft(180)
			more:Add(pad:Turn(math.deg(math.atan2(-4, 18)), 0, 0), 0, 43, 32.4)
			more:Add(Plush.star(Shape, 7, Plush.RED, 2.4):Turn(math.deg(math.atan2(-4, 18)), 0, 0), 0, 43, 35)
			return Plush.plain(make, strip, more)
		end,
	},
	-- The great slope, when she sits up (shared/Slope): one piece of the quilt, 74 wide, 71 long, its upper side at 4. Down is +z.
	["plush/slope"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local quilt = Shape.new()
			local TONES = {
				{ Plush.PINK, CREAM, Plush.SKY },
				{ BUTTER, Plush.MINT, Plush.CORAL },
				{ LILAC, Plush.WHITE, Plush.PINK },
			}
			local WIDE, LONG = 23, 71 / 3
			for i = -1, 1 do
				for k = -1, 1 do
					quilt:Add(
						Shape.box(Vector3.new(WIDE + 0.6, 8, LONG + 0.6), {
							round = 3.2,
							steps = 2,
							colour = TONES[k + 2][i + 2],
						}):Soft(180),
						i * WIDE,
						0,
						k * LONG
					)
				end
			end
			-- A hem on both sides, high enough for a kitten to feel safe.
			local more = Shape.new()
			for _, side in { -1, 1 } do
				more:Add(
					Shape.tube(
						{ { side * 35, 1.6, -36 }, { side * 35, 1.6, 0 }, { side * 35, 1.6, 36 } },
						4.4,
						{ sides = 8, smooth = 0, colour = Plush.WHITE, soft = 180 }
					)
				)
				for i = -3, 3 do
					more:Add(Plush.thread(Shape, {
						{ side * 31, 3.6, i * 10 - 2 },
						{ side * 35, 6.5, i * 10 },
						{ side * 39, 2.5, i * 10 + 2 },
					}, 0.8, Plush.CORAL))
				end
			end
			-- Stitches along the seams between the fields.
			for i = -1, 1, 2 do
				for k = -6, 6 do
					more:Add(
						Plush.thread(
							Shape,
							{ { i * WIDE / 2, 3, k * 5.4 - 1.5 }, { i * WIDE / 2, 3.4, k * 5.4 + 1.5 } },
							0.7,
							CREAM
						)
					)
				end
			end
			return Plush.plain(make, quilt, more)
		end,
	},
	-- A seam of it, which throws whoever sledges over it: a roll across, 5 high over the quilt.
	["plush/slope_seam"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local roll = Shape.new()
			local TONES =
				{ Plush.BERRY, Plush.WHITE, Plush.BERRY, Plush.WHITE, Plush.BERRY, Plush.WHITE, Plush.BERRY }
			for i = 1, 7 do
				roll:Add(Plush.cushion(Shape, 12.4, 16, 34, TONES[i], 2.6, 4), (i - 4) * 10.8, 1, 0)
			end
			return Plush.plain(make, roll)
		end,
	},
	-- What of her comes out of the pillow when she sits up: her nightshirt and her arms; in her paws the end of the quilt. Origin of plush/sleeper.
	["plush/sleeper_sit"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local shirt = Shape.lathe(
				{ { 0, -30 }, { 30, -34 }, { 52, -56 }, { 68, -100 }, { 76, -150 }, { 78, -210 } },
				{ sides = 22, colour = Plush.SKY, open = true, soft = 180, smooth = 2 }
			)
				:Scale(1, 1, 0.78)
				:Move(0, 0, -14)
			for _, side in { -1, 1 } do
				shirt:Add(Plush.limb(Shape, {
					{ side * 40, -62, 0 },
					{ side * 66, -92, 34 },
					{ side * 50, -84, 78 },
				}, function(t)
					return 20 - 4 * t
				end, Plush.SKY, 12))
				-- The cuff, the paw, and the thumb over the hem of the quilt.
				shirt:Add(
					Shape.ball(Vector3.new(38, 36, 16), 3):Paint(Plush.WHITE):Soft(180),
					side * 49,
					-84,
					80
				)
				shirt:Add(Plush.cushion(Shape, 40, 34, 42, CREAM, 2.3, 4), side * 45, -80, 100)
				shirt:Add(Shape.ball(Vector3.new(13, 12, 22), 2):Paint(CREAM):Soft(180), side * 30, -72, 108)
			end
			local more = Shape.new()
			for i = 0, 2 do
				more:Add(
					Plush.button(Shape, 15, BUTTER, Plush.RED):Turn(-14 + i * 5, 0, 0),
					0,
					-70 - i * 34,
					30 + i * 9
				)
			end
			-- A round collar.
			for _, side in { -1, 1 } do
				more:Add(
					Plush.cushion(Shape, 44, 12, 26, Plush.WHITE, 2.4, 3):Turn(28, side * 24, side * -14),
					side * 21,
					-45,
					22
				)
			end
			return Plush.plain(make, shirt, more)
		end,
	},
	-- What one sledges on, made for a horse (8 high); the front is +z, below is 0. A bobble hat upside down, one sits in it.
	["plush/sledge_hat"] = function(make)
		local Shape = make.Shape
		local hat = Shape.lathe({
			{ 0, 0 },
			{ 2.6, 0.2 },
			{ 4.4, 1.4 },
			{ 5.2, 3.2 },
			{ 4.4, 3.4 },
			{ 3.4, 1.8 },
			{ 0, 1.2 },
		}, { sides = 16, colour = Plush.CORAL, soft = 180, smooth = 1 }):Scale(0.86, 1, 1.2)
		local rim = {}
		for i = 0, 15 do
			local a = i / 16 * 2 * math.pi
			rim[i + 1] = { math.cos(a) * 4.3, 3.3, math.sin(a) * 5.9 }
		end
		hat:Add(Shape.tube(rim, 0.95, { closed = true, sides = 8, smooth = 0, colour = CREAM, soft = 180 }))
		hat:Add(Plush.pompom(Shape, 3.4, CREAM, 3, 2), 0, 2, -7.6)
		return Plush.plain(make, hat)
	end,
	-- A spool of thread that rolls under her; its axis is x, its middle the origin.
	["plush/sledge_spool"] = function(make)
		local Shape = make.Shape
		local spool = Shape.lathe({
			{ 0, -4.6 },
			{ 2.7, -4.6 },
			{ 2.9, -4.2 },
			{ 2.7, -3.7 },
			{ 2.3, -3.4 },
			{ 2.45, 0 },
			{ 2.3, 3.4 },
			{ 2.7, 3.7 },
			{ 2.9, 4.2 },
			{ 2.7, 4.6 },
			{ 0, 4.6 },
		}, { sides = 18, colour = 0xE9B872, soft = 40 })
		for i = -4, 4 do
			local ring = {}
			for k = 0, 11 do
				local a = k / 12 * 2 * math.pi
				ring[k + 1] = { math.cos(a) * 2.3, i * 0.74, math.sin(a) * 2.3 }
			end
			spool:Add(Shape.tube(ring, 0.46, {
				closed = true,
				sides = 5,
				smooth = 0,
				colour = if i % 2 == 0 then Plush.BERRY else Plush.PINK,
				soft = 180,
			}))
		end
		return Plush.plain(make, spool:Turn(0, 0, 90))
	end,
	-- A bear on his belly, arms and legs stretched out; he thinks it is his idea.
	["plush/sledge_bear"] = function(make)
		local Shape = make.Shape
		local FUR, PALE = 0xD9A066, 0xF7DDB0
		local bear = Plush.cushion(Shape, 6.4, 3.2, 8.4, FUR, 2.4, 4):Move(0, 1.7, -0.4)
		for _, side in { -1, 1 } do
			bear:Add(
				Plush.limb(
					Shape,
					{ { side * 2.4, 1.5, 2.4 }, { side * 4.4, 1.3, 4.6 }, { side * 5, 1.5, 6.6 } },
					1.15,
					FUR,
					8
				)
			)
			bear:Add(
				Plush.limb(
					Shape,
					{ { side * 2, 1.4, -3.4 }, { side * 3, 1.3, -6 }, { side * 3.4, 1.8, -7.6 } },
					1.3,
					FUR,
					8
				)
			)
			bear:Add(Shape.ball(Vector3.new(1.9, 1.9, 0.7), 2):Paint(PALE):Soft(180), side * 3.45, 2, -8.8)
		end
		local head = Plush.cushion(Shape, 5.2, 4.6, 4.4, FUR, 2.2, 4)
		for _, side in { -1, 1 } do
			head:Add(Shape.ball(Vector3.new(1.9, 1.9, 1.1), 2):Paint(FUR):Soft(180), side * 2, 2, -0.3)
		end
		local face = Plush.face(Shape, head, 0, 0.4, 1.3, { nose = Plush.INK, lift = 0.05 })
		local all = Shape.new()
		all:Add(head, 0, 3, 6)
		bear:Add(all)
		local front = Shape.new()
		front:Add(face, 0, 3, 6)
		return Plush.plain(make, bear, front)
	end,
}
