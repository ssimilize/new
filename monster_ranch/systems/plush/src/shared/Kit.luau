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
}
